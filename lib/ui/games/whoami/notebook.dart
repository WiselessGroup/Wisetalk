import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../l10n/app_localizations.dart';
import '../look.dart';
import 'memory.dart';
import 'scene.dart';

/// What I have found out about myself: each answer I got, with what I asked if
/// I care to write it down. It never leaves this device.
class Notebook extends StatelessWidget {
  const Notebook({super.key, required this.memory, required this.asking});

  final Memory memory;
  final bool asking;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final texts = AppLocalizations.of(context);
    final lines = [
      for (final line in memory.lines.reversed)
        if (asking || line.answer != null) line,
    ];
    Widget sheet(double inset, Widget? child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.paper,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(6),
            bottom: Radius.circular(10),
          ),
          boxShadow: [
            BoxShadow(color: look.cardEdge, offset: const Offset(0, 1.5)),
          ],
        ),
        child: child,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: texts.gamesWhoNotebookTitle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: look.shadow,
              offset: const Offset(0, 12),
              blurRadius: 22,
              spreadRadius: -6,
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(top: 8, bottom: -4, child: sheet(1.5, null)),
            sheet(
              0,
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
                child: Theme(
                  // On paper, whatever the scheme.
                  data: Theme.of(context).copyWith(
                    textSelectionTheme: TextSelectionThemeData(
                      cursorColor: GameLook.ink,
                      selectionHandleColor: GameLook.ink2,
                      selectionColor: GameLook.ink.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          texts.gamesWhoNotebookTitle,
                          style: GameLook.print.copyWith(fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        spacing: 5,
                        children: [
                          const WiselessIcon(
                            WiselessIcons.lock,
                            size: 13,
                            color: GameLook.ink2,
                          ),
                          Flexible(
                            child: Text(
                              texts.gamesWhoNotebookOnly,
                              style: const TextStyle(
                                fontSize: 12,
                                color: GameLook.ink2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (lines.isEmpty)
                        Text(
                          texts.gamesWhoNotebookEmpty,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            color: GameLook.ink2,
                          ),
                        ),
                      for (final line in lines)
                        _LineView(key: ObjectKey(line), line: line),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              top: -6,
              height: 19,
              child: CustomPaint(painter: _Spiral(look.woodDark)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineView extends StatelessWidget {
  const _LineView({super.key, required this.line});

  final Line line;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final answer = line.answer;
    final prompt = answer == null
        ? texts.gamesWhoNotebookNow
        : texts.gamesWhoNotebookUnnamed;
    final style = GameLook.print.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.25,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x33404477))),
      ),
      child: Row(
        spacing: 10,
        children: [
          if (answer == null)
            const CustomPaint(size: Size.square(22), painter: _OpenMark())
          else
            AnswerMark(answer, size: 22),
          Expanded(
            child: switch (line.guess) {
              final guess? => Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Text(texts.gamesWhoNotebookNot(guess), style: style),
              ),
              null => TextFormField(
                initialValue: line.words,
                onChanged: (words) => line.words = words,
                maxLength: 120,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                style: style,
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  counterText: '',
                  hintText: prompt,
                  hintStyle: style.copyWith(fontSize: 15, color: GameLook.ink2),
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  border: InputBorder.none,
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: GameLook.ink, width: 2),
                  ),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// A question without its answer yet.
class _OpenMark extends CustomPainter {
  const _OpenMark();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x8C404477);
    for (var i = 0; i < 9; i++) {
      canvas.drawArc(
        (Offset.zero & size).deflate(1.5),
        i * 0.698,
        0.42,
        false,
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_OpenMark old) => false;
}

class _Spiral extends CustomPainter {
  const _Spiral(this.hole);

  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    final rings = (size.width / 18).floor();
    final step = size.width / rings;
    final wire = Paint()
      ..strokeWidth = 3
      ..color = const Color(0xFF8D8AA8);
    for (var i = 0; i < rings; i++) {
      final x = step * (i + 0.5);
      canvas
        ..drawCircle(Offset(x, 15), 2.8, Paint()..color = hole)
        ..drawLine(Offset(x, 0), Offset(x, 15), wire);
    }
  }

  @override
  bool shouldRepaint(_Spiral old) => old.hole != hole;
}
