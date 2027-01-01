// Voice in a channel: a LiveKit room with end-to-end encrypted media and
// the call key handling around it, the same as the web client's
// lib/voice.svelte.ts so the two hear each other.
//
// Every participant's media is encrypted with one call key per channel. The
// first person in an empty channel makes it. After that the "leader" (the
// smallest session id) seals the key for each newcomer, and when someone
// leaves the leader rotates it for everyone still there. When nobody hands
// out a key, as after everyone lost the connection at once, those who wait
// make one themselves, and [newerKey] settles which key stays. The server
// only relays sealed envelopes.
//
// Two things differ from LiveKit's defaults to match the browser: the key
// is stretched with HKDF (the web client hands LiveKit raw key material),
// and the key slot (epoch % 16) is set explicitly, since LiveKit's shared
// key mode would start every new track on slot 0.

import 'dart:async';
import 'dart:convert';

import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState, WidgetsBinding;
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/livekit_client.dart' as lk;

import '../l10n/app_localizations.dart';
import '../src/rust/api/call.dart';
import '../src/rust/api/memory.dart';
import '../src/rust/api/screen_sound.dart';
import '../src/rust/api/sound.dart';
import '../src/rust/api/voice.dart';
import 'app_sound.dart';
import 'app_window.dart' show isDesktop;
import 'call_service.dart';
import 'gateway.dart';
import 'input_filters.dart';
import 'language.dart';
import 'link.dart';
import 'link_stats.dart';
import 'native_tracks.dart';
import 'portal_screen.dart';
import 'preferences.dart';
import 'problem.dart';
import 'protocol.dart';
import 'screen_sound.dart';
import 'shortcuts.dart';
import 'sounds.dart';
import 'speakers.dart';
import 'stay_connected.dart' show awayFrom;
import 'stereo_audio.dart';
import 'trust.dart';
import 'voice_cleaner.dart';

/// LiveKit keeps this many keys; our key epoch picks the slot.
const _keyringSize = 16;

/// How long someone without the call key waits before it is their turn to
/// make one.
const _keyWait = Duration(seconds: 5);

/// Whether [a] replaces [b]: everyone picks the same one, in whatever order
/// the keys come. The web client compares the bytes as this same text.
bool newerKey(CallKey a, CallKey b) => a.epoch == b.epoch
    ? a.bytes.join(',').compareTo(b.bytes.join(',')) > 0
    : a.epoch > b.epoch;

/// LiveKit's key provider with HKDF, and every track on the current slot.
class _CallKeyProvider extends lk.BaseKeyProvider {
  _CallKeyProvider(super.keyProvider, super.options);

  int slot = 0;

  static Future<_CallKeyProvider> create() async {
    final options = rtc.KeyProviderOptions(
      sharedKey: true,
      ratchetSalt: Uint8List.fromList(lk.defaultRatchetSalt.codeUnits),
      uncryptedMagicBytes: Uint8List.fromList(lk.defaultMagicBytes.codeUnits),
      // We never ratchet: keys rotate through the gateway instead.
      ratchetWindowSize: 0,
      keyRingSize: _keyringSize,
      keyDerivationAlgorithm: rtc.KeyDerivationAlgorithm.kHKDF,
    );
    return _CallKeyProvider(
      await rtc.frameCryptorFactory.createDefaultKeyProvider(options),
      options,
    );
  }

  Future<void> use(CallKey key) async {
    slot = key.epoch % _keyringSize;
    await keyProvider.setSharedKey(key: key.bytes, index: slot);
  }

  @override
  int getLatestIndex(String participantId) => slot;
}

enum VoiceState { idle, joining, waitingForKey, connected }

/// A camera or screen share on screen.
class VideoTile {
  const VideoTile({
    required this.id,
    required this.session,
    required this.name,
    required this.screen,
    required this.local,
    required this.track,
  });

  /// Track sid, stable while the track lives.
  final String id;

  /// Session id of the participant, the LiveKit identity.
  final String session;
  final String name;
  final bool screen;
  final bool local;
  final lk.VideoTrack track;
}

/// What a screen share is tuned for. Text needs sharp frames but few of
/// them; motion needs many, and costs both ends more.
enum ScreenQuality {
  text(
    lk.VideoParameters(
      dimensions: lk.VideoDimensionsPresets.h1080_169,
      encoding: lk.VideoEncoding(maxBitrate: 1500 * 1000, maxFramerate: 5),
    ),
    lk.DegradationPreference.maintainResolution,
  ),
  // A desktop is captured at its own size, often above 1080p: motion is held
  // to that (see [holdTo1080p]). Short of bitrate or processor, it gives up
  // more pixels and keeps its frames.
  motion(
    lk.VideoParametersPresets.screenShareH1080FPS30,
    lk.DegradationPreference.maintainFramerate,
  );

  const ScreenQuality(this.parameters, this.degradation);

  final lk.VideoParameters parameters;
  final lk.DegradationPreference degradation;

  /// The encoder's limits. Left out, livekit_client picks them by the
  /// requested size: 15 frames and 2.5 Mbit/s for either choice (WLK-68).
  lk.VideoPublishOptions publish(lk.VideoPublishOptions defaults) =>
      defaults.copyWith(
        screenShareEncoding: parameters.encoding,
        degradationPreference: degradation,
      );
}

/// Has the encoder send a picture of [width] by [height] no larger than 1080p,
/// whichever way it is turned. [published] has the scale of every layer as
/// livekit_client chose it for a 1080p picture, which it takes each screen for.
/// Whether anything changed in [encodings].
@visibleForTesting
bool holdTo1080p(
  List<rtc.RTCRtpEncoding> encodings,
  List<double> published, {
  required int width,
  required int height,
}) {
  final over = max(
    1.0,
    max(max(width, height) / 1920, min(width, height) / 1080),
  );
  var changed = false;
  for (final (i, encoding) in encodings.indexed) {
    final wanted = published[i] * over;
    if (((encoding.scaleResolutionDownBy ?? 1) - wanted).abs() < 0.01) continue;
    encoding.scaleResolutionDownBy = wanted;
    changed = true;
  }
  return changed;
}

/// Whether a screen share can carry its sound. On Windows libwebrtc records
/// just the shared window's app, or for a whole screen everything but
/// Wisetalk, so the call's voices stay out. On Android ScreenSound.kt
/// records everything the phone plays but Wisetalk. On Linux libwebrtc
/// records the speakers, the call included, so the Rust side mixes every
/// other app's sound and hands the plugin that instead (screen_sound.rs).
/// On macOS it records nothing, and ScreenSound.swift does what ScreenSound.kt
/// does: the shared window's app, or everything but Wisetalk.
bool get screenSoundAvailable =>
    Platform.isWindows ||
    Platform.isAndroid ||
    Platform.isLinux ||
    (Platform.isMacOS && recordsMacSound(Platform.operatingSystemVersion));

/// Whether this macOS lets an app record the others' sound: 13 and newer do.
/// [version] as Dart tells it, `Version 14.5 (Build 23F79)`.
@visibleForTesting
bool recordsMacSound(String version) {
  final major = RegExp(r'\d+').firstMatch(version)?.group(0);
  return major != null && int.parse(major) >= 13;
}

/// Whether this computer can stream the sound of a program without a picture.
bool get soundStreamAvailable =>
    isDesktop &&
    screenSoundAvailable &&
    (!Platform.isWindows ||
        recordsWindowsApps(Platform.operatingSystemVersion));

/// Whether this Windows records one program apart: 10 2004 (build 19041) and
/// newer do. [version] as Dart tells it, `"Windows 11 Pro" 10.0 (Build 26100)`.
@visibleForTesting
bool recordsWindowsApps(String version) {
  final build = RegExp(r'Build (\d+)').firstMatch(version)?.group(1);
  return build != null && int.parse(build) >= 19041;
}

/// Screen sound is music and films more than speech: no pauses in the quiet
/// parts (DTX), a music bitrate. Mono: LiveKit's Flutter SDK publishes no
/// stereo, and the Windows and Android captures mix down to one channel.
const _screenSound = lk.AudioPublishOptions(
  name: 'screen_audio',
  encoding: lk.AudioEncoding.presetMusicHighQuality,
  dtx: false,
);

/// A sound stream is all there is to hear in it: stereo (see [StereoAudio]),
/// at what the web client sends. The name says nothing of the program: LiveKit
/// sees it.
const _streamedSound = lk.AudioPublishOptions(
  name: 'app_audio',
  encoding: lk.AudioEncoding(maxBitrate: 192 * 1000),
  dtx: false,
);

/// What to stream: a program, or everything but Wisetalk without one, and what
/// to call it.
typedef SoundChoice = ({String? app, String? title});

/// A sound stream of ours, from asking the server for it until it is over.
class _Streaming {
  _Streaming(this.choice);

  final SoundChoice choice;
  bool asked = false;

  /// The server said yes.
  bool granted = false;
}

/// The device with this [id], or the one [byDefault] when it isn't there.
@visibleForTesting
lk.MediaDevice? pickDevice(
  List<lk.MediaDevice> devices,
  String? id, {
  String? byDefault,
}) {
  lk.MediaDevice? find(String? id) =>
      devices.where((d) => d.deviceId == id).firstOrNull;
  return find(id) ?? find(byDefault);
}

/// The tick a shortcut is expected to end with, played before the action
/// finishes (see [Voice.perform]). Away, the microphone is off already:
/// turning it on comes back; a server mute refuses it.
@visibleForTesting
Cue expectedCue(
  CallAction action, {
  required bool away,
  required bool muted,
  required bool serverMuted,
}) => switch (action) {
  CallAction.toggleAway => away ? Cue.back : Cue.away,
  CallAction.mute => Cue.mute,
  CallAction.toggleMute when away => Cue.back,
  CallAction.toggleMute when !muted => Cue.mute,
  CallAction.unmute when away => Cue.back,
  CallAction.toggleMute ||
  CallAction.unmute ||
  CallAction.talk => serverMuted ? Cue.mute : Cue.unmute,
};

/// The sleepy owl's cue when [participant], someone in my call, steps away
/// or comes back (WLK-42); `null` for any other update. [away] holds who is
/// away and is kept up to date. Nothing for [me]: I know my own Away.
@visibleForTesting
Cue? awayCue(Set<String> away, Participant participant, {required String? me}) {
  if (participant.session == me) return null;
  if (participant.away == away.contains(participant.session)) return null;
  if (participant.away) {
    away.add(participant.session);
    return Cue.asleep;
  }
  away.remove(participant.session);
  return Cue.awake;
}

