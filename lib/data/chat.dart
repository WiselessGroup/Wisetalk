// Channel chats: history loaded when a chat is opened, then kept current
// from gateway events. The same protocol as the web client's
// lib/chat.svelte.ts.
//
// Chats are end-to-end encrypted with one key per chat (ChatKey in
// wisetalk-core). The server keeps that key sealed for every device the
// channel admits; a device it wasn't sealed for asks for it and someone
// online who holds it seals it over. When nobody online can, the asking
// device starts a new key: what came before stays unreadable for it, the
// rest of the chat carries on.
//
// Pictures are encrypted with the same key, uploaded, and then sent as part
// of a message. They are fetched and decrypted when they come into view.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../src/rust/api/chat.dart';
import '../src/rust/api/picture.dart';
import '../src/rust/api/text.dart';
import 'api.dart';
import 'device.dart';
import 'gateway.dart';
import 'language.dart';
import 'protocol.dart';
import 'trust.dart';

/// One chat as this device knows it.
class ChatRoom {
  List<ChatMessage> messages = [];

  /// When the chat clears itself; `null` while it's empty.
  DateTime? expiresAt;
  bool loaded = false;

  /// The key new messages use.
  String? key;

  /// Where the messages before these begin, if there are any, see
  /// [Chats.loadOlder].
  String? next;

  /// The page before, on its way: whether it is done with.
  Future<bool>? _older;
}

/// Something typed (and maybe a picture) waiting for the chat key.
typedef _Outgoing = ({String body, Picture? picture});

/// As much of a message as a reply repeats.
const _quoted = 140;

/// The start of a reply: who is answered, their words cut short, and an
/// empty line to write on. The same as the web client's lib/quote.ts.
String quote(String name, String text) {
  final words = text.replaceAll(RegExp(r'\s+'), ' ').trim().runes;
  final cut = String.fromCharCodes(words.take(_quoted));
  return '> $name: $cut${words.length > _quoted ? '…' : ''}\n';
}

/// How much the decrypted pictures may take together before those nobody has
/// looked at for the longest are let go.
const picturesLimit = 64 << 20;

/// How long a key request may go unanswered before starting a new key.
const _requestTimeout = Duration(seconds: 8);

class Chats extends ChangeNotifier {
  Chats(this.gateway, this.device, {required this.account, this.trust}) {
    _subscription = gateway.events.listen(_apply);
  }

  final Gateway gateway;
  final LocalDevice device;

  /// Our account id; `null` for guests.
  final String? account;

  /// Device keys remembered here, to warn about devices added to our
  /// account before sealing a chat key for them (WLK-37); none in tests.
  final KeyWatch? trust;

  /// The chat on screen, if any.
  String? open;

  /// Every chat opened since signing in: the ones we follow.
  final Set<String> opened = {};
  final Map<String, ChatRoom> _rooms = {};

  /// Messages come in to every chat: apart from [notifyListeners], which
  /// rebuilds the open one.
  final unread = ValueNotifier<Map<String, int>>(const {});

  /// Chats whose current key this device is still waiting for.
  final Set<String> waiting = {};

  /// Pictures on their way up, per chat.
  final Map<String, int> uploading = {};
  String? error;

  /// Decrypted pictures by image id, those looked at last at the end.
  final Map<String, Uint8List> pictures = {};

  /// Pictures that didn't load, until the next connection or somebody asks.
  final Set<String> failed = {};

  /// The pictures in view, by image id, once for every place they are in:
  /// these are never let go.
  final List<String> inView = [];

  late final StreamSubscription<GatewayEvent> _subscription;
  final _incoming = StreamController<ChatMessage>.broadcast();
  final Map<String, Map<String, ChatKey>> _keys = {};

  /// Messages written before the key was there, sent once it is.
  final Map<String, List<_Outgoing>> _outbox = {};

  /// Messages go out one after another, pictures included, in order.
  Future<void> _delivering = Future.value();

  /// Pictures being fetched, so each is fetched once.
  final Set<String> _fetching = {};

  /// The key operations in flight, by chat, the oldest first: whether a holder
  /// is asked for the key, or a new one is being made. A `chat_key` error does
  /// not name its chat.
  final Map<String, bool> _working = {};

  /// How long the asking has left.
  final Map<String, Timer> _timers = {};

  /// Loads the open chat again after [_failures] in a row.
  Timer? _reload;
  int _failures = 0;

  /// Chats written to or given a key before `ready`, whose channel list may
  /// not know of it yet.
  final Set<String> _early = {};
  bool _disposed = false;

