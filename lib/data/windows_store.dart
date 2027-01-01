// Windows: where the secret storage plugin keeps its one file, it takes one
// that another program holds for an empty store, and deletes one it can't
// decrypt (flutter_secure_storage_windows 4.2.2). Either way the app would
// make new keys over the old ones (WLK-112). This looks at the file before
// the plugin does, and puts back what it deleted.

import 'dart:io';

import 'package:flutter/foundation.dart';

class WindowsStore {
  WindowsStore(this._place, {Duration Function()? clock})
    : _clock = clock ?? _running;

  /// For this long after the first failure since the app started, a file that
  /// can't be decrypted is put back and tried again: right after Windows
  /// starts, its keys may not be there yet. After that it is gone for good, as
  /// with a password somebody else has reset, and the app starts over.
  static const patience = Duration(minutes: 1);

  static final _sinceStart = Stopwatch()..start();
  static Duration _running() => _sinceStart.elapsed;

  final Future<File> Function() _place;
  final Duration Function() _clock;
  Future<void> _last = Future.value();

  /// When the file could not be decrypted first.
  Duration? _failed;

  /// Runs what the plugin is to do with the file, one thing at a time. Throws
  /// when the file can't be read now.
  Future<T> run<T>(Future<T> Function() action) {
    final done = _last.then((_) => _guarded(action));
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<T> _guarded<T>(Future<T> Function() action) async {
    final file = await _place();
    final before = await file.exists() ? await file.readAsBytes() : null;
    // The last one that could not be decrypted, kept beside the new one.
    final aside = File('${file.path}.unreadable');
    try {
      final result = await action();
      if (before != null) {
        _failed = null;
        // It could be, in the end.
        if (await aside.exists() &&
            listEquals(await aside.readAsBytes(), before)) {
          await aside.delete();
        }
      }
      return result;
    } catch (_) {
      if (before != null && !await file.exists()) {
        if (_failed == null) await aside.writeAsBytes(before);
        final first = _failed ??= _clock();
        if (_clock() - first < patience) await file.writeAsBytes(before);
      }
      rethrow;
    }
  }
}
