// The gateway WebSocket: the channel list and who sits where, kept current
// from server events, reconnecting when the connection drops. The same
// protocol as the web client's lib/gateway.svelte.ts.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../src/rust/api/text.dart';
import 'address.dart';
import 'api.dart';
import 'device.dart';
import 'games.dart';
import 'language.dart';
import 'picture_store.dart';
import 'problem.dart';
import 'protocol.dart';
import 'session.dart';

enum GatewayStatus { connecting, ready, offline }

/// How long to wait before another try after [failures] before it: up to a
/// second, twice as long every time, half a minute at most. Somewhere in the
/// upper half of that, so that a server that comes back isn't asked by
/// everybody at once.
Duration retryDelay(int failures, [Random? random]) {
  final most = min(30000, 1000 << min(failures, 5));
  return Duration(
    milliseconds: most ~/ 2 + (random ?? _random).nextInt(most ~/ 2 + 1),
  );
}

final _random = Random();

/// One gateway event: its `type` and `data` as the server sent them.
typedef GatewayEvent = ({String type, dynamic data});

class Gateway extends ChangeNotifier {
  Gateway(this.session, this.device);

  final Session session;
  final LocalDevice device;

  /// Told what the server says of us now, see [_askAboutMe].
  void Function(Me me)? onMe;

  GatewayStatus status = GatewayStatus.connecting;

  /// This connection's id, also its identity in calls; `null` until ready.
  String? sessionId;
  List<Space> spaces = [];

  /// The server's custom emoji, for channel and space icons (WLK-50).
  List<CustomEmoji> emoji = [];
  List<ChannelView> channels = [];

  /// The games that are switched on here; servers before 2.0 have none.
  List<GameKind> games = [];
  String? error;

  /// The server can be told of another language; those before 2.3 can't.
  bool _languages = false;

  /// Why this session is over: banned, signed out elsewhere.
  String? ended;

  /// The session is over for good and signing in again is the way back:
  /// somebody ended it, and not with a ban while we were connected.
  bool mustSignIn = false;

  /// The server knows this device under another account: only a device of
  /// our own gets us in, see [newDevice].
  bool deviceRefused = false;

  /// Our role on the server: owner, admin, moderator or member; `null` for
  /// guests. Changes while connected (`role_changed`).
  late String? role = session.me.role;

  bool get isAdmin => role == 'owner' || role == 'admin';

  /// Our own picture's version, changed from Settings.
  late int? myAvatar = session.me.avatar;

  void avatarChanged(int? version) {
    myAvatar = version;
    notifyListeners();
  }

  /// Admins manage every space; an owner manages their own.
  bool managesSpace(Space space) =>
      isAdmin || (space.owner != null && space.owner == session.me.id);

  WebSocket? _socket;
  final _events = StreamController<GatewayEvent>.broadcast();
  int _retry = 0;
  Timer? _reconnect;
  bool _closed = false;
  bool _disposed = false;
  bool _background = false;

  /// The phone has no network (Stay Connected says so): nothing to retry.
  bool _networkGone = false;

  /// Network changes as the system reports them: a VPN going up or down,
  /// Wi-Fi to cable (WLK-62).
  StreamSubscription<List<ConnectivityResult>>? _connectivity;

  /// Ends a quick check of the connection after a network change.
  Timer? _probing;

  /// The server is older than background mode (before 1.9) and can't read
  /// `set_background`: the connection stays as it is.
  bool _backgroundUnsupported = false;
  bool _sentBackground = false;

  /// Coming back from the background: the full `ready` that should follow,
  /// or the connection died quietly while the phone slept.
  Timer? _awaitingReady;

  /// Back from the background: what comes now may be newer than the `ready`
  /// on its way.
  bool get awaitingReady => _awaitingReady?.isActive ?? false;

  /// The connection only carries summons, kicks and chat keys (ADR-0035,
  /// lib/data/stay_connected.dart): an app in the background on Android.
  bool get background => _background;

  /// Goes to the background or comes back. Coming back brings a full
  /// `ready`, which replaces whatever went stale meanwhile.
  void setBackground(bool on) {
    if (_background == on) return;
    _background = on;
    _socket?.pingInterval = _pingInterval;
    if (_backgroundUnsupported || _socket == null) return;
    _sentBackground = true;
    send('set_background', {'background': on});
    _awaitingReady?.cancel();
    if (!on) {
      // One check per coming back, not a timer that keeps running.
      _awaitingReady = Timer(const Duration(seconds: 10), () {
        if (_socket != null) unawaited(_socket!.close());
      });
    }
  }

