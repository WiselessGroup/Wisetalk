// Shortcuts while Wisetalk's window is in front (ADR-0027): the bindings
// from Settings, acting on the call through Flutter's Shortcuts and
// Actions. Global ones, working from any window, come with WLK-30.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/preferences.dart';
import '../data/shortcuts.dart';
import '../data/voice.dart';

/// Asks for [action] on the call.
class CallActionIntent extends Intent {
  const CallActionIntent(this.action);

  final CallAction action;
}

/// Fires on [combo]'s physical key held with exactly its modifiers, so
/// Ctrl+Shift+M doesn't also fire on Ctrl+Alt+Shift+M, and a Russian
/// layout doesn't move it.
class KeyComboActivator extends ShortcutActivator {
  const KeyComboActivator(this.combo);

  final KeyCombo combo;

  /// Physical keys aren't triggers: every key press is checked.
  @override
  Iterable<LogicalKeyboardKey>? get triggers => null;

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) =>
      event is KeyDownEvent &&
      event.physicalKey == combo.key &&
      combo.heldIn(state);

  @override
  String debugDescribeKeys() => combo.label;

  @override
  bool operator ==(Object other) =>
      other is KeyComboActivator && other.combo == combo;

  @override
  int get hashCode => combo.hashCode;
}

/// Puts the call's shortcuts over [child]. Its subtree holds the focus
/// from the start, so the keys work before anything is clicked.
class CallShortcuts extends StatefulWidget {
  const CallShortcuts({
    super.key,
    required this.voice,
    required this.preferences,
    required this.child,
  });

  final Voice voice;
  final Preferences preferences;
  final Widget child;

  @override
  State<CallShortcuts> createState() => _CallShortcutsState();
}

class _CallShortcutsState extends State<CallShortcuts> {
  /// The talk key while it is down.
  KeyCombo? _held;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (!hasShortcuts) return;
    // Under the shortcuts themselves nobody hears of a key going up while a
    // dialog has the focus.
    HardwareKeyboard.instance.addHandler(_talkKey);
    // Another window took the keyboard: the key goes up out of our sight.
    _lifecycle = AppLifecycleListener(onInactive: () => _letGo(atOnce: true));
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_talkKey);
    _lifecycle?.dispose();
    if (_held != null) {
      // Not while the widgets that listen to the call are being taken down.
      final voice = widget.voice;
      scheduleMicrotask(() => voice.talk(false, atOnce: true));
    }
    super.dispose();
  }

  bool _talkKey(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (_held case final held?) {
      // Any key may tell of it: macOS says nothing of a key let go while
      // Command is down.
      if (!held.stillHeldIn(keyboard)) _letGo();
      return event.physicalKey == held.key;
    }
    final combo = widget.preferences.shortcut(CallAction.talk);
    if (combo == null ||
        !widget.preferences.pushToTalk ||
        !KeyComboActivator(combo).accepts(event, keyboard)) {
      return false;
    }
    _held = combo;
    widget.voice.talk(true);
    return true;
  }

  void _letGo({bool atOnce = false}) {
    if (_held == null) return;
    _held = null;
    widget.voice.talk(false, atOnce: atOnce);
  }

  @override
  Widget build(BuildContext context) {
    if (!hasShortcuts) return widget.child;
    return Shortcuts(
      shortcuts: {
        for (final action in CallAction.values)
          if (action != CallAction.talk)
            if (widget.preferences.shortcut(action) case final combo?)
              KeyComboActivator(combo): CallActionIntent(action),
      },
      child: Actions(
        actions: {
          CallActionIntent: CallbackAction<CallActionIntent>(
            onInvoke: (intent) {
              unawaited(widget.voice.perform(intent.action));
              return null;
            },
          ),
        },
        child: Focus(autofocus: true, child: widget.child),
      ),
    );
  }
}
