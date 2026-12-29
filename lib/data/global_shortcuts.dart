// Shortcuts that work while another app is in front (WLK-30, ADR-0027):
// the same bindings as in the window, registered through the Rust bridge
// only while in a call, so Ctrl+Shift+A stays the browser's the rest of the
// time. Wayland gives apps no such thing; there the desktop holds the keys,
// once the person set them up in Settings (portal_shortcuts.dart).

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../src/rust/api/hotkeys.dart';
import 'portal_shortcuts.dart';
import 'preferences.dart';
import 'shortcuts.dart';
import 'voice.dart';

/// Whether shortcuts work outside the window here; read once.
final bool globalShortcutsAvailable = hasShortcuts && _available();

bool _available() {
  try {
    return globalHotkeysAvailable();
  } catch (e) {
    debugPrint('cannot ask about global shortcuts: $e');
    return false;
  }
}

/// What to register: every bound action while in a call, nothing otherwise.
@visibleForTesting
List<GlobalHotkey> wantedHotkeys({
  required bool inCall,
  required Preferences preferences,
}) => [
  if (inCall)
    for (final action in preferences.callActions)
      if (preferences.shortcut(action) case final combo?)
        GlobalHotkey(action: action.name, combo: combo.toString()),
];

class GlobalShortcuts {
  GlobalShortcuts(this.voice, this.preferences) {
    if (portalShortcuts case final portal?) {
      _portalEvents = portal.presses.listen(voice.shortcut);
      voice.addListener(_followCall);
      return;
    }
    if (!globalShortcutsAvailable) return;
    _events = watchGlobalHotkeys().listen(_pressed);
    voice.addListener(_update);
    preferences.addListener(_update);
  }

  final Voice voice;
  final Preferences preferences;

  StreamSubscription<GlobalHotkeyPress>? _events;
  List<GlobalHotkey> _registered = const [];
  StreamSubscription<ShortcutPress>? _portalEvents;
  bool _held = false;

  void _followCall() {
    final inCall = voice.state == VoiceState.connected;
    if (inCall == _held) return;
    _held = inCall;
    unawaited(
      inCall
          ? portalShortcuts!.hold(this, preferences)
          : portalShortcuts!.release(this),
    );
  }

  void _update() {
    final wanted = wantedHotkeys(
      inCall: voice.state == VoiceState.connected,
      preferences: preferences,
    );
    if (listEquals(wanted, _registered)) return;
    _registered = wanted;
    unawaited(_register(wanted));
  }

  Future<void> _register(List<GlobalHotkey> hotkeys) async {
    try {
      // Keys another app holds still work in the window.
      final failed = await setGlobalHotkeys(hotkeys: hotkeys);
      if (failed.isNotEmpty) debugPrint('taken by another app: $failed');
    } catch (e) {
      debugPrint('cannot register global shortcuts: $e');
    }
  }

  void _pressed(GlobalHotkeyPress press) {
    final action = CallAction.values.asNameMap()[press.action];
    if (action != null) voice.shortcut((action: action, down: press.down));
  }

  void dispose() {
    if (portalShortcuts case final portal?) {
      voice.removeListener(_followCall);
      unawaited(_portalEvents?.cancel());
      if (_held) unawaited(portal.release(this));
      return;
    }
    if (!globalShortcutsAvailable) return;
    voice.removeListener(_update);
    preferences.removeListener(_update);
    unawaited(_events?.cancel());
    if (_registered.isNotEmpty) unawaited(_register(const []));
  }
}
