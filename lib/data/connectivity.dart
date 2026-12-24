// Whether there is a network, on a Linux without NetworkManager. The plugin
// asks NetworkManager alone, and LiveKit asks the plugin before every call:
// with systemd-networkd no call would start, and with no system bus at all
// the question is never answered.

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class LinuxConnectivity extends ConnectivityPlusLinuxPlugin {
  /// Null where nobody can tell. In a zone of its own: without a system bus
  /// the error reaches nobody who waits for the answer.
  Future<List<ConnectivityResult>?> _ask() {
    final answer = Completer<List<ConnectivityResult>?>();
    void tell(List<ConnectivityResult>? known) {
      if (!answer.isCompleted) answer.complete(known);
    }

    runZonedGuarded(
      () async => tell(await super.checkConnectivity()),
      (_, _) => tell(null),
    );
    return answer.future.timeout(
      const Duration(seconds: 1),
      onTimeout: () => null,
    );
  }

  /// Not known is taken for connected: the call itself finds out.
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async =>
      await _ask() ?? const [ConnectivityResult.other];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      Stream.fromFuture(_ask()).asyncExpand(
        (known) => known == null
            ? const Stream<List<ConnectivityResult>>.empty()
            : super.onConnectivityChanged,
      );
}
