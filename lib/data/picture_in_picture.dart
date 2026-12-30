// Someone's screen in a small window over the other apps, alone in it. On
// Android (WLK-63) the system does it when the person leaves Wisetalk while
// a screen is shared in the call: MainActivity.kt goes into it, and this says
// when it may, and whether it's on now. On the desktop (WLK-65) the person
// asks for it with the button on the share, and the app's own window shrinks.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_window.dart';
import 'voice.dart';

class PictureInPicture extends ChangeNotifier {
  PictureInPicture(this._voice) {
    if (isDesktop) _voice.addListener(_followFloating);
    if (!Platform.isAndroid) return;
    _channel.setMethodCallHandler(_called);
    _voice.addListener(_follow);
    _follow();
  }

  static const _channel = MethodChannel('net.wiseless.wisetalk/pip');

  final Voice _voice;
  bool _wanted = false;

  /// Wisetalk is the small window now.
  bool active = false;

  /// Desktop: the share picked for the small window, by track sid.
  String? _floating;

  String nameOf(VideoTile tile) => _voice.nameOf(tile);

  /// What the small window shows: someone else's screen in the call. The
  /// rest of the stage isn't drawn meanwhile, and LiveKit stops receiving
  /// video nobody sees (adaptive stream).
  VideoTile? get tile {
    for (final t in _voice.tiles) {
      if (t.screen && !t.local && (_floating ?? t.id) == t.id) return t;
    }
    return null;
  }

  /// Desktop: shrinks the window to [tile] alone, over the other apps.
  void float(VideoTile tile) {
    if (active) return;
    _floating = tile.id;
    active = true;
    notifyListeners();
    unawaited(setFloating(true));
  }

  /// Desktop: the whole window back, where it was.
  Future<void> dock() async {
    if (_floating == null) return;
    _floating = null;
    await setFloating(false);
    // The new size reaches Flutter a moment later; the app drawn at the small
    // one until then would turn into its phone layout and back.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_disposed || _floating != null) return;
    active = false;
    notifyListeners();
  }

  bool _disposed = false;

  void _followFloating() {
    if (_floating != null && tile == null) unawaited(dock());
  }

  void _follow() {
    final wanted = tile != null;
    if (wanted == _wanted) return;
    _wanted = wanted;
    _channel.invokeMethod('want', {'on': wanted}).catchError((Object e) {
      debugPrint('picture in picture: $e');
    });
  }

  Future<void> _called(MethodCall call) async {
    if (call.method != 'changed') return;
    active = call.arguments == true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (isDesktop) {
      _voice.removeListener(_followFloating);
      if (_floating != null) unawaited(setFloating(false));
    }
    if (Platform.isAndroid) {
      _voice.removeListener(_follow);
      if (_wanted) _channel.invokeMethod('want', {'on': false}).ignore();
      _channel.setMethodCallHandler(null);
    }
    super.dispose();
  }
}