/// The soft hoot when [participant], someone in my call, raises a hand;
/// `null` for any other update. [raised] holds whose hands are up and is kept
/// up to date. Nothing for [me].
@visibleForTesting
Cue? handCue(
  Set<String> raised,
  Participant participant, {
  required String? me,
}) {
  if (participant.session == me) return null;
  if (participant.handRaisedAt == null) {
    raised.remove(participant.session);
    return null;
  }
  return raised.add(participant.session) ? Cue.hand : null;
}

class Voice extends ChangeNotifier {
  Voice(this.gateway, this.preferences, {this.trust, AppSound? appSound})
    : _appSound = appSound ?? AppSound() {
    _appSound.onEnded = _appQuit;
    _cleaner.onFailed = _cleaningFailed;
    _audio.onNegotiated = _keepProcessing;
    _subscription = gateway.events.listen(_onEvent);
    gateway.addListener(_gatewayChanged);
    _applied = _deviceChoices;
    preferences.addListener(_preferencesChanged);
    if (Platform.isAndroid) {
      _lifecycle = AppLifecycleListener(onStateChange: _sightChanged);
    }
    if (Platform.isWindows) {
      _deviceChanges = lk.Hardware.instance.onDeviceChange.stream.listen((_) {
        _settle?.cancel();
        _settle = Timer(
          const Duration(seconds: 1),
          () => unawaited(_reselectDevices()),
        );
      });
    }
    unawaited(_applyOutput());
  }

  final Gateway gateway;
  final Preferences preferences;

  /// Device keys of the people in my call (WLK-18); none in tests.
  final KeyWatch? trust;

  /// Whether this person's device key changed since I last met them.
  bool keyChanged(Participant p) => trust?.changed.contains(p.session) ?? false;

  void _reviewKeys(Iterable<Participant> participants) {
    final trust = this.trust;
    if (trust == null) return;
    unawaited(
      trust.review(participants, gateway.sessionId, gateway.nameOf).then((
        changed,
      ) {
        if (changed) notifyListeners();
      }),
    );
  }

  /// What the microphone was published with, to notice a change.
  ({String? microphone, bool processing, AudioQuality quality})? _published;
  final _audio = StereoAudio();
  final _cleaner = VoiceCleaner();
  final _service = CallService();

  /// Android and macOS: the screen's sound, mixed into what the microphone
  /// records (see [_mixedSoundFollows]); whether it runs.
  final _mixedSound = ScreenSound();
  bool _mixedSoundOn = false;

  /// What I stream, or am about to: kept over a lost connection, to go on
  /// once back in the channel.
  _Streaming? _streaming;
  final AppSound _appSound;

  /// Wayland: what the person picked in the system's dialog.
  late final _portal = PortalScreen(
    onEnded: ({required failed}) {
      if (failed) error = _texts.voiceScreenUnavailable;
      unawaited(stopScreen());
    },
  );
  late final StreamSubscription<GatewayEvent> _subscription;

  String? channel;
  VoiceState state = VoiceState.idle;
  bool muted = false;
  bool serverMuted = false;

  /// The rules of a game keep the microphone closed, see [hush].
  bool hushed = false;

  /// Stepped away (ADR-0026): the microphone off and nobody heard. We
  /// unsubscribe from everyone's sound rather than turn it down, so none of
  /// it is received or decoded. Goes along to the next channel; Leave ends
  /// it.
  bool away = false;

  /// Whoever turned our microphone off, it stays off until we turn it on
  /// ourselves, in every channel we go to. [muted] is also set where we may
  /// only listen, without a working microphone and while away.
  bool _keepMuted = false;

  /// `set_away` sent and not answered yet. Servers before 1.7.0 can't read
  /// it and answer with a protocol_mismatch error instead.
  bool _awayAsked = false;

  /// This server can't show others that we stepped away: Away still works
  /// here, only nobody sees it.
  bool _awayUnsupported = false;

  /// The server knows raised hands; those up to 1.12 don't.
  bool hands = false;

  /// The server knows sound streams; those before 2.0 don't.
  bool soundStreams = false;

  /// Who is talking right now. Changes don't go through [notifyListeners].
  final speakers = Speakers();

  /// Session ids whose microphone is off or missing.
  Set<String> micOff = {};
  String? error;

  /// Our account is in a call on another device: (channel here, channel there).
  (String, String)? elsewhere;

  bool camera = false;
  bool screen = false;

  /// Cameras and screen shares, in the order they appeared.
  List<VideoTile> tiles = const [];

  /// Everyone's connection quality in the call, ours too. Changes don't go
  /// through [notifyListeners]: only the icons showing them rebuild.
  final qualities = Qualities();

  /// Our ping, loss and bitrate, measured while something shows them.
  late final link = LinkMonitor(_sampleLink);

  lk.Room? _room;

  /// My tracks that are out. After a full reconnect LiveKit publishes them
  /// again, and has none of them on its own list until then.
  final Set<lk.LocalTrack> _mine = {};

  /// Turned off in that moment, so they must not come back.
  final Set<lk.LocalTrack> _unwanted = {};

  /// Publications, by sid, that go because we say so.
  final Set<String> _taken = {};

  lk.LocalTrack? _held(lk.TrackSource source) =>
      _mine.where((t) => t.source == source).firstOrNull;

  lk.EventsListener<lk.RoomEvent>? _roomEvents;
  _CallKeyProvider? _keys;
  CallKey? _key;
  Timer? _keyTimer;

  /// The server gave us the seat in [channel]. A key that comes before it was
  /// for a seat we lost, and comes again with the new one.
  bool _granted = false;

  @visibleForTesting
  CallKey? get key => _key;

  /// Bumped on every leave, so a join still connecting knows it's over.
  int _attempt = 0;
  bool _disposed = false;

  /// On the way back into [channel] after the connection dropped mid-call
  /// (WLK-62). The server takes a dropped connection out of its channel,
  /// and the others stop sending it keys, so the seat is asked for again
  /// once the gateway is back. Shown as joining.
  bool _returning = false;

  /// `join_voice` for the way back is sent and not answered yet.
  bool _asked = false;

  /// The microphone was off before the drop, or a link brought us in: it
  /// stays off once we're there.
  bool _stayMuted = false;

  /// How [channel] was asked for, to ask the same way again: with the
  /// microphone off, with an invitation's key.
  ({bool muted, String? invite}) _entry = (muted: false, invite: null);

  /// Android takes the camera from an app out of sight: the call service
  /// has no camera type, and a camera on behind a dark screen shows nobody
  /// anything (WLK-64). It goes off on the way out and back on on the way
  /// in, as in Telegram.
  AppLifecycleListener? _lifecycle;
  bool _cameraWhenBack = false;

  void _sightChanged(AppLifecycleState sight) {
    if (awayFrom(sight)) {
      if (!camera) return;
      _cameraWhenBack = true;
      unawaited(toggleCamera());
    } else if (_cameraWhenBack) {
      _cameraWhenBack = false;
      if (!camera && state == VoiceState.connected) unawaited(toggleCamera());
    }
  }

  /// Times in a row the room was lost while the gateway held: a few tries
  /// back, then the call ends as it did before.
  int _retries = 0;
  static const _maxRetries = 3;
  DateTime? _connectedAt;
  Timer? _retry;

  void join(
    String id, {
    bool takeOver = false,
    bool muted = false,
    String? invite,
  }) {
    if (channel == id) return;
    _hangUp();
    _entry = (muted: muted, invite: invite);
    _keepMuted |= muted;
    _stayMuted = muted;
    _retries = 0;
    channel = id;
    state = VoiceState.joining;
    error = null;
    elsewhere = null;
    _askForSeat(takeOver: takeOver);
    // The model loads while the room connects.
    if (!_keepMuted) unawaited(_cleaner.use(preferences.processing));
    notifyListeners();
  }

  void _askForSeat({bool takeOver = false}) => gateway.send('join_voice', {
    'channel': channel,
    'invite': ?_entry.invite,
    if (takeOver) 'take_over': true,
  });

  void takeOver() {
    final asked = elsewhere;
    if (asked == null) return;
    join(asked.$1, takeOver: true, muted: _entry.muted, invite: _entry.invite);
  }

  void leave() {
    away = false;
    _hangUp();
  }

  /// Out of the call, but not back from away.
  void _hangUp() {
    if (channel == null) return;
    gateway.send('leave_voice');
    _reset();
  }

  /// A moderator took us to another channel: the server moved the seat
  /// already and its grant follows, so nothing is asked. The call service
  /// keeps running, see [_suspend].
  void _follow(String to) {
    // Off for whatever reason: a microphone never comes on by somebody
    // else's hand.
    if (!away) _keepMuted |= muted || _stayMuted;
    error = null;
    _reset(keepService: true);
    _retries = 0;
    _entry = (muted: false, invite: null);
    channel = to;
    state = VoiceState.joining;
    notifyListeners();
  }

  void _gatewayChanged() {
    if (channel == null) return;
    if (gateway.ended != null) {
      _reset();
    } else if (gateway.status != GatewayStatus.ready &&
        !(_returning && _room == null)) {
      _suspend();
    }
  }

  /// Drops the room but keeps the channel, to come back to it with
  /// [_comeBackIn]. Android's call service keeps running meanwhile: it
  /// could not start again from the background.
  void _suspend() {
    final id = channel;
    if (id == null) return;
    final wasMuted = muted || _stayMuted;
    final streaming = _streaming;
    _reset(keepService: true);
    if (streaming != null) _streaming = _Streaming(streaming.choice);
    channel = id;
    state = VoiceState.joining;
    _returning = true;
    _stayMuted = wasMuted;
    notifyListeners();
  }

  /// Asks for the seat again, once the gateway can carry the request.
  void _comeBackIn() {
    if (!_returning || _asked || channel == null) return;
    if (gateway.status != GatewayStatus.ready || _room != null) return;
    _asked = true;
    _askForSeat();
  }

  /// The room fell apart while the gateway held, or never came together
  /// on the way back: try again a little later, a few times.
  void _roomLost() {
    final since = _connectedAt;
    if (since != null &&
        DateTime.now().difference(since) > const Duration(minutes: 1)) {
      _retries = 0;
    }
    if (_retries >= _maxRetries) {
      error = _texts.voiceCannotConnect;
      _hangUp();
      return;
    }
    _retries++;
    _suspend();
    _retry = Timer(Duration(seconds: 1 << _retries), _comeBackIn);
  }

