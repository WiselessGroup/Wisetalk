import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../look.dart';
import '../pins.dart';
import 'roles.dart';
import 'town.dart';

Pin? mafiaPin(
  BuildContext context,
  GameTable table,
  MafiaView view,
  Player player,
  PinPlace place,
) {
  final texts = AppLocalizations.of(context);
  final phase = view.phase;
  // What the table tells in its own time: the tile must not tell it first.
  final early =
      (phase is MafiaFinished ||
          phase is MafiaDay && phase.killed == player.id) &&
      !holdsStill(context) &&
      MafiaDesk.of(table).told != chapterOf(phase);
  final fallen = early && phase is MafiaDay ? null : view.fallenOf(player.id);
  final role = early
      ? null
      : phase is MafiaFinished
      ? phase.roles[player.id]
      : fallen?.role;
  final done = switch (phase) {
    MafiaVote(:final voted) when voted.contains(player.id) =>
      texts.gamesMafiaVoteVoted,
    MafiaCards(:final ready) || MafiaDay(:final ready)
        when ready.contains(player.id) =>
      texts.gamesMafiaReady,
    _ => null,
  };
  return Pin(
    dim: fallen != null && phase is! MafiaFinished,
    ring: phase is MafiaVote && phase.among.contains(player.id)
        ? PinRing.danger
        : null,
    badge: fallen != null || role != null
        ? _Fate(fallen: fallen, role: role)
        : done == null
        ? null
        : PinIcon(WiselessIcons.check, done),
  );
}

class _Fate extends StatelessWidget {
  const _Fate({this.fallen, this.role});

  final Fallen? fallen;
  final MafiaRole? role;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Tooltip(
      message: [
        if (fallen case final fallen?) texts.fall(fallen.how),
        if (role case final role?) texts.role(role),
      ].join(' · '),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          if (fallen != null) const Gravestone(size: 17),
          if (role case final role?) RoleCoin(role, size: 19),
        ],
      ),
    );
  }
}
