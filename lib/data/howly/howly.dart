// Howly, the owl who hosts the games: she says what begins, so that nobody at
// the table has to. One line at a time; what the game has left behind is not
// said any more. The web client's lib/games/howly/howly.svelte.ts.

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../games.dart';
import '../language.dart';
import '../preferences.dart';
import '../sounds.dart';
import '../voice.dart';
import 'captions.dart';
import 'moments.dart';

/// Howly speaks these; whoever reads another language hears her in English.
const tongues = ['ru', 'en'];

/// A remark within a phase, such as "the turn moves on", is worth nothing much
/// later.
const _remarkKeeps = 8000;
const _breath = 350;

/// The hoot for my turn goes first.
const _hootLasts = 700;
const _silence = Duration(seconds: 50);

/// What is left of her voice while somebody talks.
const _ducked = 0.55;

typedef _Queued = ({String id, int wait, int? until});

typedef Speaker = Future<Speech?> Function(
  String tongue,
  String id, {
  required String? output,
  required double volume,
});

Future<Speech?> _speak(
  String tongue,
  String id, {
  required String? output,
  required double volume,
}) async {
  final ByteData file;
  try {
    file = await rootBundle.load('assets/howly/$tongue/$id.ogg');
  } on FlutterError catch (e) {
    debugPrint('Howly has no recording: $e');
    return null;
  }
  return sounds.speak(
    Uint8List.sublistView(file),
    output: output,
    volume: volume,
  );
}

class Howly extends ChangeNotifier {
  Howly(this._voice, this._clock, {Speaker speak = _speak}) : _speaker = speak {
    preferences.addListener(tune);
  }

  final Voice _voice;

  /// The server's.
  final int Function() _clock;
  final Speaker _speaker;

  Preferences get preferences => _voice.preferences;

  /// What is written next to her now.
  String get caption => _caption;
  String _caption = '';

  bool get speaking => _speaking;
  bool _speaking = false;

  /// She has said something that can be said again.
  bool get repeats => _last != null;
  String? _last;

  GameView? _game;
  Object? _scene;
  final _queue = <_Queued>[];
  Speech? _speech;

  /// Counts what was started and cut off: a line goes on only while its
  /// number is up.
  int _run = 0;
  bool _talking = false;

  /// The last recording did not play: until one does, the hoots are back.
  bool _hoarse = false;
  bool _hootAfter = false;
  int _quietUntil = 0;
  bool _somebodyTalks = false;
  Object? _idled;
  Object? _reminded;
  (Timer, Completer<void>)? _pause;
  Timer? _reminder;
  Timer? _quiet;
  Timer? _fade;

  String get tongue =>
      preferences.howlyLanguage ??
      (textsFor(preferences.language.value).localeName == 'ru' ? 'ru' : 'en');

  bool get _voiced =>
      preferences.howly &&
      preferences.howlyVolume > 0 &&
      _voice.state == VoiceState.connected &&
      !_voice.away;

  /// The table changed, or was cleared.
  void follow(GameView? before, GameView? after) {
    _game = after;
    final scene = after == null ? null : sceneOf(after);
    final moved = scene != _scene;
    _scene = scene;
    _remind(after);
    if (moved) {
      _queue.clear();
      // A sentence she has begun may end, one that waits for its moment has
      // missed it.
      if (!_speaking) _cut();
      _waitForSilence();
    }
    // Back from a lost connection, or here in the middle of it: the news is
    // old.
    if (_voice.state != VoiceState.connected) return;
    final lines = momentsOf(before, after);
    if (lines.isEmpty) return;
    final until = moved ? null : _clock() + _remarkKeeps;
    final game = (after ?? before)!.id;
    if (moved) _cut();
    _say([
      for (final line in lines)
        (id: lineId(game, line), wait: line.wait, until: until),
    ]);
  }

  /// The hoot of a change of the game: she speaks for most of them herself.
  void hoot(Cue cue) {
    final speaks = _voiced && !_hoarse;
    final busy = speaks && (_talking || _queue.isNotEmpty);
    if (cue == Cue.turn && busy) {
      if (_speaking) {
        _hootAfter = true;
      } else {
        _hootNow();
      }
      return;
    }
    if (!busy && !(cue == Cue.time && speaks && _countsDown)) _voice.cue(cue);
  }

  void _hootNow() {
    _quietUntil = _clock() + _hootLasts;
    _voice.cue(Cue.turn);
  }

  /// Whether somebody in the call talks.
  void hear({required bool somebody}) {
    if (somebody == _somebodyTalks) return;
    _somebodyTalks = somebody;
    tune();
    _waitForSilence();
  }

  /// After a change of what her volume depends on.
  void tune() => _speech?.volume = _volume;

  double get _volume =>
      _voiced ? preferences.howlyVolume * (_somebodyTalks ? _ducked : 1) : 0;

