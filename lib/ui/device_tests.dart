// Trying the microphone, the output and the camera in Settings before a
// call. Everything stops when the sheet closes or a call begins.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import '../data/mic_check.dart';
import '../data/sounds.dart';
import '../data/voice.dart';
import '../l10n/app_localizations.dart';
import '../src/rust/api/voice.dart';
import '../theme.dart';
import 'settings_sheet.dart';

enum _Step { ready, recording, playing }

class DeviceTests extends StatefulWidget {
  const DeviceTests({
    super.key,
    required this.voice,
    required this.microphone,
    required this.processing,
    required this.speaker,
    required this.camera,
    required this.onAllowed,
  });

  final Voice voice;
  final String? microphone;
  final VoiceProcessing processing;
  final String? speaker;
  final String? camera;

  /// The system let the app use a device, and may tell more about them now.
  final VoidCallback onAllowed;

  @override
  State<DeviceTests> createState() => _DeviceTestsState();
}

class _DeviceTestsState extends State<DeviceTests> {
  bool _testing = false;
  MicrophoneTest? _test;
  bool _heard = false;
  _Step _step = _Step.ready;

  bool _filming = false;
  lk.LocalVideoTrack? _camera;

  /// Which opening of the camera is wanted: older ones close on arrival.
  int _take = 0;

  /// The last microphone and camera let go: the system may refuse a second
  /// opening before that.
  Future<void> _microphoneClosed = Future.value();
  Future<void> _cameraClosed = Future.value();

  String? _problem;

  bool get _inCall => widget.voice.channel != null;

  @override
  void initState() {
    super.initState();
    widget.voice.addListener(_voiceChanged);
  }

  @override
  void didUpdateWidget(DeviceTests old) {
    super.didUpdateWidget(old);
    if (_testing &&
        (widget.microphone != old.microphone ||
            widget.processing != old.processing)) {
      _closeMicrophone();
      unawaited(_openMicrophone());
    }
    if (_filming && widget.camera != old.camera) {
      _closeCamera();
      unawaited(_openCamera());
    }
  }

  @override
  void dispose() {
    widget.voice.removeListener(_voiceChanged);
    _closeMicrophone();
    _closeCamera();
    unawaited(sounds.stop());
    super.dispose();
  }

  void _voiceChanged() {
    if (_inCall) {
      _closeMicrophone();
      _closeCamera();
    }
    setState(() {});
  }

  /// Sets the fields only: callers rebuild, or are being rebuilt.
  Future<void> _openMicrophone() async {
    final texts = AppLocalizations.of(context);
    final test = _test = MicrophoneTest();
    _testing = true;
    _problem = null;
    try {
      await _microphoneClosed;
      if (_test != test) return;
      await test.start(widget.voice);
      if (_test != test) return;
      setState(() => _heard = true);
      widget.onAllowed();
    } catch (e) {
      debugPrint('microphone test: $e');
      if (_test != test) return;
      _closeMicrophone();
      setState(() => _problem = texts.deviceTestMicrophoneFailed);
    }
  }

  void _closeMicrophone() {
    final test = _test;
    _test = null;
    _testing = _heard = false;
    if (_step == _Step.playing) unawaited(sounds.stop());
    _step = _Step.ready;
    if (test != null) _microphoneClosed = test.stop();
  }

  Future<void> _listen() async {
    final test = _test;
    if (test == null || _step != _Step.ready) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _step = _Step.recording;
      _problem = null;
    });
    String? problem;
    try {
      final recording = await test.record();
      if (_test != test) return;
      setState(() => _step = _Step.playing);
      await sounds.playRecording(recording, output: widget.speaker);
    } catch (e) {
      debugPrint('microphone test: $e');
      problem = texts.deviceTestListenFailed;
    }
    if (_test != test) return;
    setState(() {
      _step = _Step.ready;
      _problem = problem;
    });
  }

  Future<void> _playSound() async {
    final texts = AppLocalizations.of(context);
    setState(() => _problem = null);
    try {
      await sounds.playTest(output: widget.speaker);
    } catch (e) {
      debugPrint('test sound: $e');
      if (mounted) setState(() => _problem = texts.deviceTestSoundFailed);
    }
  }

  Future<void> _openCamera() async {
    final texts = AppLocalizations.of(context);
    final take = ++_take;
    _filming = true;
    _problem = null;
    try {
      await _cameraClosed;
      if (take != _take) return;
      final camera = await lk.LocalVideoTrack.createCameraTrack(
        lk.CameraCaptureOptions(
          deviceId: widget.camera,
          params: lk.VideoParametersPresets.h720_169,
        ),
      );
      if (take != _take) {
        await camera.stop();
        return;
      }
      setState(() => _camera = camera);
      widget.onAllowed();
    } catch (e) {
      debugPrint('camera test: $e');
      if (take != _take) return;
      setState(() {
        _filming = false;
        _problem = texts.deviceTestCameraFailed;
      });
    }
  }

  void _closeCamera() {
    _take++;
    _filming = false;
    final camera = _camera;
    _camera = null;
    if (camera != null) _cameraClosed = camera.stop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final palette = context.palette;
    if (_inCall) {
      return SettingsGroup(footer: texts.deviceTestInCall, children: const []);
    }
    return SettingsGroup(
      footer: texts.deviceTestHint,
      error: _problem,
      children: [
        SwitchRow(
          label: texts.deviceTestMicrophone,
          detail: texts.deviceTestMicrophoneDetail,
          value: _testing,
          onChanged: (on) => setState(() {
            if (on) {
              unawaited(_openMicrophone());
            } else {
              _closeMicrophone();
            }
          }),
        ),
        if (_test case final test? when _heard) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: ValueListenableBuilder(
              valueListenable: test.level,
              builder: (context, level, _) => LinearProgressIndicator(
                value: level,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: palette.speaking,
                backgroundColor: palette.fill,
                semanticsLabel: texts.deviceTestLevel,
              ),
            ),
          ),
          Semantics(
            liveRegion: true,
            child: ButtonRow(
              label: switch (_step) {
                _Step.ready => texts.deviceTestRecord,
                _Step.recording => texts.deviceTestRecording,
                _Step.playing => texts.deviceTestPlaying,
              },
              onTap: _step == _Step.ready ? _listen : null,
            ),
          ),
        ],
        ButtonRow(label: texts.deviceTestSound, onTap: _playSound),
        SwitchRow(
          label: texts.deviceTestCamera,
          value: _filming,
          onChanged: (on) => setState(() {
            if (on) {
              unawaited(_openCamera());
            } else {
              _closeCamera();
            }
          }),
        ),
        if (_camera case final camera?)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Semantics(
              label: texts.deviceTestPreview,
              image: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ColoredBox(
                    color: Colors.black,
                    // Mirrored, as your own tile in a call is.
                    child: lk.VideoTrackRenderer(
                      camera,
                      key: ObjectKey(camera),
                      mirrorMode: lk.VideoViewMirrorMode.mirror,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
