// Cleaning the microphone on this computer (WLK-123): the keyboard, the room
// and, with Voice Isolation, other people in it. The work is done in Rust
// (rust/src/voice.rs), which the runner puts into WebRTC behind its echo
// canceller (native/voice_hook.cc). On Linux and Windows; a Mac and phones
// have their own, which costs less battery.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../src/rust/api/voice.dart';

class VoiceCleaner {
  static const _channel = MethodChannel('net.wiseless.wisetalk/app_sound');

  static final available = Platform.isLinux || Platform.isWindows;

  /// Whether the microphone is cleaned here. WebRTC's own noise suppression
  /// and gain have to be off then, and on otherwise: a voice suffers from two
  /// suppressors, and the gain lifts the people nearby too.
  bool get on => _on;
  bool _on = false;

  /// It does not work on this computer, or can't keep up. The microphone goes
  /// out uncleaned until a restart or another choice.
  VoidCallback? onFailed;

  VoiceProcessing? _chosen;
  StreamSubscription<String>? _troubles;
  Future<void> _last = Future.value();

  Future<void> use(VoiceProcessing how) => _last = _last.then((_) async {
    if (!available || how == _chosen) return;
    _chosen = how;
    try {
      if (how != VoiceProcessing.off) await _hook();
      if (_troubles != null) await cleanVoice(how: how);
      _on = how != VoiceProcessing.off;
    } catch (e) {
      _fail(e);
    }
  });

  /// Lets go of the model: [use] loads it again.
  Future<void> release() => _last = _last.then((_) async {
    if (_troubles == null) return;
    // What failed here stays chosen, so that it isn't tried in every call.
    if (_on) _chosen = null;
    _on = false;
    await releaseVoiceCleaner();
  });

  Future<void> _hook() async {
    if (_troubles != null) return;
    if (await _channel.invokeMethod<bool>('cleanVoice', voiceCleaner()) !=
        true) {
      throw StateError('WebRTC does not let it in');
    }
    _troubles = watchVoiceCleaner().listen(_fail);
  }

  void _fail(Object why) {
    debugPrint('cannot clean the microphone: $why');
    _on = false;
    onFailed?.call();
  }
}
