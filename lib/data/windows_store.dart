// Windows: where the secret storage plugin keeps its one file, it takes one
// that another program holds for an empty store, and deletes one it can't
// decrypt (flutter_secure_storage_windows 4.2.2). Either way the app would
// make new keys over the old ones (WLK-112). This looks at the file before
// the plugin does, and puts back what it deleted.

import 'dart:io';
import 'dart:typed_data';

class WindowsStore {
  WindowsStore(this._place);

  /// For this long a file that can't be decrypted is put back and tried again:
  /// right after Windows starts, its keys may not be there yet. After that it
  /// is gone for good, as with a password somebody else has reset, and the app
  /// starts over.
  static const patience = Duration(minutes: 1);

  final Future<File> Function() _place;
  Future<void> _last = Future.value();

  /// Runs what the plugin is to do with the file, one thing at a time. Throws
  /// when the file can't be read now.
  Future<T> run<T>(Future<T> Function() action) {
    final done = _last.then((_) => _guarded(action));
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<T> _guarded<T>(Future<T> Function() action) async {
    final file = await _place();
    final Uint8List? before = await file.exists()
        ? await file.readAsBytes()
        : null;
    final aside = File('${file.path}.unreadable');
    try {
      final result = await action();
      if (before != null && await aside.exists()) await aside.delete();
      return result;
    } catch (_) {
      if (before != null && !await file.exists()) {
        if (!await aside.exists()) await aside.writeAsBytes(before);
        final since = DateTime.now().difference(await aside.lastModified());
        if (since < patience) await file.writeAsBytes(before);
      }
      rethrow;
    }
  }
}
