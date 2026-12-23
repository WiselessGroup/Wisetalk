// The app's own window: full screen for a video (WLK-63), and on the desktop
// closing it without quitting (WLK-9). There the runners do it
// (linux/runner/my_application.cc, windows/runner/flutter_window.cpp,
// macos/Runner/MainFlutterWindow.swift); on phones the system bars go away
// and a screen share turns sideways.

import 'dart:io';
import 'dart:ui' show AppExitType;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _window = MethodChannel('net.wiseless.wisetalk/window');

final bool isDesktop =
    Platform.isLinux || Platform.isWindows || Platform.isMacOS;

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
Future<void> quitApp() =>
    ServicesBinding.instance.exitApplication(AppExitType.required);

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
