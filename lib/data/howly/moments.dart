// What Howly says to a change of the game, the web client's
// lib/games/howly/moments.ts: both must come to the same line. Whoever sits
// near somebody's speakers hears it, so the choice rests only on what
// everybody in the call sees: never on `you`, a card, a team, picks, checks,
// `hush` or anything that begins with `your`.

import 'dart:math';

import '../games.dart';

class Line {
  const Line(this.moment, this.n, {this.wait = 0});

  /// `<game>.<moment>`: an id without its variant.
  final String moment;

  /// Which time it is by the public count that grows with this moment.
  final int n;

  /// What the screen shows first, in milliseconds.
  final int wait;
}

/// How many variants of each moment were recorded.
const variants = {
  'any.not_enough_players': 2,
  'any.starting': 3,
  'any.one_minute_left': 3,
  'any.ten_seconds_left': 3,
  'any.player_left': 2,
  'any.called_off': 2,
  'any.play_again': 2,
  'any.goodbye': 2,
  'spy.table_opens': 4,
  'spy.theme_vote': 3,
  'spy.deal': 3,
  'spy.hints_begin': 3,
  'spy.next_circle': 6,
  'spy.accusation': 4,
  'spy.vote_failed': 3,
  'spy.last_vote': 3,
  'spy.spy_guesses': 3,
  'spy.others_judge': 2,
  'spy.town_wins': 2,
  'spy.spies_win': 3,
  'spy.nobody_wins': 2,
  'spy.idle': 4,
  'mafia.table_opens': 2,
  'mafia.cards_dealt': 3,
  'mafia.first_night': 2,
  'mafia.night_falls': 6,
  'mafia.night_falls_plain': 3,
  'mafia.dawn_nobody_died': 3,
  'mafia.dawn_somebody_died': 3,
  'mafia.role_shown': 2,
  'mafia.role_hidden': 2,
  'mafia.discussion_begins': 3,
  'mafia.vote_begins': 3,
  'mafia.tie_revote': 2,
  'mafia.votes_counted': 3,
  'mafia.voted_out': 3,
  'mafia.nobody_voted_out': 2,
  'mafia.town_wins': 2,
  'mafia.mafia_wins': 2,
  'mafia.draw': 2,
  'mafia.idle': 3,
  'who_am_i.table_opens': 2,
  'who_am_i.choosing': 2,
  'who_am_i.dealt_random': 2,
  'who_am_i.questions_begin': 2,
  'who_am_i.next_turn': 4,
  'who_am_i.yes_streak': 3,
  'who_am_i.guessed_right': 3,
  'who_am_i.wrong_guess': 3,
  'who_am_i.others_judge': 2,
  'who_am_i.last_one_left': 2,
  'who_am_i.surrender': 2,
  'who_am_i.finish': 2,
  'who_am_i.idle': 3,
};

/// The same variant for everybody in the call: the sum of the character codes
/// of the [game]'s id and the moment, plus `n`, modulo how many variants there
/// are, plus 1.
String lineId(String game, Line line) {
  final sum = '$game${line.moment}'.codeUnits.fold(line.n, (a, b) => a + b);
  return '${line.moment}.${sum % variants[line.moment]! + 1}';
}

/// What she says is about this: when it changes, what she has not said yet is
/// stale.
(String, int, Type, int, bool) sceneOf(GameView game) {
  final stage = game.stage;
  final phase = stage is MafiaView ? stage.phase : null;
  return (
    game.id,
    game.round,
    phaseOf(stage),
    phase == null ? 0 : _dayOf(phase),
    phase is MafiaVote && phase.among.isNotEmpty,
  );
}

int _dayOf(MafiaPhase phase) => switch (phase) {
  MafiaNight(:final day) ||
  MafiaDay(:final day) ||
  MafiaVote(:final day) ||
  MafiaVerdict(:final day) => day,
  MafiaCards() || MafiaFinished() => 0,
};

