// A call whose media server went away for a moment: LiveKit then publishes our
// tracks again, and has none of them on its list until it has.

// The events of a room come from inside livekit_client alone.
// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';
import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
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
    allow('VIEW | SPEAK | VIDEO');
  }

  void allow(String permissions) => channels = [
    ChannelView(
      channel: const Channel(
        id: 'lobby',
        name: 'lobby',
        position: 0,
        audio: AudioQuality(bitrate: 64000, stereo: false),
      ),
      locked: false,
      permissions: permissions,
      participants: [],
    ),
  ];

  @override
  Stream<GatewayEvent> get events => const Stream.empty();

  @override
  void send(String type, [Object? data]) {}
}

class _Source extends Fake implements rtc.MediaStreamTrack {
  @override
  String get id => 'source';
}

mixin _Track on Fake implements lk.LocalTrack {
  bool stopped = false;

  @override
  final rtc.MediaStreamTrack mediaStreamTrack = _Source();

  @override
  bool muted = false;

  @override
  Future<bool> stop() async => stopped = true;

  @override
  Future<bool> mute({bool stopOnMute = true}) async => muted = true;

  @override
  Future<bool> unmute({bool stopOnMute = true}) async {
    muted = false;
    return true;
  }

  @override
  Future<void> stopMonitor() async {}
}

class _Microphone extends Fake with _Track implements lk.LocalAudioTrack {
  @override
  lk.TrackSource get source => lk.TrackSource.microphone;
}

class _Picture extends Fake with _Track implements lk.LocalVideoTrack {
  _Picture(this.source);

  @override
  final lk.TrackSource source;
}

class _Publication extends Fake
    implements lk.LocalTrackPublication<lk.LocalTrack> {
  _Publication(this.sid, this.track);

  @override
  final String sid;

  @override
  final _Track track;

  @override
  lk.TrackSource get source => track.source;

  @override
  bool get muted => track.muted;

  @override
  Future<void> mute({bool stopOnMute = true}) =>
      track.mute(stopOnMute: stopOnMute);

  @override
  Future<void> unmute({bool stopOnMute = true}) =>
      track.unmute(stopOnMute: stopOnMute);
}

class _Local extends Fake implements lk.LocalParticipant {
  _Local(this._room);

  final _Room _room;
  final out = <String, _Publication>{};

  @override
  String get identity => 'mine';

  @override
  String get name => 'owl';

  @override
  Map<String, lk.LocalTrackPublication<lk.LocalTrack>> get trackPublications =>
      out;

  @override
  lk.LocalTrackPublication<lk.LocalTrack>? getTrackPublicationBySource(
    lk.TrackSource source,
  ) => out.values.where((p) => p.source == source).firstOrNull;

  bool _on(lk.TrackSource source) =>
      !(getTrackPublicationBySource(source)?.muted ?? true);

  @override
  bool isMicrophoneEnabled() => _on(lk.TrackSource.microphone);

  @override
  bool isCameraEnabled() => _on(lk.TrackSource.camera);

  @override
  bool isScreenShareEnabled() => _on(lk.TrackSource.screenShareVideo);

  @override
  Future<void> removePublishedTrack(String sid, {bool notify = true}) async {
    final publication = out.remove(sid);
    if (publication == null) return;
    await publication.track.stop();
    _room.events.emit(
      lk.LocalTrackUnpublishedEvent(
        participant: this,
        publication: publication,
      ),
    );
  }

  void publish(String sid, _Track track) {
    final publication = out[sid] = _Publication(sid, track);
    _room.events.emit(
      lk.LocalTrackPublishedEvent(participant: this, publication: publication),
    );
  }

  /// As LiveKit gives up on a track it could not publish again.
  void lose(_Publication publication) => _room.events.emit(
    lk.LocalTrackUnpublishedEvent(participant: this, publication: publication),
  );
}

class _Room extends Fake implements lk.Room {
  @override
  final events = lk.EventsEmitter<lk.RoomEvent>();

  @override
  late final _Local localParticipant = _Local(this);

  @override
  lk.EventsListener<lk.RoomEvent> createListener({bool synchronized = false}) =>
      lk.EventsListener(events);

