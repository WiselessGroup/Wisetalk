// Who makes the call key and who hands it out, against a server that keeps
// the seats of one channel: the web client's src/lib/voiceKeys.spec.ts.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/src/rust/api/call.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

const _lobby = '10bb7000-0000-4000-8000-000000000000';

class _Room extends Fake implements lk.Room {
  @override
  lk.LocalParticipant? get localParticipant => null;

  @override
  UnmodifiableMapView<String, lk.RemoteParticipant> get remoteParticipants =>
      UnmodifiableMapView(const {});

  @override
  lk.E2EEManager? get e2eeManager => null;

  @override
  Future<void> disconnect() async {}

  @override
  Future<bool> dispose() async => true;
}

class _Key extends Fake implements CallKey {
  _Key(this.epoch, List<int> bytes) : bytes = Uint8List.fromList(bytes);

  @override
  final int epoch;

  @override
  final Uint8List bytes;
}

class _Client extends Gateway {
  _Client(this._server, String session, LocalDevice device)
    : super(
        Session(
          server: SavedServer(
            origin: Uri.parse('https://talk.example'),
            name: 'Example',
          ),
          me: Me(displayName: device.id, id: device.id),
          token: 'token',
        ),
        device,
      ) {
    sessionId = session;
    channels = [
      ChannelView(
        channel: const Channel(
          id: _lobby,
          name: 'Lobby',
          position: 0,
          audio: AudioQuality(bitrate: 64000, stereo: false),
        ),
        locked: false,
        permissions: 'VIEW | SPEAK',
        participants: [..._server.seats],
      ),
    ];
  }

  final _Server _server;
  final _heard = StreamController<GatewayEvent>.broadcast(sync: true);
  late final voice = Voice(this, Preferences(MemorySecrets())..cues = false);

  String? get key => switch (voice.key) {
    final key? => '${key.epoch}: ${key.bytes}',
    null => null,
  };

  @override
  Stream<GatewayEvent> get events => _heard.stream;

  @override
  void send(String type, [Object? data]) => _server._receive(this, type, data);

  void hear(String type, Map<String, dynamic> data) {
    final people = channels.single.participants;
    if (type == 'voice_joined') {
      people.add(
        Participant.fromJson(data['participant'] as Map<String, dynamic>),
      );
    }
    if (type == 'voice_left') {
      people.removeWhere((p) => p.session == data['session']);
    }
    _heard.add((type: type, data: data));
    if (type == 'voice_granted') unawaited(voice.arrive(_Room()));
  }
}

/// The gateway's side of one channel. Events wait in a queue, as on the wire.
class _Server {
  _Server(this._tester);

  final WidgetTester _tester;
  final _devices = <String, LocalDevice>{};
  final _clients = <_Client>[];
  final _queue = <void Function()>[];
  List<Participant> seats = [];

  /// Key envelopes to this session get lost.
  String? deafSession;

  LocalDevice _device(String id) =>
      _devices.putIfAbsent(id, () => LocalDevice(id, Device.generate()));

  Map<String, dynamic> _seat(String session, LocalDevice device) => {
    'session': session,
    'display_name': device.id,
    'device': device.id,
    'public_key': device.keys.publicKey,
  };

  /// A seat whose connection is gone, which the server has not noticed yet.
  void ghost(String session, String device) =>
      seats.add(Participant.fromJson(_seat(session, _device(device))));

  _Client connect(String session, [String? device]) {
    final client = _Client(this, session, _device(device ?? session));
    _clients.add(client);
    client.voice.join(_lobby, muted: true);
    return client;
  }

  /// Puts one waiting event behind all others.
  void delay(int index) => _queue.add(_queue.removeAt(index));

  Future<void> settle() async {
    do {
      while (_queue.isNotEmpty) {
        _queue.removeAt(0)();
      }
      await _tester.pump();
    } while (_queue.isNotEmpty);
  }

  Future<void> wait() async {
    await _tester.pump(const Duration(seconds: 5));
    await settle();
  }

  void close() {
    for (final client in _clients) {
      client.voice.dispose();
      client.dispose();
    }
  }

  void _tell(String? session, String type, Map<String, dynamic> data) {
    for (final client in _clients) {
      if (session == null || client.sessionId == session) {
        _queue.add(() => client.hear(type, data));
      }
    }
  }

  void _vacate(String session) {
    seats = [
      for (final p in seats)
        if (p.session != session) p,
    ];
    _tell(null, 'voice_left', {'channel': _lobby, 'session': session});
  }

