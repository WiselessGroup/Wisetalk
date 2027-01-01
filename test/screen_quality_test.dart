// ignore_for_file: implementation_imports

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:livekit_client/src/utils.dart' as lk_utils;
import 'package:wisetalk/data/link_stats.dart';
import 'package:wisetalk/data/voice.dart';

/// The top layer livekit_client would hand the encoder for a share.
({int? bitrate, int? framerate}) _top(lk.VideoPublishOptions options) {
  // The one place the encoder's limits are worked out (pinned 2.16.0).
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

  test('motion goes out in 1080p at most, in every layer', () {
    List<double?> scales(int width, int height) {
      final layers = [
        rtc.RTCRtpEncoding(rid: 'q', scaleResolutionDownBy: 3),
        rtc.RTCRtpEncoding(rid: 'f'),
      ];
      const published = [3.0, 1.0];
      final changed = holdTo1080p(
        layers,
        published,
        width: width,
        height: height,
      );
      expect(changed, layers.last.scaleResolutionDownBy != 1);
      // Once is enough.
      expect(
        holdTo1080p(layers, published, width: width, height: height),
        isFalse,
      );
      // A smaller window takes it back.
      holdTo1080p(layers, published, width: 800, height: 600);
      expect(layers.last.scaleResolutionDownBy, 1);
      holdTo1080p(layers, published, width: width, height: height);
      return [for (final l in layers) l.scaleResolutionDownBy];
    }

    expect(scales(1920, 1080), [3, 1]);
    expect(scales(3840, 2160), [6, 2]);
    expect(scales(1440, 2560), [4, closeTo(1.333, 0.001)]);
    expect(scales(1920, 1200), [closeTo(3.333, 0.001), closeTo(1.111, 0.001)]);
  });

  test('the size of a screen is read from its frames', () {
    rtc.StatsReport source(String track, [int? width, int? height]) =>
        rtc.StatsReport('S$track', 'media-source', 0, {
          'trackIdentifier': track,
          'width': ?width,
          'height': ?height,
        });
    final reports = [source('camera', 1280, 720), source('screen', 2560, 1440)];
    expect(sourceSize(reports, 'screen'), (width: 2560, height: 1440));
    expect(sourceSize([source('screen')], 'screen'), isNull);
  });
}