  /// Others in the call who are away, for [awayCue].
  final _awayPeople = <String>{};

  /// Others in the call with a hand up, for [handCue].
  final _raisedPeople = <String>{};

  /// Someone came, went, stepped away or came back: hoot, once we're in
  /// the call ourselves and listening.
  void cue(Cue cue) {
    if (state != VoiceState.connected || away || !preferences.cues) return;
    unawaited(sounds.play(cue, output: preferences.speaker));
  }

  /// Moderators: turns someone's microphone off for everyone, or lets
  /// them speak again. The server checks the right and the rank.
  void serverMute(String session, {required bool muted}) =>
      gateway.send('server_mute', {'session': session, 'muted': muted});

  /// My hand, as the server tells it: a moderator may lower it too.
  bool get handRaised => _participants.any(
    (p) => p.session == gateway.sessionId && p.handRaisedAt != null,
  );

  void toggleHand() {
    if (!hands || state != VoiceState.connected) return;
    gateway.send('set_hand', {'raised': !handRaised});
  }

  /// Moderators: lowers someone's hand.
  void lowerHand(String session) =>
      gateway.send('lower_hand', {'session': session});

  /// Moderators: takes someone from one channel to another; we may be in
  /// neither.
  void movePerson(String session, {required String from, required String to}) =>
      gateway.send('move', {'session': session, 'from': from, 'to': to});

  /// Moderators: takes someone out of the call.
  void kick(String session) => gateway.send('kick', {'session': session});

  /// Whether this channel lets us speak at all.
  bool get canSpeak => gateway.channel(channel ?? '')?.can('SPEAK') ?? true;

  Future<void> toggleMute() async {
    final room = _room;
    if (room == null || hushed) return;
    // Away the microphone is off: turning it on means coming back, to talk
    // and to hear the answer.
    if (away) return _comeBack(unmute: true);
    if (!muted) {
      _keepMuted = true;
      await _microphoneOff();
    } else if (serverMuted) {
      error = _texts.voiceMutedByModerator;
    } else {
      _keepMuted = false;
      muted = false;
      await _publishMicrophone();
    }
    _refreshMicStates();
  }

  /// Turns the microphone on or off, whichever way it is now. Turning it
  /// off while away keeps it off on coming back.
  Future<void> setMicrophone({required bool on}) async {
    if (away && !on) {
      _keepMuted = true;
      return;
    }
    if (on == muted) await toggleMute();
  }

  /// Closes the microphone for a game, or lets it go. It stays published, as
  /// with Push to Talk: whether it is on is still the person's or a
  /// moderator's word, and holds again as soon as the game lets go.
  void hush(bool on) {
    if (hushed == on) return;
    hushed = on;
    // A button turned off under a finger never tells it was let go.
    if (on) talk(false, atOnce: true);
    unawaited(_applyMicrophone());
    notifyListeners();
  }

  /// Push to talk: the key or the button is held, or was a moment ago.
  bool talking = false;
  Timer? _talkEnd;
  static const _talkTail = Duration(milliseconds: 250);

  /// The microphone lets my voice out now.
  bool get _open => !muted && !hushed && (!preferences.pushToTalk || talking);

  /// The talk key or the microphone button went down or up. Never turns on a
  /// microphone that is off. [atOnce] when nobody can tell any more whether it
  /// is held.
  void talk(bool on, {bool atOnce = false}) {
    _talkEnd?.cancel();
    if (on || atOnce) {
      _setTalking(on);
    } else {
      _talkEnd = Timer(_talkTail, () => _setTalking(false));
    }
  }

  void _setTalking(bool on) {
    if (talking == on) return;
    talking = on;
    unawaited(_applyMicrophone());
    notifyListeners();
  }

  /// Opens or closes the microphone that is published, as the mode and the key
  /// say. One at a time: LiveKit ignores an unmute while a mute is under way.
  Future<void> _applyMicrophone() => _applying = _applying.then((_) async {
    try {
      if (_mixedSoundOn) await _mixedSound.microphone(on: _open);
      final microphone = _room?.localParticipant?.getTrackPublicationBySource(
        lk.TrackSource.microphone,
      );
      final held = microphone == null ? _held(lk.TrackSource.microphone) : null;
      // With a sound mixed in the track goes on, and the voice alone is
      // silenced. The capture never stops: starting it takes a moment.
      if (_open || (_mixedSoundOn && !muted)) {
        await microphone?.unmute(stopOnMute: false);
        await held?.unmute(stopOnMute: false);
      } else {
        await microphone?.mute(stopOnMute: false);
        await held?.mute(stopOnMute: false);
      }
    } catch (e) {
      debugPrint('cannot open or close the microphone: $e');
    }
  });
  Future<void> _applying = Future.value();

  /// A shortcut's key went down or up, in the window or anywhere else.
  void shortcut(ShortcutPress press) {
    if (press.action == CallAction.talk) {
      talk(press.down);
    } else if (press.down) {
      unawaited(perform(press.action));
    }
  }

  /// Does what a shortcut asks (ADR-0027) and ticks the outcome, since the
  /// window may be out of sight: away and back, or the microphone off and
  /// on. A refused unmute ticks off.
  Future<void> perform(CallAction action) async {
    if (_room == null || state != VoiceState.connected) return;
    if (hushed && action != CallAction.toggleAway) return;
    // A key both the window and the system catch must not act twice.
    final now = DateTime.now();
    if (_performed case (final last, final at)
        when last == action && now.difference(at) < _sameKey) {
      return;
    }
    _performed = (action, now);
    final wasAway = away;
    // Tick at once: turning the microphone back on publishes it anew, which
    // takes seconds on a Mac while Apple's voice processing starts up. A
    // different outcome (a microphone that fails) ticks again after.
    final expected = expectedCue(
      action,
      away: away,
      muted: muted,
      serverMuted: serverMuted,
    );
    if (preferences.cues) {
      unawaited(sounds.play(expected, output: preferences.speaker));
    }
    switch (action) {
      case CallAction.toggleMute:
        await toggleMute();
      case CallAction.toggleAway:
        await toggleAway();
      case CallAction.mute:
        await setMicrophone(on: false);
      case CallAction.unmute:
        await setMicrophone(on: true);
      case CallAction.talk:
        return;
    }
    final cue = away != wasAway
        ? (away ? Cue.away : Cue.back)
        : (muted ? Cue.mute : Cue.unmute);
    if (preferences.cues && cue != expected) {
      unawaited(sounds.play(cue, output: preferences.speaker));
    }
  }

  /// The last shortcut's action and when, see [perform].
  (CallAction, DateTime)? _performed;
  static const _sameKey = Duration(milliseconds: 300);

  /// Steps away or comes back (ADR-0026).
  Future<void> toggleAway() async {
    if (_room == null || state != VoiceState.connected) return;
    if (away) return _comeBack();
    away = true;
    _tellAway();
    _hearOthers(false);
    if (!muted) await _microphoneOff();
    _refreshMicStates();
  }

  /// Back from away: everyone's sound again, and the microphone as it was
  /// unless [unmute]. A moderator's mute stays.
  Future<void> _comeBack({bool unmute = false}) async {
    away = false;
    _tellAway();
    _hearOthers(true);
    if (unmute) _keepMuted = serverMuted;
    if (!_keepMuted && muted && !serverMuted && canSpeak) {
      muted = false;
      await _publishMicrophone();
    } else if (unmute && serverMuted) {
      error = _texts.voiceMutedByModerator;
    }
    _refreshMicStates();
  }

  /// Whether [p] stepped away. Our own state is known here first, and on
  /// servers that can't show it, only here.
  bool isAway(Participant p) =>
      p.away || (away && p.session == gateway.sessionId);

  void _tellAway() {
    if (_awayUnsupported) return;
    _awayAsked = true;
    gateway.send('set_away', {'away': away});
  }

  /// Receives everyone's sound (microphones and screen shares), or stops
  /// receiving it. Tracks published while away are dealt with as they come
  /// (see [_connect]).
  void _hearOthers(bool hear) {
    final room = _room;
    if (room == null) return;
    for (final remote in room.remoteParticipants.values) {
      for (final publication in remote.audioTrackPublications) {
        unawaited(hear ? _listen(publication) : publication.unsubscribe());
      }
    }
  }

  Future<void> _listen(lk.RemoteTrackPublication publication) async {
    if (!publication.enabled) await publication.enable();
    await publication.subscribe();
  }

  bool _cameraOpening = false;

  Future<void> toggleCamera() async {
    final room = _room;
    final local = room?.localParticipant;
    if (local == null || _cameraOpening) return;
    try {
      if (camera) {
        await _unpublish(lk.TrackSource.camera);
      } else {
        _cameraOpening = true;
        await _openCamera(room!, local);
      }
    } catch (e) {
      debugPrint('camera unavailable: $e');
      if (_room == room) error = _texts.voiceCameraUnavailable;
    } finally {
      _cameraOpening = false;
    }
    // Read the state back: unpublish events fire while the call above runs.
    camera = _room?.localParticipant?.isCameraEnabled() ?? false;
    notifyListeners();
  }

  /// Not with LiveKit's own switch: it leaves the camera open when it can't
  /// publish it, as when I left meanwhile.
  Future<void> _openCamera(lk.Room room, lk.LocalParticipant local) async {
    final track = await lk.LocalVideoTrack.createCameraTrack(
      // 720p: plenty for a face, and light on the machine sending it.
      lk.CameraCaptureOptions(
        deviceId: preferences.camera,
        params: lk.VideoParametersPresets.h720_169,
      ),
    );
    var out = false;
    try {
      if (_room == room) await local.publishVideoTrack(track);
      out = _room == room;
    } finally {
      if (!out) await track.stop();
    }
  }

  /// Whether the microphone is cleaned up: by the device where it can,
  /// otherwise as the person chose (WLK-2).
  bool get _processing => processingOn(
    byDevice: inputFilters.byDevice,
    chosen: preferences.processing != VoiceProcessing.off,
  );

  /// What the microphone goes out with: the channel's quality, as the web
  /// client publishes it, but in stereo only where that brings something
  /// (see [stereoMicrophone]).
  AudioQuality _quality() {
    final audio =
        gateway.channel(channel ?? '')?.channel.audio ??
        const AudioQuality(bitrate: 64000, stereo: false);
    return AudioQuality(
      bitrate: audio.bitrate,
      stereo: stereoMicrophone(
        channelStereo: audio.stereo,
        processing: _processing,
        recordsStereo: Platform.isLinux || Platform.isWindows,
      ),
    );
  }

