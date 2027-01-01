// ignore_for_file: implementation_imports

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/src/proto/livekit_models.pb.dart' as lk_models;
import 'package:livekit_client/src/proto/livekit_rtc.pb.dart' as lk_rtc;
import 'package:livekit_client/src/support/websocket.dart' as lk_ws;
import 'package:wisetalk/data/stereo_audio.dart';

class _Socket extends lk_ws.LiveKitWebSocket {
  final sent = <lk_rtc.SignalRequest>[];

  @override
  void send(List<int> data) => sent.add(lk_rtc.SignalRequest.fromBuffer(data));
}

/// Hands out canned descriptions and keeps the remote ones it gets.
class _PeerConnection extends Fake implements rtc.RTCPeerConnection {
  _PeerConnection(this.sdp);

  final String sdp;
  final remote = <rtc.RTCSessionDescription>[];

  @override
  Function(rtc.RTCIceCandidatePair pair)? onSelectedCandidatePairChanged;

  @override
  Future<rtc.RTCSessionDescription> createOffer([
    Map<String, dynamic>? constraints,
  ]) async => rtc.RTCSessionDescription(sdp, 'offer');

  @override
  Future<rtc.RTCSessionDescription> createAnswer([
    Map<String, dynamic>? constraints,
  ]) async => rtc.RTCSessionDescription(sdp, 'answer');

  @override
  Future<void> setRemoteDescription(
    rtc.RTCSessionDescription description,
  ) async => remote.add(description);

  @override
  Future<void> setLocalDescription(
    rtc.RTCSessionDescription description,
  ) async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> dispose() async {}
}

String section(String mid, String fmtp, {String? track}) => [
  'm=audio 9 UDP/TLS/RTP/SAVPF 111',
  'a=mid:$mid',
  if (track != null) 'a=msid:- $track',
  'a=rtpmap:111 opus/48000/2',
  'a=fmtp:111 $fmtp',
  '',
].join('\r\n');

lk_rtc.SignalRequest addTrack(String id, lk_models.TrackSource source) =>
    lk_rtc.SignalRequest(
      addTrack: lk_rtc.AddTrackRequest(
        cid: id,
        type: lk_models.TrackType.AUDIO,
        source: source,
      ),
    );

void main() {
  test('marks the tracks that are stereo, and only them', () {
    final socket = _Socket();
    final audio = StereoAudio();
    final stereo = StereoSocket(socket, audio);
    final microphone = addTrack('voice', lk_models.TrackSource.MICROPHONE);
    final music = addTrack('music', lk_models.TrackSource.SCREEN_SHARE_AUDIO);

    stereo.send(music.writeToBuffer());
    audio.bitrates['music'] = 192000;
    stereo.send(music.writeToBuffer());
    stereo.send(microphone.writeToBuffer());
    stereo.send(
      lk_rtc.SignalRequest(leave: lk_rtc.LeaveRequest()).writeToBuffer(),
    );

    expect(socket.sent.map((r) => r.addTrack.audioFeatures.toList()), [
      isEmpty,
      [lk_models.AudioTrackFeature.TF_STEREO],
      isEmpty,
      isEmpty,
    ]);
    expect(socket.sent.last.hasLeave(), isTrue);
  });

  test('the change of the candidate pair is heard', () {
    final inner = _PeerConnection('');
    void heard(rtc.RTCIceCandidatePair pair) {}
    final pc = StereoPeerConnection(inner, StereoAudio())
      ..onSelectedCandidatePairChanged = heard;

    expect(inner.onSelectedCandidatePairChanged, heard);
    expect(pc.onSelectedCandidatePairChanged, heard);
  });

  test('knows the connections that are open', () async {
    final audio = StereoAudio();
    final first = StereoPeerConnection(_PeerConnection(''), audio);
    final second = StereoPeerConnection(_PeerConnection(''), audio);
    expect(audio.connections, [first, second]);
    await first.close();
    await first.dispose();
    expect(audio.connections, [second]);
  });

  test('tells of what it publishes, not of what it subscribes to', () async {
    var told = 0;
    final audio = StereoAudio()..onNegotiated = () => told++;
    final pc = StereoPeerConnection(_PeerConnection(''), audio);

    await pc.setRemoteDescription(rtc.RTCSessionDescription('', 'offer'));
    await pc.setLocalDescription(rtc.RTCSessionDescription('', 'answer'));
    expect(told, 0);
    await pc.setLocalDescription(rtc.RTCSessionDescription('', 'offer'));
    await pc.setRemoteDescription(rtc.RTCSessionDescription('', 'answer'));
    expect(told, 2);
  });

  test('each track goes out in stereo or mono by itself', () async {
    final audio = StereoAudio();
    final inner = _PeerConnection(
      section('0', 'minptime=10', track: 'voice') +
          section('1', 'minptime=10', track: 'music'),
    );
    final pc = StereoPeerConnection(inner, audio);

    expect((await pc.createOffer()).sdp, inner.sdp);
    audio.bitrates['music'] = 192000;
    final offer = await pc.createOffer();
    expect(offer.type, 'offer');
    expect(
      offer.sdp,
      section('0', 'minptime=10', track: 'voice') +
          section('1', 'minptime=10;stereo=1;sprop-stereo=1', track: 'music'),
    );

    const answer = 'minptime=10;stereo=1;maxaveragebitrate=510000';
    await pc.setRemoteDescription(
      rtc.RTCSessionDescription(
        section('0', 'minptime=10') + section('1', answer),
        'answer',
      ),
    );
    expect(
      inner.remote.single.sdp,
      section('0', 'minptime=10') +
          section('1', 'minptime=10;stereo=1;maxaveragebitrate=192000'),
    );

    audio.bitrates['voice'] = 128000;
    await pc.createOffer();
    await pc.setRemoteDescription(
      rtc.RTCSessionDescription(
        section('0', answer) + section('1', answer),
        'answer',
      ),
    );
    expect(
      inner.remote.last.sdp,
      section('0', 'minptime=10;stereo=1;maxaveragebitrate=128000') +
          section('1', 'minptime=10;stereo=1;maxaveragebitrate=192000'),
    );
  });

  test('subscribes in stereo to what the server sends in stereo', () async {
    final audio = StereoAudio();
    final inner = _PeerConnection(
      section('0', 'minptime=10') + section('1', 'minptime=10'),
    );
    final pc = StereoPeerConnection(inner, audio);

    expect((await pc.createAnswer()).sdp, inner.sdp);
    await pc.setRemoteDescription(
      rtc.RTCSessionDescription(
        section('0', 'minptime=10') +
            section('1', 'minptime=10;sprop-stereo=1'),
        'offer',
      ),
    );
    final answer = await pc.createAnswer();
    expect(answer.type, 'answer');
    expect(
      answer.sdp,
      section('0', 'minptime=10') + section('1', 'minptime=10;stereo=1'),
    );
  });
}
