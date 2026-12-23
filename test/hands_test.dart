import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/protocol.dart';

void main() {
  Participant person(String session, [int? raisedAt]) => Participant.fromJson({
    'session': session,
    'account': null,
    'display_name': session,
    'device': 'd',
    'public_key': 'k',
    'server_muted': false,
    'away': false,
    'hand_raised_at': ?raisedAt,
  });
  List<String> order(List<Participant> people) => [
    for (final p in handsFirst(people)) p.session,
  ];

  test('raised hands come on top in the order they went up', () {
    expect(
      order([
        person('d'),
        person('late', 20),
        person('a'),
        person('early', 10),
      ]),
      ['early', 'late', 'd', 'a'],
    );
  });

  test('hands raised at the same moment are in one order for everyone', () {
    expect(order([person('b', 10), person('a', 10)]), ['a', 'b']);
    expect(order([person('a', 10), person('b', 10)]), ['a', 'b']);
  });
}
