import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pieces.dart';
import 'desk.dart';

/// Who has voted; how they voted is their own business.
class Ballots extends StatelessWidget {
  const Ballots({
    super.key,
    required this.table,
    required this.phase,
    required this.voted,
  });

  final GameTable table;
  final SpyPhase phase;
  final List<String> voted;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            texts.gamesSpyVotesTitle,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: palette.muted,
            ),
          ),
        ),
        Wrap(
          spacing: 4,
          runSpacing: 8,
          children: [
            for (final voter in votersOf(phase, table.game!.players))
              _Voter(
                key: ValueKey(voter.id),
                table: table,
                voter: voter,
                done: voted.contains(voter.id),
              ),
          ],
        ),
      ],
    );
  }
}

class _Voter extends StatelessWidget {
  const _Voter({
    super.key,
    required this.table,
    required this.voter,
    required this.done,
  });

  final GameTable table;
  final Player voter;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final palette = context.palette;
    final called = table.called(voter);
    final name = voter.id == table.me?.id ? texts.gamesSeatYou : called;
    return Tooltip(
      message: called,
      excludeFromSemantics: true,
      child: Semantics(
        label:
            '$name: ${done ? texts.gamesSpyVotesIn : texts.gamesSpyVotesWaiting}',
        excludeSemantics: true,
        child: SizedBox(
          width: 60,
          child: Column(
            spacing: 4,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  PlayerFace(
                    table: table,
                    player: voter,
                    size: 36,
                    faded: voter.dropped,
                    rings: false,
                  ),
                  if (done)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Enter.stamp(
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.speaking,
                          ),
                          child: WiselessIcon(
                            WiselessIcons.check,
                            size: 13,
                            strokeWidth: 3,
                            color: GameLook.of(context).onSuccess,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: palette.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
