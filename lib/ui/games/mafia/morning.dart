import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import 'roles.dart';
import 'town.dart';

/// The town wakes up: first it gets light, then the paper lands on the table
/// with the news, and the talk begins.
class Morning extends StatelessWidget {
  const Morning({
    super.key,
    required this.table,
    required this.view,
    required this.phase,
    required this.headline,
    required this.story,
    required this.out,
    required this.talk,
  });

  final GameTable table;
  final MafiaView view;
  final MafiaDay phase;
  final String headline;
  final String story;

  /// The paper is out.
  final bool out;

  /// The [Talk] is beside or under the paper, not somewhere else.
  final bool talk;

  @override
  Widget build(BuildContext context) {
    final paper = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 496),
      child: _Landing(
        out: out,
        child: _Paper(
          day: phase.day,
          killed: phase.killed != null,
          headline: headline,
          story: story,
        ),
      ),
    );
    if (!talk) return Center(child: paper);
    final count = Talk(table: table, view: view, phase: phase, out: out);
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 560
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [paper, count],
            )
          : Row(
              spacing: 28,
              children: [
                Expanded(flex: 2, child: paper),
                Expanded(child: count),
              ],
            ),
    );
  }
}

/// Off the bike and onto the table. The place is kept before the paper is
/// there: nothing jumps when it lands.
class _Landing extends StatefulWidget {
  const _Landing({required this.out, required this.child});

  final bool out;
  final Widget child;

  @override
  State<_Landing> createState() => _LandingState();
}

class _LandingState extends State<_Landing>
    with SingleTickerProviderStateMixin {
  late final _flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.out ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Landing old) {
    super.didUpdateWidget(old);
    if (widget.out && !old.out) _flight.forward();
    if (!widget.out) _flight.value = 0;
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: !widget.out,
    child: AnimatedBuilder(
      animation: _flight,
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) {
        final u = 1 - Curves.easeOutQuart.transform(_flight.value);
        return Opacity(
          opacity: ((1 - u) * 4).clamp(0, 1),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(u * 144, u * -224, 0)
              ..rotateZ(u * 3.49 - 0.014)
              ..scaleByDouble(1 + u * 0.3, 1 + u * 0.3, 1, 1),
            child: child,
          ),
        );
      },
    ),
  );
}

class _Paper extends StatelessWidget {
  const _Paper({
    required this.day,
    required this.killed,
    required this.headline,
    required this.story,
  });

  final int day;
  final bool killed;
  final String headline;
  final String story;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final texts = AppLocalizations.of(context);
    final mast = GameLook.print.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: GameLook.ink2,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: look.paper,
        boxShadow: [
          BoxShadow(
            color: look.shadow,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: look.shadow,
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 16,
            children: [
              Expanded(child: Text(texts.gamesMafiaPaperName, style: mast)),
              Text(texts.gamesMafiaDayTitle(day), style: mast),
            ],
          ),
          Container(
            height: 3,
            margin: const EdgeInsets.only(top: 6, bottom: 12),
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: GameLook.ink2),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => Row(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomPaint(
                  size: Size.square(constraints.maxWidth < 300 ? 72 : 88),
                  painter: _Picture(killed: killed),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          headline,
                          style: GameLook.print.copyWith(
                            fontSize: (14 + constraints.maxWidth * 0.025).clamp(
                              20,
                              25,
                            ),
                            height: 1.12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        story,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          color: GameLook.ink2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // More news nobody reads.
                      for (final share in const [1.0, 0.62])
                        FractionallySizedBox(
                          widthFactor: share,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 2,
                            margin: const EdgeInsets.only(top: 6),
                            color: const Color(0xFFCFC0B2),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Picture extends CustomPainter {
  const _Picture({required this.killed});

  final bool killed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..scale(size.width / 100)
      ..box(0, 0, 100, 100, 0xFFD9CCC0);
    if (killed) {
      canvas
        ..disc(70, 30, 12, 0xFFEFE5DA)
        ..fill('M0 78 Q50 66 100 78 V100 H0 Z', 0xFFB9ACA4)
        ..placed(16, 18, scale: 2.8, () => paintStone(canvas));
    } else {
      canvas
        ..disc(50, 58, 22, 0xFFF2C879)
        ..stroke(
          'M50 26 V16 M27 35 L20 28 M73 35 L80 28 M18 58 H8 M82 58 H92',
          0xFFF2C879,
          4,
          round: true,
        )
        ..fill(
          'M0 66 l16 -13 l16 13 V56 h14 v14 h10 l14 -12 l14 12 v-6 h16 V100 H0 Z',
          0xFF6D6484,
        );
    }
  }

  @override
  bool shouldRepaint(_Picture old) => old.killed != killed;
}

/// How many have talked enough, and the button to say so. Comes with the news:
/// whoever is lost has nothing to press, and that is news too.
class Talk extends StatelessWidget {
  const Talk({
    super.key,
    required this.table,
    required this.view,
    required this.phase,
    required this.out,
  });

  final GameTable table;
  final MafiaView view;
  final MafiaDay phase;
  final bool out;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !out,
    child: ExcludeFocus(
      excluding: !out,
      child: ExcludeSemantics(
        excluding: !out,
        child: AnimatedOpacity(
          opacity: out ? 1 : 0,
          duration: motion(context, const Duration(milliseconds: 280)),
          child: _content(context),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final me = table.me;
    final ready = phase.ready.contains(me?.id);
    final talk = readiness(view, table.game!.players, phase.ready);
    return Semantics(
      label: texts.gamesMafiaDayReady,
      explicitChildNodes: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        runSpacing: 8,
        children: [
          if (table.playing && view.fallenOf(me!.id) == null)
            FilledButton(
              onPressed: ready ? null : () => table.send(GameAction.ready),
              child: Text(
                ready ? texts.gamesMafiaReady : texts.gamesMafiaDayReady,
              ),
            ),
          ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                for (var i = 0; i < talk.needed; i++)
                  _Slot(full: i < talk.count),
              ],
            ),
          ),
          Text(
            texts.gamesMafiaDayCount(talk.count, talk.needed),
            style: TextStyle(
              fontSize: 15,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: context.palette.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// A ballot that waits for the box, or its empty place.
class _Slot extends StatelessWidget {
  const _Slot({required this.full});

  final bool full;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: full ? 1 : 0),
    duration: motion(context, const Duration(milliseconds: 300)),
    curve: const SpringCurve(),
    builder: (context, share, _) => CustomPaint(
      size: const Size(14, 18),
      painter: _Ballot(
        share,
        edge: context.palette.muted,
        fill: Theme.of(context).brightness == Brightness.dark
            ? GameLook.of(context).paper
            : const Color(0xFF404477),
      ),
    ),
  );
}

class _Ballot extends CustomPainter {
  const _Ballot(this.share, {required this.edge, required this.fill});

  final double share;
  final Color edge;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = share.clamp(0.0, 1.0);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = edge.withValues(alpha: edge.a * (1 - shown));
    final side = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(2.5),
        ),
      );
    for (final metric in side.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 5) {
        canvas.drawPath(metric.extractPath(at, at + 3), outline);
      }
    }
    canvas
      ..translate(size.width / 2, size.height / 2 - 2.4 * share)
      ..rotate(-0.07 * share)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.width,
            height: size.height,
          ),
          const Radius.circular(2.5),
        ),
        Paint()..color = fill.withValues(alpha: shown),
      );
  }

  @override
  bool shouldRepaint(_Ballot old) =>
      old.share != share || old.edge != edge || old.fill != fill;
}
