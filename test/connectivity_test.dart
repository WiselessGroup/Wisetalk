import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/connectivity.dart';

void main() {
  test('without NetworkManager a call may still start', () async {
    final network = LinuxConnectivity()
      ..createClient = () => throw StateError('no such service');
    expect(await network.checkConnectivity(), [ConnectivityResult.other]);
    expect(await network.onConnectivityChanged.toList(), isEmpty);
  });
}
