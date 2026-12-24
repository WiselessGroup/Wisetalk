import 'dart:async';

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
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

class _Gateway extends Gateway {
  _Gateway()
    : super(
        Session(
          server: SavedServer(
            origin: Uri.parse('https://talk.example'),
            name: 'Example',
          ),
          me: const Me(displayName: 'owl', id: 'owl-account'),
          token: 'token',
        ),
        LocalDevice('laptop', Device.generate()),
      ) {
    sessionId = 'mine';
    channels = [
      for (final (id, permissions) in [
        ('lobby', 'VIEW | SPEAK'),
        ('lounge', 'VIEW | SPEAK'),
        ('hall', 'VIEW'),
      ])
        ChannelView(
          channel: Channel(
            id: id,
            name: id,
            position: 0,
            audio: const AudioQuality(bitrate: 64000, stereo: false),
          ),
          locked: false,
          permissions: permissions,
          participants: [],
        ),
    ];
  }

  final sent = <(String, Object?)>[];
  final heard = StreamController<GatewayEvent>.broadcast(sync: true);

  @override
  Stream<GatewayEvent> get events => heard.stream;

  @override
  void send(String type, [Object? data]) => sent.add((type, data));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => RustLib.init());

  late _Gateway gateway;
  late Voice voice;
  setUp(() {
    gateway = _Gateway();
    voice = Voice(gateway, Preferences(MemorySecrets()));
    addTearDown(() {
      voice.dispose();
      gateway.dispose();
    });
  });

  Future<void> join(String channel) {
    voice.join(channel);
    return voice.arrive(lk.Room());
  }

  void hear(String type, Map<String, dynamic> data) =>
      gateway.heard.add((type: type, data: data));

  test('the microphone I turned off stays off in the next channel', () async {
    await join('lobby');
    expect(voice.muted, isFalse);
    await voice.toggleMute();
    await join('lounge');
    expect(voice.muted, isTrue);

    await voice.toggleMute();
    await join('lobby');
    expect(voice.muted, isFalse);
  });

  test('and after a call has ended, however it did', () async {
    await join('lobby');
    await voice.toggleMute();
    voice.leave();
    voice.join('lounge');
    hear('error', {'code': 'not_allowed', 'message': 'full'});
    expect(voice.channel, isNull);
    await join('lobby');
    expect(voice.muted, isTrue);
  });

  test('away goes along, with the microphone I left', () async {
    await join('lobby');
    await voice.toggleAway();
    await join('lounge');
    expect(voice.away, isTrue);
    expect(voice.muted, isTrue);
    expect(gateway.sent.last.$1, 'set_away');
    expect(gateway.sent.last.$2, {'away': true});
    await voice.toggleAway();
    expect(voice.away, isFalse);
    expect(voice.muted, isFalse);

    await voice.toggleAway();
    voice.leave();
    expect(voice.away, isFalse);
  });

  test('being moved keeps the microphone and away', () async {
    await join('lobby');
    await voice.toggleMute();
    await voice.toggleAway();
    hear('moved', {'from': 'lobby', 'to': 'lounge', 'by': 'Max'});
    await voice.arrive(lk.Room());
    expect(voice.away, isTrue);
    await voice.toggleAway();
    expect(voice.muted, isTrue);
  });

  test(
    'a move out of a channel where I may only listen stays silent',
    () async {
      await join('hall');
      hear('moved', {'from': 'hall', 'to': 'lobby', 'by': 'Max'});
      await voice.arrive(lk.Room());
      expect(voice.muted, isTrue);
    },
  );

  test('a server mute does not end with a live microphone', () async {
    void told({required bool muted}) => hear('participant_updated', {
      'channel': 'lobby',
      'participant': {
        'session': 'mine',
        'display_name': 'owl',
        'device': 'laptop',
        'public_key': '',
        'server_muted': muted,
      },
    });
    await join('lobby');
    told(muted: true);
    told(muted: false);
    await join('lounge');
    expect(voice.muted, isTrue);
  });

  test('a channel where I may only listen is no mute of mine', () async {
    await join('hall');
    expect(voice.muted, isTrue);
    await join('lobby');
    expect(voice.muted, isFalse);
  });
}