  void _receive(_Client from, String type, Object? data) {
    final session = from.sessionId!;
    final device = from.device;
    switch (type) {
      case 'join_voice':
        // One account, one seat: coming back takes over the one from before.
        for (final old in seats.where((p) => p.device == device.id).toList()) {
          _vacate(old.session);
        }
        final peers = [
          for (final p in seats)
            {'device': p.device, 'public_key': p.publicKey},
        ];
        final seat = _seat(session, device);
        seats = [...seats, Participant.fromJson(seat)];
        _tell(session, 'voice_granted', {
          'channel': _lobby,
          'livekit_url': '',
          'token': '',
          'peers': peers,
        });
        _tell(null, 'voice_joined', {'channel': _lobby, 'participant': seat});
      case 'leave_voice':
        _vacate(session);
      case 'send_key_envelope':
        final envelope = data! as Map<String, dynamic>;
        for (final p in seats) {
          if (p.device != envelope['to'] || p.session == deafSession) continue;
          _tell(p.session, 'key_envelope', {
            'from': device.id,
            'envelope': envelope['envelope'],
          });
        }
    }
  }
}

void _expectOneKey(List<_Client> clients) {
  for (final client in clients) {
    expect(client.voice.state, VoiceState.connected);
    expect(client.key, isNotNull);
    expect(client.key, clients.first.key);
  }
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const webrtc = MethodChannel('FlutterWebRTC.Method');
  setUpAll(() async => RustLib.init());
  // Joining stops where LiveKit begins; [Voice.arrive] is the rest.
  setUp(
    () => messenger.setMockMethodCallHandler(
      webrtc,
      (_) => Completer<Object?>().future,
    ),
  );
  tearDown(() => messenger.setMockMethodCallHandler(webrtc, null));

  void callTest(String description, Future<void> Function(_Server) body) =>
      testWidgets(description, (tester) async {
        final server = _Server(tester);
        await body(server);
        server.close();
      });

  callTest(
    'a new key after everyone dropped and came back to seats not given up yet',
    (server) async {
      server
        ..ghost('1', 'ada')
        ..ghost('2', 'bob')
        ..ghost('3', 'cyd');
      final back = [
        server.connect('4', 'ada'),
        server.connect('5', 'bob'),
        server.connect('6', 'cyd'),
      ];
      await server.settle();
      for (final client in back) {
        expect(client.voice.state, VoiceState.waitingForKey);
      }

      await server.wait();
      _expectOneKey(back);

      final newcomer = server.connect('7');
      await server.settle();
      _expectOneKey([...back, newcomer]);
    },
  );

  callTest('the next in line makes it while the first seat is a ghost', (
    server,
  ) async {
    server.ghost('1', 'gone');
    final ada = server.connect('2');
    final bob = server.connect('3');
    await server.settle();
    await server.wait();
    expect(ada.voice.state, VoiceState.waitingForKey);
    await server.wait();
    _expectOneKey([ada, bob]);
  });

  callTest('it reaches someone who came in while the leader waited for it', (
    server,
  ) async {
    final holder = server.connect('2');
    await server.settle();
    final leader = server.connect('1');
    final newcomer = server.connect('3');
    await server.settle();
    _expectOneKey([holder, leader, newcomer]);
  });

  callTest('it reaches someone whose seat is heard of before the holder’s', (
    server,
  ) async {
    final holder = server.connect('1');
    final newcomer = server.connect('2');
    server.delay(1);
    await server.settle();
    _expectOneKey([holder, newcomer]);
  });

  callTest('one that somebody holds wins over the one a leader made', (
    server,
  ) async {
    final holder = server.connect('2');
    final leaver = server.connect('3');
    await server.settle();
    leaver.voice.leave();
    await server.settle();
    expect(holder.voice.key?.epoch, 1);

    server.deafSession = '1';
    final leader = server.connect('1');
    final newcomer = server.connect('4');
    await server.settle();
    expect(leader.voice.state, VoiceState.waitingForKey);
    server.deafSession = null;
    await server.wait();
    _expectOneKey([holder, leader, newcomer]);
    expect(holder.voice.key?.epoch, 1);
  });

  callTest('one that comes before the seat is left alone', (server) async {
    final holder = server.connect('1');
    await server.settle();
    final newcomer = server.connect('2')
      ..hear('key_envelope', {
        'from': '1',
        'envelope': jsonDecode(
          holder.voice.key!.seal(
            channel: _lobby,
            sender: holder.device.keys,
            recipientPublicKey: server._device('2').keys.publicKey,
          ),
        ),
      });
    expect(newcomer.key, isNull);
    await server.settle();
    _expectOneKey([holder, newcomer]);
  });

  callTest('sent to someone who has just left, it does not end my joining', (
    server,
  ) async {
    final client = server.connect('1')
      ..hear('error', {
        'code': 'not_allowed',
        'message': 'that device is not in the channel',
        'problem': {'key': 'device_not_in_channel'},
      });
    expect(client.voice.channel, _lobby);
    expect(client.voice.error, isNull);
  });

  test('everyone picks the same of two made at once', () {
    final one = _Key(0, [2, 1]);
    final other = _Key(0, [10, 1]);
    // As text, like the web client: "2" comes after "10".
    expect(newerKey(one, other), isTrue);
    expect(newerKey(other, one), isFalse);
    expect(newerKey(one, one), isFalse);
    expect(newerKey(_Key(1, [10, 1]), one), isTrue);
  });
}
