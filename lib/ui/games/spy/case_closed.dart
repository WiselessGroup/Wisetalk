import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../art.dart';
import '../look.dart';
import '../pieces.dart';
import '../words.dart';
import 'paper.dart';

/// The end: the folder opens on the word and on who did not have it.
class CaseClosed extends StatelessWidget {
  const CaseClosed({super.key, required this.table, required this.phase});

  final GameTable table;
  final SpyFinished phase;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final SpyFinished(:winner, :why, :spies) = phase;
    final title = switch (winner) {
      _ when why is CalledOff => texts.gamesSpyEndCalledOff,
      Winner.town => texts.gamesSpyEndCaught,
      _ => texts.gamesSpyEndAway(spies.length),
    };
    final detail = switch (why) {
      Convicted(:final player) =>
        winner == Winner.town
            ? texts.gamesSpyEndConvicted(table.nameOf(player))
            : texts.gamesSpyEndInnocent(table.nameOf(player)),
      Guessed(:final player, :final guess) =>
        winner == Winner.hidden
            ? texts.gamesSpyEndGuessed(table.nameOf(player), guess)
            : texts.gamesSpyEndWrong(table.nameOf(player), guess),
      NoVerdict() => texts.gamesSpyEndNoVerdict,
      CalledOff() => texts.gamesSpyEndTooFew,
    };
    return Results(
      table: table,
      title: title,
      detail: detail,
      winners: [
        if (winner != Winner.nobody)
          for (final p in table.game!.players)
            if (spies.contains(p.id) == (winner == Winner.hidden)) p.id,
      ],
      roster: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 896),
        child: _File(
          word: (width) => _TheWord(word: phase.word, width: width),
          spies: _Spies(
            table: table,
            spies: [for (final id in spies) ?table.player(id)],
            mark: switch (winner) {
              Winner.nobody => texts.gamesSpyStampCalledOff,
              Winner.town => texts.gamesSpyStampSolved,
              Winner.hidden => texts.gamesSpyStampUnsolved,
            },
            solved: winner == Winner.town,
          ),
        ),
      ),
    );
  }
}

/// A folder that opens once: its cover, with [word] on the inside, turns over
/// from [spies].
class _File extends StatefulWidget {
  const _File({required this.word, required this.spies});

  /// By the width of the page.
  final Widget Function(double width) word;
  final Widget spies;

  @override
  State<_File> createState() => _FileState();
}

class _FileState extends State<_File> with SingleTickerProviderStateMixin {
  /// Of manila around a page, and between the two leaves.
  static const _edge = 12.0;
  static const _spine = 1.5;

