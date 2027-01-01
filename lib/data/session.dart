// The session on the current server: its token, kept in [Secrets], and who
// it belongs to. Signed out (`null`) until someone signs in there.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'secrets.dart';
import 'servers.dart';

class Session {
  Session({required this.server, required this.me, required this.token});

  final SavedServer server;

  /// As the server said last: a start takes what it said the time before, and
  /// [Gateway] asks again.
  Me me;
  final String token;

  /// One for the session, which keeps its connections open between requests.
  late final Api api = Api(server.origin, token: token);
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
    final ref = this.ref;
    final secrets = ref.read(secretsProvider);
    await ref.read(serversProvider.future);
    // Only switching servers starts over, not renaming one. Not selectAsync:
    // it tells of a switch late, when a new session may have started already.
    final origin = ref.watch(serversProvider.select((s) => s.value?.current));
    if (origin == null) return null;
    final server = ref.read(serversProvider).value?.currentServer;
    final token = await secrets.read(tokenKey(origin));
    if (server == null || token == null) return null;
    var me = _parse(await secrets.read(meKey(origin)));
    if (me == null) {
      // Signed in with a version before 2.3, which did not keep it.
      final api = Api(origin, token: token);
      try {
        me = await api.me();
      } on ApiException catch (error) {
        if (!error.endsSession) rethrow;
        await secrets.delete(tokenKey(origin));
        return null;
      } finally {
        api.close();
      }
    }
    final session = Session(server: server, me: me, token: token);
    if (ref.mounted) ref.onDispose(session.api.close);
    return session;
  }

  static Me? _parse(String? saved) {
    if (saved == null) return null;
    try {
      return Me.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('ignoring an unreadable account: $e');
      return null;
    }
  }

  void _become(Session? session) {
    state.value?.api.close();
    if (session != null) ref.onDispose(session.api.close);
    state = AsyncData(session);
  }

  /// Keeps a new session on the current server.
  Future<void> start(SavedServer server, SignedIn signedIn) async {
    final secrets = ref.read(secretsProvider);
    await secrets.write(tokenKey(server.origin), signedIn.token);
    await secrets.write(meKey(server.origin), jsonEncode(signedIn.me));
    await ref
        .read(serversProvider.notifier)
        .remember(server.origin, signedIn.me.displayName);
    _become(Session(server: server, me: signedIn.me, token: signedIn.token));
  }

  /// What the server says now of who is signed in, for the next start.
  Future<void> remember(Session session, Me me) async {
    if (state.value != session) return;
    final saved = jsonEncode(me);
    if (saved == jsonEncode(session.me)) return;
    final other = me.id != session.me.id;
    session.me = me;
    try {
      await ref
          .read(secretsProvider)
          .write(meKey(session.server.origin), saved);
    } on SecretsUnavailable catch (e) {
      debugPrint('cannot save the account: $e');
    }
    // Merged into another account, which has devices of its own.
    if (other && state.value == session) {
      _become(Session(server: session.server, me: me, token: session.token));
    }
  }

  Future<void> _forget(Uri origin) async {
    final secrets = ref.read(secretsProvider);
    await secrets.delete(tokenKey(origin));
    await secrets.delete(meKey(origin));
  }

  /// The server ended the session: forget it here and say [reason] at
  /// signing in.
  Future<void> endedBy(String reason) async {
    final session = state.value;
    if (session == null) return;
    await _forget(session.server.origin);
    ref.read(signedOutReasonProvider.notifier).set(reason);
    _become(null);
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
    final origin = session.server.origin;
    await _forget(origin);
    if (!ended &&
        await ref.read(secretsProvider).read(tokenKey(origin)) != null) {
      throw const SecretsUnavailable('the token is still there');
    }
    _become(null);
  }
}
