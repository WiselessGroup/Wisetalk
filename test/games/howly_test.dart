import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/data/howly/captions.dart';
import 'package:wisetalk/data/howly/howly.dart';
import 'package:wisetalk/data/howly/moments.dart';
import 'package:wisetalk/data/sounds.dart';
import 'package:wisetalk/data/voice.dart';

import 'world.dart';

// The web client's lib/games/howly/howly.spec.ts has the same table: both must
// say the same.

const _ids = ['a', 'b', 'c', 'd', 'e'];

List<Json> _players({String? gone}) => [
  for (final id in _ids)
    {
      'id': id,
      'session': id,
      'name': id,
      'wins': 0,
      if (id == gone) 'gone': true,
    },
];

const Json _word = {'name': 'Kettle'};

Json _view(String game, Json stage) => {
  'id': 'game',
  'revision': 1,
  'opened_by': 'a',
  'round': 2,
  'setup': {'game': game, 'preset': 'x'},
  'players': _players(),
  'now': 0,
  'stage': stage,
};

Json _lobby(String game, [Json more = const {}]) => {
  ..._view(game, {'stage': 'lobby'}),
  ...more,
};
Json _spy(Json phase, [List<String> accused = const []]) => _view('spy', {
  'stage': 'spy',
  'spies': 1,
  'accused': accused,
  'phase': phase,
});
Json _mafia(Json phase, {bool doctor = true}) => _view('mafia', {
  'stage': 'mafia',
  'mafia': 1,
  'commissioner': true,
  'doctor': doctor,
  'fallen': <Json>[],
  'phase': phase,
});
Json _who(Json phase, [int questions = 0, int places = 0, int gaveUp = 0]) =>
    _view('who_am_i', {
      'stage': 'who_am_i',
      'characters': <Json>[],
      'standings': [
        for (final (i, id) in _ids.indexed)
          {
            'player': id,
            'questions': i > 0 ? 0 : questions,
            if (i < places) 'place': i + 1,
            'gave_up': i >= 5 - gaveUp,
          },
      ],
      'phase': phase,
    });

Json _hints([String turn = 'a', int circle = 1]) =>
    _spy({'phase': 'hints', 'turn': turn, 'circle': circle});
final _accusation = _spy(
  {
    'phase': 'accusation',
    'by': 'a',
    'suspect': 'b',
    'voted': ['a'],
    'clock_left': 1,
  },
  ['a'],
);
final _judging = _spy({
  'phase': 'judging',
  'spy': 'a',
  'guess': 'x',
  'voted': <String>[],
});
final _lastVote = _spy({'phase': 'last_vote', 'voted': <String>[]});
Json _spyEnd(String winner) => _spy({
  'phase': 'finished',
  'winner': winner,
  'why': {'why': 'no_verdict'},
  'spies': ['b'],
  'word': _word,
});
final _cards = _mafia({'phase': 'cards', 'ready': <String>[]});
Json _night(int day, {bool doctor = true}) =>
    _mafia({'phase': 'night', 'day': day, 'meeting': day == 1}, doctor: doctor);
Json _day([String? killed]) =>
    _mafia({'phase': 'day', 'day': 2, 'killed': killed, 'ready': <String>[]});
Json _vote([List<String>? among]) =>
    _mafia({'phase': 'vote', 'day': 2, 'among': among, 'voted': <String>[]});
Json _verdict([String? out, Json more = const {}]) => _mafia({
  'phase': 'verdict',
  'day': 2,
  'out': out,
  'votes': <Json>[],
  ...more,
});
Json _mafiaEnd(String winner) =>
    _mafia({'phase': 'finished', 'winner': winner, 'roles': <Json>[]});
Json _asks(
  String turn, [
  Json more = const {},
  int questions = 0,
  int places = 0,
  int gaveUp = 0,
]) => _who(
  {'phase': 'questions', 'turn': turn, 'answers': <Json>[], ...more},
  questions,
  places,
  gaveUp,
);
final _choosing = _who({'phase': 'choosing', 'ready': <String>[]});
const Json _wrong = {'player': 'a', 'answer': 'no', 'guess': 'Yoda'};
Json _without(Json game) => {...game, 'players': _players(gone: 'e')};

