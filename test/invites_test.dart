import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wisetalk/data/api.dart';

void main() {
  Api answering(Future<http.Response> Function(http.Request) answer) =>
      Api(Uri.parse('https://example.com'), client: MockClient(answer));

  test('an invite says how long it works and what guests may do', () async {
    final bodies = <Object?>[];
    final api = answering((request) async {
      expect(request.url.path, '/api/channels/c1/invites');
      bodies.add(jsonDecode(request.body));
      return http.Response('{"token":"k","expires_at":0}', 201);
    });
    expect(await api.createInvite('c1'), 'k');
    final until = DateTime.fromMillisecondsSinceEpoch(1766998800000);
    await api.createInvite('c1', until: until, video: true);
    expect(bodies, [
      {'video': false},
      {'until': 1766998800000, 'video': true},
    ]);
  });

  test('a server without the list has no options either', () async {
    Future<bool> asked(int status, String body) =>
        answering((_) async => http.Response(body, status))
            .takesInviteOptions('c1');
    expect(await asked(405, ''), isFalse);
    expect(await asked(200, '[]'), isTrue);
    expect(await asked(500, ''), isTrue);
  });
}
