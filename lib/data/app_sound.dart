// What a program plays, or everything but Wisetalk, without a picture: the
// sound of a stream into a call.
//
// On Linux screen_sound.rs mixes it and the runner (screen_share.cc) records
// the mix; on Windows the runner records the program itself. Both put a stereo
// track into a WebRTC stream. On macOS there is no such track: ScreenSound.swift
// mixes the sound into what the microphone sends, as it does for a shared
// screen.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

import '../src/rust/api/screen_sound.dart';
import 'native_tracks.dart';

class AppSound {
  AppSound() {
    if (Platform.isMacOS) _channel.setMethodCallHandler(_called);
  }

  static final _channel = MethodChannel(
    'net.wiseless.wisetalk/${Platform.isMacOS ? 'screen_sound' : 'app_sound'}',
  );

  /// Whether the sound goes into what the microphone sends, not into a track
  /// of its own.
  bool get intoMicrophone => Platform.isMacOS;

  /// The program has quit, or without [quit] the system stopped the recording.
  void Function({bool quit})? onEnded;

  Timer? _watch;
  Future<void> _last = Future.value();

  /// The programs that play something now; on macOS all that are open.
  Future<List<SoundApp>> apps() async {
    if (!Platform.isMacOS) return soundApps();
    final apps = await _channel.invokeListMethod<Map<Object?, Object?>>('apps');
    return [
      for (final app in apps ?? const <Map<Object?, Object?>>[])
        SoundApp(id: app['id']! as String, name: app['name']! as String),
    ];
  }

  /// Records [app], or everything but Wisetalk, as an audio track of [stream];
  /// on macOS into the microphone, without one. Whether it does.
  Future<bool> start(String? app, rtc.MediaStream? stream) => _inTurn(() async {
    try {
      if (await _record(app, stream)) {
        if (stream != null) await addNativeTracks(stream);
        await _watchFor(app);
        return true;
      }
    } on Exception catch (e) {
      debugPrint('app sound: $e');
    }
    await _stop();
    return false;
  });

  Future<bool> _record(String? app, rtc.MediaStream? stream) async {
    if (Platform.isLinux && !await screenSoundStart(app: app)) return false;
    final started = await _channel.invokeMethod<bool>('start', {
      'stream': ?stream?.id,
      'app': app,
    });
    if (started != true) return false;
    // Not moved onto the mix it records the speakers, call and all.
    return !Platform.isLinux || await screenSoundAttached(timeoutMs: 2000);
  }

  Future<void> stop() => _inTurn(_stop);

  Future<void> _stop() async {
    _watch?.cancel();
    try {
      await _channel.invokeMethod<void>('stop');
    } on Exception catch (e) {
      debugPrint('app sound: $e');
    }
    // After the recording, which would go on with the speakers.
    if (Platform.isLinux) await screenSoundStop();
  }

  /// A stop waits for the start before it, and a start for the stop.
  Future<T> _inTurn<T>(Future<T> Function() work) {
    final done = _last.then((_) => work());
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  /// Two misses in a row: a player may be a new process for every song. One
  /// not found from the start goes by another name, and is left alone.
  Future<void> _watchFor(String? app) async {
    if (app == null || Platform.isMacOS || !await soundAppRuns(app: app)) {
      return;
    }
    var misses = 0;
    _watch = Timer.periodic(const Duration(seconds: 5), (watch) async {
      misses = await soundAppRuns(app: app) ? 0 : misses + 1;
      if (misses >= 2 && watch.isActive) {
        watch.cancel();
        onEnded?.call();
      }
    });
  }

  Future<void> _called(MethodCall call) async {
    if (call.method == 'ended') onEnded?.call(quit: call.arguments as bool);
  }
}
