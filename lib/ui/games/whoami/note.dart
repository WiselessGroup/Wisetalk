// The paper notes people wear here, how they get on a forehead, and who may
// read them.

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pieces.dart';
import '../words.dart';
import 'fitted.dart';
import 'memory.dart';
import 'once.dart';

/// How long the drums roll before a guess turns out right or wrong.
const drumroll = 1400;

/// The pad has five colors; everybody at the table keeps theirs for the round.
const _papers = [
  Color(0xFFFBE3A6),
  Color(0xFFCFE6C4),
  Color(0xFFC3D8F7),
  Color(0xFFF8CDB5),
  Color(0xFFF1CBD8),
];
const _leans = [-3.0, 2.0, -1.5, 3.5, -2.5];

const _degree = pi / 180;

TextStyle _written(double size) => GameLook.print.copyWith(
  fontSize: size,
  fontWeight: FontWeight.w600,
  height: 1.15,
);

/// A paper note with a strip of tape. Everything on it follows its [size],
/// that of the letters.
class Note extends StatelessWidget {
  const Note({
    super.key,
    required this.seat,
    required this.size,
    this.text = '',
    this.emoji,
    this.child,
    this.held = false,
    this.lines = 3,
    this.strip = false,
  }) : _folded = false;

  /// Folded up, so that nobody reads it.
  const Note.folded({super.key, required this.seat, required this.size})
    : text = '',
      emoji = null,
      child = null,
      held = false,
      lines = 1,
      strip = false,
      _folded = true;

  /// The one I may not read.
  Note.unknown({
    super.key,
    required this.seat,
    required this.size,
    this.strip = false,
  }) : text = '',
       emoji = null,
       child = Text(
         '?',
         style: _written(size * (strip ? 1 : 1.7)).copyWith(height: 1),
       ),
       held = false,
       lines = 1,
       _folded = false;

  /// Whose note it is, by their place at the table: gives it its color and
  /// its tilt.
  final int seat;
  final double size;
  final String text;
  final String? emoji;

  /// Instead of the text.
  final Widget? child;

  /// In the hand over the pad: higher, with a longer shadow.
  final bool held;
  final int lines;

  /// Hardly more than its one line, for a picture the size of a stamp.
  final bool strip;
  final bool _folded;

  @override
  Widget build(BuildContext context) {
    final em = size;
    final shadow = GameLook.of(context).shadow;
    final tone = _papers[seat % _papers.length];
    final dark = Theme.of(context).brightness == Brightness.dark;
    final paper = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          stops: const [0, 0.45],
          colors: [
            Color.alphaBlend(GameLook.ink.withValues(alpha: 0.07), tone),
            tone,
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(em * 0.1),
          topRight: Radius.circular(em * 0.1),
          bottomRight: Radius.circular(em * 0.5),
          bottomLeft: Radius.circular(em * 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: shadow,
            offset: held
                ? Offset(em * 0.5, em * 1.1)
                : Offset(em * 0.1, em * 0.4),
            blurRadius: em * (held ? 1.3 : 0.7),
          ),
          BoxShadow(
            color: Color.alphaBlend(GameLook.ink.withValues(alpha: 0.2), tone),
            offset: Offset(0, em * 0.08),
          ),
        ],
      ),
      child: _folded
          ? CustomPaint(
              size: Size(em * 4.6, em * 4.6 * 22 / 48),
              painter: _Envelope(tone),
            )
          : ConstrainedBox(
              constraints: strip
                  ? const BoxConstraints()
                  : BoxConstraints(minWidth: em * 3.6, minHeight: em * 2.5),
              child: Padding(
                padding: strip
                    ? EdgeInsets.symmetric(
                        horizontal: em * 0.5,
                        vertical: em * 0.15,
                      )
                    : EdgeInsets.fromLTRB(
                        em * 0.5,
                        em * 0.6,
                        em * 0.5,
                        em * 0.45,
                      ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: child ?? _words(em),
                ),
              ),
            ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Transform.rotate(
        angle: _leans[seat % _leans.length] * _degree,
        child: _folded || strip
            ? paper
            : Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  paper,
                  Positioned(
                    top: em * -0.4,
                    child: Transform.rotate(
                      angle: 2 * _degree,
                      child: Container(
                        width: em * 2.3,
                        height: em * 0.75,
                        color: dark
                            ? const Color(0x9EEBE6F0)
                            : const Color(0xC7FFFDF6),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _words(double em) {
    final words = FittedText(text, style: _written(em), maxLines: lines);
    return switch (emoji) {
      null => words,
      final emoji => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: TextStyle(fontSize: em * 1.25, height: 1.15)),
          words,
        ],
      ),
    };
  }
}

class _Envelope extends CustomPainter {
  const _Envelope(this.tone);

  final Color tone;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 48)
      ..fill('M0 0 H48 V13 L24 22 L0 13 Z', 0x172B2A45)
      ..fill('M0 0 H48 L24 14 Z', tone.toARGB32())
      ..stroke('M0 0 L24 14 L48 0', 0x402B2A45, 0.8)
      ..disc(24, 13, 4.5, 0xFFB4475C)
      ..stroke('M22.4 13 L23.6 14.3 L25.8 11.7', 0xFFFBE3E6, 0.9);
  }

