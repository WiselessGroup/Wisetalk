// A playing card that turns over in space, and my own one, which nobody else
// may see.

import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../data/app_window.dart';
import '../../data/game_table.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import 'art.dart';
import 'look.dart';

/// A card of 5 to 7, [width] wide, an owl on its back. What is on the [front]
/// is not there at all while the card lies face down.
class PlayingCard extends StatelessWidget {
  const PlayingCard({
    super.key,
    required this.up,
    required this.front,
    this.awake = false,
    this.width = 152,
  });

  final bool up;
  final Widget front;

  /// The owl on the back opens its eyes.
  final bool awake;
  final double width;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final radius = BorderRadius.circular(width * 0.07);
    Widget face(Widget child, Color color) => DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(color: look.cardEdge, offset: const Offset(0, 2)),
        ],
      ),
      child: ClipRRect(borderRadius: radius, child: child),
    );
    final front = face(
      DefaultTextStyle.merge(
        style: const TextStyle(color: GameLook.ink),
        child: SizedBox.expand(child: this.front),
      ),
      look.paper,
    );
    final back = face(
      RepaintBoundary(
        child: CustomPaint(
          painter: _Back(awake),
          child: const SizedBox.expand(),
        ),
      ),
      const Color(0xFF353A68),
    );
    return SizedBox(
      width: width,
      height: width * 1.4,
      child: TweenAnimationBuilder(
        tween: Tween<double>(end: up ? 1 : 0),
        duration: motion(context, const Duration(milliseconds: 620)),
        curve: const SpringCurve(),
        builder: (context, turn, _) => Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            // The card leaves the table while it turns: its shadow drifts off.
            Transform.translate(
              offset: Offset(2 + 4 * turn, 6 + 10 * turn),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: [BoxShadow(color: look.shadow, blurRadius: 10)],
                ),
              ),
            ),
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..translateByDouble(0, -8 * turn, 0, 1)
                ..rotateY(-pi * turn),
              child: turn < 0.5
                  ? back
                  : Transform.flip(flipX: true, child: front),
            ),
          ],
        ),
      ),
    );
  }
}

class _Back extends CustomPainter {
  const _Back(this.awake);

  final bool awake;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    for (var y = 8.0; y < 140; y += 20) {
      canvas.placed(
        0,
        y,
        () => canvas.stroke(
          'M-6 0 q7 9 14 0 t14 0 t14 0 t14 0 t14 0 t14 0 t14 0 t14 0',
          0xFF404477,
          3,
        ),
      );
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFF9C87D1);
    canvas
      ..drawRRect(
        RRect.fromLTRBR(6, 6, 94, 134, const Radius.circular(5)),
        line,
      )
      ..disc(50, 70, 33, 0xFF2B2F58)
      ..drawCircle(const Offset(50, 70), 33, line);
    paintOwl(canvas, 50, 73, 0.062, eyes: awake ? Eyes.open : Eyes.closed);
  }

  @override
  bool shouldRepaint(_Back old) => old.awake != awake;
}

/// My own card. It lies face down until it is held or tapped, and goes back
/// when the app is out of sight.
class SecretCard extends StatefulWidget {
  const SecretCard({
    super.key,
    required this.table,
    required this.said,
    required this.front,
    this.label,
    this.width = 152,
    this.onTurned,
  });

  final GameTable table;

  /// What a screen reader hears once the person turned it over.
  final String said;
  final Widget front;

  /// "Your card" when not given.
  final String? label;
  final double width;

  /// Told when it is turned, face up or down.
  final ValueChanged<bool>? onTurned;

  @override
  State<SecretCard> createState() => _SecretCardState();
}

class _SecretCardState extends State<SecretCard> {
  /// Held longer than this it closes on release; a tap leaves it open.
  static const _hold = Duration(milliseconds: 300);

  late final AppLifecycleListener _lifecycle;
  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  ({int pointer, Offset at, Duration since, bool was})? _press;

  @override
  void initState() {
    super.initState();
    // Phones show the app among the recent ones as it was last.
    _lifecycle = AppLifecycleListener(
      onHide: _cover,
      onInactive: isDesktop ? null : _cover,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _turn(bool open) {
    if (_open == open) return;
    setState(() => _open = open);
    widget.onTurned?.call(open);
  }

  void _cover() {
    _press = null;
    _turn(false);
  }

  void _down(PointerDownEvent event) {
    if (_press != null || event.buttons != kPrimaryButton) return;
    _press = (
      pointer: event.pointer,
      at: event.position,
      since: event.timeStamp,
      was: _open,
    );
    _turn(true);
  }

  /// The finger scrolls the table instead.
  void _move(PointerMoveEvent event) {
    final press = _press;
    if (press == null || press.pointer != event.pointer) return;
    if (event.kind != PointerDeviceKind.mouse &&
        event.timeStamp - press.since < _hold &&
        (event.position - press.at).distance > kTouchSlop) {
      _press = null;
      _turn(press.was);
    }
  }

  void _up(PointerUpEvent event) {
    final press = _press;
    if (press == null || press.pointer != event.pointer) return;
    _press = null;
    if (press.was || event.timeStamp - press.since > _hold) _turn(false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final sharing = widget.table.sharing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (on) => setState(() => _hovered = on),
          onShowFocusHighlight: (on) => setState(() => _focused = on),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _turn(!_open),
            ),
          },
          child: Semantics(
            button: true,
            expanded: _open,
            label: widget.label ?? texts.gamesCardYours,
            onTap: () => _turn(!_open),
            excludeSemantics: true,
            child: Listener(
              onPointerDown: _down,
              onPointerMove: _move,
              onPointerUp: _up,
              onPointerCancel: (_) => _cover(),
              child: RawGestureDetector(
                excludeFromSemantics: true,
                // Holding the card is not asking for the table's menu.
                gestures: {
                  LongPressGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                        LongPressGestureRecognizer
                      >(
                        () => LongPressGestureRecognizer(duration: _hold),
                        (recognizer) => recognizer.onLongPress = () {},
                      ),
                },
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.width * 0.07),
                    border: _focused
                        ? Border.all(color: palette.accent, width: 3)
                        : null,
                  ),
                  child: PlayingCard(
                    up: _open,
                    awake: _hovered || _focused,
                    width: widget.width,
                    front: widget.front,
                  ),
                ),
              ),
            ),
          ),
        ),
        Semantics(
          liveRegion: true,
          label: _open ? widget.said : '',
          child: const SizedBox(width: 1, height: 14),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: _Hint(
            icon: sharing ? WiselessIcons.monitorUp : WiselessIcons.eyeOff,
            text: sharing
                ? texts.gamesCardSharing
                : _open
                ? texts.gamesCardCover
                : texts.gamesCardPeek,
            warns: sharing,
          ),
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text, required this.warns});

  final WiselessIconData icon;
  final String text;
  final bool warns;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = warns ? const Color(0xFF1E1E2E) : palette.muted;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: warns ? palette.warning : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: warns
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
            : EdgeInsets.zero,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            WiselessIcon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  fontWeight: warns ? FontWeight.w500 : null,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
