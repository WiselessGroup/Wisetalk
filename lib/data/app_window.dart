// The app's own window: full screen for a video (WLK-63), and on the desktop
// closing it without quitting (WLK-9). There the runners do it
// (linux/runner/my_application.cc, windows/runner/flutter_window.cpp,
// macos/Runner/MainFlutterWindow.swift); on phones the system bars go away
// and a screen share turns sideways.

import 'dart:io';
import 'dart:ui' show AppExitType;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'preferences.dart';

const _window = MethodChannel('net.wiseless.wisetalk/window');

final bool isDesktop =
    Platform.isLinux || Platform.isWindows || Platform.isMacOS;

final bool isWayland =
    Platform.isLinux &&
    (Platform.environment['XDG_SESSION_TYPE'] == 'wayland' ||
        Platform.environment['WAYLAND_DISPLAY'] != null);

/// Whether closing the window hides it ([on]) or quits.
Future<void> setKeepRunning(bool on) async {
  try {
    await _window.invokeMethod<void>('keepRunning', on);
  } on Exception catch (e) {
    debugPrint('closing quits: $e');
  }
}

/// Brings the window forward, hidden or not.
Future<void> showWindow() async {
  try {
    await _window.invokeMethod<void>('present');
  } on Exception catch (e) {
    debugPrint('cannot bring the window forward: $e');
  }
}

/// Quits whatever closing the window does.
Future<void> quitApp(Preferences preferences) async {
  await preferences.save();
  await ServicesBinding.instance.exitApplication(AppExitType.required);
}

/// Makes the window a small one over the others, or puts it back. On Wayland
/// only small: no app there can put itself on top, but the person can, from
/// the window's own menu.
Future<void> setFloating(bool on) async {
  try {
    await _window.invokeMethod<void>('floating', on);
  } on Exception catch (e) {
    debugPrint('small window: $e');
  }
}

/// Goes full screen or back; [landscape] turns a phone sideways meanwhile.
Future<void> setFullScreen(bool on, {bool landscape = false}) async {
  try {
    if (isDesktop) {
      await _window.invokeMethod<void>('fullScreen', on);
    } else {
      await SystemChrome.setEnabledSystemUIMode(
        on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
      );
      await SystemChrome.setPreferredOrientations(
        on && landscape
            ? const [
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : const [],
      );
    }
  } on Exception catch (e) {
    // An older runner, say: the video still fills the window.
    debugPrint('full screen: $e');
  }
}
