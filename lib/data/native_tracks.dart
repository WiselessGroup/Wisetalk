// Tracks that our own native code puts into a WebRTC stream: a picture from
// Wayland's portal, the sound of a program.

import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

/// Tells the Dart side of [stream] of the tracks put into it natively.
Future<void> addNativeTracks(rtc.MediaStream stream) async {
  final native = await rtc.WebRTC.invokeMethod<Map<Object?, Object?>, void>(
    'mediaStreamGetTracks',
    {'streamId': stream.id},
  );
  for (final kind in const ['audioTracks', 'videoTracks']) {
    for (final track in native![kind]! as List<Object?>) {
      await stream.addTrack(
        _NativeTrack(track! as Map<Object?, Object?>),
        addToNative: false,
      );
    }
  }
}

/// flutter_webrtc has no public class for a track it didn't capture itself.
class _NativeTrack extends rtc.MediaStreamTrack {
  _NativeTrack(Map<Object?, Object?> track)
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
