// What a chat keeps when its history is loaded again after a lost connection,
// and what it lets go of.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/chat.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/src/rust/api/chat.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

typedef _Json = Map<String, dynamic>;

class _Api extends Fake implements Api {
  /// The requests not answered yet.
  final asked = <Completer<ChatHistory>>[];

  /// What the last of them wanted to see the messages before of.
  String? before;
  final image = Completer<Uint8List>();

  @override
  Future<ChatHistory> chatHistory(
    String channel,
    String device, {
    String? before,
  }) {
    this.before = before;
    asked.add(Completer());
    return asked.last.future;
  }

  @override
  Future<List<DeviceKey>> chatDevices(String channel) async => const [];

  late Future<Uint8List> Function(String id) images = (_) => image.future;

  @override
  Future<Uint8List> downloadChatImage(String channel, String image) =>
      images(image);
}

class _Session extends Fake implements Session {
  @override
  final _Api api = _Api();
}

class _Gateway extends Fake implements Gateway {
  final heard = StreamController<GatewayEvent>.broadcast(sync: true);

  @override
  final _Session session = _Session();

  @override
  Stream<GatewayEvent> get events => heard.stream;

  @override
  GatewayStatus status = GatewayStatus.ready;

  @override
  List<ChannelView> channels = [];

  @override
  bool awaitingReady = false;

  final sent = <(String, _Json)>[];

  @override
  void send(String type, [Object? data]) => sent.add((type, data! as _Json));

  /// The channel list of a server that says whether a chat holds anything.
  void list(String channel, {int? expires}) => channels = [
    ChannelView.fromJson({
      'channel': {'id': channel, 'name': 'Lobby'},
      'chat_expires_at': expires,
    }),
  ];
}

const _lobby = '00000000-0000-4000-8000-000000000001';
const _attic = '00000000-0000-4000-8000-000000000003';
const _ada = '00000000-0000-4000-8000-000000000002';

