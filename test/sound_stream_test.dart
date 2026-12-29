import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/app_sound.dart';
import 'package:wisetalk/data/chat.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/game_table.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/api/screen_sound.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/call_stage.dart';
import 'package:wisetalk/ui/manage.dart';
import 'package:wisetalk/ui/settings_sheet.dart';
import 'package:wisetalk/ui/sound_stream_dialog.dart';

const _spotify = 'spotify/Spotify';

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
    manage(true);
  }

  final sent = <(String, Object?)>[];
  final _heard = StreamController<GatewayEvent>.broadcast(sync: true);

  void manage(bool may) => channels = [
    ChannelView(
      channel: const Channel(
        id: 'lobby',
        name: 'Lobby',
        position: 0,
        audio: AudioQuality(bitrate: 64000, stereo: false),
      ),
      locked: false,
      permissions: may ? 'VIEW | SPEAK | MANAGE' : 'VIEW | SPEAK',
      participants: [],
    ),
  ];

  @override
  Stream<GatewayEvent> get events => _heard.stream;

  @override
  void send(String type, [Object? data]) => sent.add((type, data));

  void hear(String type, Map<String, dynamic> data) =>
      _heard.add((type: type, data: data));

  void tell(Map<String, dynamic>? sound) => hear('participant_updated', {
    'channel': 'lobby',
    'participant': _person('mine', sound),
  });
}

Map<String, dynamic> _person(String session, Map<String, dynamic>? sound) => {
  'session': session,
  'display_name': session,
  'device': 'laptop',
  'public_key': '',
  'sound': ?sound,
};

const _granted = {'title': 'Spotify', 'since': 1};

class _Track extends Fake implements rtc.MediaStreamTrack {
  @override
  String get id => 'music';

  @override
  String get kind => 'audio';

  @override
  bool get enabled => true;

  @override
  set onEnded(VoidCallback? _) {}
}

class _AppSound extends AppSound {
  final calls = <String>[];
  bool works = true;

  @override
  bool intoMicrophone = false;

  /// Holds a start back until it completes.
  Completer<void>? gate;

  @override
  Future<bool> start(String? app, rtc.MediaStream? stream) async {
    calls.add('start $app');
    await gate?.future;
    if (works) await stream?.addTrack(_Track(), addToNative: false);
    return works;
  }

  @override
  Future<void> stop() async => calls.add('stop');
}

class _Publication extends Fake
    implements lk.LocalTrackPublication<lk.LocalAudioTrack> {
  _Publication(this.track);

  @override
  final lk.LocalAudioTrack track;

  @override
  String get sid => 'sid';
}

class _Local extends Fake implements lk.LocalParticipant {
  _Publication? music;

  @override
  String get identity => 'mine';

  @override
  bool isMicrophoneEnabled() => false;

  @override
  Future<lk.LocalTrackPublication<lk.LocalAudioTrack>> publishAudioTrack(
    lk.LocalAudioTrack track, {
    lk.AudioPublishOptions? publishOptions,
  }) async => music = _Publication(track);

  @override
  lk.LocalTrackPublication? getTrackPublicationBySource(
    lk.TrackSource source,
  ) => source == lk.TrackSource.screenShareAudio ? music : null;

  @override
  Future<void> removePublishedTrack(String sid, {bool notify = true}) async =>
      music = null;
}

class _Room extends Fake implements lk.Room {
  @override
  final _Local localParticipant = _Local();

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

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  setUpAll(() async => RustLib.init());

  late _Gateway gateway;
  late _AppSound sound;
  late Voice voice;
  late _Room room;
  final texts = lookupAppLocalizations(const Locale('en'));