  /// The phone's network changed ([available]) or went: a connection over
  /// the old one is gone even if nothing said so yet. Reconnects at once
  /// instead of waiting for the backoff; nothing at all without a network.
  void networkChanged(bool available) {
    if (_closed) return;
    _reconnect?.cancel();
    _reconnect = null;
    _retry = 0;
    _networkGone = !available;
    if (!available) return;
    final socket = _socket;
    if (socket == null) {
      if (status != GatewayStatus.connecting) unawaited(connect());
    } else if (_background) {
      // Closing ends in _dropped, which reconnects after a second. Not in
      // the foreground: a call rides on this connection, and a working
      // one is better left alone.
      unawaited(socket.close());
    } else {
      _probe();
    }
  }

  /// How often a connection in the foreground pings the server. A route
  /// that died quietly (a VPN switched on or off) delivers neither the
  /// server's pings nor its close, and nothing we send fails for minutes:
  /// without a pong in this time dart:io closes the socket, and [_dropped]
  /// reconnects. In the background the server's own pings and Stay
  /// Connected's network watch do (ADR-0035), and the phone sleeps.
  static const _pingEvery = Duration(seconds: 20);

  Duration? get _pingInterval => _background ? null : _pingEvery;

  /// The network changed under a connection that looks fine: ping it now
  /// rather than wait out the interval. A connection that answers stays,
  /// and a call on it goes on.
  void _probe() {
    final socket = _socket;
    if (socket == null || _background) return;
    socket.pingInterval = const Duration(seconds: 3);
    _probing?.cancel();
    _probing = Timer(const Duration(seconds: 8), () {
      if (identical(_socket, socket)) socket.pingInterval = _pingInterval;
    });
  }

  /// The system's word that the network changed, on every platform. Stay
  /// Connected on Android tells [networkChanged] the same in the background.
  void _watchNetwork() {
    if (_connectivity != null) return;
    try {
      // Plain Dart tests have no Flutter binding to hear the system with.
      ServicesBinding.instance;
    } catch (_) {
      return;
    }
    _connectivity = Connectivity().onConnectivityChanged.listen(
      (results) {
        if (_closed || _background) return;
        if (results.contains(ConnectivityResult.none)) return;
        if (_socket != null) {
          _probe();
        } else if (_reconnect?.isActive ?? false) {
          // Waiting out the backoff: the new network may well work now.
          _reconnect!.cancel();
          _retry = 0;
          unawaited(connect());
        }
      },
      // No NetworkManager on this Linux, say: the pings still work.
      onError: (_) {},
    );
  }

  /// Every event, after the channel list took it in.
  Stream<GatewayEvent> get events => _events.stream;

  /// Where someone's avatar is, if they have one.
  Uri? avatar(String? account, int? version) =>
      account == null || version == null
      ? null
      : avatarUrl(session.server.origin, account, version);

  /// We see people by nickname, as chosen in Settings; `null` for guests and
  /// on servers up to 2.0, which leave no choice.
  bool? byNickname;
  Map<String, String> _nicknames = const {};
  final _missed = <String>{};

  /// What to call somebody; without an account there is only the name.
  String nameOf(String? account, String name) {
    if (byNickname != true || account == null) return name;
    final nickname = _nicknames[account];
    // Somebody newer than the list: one look for each.
    if (nickname == null && _nicknames.isNotEmpty && _missed.add(account)) {
      unawaited(_loadNicknames());
    }
    return nickname ?? name;
  }

  Future<void> chooseNicknames({required bool on}) async {
    await session.api.setShowUsernames(on);
    byNickname = on;
    notifyListeners();
    if (on) await _loadNicknames();
  }

  Future<void> _loadChoice() async {
    try {
      byNickname = (await session.api.settings()).showUsernames;
      if (byNickname ?? false) await _loadNicknames();
      notifyListeners();
    } catch (_) {
      // As before, then: names, or the nicknames we know.
    }
  }

  Future<void> _loadNicknames() async {
    try {
      _nicknames = {
        for (final a in await session.api.accounts()) a.id: a.username,
      };
      notifyListeners();
    } catch (_) {
      // Those we know stay.
    }
  }

