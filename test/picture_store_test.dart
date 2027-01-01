// Avatars and emoji are fetched once (WLK-145).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/picture_store.dart';
import 'package:wisetalk/ui/common.dart';

void main() {
  late HttpServer server;
  late Directory folder;
  var asked = 0;
  var status = 200;
  var type = ContentType('image', 'png');

  setUp(() async {
    asked = 0;
    status = 200;
    type = ContentType('image', 'png');
    folder = await Directory.systemTemp.createTemp('pictures');
    server = await HttpServer.bind('localhost', 0);
    server.listen((request) async {
      asked++;
      request.response
        ..statusCode = status
        ..headers.contentType = type
        ..add([1, 2, 3]);
      await request.response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
    await folder.delete(recursive: true);
  });

  Uri avatar(int version) =>
      Uri.parse('http://localhost:${server.port}/api/avatars/owl?v=$version');

  PictureStore store() => PictureStore(folder: () async => folder);

  test('once for everybody, and not again after a restart', () async {
    final first = store();
    final all = await Future.wait([
      for (var i = 0; i < 4; i++) first.bytes(avatar(1)),
    ]);
    expect(all, everyElement([1, 2, 3]));
    await first.bytes(avatar(1));
    await store().bytes(avatar(1));
    expect(asked, 1);
    await store().bytes(avatar(2));
    expect(asked, 2);
  });

  test('a failure is not kept', () async {
    final pictures = store();
    status = 502;
    await expectLater(pictures.bytes(avatar(1)), throwsA(isA<HttpException>()));
    status = 200;
    expect(await pictures.bytes(avatar(1)), [1, 2, 3]);
  });

  test("a proxy's page is no picture, and a broken one is let go", () async {
    final pictures = store();
    type = ContentType.html;
    await expectLater(pictures.bytes(avatar(1)), throwsA(isA<HttpException>()));
    expect(await folder.list().toList(), isEmpty);

    type = ContentType('image', 'png');
    await pictures.bytes(avatar(1));
    await pictures.forget(avatar(1));
    await pictures.forget(avatar(1));
    asked = 0;
    await pictures.bytes(avatar(1));
    expect(asked, 1);
  });

  test('a picture still comes after the connections were left', () async {
    final pictures = store();
    await pictures.bytes(avatar(1));
    pictures.reconnect();
    expect(await pictures.bytes(avatar(2)), [1, 2, 3]);
  });

  test('without a folder pictures still come', () async {
    final pictures = PictureStore(folder: () async => throw StateError('no'));
    expect(await pictures.bytes(avatar(1)), [1, 2, 3]);
  });

  test('a place that grows with the window takes few sizes', () {
    final url = Uri.parse('https://talk.example/api/avatars/owl?v=1');
    expect({
      for (var pixels = 20.0; pixels < 300; pixels++)
        serverPicture(url, pixels),
    }, hasLength(3));
  });
}
