import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/updates.dart';

void main() {
  test('compares versions part by part', () {
    expect(isNewer('0.2.0', '0.1.9'), isTrue);
    expect(isNewer('0.10.0', '0.9.0'), isTrue);
    expect(isNewer('1.0.0', '1.0.0'), isFalse);
    expect(isNewer('0.1.0', '0.1.1'), isFalse);
  });

  test('a finished version comes after its own prereleases', () {
    expect(isNewer('1.0.0', '1.0.0-rc1'), isTrue);
    expect(isNewer('1.0.0', '1.0.0-rc.2'), isTrue);
    expect(isNewer('1.0.1', '1.0.0-rc.2'), isTrue);
    expect(isNewer('0.9.0', '1.0.0-rc.1'), isFalse);
  });

  test('a prerelease never replaces a finished version', () {
    expect(isNewer('1.0.0-rc2', '1.0.0'), isFalse);
    expect(isNewer('1.1.0-rc.1', '1.0.0'), isFalse);
  });

  test('prereleases follow one another by number', () {
    expect(isNewer('1.0.0-rc.2', '1.0.0-rc.1'), isTrue);
    expect(isNewer('1.0.0-rc.10', '1.0.0-rc.9'), isTrue);
    expect(isNewer('1.0.0-rc.1', '1.0.0-rc.1'), isFalse);
    expect(isNewer('1.0.0-rc.1', '1.0.0-beta.4'), isTrue);
    expect(isNewer('1.0.0-rc.1.1', '1.0.0-rc.1'), isTrue);
    expect(isNewer('1.0.0-rc', '1.0.0-1'), isTrue);
  });
}