  /// Where the picture of custom emoji [name] is; `null` once it is gone.
  Uri? emojiPicture(String name) {
    for (final e in emoji) {
      if (e.name == name) return emojiUrl(session.server.origin, e);
    }
    return null;
  }

  ChannelView? channel(String id) {
    for (final view in channels) {
      if (view.channel.id == id) return view;
    }
    return null;
  }

  Future<void> connect() async {
    _closed = false;
    _watchNetwork();
    status = GatewayStatus.connecting;
    error = null;
    notifyListeners();
    unawaited(_askAboutMe());
    final origin = session.server.origin;
    final url = serverUrl(
      origin,
      '/api/gateway',
    ).replace(scheme: origin.scheme == 'https' ? 'wss' : 'ws');
    try {
      final socket = await WebSocket.connect(
        url.toString(),
        headers: {'authorization': 'Bearer ${session.token}'},
      ).timeout(const Duration(seconds: 15));
      if (_closed) {
        await socket.close();
        return;
      }
      _socket = socket;
      _retry = 0;
      socket.pingInterval = _pingInterval;
      // Before hello: then the ready that answers it is small.
      if (_background && !_backgroundUnsupported) {
        _sentBackground = true;
        send('set_background', {'background': true});
      }
      send('hello', {
        'protocol': protocolVersion(),
        'device': device.id,
        'public_key': device.keys.publicKey,
        'moves': true,
        'language': tagOf(appTexts),
      });
      socket.listen(
        (message) => _receive(message as String),
        onDone: _dropped,
        onError: (_) => _dropped(),
        cancelOnError: true,
      );
    } catch (_) {
      _dropped();
    }
  }

  /// The app speaks another language now: the game at the table comes again in
  /// it. The server sends the texts of a game in one language alone.
  void tellLanguage() {
    if (_languages) send('set_language', {'language': tagOf(appTexts)});
  }

  void send(String type, [Object? data]) {
    final socket = _socket;
    if (socket == null || socket.readyState != WebSocket.open) return;
    socket.add(jsonEncode({'type': type, 'data': ?data}));
  }

  @override
  void dispose() {
    _closed = true;
    _disposed = true;
    _reconnect?.cancel();
    _awaitingReady?.cancel();
    _probing?.cancel();
    unawaited(_connectivity?.cancel());
    _socket?.close();
    _events.close();
    super.dispose();
  }