  lk.AudioCaptureOptions audioCapture() => lk.AudioCaptureOptions(
    deviceId: preferences.microphone ?? _defaultMicrophone,
    noiseSuppression: _processing && !_cleaner.on,
    echoCancellation: _processing,
    autoGainControl: _processing && !_cleaner.on,
    highPassFilter: _processing,
  );

  /// The chosen device among those there now; `null` when it's gone. On
  /// Windows the system's default one then.
  Future<lk.MediaDevice?> _device(String kind, String? id) async {
    final named = Platform.isWindows && kind != 'videoinput';
    if (id == null && !named) return null;
    final devices = await lk.Hardware.instance.enumerateDevices(type: kind);
    return pickDevice(
      devices,
      id,
      byDefault: named
          ? await defaultDevice(input: kind == 'audioinput')
          : null,
    );
  }

  /// Windows: the microphone [prepareMicrophone] found to be the default.
  /// Without a name flutter_webrtc takes the first one in the list.
  String? _defaultMicrophone;

  /// Desktop libwebrtc records from one device for the whole app, set
  /// apart from the track; Android picks it with the track's constraints.
  Future<void> prepareMicrophone() async {
    await _cleaner.use(preferences.processing);
    if (Platform.isAndroid || Platform.isIOS) return;
    try {
      final device = await _device('audioinput', preferences.microphone);
      if (Platform.isWindows) _defaultMicrophone = device?.deviceId;
      if (device == null) return;
      await lk.Hardware.instance.selectAudioInput(device);
    } catch (e) {
      debugPrint('cannot select the microphone: $e');
    }
  }

  /// The output that plays now, by its id.
  String? _output;

  /// Selecting an output restarts it, so it is left alone while it stays the
  /// same. libwebrtc keeps its place in the list of devices, though: [again]
  /// where that list may be another.
  Future<void> _applyOutput({bool again = false}) async {
    if (Platform.isAndroid) return _applySpeakerphone();
    try {
      final device = await _device('audiooutput', preferences.speaker);
      final id = device?.deviceId;
      if (id == _output && !again) return;
      _output = id;
      if (device != null) await lk.Hardware.instance.selectAudioOutput(device);
    } catch (e) {
      debugPrint('cannot select the speakers: $e');
    }
  }

  StreamSubscription<void>? _deviceChanges;
  Timer? _settle;
  Timer? _defaultsTimer;
  (String?, String?)? _defaults;

  /// Windows: the output before the microphone, for the echo canceller to
  /// begin with the right one.
  Future<void> _reselectDevices() async {
    if (_room == null) return;
    await _applyOutput(again: true);
    if (!muted) await prepareMicrophone();
  }

  /// Windows: a device made the default during a call. flutter_webrtc tells
  /// only of devices that come and go.
  Future<void> _followDefaults() async {
    if (_room == null) return;
    final before = _defaults;
    final now = _defaults = (
      await defaultDevice(input: false),
      await defaultDevice(input: true),
    );
    if (before != null && before != now) await _reselectDevices();
  }

  /// LiveKit chooses the output on Android, flutter_webrtc lists none there.
  Future<void> _applySpeakerphone() async {
    final audio = lk.AudioManager.instance;
    final on = preferences.speakerphone;
    if (audio.isSpeakerOutputPreferred == on) return;
    try {
      await audio.setSpeakerOutputPreferred(on);
    } catch (e) {
      debugPrint('cannot switch the speakerphone: $e');
    }
  }

  /// The settings that devices follow, as they were applied last.
  late Record _applied;

  Record get _deviceChoices => (
    preferences.microphone,
    preferences.speaker,
    preferences.camera,
    preferences.speakerphone,
    preferences.processing,
  );

  /// Applies a changed setting to the call: speakers and volumes at once,
  /// the microphone by publishing it again, the camera by switching it.
  Future<void> _preferencesChanged() async {
    unawaited(_applyMicrophone());
    _applyVolumes();
    // A volume slider tells of every step: no listing of devices for those.
    final choices = _deviceChoices;
    if (choices == _applied) return;
    _applied = choices;
    await _applyOutput();
    final room = _room;
    if (room == null || state != VoiceState.connected) return;
    await _cleaner.use(preferences.processing);
    if (!muted) await _refreshMicrophone();
    final camera = await _device('videoinput', preferences.camera);
    if (camera != null && this.camera) {
      try {
        await room.setVideoInputDevice(camera);
      } catch (e) {
        debugPrint('cannot switch the camera: $e');
        error = _texts.voiceCannotSwitchCamera;
        notifyListeners();
      }
    }
  }

  /// Everyone else as loud as this person set them, or silent.
  void _applyVolumes() {
    final room = _room;
    if (room == null) return;
    for (final remote in room.remoteParticipants.values) {
      final person = _participants
          .where((p) => p.session == remote.identity)
          .firstOrNull;
      if (person == null) continue;
      for (final publication in remote.audioTrackPublications) {
        final track = publication.track;
        if (track == null) continue;
        final streamed =
            person.sound != null &&
            publication.source == lk.TrackSource.screenShareAudio;
        final volume = streamed
            ? preferences.streamVolumeOf(person)
            : preferences.volumeOf(person);
        unawaited(
          rtc.Helper.setVolume(
            volume,
            track.mediaStreamTrack,
          ).catchError((Object e) => debugPrint('cannot set a volume: $e')),
        );
      }
    }
  }

  /// Has the microphone go out as it should now, if it doesn't.
  Future<void> _refreshMicrophone() async {
    final published = _published;
    if (published == null) return;
    final now = _quality();
    if (published.microphone != preferences.microphone ||
        published.quality.bitrate != now.bitrate ||
        published.quality.stereo != now.stereo) {
      await _republishMicrophone();
    } else if (published.processing != _processing) {
      await _reprocessMicrophone();
    }
  }

  Future<void> _republishMicrophone() async {
    await _unpublish(lk.TrackSource.microphone);
    await _publishMicrophone();
  }

  /// Turns WebRTC's processing of the microphone on or off in the track that
  /// is out, so the others neither hear a gap nor see it go.
  Future<void> _reprocessMicrophone() async {
    final published = _published;
    final track = _microphone;
    // Not out yet: it will be, with what holds by then.
    if (published == null || track == null) return;
    var done = false;
    // In turn with the talk key: a new track starts open.
    await (_applying = _applying.then((_) async {
      if (_microphone != track || track.muted) return;
      try {
        await track.restartTrack(audioCapture());
        done = true;
      } catch (e) {
        debugPrint('cannot change the processing: $e');
      }
    }));
    if (done) {
      _published = (
        microphone: published.microphone,
        processing: _processing,
        quality: published.quality,
      );
      _quietStats();
    } else if (_microphone == track) {
      await _republishMicrophone();
    }
  }

  /// The microphone's track, while it is published.
  lk.LocalAudioTrack? get _microphone {
    final publication = _room?.localParticipant?.getTrackPublicationBySource(
      lk.TrackSource.microphone,
    );
    return publication?.track as lk.LocalAudioTrack?;
  }

  void _cleaningFailed() {
    error = _texts.voiceCleaningFailed;
    notifyListeners();
    unawaited(_reprocessMicrophone());
  }

  /// WebRTC has one set of processing for all it sends and takes it from the
  /// track that came last: a screen's or a program's sound, which has none,
  /// turns off the echo canceller of the microphone. Enabling the microphone's
  /// track again brings its own back.
  void _keepProcessing() {
    if (!Platform.isLinux && !Platform.isWindows) return;
    final track = _microphone?.mediaStreamTrack;
    if (track == null || !track.enabled) return;
    track
      ..enabled = false
      ..enabled = true;
  }

  /// Turns the microphone or camera off by unpublishing it. LiveKit's own
  /// "off" mutes the track and stops its capture, and after a full
  /// reconnect it publishes that dead track again and throws ("track is
  /// null"). The others see a missing track as off, the same as a muted one.
  Future<void> _unpublish(lk.TrackSource source) async {
    final local = _room?.localParticipant;
    final publication = local?.getTrackPublicationBySource(source);
    if (local != null && publication != null) {
      _mine.remove(publication.track);
      await _take(local, publication.sid);
      _audio.bitrates.remove(publication.track?.mediaStreamTrack.id);
    } else if (_held(source) case final held?) {
      _mine.remove(held);
      _unwanted.add(held);
      for (final tile
          in tiles.where((t) => identical(t.track, held)).toList()) {
        _removeTile(tile.id);
      }
      await held.stop();
    }
  }

  Future<void> _take(lk.LocalParticipant local, String sid) async {
    _taken.add(sid);
    await local.removePublishedTrack(sid);
  }

  /// Turns the microphone off; a screen's sound mixed into it goes on
  /// alone.
  Future<void> _microphoneOff() async {
    muted = true;
    // Silent at once, before the track goes.
    if (_mixedSoundOn) await _mixedSound.microphone(on: false);
    await _unpublish(lk.TrackSource.microphone);
    await _mixedSoundFollows();
  }

  /// Android and macOS, sharing with sound: every audio track there carries
  /// what the microphone records, the screen's sound mixed in. With
  /// the microphone on the sound rides on its track. With it off the voice
  /// is silenced and the sound goes on a track of its own, published as the
  /// screen's, so the others see the microphone off and still hear it.
  Future<void> _mixedSoundFollows() async {
    final local = _room?.localParticipant;
    if (!_mixedSoundOn || local == null) return;
    await _applyMicrophone();
    final alone = local.getTrackPublicationBySource(
      lk.TrackSource.screenShareAudio,
    );
    if (muted == (alone != null)) return;
    if (!muted) return _unpublish(lk.TrackSource.screenShareAudio);
    try {
      final options = audioCapture();
      // livekit_client makes a screen-sound track only together with a
      // display capture, which Android's MediaProjection already holds;
      // its constructor is the one way to label ours (pinned 2.16.0).
      // ignore: invalid_use_of_internal_member
      final stream = await lk.LocalTrack.createStream(options);
      await local.publishAudioTrack(
        // ignore: invalid_use_of_internal_member
        lk.LocalAudioTrack(
          lk.TrackSource.screenShareAudio,
          stream,
          stream.getAudioTracks().first,
          options,
        ),
        publishOptions: _screenSound,
      );
      // Over, or the microphone came on, while it was being published.
      if (!_mixedSoundOn || !muted) {
        await _unpublish(lk.TrackSource.screenShareAudio);
      }
    } catch (e) {
      debugPrint('screen sound alone: $e');
    }
  }

