import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/connection.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

/// Ties a device to the account it came with first, like the real server.
/// The token is the account.
class _Server {
  _Server(this._http) {
    _http.listen((request) async {
      if (!request.uri.path.endsWith('/gateway')) {
        request.response.statusCode = HttpStatus.serviceUnavailable;
        return request.response.close();
      }
      final account = request.headers.value('authorization')!.split(' ').last;
      final socket = await WebSocketTransformer.upgrade(request);
      socket.listen((message) {
        final json = jsonDecode(message as String) as Map<String, dynamic>;
        if (json['type'] != 'hello') return;
        final device =
            (json['data'] as Map<String, dynamic>)['device'] as String;
        final owner = owners.putIfAbsent(device, () => account);
        socket.add(
          jsonEncode(
            owner == account
                ? {
                    'type': 'ready',
                    'data': {
                      'session': device,
                      'account': account,
                      'spaces': <Object>[],
                      'channels': <Object>[],
                    },
                  }
                : {
                    'type': 'error',
                    'data': {
                      'code': 'not_allowed',
                      'message': 'this device belongs to another account',
                      'problem': {'key': 'device_of_another_account'},
                    },
                  },
          ),
        );
      });
    });
  }

  final HttpServer _http;
  final owners = <String, String>{};

  late final origin = Uri.parse('http://localhost:${_http.port}');

  static Future<_Server> start() async =>
      _Server(await HttpServer.bind('localhost', 0));
}

void main() {
  setUpAll(() async => RustLib.init());

  late _Server server;
  late MemorySecrets secrets;
  late ProviderContainer app;
  setUp(() async {
    server = await _Server.start();
    secrets = MemorySecrets();
    app = ProviderContainer(
      overrides: [secretsProvider.overrideWithValue(secrets)],
    );
    addTearDown(() async {
      app.dispose();
      await server._http.close(force: true);
    });
    app.listen(connectionProvider, (_, _) {});
    await app.read(serversProvider.future);
    await app
        .read(serversProvider.notifier)
        .add(SavedServer(origin: server.origin, name: 'A'));
    await app.read(sessionProvider.future);
  });

  /// Signs [account] in, out again, and answers the device it got in with.
  Future<String> visit(String account) async {
    final session = app.read(sessionProvider.notifier);
    await session.start(
      SavedServer(origin: server.origin, name: 'A'),
      SignedIn(
        token: account,
        me: Me(displayName: account, id: account),
      ),
    );
    for (var i = 0; i < 100; i++) {
      final gateway = app.read(connectionProvider).value?.gateway;
      if (gateway?.session.me.id == account &&
          gateway!.status == GatewayStatus.ready) {
        final device = gateway.device.id;
        await session.signOut();
        return device;
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    fail('$account hangs on connecting');
  }

  test(
    'each account of a server has a device of its own, and keeps it',
    () async {
      final max = await visit('max');
      final vera = await visit('vera');
      expect(vera, isNot(max));
      expect(await visit('max'), max);
      expect(await visit('vera'), vera);
    },
  );

  test('a key store that does not answer keeps its devices', () async {
    final max = await visit('max');
    secrets.available = false;
    await expectLater(
      localDevice(secrets, server.origin, account: 'max'),
      throwsA(isA<SecretsUnavailable>()),
    );
    await expectLater(
      newDevice(secrets, server.origin, 'vera'),
      throwsA(isA<SecretsUnavailable>()),
    );
    secrets.available = true;
    expect(await visit('max'), max);
  });

  test('the one device of an older app stays with its account', () async {
    const old = 'a0000000-0000-4000-8000-000000000000';
    server.owners[old] = 'max';
    await secrets.write(
      deviceKey(server.origin),
      jsonEncode({
        'id': old,
        'secret': base64Encode(Device.generate().secretBytes()),
      }),
    );
    // The other one first: it must not take the device along.
    final vera = await visit('vera');
    expect(vera, isNot(old));
    expect(await visit('max'), old);
    expect(await visit('vera'), vera);
  });
}
