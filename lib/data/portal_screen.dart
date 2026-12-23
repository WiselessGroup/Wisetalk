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

  /// Asks what to share and puts it into [stream] as a video track.
  Future<PortalAnswer> start(rtc.MediaStream stream, {required int fps}) async {
    // The dialog is open already.
    if (_active) return PortalAnswer.cancelled;
    _channel.setMethodCallHandler(_called);
    _active = true;
    final PortalAnswer answer;
    try {
      answer = switch (await _channel.invokeMethod<String>('start', {
        'stream': stream.id,
        'fps': fps,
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

  /// Tells the Dart side of [stream] of the tracks the runner put into it.
  Future<void> addTracks(rtc.MediaStream stream) async {
    final native = await rtc.WebRTC.invokeMethod<Map<Object?, Object?>, void>(
      'mediaStreamGetTracks',
      {'streamId': stream.id},
    );
    for (final kind in const ['audioTracks', 'videoTracks']) {
      for (final track in native![kind]! as List<Object?>) {
        await stream.addTrack(
          _PortalTrack(track! as Map<Object?, Object?>),
          addToNative: false,
        );
      }
    }
  }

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

/// flutter_webrtc has no public class for a track it didn't capture itself.
class _PortalTrack extends rtc.MediaStreamTrack {
  _PortalTrack(Map<Object?, Object?> track)
    : id = track['id']! as String,
      kind = track['kind']! as String,
      _enabled = track['enabled']! as bool;

  @override
  final String id;
  @override
  final String kind;
  bool _enabled;

  @override
  String get label => id;

  @override
  bool get enabled => _enabled;

  @override
  set enabled(bool on) {
    _enabled = on;
    unawaited(
      rtc.WebRTC.invokeMethod<void, void>('mediaStreamTrackSetEnable', {
        'trackId': id,
        'enabled': on,
        'peerConnectionId': 'local',
      }),
    );
  }

  @override
  bool get muted => !_enabled;

  @override
  Map<String, dynamic> getSettings() => const {};

  @override
  Future<void> stop() =>
      rtc.WebRTC.invokeMethod<void, void>('trackDispose', {'trackId': id});

  @override
  Future<void> dispose() => stop();
}
