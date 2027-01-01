// The file of secrets on Windows outlives a plugin that deletes it (WLK-112).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/windows_store.dart';

void main() {
  late Directory folder;
  late File file;
  late File aside;
  late WindowsStore store;
  var now = Duration.zero;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('store');
    file = File('${folder.path}/secrets.dat');
    aside = File('${file.path}.unreadable');
    now = Duration.zero;
    store = WindowsStore(() async => file, clock: () => now);
  });
  tearDown(() => folder.delete(recursive: true));

  /// What the plugin does with a file it can't decrypt.
  Future<String> broken() async {
    await file.delete();
    throw StateError('cannot decrypt');
  }

  test('what could not be decrypted now may be later', () async {
    await file.writeAsString('keys');
    for (var i = 0; i < 3; i++) {
      await expectLater(store.run(broken), throwsStateError);
      expect(await file.readAsString(), 'keys');
    }
    expect(await store.run(file.readAsString), 'keys');
    expect(await aside.exists(), isFalse);
  });

  test('a file that is beyond help does not keep the app out', () async {
    await file.writeAsString('keys');
    await expectLater(store.run(broken), throwsStateError);
    now += WindowsStore.patience;
    await expectLater(store.run(broken), throwsStateError);
    expect(await file.exists(), isFalse);

    await store.run(() => file.writeAsString('new keys'));
    expect(await store.run(file.readAsString), 'new keys');
    // Whoever needs the old ones still has them.
    expect(await aside.readAsString(), 'keys');
  });

  test('a bad start on another day has as much time as the first', () async {
    await file.writeAsString('keys');
    await expectLater(store.run(broken), throwsStateError);
    await aside.setLastModified(DateTime(2026));
    now += const Duration(days: 1);

    store = WindowsStore(() async => file, clock: () => now);
    await expectLater(store.run(broken), throwsStateError);
    expect(await file.readAsString(), 'keys');
    expect(await store.run(file.readAsString), 'keys');
    expect(await aside.exists(), isFalse);

    // And so has one later on in the same run.
    now += const Duration(days: 1);
    await expectLater(store.run(broken), throwsStateError);
    expect(await file.readAsString(), 'keys');
  });

  test('one thing at a time', () async {
    final order = <int>[];
    await Future.wait([
      for (var i = 0; i < 3; i++)
        store.run(() async {
          await Future<void>.delayed(Duration(milliseconds: 10 * (3 - i)));
          order.add(i);
        }),
    ]);
    expect(order, [0, 1, 2]);
  });
}
