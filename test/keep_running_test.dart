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

  test('calls play on the loudspeaker unless the person said no', () async {
    final secrets = _Secrets()..saved = '{}';
    final preferences = Preferences(secrets);
    await preferences.load();
    expect(preferences.speakerphone, isTrue);
    preferences
      ..speakerphone = false
      ..changed();
    await pumpEventQueue();

    final again = Preferences(secrets);
    await again.load();
    expect(again.speakerphone, isFalse);
  });

  test('settings that could not be read are not written over', () async {
    const saved = '{"keep_running": false}';
    final secrets = MemorySecrets()
      ..values['preferences'] = saved
      ..available = false;
    final preferences = Preferences(secrets);
    await preferences.load();
    expect(preferences.unread, isTrue);

    secrets.available = true;
    preferences.changed();
    await pumpEventQueue();
    expect(secrets.values['preferences'], saved);

    await preferences.load();
    expect(preferences.unread, isFalse);
    expect(preferences.keepRunning, isFalse);
  });
}
