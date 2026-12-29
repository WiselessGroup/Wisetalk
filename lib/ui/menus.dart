// The app's own menus: how they are asked for, and how they look. The same
// ways in everywhere: the right button, a long press of a finger, and the
// menu key or Shift+F10 on what has the focus.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';

/// Shows [items] at [at] and does what the person picks.
Future<void> showActions(
  BuildContext context,
  Offset at,
  List<PopupMenuEntry<VoidCallback>> items,
) async {
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
  final action = await showMenu<VoidCallback>(
    context: context,
    position: RelativeRect.fromRect(
      at & const Size(1, 1),
      Offset.zero & overlay.size,
    ),
    items: items,
  );
  action?.call();
}

PopupMenuEntry<VoidCallback> menuAction(
  BuildContext context,
  String label,
  VoidCallback action, {
  bool danger = false,
}) => PopupMenuItem(
  value: action,
  child: Text(
    label,
    style: danger ? TextStyle(color: context.palette.error) : null,
  ),
);

/// What the menu under it is of.
class MenuHeader extends PopupMenuEntry<VoidCallback> {
  const MenuHeader({super.key, required this.title, this.detail});

  final String title;
  final String? detail;

  @override
  double get height => detail == null ? 36 : 48;

  @override
  bool represents(VoidCallback? value) => false;

  @override
  State<MenuHeader> createState() => _MenuHeaderState();
}

class _MenuHeaderState extends State<MenuHeader> {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: FontWeight.w700, color: palette.text),
          ),
          if (widget.detail case final detail?)
            Text(detail, style: TextStyle(fontSize: 12, color: palette.muted)),
        ],
      ),
    );
  }
}

/// How loud something is for me, from 0 to [max].
class VolumeEntry extends PopupMenuEntry<VoidCallback> {
  const VolumeEntry({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = 1,
  });

  final double value;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  double get height => 64;

  @override
  bool represents(VoidCallback? value) => false;

  @override
  State<VolumeEntry> createState() => _VolumeEntryState();
}

class _VolumeEntryState extends State<VolumeEntry> {
  late double _volume = widget.value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context).personVolume((_volume * 100).round()),
            style: TextStyle(fontSize: 13, color: context.palette.muted),
          ),
          Slider(
            value: _volume,
            max: widget.max,
            divisions: (widget.max * 20).round(),
            onChanged: (value) {
              setState(() => _volume = value);
              widget.onChanged(value);
            },
          ),
        ],
      ),
    ),
  );
}

/// One of several choices in a menu, or a switch in it.
class TickedItem<T> extends PopupMenuItem<T> {
  TickedItem({
    super.key,
    required super.value,
    required bool ticked,
    required Widget child,
  }) : super(
         child: Semantics(
           checked: ticked,
           child: Row(
             spacing: 12,
             children: [
               SizedBox(
                 width: 18,
                 child: ticked
                     ? const WiselessIcon(WiselessIcons.check, size: 18)
                     : null,
               ),
               Flexible(child: child),
             ],
           ),
         ),
       );
}

/// What has a menu of its own.
class MenuArea extends StatefulWidget {
  const MenuArea({
    super.key,
    required this.onMenu,
    required this.child,
    this.leaves,
    this.focusable = false,
  });

  final void Function(Offset at) onMenu;
  final Widget child;

  /// Hears of every press; true leaves the right button to what is inside,
  /// such as selected text.
  final bool Function(PointerDownEvent press)? leaves;

  /// Takes the focus itself, where nothing inside does.
  final bool focusable;

  @override
  State<MenuArea> createState() => _MenuAreaState();
}

class _MenuAreaState extends State<MenuArea> {
  /// Shorter than the half second after which text selects a word.
  static const _longPress = Duration(milliseconds: 400);

  /// Where the right button went down.
  Offset? _pressed;
  bool _focused = false;

  void _down(PointerDownEvent press) {
    final left = widget.leaves?.call(press) ?? false;
    _pressed = press.buttons == kSecondaryButton && !left
        ? press.position
        : null;
  }

  void _up(PointerUpEvent release) {
    final pressed = _pressed;
    _pressed = null;
    if (pressed != null &&
        (release.position - pressed).distance <= kTouchSlop) {
      widget.onMenu(release.position);
    }
  }

  /// Asked for without pointing: under the whole thing.
  void _openBelow() {
    final box = context.findRenderObject()! as RenderBox;
    widget.onMenu(box.localToGlobal(box.size.bottomLeft(Offset.zero)));
  }

  void _held(LongPressStartDetails press) {
    // A screen reader's long press names no place.
    if (press.globalPosition == Offset.zero) return _openBelow();
    Feedback.forLongPress(context);
    widget.onMenu(press.globalPosition);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final asked =
        event.logicalKey == LogicalKeyboardKey.contextMenu ||
        (event.logicalKey == LogicalKeyboardKey.f10 &&
            HardwareKeyboard.instance.isShiftPressed);
    if (event is! KeyDownEvent || !asked) return KeyEventResult.ignored;
    _openBelow();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: widget.focusable,
    skipTraversal: !widget.focusable,
    onKeyEvent: _key,
    onFocusChange: widget.focusable
        ? (focused) => setState(() => _focused = focused)
        : null,
    child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _down,
      onPointerUp: _up,
      child: RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        gestures: {
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(
                  debugOwner: this,
                  duration: _longPress,
                  supportedDevices: const {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.stylus,
                  },
                ),
                (recognizer) => recognizer.onLongPressStart = _held,
              ),
        },
        child: widget.focusable
            ? DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: _focused
                      ? Border.all(color: context.palette.accent, width: 2)
                      : null,
                ),
                child: widget.child,
              )
            : widget.child,
      ),
    ),
  );
}
