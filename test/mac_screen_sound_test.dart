import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/voice.dart';

void main() {
  test('a screen share carries sound from macOS 13 on', () {
    expect(recordsMacSound('Version 12.7.6 (Build 21H1320)'), isFalse);
    expect(recordsMacSound('Version 13.0 (Build 22A380)'), isTrue);
    expect(recordsMacSound('Version 26.1 (Build 25B78)'), isTrue);
    expect(recordsMacSound(''), isFalse);
  });
}
