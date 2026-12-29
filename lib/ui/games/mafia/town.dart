// What the round comes to for one who looks at it, as the web client's
// lib/games/mafia/town.ts has it. The server decides everything again.

import 'package:flutter/foundation.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';

/// The light changes first; what it brings to light comes this much later.
const lightFirst = Duration(milliseconds: 1500);

/// What the table has told so far. The pins on people and the sky wait for it,
/// so that nobody reads the news off them first.
class MafiaDesk extends ChangeNotifier {
  static MafiaDesk of(GameTable table) => table.desk(MafiaDesk.new);

  String _told = '';
  String _risen = '';

  /// The [chapterOf] whose news is out.
  String get told => _told;
  set told(String chapter) {
    _told = chapter;
    notifyListeners();
  }

  /// The one it has got light in after that.
  String get risen => _risen;
  set risen(String chapter) {
    _risen = chapter;
    notifyListeners();
  }
}

/// A phase with news in it: what the night did, whom the ballots are against,
/// who was who.
String? chapterOf(MafiaPhase phase) => switch (phase) {
  MafiaDay(:final day) => 'day $day',
  MafiaVerdict(:final day) => 'verdict $day',
  MafiaFinished() => 'end',
  MafiaCards() || MafiaNight() || MafiaVote() => null,
};

extension MafiaWords on AppLocalizations {
  String role(MafiaRole role) => switch (role) {
    MafiaRole.civilian => gamesMafiaRoleCivilian,
    MafiaRole.mafia => gamesMafiaRoleMafia,
    MafiaRole.commissioner => gamesMafiaRoleCommissioner,
    MafiaRole.doctor => gamesMafiaRoleDoctor,
  };

  String fall(Fall how) => switch (how) {
    Fall.killed => gamesMafiaFallKilled,
    Fall.votedOut => gamesMafiaFallVotedOut,
    Fall.left => gamesMafiaFallLeft,
  };

  /// What somebody was, or that nobody learns it.
  String roleOr(MafiaRole? shown) =>
      shown == null ? gamesMafiaRoleSecret : gamesMafiaRoleIs(role(shown));
}

/// Those of the living who are in the call: nobody waits for the others.
List<Player> present(MafiaView view, List<Player> players) => [
  for (final p in players)
    if (p.session != null && !p.gone && view.fallenOf(p.id) == null) p,
];

/// How far the talk is from the vote, which begins with more than half of
/// those present.
({int count, int needed}) readiness(
  MafiaView view,
  List<Player> players,
  List<String> ready,
) {
  final here = present(view, players);
  return (
    count: here.where((p) => ready.contains(p.id)).length,
    needed: here.length ~/ 2 + 1,
  );
}

/// How many of each role were dealt: everybody may know that.
List<(MafiaRole, int)> deck(MafiaView view, int players) {
  final special = [
    (MafiaRole.mafia, view.mafia),
    if (view.commissioner) (MafiaRole.commissioner, 1),
    if (view.doctor) (MafiaRole.doctor, 1),
  ];
  final civilians = special.fold(players, (rest, r) => rest - r.$2);
  return [...special, if (civilians > 0) (MafiaRole.civilian, civilians)];
}

enum Refusal { fallen, self, team, lastNight, notTied }

/// Why I cannot choose this person now, at night or in a vote.
Refusal? refusal(MafiaView view, String me, String id) {
  if (view.fallenOf(id) != null) return Refusal.fallen;
  if (view.phase case MafiaVote(:final among)) {
    if (id == me) return Refusal.self;
    return among.isEmpty || among.contains(id) ? null : Refusal.notTied;
  }
  return switch (view.role) {
    MafiaRole.doctor => id == view.notAgain ? Refusal.lastNight : null,
    _ when id == me => Refusal.self,
    MafiaRole.mafia when view.team.contains(id) => Refusal.team,
    _ => null,
  };
}

/// The order the ballots are turned over in: whoever has fewer gets the next
/// one, so that the race stays open and its last ballot decides it.
List<Vote> counted(List<Vote> votes, String? out) {
  final left = <String?, List<Vote>>{};
  for (final vote in votes) {
    (left[vote.against] ??= []).add(vote);
  }
  final shown = {for (final who in left.keys) who: 0};
  bool before(String? a, String? b) =>
      shown[a]! < shown[b]! || shown[a] == shown[b] && b == out;
  final order = <Vote>[];
  while (left.isNotEmpty) {
    final next = left.keys.reduce((a, b) => before(b, a) ? b : a);
    order.add(left[next]!.removeAt(0));
    shown[next] = shown[next]! + 1;
    if (left[next]!.isEmpty) left.remove(next);
  }
  return order;
}

/// Why a vote took nobody.
enum Spared { none, nobody, tie }

Spared spared(List<Vote> votes) {
  if (votes.isEmpty) return Spared.none;
  final count = <String?, int>{};
  for (final vote in votes) {
    count.update(vote.against, (n) => n + 1, ifAbsent: () => 1);
  }
  final nobody = count.remove(null) ?? 0;
  return count.values.every((n) => nobody > n) ? Spared.nobody : Spared.tie;
}

/// A night or a day of the round and whom it took. [night] is `null` for who
/// left: nobody knows by the end whether it was night or day.
typedef Chapter = ({bool? night, int day, Fallen? fallen});

/// The nights and days of a finished round, as far as its losses tell of them.
List<Chapter> story(MafiaView view) {
  final chapters = <Chapter>[];
  // The last night and the last day told.
  var (night, day) = (0, 0);
  void tell(int nights, int days) {
    while (night < nights || day < days) {
      chapters.add(
        night == day
            ? (night: true, day: ++night, fallen: null)
            : (night: false, day: ++day, fallen: null),
      );
    }
  }

  for (final fallen in view.fallen) {
    switch (fallen.how) {
      case Fall.left:
        chapters.add((night: null, day: fallen.day, fallen: fallen));
      case Fall.killed:
        tell(fallen.day - 1, fallen.day - 1);
        night = fallen.day;
        chapters.add((night: true, day: night, fallen: fallen));
      case Fall.votedOut:
        tell(fallen.day, fallen.day - 1);
        day = fallen.day;
        chapters.add((night: false, day: day, fallen: fallen));
    }
  }
  return chapters;
}

/// How many stand in each row, so that the rows come out even and nobody is
/// alone under the others.
List<int> evenRows(int count, int most) {
  final rows = (count / most).ceil();
  return [for (var i = 0; i < rows; i++) (count + rows - 1 - i) ~/ rows];
}
