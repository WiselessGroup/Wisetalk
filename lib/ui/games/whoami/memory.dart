// What a round of Who Am I leaves behind for one person: the server sends only
// how things stand, so the answers to my questions and the streak of whoever
// asks are noted here as they go by.

import 'package:flutter/foundation.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';

sealed class Happened {
  const Happened(this.player);

  final String player;
}

/// Their question got an [answer].
class Asked extends Happened {
  const Asked(super.player, this.answer);

  final Answer answer;
}

/// They said who they are.
class Tried extends Happened {
  const Tried(super.player, {required this.right, this.words});

  final bool right;

  /// Missing when the round ended with the guess.
  final String? words;
}

class Quit extends Happened {
  const Quit(super.player);
}

/// A line of my notebook.
class Line {
  Line(this.id);

  final int id;

  /// What I asked, if I wrote it down.
  String words = '';

  /// `null` while the question is open.
  Answer? answer;

  /// Who I said I was: wrong, or the notebook would be over.
  String? guess;
}

extension Standings on WhoAmIView {
  Standing? standingOf(String? player) =>
      standings.where((s) => s.player == player).firstOrNull;

  int askedBy(String? player) => standingOf(player)?.questions ?? 0;

  bool guesses(String? player) => switch (standingOf(player)) {
    null => false,
    final standing => standing.place == null && !standing.gaveUp,
  };

  /// Whoever's turn it is, also while the others judge.
  String? get turn => switch (phase) {
    WhoAmIQuestions(:final turn) || WhoAmIJudging(:final turn) => turn,
    WhoAmIChoosing() || WhoAmIFinished() => null,
  };

  bool get over => phase is WhoAmIFinished;

  /// Their guess or the end of the round has just shown who they are: the
  /// drums still roll.
  bool justTurnedOver(String player) => switch (phase) {
    WhoAmIQuestions(:final last?) =>
      last.player == player && last.guess != null,
    WhoAmIFinished() => true,
    _ => false,
  };
}

/// What made the view [before] into the view [after].
Happened? happened(WhoAmIView before, WhoAmIView after) {
  for (final standing in after.standings) {
    if (standing.gaveUp &&
        !(before.standingOf(standing.player)?.gaveUp ?? false)) {
      return Quit(standing.player);
    }
  }
  final player = before.turn;
  if (player == null) return null;
  final (was, phase) = (before.phase, after.phase);
  final last = phase is WhoAmIQuestions ? phase.last : null;
  if (after.standingOf(player)?.place != null &&
      before.standingOf(player)?.place == null) {
    final judged = was is WhoAmIJudging ? was.guess : null;
    return Tried(player, right: true, words: last?.guess ?? judged);
  }
  if (last == null || last.player != player) return null;
  if (last.guess == null) {
    return after.askedBy(player) > before.askedBy(player)
        ? Asked(player, last.answer)
        : null;
  }
  final known =
      was is WhoAmIQuestions &&
      phase is WhoAmIQuestions &&
      was.last?.player == player &&
      was.last?.guess == last.guess &&
      was.left == phase.left;
  return known ? null : Tried(player, right: false, words: last.guess);
}

class Memory extends ChangeNotifier {
  /// That of the round on [table]: goes on while the table is out of sight.
  static Memory of(GameTable table) => table.desk(() {
    final memory = Memory();
    final (id, round) = (table.game?.id, table.game?.round);
    void take() {
      final game = table.game;
      if (game == null) return;
      if (game.id != id || game.round != round) {
        table.removeListener(take);
      } else if (game.stage case final WhoAmIView view) {
        memory.take(view, game.you);
      }
    }

    take();
    table.addListener(take);
    return memory;
  });

  /// What happened last, until it was shown.
  Happened? event;

  /// The same for a screen reader: it stands until the game goes on from there.
  Happened? news;
  final List<Line> lines = [];
  ({String? turn, int questions}) _streakFrom = (turn: null, questions: 0);
  WhoAmIView? _view;

  /// How many answers in a row whoever asks now has got without losing the
  /// turn.
  int get streak =>
      (_view?.askedBy(_streakFrom.turn) ?? 0) - _streakFrom.questions;

  /// The question I am asking now.
  Line? get open =>
      lines.isNotEmpty && lines.last.answer == null ? lines.last : null;

  void shown() {
    event = null;
    notifyListeners();
  }

  void take(WhoAmIView view, String? me) {
    final before = _view;
    if (identical(before, view)) return;
    _view = view;
    final event = before == null ? null : happened(before, view);
    final wentOn =
        before != null &&
        (before.turn != view.turn ||
            before.phase.runtimeType != view.phase.runtimeType);
    if (event != null || wentOn) news = event;
    if (event != null) {
      this.event = event;
      if (event.player == me) _write(event);
    }
    final turn = view.turn;
    final over = switch (event) {
      null => false,
      Asked(:final answer) => answer == Answer.no,
      Tried() || Quit() => true,
    };
    if (turn != _streakFrom.turn || over) {
      _streakFrom = (turn: turn, questions: view.askedBy(turn));
    }
    if (turn != null && turn == me && view.phase is WhoAmIQuestions) {
      _openLine();
    }
    notifyListeners();
  }

  Line _openLine() {
    if (open == null) lines.add(Line(lines.length));
    return lines.last;
  }

  void _write(Happened event) {
    switch (event) {
      case Asked(:final answer):
        _openLine().answer = answer;
      case Tried(right: false, :final words):
        if (_openLine().words.isNotEmpty) lines.add(Line(lines.length));
        lines.last
          ..answer = Answer.no
          ..guess = words;
      case Tried() || Quit():
    }
  }
}