/// From one view to the next, both of the same person.
List<Line> momentsOf(GameView? before, GameView? after) {
  if (after == null) {
    return [
      if (before != null)
        Line(before.running ? 'any.called_off' : 'any.goodbye', before.round),
    ];
  }
  final GameView(:stage, :round) = after;
  if (before?.id != after.id) {
    if (stage is! Lobby || round > 0) return const [];
    return [
      Line('${after.setup.kind.name}.table_opens', 0),
      if (stage.themes.length > 1) const Line('spy.theme_vote', 0),
    ];
  }
  if (stage is Lobby) {
    return [if (before!.stage is! Lobby) Line('any.play_again', round)];
  }
  final lines = switch (stage) {
    SpyView() => _spy(before!, stage, round),
    MafiaView() => _mafia(before!, stage, round),
    WhoAmIView() => _whoAmI(before!, stage, round),
    _ => const <Line>[],
  };
  if (!after.running) return lines;
  int gone(GameView game) => game.players.where((p) => p.gone).length;
  final left = gone(after) > gone(before!);
  if (left && (lines.isEmpty || lines.first.moment == 'spy.vote_failed')) {
    return [Line('any.player_left', gone(after))];
  }
  return lines;
}

/// What the end of the round looks like comes first.
const _endShown = 900;

List<Line> _spy(GameView before, SpyView view, int round) {
  final phase = view.phase;
  final old = switch (before.stage) {
    SpyView(:final phase) => phase,
    _ => null,
  };
  if (phase is SpyHints) {
    return switch (old) {
      null => [Line('spy.deal', round), Line('spy.hints_begin', round)],
      SpyAccusation() => [Line('spy.vote_failed', view.accused.length)],
      SpyHints(:final circle) when phase.circle > circle => [
        Line('spy.next_circle', phase.circle),
      ],
      _ => const [],
    };
  }
  if (old.runtimeType == phase.runtimeType) return const [];
  return switch (phase) {
    SpyAccusation() => [Line('spy.accusation', view.accused.length)],
    SpyJudging() => [
      Line('spy.spy_guesses', round),
      Line('spy.others_judge', round),
    ],
    SpyLastVote() => [Line('spy.last_vote', round)],
    SpyFinished(:final winner) => [
      Line(
        switch (winner) {
          Winner.town => 'spy.town_wins',
          Winner.hidden => 'spy.spies_win',
          Winner.nobody => 'spy.nobody_wins',
        },
        round,
        wait: _endShown,
      ),
    ],
    SpyHints() => const [],
  };
}

const _count = 5500;

/// A breath before the last ballot, and one after it.
const ballotBreath = 900;

/// From one ballot to the next in the count of a vote, in milliseconds.
/// However many there are, half of the phase stays for the last word.
int ballotTakes(int ballots) => min(480, _count ~/ max(1, ballots));

/// Until the count is over and everybody sees who goes.
int countLasts(int ballots) =>
    max(0, ballots - 1) * ballotTakes(ballots) + 2 * ballotBreath;

List<Line> _mafia(GameView before, MafiaView view, int round) {
  final phase = view.phase;
  final old = switch (before.stage) {
    MafiaView(:final phase) => phase,
    _ => null,
  };
  if (old.runtimeType == phase.runtimeType) {
    return switch ((old, phase)) {
      (MafiaVote(among: []), MafiaVote(:final day, among: [_, ...])) => [
        Line('mafia.tie_revote', day),
      ],
      (
        MafiaVerdict(choosing: true),
        MafiaVerdict(:final day, choosing: false, :final role),
      ) =>
        [Line(role == null ? 'mafia.role_hidden' : 'mafia.role_shown', day)],
      _ => const [],
    };
  }
  return switch (phase) {
    MafiaCards() => [..._starting(round), Line('mafia.cards_dealt', round)],
    MafiaNight(meeting: true) => [Line('mafia.first_night', round)],
    // By what was dealt: who of them is still alive is a secret.
    MafiaNight(:final day) => [
      Line(
        view.commissioner && view.doctor
            ? 'mafia.night_falls'
            : 'mafia.night_falls_plain',
        day,
      ),
    ],
    MafiaDay(:final day, :final killed) => [
      Line(
        killed == null ? 'mafia.dawn_nobody_died' : 'mafia.dawn_somebody_died',
        day,
      ),
      Line('mafia.discussion_begins', day),
    ],
    MafiaVote(:final day) => [Line('mafia.vote_begins', day)],
    MafiaVerdict(:final day, :final out, :final votes) => [
      Line('mafia.votes_counted', day),
      Line(
        out == null ? 'mafia.nobody_voted_out' : 'mafia.voted_out',
        day,
        wait: countLasts(votes.length),
      ),
    ],
    MafiaFinished(:final winner) => [
      Line(
        switch (winner) {
          Winner.town => 'mafia.town_wins',
          Winner.hidden => 'mafia.mafia_wins',
          Winner.nobody => 'mafia.draw',
        },
        round,
        wait: _endShown,
      ),
    ],
  };
}

