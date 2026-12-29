// Before a round: who plays, what is played, and the start.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../data/game_table.dart';
import '../../data/games.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import 'art.dart';
import 'board.dart';
import 'launcher.dart';
import 'look.dart';
import 'pieces.dart';
import 'spy/desk.dart';
import 'spy/themes.dart';
import 'words.dart';

class LobbyTable extends StatelessWidget {
  const LobbyTable({super.key, required this.table, required this.game});

  final GameTable table;
  final GameView game;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final seated = game.players.length;
    final missing = max(0, game.setup.kind.players.min - seated);
    final full = seated >= game.setup.kind.players.max;
    final status = missing > 0
        ? texts.gamesLobbyMissing(missing)
        : table.manages
        ? texts.gamesLobbyReady
        : texts.gamesLobbyWait;
    // Those who would only watch the round; a few by name.
    final names = missing > 0 || full ? const <String>[] : table.standing;
    final standing = names.isEmpty
        ? null
        : texts.gamesLobbyStanding(
            names.length > 3 ? '${names.length}' : names.join(', '),
          );
    final themes = switch (game.stage) {
      Lobby(:final themes) when themes.length > 1 => themes,
      _ => const <SpyTheme>[],
    };
    Widget? vote({required bool row}) => themes.isEmpty
        ? null
        : Themes(
            table: table,
            themes: themes,
            byDefault: game.preset?.id,
            row: row,
          );
    final ticket = _Ticket(table: table, game: game, themes: themes);
    final seats = _Seats(
      table: table,
      game: game,
      free: missing > 0
          ? missing
          : table.me != null || full
          ? 0
          : 1,
    );
    final go = _Go(
      table: table,
      missing: missing > 0,
      full: full,
      status: status,
      standing: standing,
    );
    return Announce(
      table: table,
      text: [status, ?standing].join(' '),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= wideBoard;
          final themes = vote(row: !wide);
          // The vote is what everybody is here for: where it would end up out
          // of sight it goes first.
          final roomy =
              wide && (themes == null || constraints.maxHeight >= 640);
          final places = wide
              ? Row(
                  spacing: 40,
                  children: [
                    SizedBox(
                      width: (constraints.maxWidth * 0.36).clamp(240, 320),
                      child: ticket,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 16,
                        children: [seats, if (roomy) go],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [seats, ticket],
                );
          // The start stays in reach, and comes first when there is no room
          // for a row of its own.
          final low = !roomy && constraints.maxHeight < 260;
          Widget middle(Widget child) => Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: SizedBox(width: double.infinity, child: child),
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: BoardScroll(
                  table: table,
                  child: middle(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      spacing: wide ? 28 : 20,
                      children: roomy
                          ? [places, ?themes]
                          : [if (low) go, ?themes, places],
                    ),
                  ),
                ),
              ),
              if (!roomy && !low) BoardFoot(child: middle(go)),
            ],
          );
        },
      ),
    );
  }
}

