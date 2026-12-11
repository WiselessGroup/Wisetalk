import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/address.dart';
import 'package:wisetalk/data/protocol.dart';

void main() {
  String? parse(String text) => parseServerAddress(text)?.toString();

  test('reads an address without a path as before', () {
    expect(parse('talk.example.com'), 'https://talk.example.com');
    expect(parse(' https://talk.example.com/ '), 'https://talk.example.com');
    expect(parse('localhost:8080'), 'http://localhost:8080');
    expect(parse('http://talk.example.com'), isNull);
    expect(parse('https://me@talk.example.com'), isNull);
    expect(parse(''), isNull);
  });

  test('keeps the path a server lives under', () {
    expect(parse('example.com/talk'), 'https://example.com/talk');
    expect(parse('https://example.com/talk/'), 'https://example.com/talk');
    expect(
      parse('https://example.com//a/talk//'),
      'https://example.com/a/talk',
    );
    expect(parse('localhost:8080/talk'), 'http://localhost:8080/talk');
  });

  test('drops the routes of a pasted link', () {
    expect(parse('https://example.com/talk/api'), 'https://example.com/talk');
    expect(parse('example.com/talk/api/server'), 'https://example.com/talk');
    expect(
      parse('https://example.com/talk/invite/c1?key=k'),
      'https://example.com/talk',
    );
    expect(
      parse('https://talk.example.com/admin/roles'),
      'https://talk.example.com',
    );
    expect(parse('https://talk.example.com/#x'), 'https://talk.example.com');
  });

  test('a saved address reads back equal', () {
    for (final text in ['talk.example.com', 'example.com/talk']) {
      final address = parseServerAddress(text)!;
      expect(Uri.parse(address.toString()), address);
    }
    expect(
      parseServerAddress('example.com/talk'),
      isNot(parseServerAddress('example.com/other')),
    );
  });

  test('shows the path', () {
    expect(
      displayAddress(parseServerAddress('example.com/talk')!),
      'example.com/talk',
    );
  });

  test('builds URLs under the path', () {
    final root = Uri.parse('https://talk.example.com');
    final under = Uri.parse('https://example.com/talk');
    expect(
      serverUrl(root, '/api/server').toString(),
      'https://talk.example.com/api/server',
    );
    expect(
      serverUrl(under, '/api/server').toString(),
      'https://example.com/talk/api/server',
    );
    expect(
      serverUrl(under, '/api/auth/login', {'state': 's'}).toString(),
      'https://example.com/talk/api/auth/login?state=s',
    );
    expect(
      avatarUrl(under, 'a1', 3).toString(),
      'https://example.com/talk/api/avatars/a1?v=3',
    );
    expect(
      emojiUrl(under, const CustomEmoji(name: 'owl', version: 2)).toString(),
      'https://example.com/talk/api/emoji/owl?v=2',
    );
  });
}
