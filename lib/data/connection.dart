// The live connection to the current server while signed in: the gateway,
// and voice and chats on top of it. Made when a session starts, closed when
// it ends.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat.dart';
import 'device.dart';
import 'game_table.dart';
import 'gateway.dart';
import 'global_shortcuts.dart';
import 'picture_in_picture.dart';
import 'preferences.dart';
import 'servers.dart';
import 'session.dart';
import 'trust.dart';
import 'voice.dart';

class Connection {
  const Connection(this.gateway, this.voice, this.chats, this.pip, this.table);

  final Gateway gateway;
  final Voice voice;
  final Chats chats;
  final PictureInPicture pip;
  final GameTable table;
}

final connectionProvider = FutureProvider<Connection?>((ref) async {
  final session = await ref.watch(sessionProvider.future);
  if (session == null) return null;
  final device = await localDevice(
    ref.read(secretsProvider),
    session.server.origin,
    account: session.me.id,
  );
  final gateway = Gateway(session, device)
    ..onMe = (me) =>
        unawaited(ref.read(sessionProvider.notifier).remember(session, me));
  final trust = KeyWatch(
    ref.read(secretsProvider),
    session.server.origin,
    session.api.server().then((info) => info.guestsOpen),
  );
  final voice = Voice(gateway, ref.read(preferencesProvider), trust: trust);
  final shortcuts = GlobalShortcuts(voice, ref.read(preferencesProvider));
  final chats = Chats(gateway, device, account: session.me.id, trust: trust);
  final pip = PictureInPicture(voice);
  final table = GameTable(gateway, voice);
  void signedOut() {
    if (gateway.mustSignIn) {
      gateway.removeListener(signedOut);
      // Not while the gateway is still telling its listeners.
      scheduleMicrotask(
        () => ref.read(sessionProvider.notifier).endedBy(gateway.ended!),
      );
    }
  }

  Future<void> deviceRefused() async {
    if (!gateway.deviceRefused) return;
    gateway.removeListener(deviceRefused);
    try {
      await newDevice(
        ref.read(secretsProvider),
        session.server.origin,
        session.me.id!,
      );
    } catch (error) {
      // The next try would read the refused one again: leave it at the
      // server's answer, which the channel list shows.
      debugPrint('cannot store a new device key: $error');
      return;
    }
    if (ref.mounted) ref.invalidateSelf();
  }

  final language = ref.read(preferencesProvider).language
    ..addListener(gateway.tellLanguage);
  gateway.addListener(signedOut);
  gateway.addListener(deviceRefused);
  ref.onDispose(() {
    language.removeListener(gateway.tellLanguage);
    pip.dispose();
    chats.dispose();
    shortcuts.dispose();
    table.dispose();
    voice.dispose();
    trust.dispose();
    gateway.dispose();
  });
  unawaited(gateway.connect());
  return Connection(gateway, voice, chats, pip, table);
});
