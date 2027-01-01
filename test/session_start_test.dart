// What a start needs the server for (WLK-175), and that requests share their
// connection (WLK-174).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/connection.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

void main() {
  setUpAll(() async => RustLib.init());

  late HttpServer server;
  late MemorySecrets secrets;
  late ProviderContainer app;

  /// What `GET /api/me` answers.
  late (int, Map<String, dynamic>) me;
  final ports = <int>{};

  Uri origin() => Uri.parse('http://localhost:${server.port}');

  setUp(() async {
    ports.clear();
    server = await HttpServer.bind('localhost', 0);
    server.listen((request) async {
      ports.add(request.connectionInfo!.remotePort);
      final (status, body) = request.uri.path == '/api/me'
          ? me
          : (503, const <String, dynamic>{});
      request.response
        ..statusCode = status
        ..write(jsonEncode(body));
      await request.response.close();
    });
    secrets = MemorySecrets();
    final saved = SavedServer(origin: origin(), name: 'A');
    secrets.values.addAll({
      serversKey: jsonEncode([saved]),
      currentServerKey: '${origin()}',
      tokenKey(origin()): 'token',
      meKey(origin()): jsonEncode(
        const Me(displayName: 'Owl', id: 'owl', role: 'member'),
      ),
    });
    app = ProviderContainer(
      overrides: [secretsProvider.overrideWithValue(secrets)],
    );
    addTearDown(() async {
      app.dispose();
      await server.close(force: true);
    });
  });

  Future<Gateway> connected() async {
    app.listen(connectionProvider, (_, _) {});
    return (await app.read(connectionProvider.future))!.gateway;
  }

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 500 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(done(), isTrue);
  }

  test('a server that does not answer keeps nobody out', () async {
    me = (503, const {});
    final gateway = await connected();
    await until(() => gateway.status == GatewayStatus.offline);
    expect(app.read(sessionProvider).value?.me.displayName, 'Owl');
    expect(gateway.ended, isNull);
  });

  test('what changed since the last start is taken in and kept', () async {
    me = (200, {'display_name': 'Olga', 'id': 'owl', 'role': 'admin'});
    final gateway = await connected();
    expect(gateway.role, 'member');
    await until(() => gateway.role == 'admin');
    expect(app.read(sessionProvider).value?.me.displayName, 'Olga');
    expect(secrets.values[meKey(origin())], contains('Olga'));
  });

  for (final (status, body, over) in [
    (401, {'error': 'unauthorized', 'message': 'no'}, true),
    (403, {'error': 'forbidden', 'message': 'banned'}, true),
    // Not ours: a firewall in front of the server.
    (403, const <String, dynamic>{}, false),
    (401, const <String, dynamic>{}, false),
  ]) {
    test('$status with $body ${over ? 'ends' : 'keeps'} the session', () async {
      me = (status, body);
      final gateway = await connected();
      if (over) {
        await until(() => app.read(sessionProvider).value == null);
        expect(app.read(signedOutReasonProvider), isNotNull);
        expect(secrets.values.containsKey(tokenKey(origin())), isFalse);
        expect(secrets.values.containsKey(meKey(origin())), isFalse);
      } else {
        await until(() => gateway.status == GatewayStatus.offline);
        // The answer about me may come a little later.
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(app.read(sessionProvider).value, isNotNull);
        expect(secrets.values.containsKey(tokenKey(origin())), isTrue);
      }
    });
  }

  test('after the connection was lost requests take new ones', () async {
    me = (200, {'display_name': 'Owl', 'id': 'owl'});
    final session = (await app.read(sessionProvider.future))!;
    await session.api.me();
    session.api.reconnect();
    await session.api.me();
    await session.api.me();
    expect(ports, hasLength(2));
    session.api
      ..close()
      ..reconnect();
    await expectLater(session.api.me(), throwsA(isA<ApiException>()));
  });

  test('requests one after another share a connection', () async {
    me = (200, {'display_name': 'Owl', 'id': 'owl'});
    final session = (await app.read(sessionProvider.future))!;
    for (var i = 0; i < 5; i++) {
      await session.api.me();
    }
    expect(ports, hasLength(1));
    await app.read(sessionProvider.notifier).endedBy('over');
    await expectLater(session.api.me(), throwsA(isA<ApiException>()));
  });
}