/// From one view to the next, and what she says to it.
final _table = <(String, Json?, Json?, List<String>)>[
  ('a table opens', null, _lobby('mafia', {'round': 0}), ['mafia.table_opens']),
  (
    'another table',
    _lobby('spy', {'id': 'old'}),
    _lobby('spy', {'round': 0}),
    ['spy.table_opens'],
  ),
  ('a lobby between rounds, just seen', null, _lobby('spy'), []),
  ('a round, just seen', null, _night(2), []),
  (
    'somebody sat down',
    _lobby('spy', {'players': <Json>[]}),
    _lobby('spy'),
    [],
  ),
  ('again', _spyEnd('town'), _lobby('spy'), ['any.play_again']),
  ('cleared in the lobby', _lobby('spy'), null, ['any.goodbye']),
  ('cleared in a round', _night(2), null, ['any.called_off']),
  ('nothing there', null, null, []),

  ('spy: dealt', _lobby('spy'), _hints(), ['spy.deal', 'spy.hints_begin']),
  ('spy: the next one', _hints(), _hints('b'), []),
  ('spy: around the table', _hints(), _hints('b', 2), ['spy.next_circle']),
  ('spy: accused', _hints(), _accusation, ['spy.accusation']),
  ('spy: let go', _accusation, _hints(), ['spy.vote_failed']),
  (
    'spy: the suspect left',
    _accusation,
    _without(_hints()),
    ['any.player_left'],
  ),
  ('spy: a guess', _hints(), _judging, ['spy.spy_guesses', 'spy.others_judge']),
  ('spy: time', _hints(), _lastVote, ['spy.last_vote']),
  ('spy: caught', _accusation, _spyEnd('town'), ['spy.town_wins']),
  ('spy: away', _judging, _spyEnd('hidden'), ['spy.spies_win']),
  (
    'spy: called off',
    _hints(),
    _without(_spyEnd('nobody')),
    ['spy.nobody_wins'],
  ),

  ('mafia: dealt', _lobby('mafia'), _cards, ['mafia.cards_dealt']),
  ('mafia: meets', _cards, _night(1), ['mafia.first_night']),
  ('mafia: night', _verdict('b'), _night(2), ['mafia.night_falls']),
  (
    'mafia: no doctor',
    _verdict('b'),
    _night(2, doctor: false),
    ['mafia.night_falls_plain'],
  ),
  (
    'mafia: a quiet dawn',
    _night(2),
    _day(),
    ['mafia.dawn_nobody_died', 'mafia.discussion_begins'],
  ),
  (
    'mafia: a sad dawn',
    _night(2),
    _day('b'),
    ['mafia.dawn_somebody_died', 'mafia.discussion_begins'],
  ),
  ('mafia: vote', _day(), _vote(), ['mafia.vote_begins']),
  ('mafia: a tie', _vote(), _vote(['a', 'b']), ['mafia.tie_revote']),
  (
    'mafia: out',
    _vote(),
    _verdict('b'),
    ['mafia.votes_counted', 'mafia.voted_out'],
  ),
  (
    'mafia: nobody',
    _vote(),
    _verdict(),
    ['mafia.votes_counted', 'mafia.nobody_voted_out'],
  ),
  (
    'mafia: shown',
    _verdict('b', {'choosing': true}),
    _verdict('b', {'role': 'doctor'}),
    ['mafia.role_shown'],
  ),
  (
    'mafia: hidden',
    _verdict('b', {'choosing': true}),
    _verdict('b'),
    ['mafia.role_hidden'],
  ),
  (
    'mafia: no choice',
    _verdict('b', {'choosing': true}),
    _night(3),
    ['mafia.night_falls'],
  ),
  ('mafia: left at night', _night(2), _without(_night(2)), ['any.player_left']),
  ('mafia: town', _verdict('b'), _mafiaEnd('town'), ['mafia.town_wins']),
  ('mafia: mafia', _night(2), _mafiaEnd('hidden'), ['mafia.mafia_wins']),
  ('mafia: draw', _verdict(), _mafiaEnd('nobody'), ['mafia.draw']),

  (
    'who: the first round',
    _lobby('who_am_i', {'round': 0}),
    {..._choosing, 'round': 1},
    ['any.starting', 'who_am_i.choosing'],
  ),
  (
    'who: drawn',
    _lobby('who_am_i'),
    _asks('a'),
    ['who_am_i.dealt_random', 'who_am_i.questions_begin'],
  ),
  ('who: picked', _choosing, _asks('a'), ['who_am_i.questions_begin']),
  ('who: two were asked', _asks('a', {}, 1), _asks('b', {}, 2), []),
  (
    'who: three, no',
    _asks('a', {}, 2),
    _asks('b', {}, 3),
    ['who_am_i.next_turn'],
  ),
  (
    'who: three, yes',
    _asks('a', {}, 2),
    _asks('a', {}, 3),
    ['who_am_i.yes_streak'],
  ),
  ('who: passed', _asks('a', {}, 3), _asks('b', {}, 3), []),
  (
    'who: wrong',
    _asks('a'),
    _asks('b', {'last': _wrong}),
    ['who_am_i.wrong_guess'],
  ),
  (
    'who: an answer after a wrong guess',
    _asks('b', {'last': _wrong}),
    _asks('b', {
      'last': _wrong,
      'answers': [
        {'by': 'c', 'answer': 'yes'},
      ],
    }),
    [],
  ),
  (
    'who: judged',
    _asks('a'),
    _who({'phase': 'judging', 'turn': 'a', 'guess': 'x', 'voted': <String>[]}),
    ['who_am_i.others_judge'],
  ),
  ('who: right', _asks('a'), _asks('b', {}, 0, 1), ['who_am_i.guessed_right']),
  ('who: gave up', _asks('a'), _asks('b', {}, 0, 0, 1), ['who_am_i.surrender']),
  (
    'who: one left',
    _asks('d', {}, 0, 3),
    _asks('e', {'left': 3}, 0, 4),
    ['who_am_i.guessed_right', 'who_am_i.last_one_left'],
  ),
  (
    'who: two questions left',
    _asks('e', {'left': 3}, 1, 4),
    _asks('e', {'left': 2}, 2, 4),
    [],
  ),
  (
    'who: over',
    _asks('e', {'left': 1}, 0, 4),
    _who({'phase': 'finished'}, 0, 5),
    ['who_am_i.guessed_right', 'who_am_i.finish'],
  ),
];