void main() {
  setUpAll(() async => RustLib.init());

  late LocalDevice device;
  late _Gateway gateway;
  late Chats chats;

  setUp(() {
    device = LocalDevice('laptop', Device.generate());
    gateway = _Gateway();
    chats = Chats(gateway, device, account: null);
  });
  tearDown(() => chats.dispose());

  void hear(String type, [Object? data]) =>
      gateway.heard.add((type: type, data: data));

  _Json message(String id, ChatKey key, {String? picture}) => {
    'id': id,
    'channel': _lobby,
    'author': _ada,
    'author_name': 'Ada',
    'sealed': jsonDecode(key.encrypt(channel: _lobby, author: _ada, text: id)),
    'sent_at': 1000,
    if (picture != null)
      'image': {'id': picture, 'type': 'image/png', 'width': 1, 'height': 1},
  };

  void say(_Json message) =>
      hear('chat_message', {'message': message, 'expires_at': 2000});

  Future<void> answer(
    List<_Json> messages, {
    ChatKey? key,
    String? next,
  }) async {
    gateway.session.api.asked
        .removeAt(0)
        .complete(
          ChatHistory.fromJson({
            'messages': messages,
            'expires_at': messages.isEmpty ? null : 2000,
            'next': next,
            'key': key?.id,
            'keys': [
              if (key != null)
                {
                  'from': {
                    'device': device.id,
                    'public_key': device.keys.publicKey,
                  },
                  'envelope': jsonDecode(
                    key.seal(
                      channel: _lobby,
                      sender: device.keys,
                      recipientPublicKey: device.keys.publicKey,
                    ),
                  ),
                },
            ],
          }),
        );
    await pumpEventQueue();
  }

  List<String?> shown() => [
    for (final m in chats.room(_lobby).messages) m.text,
  ];

  test('after a lost connection only what the server still has', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([
      message('erased', key, picture: 'p1'),
      message('kept', key, picture: 'p2'),
    ], key: key);
    chats.pictures['p1'] = chats.pictures['p2'] = Uint8List(1);

    hear('ready');
    // Still on screen while it loads.
    expect(shown(), ['erased', 'kept']);
    say(message('while loading', key));
    await answer([
      message('kept', key, picture: 'p2'),
      message('missed', key),
    ], key: key);
    expect(shown(), ['kept', 'missed', 'while loading']);
    expect(chats.pictures.keys, ['p2']);
  });

  test('a chat erased meanwhile is gone, and its key', () async {
    final old = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('erased', old, picture: 'p1')], key: old);
    chats.pictures['p1'] = Uint8List(1);

    hear('ready');
    await answer([]);
    expect(shown(), isEmpty);
    expect(chats.pictures, isEmpty);
    say(message('under the old key', old));
    expect(shown(), [null]);
  });

  test('the channel list tells at once that a chat was erased', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('erased', key, picture: 'p1')], key: key);
    chats
      ..pictures['p1'] = Uint8List(1)
      ..hide();
    say(message('unread', key));
    expect(chats.unread.value[_lobby], 1);

    gateway.list(_lobby, expires: 2000);
    hear('ready');
    expect(chats.unread.value[_lobby], 1);

    gateway.list(_lobby);
    hear('ready');
    expect(chats.unread.value[_lobby], 0);
    expect(chats.pictures, isEmpty);
    unawaited(chats.show(_lobby));
    await pumpEventQueue();
    expect(gateway.session.api.asked, isEmpty);
  });

  test('a message that overtook the channel list is not erased', () async {
    final key = ChatKey.generate();
    gateway.status = GatewayStatus.connecting;
    say(message('new', key));
    gateway
      ..status = GatewayStatus.ready
      ..list(_lobby);
    hear('ready');
    expect(chats.unread.value[_lobby], 1);
    hear('ready');
    expect(chats.unread.value[_lobby], 0);

    // The same on the way back from the background.
    gateway.awaitingReady = true;
    say(message('newer', key));
    gateway.awaitingReady = false;
    hear('ready');
    expect(chats.unread.value[_lobby], 1);
  });

  group('new keys for two chats at once', () {
    /// What went out of [type], by channel, once there are [count].
    Future<Map<String, _Json>> sent(String type, int count) async {
      Iterable<(String, _Json)> those() =>
          gateway.sent.where((s) => s.$1 == type);
      for (var i = 0; i < 500 && those().length < count; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(those(), hasLength(count));
      return {for (final (_, data) in those()) data['channel'] as String: data};
    }

    Future<Map<String, _Json>> writeInBoth() async {
      for (final channel in [_lobby, _attic]) {
        unawaited(chats.show(channel));
        await answer([]);
      }
      chats
        ..send(_lobby, 'down here')
        ..send(_attic, 'up here');
      return sent('create_chat_key', 2);
    }

    test('both messages go out', () async {
      final keys = await writeInBoth();
      for (final MapEntry(key: channel, value: data) in keys.entries) {
        hear('chat_key_changed', {'channel': channel, 'key': data['key']});
      }
      final messages = await sent('send_message', 2);
      expect(messages.keys, {_lobby, _attic});
    });

    test('a key somebody else was faster with is used', () async {
      final keys = await writeInBoth();
      hear('chat_key_changed', {
        'channel': _attic,
        'key': keys[_attic]!['key'],
      });
      hear('error', {
        'code': 'chat_key',
        'problem': {'key': 'chat_key_changed'},
      });
      // The lobby, as the attic has its key.
      final theirs = ChatKey.generate();
      await answer([message('first', theirs)], key: theirs);
      final messages = await sent('send_message', 2);
      expect((messages[_lobby]!['sealed'] as _Json)['key'], theirs.id);
    });
  });

  testWidgets('a history that did not come is asked for again', (tester) async {
    final asked = gateway.session.api.asked;
    Future<void> refuse(int status) async {
      asked.removeAt(0).completeError(ApiException(status, 'no $status'));
      await tester.pump();
    }

    unawaited(chats.show(_lobby));
    await refuse(502);
    expect(chats.error, 'no 502');
    chats.error = null;
    await tester.pump(const Duration(seconds: 1));
    await refuse(429);
    // Said once.
    expect(chats.error, isNull);
    await tester.pump(const Duration(seconds: 2));
    asked
        .removeAt(0)
        .complete(
          const ChatHistory(messages: [], expiresAt: null, key: null, keys: []),
        );
    await tester.pump(const Duration(minutes: 1));
    expect(chats.room(_lobby).loaded, isTrue);
    expect(asked, isEmpty);

    // No right to it: asking again would not help.
    hear('ready');
    await refuse(403);
    await tester.pump(const Duration(minutes: 1));
    expect(asked, isEmpty);

    // Nobody looks at it any more.
    hear('ready');
    await refuse(502);
    chats.hide();
    await tester.pump(const Duration(minutes: 1));
    expect(asked, isEmpty);
  });

  test('a new key replaces the one nothing uses any more', () async {
    final old = ChatKey.generate();
    final now = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('first', old)], key: old);

    hear('ready');
    await answer([message('first', old), message('second', now)], key: now);
    expect(shown(), ['first', 'second']);

    hear('ready');
    await answer([message('second', now)], key: now);
    say(message('third', now));
    say(message('under the old key', old));
    expect(shown(), ['second', 'third', null]);
  });

  test('a chat that is not open lets go at once', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('erased', key, picture: 'p1')], key: key);
    chats
      ..pictures['p1'] = Uint8List(1)
      ..hide();

    hear('ready');
    expect(shown(), isEmpty);
    expect(chats.pictures, isEmpty);
    say(message('new', key));
    unawaited(chats.show(_lobby));
    await answer([message('new', key)], key: key);
    expect(shown(), ['new']);
  });

  test('an answer from before the connection was lost is not taken', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    hear('ready');
    await answer([message('erased', key)], key: key);
    expect(shown(), isEmpty);
    await answer([message('missed', key)], key: key);
    expect(shown(), ['missed']);
    await answer([message('missed', key)], key: key);
    expect(shown(), ['missed']);
  });

  test('a chat cleared while it loads stays empty', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    hear('chat_cleared', {'channel': _lobby});
    await answer([message('erased', key)], key: key);
    expect(shown(), isEmpty);
  });

  test('a message deleted while its chat loads stays away', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    hear('chat_deleted', {'channel': _lobby, 'message': 'erased'});
    await answer([message('erased', key), message('kept', key)], key: key);
    expect(shown(), isNot(contains('erased')));
    await answer([message('kept', key)], key: key);
    expect(shown(), ['kept']);
  });

  test('a key changed while its chat loads is the one in use', () async {
    final old = ChatKey.generate();
    final now = ChatKey.generate();
    unawaited(chats.show(_lobby));
    hear('chat_key_changed', {'channel': _lobby, 'key': now.id});
    await answer([message('first', old)], key: old);
    expect(chats.room(_lobby).key, isNot(old.id));
    await answer([message('first', old)], key: now);
    expect(chats.room(_lobby).key, now.id);
  });

  test('a picture that comes after its message went is not kept', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('erased', key, picture: 'p1')], key: key);
    unawaited(chats.picture(chats.room(_lobby).messages.single));

    hear('ready');
    await answer([], key: key);
    gateway.session.api.image.complete(Uint8List(1));
    await pumpEventQueue();
    expect(chats.pictures, isEmpty);
  });

  group('a chat in pages', () {
    late ChatKey key;
    setUp(() async {
      key = ChatKey.generate();
      unawaited(chats.show(_lobby));
      await answer([message('c', key), message('d', key)], key: key, next: 'c');
      expect(gateway.session.api.before, isNull);
    });

    test('grows from the top', () async {
      unawaited(chats.loadOlder(_lobby));
      // Once is enough.
      unawaited(chats.loadOlder(_lobby));
      expect(gateway.session.api.asked, hasLength(1));
      expect(gateway.session.api.before, 'c');
      say(message('e', key));
      await answer([message('a', key), message('b', key)], key: key, next: 'a');
      expect(shown(), ['a', 'b', 'c', 'd', 'e']);

      unawaited(chats.loadOlder(_lobby));
      expect(gateway.session.api.before, 'a');
      await answer([], key: key);
      expect(await chats.loadOlder(_lobby), isTrue);
      expect(gateway.session.api.asked, isEmpty);
    });

    test('is the newest page again after a reconnect', () async {
      unawaited(chats.loadOlder(_lobby));
      await answer([message('b', key)], key: key, next: 'b');
      unawaited(chats.loadOlder(_lobby));
      hear('ready');
      // The older page comes too late.
      await answer([message('a', key)], key: key);
      await answer([message('d', key), message('e', key)], key: key, next: 'd');
      expect(shown(), ['d', 'e']);
      unawaited(chats.loadOlder(_lobby));
      expect(gateway.session.api.before, 'd');
    });

    test('does not bring back what was deleted meanwhile', () async {
      unawaited(chats.loadOlder(_lobby));
      hear('chat_deleted', {'channel': _lobby, 'message': 'a'});
      await answer([message('a', key), message('b', key)], key: key);
      expect(shown(), ['c', 'd']);
      await answer([message('b', key)], key: key);
      expect(shown(), ['b', 'c', 'd']);
    });

    test('says when a page did not come, to all who asked', () async {
      final asked = chats.loadOlder(_lobby);
      final again = chats.loadOlder(_lobby);
      gateway.session.api.asked
          .removeAt(0)
          .completeError(const ApiException(0, 'no'));
      expect(await asked, isFalse);
      expect(await again, isFalse);
      unawaited(chats.loadOlder(_lobby));
      await answer([message('b', key)], key: key);
      expect(shown(), ['b', 'c', 'd']);
    });
  });

  test('a picture comes after an error, by itself or asked for', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('hi', key, picture: 'p1')], key: key);
    final shown = chats.room(_lobby).messages.single;
    gateway.session.api.images = (_) => throw const ApiException(0, 'no');
    await chats.picture(shown);
    expect(chats.failed, {'p1'});

    final pixels = Uint8List.fromList([1, 2, 3]);
    const id = '00000000-0000-4000-8000-00000000000a';
    final sealed = await key.sealImage(
      channel: _lobby,
      author: _ada,
      image: id,
      kind: 'image/png',
      width: 1,
      height: 1,
      bytes: pixels,
    );
    gateway.session.api.images = (_) async => sealed.ciphertext;
    final sent = ChatMessage.fromJson({
      ...message('hi', key),
      'image': jsonDecode(sealed.image),
    });
    chats.failed.add(id);
    // Scrolled back to: not asked for over and over.
    await chats.picture(sent);
    expect(chats.pictures, isEmpty);
    chats.room(_lobby).messages = [sent];
    await chats.picture(sent, again: true);
    expect(chats.pictures[id], pixels);
    expect(chats.failed, {'p1'});

    hear('ready');
    expect(chats.failed, isEmpty);
  });

  test('pictures nobody looked at for long make room', () async {
    final big = Uint8List(picturesLimit ~/ 4);
    chats.inView.add('p0');
    for (var i = 0; i < 5; i++) {
      chats.keepPicture('p$i', big);
    }
    // The first is on screen.
    expect(chats.pictures.keys, ['p0', 'p2', 'p3', 'p4']);
    await chats.picture(
      ChatMessage.fromJson(
        message('seen again', ChatKey.generate(), picture: 'p2'),
      ),
    );
    chats.keepPicture('p5', big);
    expect(chats.pictures.keys, ['p0', 'p4', 'p2', 'p5']);
  });

  test('a message the history had before its event is there once', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('first', key)], key: key);
    say(message('first', key));
    expect(shown(), ['first']);
  });
}