  @override
  UnmodifiableMapView<String, lk.RemoteParticipant> get remoteParticipants =>
      UnmodifiableMapView(const {});

  @override
  Future<void> disconnect() async {}

  @override
  Future<bool> dispose() async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => RustLib.init());

  late _Gateway gateway;
  late Preferences preferences;
  late Voice voice;
  late _Room room;
  late _Microphone microphone;
  late _Picture camera;

  setUp(() async {
    gateway = _Gateway();
    preferences = Preferences(MemorySecrets())..cues = false;
    voice = Voice(gateway, preferences);
    addTearDown(() {
      voice.dispose();
      gateway.dispose();
    });
    voice.join('lobby');
    room = _Room();
    voice.watchRoom(room);
    await voice.arrive(room);
    // There is no device to publish from.
    voice
      ..muted = false
      ..error = null
      ..camera = true;
    room.localParticipant
      ..publish('mic-1', microphone = _Microphone())
      ..publish('cam-1', camera = _Picture(lk.TrackSource.camera));
    await pumpEventQueue();
  });

  /// The connection is new: LiveKit has our tracks in hand, and nothing out.
  void reconnecting() {
    room.events.emit(const lk.RoomReconnectingEvent());
    room.localParticipant.out.clear();
  }

  Future<void> again({bool mic = true, bool cam = true}) async {
    if (mic) room.localParticipant.publish('mic-2', microphone);
    if (cam) room.localParticipant.publish('cam-2', camera);
    await pumpEventQueue();
  }

  test('everything goes on as it was', () async {
    voice.speakers.set(['s1']);
    reconnecting();
    await pumpEventQueue();
    expect(voice.speakers.now, isEmpty);
    await again();
    expect((voice.muted, voice.camera), (false, true));
    expect((microphone.stopped, camera.stopped), (false, false));
    expect(microphone.muted, isFalse);
    // Once, not once for each time it was published.
    expect(voice.tiles.map((t) => t.id), ['cam-2']);
  });

  test('what I turn off meanwhile closes at once and stays away', () async {
    reconnecting();
    await voice.toggleMute();
    await voice.toggleCamera();
    expect((microphone.stopped, camera.stopped), (true, true));
    expect((voice.muted, voice.camera), (true, false));
    expect(voice.tiles, isEmpty);
    await again();
    expect(room.localParticipant.out, isEmpty);
    expect((voice.muted, voice.camera), (true, false));
    expect(voice.tiles, isEmpty);
  });

  test('the talk key let go meanwhile closes the microphone', () async {
    preferences.pushToTalk = true;
    voice.talk(true);
    await pumpEventQueue();
    expect(microphone.muted, isFalse);
    reconnecting();
    voice.talk(false, atOnce: true);
    await pumpEventQueue();
    expect(microphone.muted, isTrue);
    await again();
    expect(microphone.muted, isTrue);
  });

  test('leaving meanwhile leaves nothing open', () async {
    reconnecting();
    voice.leave();
    await pumpEventQueue();
    expect((microphone.stopped, camera.stopped), (true, true));
  });

  test('a microphone that did not get out again shows off', () async {
    final lost = room.localParticipant.out['mic-1']!;
    reconnecting();
    await again(mic: false);
    room.localParticipant.lose(lost);
    await pumpEventQueue();
    expect(voice.muted, isTrue);
    expect(microphone.stopped, isTrue);
    expect(voice.camera, isTrue);
  });

  test('the right to speak taken and given back leaves it off', () async {
    gateway.allow('VIEW | VIDEO');
    // What the media server does then.
    await room.localParticipant.removePublishedTrack('mic-1');
    await pumpEventQueue();
    expect(voice.canSpeak, isFalse);
    gateway.allow('VIEW | SPEAK | VIDEO');
    expect(voice.canSpeak, isTrue);
    expect(voice.muted, isTrue);
  });

  test('my own changes are not taken for a loss', () async {
    await voice.toggleCamera();
    await pumpEventQueue();
    expect((voice.muted, voice.camera), (false, false));
    expect(voice.tiles, isEmpty);
  });
}
