// The device tests in Settings: the level's scale, and that they give way
// to a call.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/mic_check.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/src/rust/api/voice.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/device_tests.dart';

class _Voice extends Fake with ChangeNotifier implements Voice {
  @override
  String? channel;

  void enter(String id) {
    channel = id;
    notifyListeners();
  }
}

Uint8List _pcm(int sample) {
  final bytes = ByteData(960);
  for (var i = 0; i < 480; i++) {
    bytes.setInt16(i * 2, sample, Endian.little);
  }
  return bytes.buffer.asUint8List();
}

void main() {
  test('loudness goes from silence to full scale in decibels', () {
    expect(loudness(_pcm(0)), 0);
    expect(loudness(_pcm(16)), 0);
    expect(loudness(_pcm(1036)), closeTo(0.5, 0.01));
    expect(loudness(_pcm(-32768)), 1);
    expect(loudness(Uint8List(0)), 0);
  });

  testWidgets('a call takes the place of the tests', (tester) async {
    final voice = _Voice();
    addTearDown(voice.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DeviceTests(
            voice: voice,
            microphone: null,
            processing: VoiceProcessing.standard,
            speaker: null,
            camera: null,
            onAllowed: () {},
          ),
        ),
      ),
    );
    expect(find.text('Test Microphone'), findsOneWidget);
    expect(find.text('Play Test Sound'), findsOneWidget);
    expect(find.text('Test Camera'), findsOneWidget);
    // Nothing to record before the microphone is on.
    expect(find.text('Record 5 Seconds and Listen'), findsNothing);

    voice.enter('lobby');
    await tester.pump();
    expect(find.text('Test Microphone'), findsNothing);
    expect(find.textContaining('Leave the call'), findsOneWidget);
  });
}