  @override
  bool shouldRepaint(_Envelope old) => old.tone != tone;
}

/// A note with nothing on it yet, in the hand.
class BlankNote extends StatelessWidget {
  const BlankNote({super.key, required this.seat, required this.size});

  final int seat;
  final double size;

  @override
  Widget build(BuildContext context) => Note(
    seat: seat,
    size: size,
    held: true,
    child: CustomPaint(
      size: Size(size * 3.6, size * 1.5),
      painter: const _Rules(),
    ),
  );
}

class _Rules extends CustomPainter {
  const _Rules();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 64)
      ..stroke('M6 8 H58 M6 18 H42', 0x472B2A45, 1.6, round: true);
  }

  @override
  bool shouldRepaint(_Rules old) => false;
}

/// A note being written: letter after letter, a pencil over them.
class WritingNote extends StatelessWidget {
  const WritingNote({
    super.key,
    required this.seat,
    required this.size,
    required this.text,
    this.emoji,
  });

  final int seat;
  final double size;
  final String text;
  final String? emoji;

  static const _letter = 32;

  /// The way of the pencil: when, how far across and down in the size of the
  /// letters, turned how.
  static const _way = [
    (0.0, 0.0, 0.0, 0.0),
    (0.2, 0.9, -0.25, 8.0),
    (0.4, 1.8, 0.05, -4.0),
    (0.6, 2.7, -0.2, 7.0),
    (0.85, 3.6, 0.0, -2.0),
    (1.0, 4.6, -1.0, 20.0),
  ];

