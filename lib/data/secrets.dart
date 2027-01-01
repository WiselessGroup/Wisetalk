// Where the app keeps what must stay private: session tokens and device
// keys. Behind this small interface so the storage can be swapped in one
// place.
//
// A store that doesn't answer is not an empty one: what it holds would be
// written over, and a new device key looks to others like a changed one. So
// it throws [SecretsUnavailable], and nothing ever falls back to plain text.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

import 'windows_store.dart';

/// The store is locked, broken or not running.
class SecretsUnavailable implements Exception {
  const SecretsUnavailable(this.cause);

  final Object cause;

  @override
  String toString() => 'secret storage is unavailable: $cause';
}

abstract interface class Secrets {
  /// `null` when there is no such entry; [SecretsUnavailable] when there is
  /// no telling.
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// The system's own store: Keychain on Apple systems, Keystore on Android,
/// the Secret Service (GNOME Keyring, KWallet) on Linux, DPAPI on Windows.
class SystemSecrets implements Secrets {
  SystemSecrets()
    : _storage = const FlutterSecureStorage(
        // The data protection keychain wants an app signed with a team's
        // identity; ours are signed ad hoc, so the login keychain instead.
        mOptions: MacOsOptions(usesDataProtectionKeychain: false),
        // Unless told otherwise, the plugin erases what it can't read.
        aOptions: AndroidOptions(resetOnError: false),
      );

  final FlutterSecureStorage _storage;

  static final _windows = WindowsStore(
    () async => File(
      '${(await getApplicationSupportDirectory()).path}'
      '/flutter_secure_storage.dat',
    ),
  );

  Future<T> _do<T>(Future<T> Function() action) =>
      Platform.isWindows ? _windows.run(action) : action();

  @override
  Future<String?> read(String key) async {
    try {
      return await _do(() => _storage.read(key: key));
    } catch (error) {
      throw SecretsUnavailable(error);
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _do(() => _storage.write(key: key, value: value));
    } catch (error) {
      throw SecretsUnavailable(error);
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _do(() => _storage.delete(key: key));
    } catch (error) {
      debugPrint('secret storage could not delete $key: $error');
    }
  }
}

/// For tests.
class MemorySecrets implements Secrets {
  final Map<String, String> values = {};
  bool available = true;

  void _open() {
    if (!available) throw const SecretsUnavailable('locked');
  }

  @override
  Future<String?> read(String key) async {
    _open();
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _open();
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (available) values.remove(key);
  }
}
