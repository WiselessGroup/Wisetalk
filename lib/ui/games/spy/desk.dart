// What I do at the table of a round and nobody else sees: my notes, the words
// I crossed off, and whether the next person I tap is accused. And whom the
// rules let me tap.

import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';

/// What a tap on somebody does now.
enum Errand { accuse, vote }

/// Notifies when I begin to accuse, or think better of it.
class Desk extends ChangeNotifier {
  /// What people said, by player.
  final notes = <String, String>{};

  /// By their place in [SpyView.words].
  final crossed = <int>{};

  bool get accusing => _accusing;
  bool _accusing = false;

  void accuse({required bool on}) {
    _accusing = on;
    notifyListeners();
  }

  /// The hints were interrupted, which everybody sees anyway.
  void rest() => _accusing = false;
}

Desk deskOf(GameTable table) => table.desk(Desk.new);

/// What I may do with people now, if anything.
Errand? errandOf(GameTable table, SpyView view) {
  if (!table.playing) return null;
  return switch (view.phase) {
    SpyLastVote() => Errand.vote,
    SpyHints()
        when deskOf(table).accusing && !view.accused.contains(table.me!.id) =>
      Errand.accuse,
    _ => null,
  };
}

void pick(GameTable table, Errand errand, String player) {
  if (errand == Errand.accuse) {
    table.send(GameAction.accuse(player));
    deskOf(table).accuse(on: false);
  } else {
    table.send(GameAction.voteOut(player));
  }
}

List<Player> suspectsOf(List<Player> players, String? me) => [
  for (final p in players)
    if (!p.gone && p.id != me) p,
];

/// Whose votes are waited for: not the suspect's, nor those of who made the
/// guess.
List<Player> votersOf(SpyPhase phase, List<Player> players) =>
    suspectsOf(players, switch (phase) {
      SpyAccusation(:final suspect) => suspect,
      SpyJudging(:final spy) => spy,
      _ => null,
    });

/// Who gives the next hint: whoever sits after [turn] and is in the call.
Player? nextAfter(String turn, List<Player> players) {
  final at = players.indexWhere((p) => p.id == turn);
  return [
    ...players.skip(at + 1),
    ...players.take(max(0, at)),
  ].where((p) => p.session != null && !p.gone).firstOrNull;
}

/// The themes with the most votes; none while nobody has voted.
List<SpyTheme> leadersOf(List<SpyTheme> themes) {
  final most = themes.fold(1, (most, theme) => max(most, theme.votes.length));
  return [
    for (final theme in themes)
      if (theme.votes.length == most) theme,
  ];
}

/// How many letters the longest word of [text] has: what decides how large it
/// can be.
int longestPart(String text) =>
    text.split(RegExp(r'[\s-]')).map((part) => part.length).reduce(max);
