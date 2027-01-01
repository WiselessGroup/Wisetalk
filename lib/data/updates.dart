// Keeping the app current. On desktop Velopack downloads updates from the
// client's releases in the background and "Restart to Update" applies them
// (the next start does it anyway). On Android, and on a desktop copy
// Velopack didn't install, the server's download list tells of a newer
// version, which the browser fetches.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../src/rust/api/update.dart';
import 'api.dart';
import 'language.dart';
import 'preferences.dart';
import 'servers.dart';

/// This build's version, set by release builds (`--dart-define`); empty
/// while developing, which never asks for updates.
const appVersion = String.fromEnvironment('WISETALK_VERSION');

/// How often a running app looks again; checks cost one small request.
const _every = Duration(hours: 6);

class Updates extends ChangeNotifier {
  Updates(this._server, this._preferences) {
    // Not right at start: the app has better things to do then.
    _timer = Timer(const Duration(seconds: 20), () {
      unawaited(_check());
      _timer = Timer.periodic(_every, (_) => _check());
    });
  }

  /// The server whose download list to read, the one in use; `null` before
  /// picking one.
  final Uri? Function() _server;

  /// For the language of what [checkNow] says.
  final Preferences _preferences;
  Timer? _timer;
  bool _disposed = false;

  /// Desktop: a version downloaded and waiting for [restart].
  String? ready;

  /// Without Velopack (Android, say): a newer version, and where the
  /// browser gets it.
  ({String version, Uri url})? available;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      await _lookup();
    } catch (e) {
      // Offline, or the releases are unreachable: next time.
      debugPrint('cannot check for updates: $e');
    }
  }

  /// Looks right away, for "Check for Updates"; says what it found.
  Future<String> checkNow() async {
    if (appVersion.isEmpty && installedVersion() == null) {
      return _texts.updatesNotSelfUpdating;
    }
    try {
      await _lookup();
    } catch (e) {
      debugPrint('cannot check for updates: $e');
      return _texts.updatesCannotCheck;
    }
    if (ready case final version?) return _texts.updatesReady(version);
    if (available case (:final version, url: _)?) {
      return _texts.updatesAvailable(version);
    }
    return _texts.updatesLatest(versionName);
  }

  AppLocalizations get _texts => textsFor(_preferences.language.value);

  Future<void> _lookup() async {
    if (Platform.isAndroid) {
      await _checkDownloads('android');
    } else if (installedVersion() != null) {
      final version = await downloadUpdate();
      if (version != null && version != ready) {
        debugPrint('Wisetalk $version is downloaded');
        ready = version;
        notifyListeners();
      }
    } else if (Platform.isMacOS) {
      await _checkDownloads('macos');
    } else if (Platform.isWindows) {
      await _checkDownloads('windows_x64');
    }
  }

  /// Looks for a newer file for [platform] in the server's download list.
  Future<void> _checkDownloads(String platform) async {
    final server = _server();
    if (appVersion.isEmpty || server == null) return;
    final downloads = await Api(server).downloads();
    final latest = downloads.version;
    final file = downloads.files
        .where((f) => f.platform == platform)
        .firstOrNull;
    if (latest == null || file == null || !isNewer(latest, appVersion)) return;
    available = (version: latest, url: Uri.parse(file.url));
    notifyListeners();
  }

  /// Quits, applies the update and starts the new version.
  Future<void> restart() async {
    await _preferences.save();
    await restartToUpdate();
  }
}

/// This build's version for people, `dev` while developing.
String get versionName =>
    installedVersion() ?? (appVersion.isEmpty ? 'dev' : appVersion);

final updatesProvider = Provider<Updates>((ref) {
  final updates = Updates(
    () => ref.read(serversProvider).value?.currentServer?.origin,
    ref.read(preferencesProvider),
  );
  ref.onDispose(updates.dispose);
  return updates;
});

/// Whether version [a] comes after [b] in semantic versioning's order. A
/// prerelease never counts as newer than a finished version, whatever its
/// number.
@visibleForTesting
bool isNewer(String a, String b) {
  final (numbers, pre) = _split(a);
  final (otherNumbers, otherPre) = _split(b);
  if (pre.isNotEmpty && otherPre.isEmpty) return false;
  final order = _compare(numbers, otherNumbers);
  if (order != 0) return order > 0;
  if (pre.isEmpty) return otherPre.isNotEmpty;
  return _compare(pre, otherPre) > 0;
}

/// `1.0.0-rc.1` as its numbers and what follows the hyphen.
(List<String>, List<String>) _split(String version) {
  final [numbers, ...pre] = version.split('+').first.split('-');
  return (
    numbers.split('.'),
    pre.isEmpty ? const [] : pre.join('-').split('.'),
  );
}

int _compare(List<String> a, List<String> b) {
  for (final (i, x) in a.indexed) {
    if (i == b.length) return 1;
    final y = b[i];
    final order = switch ((int.tryParse(x), int.tryParse(y))) {
      (final m?, final n?) => m.compareTo(n),
      (_?, null) => -1,
      (null, _?) => 1,
      _ => x.compareTo(y),
    };
    if (order != 0) return order;
  }
  return a.length.compareTo(b.length);
}
