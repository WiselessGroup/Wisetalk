// The microphone test in Settings, outside a call: how loud it is now, and
// a few seconds recorded to play back. libwebrtc gives the microphone's
// sound only once a connection sends it, on desktops at least, so the test
// is a call from this device to itself, with no server in between: nothing
// leaves the device.

import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/livekit_client.dart' as lk;

import 'sounds.dart';
import 'voice.dart';

/// How loud 16-bit little-endian [pcm] is, from 0 at -60 dB and below to 1
/// at full scale.
double loudness(Uint8List pcm) {
  final samples = ByteData.sublistView(pcm);
  final count = pcm.length ~/ 2;
  var sum = 0.0;
  for (var i = 0; i < count; i++) {
    final sample = samples.getInt16(i * 2, Endian.little) / 32768;
    sum += sample * sample;
  }
  if (sum == 0) return 0;
  final decibels = 10 * log(sum / count) / ln10;
  return (1 + decibels / 60).clamp(0.0, 1.0);
}

class MicrophoneTest {
  static const _length = Duration(seconds: 5);

  final level = ValueNotifier<double>(0);

  final _heard = Completer<void>();
  Future<void> _opened = Future.value();
  bool _stopped = false;
  Voice? _voice;
  lk.LocalAudioTrack? _microphone;
  rtc.RTCPeerConnection? _from;
  rtc.RTCPeerConnection? _to;
  Future<void> Function()? _unlisten;
  BytesBuilder? _recording;
  Completer<Uint8List>? _recorded;

  /// Opens the microphone as [voice] would for a call, and completes once
  /// it is heard.
  Future<void> start(Voice voice) async {
    _voice = voice..microphoneTests.add(this);
    final opening = _open(voice);
    _opened = opening.catchError((Object _) {});
    await opening;
    if (_stopped) return;
    await _heard.future.timeout(const Duration(seconds: 10));
  }

  Future<void> _open(Voice voice) async {
    await voice.prepareMicrophone();
    final microphone = _microphone = await lk.LocalAudioTrack.create(
      voice.audioCapture(),
    );
    if (_stopped) return;
    final from = _from = await rtc.createPeerConnection({});
    final to = _to = await rtc.createPeerConnection({});
    from.onIceCandidate = (candidate) => _pass(candidate, to);
    to.onIceCandidate = (candidate) => _pass(candidate, from);
    final received = Completer<rtc.RTCTrackEvent>();
    to.onTrack = (event) {
      if (!received.isCompleted) received.complete(event);
    };

    final track = microphone.mediaStreamTrack;
    await from.addTrack(track, microphone.mediaStream);
    final offer = await from.createOffer();
    // The plugins look a track up by its id, and both ends would share one.
    await to.setRemoteDescription(
      rtc.RTCSessionDescription(
        offer.sdp!.replaceAll(track.id!, '${track.id}-back'),
        offer.type,
      ),
    );
    // Each side knows the other before its candidates come.
    await from.setLocalDescription(offer);
    final answer = await to.createAnswer();
    await from.setRemoteDescription(answer);
    await to.setLocalDescription(answer);

    final event = await received.future.timeout(const Duration(seconds: 5));
    // Measured, not heard: it would howl.
    await rtc.Helper.setVolume(0, event.track);
    _unlisten =
        lk.RemoteAudioTrack(
          lk.TrackSource.microphone,
          event.streams.first,
          event.track,
        ).addAudioRenderer(
          options: const lk.AudioRendererOptions(sampleRate: Sounds.rate),
          onFrame: (frame) => _hear(frame.data),
        );
  }

  void _pass(rtc.RTCIceCandidate candidate, rtc.RTCPeerConnection to) =>
      unawaited(
        to
            .addCandidate(candidate)
            .catchError((Object e) => debugPrint('microphone test: $e')),
      );

  void _hear(Uint8List pcm) {
    if (_stopped) return;
    if (!_heard.isCompleted) _heard.complete();
    level.value = max(loudness(pcm), level.value * 0.96);
    final recording = _recording;
    if (recording == null) return;
    recording.add(pcm);
    if (recording.length >= Sounds.rate * 2 * _length.inSeconds) {
      _recording = null;
      _recorded?.complete(recording.takeBytes());
    }
  }

  /// The next five seconds, as [Sounds.playRecording] takes them.
  Future<Uint8List> record() {
    final recorded = _recorded = Completer<Uint8List>();
    _recording = BytesBuilder();
    // An unplugged microphone sends nothing more.
    return recorded.future.timeout(_length * 2);
  }

  Future<void> stop() async {
    _stopped = true;
    _recording = null;
    if (!_heard.isCompleted) _heard.complete();
    await _opened;
    try {
      await _unlisten?.call();
      await _from?.dispose();
      await _to?.dispose();
    } catch (e) {
      debugPrint('microphone test: $e');
    } finally {
      _voice?.microphoneTests.remove(this);
      await _microphone?.stop();
      await _voice?.rest();
    }
  }
}
