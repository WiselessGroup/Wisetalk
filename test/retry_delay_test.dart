import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/gateway.dart';

void main() {
  test('a retry comes in the upper half of a delay that doubles', () {
    final random = Random(1);
    for (final (failures, most) in [
      (0, 1000),
      (1, 2000),
      (4, 16000),
      (5, 30000),
      (1000, 30000),
    ]) {
      final delays = {
        for (var i = 0; i < 200; i++)
          retryDelay(failures, random).inMilliseconds,
      };
      expect(delays.reduce(min), inInclusiveRange(most ~/ 2, most * 0.55));
      expect(delays.reduce(max), inInclusiveRange(most * 0.95, most));
    }
  });
}
