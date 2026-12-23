import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/protocol.dart';

void main() {
  ChannelView view(String id, String permissions, {bool locked = false}) =>
      ChannelView.fromJson({
        'channel': {
          'id': id,
          'name': id,
          'space': null,
          'owner': null,
          'position': 0,
          'flags': {
            'auth_required': false,
            'whitelist': false,
            'hidden': false,
          },
          'audio': {'bitrate': 64000, 'stereo': false},
        },
        'locked': locked,
        'permissions': permissions,
        'participants': <dynamic>[],
      });

  test('people move only between channels we moderate', () {
    final hall = view('hall', 'VIEW | SPEAK | MODERATE');
    final lobby = view('lobby', 'VIEW | SPEAK');
    final channels = [
      hall,
      lobby,
      view('lounge', 'VIEW | MODERATE'),
      view('closed', '', locked: true),
    ];
    List<String> from(ChannelView view) => [
      for (final v in moveTargets(channels, view)) v.channel.id,
    ];
    expect(from(hall), ['lounge']);
    expect(from(lobby), isEmpty);
  });

  test('only someone whose client can follow is movable', () {
    Participant person(bool? movable) => Participant.fromJson({
      'session': 'owl',
      'account': null,
      'display_name': 'owl',
      'device': 'd',
      'public_key': 'k',
      'server_muted': false,
      'away': false,
      'movable': ?movable,
    });
    expect(person(true).movable, isTrue);
    expect(person(null).movable, isFalse);
  });
}
