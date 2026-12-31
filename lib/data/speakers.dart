// Who is talking in the call. LiveKit says so several times a second, so it
// lives apart from Voice's notifyListeners, as the qualities in link.dart do.

import 'package:flutter/foundation.dart';

/// Tells its listeners of every report, also when only the order changed.
/// What shows one person listens to [of].
class Speakers extends ChangeNotifier {
  final Map<String, ValueNotifier<bool>> _of = {};

  /// Session ids, the loudest first.
  Set<String> now = const {};

  /// Ask only for people in our call: the map keeps whoever was asked for.
  ValueListenable<bool> of(String session) =>
      _of.putIfAbsent(session, () => ValueNotifier(now.contains(session)));

  void set(Iterable<String> sessions) {
    now = sessions.toSet();
    for (final MapEntry(key: session, value: speaks) in _of.entries) {
      speaks.value = now.contains(session);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    for (final speaks in _of.values) {
      speaks.dispose();
    }
    _of.clear();
    super.dispose();
  }
}
