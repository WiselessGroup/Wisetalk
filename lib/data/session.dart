// The session on the current server: its token, kept in [Secrets], and who
// it belongs to. Signed out (`null`) until someone signs in there.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;

import 'api.dart';
import 'secrets.dart';
import 'servers.dart';

class Session {
  const Session({required this.server, required this.me, required this.token});

  final SavedServer server;
  final Me me;
  final String token;

  Api get api => Api(server.origin, token: token);
}

/// Why the last session here ended without the person signing out, for the
/// sign-in screen to say once.
final signedOutReasonProvider =
    NotifierProvider<SignedOutReasonNotifier, String?>(
      SignedOutReasonNotifier.new,
    );

class SignedOutReasonNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, Session?>(
  SessionNotifier.new,
);

class SessionNotifier extends AsyncNotifier<Session?> {
  @override
  Future<Session?> build() async {
    // Only switching servers starts over, not renaming one.
    final Uri? origin;
    try {
      origin = await ref.watch(serversProvider.selectAsync((s) => s.current));
    } on ProviderException catch (error) {
      // selectAsync wraps what failed; the screens look for the error itself.
      Error.throwWithStackTrace(error.exception, error.stackTrace);
    }
    if (origin == null) return null;
    final server = (await ref.read(serversProvider.future)).currentServer;
    final token = await ref.read(secretsProvider).read(tokenKey(origin));
    if (server == null || token == null) return null;
    try {
      final me = await Api(origin, token: token).me();
      return Session(server: server, me: me, token: token);
    } on ApiException catch (error) {
      if (!error.unauthorized && error.status != 403) rethrow;
      // Signed out elsewhere, expired, or banned: sign in again.
      await ref.read(secretsProvider).delete(tokenKey(origin));
      return null;
    }
  }

  /// Keeps a new session on the current server.
  Future<void> start(SavedServer server, SignedIn signedIn) async {
    await ref
        .read(secretsProvider)
        .write(tokenKey(server.origin), signedIn.token);
    await ref
        .read(serversProvider.notifier)
        .remember(server.origin, signedIn.me.displayName);
    state = AsyncData(
      Session(server: server, me: signedIn.me, token: signedIn.token),
    );
  }

  /// The server ended the session: forget it here and say [reason] at
  /// signing in.
  Future<void> endedBy(String reason) async {
    final session = state.value;
    if (session == null) return;
    await ref.read(secretsProvider).delete(tokenKey(session.server.origin));
    ref.read(signedOutReasonProvider.notifier).set(reason);
    state = const AsyncData(null);
  }

  /// Throws [SecretsUnavailable] and stays signed in when the token neither
  /// ended on the server nor went from the store: it would sign in again at
  /// the next start.
  Future<void> signOut() async {
    final session = state.value;
    if (session == null) return;
    var ended = true;
    try {
      await session.api.signOut();
    } on ApiException catch (error) {
      ended = error.unauthorized;
    }
    final secrets = ref.read(secretsProvider);
    final key = tokenKey(session.server.origin);
    await secrets.delete(key);
    if (!ended && await secrets.read(key) != null) {
      throw const SecretsUnavailable('the token is still there');
    }
    state = const AsyncData(null);
  }
}
