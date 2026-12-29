import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../keys.dart';
import '../look.dart';
import 'ballots.dart';
import 'desk.dart';
import 'paper.dart';

/// The last vote: everybody's photo on a cork board, and mine to circle.
class Suspects extends StatelessWidget {
  const Suspects({super.key, required this.table, required this.phase});

  final GameTable table;
  final SpyLastVote phase;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final notes = deskOf(table).notes;
    final suspects = suspectsOf(
      table.game!.players,
      table.playing ? table.me?.id : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 480;
            final photo = narrow ? 92.0 : 104.0;
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: narrow ? 8 : 16,
                vertical: 24,
              ),
              decoration: BoxDecoration(
                color: look.cork,
                border: Border.all(color: look.woodDark, width: 8),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: look.shadow,
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: narrow ? 10 : 16,
                runSpacing: narrow ? 16 : 20,
                children: [
                  for (final (index, player) in suspects.indexed)
                    Enter.deal(
                      key: ValueKey(player.id),
                      index: index,
                      child: Transform.rotate(
                        angle: (index * 5 % 7 - 3) * 0.0175,
                        child: _Pinned(
                          table: table,
                          photo: Polaroid(
                            table: table,
                            player: player,
                            width: photo,
                            note: switch (notes[player.id]) {
                              null || '' => null,
                              final note => note,
                            },
                          ),
                          chosen: phase.yourVote == player.id,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        Ballots(table: table, phase: phase, voted: phase.voted),
      ],
    );
  }
}

class _Pinned extends StatelessWidget {
  const _Pinned({
    required this.table,
    required this.photo,
    required this.chosen,
  });

  final GameTable table;
  final Polaroid photo;
  final bool chosen;

  @override
  Widget build(BuildContext context) {
    final pinned = Stack(
      clipBehavior: Clip.none,
      children: [
        photo,
        Positioned(
          top: -5,
          left: photo.width / 2 - 6.5,
          child: const CustomPaint(size: Size(13, 13), painter: _Tack()),
        ),
        if (chosen)
          Positioned.fill(
            left: -10,
            top: -10,
            right: -10,
            bottom: -10,
            child: IgnorePointer(
              child: TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: motion(context, const Duration(milliseconds: 380)),
                curve: Curves.easeInOut,
                builder: (context, drawn, _) =>
                    CustomPaint(painter: _Circle(drawn)),
              ),
            ),
          ),
      ],
    );
    if (!table.playing) return pinned;
    return Pressable(
      chosen: chosen,
      radius: 4,
      onPressed: () => pick(table, Errand.vote, photo.player.id),
      child: pinned,
    );
  }
}

class _Tack extends CustomPainter {
  const _Tack();

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..drawOval(
      const Rect.fromLTWH(1.5, 7, 13, 10),
      Paint()
        ..color = const Color(0x66140E0A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
    )
    ..disc(6.5, 6.5, 6.5, 0xFFB8405A)
    ..disc(5.7, 5.5, 5.3, 0xFFD8596F);

  @override
  bool shouldRepaint(_Tack old) => false;
}

/// Drawn by hand with a red pencil, [drawn] of it so far.
class _Circle extends CustomPainter {
  const _Circle(this.drawn);

  final double drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final line =
        svgPath(
          'M58 6 C22 2 5 28 6 56 C7 88 30 105 56 103 C84 100 97 78 94 48 C91 18 66 4 34 13',
        ).transform(
          Matrix4.diagonal3Values(
            size.width / 100,
            size.height / 110,
            1,
          ).storage,
        );
    for (final metric in line.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * drawn),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..color = stampRed,
      );
    }
  }

  @override
  bool shouldRepaint(_Circle old) => old.drawn != drawn;
}