  setUp(() {
    messenger.setMockMethodCallHandler(
      const MethodChannel('FlutterWebRTC.Method'),
      (call) => switch (call.method) {
        'createLocalMediaStream' => Future.value({'streamId': 's'}),
        // The real room waits for its keys for good; [_Room] takes its place.
        'frameCryptorFactoryCreateKeyProvider' => Completer<Never>().future,
        _ => null,
      },
    );
    gateway = _Gateway();
    sound = _AppSound();
    voice = Voice(gateway, Preferences(MemorySecrets()), appSound: sound);
    addTearDown(() {
      voice.dispose();
      gateway.dispose();
    });
  });

  /// Into the lobby, or back into it: the seat, then the room.
  Future<void> arrive({bool sounds = true}) async {
    gateway.hear('voice_granted', {
      'channel': 'lobby',
      'livekit_url': '',
      'token': '',
      'peers': <dynamic>[],
      'sound': ?(sounds ? true : null),
    });
    await pumpEventQueue();
    room = _Room();
    await voice.arrive(room);
    gateway.sent.clear();
  }

  Future<void> stream([SoundChoice? choice]) async {
    voice.join('lobby', muted: true);
    await arrive();
    voice.streamSound(choice ?? (app: _spotify, title: 'Spotify'));
    await pumpEventQueue();
  }

  group('a sound stream of mine', () {
    test('goes out once the server said yes, and only then', () async {
      await stream();
      expect(gateway.sent.single.$1, 'stream_sound');
      expect(gateway.sent.single.$2, {'title': 'Spotify'});
      // My hand went up meanwhile: no answer yet.
      gateway.tell(null);
      await pumpEventQueue();
      expect(sound.calls, isEmpty);

      gateway.tell(_granted);
      await pumpEventQueue();
      expect(sound.calls, ['start $_spotify']);
      final track = room.localParticipant.music!.track;
      expect(track.source, lk.TrackSource.screenShareAudio);
      expect(voice.error, isNull);

      await voice.stopSound();
      expect(room.localParticipant.music, isNull);
      expect(sound.calls.last, 'stop');
      expect(gateway.sent.last.$1, 'stop_sound');
      gateway.tell(null);
      expect(voice.error, isNull);
    });

    test('is dropped when the server refuses', () async {
      await stream((app: null, title: null));
      gateway.hear('error', {
        'code': 'not_allowed',
        'message': '',
        'problem': {'key': 'sound_stream_taken', 'by': 'Max'},
      });
      expect(voice.streamingSound, isFalse);
      expect(voice.error, contains('Max'));
      expect(sound.calls, isEmpty);

      // The error was about something else, and the yes comes after it.
      gateway.tell(_granted);
      await pumpEventQueue();
      expect(sound.calls, isEmpty);
      expect(gateway.sent.last.$1, 'stop_sound');
    });

    test('ends with the right to it', () async {
      await stream();
      gateway.tell(_granted);
      await pumpEventQueue();
      gateway.tell(null);
      await pumpEventQueue();
      expect(voice.streamingSound, isFalse);
      expect(voice.error, isNotNull);
      expect(room.localParticipant.music, isNull);
      expect(sound.calls.last, 'stop');

      voice.streamSound((app: _spotify, title: null));
      gateway
        ..tell(_granted)
        ..manage(false)
        ..hear('channel_updated', {
          'channel': {'id': 'lobby'},
        });
      await pumpEventQueue();
      expect(voice.streamingSound, isFalse);
      expect(gateway.sent.last.$1, 'stop_sound');
    });

    test('stops on leaving, also halfway into starting', () async {
      await stream();
      sound.gate = Completer();
      gateway.tell(_granted);
      await pumpEventQueue();
      voice.leave();
      sound.gate!.complete();
      await pumpEventQueue();
      expect(sound.calls, ['start $_spotify', 'stop']);
      expect(room.localParticipant.music, isNull);
      expect(voice.streamingSound, isFalse);
    });

    test('says so when there is nothing to record with', () async {
      sound.works = false;
      await stream();
      gateway.tell(_granted);
      await pumpEventQueue();
      expect(voice.streamingSound, isFalse);
      expect(voice.error, isNotNull);
      expect(gateway.sent.last.$1, 'stop_sound');
    });

    test('ends with its program', () async {
      await stream();
      gateway.tell(_granted);
      await pumpEventQueue();
      sound.onEnded!();
      await pumpEventQueue();
      expect(voice.streamingSound, isFalse);
      expect(room.localParticipant.music, isNull);
      expect(gateway.sent.last.$1, 'stop_sound');
    });

    test('comes back after a lost connection', () async {
      await stream();
      gateway.tell(_granted);
      await pumpEventQueue();
      gateway
        ..status = GatewayStatus.offline
        ..notifyListeners();
      expect(sound.calls.last, 'stop');
      expect(voice.streamingSound, isTrue);

      gateway
        ..status = GatewayStatus.ready
        ..hear('ready', {});
      gateway.hear('voice_granted', {
        'channel': 'lobby',
        'livekit_url': '',
        'token': '',
        'peers': <dynamic>[],
        'sound': true,
      });
      await pumpEventQueue();
      room = _Room();
      await voice.arrive(room);
      expect(gateway.sent.last.$1, 'stream_sound');
      gateway.tell(_granted);
      await pumpEventQueue();
      expect(sound.calls.last, 'start $_spotify');
      expect(room.localParticipant.music, isNotNull);
    });
  });

