import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pieces.dart';
import '../words.dart';
import 'memory.dart';
import 'note.dart';
import 'roster.dart';

/// The end of a round: the notes come off the pad to their people, the last
/// place first.
class Podium extends StatelessWidget {
  const Podium({super.key, required this.table, required this.view});

  final GameTable table;
  final WhoAmIView view;

  int? _place(Player player) => view.standingOf(player.id)?.place;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final ranked = [
      for (final player in table.game!.players)
        if (view.standingOf(player.id) != null) player,
    ];
    final seats = {for (final (at, player) in ranked.indexed) player.id: at};
    ranked.sort((a, b) {
      final by = (_place(a) ?? 99).compareTo(_place(b) ?? 99);
      return by != 0 ? by : seats[a.id]!.compareTo(seats[b.id]!);
    });
    final steps = [
      for (final player in ranked)
        if ((_place(player) ?? 99) <= 3) player,
    ];
    final rest = ranked.skip(steps.length).toList();
    final first = steps.where((p) => _place(p) == 1).firstOrNull;
    final me = table.me?.id;
    final mine = view.characters[me];
    // The winner's lands last of all.
    int slap(Player player) =>
        250 + (ranked.length - 1 - ranked.indexOf(player)) * 170;

    return Results(
      table: table,
      title: first == null
          ? texts.gamesWhoEndNobody
          : first.id == me
          ? texts.gamesWhoEndFirstMine
          : texts.gamesWhoEndFirst(table.called(first)),
      detail: mine != null && first?.id != me
          ? texts.gamesWhoEndYou(texts.say(mine.name))
          : null,
      winners: [?first?.id],
      roster: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final others = rest.isEmpty
              ? null
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 416),
                  child: Roster(
                    table: table,
                    view: view,
                    players: rest,
                    slap: slap,
                  ),
                );
          if (steps.isEmpty) return others ?? const SizedBox.shrink();
          final across = width >= 720 && others != null;
          final podium = _Steps(
            table: table,
            view: view,
            width: across ? (width.clamp(0, 960) - 28) * 0.6 : width,
            players: steps,
            slap: slap,
          );
          return across
              ? ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 28,
                    children: [
                      Expanded(flex: 3, child: podium),
                      Expanded(flex: 2, child: others),
                    ],
                  ),
                )
              : Column(spacing: 28, children: [podium, ?others]);
        },
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({
    required this.table,
    required this.view,
    required this.width,
    required this.players,
    required this.slap,
  });

  final GameTable table;
  final WhoAmIView view;
  final double width;

  /// By their places.
  final List<Player> players;
  final int Function(Player player) slap;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final place in const [2, 1, 3])
        for (final player in players)
          if (view.standingOf(player.id)?.place == place)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 192),
                child: _step(context, player, place),
              ),
            ),
    ],
  );

  Widget _step(BuildContext context, Player player, int place) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final look = GameLook.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final first = place == 1;
    final size = first
        ? (width * 0.03).clamp(14.5, 21.0)
        : (width * 0.024).clamp(12.5, 17.0);
    const round = Radius.circular(7);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 9),
          child: Column(
            children: [
              Portrait(
                table: table,
                player: player,
                face: first ? 88 : 68,
                struck: slap(player),
                note: WornNote(
                  table: table,
                  view: view,
                  player: player,
                  size: size,
                  slap: slap(player),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                player.id == table.me?.id
                    ? texts.gamesSeatYou
                    : table.called(player),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: palette.text,
                ),
              ),
              Text(
                texts.gamesWhoEndAfter(view.askedBy(player.id)),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.3,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
        // Three blocks of the same wood as the table, lit from the window.
        Container(
          height: _height(place),
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: place == 3 ? Radius.zero : round,
              topRight: place == 2 ? Radius.zero : round,
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [7 / _height(place), 7 / _height(place)],
              colors: dark
                  ? const [Color(0xFF6A5C79), Color(0xFF4A3F57)]
                  : const [Color(0xFFF6EBDC), Color(0xFFD6C2AA)],
            ),
          ),
          child: Semantics(
            label: texts.gamesWhoPlace(place),
            excludeSemantics: true,
            child: MediaQuery.withNoTextScaling(
              child: Text(
                '$place',
                style: GameLook.print.copyWith(
                  fontSize: 29,
                  color: dark ? look.paper : GameLook.ink,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static double _height(int place) => switch (place) {
    1 => 104,
    2 => 72,
    _ => 52,
  };
}
