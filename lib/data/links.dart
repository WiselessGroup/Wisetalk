// wisetalk: links from a server's web page: `wisetalk://add?server=<address>`
// ("Add to Client") and `wisetalk://open?server=<address>` ("Open in
// Client"). Both make that server the current one, adding it if new; when
// it can't be reached, the server list opens with its address filled in, or
// a message says so and a call goes on.
// `open` may also name a channel, `&channel=<id>`, and carry an invitation's
// key, `&invite=<key>`: the workspace joins it with the microphone off,
// after signing in if need be. Any page can open such links, so one that
// would end a call asks first.

import 'dart:async';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../src/rust/api/text.dart';
import 'address.dart';
import 'api.dart';
import 'app_window.dart';
import 'connection.dart';
import '../router.dart';
import '../ui/common.dart';
import '../ui/workspace_screen.dart';
import 'secrets.dart';
import 'servers.dart';

/// An address a link brought that the server list should show, with why it
/// couldn't be used as is.
typedef PendingAddress = ({String address, String? error});

final pendingAddressProvider =
    NotifierProvider<PendingAddressNotifier, PendingAddress?>(
      PendingAddressNotifier.new,
    );

class PendingAddressNotifier extends Notifier<PendingAddress?> {
  @override
  PendingAddress? build() => null;

  void set(PendingAddress? value) => state = value;
}

/// A channel a link leads into, on the server the link named.
typedef ChannelLink = ({Uri server, String channel, String? invite});

/// The channel to join once signed in and connected to its server.
final pendingChannelProvider =
    NotifierProvider<PendingChannelNotifier, ChannelLink?>(
      PendingChannelNotifier.new,
    );

class PendingChannelNotifier extends Notifier<ChannelLink?> {
  @override
  ChannelLink? build() => null;

  void set(ChannelLink? value) => state = value;
}

typedef ServerLink = ({Uri server, ChannelLink? channel});

final _channelId = RegExp(
  r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// What a wisetalk: link asks for; `null` when it isn't one we know. One
/// with a channel that can't be read still opens its server.
ServerLink? parseLink(Uri link) {
  if (link.scheme != 'wisetalk' || !{'add', 'open'}.contains(link.host)) {
    return null;
  }
  final query = link.queryParameters;
  final server = parseServerAddress(query['server'] ?? '');
  if (server == null) return null;
  final channel = query['channel'] ?? '';
  if (link.host != 'open' || !_channelId.hasMatch(channel)) {
    return (server: server, channel: null);
  }
  final invite = query['invite'] ?? '';
  return (
    server: server,
    channel: (
      server: server,
      channel: channel.toLowerCase(),
      invite: invite.isEmpty ? null : invite,
    ),
  );
}

/// Follows one link; what [linksProvider] does with each that comes in.
final openLinkProvider = Provider<Future<void> Function(Uri)>(
  (ref) => (link) async {
    try {
      await _open(ref, link);
    } on SecretsUnavailable {
      final context = _screen(ref);
      if (context != null && context.mounted) {
        toastOver(context, AppLocalizations.of(context).secretsUnavailable);
      }
    }
  },
);

/// Listens for links for the life of the app.
final linksProvider = Provider<void>((ref) {
  final subscription = AppLinks().uriLinkStream.listen(
    (uri) => unawaited(ref.read(openLinkProvider)(uri)),
    onError: (Object e) => debugPrint('bad wisetalk: link: $e'),
  );
  ref.onDispose(subscription.cancel);
});

BuildContext? _screen(Ref ref) =>
    ref.read(routerProvider).routerDelegate.navigatorKey.currentContext;

/// The connection with a call on it, and the call's channel.
(Connection, String)? _call(Ref ref) {
  if (!ref.exists(connectionProvider)) return null;
  final connection = ref.read(connectionProvider).value;
  final channel = connection?.voice.channel;
  return channel == null ? null : (connection!, channel);
}

/// Another server means another connection, which ends the call on this one.
Future<bool> _mayLeaveFor(Ref ref, Uri origin) async {
  if (ref.read(serversProvider).value?.current == origin) return true;
  final call = _call(ref);
  if (call == null) return true;
  final context = _screen(ref);
  if (context == null) return false;
  final (connection, channel) = call;
  return mayLeaveForLink(context, connection.gateway, channel);
}

Future<void> _open(Ref ref, Uri link) async {
  final asked = parseLink(link);
  if (asked == null) return;
  final origin = asked.server;
  // Elsewhere the second launch that carries the link brings the window up.
  if (Platform.isMacOS) unawaited(showWindow());
  final servers = ref.read(serversProvider.notifier);
  final ServerInfo info;
  try {
    // Before the question: a server that does not answer is not worth a call.
    info = await Api(origin).server();
    if (info.protocol != protocolVersion()) {
      throw const ApiException(
        0,
        "This server and this app don't speak the same version.",
      );
    }
  } on ApiException catch (e) {
    final context = _screen(ref);
    if (_call(ref) != null && context != null && context.mounted) {
      toastOver(context, e.message);
      return;
    }
    ref.read(pendingChannelProvider.notifier).set(null);
    ref.read(pendingAddressProvider.notifier).set((
      address: displayAddress(origin),
      error: e.message,
    ));
    await servers.leave();
    ref.read(routerProvider).go('/servers');
    return;
  }
  if (!await _mayLeaveFor(ref, origin)) return;
  // Whatever an earlier link still waited for, this one is the person's last
  // word.
  final pending = ref.read(pendingChannelProvider.notifier)..set(null);
  await servers.add(
    SavedServer(
      origin: origin,
      name: info.branding.community ?? displayAddress(origin),
    ),
  );
  pending.set(asked.channel);
  // On to signing in there, or straight in with a session kept from before.
  ref.read(routerProvider).go('/');
}