  group('a sound stream mixed into the microphone', () {
    const mixed = MethodChannel('net.wiseless.wisetalk/screen_sound');
    late bool allowed;
    late List<bool> voiceOn;

    setUp(() {
      allowed = true;
      voiceOn = [];
      messenger
        ..setMockMethodCallHandler(mixed, (call) async {
          if (call.method == 'microphone') {
            voiceOn.add((call.arguments as Map)['on'] as bool);
          }
          return null;
        })
        ..setMockMethodCallHandler(
          const MethodChannel('FlutterWebRTC.Method'),
          (call) => switch (call.method) {
            'getUserMedia' when !allowed => throw PlatformException(code: '1'),
            'getUserMedia' => Future.value({
              'streamId': 's',
              'audioTracks': [
                {'id': 'mic', 'label': '', 'kind': 'audio', 'enabled': true},
              ],
              'videoTracks': <dynamic>[],
            }),
            'frameCryptorFactoryCreateKeyProvider' => Completer<Never>().future,
            _ => null,
          },
        );
      addTearDown(() => messenger.setMockMethodCallHandler(mixed, null));
      sound.intoMicrophone = true;
    });

    test('goes out alone, without the voice, while muted', () async {
      await stream();
      gateway.tell(_granted);
      await pumpEventQueue();
      expect(sound.calls, ['start $_spotify']);
      expect(voiceOn, [false]);
      expect(
        room.localParticipant.music!.track.source,
        lk.TrackSource.screenShareAudio,
      );
      expect(voice.error, isNull);

      sound.onEnded!(quit: false);
      await pumpEventQueue();
      expect(voice.error, texts.soundEnded);
      expect(room.localParticipant.music, isNull);
      expect(sound.calls.last, 'stop');
    });

    test('says so when there is no microphone to carry it', () async {
      allowed = false;
      await stream();
      gateway.tell(_granted);
      await pumpEventQueue();
      expect(voice.streamingSound, isFalse);
      expect(voice.error, texts.soundFailed);
      expect(gateway.sent.last.$1, 'stop_sound');
    });
  });

  test('only who manages the channel, on a server that knows it', () async {
    voice.join('lobby', muted: true);
    await arrive();
    expect(voice.canStreamSound, soundStreamAvailable);
    gateway.manage(false);
    expect(voice.canStreamSound, isFalse);
    gateway.manage(true);
    voice.leave();
    voice.join('lobby', muted: true);
    await arrive(sounds: false);
    expect(voice.canStreamSound, isFalse);
  });

