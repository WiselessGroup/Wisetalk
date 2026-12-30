import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pieces.dart';
import 'desk.dart';
import 'paper.dart';

/// Everybody in the order they speak, with a line for what I heard. A feather
/// drifts from line to line and lies where the hint is given.
class Statements extends StatefulWidget {
  const Statements({super.key, required this.table, required this.phase});

  final GameTable table;
  final SpyPhase phase;

  @override
  State<Statements> createState() => _StatementsState();
}

class _StatementsState extends State<Statements> {
  /// The line the feather was last on: it waits there while the clock stands.
  int _line = 0;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final players = widget.table.game!.players;
    final turn = switch (widget.phase) {
      SpyHints(:final turn) => turn,
      _ => null,
    };
    final at = players.indexWhere((p) => p.id == turn);
    if (at >= 0) _line = at;
    final height = max(
      44,
      MediaQuery.textScalerOf(context).scale(30),
    ).roundToDouble();
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 480;
        final side = narrow ? 10.0 : 16.0;
        return Sheet(
          padding: EdgeInsets.fromLTRB(side, 16, side, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SheetTitle(texts.gamesSpyNotesTitle, texts.gamesSpyNotesPrivate),
              const SizedBox(height: 8),
              Stack(
                children: [
                  Column(
                    children: [
                      for (final (index, player) in players.indexed)
                        _Line(
                          key: ValueKey(player.id),
                          table: widget.table,
                          player: player,
                          now: index == at,
                          height: height,
                          name: narrow
                              ? constraints.maxWidth * 0.36
                              : constraints.maxWidth * 0.32,
                        ),
                    ],
                  ),
                  _Feather(line: _line, height: height, shown: at >= 0),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Line extends StatefulWidget {
  const _Line({
    super.key,
    required this.table,
    required this.player,
    required this.now,
    required this.height,
    required this.name,
  });

  final GameTable table;
  final Player player;

  /// They give the hint.
  final bool now;
  final double height;

  /// Width of the name.
  final double name;

  @override
  State<_Line> createState() => _LineState();
}

class _LineState extends State<_Line> {
  late final _note = TextEditingController(
    text: deskOf(widget.table).notes[widget.player.id],
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final player = widget.player;
    const none = InputBorder.none;
    final written = GameLook.print.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w400,
    );
    return AnimatedContainer(
      duration: motion(context, const Duration(milliseconds: 300)),
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.now ? const Color(0x2E9C87D1) : const Color(0x009C87D1),
        border: const Border(top: BorderSide(color: Color(0x242B2A45))),
      ),
      child: Row(
        children: [
          const SizedBox(width: _Feather.width),
          SizedBox(
            width: widget.name,
            child: PlayerChip(
              table: widget.table,
              player: player,
              size: 28,
              row: true,
            ),
          ),
          Expanded(
            child: Semantics(
              label: texts.gamesSpyNotesOf(widget.table.called(player)),
              child: TextField(
                controller: _note,
                onChanged: (text) =>
                    deskOf(widget.table).notes[player.id] = text.trim(),
                inputFormatters: [LengthLimitingTextInputFormatter(120)],
                textInputAction: TextInputAction.done,
                cursorColor: GameLook.ink,
                style: written,
                decoration: InputDecoration(
                  hintText: widget.now ? texts.gamesSpyNotesPlaceholder : null,
                  hintMaxLines: 1,
                  hintStyle: written.copyWith(color: GameLook.ink2),
                  isDense: true,
                  filled: false,
                  border: none,
                  enabledBorder: none,
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: context.palette.muted,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feather extends StatelessWidget {
  const _Feather({
    required this.line,
    required this.height,
    required this.shown,
  });

  static const width = 28.0;

  final int line;
  final double height;
  final bool shown;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: motion(context, const Duration(milliseconds: 200)),
        child: TweenAnimationBuilder(
          tween: Tween<double>(end: line.toDouble()),
          duration: motion(context, const Duration(milliseconds: 620)),
          curve: Curves.easeInOutCubic,
          builder: (context, at, _) => CustomPaint(painter: _Quill(at, height)),
        ),
      ),
    ),
  );
}

class _Quill extends CustomPainter {
  const _Quill(this.at, this.height);

  /// The line it is at, or between which two.
  final double at;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    // Rocks as it passes from one line to the next.
    final rock = sin(pi * (at - at.floor()));
    canvas.placed(
      _Feather.width / 2 + 10 * rock,
      height * (at + 0.5),
      degrees: 28 * rock,
      scale: 26 / 48,
      () {
        canvas.translate(-24, -24);
        paintQuill(canvas);
      },
    );
  }

  @override
  bool shouldRepaint(_Quill old) => old.at != at || old.height != height;
}
