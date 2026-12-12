import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wisetalk/data/api.dart';

void main() {
  test('reads the providers in the server order', () {
    final info = ServerInfo.fromJson({
      'guests_open': false,
      'accounts': true,
      'sign_in': [
        {'id': 'a', 'label': 'Wiseless'},
        {'id': 'b', 'label': 'Cowise'},
      ],
    });
    expect(info.signIn, [
      (id: 'a', label: 'Wiseless'),
      (id: 'b', label: 'Cowise'),
    ]);
  });

  test('an older server lists none', () {
    final info = ServerInfo.fromJson({'guests_open': true, 'accounts': true});
    expect(info.accounts, isTrue);
    expect(info.signIn, isEmpty);
  });

  test('the login names the provider only when one is chosen', () {
    final api = Api(Uri.parse('https://example.com/talk'));
    final redirect = Uri.parse('http://127.0.0.1:4000/callback');
    final first = api.loginUrl(redirect: redirect, challenge: 'c', state: 's');
    expect(first.path, '/talk/api/auth/login');
    expect(first.queryParameters.containsKey('provider'), isFalse);
    final chosen = api.loginUrl(
      redirect: redirect,
      challenge: 'c',
      state: 's',
      provider: 'b',
    );
    expect(chosen.queryParameters, {
      'redirect_uri': '$redirect',
      'code_challenge': 'c',
      'state': 's',
      'provider': 'b',
    });
  });

  test('reads the account identities', () async {
    final api = Api(
      Uri.parse('https://example.com/talk'),
      token: 't',
      client: MockClient((request) async {
        expect(request.url.path, '/talk/api/me/identities');
        return http.Response(
          jsonEncode({
            'identities': [
              {
                'id': 'i1',
                'provider': {'id': 'a', 'label': 'Wiseless'},
                'username': 'owl',
                'created_at': '2026-12-12T10:00:00Z',
              },
              {
                'id': 'i2',
                'provider': {'id': 'b', 'label': 'Cowise'},
                'username': null,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    expect(await api.identities(), [
      (id: 'i1', provider: (id: 'a', label: 'Wiseless'), username: 'owl'),
      (id: 'i2', provider: (id: 'b', label: 'Cowise'), username: null),
    ]);
  });
}
