import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../cards.dart';
import '../look.dart';
import '../pieces.dart';
import 'hand.dart';
import 'roles.dart';
import 'town.dart';

/// The round is over: every card is turned over, and the nights are told once
/// more.
class Ending extends StatelessWidget {
  const Ending({
    super.key,
    required this.table,
    required this.view,
    required this.phase,
  });

  final GameTable table;
  final MafiaView view;
  final MafiaFinished phase;

  bool _won(MafiaRole role) => switch (phase.winner) {
    Winner.town => role != MafiaRole.mafia,
    Winner.hidden => role == MafiaRole.mafia,
    Winner.nobody => false,
  };

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final (title, why) = switch (phase.winner) {
      Winner.town => (texts.gamesMafiaEndTown, texts.gamesMafiaEndTownWhy),
      Winner.hidden => (
        texts.gamesMafiaEndHidden,
        texts.gamesMafiaEndHiddenWhy,
      ),
      Winner.nobody => (
        texts.gamesMafiaEndNobody,
        texts.gamesMafiaEndNobodyWhy,
      ),
    };
    final cast = [
      for (final role in const [
        MafiaRole.mafia,
        MafiaRole.commissioner,
        MafiaRole.doctor,
        MafiaRole.civilian,
      ])
        for (final MapEntry(key: player, value: dealt) in phase.roles.entries)
          if (dealt == role) (player: player, role: role, won: _won(role)),
    ];
    final cards = _Cast(table: table, view: view, cast: cast);
    final chapters = story(view);
    final papers = [
      if (chapters.isNotEmpty)
        Enter.settle(
          delay: 900,
          child: _Paper(
            title: texts.gamesMafiaEndStory,
            width: 432,
            tilt: -0.009,
            child: _Story(table: table, chapters: chapters),
          ),
        ),
      if (view.checks.isNotEmpty)
        Enter.settle(
          delay: 1000,
          child: _Paper(
            title: texts.gamesMafiaEndChecks,
            width: 272,
            tilt: 0.014,
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 13, color: GameLook.ink),
              child: Notes(table: table, checks: view.checks),
            ),
          ),
        ),
    ];
    return Results(
      table: table,
      title: title,
      detail: why,
      winners: [
        for (final c in cast)
          if (c.won) c.player,
      ],
      roster: false,
      child: papers.isEmpty
          ? cards
          : LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 880
                  ? Column(
                      spacing: 24,
                      children: [
                        cards,
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 20,
                          runSpacing: 20,
                          children: papers,
                        ),
                      ],
                    )
                  // What was, beside who was.
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        Expanded(flex: 17, child: cards),
                        Expanded(
                          flex: 10,
                          child: Column(spacing: 20, children: papers),
                        ),
                      ],
                    ),
            ),
    );
  }
}

class _Cast extends StatefulWidget {
  const _Cast({required this.table, required this.view, required this.cast});

  final GameTable table;
  final MafiaView view;
  final List<({String player, MafiaRole role, bool won})> cast;

  @override
  State<_Cast> createState() => _CastState();
}

