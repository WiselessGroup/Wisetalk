// A slider that moves (WLK-136): saved once it rests, and no devices listed.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';

class _Counted extends MemorySecrets {
  int writes = 0;

  @override
  Future<void> write(String key, String value) {
    writes++;
    return super.write(key, value);
  }

  double get howly =>
      (jsonDecode(values['preferences']!) as Map)['howly_volume'] as double;
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  setUpAll(() async => RustLib.init());

  late _Counted secrets;
  late Preferences preferences;
  setUp(() {
    secrets = _Counted();
    preferences = Preferences(secrets);
  });

  void slide() {
    for (var step = 1; step <= 20; step++) {
      preferences.howlyVolume = step / 20;
      preferences.changed(sliding: true);
    }
  }

  testWidgets('one movement is one write, and everybody hears each step', (
    tester,
  ) async {
    var told = 0;
    preferences.addListener(() => told++);
    slide();
    expect((told, secrets.writes), (20, 0));
    await tester.pump(const Duration(milliseconds: 500));
    expect((secrets.writes, secrets.howly), (1, 1.0));
    await preferences.save();
    expect(secrets.writes, 1);
  });

  testWidgets('quitting, or another setting, does not wait', (tester) async {
    slide();
    await preferences.save();
    expect((secrets.writes, secrets.howly), (1, 1.0));
    slide();
    preferences.changed();
    await tester.pump(const Duration(seconds: 1));
    expect(secrets.writes, 2);
  });

  test('a store that is locked does not hold up quitting', () async {
    slide();
    secrets.available = false;
    await preferences.save();
  });

  test('devices are listed for a device, not for a volume', () async {
    const webrtc = MethodChannel('FlutterWebRTC.Method');
    var listed = 0;
    messenger.setMockMethodCallHandler(webrtc, (call) async {
      if (call.method != 'getSources') return null;
      listed++;
      return {'sources': <dynamic>[]};
    });
    addTearDown(() => messenger.setMockMethodCallHandler(webrtc, null));
    final gateway = Gateway(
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
    preferences.speaker = 'headset';
    final voice = Voice(gateway, preferences);
    addTearDown(() {
      voice.dispose();
      gateway.dispose();
      preferences.dispose();
    });
    await pumpEventQueue();
    listed = 0;
    slide();
    await pumpEventQueue();
    expect(listed, 0);
    preferences.speaker = 'loudspeaker';
    preferences.changed();
    await pumpEventQueue();
    expect(listed, 1);
  });
}
