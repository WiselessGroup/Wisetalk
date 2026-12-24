import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/main.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

void main() {
  setUpAll(() async => RustLib.init());

  test('removing a server forgets its token and device key', () async {
    final secrets = MemorySecrets();
    final container = ProviderContainer(
      overrides: [secretsProvider.overrideWithValue(secrets)],
    );
    addTearDown(container.dispose);
    final servers = container.read(serversProvider.notifier);
    await container.read(serversProvider.future);
    final a = Uri.parse('https://a.example');
    final b = Uri.parse('https://b.example');
    await servers.add(SavedServer(origin: a, name: 'A'));
    await servers.add(SavedServer(origin: b, name: 'B'));
    await secrets.write(tokenKey(a), 'token-a');
    await secrets.write(deviceKey(a), 'device-a');
    expect(container.read(serversProvider).value!.current, b);

    await servers.remove(a);
    final now = container.read(serversProvider).value!;
    expect(now.list.map((s) => s.name), ['B']);
    expect(now.current, b);
    expect(secrets.values.containsKey(tokenKey(a)), isFalse);
    expect(secrets.values.containsKey(deviceKey(a)), isFalse);
  });

  test('a session the server ended goes back to signing in', () async {
    final secrets = MemorySecrets();
    final container = ProviderContainer(
      overrides: [secretsProvider.overrideWithValue(secrets)],
    );
    addTearDown(container.dispose);
    await container.read(serversProvider.future);
    final server = SavedServer(
      origin: Uri.parse('https://a.example'),
      name: 'A',
    );
    await container.read(serversProvider.notifier).add(server);
    await container.read(sessionProvider.future);
    final session = container.read(sessionProvider.notifier);
    await session.start(
      server,
      const SignedIn(
        token: 'token-a',
        me: Me(displayName: 'owl', id: 'owl'),
      ),
    );

    await session.endedBy('Signed out by the provider.');
    expect(container.read(sessionProvider).value, isNull);
    expect(secrets.values.containsKey(tokenKey(server.origin)), isFalse);
    expect(
      container.read(signedOutReasonProvider),
      'Signed out by the provider.',
    );
    expect(container.read(serversProvider).value!.current, server.origin);
  });

  testWidgets('a first start asks for a server, with nothing filled in', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [secretsProvider.overrideWithValue(MemorySecrets())],
        child: const WisetalkApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Which server is your community on?'), findsOneWidget);
    expect(find.text('talk.wiseless.net'), findsNothing);
  });

  testWidgets('a locked key store is said, and asked again on demand', (
    tester,
  ) async {
    final secrets = MemorySecrets()..available = false;
    await tester.pumpWidget(
      ProviderScope(
        retry: retryUnlessLocked,
        overrides: [secretsProvider.overrideWithValue(secrets)],
        child: const WisetalkApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('password storage'), findsOneWidget);
    expect(find.text('Which server is your community on?'), findsNothing);
    expect(secrets.values, isEmpty);

    secrets.available = true;
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Which server is your community on?'), findsOneWidget);
  });
}