class _CastState extends State<_Cast> {
  int _up = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (holdsStill(context)) {
      _timer?.cancel();
      _up = widget.cast.length;
    } else if (_timer == null) {
      _turnNext();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _turnNext() {
    if (_up >= widget.cast.length) return;
    _timer = Timer(Duration(milliseconds: _up == 0 ? 600 : 110), () {
      setState(() => _up++);
      _turnNext();
    });
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).gamesMafiaEndRoles,
    explicitChildNodes: true,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final count = widget.cast.length;
        // Two even rows rather than a full one and somebody alone under it.
        final wide = count > 8 ? (count / 2).ceil() : count;
        final card = (constraints.maxWidth / (wide + 2.5)).clamp(
          86.0,
          count > 8 ? 96.0 : 120.0,
        );
        final most = ((constraints.maxWidth + 14) / (card + 24)).floor();
        var index = 0;
        return Column(
          spacing: 18,
          children: [
            for (final row in evenRows(count, most.clamp(1, wide)))
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  for (var i = 0; i < row; i++) _one(context, index++, card),
                ],
              ),
          ],
        );
      },
    ),
  );

  Widget _one(BuildContext context, int index, double width) {
    final (:player, :role, :won) = widget.cast[index];
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final fallen = widget.view.fallenOf(player);
    final card = PlayingCard(
      width: width,
      up: index < _up,
      front: RoleCard(role),
    );
    return MergeSemantics(
      child: SizedBox(
        width: width + 10,
        child: Column(
          children: [
            Semantics(
              label: texts.role(role),
              excludeSemantics: true,
              child: fallen == null
                  ? card
                  : ColorFiltered(colorFilter: _faded, child: card),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                if (won)
                  WiselessIcon(
                    WiselessIcons.trophy,
                    size: 14,
                    semanticLabel: texts.gamesResultsWinners,
                    color: palette.text,
                  ),
                Flexible(
                  child: Text(
                    player == widget.table.me?.id
                        ? texts.gamesSeatYou
                        : widget.table.nameOf(player),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.text,
                    ),
                  ),
                ),
              ],
            ),
            if (fallen != null)
              Text(
                texts.fall(fallen.how),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.25,
                  color: palette.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// A third of the colors and a little darker: CSS's saturate(0.3)
  /// brightness(0.88).
  static const _faded = ColorFilter.matrix([
    0.395, 0.440, 0.044, 0, 0, //
    0.131, 0.705, 0.044, 0, 0,
    0.131, 0.440, 0.308, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

class _Paper extends StatelessWidget {
  const _Paper({
    required this.title,
    required this.width,
    required this.tilt,
    required this.child,
  });

  final String title;
  final double width;
  final double tilt;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    return Transform.rotate(
      angle: tilt,
      child: Container(
        constraints: BoxConstraints(maxWidth: width),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
        decoration: BoxDecoration(
          color: look.paper,
          borderRadius: BorderRadius.circular(3),
          boxShadow: [
            BoxShadow(
              color: look.shadow,
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: GameLook.print.copyWith(fontSize: 19)),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({required this.table, required this.chapters});

  final GameTable table;
  final List<Chapter> chapters;

  String _told(AppLocalizations texts, Chapter chapter) {
    final (:night, :day, :fallen) = chapter;
    if (fallen == null) {
      return night != true
          ? texts.gamesMafiaStoryQuietDay
          : day == 1
          ? texts.gamesMafiaStoryMet
          : texts.gamesMafiaStoryQuietNight;
    }
    final name = table.nameOf(fallen.player);
    final lost = switch (fallen.how) {
      Fall.killed => texts.gamesMafiaStoryKilled(name),
      Fall.votedOut => texts.gamesMafiaStoryVotedOut(name),
      Fall.left => texts.gamesMafiaStoryLeft(name),
    };
    return fallen.role == null ? lost : '$lost ${texts.roleOr(fallen.role)}';
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    const quiet = TextStyle(fontSize: 14, height: 1.4, color: GameLook.ink2);
    return Column(
      spacing: 7,
      children: [
        for (final chapter in chapters)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                SizedBox(
                  width: 14,
                  height: MediaQuery.textScalerOf(context).scale(14) * 1.4,
                  child: chapter.night == null
                      ? null
                      : CustomPaint(painter: _Hour(night: chapter.night!)),
                ),
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(68),
                  child: switch (chapter.night) {
                    null => null,
                    true => Text(
                      texts.gamesMafiaNightTitle(chapter.day),
                      style: quiet,
                    ),
                    false => Text(
                      texts.gamesMafiaDayTitle(chapter.day),
                      style: quiet,
                    ),
                  },
                ),
                Expanded(
                  child: Text(
                    _told(texts, chapter),
                    style: chapter.fallen == null
                        ? quiet
                        : quiet.copyWith(color: GameLook.ink),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Hour extends CustomPainter {
  const _Hour({required this.night});

  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(0, (size.height - size.width) / 2)
      ..scale(size.width / 16);
    if (night) {
      canvas.fill(
        'M13 10.5 A6 6 0 1 1 6.5 2.5 A5 5 0 0 0 13 10.5 Z',
        0xFF404477,
      );
    } else {
      canvas.disc(8, 8, 5, 0xFFDD9A3C);
    }
  }

  @override
  bool shouldRepaint(_Hour old) => old.night != night;
}
