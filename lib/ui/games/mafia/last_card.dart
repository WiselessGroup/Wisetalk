import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../cards.dart';
import '../look.dart';
import 'roles.dart';
import 'town.dart';

/// The card of who was voted out lies face down in front of everybody, and it
/// is theirs to turn over or not.
class LastCard extends StatelessWidget {
  const LastCard({
    super.key,
    required this.table,
    required this.phase,
    this.width = 120,
  });

  final GameTable table;
  final MafiaVerdict phase;
  final double width;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final palette = context.palette;
    final out = phase.out!;
    final role = phase.role;
    final mine = table.playing && out == table.me?.id;
    final plain = TextStyle(fontSize: 15, height: 1.35, color: palette.text);
    return Semantics(
      label: texts.gamesMafiaRevealCard(table.nameOf(out)),
      explicitChildNodes: true,
      child: Enter.deal(
        child: Row(
          spacing: 20,
          children: [
            ExcludeSemantics(
              child: PlayingCard(
                width: width,
                up: role != null,
                awake: phase.choosing,
                front: role == null ? const SizedBox() : RoleCard(role),
              ),
            ),
            Expanded(
              child: Enter.settle(
                key: ValueKey((phase.choosing, role)),
                child: !phase.choosing
                    ? Semantics(
                        liveRegion: true,
                        child: Text(texts.roleOr(role), style: plain),
                      )
                    : !mine
                    ? Text(
                        texts.gamesMafiaRevealChoosing(table.nameOf(out)),
                        style: plain,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              texts.gamesMafiaRevealAsk,
                              style: TextStyle(
                                fontSize: 18,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                color: palette.text,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              // Neither is the one to press: they look alike.
                              for (final (yes, label) in [
                                (true, texts.gamesMafiaRevealShow),
                                (false, texts.gamesMafiaRevealHide),
                              ])
                                OutlinedButton(
                                  onPressed: () =>
                                      table.send(GameAction.reveal(yes: yes)),
                                  child: Text(label),
                                ),
                            ],
                          ),
                          Text(
                            texts.gamesMafiaRevealSilence,
                            style: TextStyle(
                              fontSize: 13,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