  /// A dropped connection finds out why after an await, maybe after the
  /// sign-out that disposed this gateway.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  void _dropped() {
    _socket = null;
    sessionId = null;
    _awaitingReady?.cancel();
    _probing?.cancel();
    if (_closed) return;
    status = GatewayStatus.offline;
    notifyListeners();
    session.api.reconnect();
    pictureStore.reconnect();
    // Stay Connected says when there is a network again (networkChanged):
    // no tries in the meantime.
    if (_networkGone) return;
    _reconnect = Timer(retryDelay(_retry++), connect);
  }

  /// Asked along with connecting: the session starts with what the server
  /// said of us the last time. And one that is over can't connect, which the
  /// socket does not tell from a server that is down.
  Future<void> _askAboutMe() async {
    final known = (role, myAvatar);
    try {
      final me = await session.api.me();
      if (_disposed) return;
      onMe?.call(me);
      // Changed meanwhile: that is newer.
      if ((role, myAvatar) == known) {
        role = me.role;
        myAvatar = me.avatar;
      }
      notifyListeners();
    } on ApiException catch (e) {
      if (!e.endsSession || _closed) return;
      ended = e.unauthorized ? appTexts.connectionSignedOut : e.message;
      mustSignIn = true;
      _closed = true;
      _reconnect?.cancel();
      notifyListeners();
    }
  }

  void _receive(String message) {
    final json = jsonDecode(message) as Map<String, dynamic>;
    final event = (type: json['type'] as String, data: json['data']);
    if (_quiet(event)) return;
    _apply(event);
    if (!_events.isClosed) _events.add(event);
  }

  /// What background mode says to this connection only: a `ready` without
  /// channels, which must not empty the list, and an older server's answer
  /// that it can't read `set_background`. Nobody else hears these.
  bool _quiet(GatewayEvent event) {
    final data = event.data;
    if (event.type == 'ready' &&
        data is Map<String, dynamic> &&
        data['background'] == true) {
      sessionId = data['session'] as String;
      status = GatewayStatus.ready;
      error = null;
      notifyListeners();
      return true;
    }
    if (event.type == 'ready') _awaitingReady?.cancel();
    if (event.type == 'error' &&
        data is Map<String, dynamic> &&
        (data['problem'] as Map<String, dynamic>?)?['key'] ==
            'unreadable_command' &&
        !_backgroundUnsupported &&
        _sentBackground) {
      // Only set_background is newer than the servers we talk to.
      _backgroundUnsupported = true;
      _awaitingReady?.cancel();
      return true;
    }
    return false;
  }

  static List<CustomEmoji> _emojiList(dynamic json) => [
    for (final e in json as List<dynamic>? ?? const [])
      CustomEmoji.fromJson(e as Map<String, dynamic>),
  ];

  void _apply(GatewayEvent event) {
    final data = event.data;
    switch (event.type) {
      case 'ready':
        final ready = data as Map<String, dynamic>;
        sessionId = ready['session'] as String;
        spaces = [
          for (final s in ready['spaces'] as List<dynamic>)
            Space.fromJson(s as Map<String, dynamic>),
        ];
        channels = [
          for (final c in ready['channels'] as List<dynamic>)
            ChannelView.fromJson(c as Map<String, dynamic>),
        ];
        emoji = _emojiList(ready['emoji']);
        games = GameKind.listOf(ready['games']);
        _languages = ready['languages'] as bool? ?? false;
        status = GatewayStatus.ready;
        error = null;
        if (!session.me.isGuest) unawaited(_loadChoice());
      case 'emoji_updated':
        emoji = _emojiList((data as Map<String, dynamic>)['emoji']);
      case 'games_updated':
        games = GameKind.listOf((data as Map<String, dynamic>)['games']);
      case 'channel_updated':
        final view = ChannelView.fromJson(data as Map<String, dynamic>);
        final index = channels.indexWhere(
          (v) => v.channel.id == view.channel.id,
        );
        if (index >= 0) {
          channels[index] = view;
        } else {
          channels.add(view);
        }
        channels.sort(
          (a, b) => a.channel.position.compareTo(b.channel.position),
        );
      case 'channel_removed':
        channels.removeWhere(
          (v) => v.channel.id == (data as Map<String, dynamic>)['channel'],
        );
      case 'space_updated':
        final space = Space.fromJson(data as Map<String, dynamic>);
        final index = spaces.indexWhere((s) => s.id == space.id);
        if (index >= 0) {
          spaces[index] = space;
        } else {
          spaces.add(space);
        }
      case 'space_removed':
        spaces.removeWhere(
          (s) => s.id == (data as Map<String, dynamic>)['space'],
        );
      case 'voice_joined':
        final joined = data as Map<String, dynamic>;
        final participant = Participant.fromJson(
          joined['participant'] as Map<String, dynamic>,
        );
        final view = channel(joined['channel'] as String);
        if (view != null &&
            !view.participants.any((p) => p.session == participant.session)) {
          view.participants.add(participant);
        }
      case 'participant_updated':
        final updated = data as Map<String, dynamic>;
        final participant = Participant.fromJson(
          updated['participant'] as Map<String, dynamic>,
        );
        final list = channel(updated['channel'] as String)?.participants;
        final index =
            list?.indexWhere((p) => p.session == participant.session) ?? -1;
        if (index >= 0) list![index] = participant;
      case 'voice_left':
        final left = data as Map<String, dynamic>;
        channel(left['channel'] as String)?.participants
            .removeWhere((p) => p.session == left['session']);
      case 'role_changed':
        role = (data as Map<String, dynamic>)['role'] as String?;
      case 'error':
        final failure = data as Map<String, dynamic>;
        final text = problemText(
          appTexts,
          failure['problem'],
          failure['message'] as String? ?? '',
        );
        final problem = failure['problem'] is Map
            ? failure['problem']['key']
            : null;
        if (failure['code'] case 'banned' || 'signed_out') {
          ended = text;
          mustSignIn = failure['code'] == 'signed_out';
          _closed = true;
        } else if (failure['code'] != 'chat_key' &&
            problem != 'device_not_in_channel') {
          // Key errors are for Chats and Voice to recover from.
          error = text;
          deviceRefused = problem == 'device_of_another_account';
        }
      default:
        return;
    }
    notifyListeners();
  }
}
