import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/secrets.dart';

class _Secrets extends Fake implements Secrets {
  String? saved;

  @override
  Future<String?> read(String key) async => saved;

  @override
  Future<void> write(String key, String value) async => saved = value;
}

void main() {
  test('closing keeps Wisetalk running unless the person said no', () async {
    final secrets = _Secrets();
    final preferences = Preferences(secrets);
    await preferences.load();
    expect(preferences.keepRunning, isTrue);
    preferences
      ..keepRunning = false
      ..changed();
    await pumpEventQueue();
    expect((jsonDecode(secrets.saved!) as Map)['keep_running'], isFalse);

    final again = Preferences(secrets);
    await again.load();
    expect(again.keepRunning, isFalse);

    // Saved before the setting existed.
    secrets.saved = '{}';
    final older = Preferences(secrets);
    await older.load();
    expect(older.keepRunning, isTrue);
  });
}