  /// The mixed-in sound ends with the screen share.
  Future<void> _stopMixedSound() async {
    if (!_mixedSoundOn) return;
    _mixedSoundOn = false;
    // The tracks first: without the mix they would carry a closed voice.
    await _applyMicrophone();
    await _unpublish(lk.TrackSource.screenShareAudio);
    await _mixedSound.stop();
  }

  /// Whether I may stream sound into this call, and this computer can.
  bool get canStreamSound =>
      soundStreamAvailable &&
      soundStreams &&
      state == VoiceState.connected &&
      (gateway.channel(channel ?? '')?.can('MANAGE') ?? false);

  bool get streamingSound => _streaming != null;

  /// My screen goes out with its sound, which takes the one place there is
  /// for sound besides the microphone.
  bool get sharingScreenSound =>
      _streaming == null &&
      (_mixedSoundOn ||
          _room?.localParticipant?.getTrackPublicationBySource(
                lk.TrackSource.screenShareAudio,
              ) !=
              null);

  /// Whether the sound [session] streams comes apart from their voice: on
  /// macOS, with the microphone on, it doesn't.
  bool streamsApart(String session) =>
      _room?.remoteParticipants[session]?.getTrackPublicationBySource(
        lk.TrackSource.screenShareAudio,
      ) !=
      null;

  Future<List<SoundApp>> soundApps() => _appSound.apps();

  /// Asks the server to let me stream; the sound goes out once it says yes.
  void streamSound(SoundChoice choice) {
    if (_streaming != null) return;
    _streaming = _Streaming(choice);
    _askToStream();
    notifyListeners();
  }

  void _askToStream() {
    final streaming = _streaming;
    if (streaming == null || streaming.asked) return;
    streaming.asked = true;
    gateway.send('stream_sound', {'title': ?streaming.choice.title});
  }

  /// What the server says I stream now.
  void _streamTold(SoundStream? sound) {
    final streaming = _streaming;
    if (sound != null) {
      if (streaming == null) {
        // Given up before the answer came.
        gateway.send('stop_sound');
      } else if (streaming.asked && !streaming.granted) {
        streaming.granted = true;
        unawaited(_sendSound(streaming));
      }
    } else if (streaming != null && streaming.granted) {
      error = _texts.soundEnded;
      unawaited(_endSound());
    }
  }

  Future<void> _sendSound(_Streaming streaming) async {
    final room = _room;
    final local = room?.localParticipant;
    if (local == null) return;
    // Whoever ends the stream meanwhile stops the recording too.
    bool over() => _streaming != streaming;
    try {
      final stream = _appSound.intoMicrophone
          ? null
          : await rtc.createLocalMediaStream('local');
      final started = await _appSound.start(streaming.choice.app, stream);
      if (over() || !started) {
        await stream?.dispose();
        if (over()) return;
        throw StateError('nothing to record with');
      }
      if (stream == null) {
        _mixedSoundOn = true;
        await _mixedSoundFollows();
        if (over() ||
            !muted ||
            local.getTrackPublicationBySource(
                  lk.TrackSource.screenShareAudio,
                ) !=
                null) {
          return;
        }
        throw StateError('no microphone to carry it');
      }
      final track = stream.getAudioTracks().first;
      _audio.bitrates[track.id!] = _streamedSound.encoding!.maxBitrate;
      final publication = await local.publishAudioTrack(
        // livekit_client makes tracks only from captures it starts itself, see
        // [_mixedSoundFollows].
        // ignore: invalid_use_of_internal_member
        lk.LocalAudioTrack(
          lk.TrackSource.screenShareAudio,
          stream,
          track,
          const lk.AudioCaptureOptions(),
        ),
        publishOptions: _streamedSound,
      );
      if (over() && _room == room) {
        await _take(local, publication.sid);
      }
    } catch (e) {
      debugPrint('cannot stream sound: $e');
      if (over()) return;
      error = _texts.soundFailed;
      await stopSound();
    }
  }

  Future<void> stopSound() async {
    if (_streaming == null) return;
    gateway.send('stop_sound');
    await _endSound();
  }

  Future<void> _endSound() async {
    _streaming = null;
    _mixedSoundOn = false;
    notifyListeners();
    await _applyMicrophone();
    await _unpublish(lk.TrackSource.screenShareAudio);
    await _appSound.stop();
  }

  void _appQuit({bool quit = true}) {
    if (_streaming == null) return;
    error = quit ? _texts.soundQuit : _texts.soundEnded;
    unawaited(stopSound());
  }

  /// Shares a screen or a window: [source] from the desktop source list,
  /// or `null` for whatever the system lets the person pick (Android). With
  /// [sound] where [screenSoundAvailable].
  Future<void> startScreen({
    String? source,
    ScreenQuality quality = ScreenQuality.text,
    bool sound = false,
  }) async {
    final local = _room?.localParticipant;
    if (local == null) return;
    if (_streaming != null) sound = false;
    // Android asks first (whole screen or one app), then wants the
    // foreground service running before capture starts.
    if (Platform.isAndroid) {
      if (!await rtc.Helper.requestCapturePermission()) return;
      final name = gateway.channel(channel ?? '')?.channel.name ?? 'Wisetalk';
      if (!await _service.update(channel: name, sharing: true, texts: _texts)) {
        error = _texts.voiceScreenUnavailable;
        notifyListeners();
        return;
      }
    }
    final options = lk.ScreenShareCaptureOptions(
      sourceId: source,
      maxFrameRate: quality.parameters.encoding!.maxFramerate.toDouble(),
      params: quality.parameters,
    );
    try {
      // On Linux without PulseAudio or PipeWire to mix with, the picture
      // alone: the plugin would record the call too.
      if (sound &&
          (Platform.isWindows ||
              (Platform.isLinux && await screenSoundStart()))) {
        await _shareWithSound(local, options, quality);
      } else {
        final video = await lk.LocalVideoTrack.createScreenShareTrack(options);
        try {
          await _publishScreen(local, video, quality);
        } catch (_) {
          await video.stop();
          rethrow;
        }
        if (sound) await _startMixedSound(local, source);
      }
    } catch (e) {
      // Cancelling the system's share dialog lands here too.
      debugPrint('screen share stopped or refused: $e');
    }
    screen = _room?.localParticipant?.isScreenShareEnabled() ?? false;
    unawaited(_syncService());
    notifyListeners();
  }

  /// Wayland: shares the screen or window picked in the system's dialog,
  /// which comes up for every share. `false` when only libwebrtc's own
  /// capture can do it here ([startScreen] with a source).
  Future<bool> startPortalScreen({
    ScreenQuality quality = ScreenQuality.text,
    bool sound = false,
  }) async {
    final room = _room;
    final local = room?.localParticipant;
    if (local == null) return true;
    final fps = quality.parameters.encoding!.maxFramerate;
    try {
      final stream = await rtc.createLocalMediaStream('local');
      final answer = await _portal.start(
        stream,
        fps: fps,
        shrink: quality == ScreenQuality.motion,
      );
      // Left the call with the dialog open.
      final left = _room != room;
      if (left || answer != PortalAnswer.shared) {
        if (left) await _portal.stop();
        await stream.dispose();
        if (answer == PortalAnswer.failed && !left) {
          error = _texts.voiceScreenUnavailable;
          notifyListeners();
        }
        return answer != PortalAnswer.noPlugin;
      }
      if (sound && _streaming == null && await screenSoundStart()) {
        await _portal.addSound();
      }
      await addNativeTracks(stream);
      final audio = stream.getAudioTracks().firstOrNull;
      // livekit_client makes tracks only from captures it starts itself, see
      // [_mixedSoundFollows].
      await _publishWithSound(
        local,
        // ignore: invalid_use_of_internal_member
        lk.LocalVideoTrack(
          lk.TrackSource.screenShareVideo,
          stream,
          stream.getVideoTracks().first,
          lk.ScreenShareCaptureOptions(
            maxFrameRate: fps.toDouble(),
            params: quality.parameters,
          ),
        ),
        audio == null
            ? null
            // ignore: invalid_use_of_internal_member
            : lk.LocalAudioTrack(
                lk.TrackSource.screenShareAudio,
                stream,
                audio,
                const lk.AudioCaptureOptions(),
              ),
        quality,
      );
      // Ended from outside while it was being published.
      if (!_portal.active) await stopScreen();
    } catch (e) {
      debugPrint('screen share failed: $e');
      // Leaving the call cleaned up already, and is no failure to tell of.
      if (_room == room) {
        await _portal.stop();
        _stopDesktopSound();
        error = _texts.voiceScreenUnavailable;
      }
    }
    screen = _room?.localParticipant?.isScreenShareEnabled() ?? false;
    unawaited(_syncService());
    notifyListeners();
    return true;
  }

  /// setScreenShareEnabled publishes with the room's options and takes none
  /// of its own, so the choice of quality would stop at the capture.
  Future<void> _publishScreen(
    lk.LocalParticipant local,
    lk.LocalVideoTrack video,
    ScreenQuality quality,
  ) async {
    await local.publishVideoTrack(
      video,
      publishOptions: quality.publish(
        _room!.roomOptions.defaultVideoPublishOptions,
      ),
    );
    if (quality == ScreenQuality.motion) _holdScreen(video);
  }

