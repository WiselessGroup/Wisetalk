// This device's key pair on one server, made in Rust (wisetalk-core). Each
// account keeps its own in the system's secret store, so the fingerprint
// others see stays the same; a guest gets a fresh one per session, as in the
// web client.

import 'dart:convert';
import 'dart:math';

import '../src/rust/api/device.dart';
import 'secrets.dart';
import 'servers.dart';

class LocalDevice {
  const LocalDevice(this.id, this.keys);

  final String id;
  final Device keys;
}

/// The device of [account] on a server; `null` is a guest. Throws
/// [SecretsUnavailable] rather than make one that won't be the same next time.
Future<LocalDevice> localDevice(
  Secrets secrets,
  Uri origin, {
  required String? account,
}) async {
  if (account == null) return LocalDevice(randomUuid(), Device.generate());
  final kept = await _kept(secrets, origin);
  try {
    // Up to 0.10 the app kept one device for whoever signed in, and it stays
    // with the account it was first used for. Anyone else the server refuses
    // it, and [newDevice] follows.
    final own = _accounts(kept)[account] ?? kept;
    return LocalDevice(
      own['id'] as String,
      Device.fromSecret(secret: base64Decode(own['secret'] as String)),
    );
  } catch (_) {
    // None yet, or damaged: make a new one, chat keys are asked for again.
  }
  final device = LocalDevice(randomUuid(), Device.generate());
  await _keep(secrets, origin, account, device);
  return device;
}

/// Replaces a device the server refused [account]; throws when the new one
/// cannot be stored.
Future<void> newDevice(Secrets secrets, Uri origin, String account) => _keep(
  secrets,
  origin,
  account,
  LocalDevice(randomUuid(), Device.generate()),
);

Future<void> _keep(
  Secrets secrets,
  Uri origin,
  String account,
  LocalDevice device,
) async {
  final kept = await _kept(secrets, origin);
  final own = {
    'id': device.id,
    'secret': base64Encode(device.keys.secretBytes()),
  };
  await secrets.write(
    deviceKey(origin),
    jsonEncode({
      ...kept,
      'accounts': {..._accounts(kept), account: own},
    }),
  );
}

Map<String, dynamic> _accounts(Map<String, dynamic> kept) =>
    kept['accounts'] as Map<String, dynamic>? ?? const {};

Future<Map<String, dynamic>> _kept(Secrets secrets, Uri origin) async {
  final stored = await secrets.read(deviceKey(origin)) ?? '{}';
  try {
    return jsonDecode(stored) as Map<String, dynamic>;
  } catch (_) {
    return {};
  }
}

/// A random UUID (version 4): device and picture ids, not secrets.
String randomUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}