  test('the stream and the voice have volumes of their own', () {
    final person = Participant.fromJson(_person('fox', _granted));
    expect(person.sound!.title, 'Spotify');
    expect(Participant.fromJson(_person('fox', null)).sound, isNull);
    final preferences = Preferences(MemorySecrets());
    preferences.volumes[personKey(person)] = 1.5;
    preferences.streamVolumes[personKey(person)] = 0.2;
    expect(preferences.volumeOf(person), 1.5);
    expect(preferences.streamVolumeOf(person), 0.2);
    preferences.silencedStreams.add(personKey(person));
    expect(preferences.volumeOf(person), 1.5);
    expect(preferences.streamVolumeOf(person), 0);
  });

  test('Windows records one program from build 19041 on', () {
    bool records(String build) =>
        recordsWindowsApps('"Windows 10 Pro" 10.0 (Build $build)');
    expect(records('18363'), isFalse);
    expect(records('19041'), isTrue);
    expect(records('26100'), isTrue);
  });

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: themeFor(Brightness.dark),
      home: Scaffold(body: child),
    ),
  );

  testWidgets('the strip: everybody sees who and what, I can stop mine', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Participant person(String session, String? title) =>
        Participant.fromJson(_person(session, {'title': ?title, 'since': 1}));
    await show(
      tester,
      SoundStrip(voice: voice, person: person('fox', 'A song ' * 8)),
    );
    expect(find.text('fox is streaming sound'), findsOneWidget);
    expect(find.text('Stop'), findsNothing);
    // It comes inside the voice: nothing to turn down apart.
    expect(find.byType(Slider), findsNothing);

    await tester.runAsync(stream);
    await show(tester, SoundStrip(voice: voice, person: person('mine', null)));
    expect(find.text('You are streaming sound'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(voice.streamingSound, isFalse);
    expect(gateway.sent.last.$1, 'stop_sound');
  });

  testWidgets("it is in the channel's menu, for who may", (tester) async {
    final chats = Chats(gateway, gateway.device, account: null);
    addTearDown(chats.dispose);
    final table = GameTable(gateway, voice);
    addTearDown(table.dispose);
    final manager = Manager(
      gateway: gateway,
      voice: voice,
      chats: chats,
      table: table,
      preferences: voice.preferences,
      toast: (_) {},
      openSettings: () {},
    );
    Future<void> open() async {
      await show(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => manager.channelMenu(
              context,
              Offset.zero,
              gateway.channels.single,
            ),
            child: const Text('menu'),
          ),
        ),
      );
      await tester.tap(find.text('menu'));
      await tester.pumpAndSettle();
    }

    await tester.runAsync(() async {
      voice.join('lobby', muted: true);
      await arrive();
    });
    await open();
    expect(find.text('Stream Sound…'), findsOneWidget);
    await tester.tapAt(const Offset(790, 590));
    await tester.pumpAndSettle();
    gateway.manage(false);
    await open();
    expect(find.text('Leave'), findsOneWidget);
    expect(find.text('Stream Sound…'), findsNothing);
  }, skip: !soundStreamAvailable);

  testWidgets('the picker follows what plays and keeps the choice', (
    tester,
  ) async {
    var apps = [SoundApp(id: _spotify, name: 'Spotify\n${'y' * 80}')];
    SoundChoice? choice;
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => choice = await showSettingsSheet<SoundChoice>(
            context,
            builder: (_) => SoundStreamDialog(apps: () async => apps),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Spotify'));
    // Between two songs, while another program starts.
    apps = const [SoundApp(id: 'mpv/mpv', name: 'mpv')];
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('mpv'), findsOneWidget);
    await tester.tap(find.text('Stream'));
    await tester.pumpAndSettle();
    expect(choice, (app: _spotify, title: 'Spotify ${'y' * 52}'));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Everything but Wisetalk'));
    await tester.enterText(find.byType(TextField), ' Radio ');
    await tester.pump();
    await tester.tap(find.text('Stream'));
    await tester.pumpAndSettle();
    expect(choice, (app: null, title: 'Radio'));
  });
}