  /// Holds [video] to 1080p while it is out. Only its frames tell how large it
  /// is, and a shared window may grow later.
  void _holdScreen(lk.LocalVideoTrack video) {
    final room = _room;
    List<double>? published;
    var asking = false;
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      final sender = video.sender;
      final out = _room?.localParticipant
          ?.getTrackPublicationBySource(lk.TrackSource.screenShareVideo)
          ?.track;
      final over = out == null ? !screen : out != video;
      if (_room != room || over) return timer.cancel();
      // While LiveKit publishes it again, after a lost connection, it is not
      // out for a moment.
      if (out == null || sender == null || asking) return;
      asking = true;
      try {
        final size = sourceSize(
          await sender.getStats(),
          video.mediaStreamTrack.id!,
        );
        final parameters = sender.parameters;
        final encodings = parameters.encodings;
        if (size == null || encodings == null) return;
        published ??= [for (final e in encodings) e.scaleResolutionDownBy ?? 1];
        if (holdTo1080p(
          encodings,
          published!,
          width: size.width,
          height: size.height,
        )) {
          await sender.setParameters(parameters);
        }
      } catch (e) {
        debugPrint('cannot hold the screen to 1080p: $e');
      } finally {
        asking = false;
      }
    });
  }

  /// What setScreenShareEnabled does with captureScreenAudio, but with the
  /// sound's own publish options: it would publish it as a microphone (the
  /// room's speech settings, named "microphone"). Without sound from the
  /// system (Windows before 10 2004), the picture alone.
  Future<void> _shareWithSound(
    lk.LocalParticipant local,
    lk.ScreenShareCaptureOptions options,
    ScreenQuality quality,
  ) async {
    final tracks = await lk.LocalVideoTrack.createScreenShareTracksWithAudio(
      options,
    );
    await _publishWithSound(
      local,
      tracks.whereType<lk.LocalVideoTrack>().first,
      tracks.whereType<lk.LocalAudioTrack>().firstOrNull,
      quality,
    );
  }

  Future<void> _publishWithSound(
    lk.LocalParticipant local,
    lk.LocalVideoTrack video,
    lk.LocalAudioTrack? audio,
    ScreenQuality quality,
  ) async {
    // Linux: the plugin's recording starts on the speakers and is moved
    // onto the mix right away; if it isn't, it stays home.
    if (Platform.isLinux &&
        audio != null &&
        !await screenSoundAttached(timeoutMs: 2000)) {
      debugPrint('sharing without sound: the call would be in it');
      // The track alone: LocalTrack.stop takes the stream down, and the
      // picture with it.
      await audio.mediaStreamTrack.stop();
      audio = null;
    }
    if (audio == null) _stopDesktopSound();
    try {
      await _publishScreen(local, video, quality);
    } catch (_) {
      await video.stop();
      await audio?.stop();
      _stopDesktopSound();
      rethrow;
    }
    if (audio == null) return;
    try {
      await local.publishAudioTrack(audio, publishOptions: _screenSound);
    } catch (e) {
      debugPrint('sharing without sound: $e');
      await audio.mediaStreamTrack.stop();
    }
  }

  /// Android and macOS: the sound for the share just started of [source].
  /// Without it (no microphone permission, say), the picture alone.
  Future<void> _startMixedSound(
    lk.LocalParticipant local,
    String? source,
  ) async {
    if (!Platform.isAndroid && !Platform.isMacOS) return;
    lk.Track? shared() => local
        .getTrackPublicationBySource(lk.TrackSource.screenShareVideo)
        ?.track;
    final track = shared();
    if (track == null) return;
    final runs = await _mixedSound.start(
      track.mediaStreamTrack.id!,
      source: source,
    );
    if (shared() != track || _room?.localParticipant != local) {
      // The share or the call ended while the system was asked.
      if (runs) await _mixedSound.stop();
      return;
    }
    _mixedSoundOn = runs;
    await _mixedSoundFollows();
  }

  /// Linux: the mix of other apps' sound goes once nothing records it.
  /// It also ends by itself when the plugin stops recording.
  void _stopDesktopSound() {
    if (Platform.isLinux && _streaming == null) unawaited(screenSoundStop());
  }

  Future<void> stopScreen() async {
    final local = _room?.localParticipant;
    if (local == null) return;
    if (_streaming == null) await _stopMixedSound();
    unawaited(_portal.stop());
    try {
      await _unpublish(lk.TrackSource.screenShareVideo);
      if (_streaming == null) {
        await _unpublish(lk.TrackSource.screenShareAudio);
      }
    } catch (e) {
      debugPrint('cannot stop screen share: $e');
    }
    _stopDesktopSound();
    screen = _room?.localParticipant?.isScreenShareEnabled() ?? false;
    unawaited(_syncService());
    notifyListeners();
  }

  @override
  void dispose() {
    gateway.removeListener(_gatewayChanged);
    _lifecycle?.dispose();
    preferences.removeListener(_preferencesChanged);
    leave();
    _disposed = true;
    _subscription.cancel();
    _deviceChanges?.cancel();
    _settle?.cancel();
    _defaultsTimer?.cancel();
    speakers.dispose();
    qualities.dispose();
    link.dispose();
    super.dispose();
  }

  /// Joins and leaves finish after awaits, maybe after the sign-out that
  /// closed this connection.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  List<Participant> get _participants => channel == null
      ? const []
      : (gateway.channel(channel!)?.participants ?? const []);

  /// What to call the person of a tile.
  String nameOf(VideoTile tile) {
    final person = _participants
        .where((p) => p.session == tile.session)
        .firstOrNull;
    return person == null
        ? tile.name
        : gateway.nameOf(person.account, person.displayName);
  }

  void _reset({bool keepService = false}) {
    _attempt++;
    _returning = false;
    _asked = false;
    _stayMuted = false;
    _connectedAt = null;
    _retry?.cancel();
    _retry = null;
    _cameraWhenBack = false;
    if (_mixedSoundOn) {
      _mixedSoundOn = false;
      unawaited(_mixedSound.stop());
    }
    unawaited(_portal.stop());
    if (_streaming != null) {
      _streaming = null;
      unawaited(_appSound.stop());
    } else {
      _stopDesktopSound();
    }
    _awayPeople.clear();
    _roomEvents?.dispose();
    _roomEvents = null;
    _defaultsTimer?.cancel();
    _defaults = null;
    final closed = _close(_room, _keys, [..._mine]);
    _mine.clear();
    _unwanted.clear();
    _taken.clear();
    unawaited(keepService ? closed : closed.whenComplete(rest));
    _room = null;
    _keys = null;
    _key?.dispose();
    _key = null;
    _keyTimer?.cancel();
    _granted = false;
    channel = null;
    state = VoiceState.idle;
    speakers.set(const []);
    micOff = {};
    muted = false;
    _talkEnd?.cancel();
    talking = false;
    serverMuted = false;
    _awayAsked = false;
    hands = false;
    soundStreams = false;
    camera = false;
    screen = false;
    tiles = const [];
    _backInSight.clear();
    qualities.clear();
    trust?.clear();
    link.reset();
    if (!keepService) {
      unawaited(_service.update(channel: null, texts: _texts));
    }
    notifyListeners();
  }

  /// Those that use the microphone outside a call.
  final Set<Object> microphoneTests = {};

  /// Gives back what a call or a test of the microphone took, unless another
  /// call has begun.
  Future<void> rest() async {
    if (channel != null || microphoneTests.isNotEmpty) return;
    await _cleaner.release();
    if (Platform.isLinux) await trimMemory();
  }

  /// Android: the call's foreground service follows the call.
  Future<bool> _syncService() {
    final id = channel;
    return _service.update(
      // On the way back the call goes on as far as Android is concerned.
      channel: id == null || (state != VoiceState.connected && !_returning)
          ? null
          : gateway.channel(id)?.channel.name ?? 'Wisetalk',
      sharing: screen,
      talking: !muted,
      texts: _texts,
    );
  }

  /// For what is shown outside the app's windows, and the errors and names
  /// this makes itself.
  AppLocalizations get _texts => textsFor(preferences.language.value);

  /// Put the views of others' videos back, see [outOfSight].
  final _backInSight = <VoidCallback>[];

  /// Desktop: the window is hidden or minimized, or shows again. A window
  /// out of sight draws no frames, so its videos stay in the widget tree and
  /// LiveKit goes on receiving them; without their views it stops within a
  /// moment (adaptive stream). My own videos have no such switch: the stage
  /// leaves them out, in one frame that has to be asked for.
  bool get outOfSight => _outOfSight;
  set outOfSight(bool value) {
    if (value == _outOfSight) return;
    _outOfSight = value;
    if (tiles.any((t) => t.local)) {
      notifyListeners();
      if (value) WidgetsBinding.instance.scheduleForcedFrame();
    }
    if (value) {
      for (final tile in tiles) {
        if (tile.local) continue;
        // ignore: invalid_use_of_internal_member
        final views = tile.track.viewRegistrations;
        final putAway = [...views];
        views.clear();
        _backInSight.add(() => views.addAll(putAway));
      }
    } else {
      for (final putBack in _backInSight) {
        putBack();
      }
      _backInSight.clear();
    }
  }

  bool _outOfSight = false;

  void _addTile(
    lk.TrackPublication publication,
    lk.Participant participant,
    lk.VideoTrack track, {
    required bool local,
  }) {
    final tile = VideoTile(
      id: publication.sid,
      session: participant.identity,
      name: local
          ? _texts.videoYou
          : (participant.name.isEmpty
                ? participant.identity
                : participant.name),
      screen: publication.source == lk.TrackSource.screenShareVideo,
      local: local,
      track: track,
    );
    tiles = [
      for (final t in tiles)
        // Published again after a reconnect, under another id.
        if (t.id != tile.id && t.track != track) t,
      tile,
    ];
    notifyListeners();
  }

  void _removeTile(String id) {
    if (!tiles.any((t) => t.id == id)) return;
    tiles = [
      for (final t in tiles)
        if (t.id != id) t,
    ];
    notifyListeners();
  }

  void _onEvent(GatewayEvent event) {
    final data = event.data;
    switch (event.type) {
      case 'voice_granted':
        final granted = data as Map<String, dynamic>;
        if (granted['channel'] != channel) return;
        _asked = false;
        _granted = true;
        _reviewKeys(_participants);
        _awayPeople
          ..clear()
          ..addAll([
            for (final p in _participants)
              if (p.away && p.session != gateway.sessionId) p.session,
          ]);
        hands = granted['hands'] as bool? ?? false;
        soundStreams = granted['sound'] as bool? ?? false;
        if (!soundStreams) _streaming = null;
        _raisedPeople
          ..clear()
          ..addAll([
            for (final p in _participants)
              if (p.handRaisedAt != null) p.session,
          ]);
        final me = _participants
            .where((p) => p.session == gateway.sessionId)
            .firstOrNull;
        serverMuted = me?.serverMuted ?? false;
        unawaited(
          _connect(
            granted['livekit_url'] as String,
            granted['token'] as String,
            first: (granted['peers'] as List<dynamic>).isEmpty,
          ),
        );
      case 'moved':
        final moved = data as Map<String, dynamic>;
        // Gone from there by now: the grant is not for this call.
        if (moved['from'] != channel) return;
        final to = moved['to'] as String;
        _follow(to);
        error = _texts.moderationMovedYou(
          moved['by'] as String,
          gateway.channel(to)?.channel.name ?? _texts.channelSomeChannel,
        );
        notifyListeners();
      case 'key_envelope':
        final envelope = data as Map<String, dynamic>;
        unawaited(
          _receiveKey(
            envelope['from'] as String,
            jsonEncode(envelope['envelope']),
          ),
        );
      case 'voice_joined':
        final joined = data as Map<String, dynamic>;
        if (joined['channel'] != channel) return;
        final newcomer = Participant.fromJson(
          joined['participant'] as Map<String, dynamic>,
        );
        _reviewKeys([newcomer]);
        _welcome(newcomer);
        if (newcomer.session == gateway.sessionId) {
          // A server mute comes along, and the grant arrives before our own
          // seat does.
          serverMuted = newcomer.serverMuted;
        } else {
          cue(Cue.join);
        }
      case 'voice_left':
        final left = data as Map<String, dynamic>;
        if (left['channel'] != channel) return;
        if (left['session'] == gateway.sessionId) {
          // Asking for the same seat again takes us out of it first.
          if (_returning) return;
          _reset();
        } else {
          _awayPeople.remove(left['session']);
          _raisedPeople.remove(left['session']);
          unawaited(_rotate());
          cue(Cue.leave);
        }
      case 'participant_updated':
        final updated = data as Map<String, dynamic>;
        final participant = Participant.fromJson(
          updated['participant'] as Map<String, dynamic>,
        );
        if (updated['channel'] != channel) return;
        final cue =
            awayCue(_awayPeople, participant, me: gateway.sessionId) ??
            handCue(_raisedPeople, participant, me: gateway.sessionId);
        if (cue != null) this.cue(cue);
        // Their stream may have begun after its track came.
        _applyVolumes();
        if (participant.session != gateway.sessionId) return;
        _streamTold(participant.sound);
        if (participant.away == away) _awayAsked = false;
        // Our own Away or hand coming back to us: nothing changed here.
        if (participant.serverMuted == serverMuted) return;
        serverMuted = participant.serverMuted;
        // Missing from servers up to 1.12.
        final by = updated['by'] as String?;
        if (serverMuted) {
          muted = _keepMuted = true;
          unawaited(_applyMicrophone());
          // The server takes the microphone down itself.
          unawaited(_mixedSoundFollows());
          error = by == null
              ? _texts.voiceServerMuted
              : _texts.voiceServerMutedBy(by);
        } else {
          error = by == null
              ? _texts.voiceServerUnmuted
              : _texts.voiceServerUnmutedBy(by);
        }
        _refreshMicStates();
      case 'channel_updated':
        if (_streaming != null &&
            !(gateway.channel(channel ?? '')?.can('MANAGE') ?? false)) {
          error = _texts.soundEnded;
          unawaited(stopSound());
        }
        // A new audio quality: publish again with it, as the web client does.
        final view = data as Map<String, dynamic>;
        final updated = (view['channel'] as Map<String, dynamic>)['id'];
        if (updated == channel && state == VoiceState.connected && !muted) {
          unawaited(_refreshMicrophone());
        }
      case 'channel_removed':
        if ((data as Map<String, dynamic>)['channel'] == channel) _reset();
      case 'voice_elsewhere':
        final asked = data as Map<String, dynamic>;
        if (state == VoiceState.joining && asked['channel'] == channel) {
          if (_returning && asked['elsewhere'] == channel) {
            // Our own seat from before the drop, most likely, which the
            // server hasn't noticed is gone yet.
            _askForSeat(takeOver: true);
            return;
          }
          final here = asked['channel'] as String;
          _reset();
          elsewhere = (here, asked['elsewhere'] as String);
          notifyListeners();
        }
      case 'kicked':
        final kicked = data as Map<String, dynamic>;
        if (kicked['channel'] == channel) _reset();
        // A known reason is a whole sentence; an older server's English
        // gets a lead-in.
        final reason = _texts.voiceKicked(kicked['reason'] as String? ?? '');
        error = problemText(_texts, kicked['problem'], reason);
        notifyListeners();
      case 'ready':
        // Maybe a newer server after a reconnect: ask again.
        _awayUnsupported = false;
        _comeBackIn();
      case 'error':
        final failure = data as Map<String, dynamic>;
        if (failure['code'] == 'chat_key') return;
        // The key was for someone who has just left.
        if (failure['problem'] case {'key': 'device_not_in_channel'}) return;
        if (failure['code'] == 'protocol_mismatch' && _awayAsked) {
          // An older server that can't read set_away. Away goes on working
          // here; others just don't see it.
          _awayAsked = false;
          _awayUnsupported = true;
          return;
        }
        if (_streaming case _Streaming(asked: true, granted: false)) {
          _streaming = null;
        }
        error = problemText(
          _texts,
          failure['problem'],
          failure['message'] as String? ?? '',
        );
        if (state == VoiceState.joining) _reset();
        notifyListeners();
    }
  }

  /// Leaves a room and drops its key provider, which LiveKit leaves alone and
  /// which would otherwise keep the call key in memory.
  /// The microphone, the camera and the screen close first: in the middle of a
  /// reconnect LiveKit does not know that they are open.
  Future<void> _close(
    lk.Room? room,
    _CallKeyProvider? keys,
    List<lk.LocalTrack> mine,
  ) async {
    try {
      await Future.wait([for (final track in mine) track.stop()]);
    } catch (e) {
      debugPrint('cannot close a track: $e');
    }
    try {
      await room?.disconnect();
      await room?.dispose();
    } finally {
      await keys?.keyProvider.dispose();
    }
  }

  Future<void> _connect(String url, String token, {required bool first}) async {
    final attempt = _attempt;
    try {
      // Before anything is awaited: whoever comes in meanwhile needs it.
      if (first) await _useKey(CallKey.generate());
      final keys = await _CallKeyProvider.create();
      if (attempt != _attempt) {
        await keys.keyProvider.dispose();
        return;
      }
      _keys = keys;
      // The key was made or came in before the provider was there, with
      // nowhere to go: hand it over now.
      final early = _key;
      if (early != null) await keys.use(early);
      if (attempt != _attempt) return;
      final room = _audio.room(
        lk.RoomOptions(
          adaptiveStream: true,
          dynacast: true,
          encryption: lk.E2EEOptions(keyProvider: keys),
          defaultAudioCaptureOptions: audioCapture(),
          // Takes its share of the bitrate the picture has.
          enableFlexFec: false,
        ),
      );
      _room = room;
      watchRoom(room);

      await _applyOutput(again: true);
      if (attempt != _attempt) return;
      await room.connect(
        url,
        token,
        // StereoPeerConnection needs a connection the server offers on.
        connectOptions: const lk.ConnectOptions(singlePeerConnection: false),
      );
      if (attempt != _attempt) {
        // Closed while connecting, which a connect may outlive.
        await room.disconnect();
        return;
      }
      _connectedAt = DateTime.now();
      if (Platform.isWindows) {
        _defaultsTimer = Timer.periodic(
          const Duration(seconds: 2),
          (_) => unawaited(_followDefaults()),
        );
      }
      await arrive(room);
      _refreshMicStates();
    } catch (e) {
      // Left while connecting: the room closed under us, nothing went wrong.
      if (attempt != _attempt) return;
      debugPrint('cannot join voice: $e');
      if (_returning || _retries > 0) {
        _roomLost();
        return;
      }
      error = _texts.voiceCannotConnect;
      _hangUp();
    }
  }

  /// Follows what happens in [room]; by itself in tests, as [arrive].
  @visibleForTesting
  void watchRoom(lk.Room room) {
    _roomEvents = room.createListener()
      ..on<lk.ActiveSpeakersChangedEvent>(
        (e) => speakers.set(e.speakers.map((p) => p.identity)),
      )
      ..on<lk.TrackPublishedEvent>((e) {
        // Away: ask the server not to send the sound that the automatic
        // subscription is about to bring.
        if (away && e.publication.kind == lk.TrackType.AUDIO) {
          unawaited(e.publication.disable());
        }
        _refreshMicStates();
      })
      ..on<lk.TrackUnpublishedEvent>((_) => _refreshMicStates())
      ..on<lk.TrackSubscribedEvent>((e) {
        _quietStats();
        final track = e.track;
        if (track is lk.VideoTrack && !e.publication.muted) {
          _addTile(e.publication, e.participant, track, local: false);
        }
        if (track is lk.AudioTrack) {
          if (away) {
            // Silent at once, then gone: nothing to receive or decode.
            track.mediaStreamTrack.enabled = false;
            unawaited(e.publication.unsubscribe());
          } else {
            _applyVolumes();
          }
        }
      })
      ..on<lk.TrackUnsubscribedEvent>((e) => _removeTile(e.publication.sid))
      ..on<lk.LocalTrackPublishedEvent>((e) {
        _quietStats();
        final track = e.publication.track;
        if (track is! lk.LocalTrack) return;
        if (_unwanted.remove(track)) {
          unawaited(_take(e.participant, e.publication.sid));
          return;
        }
        _mine.add(track);
        if (track is lk.LocalVideoTrack) {
          _addTile(e.publication, e.participant, track, local: true);
        }
        // The talk key may have gone up while it was not out.
        if (track.source == lk.TrackSource.microphone) {
          unawaited(_applyMicrophone());
        }
        _refreshMicStates();
      })
      ..on<lk.LocalTrackUnpublishedEvent>((e) {
        _removeTile(e.publication.sid);
        final track = e.publication.track;
        _mine.remove(track);
        final ours = _taken.remove(e.publication.sid);
        // LiveKit leaves it open when it can't publish it again.
        if (!ours && track is lk.LocalTrack) unawaited(track.stop());
        // The system's own "stop sharing" ends up here, or the shared
        // window closing: only the picture ends, the sound stays
        // published, silent.
        if (e.publication.source == lk.TrackSource.screenShareVideo) {
          screen = false;
          unawaited(_portal.stop());
          if (_streaming == null) {
            unawaited(
              _mixedSoundOn
                  ? _stopMixedSound()
                  : _unpublish(lk.TrackSource.screenShareAudio)
                        .then((_) => _stopDesktopSound()),
            );
          }
          unawaited(_syncService());
        }
        if (e.publication.source == lk.TrackSource.camera) {
          camera = e.participant.isCameraEnabled();
        }
        // Gone with the right to speak, or not out again after a reconnect.
        // The person turns it on again, also once they have the right back.
        if (e.publication.source == lk.TrackSource.microphone && !ours) {
          muted = true;
          unawaited(_mixedSoundFollows());
          unawaited(_syncService());
        }
        _refreshMicStates();
      })
      // Other clients mute a camera instead of unpublishing it: drop its
      // tile so the person shows up with their avatar, not a black frame.
      ..on<lk.TrackMutedEvent>((e) {
        if (e.publication.kind == lk.TrackType.VIDEO) {
          _removeTile(e.publication.sid);
        }
        _refreshMicStates();
      })
      ..on<lk.TrackUnmutedEvent>((e) {
        // Unmuting may restart the track, and with it the polling.
        _quietStats();
        final track = e.publication.track;
        if (track is lk.VideoTrack) {
          _addTile(
            e.publication,
            e.participant,
            track,
            local: e.participant is lk.LocalParticipant,
          );
        }
        _refreshMicStates();
      })
      ..on<lk.ParticipantConnectedEvent>((_) => _refreshMicStates())
      ..on<lk.ParticipantDisconnectedEvent>((_) => _refreshMicStates())
      // The server rates everyone's connection every few seconds and
      // LiveKit tells only of changes.
      ..on<lk.ParticipantConnectionQualityUpdatedEvent>(
        (e) => qualities.set(e.participant.identity, e.connectionQuality),
      )
      // Everybody is new after it, and LiveKit does not say that they fell
      // silent.
      ..on<lk.RoomReconnectingEvent>((_) => speakers.set(const []))
      ..on<lk.RoomDisconnectedEvent>((e) {
        if (_room != room) return;
        switch (e.reason) {
          // Kicked, taken over, closed: over for good.
          case lk.DisconnectReason.clientInitiated ||
              lk.DisconnectReason.duplicateIdentity ||
              lk.DisconnectReason.participantRemoved ||
              lk.DisconnectReason.roomDeleted:
            _hangUp();
          // The network, or LiveKit restarting: worth coming back.
          default:
            _roomLost();
        }
      });
  }

  Future<void> _useKey(CallKey key) async {
    _key?.dispose();
    _key = key;
    _keyTimer?.cancel();
    await _keys?.use(key);
    // Replaced meanwhile, by a key that sets its own slot.
    if (!identical(_key, key)) return;
    // Tracks already published keep their slot until told otherwise.
    await _room?.e2eeManager?.setKeyIndex(key.epoch % _keyringSize);
  }

  /// The end of [_connect], called by itself in tests: they have no server to
  /// connect to.
  @visibleForTesting
  Future<void> arrive(lk.Room room) async {
    _room = room;
    if (_granted && _key == null) {
      _waitForKey();
    } else {
      await _publishMicrophone();
    }
  }

  /// Whoever should send us the key may have none either. Then those who wait
  /// make one, in the order of their sessions: the first may be a seat whose
  /// connection is gone.
  void _waitForKey() {
    state = VoiceState.waitingForKey;
    var turn = 0;
    _keyTimer = Timer.periodic(_keyWait, (_) {
      final order = _participants.map((p) => p.session).toList()..sort();
      final mine = order.indexOf(gateway.sessionId ?? '');
      if (mine >= 0 && mine <= turn) unawaited(_makeKey());
      turn++;
    });
  }

  Future<void> _makeKey() async {
    final key = CallKey.generate();
    _handOut(key);
    await _useKey(key);
    await _publishMicrophone();
  }

  Future<void> _publishMicrophone() async {
    final room = _room;
    if (room == null || channel == null) return;
    state = VoiceState.connected;
    _returning = false;
    // Back after a lost connection.
    _askToStream();
    if (!canSpeak && !_stayMuted) error = _texts.voiceListenOnly;
    _keepMuted |= serverMuted;
    final off = _keepMuted || _stayMuted || away || !canSpeak;
    _stayMuted = false;
    if (off) {
      muted = true;
      unawaited(_syncService());
      await _mixedSoundFollows();
      if (away) {
        _tellAway();
        _hearOthers(false);
      }
      _refreshMicStates();
      return;
    }
    final local = room.localParticipant;
    if (local == null) return;
    lk.LocalAudioTrack? track;
    try {
      await prepareMicrophone();
      // The microphone's track takes the screen's sound over: a moment of
      // nothing rather than the sound twice.
      if (_mixedSoundOn) await _unpublish(lk.TrackSource.screenShareAudio);
      // Low bitrates may pause in silence (DTX), RED repeats packets
      // against loss.
      final quality = _quality();
      track = await lk.LocalAudioTrack.create(audioCapture());
      if (quality.stereo) {
        _audio.bitrates[track.mediaStreamTrack.id!] = quality.bitrate;
      }
      if (preferences.pushToTalk || hushed) {
        // Out at once but closed, so that it only has to be opened. A track
        // that has not started ignores being silenced.
        await track.start();
        await track.mute(stopOnMute: false);
      }
      await local.publishAudioTrack(
        track,
        publishOptions: lk.AudioPublishOptions(
          encoding: lk.AudioEncoding(maxBitrate: quality.bitrate),
          dtx: quality.bitrate <= 64000,
          red: true,
        ),
      );
      if (_room != room) {
        await track.stop();
        return;
      }
      _published = (
        microphone: preferences.microphone,
        processing: _processing,
        quality: quality,
      );
      // Turned off, or the talk key pressed, while it was starting.
      muted = _keepMuted || serverMuted || away;
      if (muted) {
        await _unpublish(lk.TrackSource.microphone);
      } else {
        await _applyMicrophone();
      }
    } catch (e) {
      debugPrint('microphone unavailable: $e');
      // LiveKit stops only a track that it has started itself.
      await track?.stop();
      // Left meanwhile: what is said now belongs to another call.
      if (_room != room) return;
      muted = true;
      error = _texts.voiceMicrophoneUnavailable;
    }
    await _mixedSoundFollows();
    // After the microphone permission: the service needs it.
    unawaited(_syncService());
    _refreshMicStates();
  }

  Future<void> _receiveKey(String from, String envelope) async {
    if (!_granted) return;
    final sender = _participants.where((p) => p.device == from).firstOrNull;
    if (sender == null) return;
    try {
      final mine = _key;
      final key = CallKey.open(
        envelope: envelope,
        recipient: gateway.device.keys,
        senderPublicKey: sender.publicKey,
      );
      if (mine != null && !newerKey(key, mine)) {
        // Made by someone who never got ours, and sent to everyone.
        if (newerKey(mine, key)) _handOut(mine);
        key.dispose();
        return;
      }
      await _useKey(key);
      if (mine == null) {
        // While the leader had no key, nobody welcomed newcomers or rotated it.
        await _rotate();
      } else if (_iAmLeader(_participants)) {
        // Not [key], which another may have replaced by now.
        _handOut(_key!);
      }
      // Before the room is connected, [_connect] publishes once it's done.
      if (mine == null && state == VoiceState.waitingForKey) {
        await _publishMicrophone();
      }
    } catch (e) {
      debugPrint('rejected a call key envelope: $e');
    }
  }

  /// The leader has the smallest session id. Our own counts whether or not it
  /// is [among] them: servers up to 1.13 may tell of somebody else's seat
  /// before ours.
  bool _iAmLeader(Iterable<Participant> among) {
    final session = gateway.sessionId;
    if (_key == null || session == null) return false;
    return among.every((p) => session.compareTo(p.session) <= 0);
  }

  /// Hands the current key to someone who just came in.
  void _welcome(Participant newcomer) {
    final key = _key;
    if (newcomer.session == gateway.sessionId ||
        key == null ||
        channel == null) {
      return;
    }
    if (!_iAmLeader(
      _participants.where((p) => p.session != newcomer.session),
    )) {
      return;
    }
    _sendKey(key, newcomer);
  }

  /// As the leader: a new key for everyone here.
  Future<void> _rotate() async {
    final key = _key;
    if (key == null || !_iAmLeader(_participants)) return;
    final next = key.next();
    _handOut(next);
    await _useKey(next);
  }

  void _handOut(CallKey key) {
    for (final p in _participants) {
      if (p.session != gateway.sessionId) _sendKey(key, p);
    }
  }

  void _sendKey(CallKey key, Participant to) {
    final envelope = key.seal(
      channel: channel!,
      sender: gateway.device.keys,
      recipientPublicKey: to.publicKey,
    );
    gateway.send('send_key_envelope', {
      'to': to.device,
      'envelope': jsonDecode(envelope),
    });
  }

  /// One round of stats for [link], from the call's connections. Each
  /// getStats() is one call into WebRTC, made only while the numbers are on
  /// screen.
  Future<LinkSample?> _sampleLink(Duration at) async {
    final room = _room;
    final local = room?.localParticipant;
    if (local == null || state != VoiceState.connected) return null;
    final microphone = _microphone?.mediaStreamTrack.id;
    final reports = await Future.wait([
      for (final connection in _audio.connections)
        connection.getStats().catchError((Object e) {
          // Closed just now; the next round won't ask it.
          debugPrint('no stats this time: $e');
          return const <rtc.StatsReport>[];
        }),
    ]);
    if (room != _room) return null;
    return readStats(
      at,
      microphone: [
        if (microphone != null)
          for (final connection in reports) ...ofTrack(connection, microphone),
      ],
      others: reports,
    );
  }

  /// livekit_client polls `getStats()` every two seconds for every track it
  /// starts, only to emit bitrate events nothing here listens to: in a call
  /// of ten that is five calls a second for nothing (WLK-36, ADR-0019). The
  /// SDK starts a track right after the events announcing it, and again
  /// when it restarts one (unmuting, another device), so the sweep runs
  /// once those are done and covers every track. Our own numbers come from
  /// [LinkMonitor], which runs only while something shows them.
  void _quietStats() => Timer.run(() {
    final room = _room;
    if (room == null) return;
    final participants = <lk.Participant>[
      ?room.localParticipant,
      ...room.remoteParticipants.values,
    ];
    for (final participant in participants) {
      for (final publication in participant.trackPublications.values) {
        // Internal, but the only way short of a fork; check it at every
        // livekit_client update: track.dart, startMonitor().
        // ignore: invalid_use_of_internal_member
        publication.track?.stopMonitor();
      }
    }
  });

  void _refreshMicStates() {
    final room = _room;
    if (room == null) return;
    micOff = {
      if (room.localParticipant case final local?
          when !local.isMicrophoneEnabled())
        local.identity,
      for (final remote in room.remoteParticipants.values)
        if (!remote.isMicrophoneEnabled()) remote.identity,
    };
    notifyListeners();
  }
}