/// The answer turns up on the note this long after the words of the guess.
const drumroll = 1400;

List<Line> _whoAmI(GameView before, WhoAmIView view, int round) {
  final phase = view.phase;
  final old = switch (before.stage) {
    final WhoAmIView stage => stage,
    _ => null,
  };
  if (phase is WhoAmIChoosing) {
    return old?.phase is WhoAmIChoosing
        ? const []
        : [..._starting(round), Line('who_am_i.choosing', round)];
  }
  final begin = Line('who_am_i.questions_begin', round);
  if (phase is WhoAmIQuestions && old?.phase is WhoAmIChoosing) return [begin];
  if (old == null) {
    return phase is WhoAmIQuestions
        ? [Line('who_am_i.dealt_random', round), begin]
        : const [];
  }

  int asked(WhoAmIView of) => of.standings.fold(0, (n, s) => n + s.questions);
  int placed(WhoAmIView of) =>
      of.standings.where((s) => s.place != null).length;
  int gaveUp(WhoAmIView of) => of.standings.where((s) => s.gaveUp).length;
  final lines = [
    if (placed(view) > placed(old))
      Line('who_am_i.guessed_right', placed(view), wait: drumroll),
    if (gaveUp(view) > gaveUp(old)) Line('who_am_i.surrender', gaveUp(view)),
  ];
  if (phase is! WhoAmIQuestions) {
    if (phase.runtimeType == old.phase.runtimeType) return const [];
    return phase is WhoAmIFinished
        ? [...lines, Line('who_am_i.finish', round)]
        : [Line('who_am_i.others_judge', asked(view))];
  }

  final WhoAmIQuestions(:last, :left, :turn) = phase;
  final asking = switch (old.phase) {
    final WhoAmIQuestions phase => phase,
    _ => null,
  };
  // One of its variants names the three questions.
  if (left == 3 && asking?.left == null) {
    lines.add(Line('who_am_i.last_one_left', round));
  }
  if (lines.isNotEmpty) return lines;
  (String?, Answer?, String?) told(LastAnswer? of) =>
      (of?.player, of?.answer, of?.guess);
  final settled =
      asking == null || asking.left != left || told(asking.last) != told(last);
  if (last?.guess != null && last?.answer == Answer.no && settled) {
    return [Line('who_am_i.wrong_guess', asked(view), wait: drumroll)];
  }
  // There are many questions in a round: a word to every third is company, to
  // each of them noise.
  if (asked(view) == asked(old) || asked(view) % 3 != 0) return const [];
  return [
    Line(
      turn == asking?.turn ? 'who_am_i.yes_streak' : 'who_am_i.next_turn',
      asked(view) ~/ 3,
    ),
  ];
}

List<Line> _starting(int round) => [
  if (round == 1) Line('any.starting', round),
];

/// What she says before the time is up, and when by the server's clock.
({Line line, int at})? reminderOf(GameView game) {
  final deadline = game.deadline;
  if (deadline == null) return null;
  final (moment, n, before) = switch (game.stage) {
    SpyView(phase: SpyHints()) => ('any.one_minute_left', game.round, 60000),
    MafiaView(phase: MafiaDay(:final day)) => (
      'any.one_minute_left',
      day,
      60000,
    ),
    MafiaView(phase: MafiaVote(:final day)) => (
      'any.ten_seconds_left',
      day,
      10000,
    ),
    SpyView(phase: SpyLastVote()) || WhoAmIView(phase: WhoAmIChoosing()) => (
      'any.ten_seconds_left',
      game.round,
      10000,
    ),
    _ => ('', 0, 0),
  };
  final at = deadline - before;
  // Not on the heels of what she says to the phase itself.
  return moment.isEmpty || at - game.now < 8000
      ? null
      : (line: Line(moment, n), at: at);
}

/// A remark for a long silence, where there is time for one.
Line? idleOf(GameView game, int now) {
  final kind = game.setup.kind;
  final hurried = (game.deadline ?? now + 75000) - now < 75000;
  return switch (game.stage) {
    Lobby() =>
      game.players.length < kind.players.min
          ? Line('any.not_enough_players', game.round)
          : null,
    WhoAmIView(phase: WhoAmIQuestions()) => Line('who_am_i.idle', game.round),
    SpyView(phase: SpyHints()) when !hurried => Line('spy.idle', game.round),
    MafiaView(phase: MafiaDay(:final day)) when !hurried => Line(
      'mafia.idle',
      day,
    ),
    _ => null,
  };
}
