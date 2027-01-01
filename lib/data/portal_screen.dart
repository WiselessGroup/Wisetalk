// A screen or window picked in the system's own dialog on Wayland (WLK-4):
// linux/runner/screen_share.cc asks the portal and puts the picture into a
// WebRTC stream.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

enum PortalAnswer {
  shared,
  cancelled,

  /// GStreamer's PipeWire plugin isn't installed: libwebrtc's own capture
  /// still can.
  noPlugin,
  failed,
}

class PortalScreen {
  /// [onEnded] when the share stops from outside: the desktop's own button,
  /// the shared window closing, or (`failed`) a picture that broke off.
  PortalScreen({required this.onEnded});

  static const _channel = MethodChannel('net.wiseless.wisetalk/screen_share');

  final void Function({required bool failed}) onEnded;
  bool _active = false;

  /// Something is shared, or the dialog is open.
  bool get active => _active;

  /// Asks what to share and puts it into [stream] as a video track; with
  /// [shrink] no larger than 1080p.
  Future<PortalAnswer> start(
    rtc.MediaStream stream, {
    required int fps,
    bool shrink = false,
  }) async {
    // The dialog is open already.
    if (_active) return PortalAnswer.cancelled;
    _channel.setMethodCallHandler(_called);
    _active = true;
    final PortalAnswer answer;
    try {
      answer = switch (await _channel.invokeMethod<String>('start', {
        'stream': stream.id,
        'fps': fps,
        'shrink': shrink,
      })) {
        'shared' => PortalAnswer.shared,
        'cancelled' => PortalAnswer.cancelled,
        'no-plugin' => PortalAnswer.noPlugin,
        _ => PortalAnswer.failed,
      };
    } on Exception catch (e) {
      debugPrint('screen share portal: $e');
      _active = false;
      return PortalAnswer.failed;
    }
    if (answer != PortalAnswer.shared) _active = false;
    return answer;
  }

  /// Records what the speakers play into the same stream; whether it does.
  Future<bool> addSound() async =>
      await _channel.invokeMethod<bool>('sound') ?? false;

  /// Ends the share, or closes the dialog still open.
  Future<void> stop() async {
    if (!_active) return;
    _active = false;
    await _channel.invokeMethod<void>('stop');
  }

  Future<void> _called(MethodCall call) async {
    if (call.method != 'ended' || !_active) return;
    _active = false;
    onEnded(failed: call.arguments == true);
  }
}
