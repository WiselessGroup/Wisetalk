import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../pieces.dart';
import 'memory.dart';
import 'note.dart';

/// Who is who, how many questions each has asked, and who is done. The notes
/// on the stage may be out of sight: a small screen has no room for ten.
class Roster extends StatelessWidget {
  const Roster({
    super.key,
    required this.table,
    required this.view,
    required this.players,
    this.hold,
    this.slap,
  });

  final GameTable table;
  final WhoAmIView view;
  final List<Player> players;

  /// Whose place is still a secret of the drums.
  final String? hold;

  /// At the end the notes come flying: when each lands, in milliseconds.
  final int Function(Player player)? slap;

  String _facts(AppLocalizations texts, Player player) {
    final standing = view.standingOf(player.id)!;
    if (standing.gaveUp) return texts.gamesWhoGaveUp;
    if (player.gone) return texts.gamesSeatGone;
    final place = player.id == hold ? null : standing.place;
    if (place == null) {
      return view.over
          ? texts.gamesWhoEndNotGuessed
          : texts.gamesWhoQuestions(standing.questions);
    }
    return [
      texts.gamesWhoPlace(place),
      if (view.over) texts.gamesWhoEndAfter(standing.questions),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            view.over ? texts.gamesWhoOthers : texts.gamesWhoRoster,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: palette.text,
            ),
          ),
        ),
        const SizedBox(height: 4),
        for (final (index, player) in players.indexed)
          Container(
            key: ValueKey(player.id),
            constraints: BoxConstraints(minHeight: view.over ? 42 : 52),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              border: index == 0
                  ? null
                  : Border(top: BorderSide(color: palette.separator)),
            ),
            child: Row(
              spacing: 10,
              children: [
                PlayerFace(
                  table: table,
                  player: player,
                  size: 32,
                  faded: player.gone || player.dropped,
                ),
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          player.id == table.me?.id
                              ? texts.gamesSeatYou
                              : table.called(player),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: palette.text,
                          ),
                        ),
                        Text(
                          _facts(texts, player),
                          style: TextStyle(fontSize: 12, color: palette.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 136),
                  child: WornNote(
                    table: table,
                    view: view,
                    player: player,
                    size: 12.5,
                    lines: 2,
                    slap: slap?.call(player),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
