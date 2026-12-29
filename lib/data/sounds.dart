// Owl hoots for people coming into and leaving your call, the web client's
// lib/sounds.ts: made on the fly, nothing to download or license. Arriving
// hoots go up a fourth (G4 to C5), leaving ones come back down (C5 to G4),
// softer. Someone else stepping away gets a sleepy owl, two hoots lower and
// slower, each sagging like a yawn; coming back, one short bright hoot
// (WLK-42). Someone raising a hand is a single soft hoot that asks: it ends
// higher than it began. Shortcuts answer with ticks of the same make
// (ADR-0027): one sliding down when the microphone goes off, up when it comes
// on, two for stepping away and coming back. The games have an owl for a
// master: short hoots deal the cards, two rising ones say it is your turn,
// slow sinking ones bring the night and rising ones the morning. Android plays them in Kotlin as
// voice call sounds. Desktops play them on the output the call uses through
// the Rust bridge (WLK-8: PulseAudio, WASAPI, CoreAudio); where that fails,
// and on iOS, audioplayers plays a WAV file made once per run on the system's
// default output. Settings play their test the same way, and on Android as
// media: outside a call there is no call's route. Howly's recordings go the
// same ways, and on Linux and Windows into the call's own sound where one
// plays (rust/src/speech.rs).

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../src/rust/api/sound.dart';
import '../src/rust/api/speech.dart';

enum Cue {
  join(392, 523.25, 0.112),
  leave(523.25, 392, 0.084),
  mute(1046.5, 784, 0.07, ticks: 1),
  unmute(784, 1046.5, 0.07, ticks: 1),
  away(1046.5, 784, 0.07, ticks: 2),
  back(784, 1046.5, 0.07, ticks: 2),
  asleep(293.66, 220, 0.07, sleepy: true),
  awake(392, 392, 0.06, bright: true),
  hand(293.66, 293.66, 0.05, asks: true),
  deal.game(0.05, 0.02, [
    (_g4, 0.15, _plain),
    (_g4, 0.15, _plain),
    (_c5, 0.18, _plain),
  ]),
  turn.game(0.09, 0.04, [(_c5, 0.16, _plain), (_e5, 0.26, (0.94, 1.03, 0.06))]),
  time.game(0.07, 0.12, [(_d4, 0.15, _plain), (_d4, 0.15, _plain)]),
  nightfall.game(0.07, 0.1, [
    (_g4, 0.42, (0.98, 0.92, 0.1)),
    (_d4, 0.5, (0.98, 0.9, 0.12)),
    (_a3, 0.8, (0.98, 0.86, 0.14)),
  ]),
  dawn.game(0.065, 0.05, [
    (_d4, 0.3, (0.92, 1, 0.1)),
    (_g4, 0.3, (0.92, 1, 0.1)),
    (_c5, 0.5, (0.94, 1.02, 0.12)),
  ]),
  vote.game(0.1, 0.08, [
    (_a3, 0.22, (1.06, 0.92, 0.03)),
    (_a3, 0.3, (1.06, 0.9, 0.03)),
  ]),
  win.game(0.075, 0.03, [
    (_g4, 0.15, _plain),
    (_c5, 0.15, _plain),
    (_e5, 0.15, _plain),
    (_g4 * 2, 0.45, (0.96, 0.99, 0.05)),
  ]);

  const Cue(
    this.first,
    this.second,
    this.level, {
    this.ticks = 0,
    this.sleepy = false,
    this.bright = false,
    this.asks = false,
  }) : hoots = const [],
       gap = 0;

  const Cue.game(this.level, this.gap, this.hoots)
    : first = 0,
      second = 0,
      ticks = 0,
      sleepy = false,
      bright = false,
      asks = false;

  /// Hoots: the first and second note. Ticks: where each starts and ends.
  final double first;
  final double second;
  final double level;

  /// How many ticks; none for the owl's hoots.
  final int ticks;

  /// Someone else stepped away: slow hoots sagging like a yawn.
  final bool sleepy;

  /// Someone else came back: one short hoot rising fast, on [first].
  final bool bright;

  /// Someone else raised a hand: one soft hoot going up, on [first].
  final bool asks;

  /// The hoots of a game, [gap] seconds apart: pitch, length and how the
  /// pitch moves, see [_hoot].
  final List<(double, double, (double, double, double))> hoots;
  final double gap;
}