GameView? _read(Json? view) => view == null ? null : GameView.fromJson(view);

List<String> _said(Json? before, Json? after) => [
  for (final line in momentsOf(_read(before), _read(after))) line.moment,
];

/// Everything a view tells one person and not another.
Json? _asSeenBy(Json? game, String? you, {required bool spy}) {
  if (game == null) return null;
  final stage = {...game['stage'] as Json};
  final phase = {...?stage['phase'] as Json?};
  if (you != null) {
    switch (stage['stage']) {
      case 'spy':
        stage['card'] = spy ? {'card': 'spy'} : {'card': 'word', 'word': _word};
      case 'mafia':
        stage.addAll({
          'role': spy ? 'mafia' : 'civilian',
          'hush': true,
          'your_pick': 'b',
          if (spy) ...{
            'team': ['b'],
            'team_picks': [
              {'by': 'b', 'against': 'c'},
            ],
            'checks': [
              {'player': 'b', 'mafia': true},
            ],
            'not_again': 'c',
          },
        });
      case 'who_am_i':
        stage['characters'] = [
          {'player': 'b', 'character': _word},
        ];
    }
    if (phase['phase'] case 'vote' || 'last_vote') phase['your_vote'] = 'b';
    if (phase['phase'] case 'accusation' || 'judging') {
      phase['your_vote'] = true;
    }
    if (phase['phase'] == 'choosing') {
      phase.addAll({'your_target': 'c', 'your_choice': _word});
    }
  }
  return {
    ...game,
    'you': you,
    'revision': you == null ? 1 : 40,
    'stage': {...stage, if (phase.isNotEmpty) 'phase': phase},
  };
}

