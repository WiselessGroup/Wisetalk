// The game in the call I am in. The server is its master and sends the whole
// of it, as I may see it, on every change: the latest view is all there is to
// keep. The same rules as the web client's lib/games/table.svelte.ts.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'games.dart';
import 'gateway.dart';
import 'howly/howly.dart';
import 'protocol.dart';
import 'sounds.dart';
import 'voice.dart';

/// The owl hoots when this much is left of a phase or of my turn, unless the
/// phase was hardly longer.
const _hurryMs = 10000;

class GameTable extends ChangeNotifier {
  GameTable(this.gateway, this.voice, {int Function()? clock})
    : _clock = clock ?? _systemClock {
    _subscription = gateway.events.listen(_onEvent);
    voice.addListener(_voiceChanged);
    voice.speakers.addListener(_heard);
  }

  static int _systemClock() => DateTime.now().millisecondsSinceEpoch;

  final Gateway gateway;
  final Voice voice;
  final int Function() _clock;
  late final StreamSubscription<GatewayEvent> _subscription;

  ({String channel, GameView game})? _latest;

  /// How far the server's clock is ahead of ours.
  int _ahead = 0;
  Timer? _hurry;

  /// How long the phase was when I first saw it, in milliseconds.
  int span = 0;

  /// Our host.
  late final howly = Howly(voice, () => _now);

  /// What a screen reader says next. Never a secret: people play with their
  /// speakers on.
  final said = ValueNotifier('');

  /// What is left of the phase in whole seconds, `null` without an end; ticks
  /// while something listens.
  late final ValueListenable<int?> left = _Countdown(this, (g) => g.deadline);

  /// The same of the turn, where the phase goes on after it.
  late final ValueListenable<int?> turnLeft = _Countdown(
    this,
    (game) => switch (game.stage) {
      SpyView(phase: SpyHints(:final turnEnds)) => turnEnds,
      _ => null,
    },
  );

  /// `null` when nothing is on the table, or I am not in the call.
  GameView? get game =>
      _latest?.channel == voice.channel ? _latest?.game : null;

  /// My seat, also once I gave it up; `null` when I watch.
  Player? get me => player(game?.you);

  bool get playing => me != null && !me!.gone;

  /// I may run the game: start it, go on, take seats away, end it.
  bool get manages =>
      gateway.channel(voice.channel ?? '')?.can('MANAGE') ?? false;

  /// My screen is on show, and my cards with it.
  bool get sharing => voice.screen;

  Player? player(String? id) =>
      game?.players.where((p) => p.id == id).firstOrNull;

  String nameOf(String id) => switch (player(id)) {
    final player? => called(player),
    null => '…',
  };

  String called(Player player) => gateway.nameOf(player.account, player.name);

  /// Who sits at the table with this seat in the call.
  Player? seatOf(String session) =>
      game?.players.where((p) => p.session == session).firstOrNull;

  /// Those in the call who would only watch the round, by name.
  List<String> get standing => [
    for (final p
        in gateway.channel(voice.channel ?? '')?.participants ??
            const <Participant>[])
      if (p.session != gateway.sessionId && seatOf(p.session) == null)
        gateway.nameOf(p.account, p.displayName),
  ];

  /// The call is on its way up or back. A move refused now would take me out
  /// of it, as a refused join does.
  bool get reconnecting => voice.state == VoiceState.joining;

  /// `null` for who is out of the call.
  ValueListenable<bool>? speaks(Player player) => switch (player.session) {
    final session? => voice.speakers.of(session),
    null => null,
  };

  Uri? avatarOf(Player player) => gateway.avatar(player.account, player.avatar);

  void send(GameAction action) {
    if (reconnecting) return;
    gateway.send('game', {'action': action.json});
  }

  void announce(String text) => said.value = text;

  (String, Future<List<PresetCharacter>>)? _characters;

  /// The characters of this game's preset; [GameAction.choose] names them by
  /// their index here.
  Future<List<PresetCharacter>> characters() {
    final id = '${game?.id} ${game?.round}';
    if (_characters case (final last, final list) when last == id) return list;
    final list = gateway.session.api.gameCharacters(voice.channel ?? '');
    _characters = (id, list);
    // A failed one is asked for again.
    list.ignore();
    list.onError((_, _) {
      _characters = null;
      return const [];
    });
    return list;
  }

  (String, Object)? _desk;

  /// What a round keeps on this device between its phases and shares between
  /// the table and the pins on people: made by [make] once a round. The table
  /// speaks for a desk that notifies.
  T desk<T extends Object>(T Function() make) {
    final id = '${game?.id} ${game?.round}';
    if (_desk case (final last, final T desk) when last == id) return desk;
    if (_desk case (_, final Listenable last)) {
      last.removeListener(notifyListeners);
    }
    final desk = make();
    if (desk is Listenable) desk.addListener(notifyListeners);
    _desk = (id, desk);
    return desk;
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    voice.removeListener(_voiceChanged);
    voice.speakers.removeListener(_heard);
    _hurry?.cancel();
    said.dispose();
    howly.dispose();
    super.dispose();
  }

  int get _now => _clock() + _ahead;

  void _voiceChanged() {
    voice.hush(game?.stage.hush ?? false);
    final left = _latest != null && _latest!.channel != voice.channel;
    if (left || voice.channel == null) howly.stop();
    howly.tune();
  }