const _a3 = 220.0;
const _d4 = 293.66;
const _g4 = 392.0;
const _c5 = 523.25;
const _e5 = 659.26;

/// A hoot's usual `from`, `to` and `rise`.
const _plain = (0.96, 0.97, 0.06);

const _rate = 48000;
const _android = MethodChannel('net.wiseless.wisetalk/sound');

class Sounds {
  static const rate = _rate;

  final _pcm = <Cue, Uint8List>{};
  final _files = <Cue, String>{};
  final _players = <Cue, AudioPlayer>{};

  /// The recording playing now, and its player where audioplayers has it.
  Object? _recording;
  AudioPlayer? _player;

  /// Whether the Rust bridge can play on a chosen output here.
  bool _native = true;

  /// Plays [cue] on [output], the device id the call plays on (`null` for
  /// the system's default); a cue is never worth an error.
  Future<void> play(Cue cue, {String? output}) async {
    try {
      final pcm = _pcm[cue] ??= synthesize(cue);
      if (Platform.isAndroid) {
        await _android.invokeMethod<void>('play', {'pcm': pcm, 'rate': _rate});
        return;
      }
      if (_native && await playSound(pcm: pcm, rate: _rate, device: output)) {
        return;
      }
      // Nothing to play it on here: audioplayers from now on.
      _native = false;
      final path = _files[cue] ??= await _write(cue, pcm);
      final player = _players[cue] ??= AudioPlayer()
        ..setReleaseMode(ReleaseMode.stop);
      await player.play(DeviceFileSource(path));
    } catch (e) {
      debugPrint('a sound cue did not play: $e');
    }
  }

  /// The sound for trying an output out.
  Future<void> playTest({String? output}) =>
      playRecording(_pcm[Cue.join] ??= synthesize(Cue.join), output: output);

  AudioPlayer? _host;
  bool _mixes = false;

  /// The line of Howly's that plays now, or played last.
  Speech? _line;

  /// Says a line of Howly's in place of the one before: [recording] is Opus in
  /// Ogg. `null` when no sound comes out.
  Future<Speech?> speak(
    Uint8List recording, {
    required String? output,
    required double volume,
  }) async {
    try {
      await _mixSpeech();
      final pcm = await decodeSpeech(file: recording);
      final speech = _line = Speech._(pcm);
      // One cut off while it was about to begin must not cut off the next.
      void controls(
        Future<void> Function(double volume) setVolume,
        Future<void> Function() stop,
      ) => speech
        .._setVolume = ((volume) async {
          if (_line == speech) await setVolume(volume);
        })
        .._stop = (() async {
          if (_line == speech) await stop();
        });
      final Future<bool> over;
      if (Platform.isAndroid) {
        controls(
          (volume) => _android.invokeMethod('volume', volume),
          () => _android.invokeMethod('hush'),
        );
        over = _android
            .invokeMethod<bool>('speak', {
              'pcm': pcm,
              'rate': _rate,
              'volume': volume,
            })
            .then((played) => played ?? false);
      } else if (_native) {
        controls(
          (volume) async => setSpeechVolume(volume: volume),
          () async => stopSpeech(),
        );
        setSpeechVolume(volume: volume);
        over = playSpeech(pcm: pcm, device: output, run: stopSpeech());
      } else {
        over = Future.value(false);
      }
      // What can't play says so at once.
      final plays = await Future.any([
        over,
        Future.delayed(const Duration(milliseconds: 80), () => true),
      ]);
      if (plays) return speech;
      if (Platform.isAndroid) return null;
      _native = false;
      final folder = await getTemporaryDirectory();
      final file = File('${folder.path}/wisetalk-howly.wav');
      await file.writeAsBytes(_wav(pcm));
      final player = _host ??= AudioPlayer()..setReleaseMode(ReleaseMode.stop);
      controls(player.setVolume, player.stop);
      await player.play(DeviceFileSource(file.path), volume: volume);
      return speech.._begin();
    } catch (e) {
      debugPrint('Howly does not speak: $e');
      return null;
    }
  }

  /// Lets a call play her along with its people: its echo canceller knows
  /// nothing of what is played beside it.
  Future<void> _mixSpeech() async {
    if (_mixes || !(Platform.isLinux || Platform.isWindows)) return;
    _mixes = true;
    final mixer = speechMixer();
    if (mixer == null) return;
    await const MethodChannel('net.wiseless.wisetalk/app_sound')
        .invokeMethod<bool>('mixSpeech', mixer);
    // WebRTC asks for sound every 10 ms, and by then it is known to.
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }

