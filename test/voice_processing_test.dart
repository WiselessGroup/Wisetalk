// How the microphone is cleaned (WLK-123) and which device it is (WLK-122).

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/src/rust/api/voice.dart';

void main() {
  test('the chosen device, else the default one, else none', () {
    const headset = lk.MediaDevice('headset', 'Headset', 'audiooutput', null);
    const speakers = lk.MediaDevice(
      'speakers',
      'Speakers',
      'audiooutput',
      null,
    );
    const all = [headset, speakers];
    expect(pickDevice(all, 'headset', byDefault: 'speakers'), headset);
    expect(pickDevice(all, 'unplugged', byDefault: 'speakers'), speakers);
    expect(pickDevice(all, null, byDefault: 'speakers'), speakers);
    expect(pickDevice(all, null), isNull);
    expect(pickDevice(all, 'unplugged', byDefault: 'gone'), isNull);
  });

  test('voice processing survives a restart and an update', () async {
    Future<VoiceProcessing> read(Map<String, dynamic> saved) async {
      final secrets = MemorySecrets();
      await secrets.write('preferences', jsonEncode(saved));
      final preferences = Preferences(secrets);
      await preferences.load();
      return preferences.processing;
    }

    expect(await read({}), VoiceProcessing.standard);
    expect(await read({'processing': true}), VoiceProcessing.standard);
    expect(await read({'processing': false}), VoiceProcessing.off);

    for (final how in VoiceProcessing.values) {
      final secrets = MemorySecrets();
      (Preferences(secrets)..processing = how).changed();
      await pumpEventQueue();
      final saved = jsonDecode((await secrets.read('preferences'))!);
      expect(saved['processing'], how != VoiceProcessing.off);
      expect(await read(saved as Map<String, dynamic>), how);
    }
  });
}