  late final _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 940),
  );
  late final _turn = CurvedAnimation(
    parent: _open,
    curve: const Interval(180 / 940, 1, curve: Cubic(0.3, 0.1, 0.2, 1)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_open.isDismissed) return;
    if (holdsStill(context)) {
      _open.value = 1;
    } else {
      _open.forward();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 600;
      final width = constraints.maxWidth;
      final page = (wide ? (width - _spine) / 2 : width) - 2 * _edge - 32;
      final manila = manilaOf(context);
      const corner = Radius.circular(10);
      final left = wide
          ? const BorderRadius.horizontal(left: corner)
          : const BorderRadius.vertical(top: corner);
      Widget leaf(BorderRadius radius, Widget page) => DecoratedBox(
        decoration: BoxDecoration(
          color: manila.face,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: GameLook.of(context).shadow,
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
            BoxShadow(color: manila.edge, offset: const Offset(0, 3)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(_edge),
          child: Sheet(
            flat: true,
            padding: const EdgeInsets.all(16),
            child: page,
          ),
        ),
      );
      final cover = AnimatedBuilder(
        animation: _turn,
        builder: (context, inside) {
          final angle = pi * (1 - _turn.value);
          final matrix = Matrix4.identity()..setEntry(3, 2, 0.0007);
          if (wide) {
            matrix.rotateY(angle);
          } else {
            matrix.rotateX(-angle);
          }
          return Transform(
            alignment: wide ? Alignment.centerRight : Alignment.bottomCenter,
            transform: matrix,
            child: Stack(
              children: [
                inside!,
                if (_turn.value < 0.5)
                  Positioned.fill(
                    child: Transform.flip(
                      flipX: wide,
                      flipY: !wide,
                      child: _Outside(
                        color: manila.face,
                        radius: wide
                            ? const BorderRadius.horizontal(right: corner)
                            : const BorderRadius.vertical(bottom: corner),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        child: leaf(left, widget.word(page)),
      );
      final base = leaf(
        wide
            ? const BorderRadius.horizontal(right: corner)
            : const BorderRadius.vertical(bottom: corner),
        widget.spies,
      );
      // The cover is over the other leaf while it turns: it is painted last.
      return wide
          ? IntrinsicHeight(
              child: Row(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _spine,
                children: [
                  Expanded(child: base),
                  Expanded(child: cover),
                ],
              ),
            )
          : Column(
              verticalDirection: VerticalDirection.up,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [base, cover],
            );
    },
  );
}

class _Outside extends StatelessWidget {
  const _Outside({required this.color, required this.radius});

  final Color color;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: radius),
    child: const Center(
      child: CustomPaint(size: Size(176, 176), painter: _Emblem()),
    ),
  );
}

class _Emblem extends CustomPainter {
  const _Emblem();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 160)
      ..drawCircle(
        const Offset(80, 80),
        62,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFF93703F),
      );
    paintOwl(canvas, 80, 88, 0.1, eyes: Eyes.closed);
    canvas.placed(80, 56, scale: 0.63, () => paintHat(canvas));
  }

  @override
  bool shouldRepaint(_Emblem old) => false;
}

const _heading = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w600,
  color: GameLook.ink2,
);

/// A photo of the word, like those of people.
class _TheWord extends StatelessWidget {
  const _TheWord({required this.word, required this.width});

  final Character word;

  /// Of the page.
  final double width;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final name = texts.say(word.name);
    final print = min(240.0, width);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Semantics(
          header: true,
          child: Text(texts.gamesSpyEndWord, style: _heading),
        ),
        // A row knows how high this will be before it is laid out.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.rotate(
              angle: 0.026,
              child: Container(
                width: print,
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 13),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFAF3),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    const BoxShadow(
                      color: Color(0x59140E0A),
                      blurRadius: 13,
                      offset: Offset(0, 5.5),
                    ),
                    BoxShadow(
                      color: GameLook.of(context).cardEdge,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  spacing: 6,
                  children: [
                    SizedBox(
                      height: 104,
                      child: WordPicture(word: word, name: name),
                    ),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: GameLook.print.copyWith(
                        fontSize: fitted(name, print - 20, 24),
                        height: 1.1,
                      ),
                    ),
                    if (word.hint case final hint?)
                      Text(
                        texts.say(hint),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: GameLook.ink2,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
      ],
    );
  }
}

class _Spies extends StatelessWidget {
  const _Spies({
    required this.table,
    required this.spies,
    required this.mark,
    required this.solved,
  });

  final GameTable table;
  final List<Player> spies;
  final String mark;
  final bool solved;

  @override
  Widget build(BuildContext context) {
    final color = solved ? const Color(0xFF2F7A4D) : stampRed;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Semantics(
              header: true,
              child: Text(
                AppLocalizations.of(context).gamesSpyEndSpies(spies.length),
                style: _heading,
              ),
            ),
            Align(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  for (final (index, spy) in spies.indexed)
                    Flexible(
                      child: Transform.rotate(
                        angle: index.isOdd ? 0.052 : -0.052,
                        child: Polaroid(table: table, player: spy, width: 128),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 34),
          ],
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Enter.stamp(
            delay: 1150,
            child: Transform.rotate(
              angle: -0.157,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: color, width: 3),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  mark,
                  textScaler: TextScaler.noScaling,
                  style: GameLook.print.copyWith(
                    fontSize: 28,
                    height: 1.1,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
