import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/address.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/links.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/workspace_screen.dart';

const _channel = '0199a1b2-c3d4-7e5f-8a9b-0c1d2e3f4a5b';

/// Keeps what the app sends instead of sending it.
class _Gateway extends Gateway {
  _Gateway()
    : super(
        Session(
          server: SavedServer(
            origin: Uri.parse('https://talk.example'),
            name: 'Example',
          ),
          me: const Me(displayName: 'owl', id: 'owl-account'),
          token: 'token',
        ),
        LocalDevice('laptop', Device.generate()),
      );

  final sent = <(String, Object?)>[];
  final heard = StreamController<GatewayEvent>.broadcast(sync: true);

  @override
  Stream<GatewayEvent> get events => heard.stream;

  @override
  void send(String type, [Object? data]) => sent.add((type, data));
}

void main() {
  setUpAll(() async => RustLib.init());

  ServerLink? parse(String link) => parseLink(Uri.parse(link));
  final server = Uri.parse('https://talk.example.com');

  test('a link adds or opens its server', () {
    const query = 'server=https%3A%2F%2Ftalk.example.com';
    for (final action in ['add', 'open']) {
      expect(parse('wisetalk://$action?$query'), (
        server: server,
        channel: null,
      ));
    }
  });

  test('a link opens a channel, with an invitation or without', () {
    const open = 'wisetalk://open?server=https%3A%2F%2Ftalk.example.com';
    expect(parse('$open&channel=$_channel')?.channel, (
      server: server,
      channel: _channel,
      invite: null,
    ));
    final loud = _channel.toUpperCase();
    expect(parse('$open&channel=$loud&invite=k3y')?.channel, (
      server: server,
      channel: _channel,
      invite: 'k3y',
    ));
    expect(parse('$open&channel=$_channel&invite=')?.channel?.invite, isNull);
  });

  test('a channel that makes no sense still leaves the server', () {
    const query = 'server=talk.example.com';
    for (final link in [
      'open?$query&channel=lobby',
      'open?$query&channel=$_channel/../admin',
      'open?$query&invite=k3y',
      'add?$query&channel=$_channel',
    ]) {
      expect(parse('wisetalk://$link'), (server: server, channel: null));
    }
  });

  test('other links lead nowhere', () {
    expect(parse('wisetalk://open'), isNull);
    expect(parse('wisetalk://open?channel=$_channel'), isNull);
    expect(parse('wisetalk://open?server=http%3A%2F%2Fa.example'), isNull);
    expect(parse('wisetalk://auth?server=talk.example.com'), isNull);
    expect(parse('https://open?server=talk.example.com'), isNull);
  });

  test('a pasted link to a channel names its server', () {
    expect(
      parseServerAddress('https://example.com/talk/channel/$_channel'),
      Uri.parse('https://example.com/talk'),
    );
  });

  testWidgets('a link asks before it ends a call', (tester) async {
    final gateway = _Gateway();
    addTearDown(gateway.dispose);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    for (final (button, expected) in [('Cancel', false), ('Leave', true)]) {
      final answer = mayLeaveForLink(context, gateway, _channel);
      await tester.pumpAndSettle();
      expect(find.textContaining('the call in a channel'), findsOneWidget);
      // A page that opens link after link gets one question.
      expect(await mayLeaveForLink(context, gateway, _channel), isFalse);
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(await answer, expected);
    }
  });

  test('an invitation goes along again when the call moves here', () {
    final gateway = _Gateway();
    final voice = Voice(gateway, Preferences(MemorySecrets()));
    addTearDown(() {
      voice.dispose();
      gateway.dispose();
    });

    voice.join(_channel, muted: true, invite: 'k3y');
    expect(gateway.sent.last.$1, 'join_voice');
    expect(gateway.sent.last.$2, {'channel': _channel, 'invite': 'k3y'});
    gateway.heard.add((
      type: 'voice_elsewhere',
      data: {'channel': _channel, 'elsewhere': _channel},
    ));
    expect(voice.state, VoiceState.idle);
    voice.takeOver();
    expect(gateway.sent.last.$2, {
      'channel': _channel,
      'invite': 'k3y',
      'take_over': true,
    });

    // The next channel is nobody's invitation.
    voice.join('lobby');
    expect(gateway.sent.last.$2, {'channel': 'lobby'});
  });
}
