// ignore_for_file: implementation_imports

import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:livekit_client/src/utils.dart' as lk_utils;
import 'package:wisetalk/data/voice.dart';

/// The top layer livekit_client would hand the encoder for a share.
({int? bitrate, int? framerate}) _top(lk.VideoPublishOptions options) {
  // The one place the encoder's limits are worked out (pinned 2.13.1).
  // ignore: invalid_use_of_internal_member
  final encodings = lk_utils.Utils.computeVideoEncodings(
    isScreenShare: true,
    dimensions: lk.VideoDimensionsPresets.h1080_169,
    options: options,
  )!;
  final top = encodings.reduce(
    (a, b) => (a.maxBitrate ?? 0) >= (b.maxBitrate ?? 0) ? a : b,
  );
  return (bitrate: top.maxBitrate, framerate: top.maxFramerate);
}

void main() {
  const defaults = lk.VideoPublishOptions();

  test('without the choice livekit_client caps a share at 15 frames', () {
    expect(_top(defaults), (bitrate: 2500 * 1000, framerate: 15));
  });

  test('the choice of quality reaches the encoder', () {
    expect(_top(ScreenQuality.motion.publish(defaults)), (
      bitrate: 5000 * 1000,
      framerate: 30,
    ));
    expect(_top(ScreenQuality.text.publish(defaults)), (
      bitrate: 1500 * 1000,
      framerate: 5,
    ));
  });

  test('motion keeps its frames, text its pixels', () {
    expect(
      ScreenQuality.motion.publish(defaults).degradationPreference,
      lk.DegradationPreference.maintainFramerate,
    );
    expect(
      ScreenQuality.text.publish(defaults).degradationPreference,
      lk.DegradationPreference.maintainResolution,
    );
  });
}
