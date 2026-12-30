import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

class _Session extends Session {
  _Session(this._client)
    : super(
        server: SavedServer(
          origin: Uri.parse('https://talk.example'),
          name: 'Example',
        ),
        me: const Me(displayName: 'Olga Reyes', id: 'owl', role: 'member'),
        token: 'token',
      );

  final http.Client _client;

  @override
  Api get api => Api(server.origin, token: token, client: _client);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => RustLib.init());

  test('people go by nickname only for who chose it', () async {
    final logins = {'owl': 'o.owl', 'mira': 'm.member'};
    final saved = <Object?>[];
    var lists = 0;
    final gateway = Gateway(
      _Session(
        MockClient((request) async {
          if (request.url.path == '/api/accounts') {
            lists++;
            return http.Response(
              jsonEncode([
                for (final MapEntry(:key, :value) in logins.entries)
                  {
                    'id': key,
                    'username': value,
                    'display_name': 'name of $key',
                    'role': 'member',
                  },
              ]),
              200,
            );
          }
          if (request.method == 'PUT') saved.add(jsonDecode(request.body));
          return http.Response(
            '{"allow_summons":false,"show_usernames":false}',
            200,
          );
        }),
      ),
      LocalDevice('laptop', Device.generate()),
    );
    addTearDown(gateway.dispose);

    expect(gateway.nameOf('mira', 'Mira Okafor'), 'Mira Okafor');
    await gateway.chooseNicknames(on: true);
    expect(saved, [
      {'allow_summons': false, 'show_usernames': true},
    ]);
    expect(gateway.nameOf('mira', 'Mira Okafor'), 'm.member');
    expect(gateway.nameOf(null, 'Fox'), 'Fox');

    // Somebody newer than the list is looked up, and only once.
    logins['jonas'] = 'jonas';
    expect(gateway.nameOf('jonas', 'Jonas Weber'), 'Jonas Weber');
    expect(gateway.nameOf('gone', 'Lena'), 'Lena');
    await pumpEventQueue();
    expect(gateway.nameOf('jonas', 'Jonas Weber'), 'jonas');
    expect(gateway.nameOf('gone', 'Lena'), 'Lena');
    await pumpEventQueue();
    expect(lists, 3);

    await gateway.chooseNicknames(on: false);
    expect(gateway.nameOf('mira', 'Mira Okafor'), 'Mira Okafor');
  });
}