  void repeat() {
    final last = _last;
    if (last == null) return;
    _cut();
    _say([(id: last, wait: 0, until: null)]);
  }

  /// How far her beak is open, 0 to 1. Without a voice it moves as if she had
  /// one.
  double get loudness {
    if (!_speaking) return 0;
    if (_speech case final speech?) return speech.loudness;
    final now = _clock();
    return max(0, sin(now / 70) * sin(now / 310)) * 0.8;
  }

  void stop() {
    _reminder?.cancel();
    _quiet?.cancel();
    _reminded = null;
    _queue.clear();
    _cut();
  }

  @override
  void dispose() {
    preferences.removeListener(tune);
    stop();
    super.dispose();
  }

  void _remind(GameView? game) {
    final what = game?.deadline == null ? null : (_scene, game!.deadline);
    if (what == _reminded) return;
    _reminded = what;
    _reminder?.cancel();
    final reminder = game == null ? null : reminderOf(game);
    if (reminder == null) return;
    _reminder = Timer(
      Duration(milliseconds: reminder.at - game!.now),
      () => _remarkOn(reminder.line),
    );
  }

  bool get _countsDown => switch (_game) {
    null => false,
    final game => reminderOf(game)?.line.moment == 'any.ten_seconds_left',
  };

  void _waitForSilence() {
    _quiet?.cancel();
    if (!_somebodyTalks && _game != null) _quiet = Timer(_silence, _remark);
  }

  /// Once in a phase, and only when nothing else is to be said.
  void _remark() {
    final game = _game;
    if (game == null || _idled == _scene || _talking) return;
    final line = idleOf(game, _clock());
    if (line == null) return;
    _idled = _scene;
    _remarkOn(line);
  }

  void _remarkOn(Line line) {
    final game = _game;
    if (game == null || _voice.state != VoiceState.connected) return;
    _say([
      (id: lineId(game.id, line), wait: 0, until: _clock() + _remarkKeeps),
    ]);
  }

  void _cut() {
    _run++;
    _talking = false;
    _fade?.cancel();
    if (_pause case (final timer, final pause)?) {
      timer.cancel();
      if (!pause.isCompleted) pause.complete();
    }
    _speech?.stop();
    _speech = null;
    _hootAfter = false;
    _show('', speaking: false);
  }

  void _show(String caption, {required bool speaking}) {
    if (caption == _caption && speaking == _speaking) return;
    _caption = caption;
    _speaking = speaking;
    notifyListeners();
  }

  void _say(List<_Queued> lines) {
    _queue.addAll(lines);
    if (!_talking) unawaited(_talk());
  }

  Future<void> _wait(int milliseconds) {
    if (milliseconds <= 0) return Future.value();
    final pause = Completer<void>();
    _pause = (
      Timer(Duration(milliseconds: milliseconds), pause.complete),
      pause,
    );
    return pause.future;
  }

  Future<void> _talk() async {
    _talking = true;
    final run = ++_run;
    final begun = _clock();
    while (_queue.isNotEmpty) {
      final (:id, :wait, :until) = _queue.removeAt(0);
      if (until != null && _clock() > until) continue;
      final text = (await _linesIn(preferences.language.value))[id]!;
      if (run != _run) return;
      await _wait(max(begun + wait, _quietUntil) - _clock());
      if (run != _run) return;

      final speech = _voiced
          ? await _speaker(
              tongue,
              id,
              output: preferences.speaker,
              volume: _volume,
            )
          : null;
      if (run != _run) {
        speech?.stop();
        return;
      }
      if (_voiced) _hoarse = speech == null;
      _speech = speech;
      tune();
      _last = id;
      _fade?.cancel();
      final parts = captionsOf(text);
      for (final part in parts) {
        _show(part, speaking: true);
        await _wait(
          speech == null
              ? readingTime(part)
              : speech.milliseconds * part.length ~/ text.length,
        );
        if (run != _run) return;
      }
      _speech = null;
      _show(_caption, speaking: false);
      if (_hootAfter) {
        _hootAfter = false;
        _hootNow();
      }
      // A voice may be faster than an eye.
      _fade = Timer(
        Duration(
          milliseconds: speech == null ? 600 : readingTime(parts.last) ~/ 2,
        ),
        () => _show('', speaking: _speaking),
      );
      await _wait(_breath);
      if (run != _run) return;
    }
    _talking = false;
  }
}

final _lines = <String, Map<String, String>>{};

/// What she says in the person's language, by the ids of the lines.
Future<Map<String, String>> _linesIn(String? language) async {
  final name = textsFor(language).localeName;
  if (_lines[name] case final lines?) return lines;
  final json = await rootBundle.loadString(
    'assets/howly/lines/$name.json',
    cache: false,
  );
  return _lines[name] = (jsonDecode(json) as Map<String, dynamic>).cast();
}