  /// Plays 16-bit mono [pcm] at [rate] on [output] until it ends or [stop]
  /// is called. Unlike a cue it throws when it can't.
  Future<void> playRecording(Uint8List pcm, {String? output}) async {
    await stop();
    final token = _recording = Object();
    try {
      if (!Platform.isAndroid && _native) {
        if (await playSound(pcm: pcm, rate: _rate, device: output)) return;
        _native = false;
      }
      final folder = await getTemporaryDirectory();
      final file = File('${folder.path}/wisetalk-recording.wav');
      final player = AudioPlayer();
      try {
        await player.setReleaseMode(ReleaseMode.stop);
        await file.writeAsBytes(_wav(pcm));
        if (_recording != token) return;
        _player = player;
        final over = player.onPlayerStateChanged.firstWhere(
          (state) => state != PlayerState.playing,
        );
        await player.play(DeviceFileSource(file.path));
        await over;
      } finally {
        if (_player == player) _player = null;
        await player.dispose();
        // Somebody's voice doesn't stay behind on the disk.
        if (await file.exists()) await file.delete();
      }
    } finally {
      if (_recording == token) _recording = null;
    }
  }

  /// Stops [playRecording]; does nothing while it isn't playing.
  Future<void> stop() async {
    if (_recording == null) return;
    _recording = null;
    try {
      if (_player case final player?) {
        await player.stop();
      } else if (!Platform.isAndroid && _native) {
        // Nothing to play stops what plays (rust/src/sound.rs).
        await playSound(pcm: Uint8List(0), rate: _rate);
      }
    } catch (e) {
      debugPrint('cannot stop a sound: $e');
    }
  }

  Future<String> _write(Cue cue, Uint8List pcm) async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/wisetalk-${cue.name}.wav');
    await file.writeAsBytes(_wav(pcm));
    return file.path;
  }
}

/// A line of Howly's that has begun to play.
class Speech {
  Speech._(this._pcm);

  /// Without a sound, for tests.
  @visibleForTesting
  Speech.silent(this._pcm, {VoidCallback? onStop}) {
    _setVolume = (_) async {};
    _stop = () async => onStop?.call();
  }

  final Uint8List _pcm;
  final _clock = Stopwatch()..start();
  late Future<void> Function(double volume) _setVolume;
  late Future<void> Function() _stop;

  int get milliseconds => _pcm.length * 500 ~/ _rate;

  double? _volume;
  set volume(double volume) {
    if (volume == _volume) return;
    _volume = volume;
    _quietly(_setVolume(volume));
  }

  void stop() => _quietly(_stop());

  void _begin() => _clock.reset();

  void _quietly(Future<void> done) => unawaited(
    done.catchError((Object e) => debugPrint('Howly does not listen: $e')),
  );

  /// How loud she is at this moment, 0 to 1.
  double get loudness {
    const window = 1024;
    final data = ByteData.sublistView(_pcm);
    final from = _clock.elapsedMilliseconds * _rate ~/ 1000;
    final to = min(from + window, data.lengthInBytes ~/ 2);
    if (from >= to) return 0;
    var power = 0.0;
    for (var i = from; i < to; i++) {
      final sample = data.getInt16(i * 2, Endian.little) / 32768;
      power += sample * sample;
    }
    return min(1, sqrt(power / window) * 5);
  }
}

/// The app's one set of cues.
final sounds = Sounds();