/// A card of paper from the game's box, lying a little askew.
class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.table,
    required this.game,
    required this.themes,
  });

  final GameTable table;
  final GameView game;

  /// The players vote for one of these.
  final List<SpyTheme> themes;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final texts = AppLocalizations.of(context);
    final kind = game.setup.kind;
    const small = TextStyle(fontSize: 13, height: 1.45, color: GameLook.ink2);
    Widget tool(WiselessIconData icon, String label, VoidCallback onPressed) =>
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: GameLook.ink,
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          icon: WiselessIcon(icon, size: 17),
          label: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          onPressed: onPressed,
        );
    final leaders = leadersOf(themes);
    final presets = [
      for (final theme in leaders) theme.preset,
      if (leaders.isEmpty) ?game.preset,
    ];
    final about = Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (presets.isNotEmpty) ...[
            Text(
              [for (final preset in presets) texts.say(preset.name)]
                  .join(' · '),
              style: GameLook.print.copyWith(fontSize: 20),
            ),
            Text(
              themes.isEmpty
                  ? texts.presetItems(presets.single)
                  : switch (leaders.length) {
                      0 => texts.gamesSpyThemesNone,
                      1 => texts.gamesSpyThemesLeads,
                      _ => texts.gamesSpyThemesTie,
                    },
              style: small,
            ),
            const SizedBox(height: 6),
          ],
          for (final fact in texts.setupFacts(
            game.setup,
            max(game.players.length, kind.players.min),
          ))
            Text(fact, style: small),
          Transform.translate(
            offset: const Offset(-10, 0),
            child: Wrap(
              children: [
                tool(
                  WiselessIcons.bookOpen,
                  texts.gamesRulesOpen,
                  () => unawaited(showRules(context, kind)),
                ),
                if (table.manages)
                  tool(
                    WiselessIcons.slidersHorizontal,
                    texts.gamesLobbyChange,
                    () => unawaited(launchGame(context, table)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    final art = ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: GameArt(kind),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 544),
        child: Transform.rotate(
          angle: -0.014,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: look.paper,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(color: look.cardEdge, offset: const Offset(0, 1)),
                BoxShadow(
                  color: look.shadow,
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: LayoutBuilder(
                builder: (context, constraints) => constraints.maxWidth < 330
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          AspectRatio(aspectRatio: 16 / 9, child: art),
                          about,
                        ],
                      )
                    : IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            Expanded(flex: 2, child: art),
                            Expanded(flex: 3, child: about),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Seats extends StatelessWidget {
  const _Seats({required this.table, required this.game, required this.free});

  final GameTable table;
  final GameView game;
  final int free;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Semantics(
          header: true,
          child: Text(
            texts.gamesLobbySeated(game.players.length),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: palette.text,
            ),
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final player in game.players)
              Enter.stamp(
                key: ValueKey(player.id),
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: 6,
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: look.cork,
                          boxShadow: [
                            BoxShadow(
                              color: look.woodDark,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                    PlayerChip(
                      table: table,
                      player: player,
                      size: 60,
                      wins: true,
                    ),
                  ],
                ),
              ),
            for (var i = 0; i < free; i++)
              _FreeSeat(
                key: ValueKey(i),
                onPressed: table.me == null
                    ? () => table.send(GameAction.join)
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _FreeSeat extends StatelessWidget {
  const _FreeSeat({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final look = GameLook.of(context);
    final texts = AppLocalizations.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return MergeSemantics(
      child: Semantics(
        button: onPressed != null,
        child: InkWell(
          customBorder: shape,
          hoverColor: look.woodLight,
          focusColor: look.woodLight,
          onTap: onPressed,
          child: SizedBox(
            width: 92,
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8),
              child: Column(
                spacing: 3,
                children: [
                  CustomPaint(
                    painter: _Dashes(look.dash),
                    child: SizedBox.square(
                      dimension: 64,
                      child: onPressed == null
                          ? null
                          : WiselessIcon(
                              WiselessIcons.plus,
                              size: 22,
                              color: palette.muted,
                            ),
                    ),
                  ),
                  Text(
                    onPressed == null
                        ? texts.gamesLobbyFree
                        : texts.gamesLobbySitHere,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dashes extends CustomPainter {
  const _Dashes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color;
    const count = 20;
    for (var i = 0; i < count; i++) {
      canvas.drawArc(
        (Offset.zero & size).deflate(1),
        i * 2 * pi / count,
        1.2 * pi / count,
        false,
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color;
}

class _Go extends StatelessWidget {
  const _Go({
    required this.table,
    required this.missing,
    required this.full,
    required this.status,
    required this.standing,
  });

  final GameTable table;
  final bool missing;
  final bool full;
  final String status;

  /// Who has no seat yet.
  final String? standing;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final words = TextStyle(fontSize: 15, color: context.palette.muted);
    void join() => table.send(GameAction.join);
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (table.manages)
          FilledButton(
            onPressed: missing ? null : () => table.send(GameAction.start),
            child: Text(texts.gamesLobbyStart),
          ),
        if (table.me != null)
          OutlinedButton(
            onPressed: () => table.send(GameAction.leave),
            child: Text(texts.gamesLobbyGetUp),
          )
        else if (full)
          Text(texts.gamesLobbyFull, style: words)
        else if (table.manages && !missing)
          OutlinedButton(onPressed: join, child: Text(texts.gamesLobbySitDown))
        else
          FilledButton(onPressed: join, child: Text(texts.gamesLobbySitDown)),
        Text([status, ?standing].join('\n'), style: words),
      ],
    );
  }
}
