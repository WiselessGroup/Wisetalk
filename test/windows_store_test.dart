// The file of secrets on Windows outlives a plugin that deletes it (WLK-112).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/windows_store.dart';

void main() {
  late Directory folder;
  late File file;
  late File aside;
  late WindowsStore store;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('store');
    file = File('${folder.path}/secrets.dat');
    aside = File('${file.path}.unreadable');
    store = WindowsStore(() async => file);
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
    await aside.setLastModified(
      DateTime.now().subtract(WindowsStore.patience * 2),
    );
    await expectLater(store.run(broken), throwsStateError);
    expect(await file.exists(), isFalse);

    await store.run(() => file.writeAsString('new keys'));
    expect(await store.run(file.readAsString), 'new keys');
    expect(await aside.exists(), isFalse);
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