/// A cue as 16-bit mono PCM: two hoots, the second a little longer, or
/// its ticks.
@visibleForTesting
Uint8List synthesize(Cue cue) {
  const start = 0.02;
  final Float64List samples;
  if (cue.hoots.isNotEmpty) {
    final length = cue.hoots.fold(0.0, (sum, h) => sum + h.$2 + cue.gap);
    samples = Float64List((_rate * (start + length + 0.1)).round());
    var at = start;
    for (final (pitch, length, (from, to, rise)) in cue.hoots) {
      _hoot(
        samples,
        at,
        pitch,
        cue.level,
        length,
        from: from,
        to: to,
        rise: rise,
      );
      at += length + cue.gap;
    }
  } else if (cue.sleepy) {
    samples = Float64List((_rate * 1.05).round());
    _hoot(samples, start, cue.first, cue.level, 0.34, to: 0.9, rise: 0.1);
    _hoot(samples, start + 0.46, cue.second, cue.level, 0.5, to: 0.84);
  } else if (cue.bright) {
    samples = Float64List((_rate * 0.25).round());
    _hoot(
      samples,
      start,
      cue.first,
      cue.level,
      0.16,
      from: 0.84,
      to: 1.03,
      rise: 0.04,
    );
  } else if (cue.asks) {
    samples = Float64List((_rate * 0.35).round());
    _hoot(
      samples,
      start,
      cue.first,
      cue.level,
      0.26,
      from: 0.94,
      to: 1.12,
      rise: 0.08,
    );
  } else if (cue.ticks == 0) {
    samples = Float64List((_rate * 0.6).round());
    _hoot(samples, start, cue.first, cue.level, 0.2);
    _hoot(samples, start + 0.26, cue.second, cue.level, 0.26);
  } else {
    samples = Float64List((_rate * (0.1 + cue.ticks * 0.1)).round());
    for (var i = 0; i < cue.ticks; i++) {
      _tick(samples, start + i * 0.1, cue.first, cue.second, cue.level);
    }
  }
  final pcm = ByteData(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    final value = (samples[i] * 32767).round().clamp(-32768, 32767);
    pcm.setInt16(i * 2, value, Endian.little);
  }
  return pcm.buffer.asUint8List();
}

/// One hoot: a soft round tone that swells in, lifts and sags a little,
/// with a faint octave above for the breathy edge of an owl's call. The
/// pitch glides from [from] × [pitch] up to [pitch] in [rise] seconds, then
/// to [to] × [pitch] by the end.
void _hoot(
  Float64List out,
  double at,
  double pitch,
  double level,
  double length, {
  double from = 0.96,
  double to = 0.97,
  double rise = 0.06,
}) {
  double gain(double t) {
    if (t < 0.05) return level * t / 0.05;
    final fall = length - 0.09;
    if (t < fall) return level;
    if (t > length) return 0;
    return level * pow(0.0001 / level, (t - fall) / 0.09);
  }

  double frequency(double f, double t) => t < rise
      ? f * from + f * (1 - from) * t / rise
      : f + f * (to - 1) * (t - rise) / (length - rise);

  final first = (at * _rate).round();
  final count = ((length + 0.02) * _rate).round();
  var phase1 = 0.0;
  var phase2 = 0.0;
  for (var i = 0; i < count && first + i < out.length; i++) {
    final t = i / _rate;
    phase1 += 2 * pi * frequency(pitch, t) / _rate;
    phase2 += 2 * pi * frequency(pitch * 2, t) / _rate;
    out[first + i] += gain(t) * (sin(phase1) + 0.12 * sin(phase2));
  }
}

/// One tick: a short sine sliding from [from] to [to], struck and gone in
/// 70 ms, with the hoot's faint octave so the two sound related.
void _tick(Float64List out, double at, double from, double to, double level) {
  const length = 0.07;
  double gain(double t) =>
      t < 0.004 ? level * t / 0.004 : level * exp(-(t - 0.004) / 0.016);

  final first = (at * _rate).round();
  final count = (length * _rate).round();
  var phase1 = 0.0;
  var phase2 = 0.0;
  for (var i = 0; i < count && first + i < out.length; i++) {
    final t = i / _rate;
    final pitch = from + (to - from) * t / length;
    phase1 += 2 * pi * pitch / _rate;
    phase2 += 2 * pi * pitch * 2 / _rate;
    out[first + i] += gain(t) * (sin(phase1) + 0.12 * sin(phase2));
  }
}

/// [pcm] in a WAV file's clothes.
Uint8List _wav(Uint8List pcm) {
  final header = ByteData(44)
    ..setUint32(0, 0x52494646) // RIFF
    ..setUint32(4, 36 + pcm.length, Endian.little)
    ..setUint32(8, 0x57415645) // WAVE
    ..setUint32(12, 0x666d7420) // fmt
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little)
    ..setUint32(36, 0x64617461) // data
    ..setUint32(40, pcm.length, Endian.little);
  return Uint8List.fromList([...header.buffer.asUint8List(), ...pcm]);
}
