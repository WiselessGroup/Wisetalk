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
  final image = Completer<Uint8List>();

  @override
  Future<ChatHistory> chatHistory(String channel, String device) {
    asked.add(Completer());
    return asked.last.future;
  }

  @override
  Future<Uint8List> downloadChatImage(String channel, String image) =>
      this.image.future;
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
  void send(String type, [Object? data]) {}
}

const _lobby = '00000000-0000-4000-8000-000000000001';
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

  Future<void> answer(List<_Json> messages, {ChatKey? key}) async {
    gateway.session.api.asked
        .removeAt(0)
        .complete(
          ChatHistory.fromJson({
            'messages': messages,
            'expires_at': messages.isEmpty ? null : 2000,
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

  test('a message the history had before its event is there once', () async {
    final key = ChatKey.generate();
    unawaited(chats.show(_lobby));
    await answer([message('first', key)], key: key);
    say(message('first', key));
    expect(shown(), ['first']);
  });
}
