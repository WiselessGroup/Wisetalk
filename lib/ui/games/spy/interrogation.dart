import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../look.dart';
import '../words.dart';
import 'ballots.dart';
import 'paper.dart';

const _pale = Color(0xFFF3E6D9);

/// Somebody's photo under the lamp, and the votes coming in: they are accused,
/// and the watch has stopped, or they have named the word, and here is what
/// they said.
class Interrogation extends StatelessWidget {
  const Interrogation({super.key, required this.table, required this.phase});

  final GameTable table;

  /// [SpyAccusation] or [SpyJudging].
  final SpyPhase phase;

  @override
  Widget build(BuildContext context) {
    final (who, voted, said) = switch (phase) {
      SpyAccusation(:final suspect, :final voted, :final clockLeft) => (
        suspect,
        voted,
        _Watch(left: max(0, (clockLeft / 1000).round())),
      ),
      SpyJudging(:final spy, :final voted, :final guess) => (
        spy,
        voted,
        _Slip(guess),
      ),
      _ => throw ArgumentError.value(phase),
    };
    final shadow = GameLook.of(context).shadow;
    // A dark room in both schemes: it is a scene, not a surface.
    return Theme(
      data: gameTheme(Brightness.dark),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: _pale),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF1D2440),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: shadow,
                blurRadius: 22,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 500;
              final ballots = Ballots(table: table, phase: phase, voted: voted);
              final stand = _Stand(
                table: table,
                player: table.player(who),
                height: wide ? 264 : 184,
                photo: wide ? 128 : 104,
              );
              if (wide) {
                return Row(
                  children: [
                    Expanded(flex: 2, child: stand),
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 20, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 18,
                          children: [said, ballots],
                        ),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(flex: 6, child: stand),
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 12, 14, 12),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: said,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: ballots,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Stand extends StatelessWidget {
  const _Stand({
    required this.table,
    required this.player,
    required this.height,
    required this.photo,
  });

  final GameTable table;
  final Player? player;
  final double height;
  final double photo;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: motion(context, const Duration(milliseconds: 420)),
              builder: (context, t, _) => CustomPaint(painter: _Lamp(t)),
            ),
          ),
        ),
        if (player case final player?)
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: Enter.stamp(
                key: ValueKey(player.id),
                delay: 160,
                child: Transform.rotate(
                  angle: -0.035,
                  child: Polaroid(table: table, player: player, width: photo),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// The bulb stutters once as it is switched on: [on] is how far it is.
class _Lamp extends CustomPainter {
  const _Lamp(this.on);

  final double on;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / 260;
    canvas
      ..translate(size.width / 2 - 120 * scale, 0)
      ..scale(scale);
    final light = on < 0.2
        ? 0.0
        : on < 0.35
        ? 0.5
        : on < 0.6
        ? 0.1
        : 1.0;
    int lit(double alpha) =>
        ((alpha * light * 255).round() << 24) | (0xFFFDEAC0 & 0xFFFFFF);
    canvas
      ..fill('M100 40 H140 L236 260 H4 Z', lit(0.16))
      ..fill('M106 40 H134 L196 260 H44 Z', lit(0.16))
      ..stroke('M120 0 V18', 0xFF0F1122, 3)
      ..fill('M112 16 H128 L152 42 H88 Z', 0xFF4A5085)
      ..fill('M96 42 H144 Q136 52 120 52 Q104 52 96 42 Z', lit(1));
  }

  @override
  bool shouldRepaint(_Lamp old) => old.on != on;
}

/// The clock stands, with [left] seconds on it.
class _Watch extends StatelessWidget {
  const _Watch({required this.left});

  final int left;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CustomPaint(size: const Size(40, 48), painter: _Dial(left)),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: Text(
          AppLocalizations.of(context).gamesSpyAccusationStopped(clock(left)),
          style: const TextStyle(
            fontSize: 15,
            height: 1.35,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ),
    ],
  );
}

class _Dial extends CustomPainter {
  const _Dial(this.left);

  final int left;

  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xFFC9A968);
    void hand(double turn, double length, double width) => canvas.placed(
      24,
      35,
      degrees: turn * 360,
      () => canvas.drawLine(
        Offset.zero,
        Offset(0, -length),
        Paint()
          ..color = GameLook.ink
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      ),
    );
    canvas
      ..scale(size.width / 48)
      ..drawCircle(
        const Offset(24, 6),
        4.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = gold,
      )
      ..box(21, 9, 6, 6, 0xFFC9A968)
      ..disc(24, 35, 21, 0xFFC9A968)
      ..disc(24, 35, 17, 0xFFFBF1E6)
      ..stroke(
        'M24 20 V23 M24 47 V50 M9 35 H12 M36 35 H39',
        0xFF5A5672,
        1.6,
        round: true,
      );
    hand(left / 3600, 9, 2.6);
    hand(left % 60 / 60, 13, 1.6);
    canvas.disc(24, 35, 1.8, 0xFFC4556A);
  }

  @override
  bool shouldRepaint(_Dial old) => old.left != left;
}

/// What they said, on a slip of paper.
class _Slip extends StatelessWidget {
  const _Slip(this.guess);

  final String guess;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: 0.026,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: GameLook.of(context).paper,
        borderRadius: BorderRadius.circular(3),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Text(
          guess,
          style: GameLook.print.copyWith(
            fontSize: fitted(guess, constraints.maxWidth, 24),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
