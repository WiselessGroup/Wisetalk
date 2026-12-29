import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:wisetalk/data/native_tracks.dart';
import 'package:wisetalk/data/portal_screen.dart';

class _Stream extends Fake implements rtc.MediaStream {
  @override
  String get id => 'stream';

  final added = <(rtc.MediaStreamTrack, bool)>[];

  @override
  Future<void> addTrack(
    rtc.MediaStreamTrack track, {
    bool addToNative = true,
  }) async => added.add((track, addToNative));
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('net.wiseless.wisetalk/screen_share');
  late List<String> calls;
  late List<bool> ended;
  late PortalScreen portal;

  void answer(String outcome) =>
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return call.method == 'start' ? outcome : null;
      });

  Future<void> endOutside({required bool failed}) =>
      messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall('ended', failed)),
        (_) {},
      );

  setUp(() {
    calls = [];
    ended = [];
    portal = PortalScreen(onEnded: ({required failed}) => ended.add(failed));
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('a share ends once, from whichever side', () async {
    answer('shared');
    expect(await portal.start(_Stream(), fps: 5), PortalAnswer.shared);
    await endOutside(failed: false);
    expect(ended, [false]);
    await portal.stop();
    expect(calls, ['start']);

    await portal.start(_Stream(), fps: 5);
    await portal.stop();
    await endOutside(failed: true);
    expect(ended, [false]);
    expect(calls, ['start', 'start', 'stop']);
  });

  test('every way of not sharing', () async {
    for (final (outcome, expected) in [
      ('cancelled', PortalAnswer.cancelled),
      ('no-plugin', PortalAnswer.noPlugin),
      ('unavailable', PortalAnswer.failed),
      ('failed', PortalAnswer.failed),
    ]) {
      answer(outcome);
      expect(await portal.start(_Stream(), fps: 30), expected);
      await portal.stop();
    }
    expect(calls, everyElement('start'));
  });

  test('a runner without the channel', () async {
    expect(await portal.start(_Stream(), fps: 30), PortalAnswer.failed);
  });

  test("the runner's tracks reach the Dart stream", () async {
    const webrtc = MethodChannel('FlutterWebRTC.Method');
    final asked = <MethodCall>[];
    messenger.setMockMethodCallHandler(webrtc, (call) async {
      asked.add(call);
      if (call.method != 'mediaStreamGetTracks') return null;
      return {
        'audioTracks': [
          {'id': 'sound', 'kind': 'audio', 'enabled': true},
        ],
        'videoTracks': [
          {'id': 'picture', 'kind': 'video', 'enabled': true},
        ],
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(webrtc, null));

    final stream = _Stream();
    await addNativeTracks(stream);
    expect(
      [for (final (track, native) in stream.added) (track.id, native)],
      [('sound', false), ('picture', false)],
    );
    await stream.added.last.$1.stop();
    expect(asked.last.method, 'trackDispose');
    expect(asked.last.arguments, {'trackId': 'picture'});
  });
}