  void _heard() => howly.hear(somebody: voice.speakers.now.isNotEmpty);

  void _onEvent(GatewayEvent event) {
    final data = event.data;
    switch (event.type) {
      case 'ready' || 'voice_granted':
        // Back after a drop, or in the call again: the game may be over, and
        // nobody told me while I was away.
        final channel = _latest?.channel;
        if (channel != null && gateway.channel(channel)?.game == null) {
          _put(null);
        }
      case 'game':
        final channel = (data as Map<String, dynamic>)['channel'] as String;
        if (channel != voice.channel) return;
        final game = data['game'] as Map<String, dynamic>?;
        _take(channel, game == null ? null : GameView.fromJson(game));
    }
  }

  void _take(String channel, GameView? game) {
    if (game == null) return _put(null);
    final before = _latest?.channel == channel ? _latest!.game : null;
    if (before?.id == game.id && game.revision < before!.revision) return;
    _ahead = game.now - _clock();
    if (game.deadline != before?.deadline) {
      span = _spanOf(game);
    }
    _put((channel: channel, game: game));
    if (cueFor(before, game) case final cue?) howly.hoot(cue);
    final wait = (hurryFor(game) ?? 0) - game.now - _hurryMs;
    if (wait > 0 && span > _hurryMs * 1.5) {
      _hurry = Timer(Duration(milliseconds: wait), () {
        if (this.game != null) howly.hoot(Cue.time);
      });
    }
  }

  void _put(({String channel, GameView game})? latest) {
    _hurry?.cancel();
    final before = game;
    _latest = latest;
    _voiceChanged();
    howly.follow(before, game);
    notifyListeners();
  }
}

/// The hints of Spy go on after an accusation, so what is left of them is not
/// all there was.
int _spanOf(GameView game) => switch ((game.stage, game.setup)) {
  (SpyView(phase: SpyHints()), final SpySetup setup) =>
    setup.minutesAmong(game.players.length) * 60000,
  _ => (game.deadline ?? game.now) - game.now,
};

/// Whole seconds until [deadline], as a clock shows them: 1 until the very
/// end.
int secondsUntil(int deadline, int now) =>
    ((deadline - now) / 1000).ceil().clamp(0, 1 << 31);

class _Countdown extends ChangeNotifier implements ValueListenable<int?> {
  _Countdown(this._table, this._end);

  final GameTable _table;
  final int? Function(GameView game) _end;
  Timer? _timer;

  @override
  int? get value => switch (_deadline) {
    null => null,
    final deadline => secondsUntil(deadline, _table._now),
  };

  int? get _deadline => switch (_table.game) {
    null => null,
    final game => _end(game),
  };

  @override
  void addListener(VoidCallback listener) {
    if (!hasListeners) {
      _table.addListener(_changed);
      _wait();
    }
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _table.removeListener(_changed);
    _timer?.cancel();
  }

  void _changed() {
    _wait();
    notifyListeners();
  }

  void _wait() {
    _timer?.cancel();
    final deadline = _deadline;
    if (deadline == null) return;
    final left = deadline - _table._now;
    if (left <= 0) return;
    final next = left % 1000;
    _timer = Timer(Duration(milliseconds: next == 0 ? 1000 : next), _changed);
  }
}

// Which hoot a change of the game deserves. Only of what everybody at the
// table knows: a sound from somebody's speakers must not tell who they are.

/// Whose turn it is, in the games where one person speaks.
String? turnOf(Stage stage) => switch (stage) {
  SpyView(phase: SpyHints(:final turn)) => turn,
  WhoAmIView(phase: WhoAmIQuestions(:final turn)) => turn,
  _ => null,
};

@visibleForTesting
Cue? cueFor(GameView? before, GameView after) {
  if (before?.id != after.id) return null;
  final (was, stage) = (before!.stage, after.stage);
  if (phaseOf(was) != phaseOf(stage)) {
    if (was is Lobby) return Cue.deal;
    final cue = switch (stage) {
      MafiaView(phase: MafiaNight()) => Cue.nightfall,
      MafiaView(phase: MafiaDay()) => Cue.dawn,
      MafiaView(phase: MafiaVote()) ||
      SpyView(phase: SpyAccusation() || SpyJudging() || SpyLastVote()) ||
      WhoAmIView(phase: WhoAmIJudging()) => Cue.vote,
      SpyView(phase: SpyFinished()) ||
      MafiaView(phase: MafiaFinished()) ||
      WhoAmIView(phase: WhoAmIFinished()) => Cue.win,
      _ => null,
    };
    if (cue != null) return cue;
  }
  final turn = turnOf(stage);
  return turn != null && turn == after.you && turn != turnOf(was)
      ? Cue.turn
      : null;
}

/// When the time I have to hurry for is up, if I have to.
@visibleForTesting
int? hurryFor(GameView game) => switch (game.stage) {
  _ when game.you == null || !game.running => null,
  WhoAmIView(phase: WhoAmIQuestions(:final turn)) when turn != game.you => null,
  MafiaView(phase: MafiaNight() || MafiaVerdict()) => null,
  SpyView(phase: SpyHints(:final turn, :final turnEnds?))
      when turn == game.you =>
    turnEnds,
  _ => game.deadline,
};