Map<String, String> _lines(String language) => (jsonDecode(
  File('assets/howly/lines/$language.json').readAsStringSync(),
) as Json).cast();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the lines and recordings are the ones she can choose from', () {
    final ids = {
      for (final MapEntry(:key, :value) in variants.entries)
        for (var n = 1; n <= value; n++) '$key.$n',
    };
    for (final language in [
      'en', 'ru', 'zh_Hant', 'ja', 'pt', 'de', 'fr', 'es', //
    ]) {
      expect(_lines(language).keys.toSet(), ids, reason: language);
    }
    for (final tongue in tongues) {
      expect(
        {
          for (final file in Directory('assets/howly/$tongue').listSync())
            file.uri.pathSegments.last,
        },
        {for (final id in ids) '$id.ogg'},
        reason: tongue,
      );
    }
  });

  group('she says', () {
    for (final (name, before, after, moments) in _table) {
      test(name, () {
        expect(_said(before, after), moments);
        if (after != null) {
          expect(_said(after, {...after, 'revision': 9}), isEmpty);
        }
      });
      test('the same to everybody: $name', () {
        List<Object> lines(String? you, {required bool spy}) => [
          for (final line in momentsOf(
            _read(_asSeenBy(before, you, spy: spy)),
            _read(_asSeenBy(after, you, spy: spy)),
          ))
            (lineId('game', line), line.wait),
        ];
        final watcher = lines(null, spy: false);
        for (final id in _ids) {
          for (final spy in [true, false]) {
            expect(lines(id, spy: spy), watcher);
          }
        }
      });
    }

    test('the variant the web client says', () {
      for (final (game, moment, n, id) in [
        ('9f1c', 'mafia.night_falls', 2, 'mafia.night_falls.1'),
        ('9f1c', 'mafia.night_falls', 3, 'mafia.night_falls.2'),
        ('9f1c', 'mafia.night_falls', 7, 'mafia.night_falls.6'),
        ('9f1c', 'spy.deal', 1, 'spy.deal.2'),
        ('0b7e', 'spy.deal', 1, 'spy.deal.3'),
      ]) {
        expect(lineId(game, Line(moment, n)), id);
      }
    });
  });

  test('time is called where it runs out for everybody', () {
    String? call(Json game, int seconds) =>
        reminderOf(_read({...game, 'deadline': seconds * 1000})!)?.line.moment;
    expect(call(_day(), 180), 'any.one_minute_left');
    expect(call(_hints(), 300), 'any.one_minute_left');
    expect(call(_hints(), 61), isNull);
    expect(call(_vote(), 30), 'any.ten_seconds_left');
    expect(call(_lastVote, 30), 'any.ten_seconds_left');
    expect(call(_choosing, 90), 'any.ten_seconds_left');
    expect(call(_vote(), 15), isNull);
    expect(call(_night(2), 30), isNull);
    expect(call(_asks('a'), 90), isNull);
    expect(reminderOf(_read(_day())!), isNull);
  });

  test('a remark comes only while nobody votes or sleeps', () {
    String? idle(Json game) => idleOf(_read(game)!, 0)?.moment;
    expect(
      idle(_lobby('spy', {'players': <Json>[]})),
      'any.not_enough_players',
    );
    expect(idle(_lobby('spy')), isNull);
    expect(idle(_hints()), 'spy.idle');
    expect(idle(_asks('a')), 'who_am_i.idle');
    expect(idle({..._day(), 'deadline': 60000}), isNull);
    for (final game in [
      _vote(), _night(2), _accusation, _judging, _mafiaEnd('town'), //
    ]) {
      expect(idle(game), isNull);
    }
  });

  test('a line is cut into what can be read at a glance', () {
    expect(captionsOf(_lines('en')['mafia.night_falls.3']!), [
      'Hush now. The moon is over the rooftops. Mafia, commissioner, doctor,',
      'go about your work, and let the town sleep.',
    ]);
    expect(captionsOf('Ten seconds.'), ['Ten seconds.']);
    for (final line in _lines('ja').values) {
      expect(captionsOf(line).join(), line);
    }
    for (final line in _lines('ru').values) {
      expect(captionsOf(line).join(' '), line);
    }
  });

  group('Howly', () {
    late FakeVoice voice;
    late Howly howly;
    late List<String> played;
    late (String, String?, double) heard;
    late int stops;
    late double seconds;
    late bool plays;

    void host(WidgetTester tester, {bool aloud = true}) {
      voice = FakeVoice(FakeGateway(World()))..preferences.howly = aloud;
      voice.preferences.speaker = 'desk';
      played = [];
      stops = 0;
      seconds = 4;
      plays = true;
      howly = Howly(
        voice,
        () => tester.binding.clock.now().millisecondsSinceEpoch,
        speak: (tongue, id, {required output, required volume}) async {
          if (!plays) return null;
          heard = (tongue, output, volume);
          played.add(id.replaceFirst(RegExp(r'\.\d+$'), ''));
          return Speech.silent(
            Uint8List((seconds * 96000).round()),
            onStop: () => stops++,
          );
        },
      );
      addTearDown(howly.dispose);
    }

    void follow(Json? before, Json? after) =>
        howly.follow(_read(before), _read(after));

    Future<void> pass(WidgetTester tester, int milliseconds) async {
      for (var left = milliseconds; left > 0; left -= 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('says one line after another', (tester) async {
      host(tester);
      follow(_lobby('spy'), _hints());
      await pass(tester, 100);
      expect(played, ['spy.deal']);
      expect(heard, ('en', 'desk', 0.8));
      expect(howly.speaking, isTrue);
      expect(howly.caption, isNotEmpty);
      await pass(tester, 4500);
      expect(played, ['spy.deal', 'spy.hints_begin']);
      await pass(tester, 9000);
      expect(howly.speaking, isFalse);
      expect(howly.caption, isEmpty);
      howly.stop();
    });

    testWidgets('drops what the game has left behind', (tester) async {
      host(tester);
      follow(_lobby('spy'), _hints());
      await pass(tester, 1000);
      follow(_hints(), _accusation);
      expect(stops, 1);
      await pass(tester, 20000);
      expect(played, ['spy.deal', 'spy.accusation']);
      howly.stop();
    });

    testWidgets('keeps the count of the votes a surprise', (tester) async {
      host(tester);
      seconds = 1;
      final votes = [
        for (final id in _ids) {'by': id, 'against': 'b'},
      ];
      follow(_vote(), _verdict('b', {'votes': votes}));
      await pass(tester, 3600);
      expect(played, ['mafia.votes_counted']);
      await pass(tester, 400);
      expect(played, ['mafia.votes_counted', 'mafia.voted_out']);
      howly.stop();
    });

    testWidgets('says nothing old when the call comes back, nor while I am '
        'away', (tester) async {
      host(tester);
      voice.state = VoiceState.joining;
      follow(_hints(), _accusation);
      await pass(tester, 5000);
      expect(howly.caption, isEmpty);
      voice
        ..state = VoiceState.connected
        ..away = true;
      follow(_accusation, _hints());
      await pass(tester, 500);
      expect(howly.caption, isNotEmpty);
      expect(played, isEmpty);
      howly.stop();
    });

    testWidgets('writes when she may not speak, and the hoots are back', (
      tester,
    ) async {
      host(tester, aloud: false);
      follow(_night(2), _day());
      howly.hoot(Cue.dawn);
      await pass(tester, 100);
      expect(howly.caption, isNotEmpty);
      expect(played, isEmpty);
      expect(voice.cues, [Cue.dawn]);
      howly.stop();
    });

    testWidgets('takes the place of the hoots, but lets the one for my turn '
        'go first', (tester) async {
      host(tester);
      follow(_night(2), _day());
      howly.hoot(Cue.dawn);
      expect(voice.cues, isEmpty);
      await pass(tester, 20000);
      played.clear();
      follow(_asks('a', {}, 2), _asks('b', {}, 3));
      howly.hoot(Cue.turn);
      expect(voice.cues, [Cue.turn]);
      await pass(tester, 500);
      expect(played, isEmpty);
      await pass(tester, 300);
      expect(played, hasLength(1));
      howly.hoot(Cue.turn);
      expect(voice.cues, hasLength(1));
      await pass(tester, 5000);
      expect(voice.cues, hasLength(2));
      howly.stop();
    });

    testWidgets('hoots again when her recordings do not play', (tester) async {
      host(tester);
      plays = false;
      follow(_night(2), _day());
      await pass(tester, 20000);
      follow(_day(), _vote());
      howly.hoot(Cue.vote);
      expect(voice.cues, [Cue.vote]);
      howly.stop();
    });

    testWidgets('calls the time once, also when votes keep coming in', (
      tester,
    ) async {
      host(tester);
      final now = tester.binding.clock.now().millisecondsSinceEpoch;
      final vote = {..._vote(), 'now': now, 'deadline': now + 30000};
      follow(_day(), vote);
      await pass(tester, 12000);
      follow(vote, {...vote, 'now': now + 12000});
      await pass(tester, 8100);
      howly.hoot(Cue.time);
      await pass(tester, 9000);
      expect(played, ['mafia.vote_begins', 'any.ten_seconds_left']);
      expect(voice.cues, isEmpty);
      howly.stop();
    });

    testWidgets('remarks on a long silence once', (tester) async {
      host(tester);
      follow(_lobby('spy', {'id': 'old'}), _hints());
      howly.hear(somebody: true);
      await pass(tester, 100000);
      expect(played, isEmpty);
      howly.hear(somebody: false);
      await pass(tester, 100000);
      howly
        ..hear(somebody: true)
        ..hear(somebody: false);
      await pass(tester, 100000);
      expect(played, ['spy.idle']);
      howly.stop();
    });

    testWidgets('says the last line again', (tester) async {
      host(tester);
      follow(_day(), _vote());
      await pass(tester, 20000);
      howly.repeat();
      await pass(tester, 100);
      expect(played, ['mafia.vote_begins', 'mafia.vote_begins']);
      howly.stop();
    });
  });

  testWidgets('she stops when I leave the call, and says goodbye when only '
      'the game is over', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    stand.show('lobby-spy');
    await stand.rest(200);
    stand.show(null);
    await stand.rest(200);
    expect(stand.table.howly.caption, isNotEmpty);

    stand.show('lobby-spy');
    stand.show('spy-hints');
    await stand.rest(200);
    expect(stand.table.howly.speaking, isTrue);
    stand.voice
      ..channel = null
      ..notifyListeners();
    expect(stand.table.howly.speaking, isFalse);
    expect(stand.table.howly.caption, isEmpty);
    await stand.close();
  });

  testWidgets('a tap on her opens her menu', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    stand.show('spy-hints');
    await stand.rest(300);
    await tester.tap(find.bySemanticsLabel('Howly, your host'));
    await stand.rest(500);
    expect(find.text('Say It Again'), findsOne);
    expect(find.text('Русский'), findsNothing);
    await tester.tap(find.text('Voice'));
    await stand.rest(500);
    expect(stand.voice.preferences.howly, isTrue);
    await tester.tap(find.bySemanticsLabel('Howly, your host'));
    await stand.rest(500);
    await tester.tap(find.text('Русский'));
    await stand.rest(500);
    expect(stand.table.howly.tongue, 'ru');
    await stand.close();
  });
}