  /// Bumped by what makes a history still on its way out of date.
  int _changes = 0;

  Api get _api => gateway.session.api;

  ChatRoom room(String channel) => _rooms[channel] ?? ChatRoom();

  /// Every message as it arrives, already decrypted if it can be, ours too.
  Stream<ChatMessage> get incoming => _incoming.stream;

  void _count(String channel, int messages) =>
      unread.value = {...unread.value, channel: messages};

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription.cancel();
    _incoming.close();
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _reload?.cancel();
    for (final ring in _keys.values) {
      for (final key in ring.values) {
        key.dispose();
      }
    }
    _keys.clear();
    unread.dispose();
    super.dispose();
  }

  Future<void> show(String channel) async {
    open = channel;
    opened.add(channel);
    _count(channel, 0);
    _failures = 0;
    notifyListeners();
    await _loadOpen(channel);
  }

  /// Loads the open chat if it is not, and goes on with what was written in
  /// it while it couldn't go out.
  Future<void> _loadOpen(String channel) async {
    if (channel != open || _disposed) return;
    await prepare(channel);
    final loaded = _rooms[channel]?.loaded ?? false;
    if (loaded && (_outbox[channel]?.isNotEmpty ?? false)) {
      await _flush(channel);
    }
  }

  /// Loads the chat and asks for its key, opened or not.
  Future<void> prepare(String channel) async {
    if (!(_rooms[channel]?.loaded ?? false)) await _load(channel);
    // Reading needs the key too: ask for it, but don't start a new one just
    // to read.
    final room = _rooms[channel];
    if (room?.key != null &&
        _currentKey(channel) == null &&
        !_working.containsKey(channel)) {
      waiting.add(channel);
      _requestKey(channel);
      notifyListeners();
    }
  }

  void hide() {
    open = null;
    notifyListeners();
  }

  /// Encrypts and sends; waits for the chat key first if this device lacks
  /// it. With a picture the text may be empty.
  void send(String channel, String raw, {Picture? picture}) {
    final body = raw.trim().isNotEmpty || picture == null
        ? normalizeChatBody(raw: raw)
        : '';
    if (body == null || (body.isEmpty && picture == null)) {
      error = appTexts.chatInvalidMessage;
      notifyListeners();
      return;
    }
    (_outbox[channel] ??= []).add((body: body, picture: picture));
    unawaited(_flush(channel));
  }

  /// Shows [message] as the chat's error.
  void report(String message) {
    error = message;
    notifyListeners();
  }

  void remove(String channel, String message) {
    gateway.send('delete_message', {'channel': channel, 'message': message});
  }

  /// Fetches and decrypts a message's picture, once its key is here; one that
  /// didn't load only if asked [again].
  Future<void> picture(ChatMessage message, {bool again = false}) async {
    final image = message.image;
    if (image == null || _fetching.contains(image.id)) return;
    if (pictures.remove(image.id) case final bytes?) {
      pictures[image.id] = bytes;
      return;
    }
    if (failed.contains(image.id) && !again) return;
    final key = _keys[message.channel]?[message.key];
    if (key == null) return;
    _fetching.add(image.id);
    if (failed.remove(image.id)) notifyListeners();
    try {
      final sealed = await _api.downloadChatImage(message.channel, image.id);
      keepPicture(
        image.id,
        await key.openImage(
          channel: message.channel,
          author: message.author,
          image: jsonEncode(image.json),
          ciphertext: sealed,
        ),
      );
    } catch (e) {
      debugPrint('a chat picture did not load: $e');
      failed.add(image.id);
    } finally {
      _fetching.remove(image.id);
      // Erased meanwhile.
      final messages = room(message.channel).messages;
      if (!messages.any((m) => m.id == message.id)) _forget(image);
      notifyListeners();
    }
  }

  @visibleForTesting
  void keepPicture(String id, Uint8List bytes) {
    pictures[id] = bytes;
    var size = pictures.values.fold(0, (size, one) => size + one.length);
    for (final old in [...pictures.keys]) {
      if (size <= picturesLimit) return;
      if (old == id || inView.contains(old)) continue;
      size -= pictures.remove(old)!.length;
    }
  }

  void _forget(ChatImage? image) {
    if (image == null) return;
    pictures.remove(image.id);
    failed.remove(image.id);
  }

  Future<void> _load(String channel) async {
    final before = {for (final m in room(channel).messages) m.id};
    final oldKeys = {...?_keys[channel]?.keys};
    final changes = _changes;
    try {
      final history = await _api.chatHistory(channel, device.id);
      // Cleared meanwhile, or another load was faster.
      if (room(channel).loaded) return;
      // It may hold what was erased since, or an older key.
      if (changes != _changes) return await _load(channel);
      for (final grant in history.keys) {
        _accept(grant);
      }
      final known = {for (final m in history.messages) m.id};
      final messages = [for (final m in history.messages) _reveal(m)];
      for (final m in room(channel).messages) {
        if (known.contains(m.id)) continue;
        if (before.contains(m.id)) {
          _forget(m.image);
        } else {
          // Arrived while loading.
          messages.add(m);
        }
      }
      final used = {history.key, for (final m in messages) m.key};
      for (final id in oldKeys.difference(used)) {
        _keys[channel]?.remove(id)?.dispose();
      }
      _rooms[channel] = ChatRoom()
        ..messages = messages
        ..expiresAt = history.expiresAt
        ..loaded = true
        ..key = history.key
        ..next = history.next;
      if (channel == open) _failures = 0;
    } on ApiException catch (e) {
      final passing = e.status == 0 || e.status == 429 || e.status >= 500;
      if (passing && channel == open && !_disposed) {
        if (_failures == 0) error = e.message;
        _reload?.cancel();
        _reload = Timer(
          retryDelay(_failures++),
          () => unawaited(_loadOpen(channel)),
        );
      } else {
        error = e.message;
      }
    }
    notifyListeners();
  }

  /// Loads the page of messages before those here. Whether it is done with:
  /// not when the server could not be asked. Who asks while it is on its way
  /// hears the same.
  Future<bool> loadOlder(String channel) async {
    final room = _rooms[channel];
    final next = room?.next;
    if (room == null || next == null) return true;
    return room._older ??= _loadBefore(channel, room, next).whenComplete(() {
      room._older = null;
    });
  }

  Future<bool> _loadBefore(String channel, ChatRoom room, String next) async {
    // Loaded anew since, or erased: this page belongs to what was there.
    bool gone() => _disposed || _rooms[channel] != room || !room.loaded;
    try {
      ChatHistory page;
      int changes;
      do {
        changes = _changes;
        page = await _api.chatHistory(channel, device.id, before: next);
        if (gone()) return true;
        // It may hold what was erased since.
      } while (changes != _changes);
      for (final grant in page.keys) {
        _accept(grant);
      }
      final known = {for (final m in room.messages) m.id};
      room
        ..messages = [
          for (final m in page.messages)
            if (!known.contains(m.id)) _reveal(m),
          ...room.messages,
        ]
        ..next = page.next;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('older messages did not load: $e');
      return gone();
    }
  }

  /// Forgets a chat the server has erased, with its pictures and keys.
  void _erase(String channel) {
    for (final m in _rooms[channel]?.messages ?? const <ChatMessage>[]) {
      _forget(m.image);
    }
    _rooms[channel] = ChatRoom()..loaded = true;
    _count(channel, 0);
    for (final key in _keys.remove(channel)?.values ?? <ChatKey>[]) {
      key.dispose();
    }
  }

  ChatMessage _reveal(ChatMessage message) {
    final key = _keys[message.channel]?[message.key];
    if (key != null && message.text == null) {
      try {
        message.text = key.decrypt(
          channel: message.channel,
          author: message.author,
          sealed: jsonEncode(message.sealed),
        );
      } catch (e) {
        debugPrint('a chat message did not decrypt: $e');
      }
    }
    return message;
  }

  /// Opens a key sealed for this device and decrypts what was waiting for it.
  String? _accept(ChatKeyGrant grant) {
    final ring = _keys[grant.channel] ??= {};
    if (!ring.containsKey(grant.key)) {
      try {
        ring[grant.key] = ChatKey.open(
          envelope: jsonEncode(grant.envelope),
          recipient: device.keys,
          senderPublicKey: grant.from.publicKey,
        );
      } catch (e) {
        debugPrint('rejected a chat key envelope: $e');
        return null;
      }
    }
    for (final m in _rooms[grant.channel]?.messages ?? const <ChatMessage>[]) {
      if (m.text == null && m.key == grant.key) _reveal(m);
    }
    return grant.key;
  }

  ChatKey? _currentKey(String channel) {
    final id = _rooms[channel]?.key;
    return id == null ? null : _keys[channel]?[id];
  }

  /// Sends what is queued, or works on getting the key first.
  Future<void> _flush(String channel) async {
    if (!(_rooms[channel]?.loaded ?? false)) await _load(channel);
    final room = _rooms[channel];
    if (room == null) return;
    final key = _currentKey(channel);
    if (key != null) {
      waiting.remove(channel);
      final messages = [...?_outbox[channel]];
      _outbox[channel]?.clear();
      if (messages.isNotEmpty) {
        _delivering = _delivering
            .then((_) => _deliver(channel, key, messages))
            // A chat cleared meanwhile drops its key: keep the queue going.
            .catchError((Object e) => debugPrint('chat messages lost: $e'));
      }
      notifyListeners();
      return;
    }
    if (_working.containsKey(channel)) return;
    waiting.add(channel);
    notifyListeners();
    if (room.key == null) {
      await _createKey(channel, null);
    } else {
      _requestKey(channel);
    }
  }

  Future<void> _deliver(
    String channel,
    ChatKey key,
    List<_Outgoing> messages,
  ) async {
    for (final (:body, :picture) in messages) {
      Map<String, dynamic>? image;
      if (picture != null) {
        uploading[channel] = (uploading[channel] ?? 0) + 1;
        notifyListeners();
        try {
          final id = randomUuid();
          final sealed = await key.sealImage(
            channel: channel,
            author: account,
            image: id,
            kind: picture.kind,
            width: picture.width,
            height: picture.height,
            bytes: picture.bytes,
          );
          image = jsonDecode(sealed.image) as Map<String, dynamic>;
          await _api.uploadChatImage(channel, id, sealed.ciphertext);
          // Our own picture shows at once, without a round trip.
          keepPicture(id, picture.bytes);
        } on ApiException catch (e) {
          error = appTexts.chatPictureNotSent(e.message);
          continue;
        } finally {
          uploading[channel] = uploading[channel]! - 1;
          notifyListeners();
        }
      }
      final sealed = jsonDecode(
        key.encrypt(channel: channel, author: account, text: body),
      );
      gateway.send('send_message', {
        'channel': channel,
        'sealed': sealed,
        'image': ?image,
      });
    }
  }

  /// Asks a holder online for the current key.
  void _requestKey(String channel) {
    _begin(channel, request: true);
    gateway.send('request_chat_key', {'channel': channel});
    // Someone holds it but doesn't answer: start over with a new key.
    _timers[channel] = Timer(_requestTimeout, () => _gaveUp(channel));
  }

  void _begin(String channel, {required bool request}) {
    _finished(channel);
    _working[channel] = request;
  }

  void _finished(String channel) {
    _working.remove(channel);
    _timers.remove(channel)?.cancel();
  }

  /// Nobody handed the key over: start a new one if there's something to send.
  void _gaveUp(String channel) {
    _finished(channel);
    if (_outbox[channel]?.isNotEmpty ?? false) {
      unawaited(_createKey(channel, _rooms[channel]?.key));
    } else {
      waiting.remove(channel);
      notifyListeners();
    }
  }

  /// Starts a new key, sealed for every device the channel admits.
  Future<void> _createKey(String channel, String? previous) async {
    _begin(channel, request: false);
    try {
      final devices = await _api.chatDevices(channel);
      unawaited(trust?.watchMine(devices, account));
      final key = ChatKey.generate();
      final envelopes = await key.sealMany(
        channel: channel,
        sender: device.keys,
        recipients: [
          for (final d in devices) (d.device, d.publicKey),
          if (!devices.any((d) => d.device == device.id))
            (device.id, device.keys.publicKey),
        ],
      );
      if (_disposed) return key.dispose();
      // Somebody else's key came first: what waits goes out with that.
      if (_rooms[channel]?.key != previous) {
        key.dispose();
        if (_working[channel] == false) _finished(channel);
        if (_outbox[channel]?.isNotEmpty ?? false) await _flush(channel);
        return;
      }
      (_keys[channel] ??= {})[key.id] = key;
      gateway.send('create_chat_key', {
        'channel': channel,
        'previous': previous,
        'key': key.id,
        'envelopes': jsonDecode(envelopes),
      });
    } on ApiException catch (e) {
      _finished(channel);
      waiting.remove(channel);
      error = e.message;
      notifyListeners();
    }
  }

  /// Seals the current key for a device that asked for it.
  Future<void> _share(String channel, DeviceKey to) async {
    unawaited(trust?.watchMine([to], account));
    if (!(_rooms[channel]?.loaded ?? false)) await _load(channel);
    final key = _currentKey(channel);
    if (key == null) return;
    gateway.send('share_chat_key', {
      'to': to.device,
      'envelope': jsonDecode(
        key.seal(
          channel: channel,
          sender: device.keys,
          recipientPublicKey: to.publicKey,
        ),
      ),
    });
  }

  void _apply(GatewayEvent event) {
    final data = event.data;
    final early =
        gateway.status != GatewayStatus.ready || gateway.awaitingReady;
    switch (event.type) {
      case 'chat_message':
        final message = ChatMessage.fromJson(
          (data as Map<String, dynamic>)['message'] as Map<String, dynamic>,
        );
        if (early) _early.add(message.channel);
        final room = _rooms[message.channel] ??= ChatRoom();
        _reveal(message);
        // A history may be faster than the event.
        if (!room.messages.any((m) => m.id == message.id)) {
          room.messages = [...room.messages, message];
        }
        room.expiresAt = DateTime.fromMillisecondsSinceEpoch(
          data['expires_at'] as int,
        );
        _incoming.add(message);
        if (open != message.channel) {
          _count(message.channel, (unread.value[message.channel] ?? 0) + 1);
          return;
        }
      case 'chat_deleted':
        _changes++;
        final deleted = data as Map<String, dynamic>;
        final room = _rooms[deleted['channel']];
        if (room != null) {
          for (final m in room.messages) {
            if (m.id == deleted['message']) _forget(m.image);
          }
          room.messages = [
            for (final m in room.messages)
              if (m.id != deleted['message']) m,
          ];
        }
      case 'chat_cleared':
        _erase((data as Map<String, dynamic>)['channel'] as String);
      case 'chat_key':
        final grant = ChatKeyGrant.fromJson(data as Map<String, dynamic>);
        if (early) _early.add(grant.channel);
        final id = _accept(grant);
        if (id != null && _rooms[grant.channel]?.key == id) {
          _finished(grant.channel);
          unawaited(_flush(grant.channel));
        }
      case 'chat_key_changed':
        _changes++;
        final changed = data as Map<String, dynamic>;
        final channel = changed['channel'] as String;
        if (early) _early.add(channel);
        _rooms[channel]?.key = changed['key'] as String;
        _finished(channel);
        if (_outbox[channel]?.isNotEmpty ?? false) unawaited(_flush(channel));
      case 'chat_key_requested':
        final asked = data as Map<String, dynamic>;
        unawaited(
          _share(
            asked['channel'] as String,
            DeviceKey.fromJson(asked['device'] as Map<String, dynamic>),
          ),
        );
        return;
      case 'error':
        final failure = data as Map<String, dynamic>;
        if (failure['code'] != 'chat_key') return;
        // Older servers don't say which of the two went wrong.
        final request = switch (failure['problem']) {
          {'key': 'chat_key_changed'} => false,
          {'key': 'chat_has_no_key' || 'nobody_has_chat_key'} => true,
          _ => null,
        };
        final channel = _working.entries
            .where((e) => request == null || e.value == request)
            .firstOrNull
            ?.key;
        if (channel == null) return;
        if (_working[channel]!) {
          // Nobody online holds the key: carry on with a new one if writing.
          _gaveUp(channel);
          return;
        }
        _finished(channel);
        final room = _rooms[channel];
        if (room != null) {
          // Someone else started a key first: reload and use theirs.
          room.loaded = false;
          unawaited(_flush(channel));
        }
      case 'ready':
        _changes++;
        failed.clear();
        _reload?.cancel();
        final erased = {
          for (final view in gateway.channels)
            if (view.chatEmpty && !_early.contains(view.channel.id))
              view.channel.id: view.locked,
        };
        _early.clear();
        // Reconnected: what we hold may be stale. The open chat stays on
        // screen while it reloads, the others load on next open.
        for (final MapEntry(key: channel, value: room)
            in _rooms.entries.toList()) {
          if (erased[channel] case final locked?) {
            _erase(channel);
            _rooms[channel]!.loaded = !locked;
            continue;
          }
          room.loaded = false;
          if (channel == open) continue;
          for (final m in room.messages) {
            _forget(m.image);
          }
          room.messages = [];
        }
        [..._working.keys].forEach(_finished);
        waiting.clear();
        final shown = open;
        if (shown != null) unawaited(show(shown));
        for (final MapEntry(key: channel, value: queued) in _outbox.entries) {
          if (channel != shown && queued.isNotEmpty) unawaited(_flush(channel));
        }
      default:
        return;
    }
    notifyListeners();
  }
}