  @override
  Widget build(BuildContext context) {
    final letters = text.characters;
    final length = letters.length * _letter + 260;
    final style = _written(size);
    return Once(
      length: length,
      builder: (context, t, _) {
        final seen = (t * length / _letter).floor();
        final words = FittedText.of(
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: letters.take(seen).string),
                TextSpan(
                  text: letters.skip(seen).string,
                  style: const TextStyle(color: Colors.transparent),
                ),
              ],
            ),
            style: style,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            textWidthBasis: TextWidthBasis.longestLine,
          ),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Note(
              seat: seat,
              size: size,
              held: true,
              child: emoji == null
                  ? words
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          emoji!,
                          style: TextStyle(fontSize: size * 1.25, height: 1.15),
                        ),
                        words,
                      ],
                    ),
            ),
            if (t < 1)
              Positioned(
                left: size * 0.6,
                bottom: size * 0.4,
                child: CustomPaint(
                  size: Size.square(size * 1.9),
                  painter: _MovingPencil(t, size),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MovingPencil extends CustomPainter {
  const _MovingPencil(this.t, this.em);

  final double t;
  final double em;

  @override
  void paint(Canvas canvas, Size size) {
    final next = WritingNote._way.indexWhere((at) => at.$1 >= t).clamp(1, 5);
    final (t0, x0, y0, r0) = WritingNote._way[next - 1];
    final (t1, x1, y1, r1) = WritingNote._way[next];
    final part = (t - t0) / (t1 - t0);
    double between(double a, double b) => a + (b - a) * part;
    canvas.placed(
      between(x0, x1) * em,
      between(y0, y1) * em,
      degrees: between(r0, r1),
      scale: size.width / 40,
      () => canvas
        ..fill('M4 36 L8 25 L30 3 L37 10 L15 32 Z', 0xFFF0A35E)
        ..fill('M30 3 L37 10 L33 14 L26 7 Z', 0xFFD97B8C)
        ..fill('M4 36 L8 25 L15 32 Z', 0xFFFBE8D0)
        ..fill('M4 36 L5.6 31.6 L8.4 34.4 Z', 0xFF2B2A45),
    );
  }

  @override
  bool shouldRepaint(_MovingPencil old) => old.t != t;
}

/// Brings a note of [size] down on a forehead.
class Slap extends StatelessWidget {
  const Slap({
    super.key,
    required this.size,
    this.delay = 0,
    required this.child,
  });

  final double size;
  final int delay;
  final Widget child;

  static const _ease = Cubic(0.3, 0, 0.7, 1);

  @override
  Widget build(BuildContext context) => Once(
    delay: delay,
    length: 420,
    child: child,
    builder: (context, t, child) {
      final away = 1 - _ease.transform(min(t / 0.52, 1));
      final scale = t < 0.52
          ? 0.88 + 0.82 * away
          : t < 0.74
          ? 0.88 + 0.17 * _ease.transform((t - 0.52) / 0.22)
          : 1.05 - 0.05 * _ease.transform((t - 0.74) / 0.26);
      return Opacity(
        opacity: min(t * 4, 1),
        child: Transform(
          alignment: Alignment.center,
          transform:
              Matrix4.translationValues(2.2 * size * away, -3 * size * away, 0)
                ..multiply(
                  Matrix4.rotationZ(16 * _degree * away)
                    ..scaleByDouble(scale, scale, 1, 1),
                ),
          child: child,
        ),
      );
    },
  );
}

/// Trembles for as long as the drums roll.
class Tremble extends StatelessWidget {
  const Tremble({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Once(
    length: 1360,
    child: child,
    builder: (context, t, child) {
      final swing = sin(t * 8 * 2 * pi);
      return Transform.translate(
        offset: Offset(0, swing),
        child: Transform.rotate(angle: 2.2 * _degree * swing, child: child),
      );
    },
  );
}

/// My own note as I guess it: a question mark that trembles as long as the
/// drums last, and then the character.
class OwnNote extends StatelessWidget {
  const OwnNote({
    super.key,
    required this.seat,
    required this.size,
    required this.text,
    this.emoji,
    this.lines = 3,
    this.strip = false,
  });

  final int seat;
  final double size;
  final String text;
  final String? emoji;
  final int lines;
  final bool strip;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      Once(
        length: drumroll,
        child: Tremble(
          child: Note.unknown(seat: seat, size: size, strip: strip),
        ),
        builder: (context, t, child) =>
            Visibility.maintain(visible: t < 1, child: child!),
      ),
      Slap(
        size: size,
        delay: drumroll,
        child: Note(
          seat: seat,
          size: size,
          text: text,
          emoji: emoji,
          lines: lines,
          strip: strip,
        ),
      ),
    ],
  );
}

/// The note somebody wears, as I may see it. What does not fit on it comes up
/// under a mouse, a finger or the keyboard: the hint, or why it is folded.
class WornNote extends StatefulWidget {
  const WornNote({
    super.key,
    required this.table,
    required this.view,
    required this.player,
    required this.size,
    this.slap,
    this.lines = 3,
    this.strip = false,
  });

  final GameTable table;
  final WhoAmIView view;
  final Player player;
  final double size;

  /// Comes flying after so many milliseconds.
  final int? slap;
  final int lines;
  final bool strip;

  @override
  State<WornNote> createState() => _WornNoteState();
}

class _WornNoteState extends State<WornNote> {
  final _tooltip = GlobalKey<TooltipState>();

  /// Unfolded on a screen that others see.
  bool _unfolded = false;

  @override
  Widget build(BuildContext context) {
    final WornNote(:table, :view, :player, :size, :slap, :lines, :strip) =
        widget;
    final texts = AppLocalizations.of(context);
    final seat = table.game!.players.indexWhere((p) => p.id == player.id);
    final worn = view.characters[player.id];
    final mine = player.id == table.me?.id;
    // They would read their own note off my screen.
    final guarded = worn != null && table.sharing && !mine && !view.over;
    final shown = worn != null && (!guarded || _unfolded);
    final name = worn == null ? '' : texts.say(worn.name);
    final hint = switch (worn?.hint) {
      null => '',
      final hint => texts.say(hint),
    };
    final more = worn != null
        ? hint
        : mine
        ? texts.gamesWhoNoteMineWhy
        : view.over
        ? ''
        : texts.gamesWhoNoteCovered;

    Widget note;
    if (shown && mine && slap == null && view.justTurnedOver(player.id)) {
      // I have been looking at a question mark here: the character is news.
      note = OwnNote(
        seat: seat,
        size: size,
        text: name,
        lines: lines,
        strip: strip,
      );
    } else if (shown) {
      note = Note(
        seat: seat,
        size: size,
        text: name,
        lines: lines,
        strip: strip,
      );
    } else if (mine) {
      note = Note.unknown(seat: seat, size: size, strip: strip);
    } else {
      note = Note.folded(seat: seat, size: size);
    }
    if (slap != null) note = Slap(size: size, delay: slap, child: note);

    final state = shown
        ? name
        : mine
        ? texts.gamesWhoNoteMine
        : texts.gamesWhoNoteFolded;
    Widget button({
      required VoidCallback onPressed,
      bool? expanded,
      ValueChanged<bool>? onFocus,
      String more = '',
    }) => _NoteButton(
      label: [
        '${texts.gamesWhoNoteOf(table.called(player))}: $state',
        if (more.isNotEmpty) more,
      ].join('. '),
      expanded: expanded,
      radius: size * 0.3,
      onPressed: onPressed,
      onFocus: onFocus,
      child: note,
    );

    if (guarded) {
      // It takes a press to unfold it, not a mouse passing by.
      return TapRegion(
        onTapOutside: (_) {
          if (_unfolded) setState(() => _unfolded = false);
        },
        child: button(
          onPressed: () => setState(() => _unfolded = !_unfolded),
          expanded: _unfolded,
        ),
      );
    }
    final palette = context.palette;
    return Tooltip(
      key: _tooltip,
      excludeFromSemantics: true,
      triggerMode: TooltipTriggerMode.manual,
      ignorePointer: true,
      waitDuration: const Duration(milliseconds: 150),
      constraints: const BoxConstraints(maxWidth: 272),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: palette.sidebar,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      richMessage: TextSpan(
        style: Theme.of(context).textTheme.bodyMedium!
            .copyWith(fontSize: 13, height: 1.4, color: palette.text),
        children: [
          if (worn != null)
            TextSpan(
              text: name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          if (worn != null && more.isNotEmpty) const TextSpan(text: '\n'),
          TextSpan(text: more),
        ],
      ),
      child: button(
        more: more,
        onPressed: () => _tooltip.currentState?.ensureTooltipVisible(),
        onFocus: (on) => on
            ? _tooltip.currentState?.ensureTooltipVisible()
            : Tooltip.dismissAllToolTips(),
      ),
    );
  }
}

/// A note that answers a press, a mouse and the keyboard. A screen reader hears
/// [label] instead of what is on it.
class _NoteButton extends StatefulWidget {
  const _NoteButton({
    required this.label,
    required this.radius,
    required this.onPressed,
    required this.child,
    this.expanded,
    this.onFocus,
  });

  final String label;
  final double radius;
  final VoidCallback onPressed;
  final bool? expanded;
  final ValueChanged<bool>? onFocus;
  final Widget child;

  @override
  State<_NoteButton> createState() => _NoteButtonState();
}

class _NoteButtonState extends State<_NoteButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: widget.expanded,
    label: widget.label,
    onTap: widget.onPressed,
    excludeSemantics: true,
    child: FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (on) => setState(() => _hovered = on),
      onShowFocusHighlight: (on) {
        setState(() => _focused = on);
        widget.onFocus?.call(on);
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onPressed(),
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            border: _focused
                ? Border.all(
                    color: context.palette.accentText,
                    width: 3,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  )
                : null,
          ),
          child: AnimatedScale(
            scale: _hovered ? 1.04 : 1,
            duration: motion(context, const Duration(milliseconds: 160)),
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

/// Somebody's picture with a note over the forehead; the face stays free
/// under it.
class Portrait extends StatelessWidget {
  const Portrait({
    super.key,
    required this.table,
    required this.player,
    required this.face,
    required this.note,
    this.struck,
  });

  final GameTable table;
  final Player player;

  /// How large the picture is.
  final double face;
  final Widget note;

  /// The note is slapped on after so many milliseconds.
  final int? struck;

  @override
  Widget build(BuildContext context) {
    Widget picture = PlayerFace(
      table: table,
      player: player,
      size: face,
      faded: player.gone || player.dropped,
    );
    if (struck case final delay?) {
      picture = Once(
        delay: delay + 200,
        length: 420,
        child: picture,
        builder: (context, t, child) => Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(
            _recoil(t, 1.07, 0.98),
            _recoil(t, 0.9, 1.03),
            1,
          ),
          child: child,
        ),
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        picture,
        Padding(
          padding: EdgeInsets.only(bottom: face * 0.68),
          child: switch (struck) {
            null => note,
            final delay => Stack(
              clipBehavior: Clip.none,
              children: [
                note,
                Positioned(
                  left: -24,
                  right: -24,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Once(
                      delay: delay + 200,
                      length: 380,
                      builder: (context, t, _) =>
                          CustomPaint(painter: _Burst(t, context.palette.text)),
                    ),
                  ),
                ),
              ],
            ),
          },
        ),
      ],
    );
  }

  static double _recoil(double t, double first, double second) => t < 0.25
      ? 1 + (first - 1) * t / 0.25
      : t < 0.6
      ? first + (second - first) * (t - 0.25) / 0.35
      : second + (1 - second) * (t - 0.6) / 0.4;
}

class _Burst extends CustomPainter {
  const _Burst(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1) return;
    final out = Curves.easeOut.transform(t);
    final scale = 0.85 + 0.27 * out;
    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.9 * (1 - out));
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale);
    final (x, y) = (size.width / 2, size.height / 2);
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawLine(
          Offset(side * (x - 13), -y * 0.35),
          Offset(side * (x - 2), -y * 0.7),
          line,
        )
        ..drawLine(
          Offset(side * (x - 11), y * 0.35),
          Offset(side * x, y * 0.45),
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}
