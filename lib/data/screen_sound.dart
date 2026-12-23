// The shared screen's sound on Android (ScreenSound.kt, WLK-3) and macOS
// (ScreenSound.swift, WLK-60): what other apps play, mixed into what the
// microphone sends. Wisetalk's own sound, the call's voices with it, stays
// out.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ScreenSound {
  static const _channel = MethodChannel('net.wiseless.wisetalk/screen_sound');

  /// Starts recording for the screen share whose video track is [trackId],
  /// of the screen or window [source] where the app picked it; whether it
  /// runs.
  Future<bool> start(String trackId, {String? source}) async {
    try {
      return await _channel.invokeMethod<bool>('start', {
            'track': trackId,
            'source': source,
          }) ??
          false;
    } on PlatformException catch (e) {
      debugPrint('screen sound: $e');
      return false;
    }
  }

  /// Whether the voice goes out with the sound, or the sound alone.
  Future<void> microphone({required bool on}) =>
      _channel.invokeMethod<void>('microphone', {'on': on});

  Future<void> stop() => _channel.invokeMethod<void>('stop');
}
