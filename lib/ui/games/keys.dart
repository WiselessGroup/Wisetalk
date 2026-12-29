// What is pressed on the table: anything that lies there, and the big paper
// keys of a vote or an answer.

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../data/games.dart';
import '../../theme.dart';
import 'look.dart';

/// A thing on the table that can be pressed: [child] comes up a little under
/// the pointer and goes down under the finger.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onPressed,
    required this.child,
    this.chosen,
    this.radius = 10,
    this.lift = 4,
  });

  final VoidCallback? onPressed;
  final Widget child;

  /// For one of several to choose from.
  final bool? chosen;

  /// Of the ring around it when the keyboard is on it.
  final double radius;

  /// How far up it comes.
  final double lift;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.onPressed;
    final up = widget.onPressed == null
        ? 0.0
        : _pressed
        ? 2.0
        : _hovered || _focused
        ? -widget.lift
        : 0.0;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        selected: widget.chosen,
        child: FocusableActionDetector(
          enabled: onPressed != null,
          mouseCursor: onPressed == null
              ? MouseCursor.defer
              : SystemMouseCursors.click,
          onShowHoverHighlight: (on) => setState(() => _hovered = on),
          onShowFocusHighlight: (on) => setState(() => _focused = on),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => onPressed?.call(),
            ),
          },
          child: GestureDetector(
            onTap: onPressed,
            onTapDown: onPressed == null
                ? null
                : (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            child: AnimatedContainer(
              duration: motion(context, const Duration(milliseconds: 140)),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, up, 0),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                border: Border.all(
                  width: 3,
                  strokeAlign: BorderSide.strokeAlignOutside,
                  color: _focused
                      ? context.palette.accentText
                      : Colors.transparent,
                ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The keys to answer or to vote with, side by side: a check is yes, a cross
/// is no. The answer may be changed for as long as they are there.
class AnswerKeys extends StatelessWidget {
  const AnswerKeys({
    super.key,
    required this.label,
    required this.keys,
    required this.chosen,
    required this.onPicked,
  });

  final String label;
  final Map<Answer, String> keys;
  final Answer? chosen;
  final ValueChanged<Answer> onPicked;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    explicitChildNodes: true,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final MapEntry(key: answer, value: text) in keys.entries)
            Expanded(
              child: Pressable(
                chosen: chosen == answer,
                radius: 11,
                lift: 2,
                onPressed: () => onPicked(answer),
                child: _Key(
                  answer: answer,
                  text: text,
                  chosen: chosen == null ? null : chosen == answer,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key({required this.answer, required this.text, required this.chosen});

  final Answer answer;
  final String text;

  /// `null` before I picked any.
  final bool? chosen;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final (icon, color) = switch (answer) {
      Answer.yes => (WiselessIcons.check, const Color(0xFF2F7A3F)),
      Answer.no => (WiselessIcons.x, const Color(0xFFB02A45)),
      Answer.unsure => (WiselessIcons.minus, const Color(0xFF5B5F7D)),
    };
    final down = chosen == true;
    // A phone on its side has the icon beside the word.
    final low = MediaQuery.sizeOf(context).height < 430;
    final parts = [
      WiselessIcon(
        icon,
        size: low ? 18 : 26,
        strokeWidth: 2.75,
        color: down ? Colors.white : color,
      ),
      Flexible(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: down ? Colors.white : GameLook.ink,
          ),
        ),
      ),
    ];
    return AnimatedContainer(
      duration: motion(context, const Duration(milliseconds: 160)),
      // Pressed in once it is mine.
      margin: EdgeInsets.only(top: down ? 3 : 0, bottom: down ? 1 : 4),
      constraints: BoxConstraints(minHeight: low ? 44 : 68),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: switch (chosen) {
          true => color,
          false => Color.lerp(look.paper, look.woodDark, 0.28),
          null => look.paper,
        },
        borderRadius: BorderRadius.circular(11),
        boxShadow: [
          BoxShadow(
            color: look.shadow,
            blurRadius: down ? 5 : 14,
            offset: Offset(0, down ? 3 : 9),
          ),
          BoxShadow(color: look.cardEdge, offset: Offset(0, down ? 1.5 : 4)),
        ],
      ),
      child: low
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: parts,
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2,
              children: parts,
            ),
    );
  }
}
