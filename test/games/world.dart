// A call with a game on its table and no server: a view for every phase of
// every game, cut as the server cuts it (what a seat may not know is not in
// it either), a gateway and a voice made up around it, and PNGs of any of it.
// See shots_test.dart for how to look at them.

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/livekit_client.dart' as lk;
// The one way to have a video without its texture.
// ignore: implementation_imports
import 'package:livekit_client/src/track/video_track_view_registration.dart';
// ignore: implementation_imports
import 'package:livekit_client/src/widgets/video_track_renderer_common.dart'
    show videoTrackRendererFactory;
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/game_table.dart';
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/language.dart';
import 'package:wisetalk/data/link.dart';
import 'package:wisetalk/data/picture_in_picture.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/data/sounds.dart';
import 'package:wisetalk/data/speakers.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/call_stage.dart';

typedef Json = Map<String, dynamic>;

const _short = [
  'Alma', 'Mira', 'Anton', 'Lena', 'Kirill', 'Sasha', 'Dana', 'Timur', //
  'Vera', 'Oleg', 'Nika', 'Pavel', 'Zoya', 'Gleb', 'Rita', 'Yan',
];
const _long = [
  'Александра-Виктория Константинопольская',
  'Bartholomäus Freiherr von Hohenstein',
  'Konstantin Rozhdestvensky',
  'xX_NightOwl_Xx',
  'Мария Ивановна Преображенская',
  'José Fernando de la Cruz',
  '夜更かしするフクロウの会',
  'Maximilian Donaudampfschiff',
];

/// Which of the round's secrets are mine.
enum Seat {
  player,
  spy,
  mafia,
  commissioner,
  doctor,
  fallen,
  guessed,
  watcher;

  bool get watches => this == watcher;
}

Json _t(String en, String ru, [String? de]) => {'en': en, 'ru': ru, 'de': ?de};

/// Who is in the call and what they play.
class World {
  World({
    this.count = 7,
    this.seat = Seat.player,
    this.manages = true,
    this.long = false,
    this.picked = false,
    this.dropped = false,
    this.gone = false,
    this.words = false,
    this.hard = false,
    this.used = false,
    this.early = false,
    this.limit = true,
    this.themes = 9,
  });

  /// How many sit at the table; one more only watches.
  final int count;
  final Seat seat;
  final bool manages;
  final bool long;

  /// I have made my choice of the phase.
  final bool picked;

  /// The last player lost the connection.
  final bool dropped;

  /// The one before the last left the round.
  final bool gone;

  // Spy: all the words of the theme are shown; the word is a long one without
  // an emoji; I have made my accusation; not everybody has hinted yet; hints
  // have a time of their own; how many themes there are to vote for.
  final bool words;
  final bool hard;
  final bool used;
  final bool early;
  final bool limit;
  final int themes;

  String name(int i) =>
      long ? '${_long[i % 8]}${i > 7 ? ' $i' : ''}' : _short[i % 16];

  int get _first => seat.watches ? 1 : 0;

  List<Json> get people => [
    for (var i = 0; i < count + 1 + _first; i++)
      {
        'session': 's$i',
        'account': i % 4 == 3 ? null : 'a$i',
        'display_name': i == count + _first ? 'Guest Owl' : name(i),
        'device': 'd$i',
        'public_key': 'ab',
        'server_muted': false,
        'away': i == 5,
        if (i == 4) 'hand_raised_at': 1,
      },
  ];

  late final List<Json> players = [
    for (var i = 0; i < count; i++)
      {
        'id': 'p$i',
        if (!(dropped && i == count - 1) && !(gone && i == count - 2))
          'session': 's${i + _first}',
        if ((i + _first) % 4 != 3) 'account': 'a${i + _first}',
        'name': name(i + _first),
        'wins': [2, 0, 1][i % 3],
        if (gone && i == count - 2) 'gone': true,
      },
  ];

  String? get you => seat.watches ? null : 'p0';
  List<String> get _all => [for (var i = 0; i < count; i++) 'p$i'];
  List<String> get _others => [
    for (final p in _all)
      if (p != you) p,
  ];

  // Spy. The spies are p2, and p5 from nine players on; in the spy's seat it
  // is me instead of p2.
  List<String> get _spies => [
    seat == Seat.spy ? 'p0' : 'p2',
    if (count >= 9) 'p5',
  ];

  Json get _word => hard ? _hardWord : spyWords[3];

  Json _spy(Json phase) => {
    'stage': 'spy',
    'spies': _spies.length,
    'accused': ['p3', if (used) 'p0'],
    if (!seat.watches)
      'card': seat == Seat.spy
          ? {'card': 'spy'}
          : {'card': 'word', 'word': _word},
    if (words)
      'words': [
        for (final word in spyWords) {...word}..remove('hint'),
      ],
    'phase': phase,
  };

  /// [view] makes `turn_ends` of `turn_left`, seconds.
  Json _hints(String turn, {int left = 31}) => _spy({
    'phase': 'hints',
    'turn': turn,
    'circle': early ? 1 : 2,
    if (limit) 'turn_left': left,
  });

  Json _judging(String spy) => _spy({
    'phase': 'judging',
    'spy': spy,
    'guess': hard ? _hardGuess : 'that thing that eats dust',
    'voted': [if (spy == 'p1') 'p3' else 'p1', if (picked) 'p0'],
    if (picked) 'your_vote': true,
  });

  Json _spyEnd(String winner, Json why) => _spy({
    'phase': 'finished',
    'winner': winner,
    'why': why,
    'spies': _spies,
    'word': _word,
  });

  Json _themes([List<List<String?>> votes = const []]) => {
    'stage': 'lobby',
    'themes': [
      for (final (i, preset)
          in presets.where((p) => p['game'] == 'spy').take(themes).indexed)
        {
          'preset': preset,
          'votes': [if (i < votes.length) ...votes[i].nonNulls],
        },
    ],
  };

  // Mafia. p1 and p4 (and p8) are the mafia, p2 the commissioner, p3 the
  // doctor from eight on. I take the role of my seat, and whoever had it takes
  // mine.
  int get _mafiosi => count <= 6
      ? 1
      : count <= 10
      ? 2
      : 3;

  late final List<String> _dealt = () {
    final dealt = [
      for (var i = 0; i < count; i++)
        [1, 4, 8].take(_mafiosi).contains(i)
            ? 'mafia'
            : i == 2
            ? 'commissioner'
            : i == 3 && count >= 8
            ? 'doctor'
            : 'civilian',
    ];
    final at = dealt.indexOf(seat.name);
    if (at > 0) {
      final mine = dealt[0];
      dealt[0] = dealt[at];
      dealt[at] = mine;
    }
    return dealt;
  }();

  bool get _iFell => seat == Seat.fallen;
  List<int> _dead(int n) =>
      [if (_iFell) 0, count - 1, count - 2].take(n).toList();
  List<String> _alive(int n) => [
    for (var i = 0; i < count; i++)
      if (!_dead(n).contains(i)) 'p$i',
  ];

  Json _mafia(Json phase, {int down = 1, Json extra = const {}}) {
    final mine = seat.watches ? null : _dealt[0];
    final name = phase['phase'];
    return {
      'stage': 'mafia',
      'role': ?mine,
      'mafia': _mafiosi,
      'commissioner': true,
      'doctor': count >= 8,
      'fallen': [
        for (final (at, i) in _dead(down).indexed)
          {
            'player': 'p$i',
            'how': at.isOdd ? 'voted_out' : 'killed',
            'day': at + 1,
            // Shown by who was voted out, and everybody's at the end.
            if (at.isOdd || name == 'finished') 'role': _dealt[i],
          },
      ],
      if (mine == 'mafia')
        'team': [
          for (var i = 1; i < count; i++)
            if (_dealt[i] == 'mafia') 'p$i',
        ],
      if (mine == 'commissioner')
        'checks': [
          for (final i in [1, 4].take(down + 1))
            {'player': 'p$i', 'mafia': _dealt[i] == 'mafia'},
        ],
      if (!seat.watches &&
          name != 'cards' &&
          name != 'finished' &&
          (_iFell || name == 'night'))
        'hush': true,
      'phase': phase,
      ...extra,
    };
  }

  Json _night(int day, {bool meeting = false}) {
    final target = _alive(meeting ? 0 : 2)
        .firstWhere((p) => p != you && _dealt[_all.indexOf(p)] != 'mafia');
    final mine = seat.watches || _iFell ? null : _dealt[0];
    return _mafia(
      {'phase': 'night', 'day': day, if (meeting) 'meeting': true},
      down: meeting ? 0 : 2,
      extra: {
        if (picked && mine != null) 'your_pick': target,
        if (mine == 'mafia')
          'team_picks': [
            for (var i = 1; i < count; i++)
              if (_dealt[i] == 'mafia') {'by': 'p$i', 'against': target},
          ],
        if (mine == 'doctor' && !meeting) 'not_again': 'p1',
      },
    );
  }

  List<Json> _votes(int down, [String? out]) => [
    for (final (i, by) in _alive(down).indexed)
      {
        'by': by,
        if (i % 5 != 4)
          'against': out != null && by != out && i % 3 != 0
              ? out
              : 'p${(i + 2) % 3}',
      },
  ];

  Json _mafiaEnd(String winner, int down) => _mafia({
    'phase': 'finished',
    'winner': winner,
    'roles': [
      for (var i = 0; i < count; i++) {'player': 'p$i', 'role': _dealt[i]},
    ],
  }, down: down);

  // Who am I.
  Json _who(Json phase, {bool finished = false, Json extra = const {}}) {
    final guessed = seat == Seat.guessed;
    return {
      'stage': 'who_am_i',
      'characters': [
        if (!seat.watches || finished)
          for (final p in _all)
            if (finished || guessed || p != you)
              {'player': p, 'character': characters[_all.indexOf(p) % 10]},
      ],
      'standings': [
        for (var i = 0; i < count; i++)
          {
            'player': 'p$i',
            'questions': i * 3 % 7,
            if (i == count - 1)
              'place': 1
            else if (guessed && i == 0)
              'place': 2
            else if (finished && i == 1 && count > 3)
              'gave_up': true
            else if (finished)
              'place': i == 0 ? 2 : i + 1,
          },
      ],
      'phase': phase,
      ...extra,
    };
  }

  Json _choosing({required bool done}) => _who(
    {
      'phase': 'choosing',
      'ready': [..._others.take(2), if (done) ?you],
      if (you != null) 'your_target': 'p1',
      if (done && you != null) 'your_choice': characters[1],
    },
    extra: {'characters': <Json>[], 'standings': <Json>[]},
  );

  List<Json> _answers(String turn, [int n = 3]) => [
    for (final (i, p)
        in _all.where((p) => p != turn && p != you).take(n).indexed)
      {
        'by': p,
        'answer': ['yes', 'no', 'unsure', 'yes'][i % 4],
      },
  ];

  /// The stage of every state there is to look at, by name; how many seconds
  /// it has left.
  late final Map<String, (Json Function(), int?)> states = {
    for (final lobby in ['lobby-mafia', 'lobby-who'])
      lobby: (() => {'stage': 'lobby'}, null),
    'lobby-spy': (_themes, null),
    'lobby-spy-votes': (
      () => _themes([
        ['p1'],
        ['p2', you, ..._all.skip(3)],
      ]),
      null,
    ),
    'lobby-spy-tie': (
      () => _themes([
        ['p1'],
        [],
        ['p2'],
      ]),
      null,
    ),
    'lobby-empty': (() => {'stage': 'lobby'}, null),
    'lobby-few': (() => {'stage': 'lobby'}, null),

    'spy-hints': (() => _hints('p1'), 312),
    'spy-next-me': (() => _hints(_all.last), 312),
    'spy-my-turn': (() => _hints('p0'), 312),
    'spy-late': (() => _hints('p1', left: 7), 9),
    'spy-accusation': (
      () => _spy({
        'phase': 'accusation',
        'by': 'p1',
        'suspect': 'p2',
        'voted': ['p1', 'p3', if (picked) 'p0'],
        if (picked) 'your_vote': true,
        'clock_left': 184000,
      }),
      17,
    ),
    'spy-accused': (
      () => _spy({
        'phase': 'accusation',
        'by': 'p1',
        'suspect': 'p0',
        'voted': ['p1', 'p3'],
        'clock_left': 184000,
      }),
      14,
    ),
    'spy-judging': (() => _judging(_spies[0]), 16),
    'spy-judging-other': (() => _judging('p1'), 16),
    'spy-last-vote': (
      () => _spy({
        'phase': 'last_vote',
        'voted': ['p1', 'p4', if (picked) 'p0'],
        if (picked) 'your_vote': 'p2',
      }),
      41,
    ),
    'spy-end-convicted': (
      () => _spyEnd('town', {'why': 'convicted', 'player': _spies[0]}),
      null,
    ),
    'spy-end-innocent': (
      () => _spyEnd('hidden', {'why': 'convicted', 'player': 'p1'}),
      null,
    ),
    'spy-end-guessed': (
      () => _spyEnd('hidden', {
        'why': 'guessed',
        'player': _spies[0],
        'guess': 'vacuum cleaner',
      }),
      null,
    ),
    'spy-end-wrong': (
      () => _spyEnd('town', {
        'why': 'guessed',
        'player': _spies[0],
        'guess': 'Sofa',
      }),
      null,
    ),
    'spy-end-no-verdict': (
      () => _spyEnd('hidden', {'why': 'no_verdict'}),
      null,
    ),
    'spy-end-called-off': (
      () => _spyEnd('nobody', {'why': 'called_off'}),
      null,
    ),

    'mafia-cards': (
      () => _mafia({
        'phase': 'cards',
        'ready': _others.take(2).toList(),
      }, down: _iFell ? 1 : 0),
      18,
    ),
    'mafia-meeting': (() => _night(1, meeting: true), 26),
    'mafia-night': (() => _night(3), 22),
    'mafia-day': (
      () => _mafia({
        'phase': 'day',
        'day': 2,
        'killed': 'p${_dead(1)[0]}',
        'ready': _alive(1).sublist(1, 3),
      }),
      171,
    ),
    'mafia-day-quiet': (
      () => _mafia({
        'phase': 'day',
        'day': 2,
        'ready': <String>[],
      }, down: _iFell ? 1 : 0),
      171,
    ),
    'mafia-vote': (
      () => _mafia({
        'phase': 'vote',
        'day': 2,
        'voted': _alive(1).sublist(1, 4),
        if (picked) 'your_vote': 'p1',
      }),
      24,
    ),
    'mafia-revote': (
      () => _mafia({
        'phase': 'vote',
        'day': 2,
        'among': ['p1', 'p2'],
        'voted': <String>[],
      }),
      24,
    ),
    'mafia-verdict': (
      () => _mafia({
        'phase': 'verdict',
        'day': 2,
        'out': 'p1',
        'votes': _votes(1, 'p1'),
        'choosing': true,
      }),
      13,
    ),
    'mafia-verdict-shown': (
      () => _mafia({
        'phase': 'verdict',
        'day': 2,
        'out': 'p1',
        'votes': _votes(1, 'p1'),
        'role': _dealt[1],
      }),
      9,
    ),
    'mafia-verdict-hidden': (
      () => _mafia({
        'phase': 'verdict',
        'day': 2,
        'out': 'p1',
        'votes': _votes(1, 'p1'),
      }),
      9,
    ),
    'mafia-verdict-me': (
      () => _mafia({
        'phase': 'verdict',
        'day': 2,
        'out': 'p0',
        'votes': _votes(1, 'p0'),
        'choosing': true,
      }),
      13,
    ),
    'mafia-verdict-nobody': (
      () => _mafia({'phase': 'verdict', 'day': 2, 'votes': _votes(1)}),
      13,
    ),
    'mafia-end-town': (() => _mafiaEnd('town', 2), null),
    'mafia-end-hidden': (() => _mafiaEnd('hidden', 2), null),
    'mafia-end-nobody': (() => _mafiaEnd('nobody', 0), null),

    'who-choosing': (() => _choosing(done: picked), 71),
    'who-questions': (
      () => _who({
        'phase': 'questions',
        'turn': 'p1',
        'answers': [
          ..._answers('p1', 2),
          if (picked && you != null) {'by': 'p0', 'answer': 'yes'},
        ],
        'last': {'player': 'p0', 'answer': 'no'},
      }),
      64,
    ),
    'who-my-turn': (
      () => _who({
        'phase': 'questions',
        'turn': 'p0',
        'answers': _answers('p0'),
        'last': {'player': 'p0', 'answer': 'yes'},
      }),
      77,
    ),
    'who-wrong': (
      () => _who({
        'phase': 'questions',
        'turn': 'p2',
        'answers': <Json>[],
        'last': {'player': 'p1', 'answer': 'no', 'guess': 'Hercule Poirot'},
      }),
      85,
    ),
    'who-judging': (
      () => _who({
        'phase': 'judging',
        'turn': 'p1',
        'guess': 'that fat butcher from Dota',
        'voted': ['p2'],
      }),
      16,
    ),
    'who-judged': (
      () => _who({
        'phase': 'judging',
        'turn': 'p0',
        'guess': 'the detective with a pipe',
        'voted': ['p1', 'p2'],
      }),
      12,
    ),
    'who-last': (
      () => _who(
        {'phase': 'questions', 'turn': 'p0', 'answers': <Json>[], 'left': 2},
        extra: {
          'standings': [
            for (var i = 0; i < count; i++)
              {'player': 'p$i', 'questions': 4 + i, if (i > 0) 'place': i},
          ],
        },
      ),
      58,
    ),
    'who-finished': (() => _who({'phase': 'finished'}, finished: true), null),
  };

  static int _revision = 0;

  /// The view of [state] as the gateway sends it. The clock of the server is
  /// five seconds ahead of [now].
  Json view(String state, int now) {
    final (stage, secs) = states[state]!;
    final at = stage();
    if (at['phase'] case {'turn_left': final int left}) {
      (at['phase'] as Json)
        ..remove('turn_left')
        ..['turn_ends'] = now + 5000 + left * 1000;
    }
    final lobby = at['stage'] == 'lobby';
    final few = switch (state) {
      'lobby-empty' => 0,
      'lobby-few' => 2,
      _ => null,
    };
    final setup = switch (state.split('-')) {
      ['spy', ...] || [_, 'spy', ...] => {
        'game': 'spy',
        'preset': 'classic',
        'turn_secs': limit ? 45 : null,
        'words_shown': words,
      },
      ['who', ...] || [_, 'who'] => {
        'game': 'who_am_i',
        'preset': 'people',
        'own_words': true,
        'turn_secs': 90,
      },
      _ => {'game': 'mafia'},
    };
    return {
      'id': 'g1',
      'revision': ++_revision,
      'opened_by': name(0),
      'round': lobby ? 0 : 2,
      'setup': setup,
      'preset': ?presets.where((p) => p['id'] == setup['preset']).firstOrNull,
      'players': few == null
          ? players
          : players.skip(1 - _first).take(few).toList(),
      if (few == null) 'you': ?you,
      'now': now + 5000,
      if (secs != null) 'deadline': now + 5000 + secs * 1000,
      'stage': at,
    };
  }
}

final List<Json> spyWords = [
  for (final (en, ru, de, emoji) in const [
    ('Fridge', 'Холодильник', 'Kühlschrank', '🧊'),
    ('Umbrella', 'Зонт', 'Regenschirm', '☂️'),
    ('Key', 'Ключ', 'Schlüssel', '🔑'),
    ('Vacuum cleaner', 'Пылесос', 'Staubsauger', '🧹'),
    ('Sofa', 'Диван', 'Sofa', '🛋️'),
    ('Lamp', 'Лампа', 'Lampe', '💡'),
    ('Kettle', 'Чайник', 'Wasserkocher', '🫖'),
    ('Washing machine', 'Стиральная машина', 'Waschmaschine', '🧺'),
    ('Mirror', 'Зеркало', 'Spiegel', '🪞'),
    ('Alarm clock', 'Будильник', 'Wecker', '⏰'),
    ('Candle', 'Свеча', 'Kerze', '🕯️'),
    ('Ladder', 'Лестница', 'Leiter', '🪜'),
    ('Toilet paper', 'Туалетная бумага', 'Toilettenpapier', '🧻'),
    ('Bathtub', 'Ванна', 'Badewanne', '🛁'),
    ('Frying pan', 'Сковорода', 'Bratpfanne', '🍳'),
    ('Extension cord', 'Удлинитель', 'Verlängerungskabel', '🔌'),
    ('Suitcase', 'Чемодан', 'Koffer', '🧳'),
    ('Teddy bear', 'Плюшевый мишка', 'Teddybär', '🧸'),
    ('Television', 'Телевизор', 'Fernseher', '📺'),
    ('Remote control', 'Пульт от телевизора', 'Fernbedienung', '📱'),
    ('Smoke detector', 'Датчик дыма', 'Rauchmelder', '🚨'),
  ])
    {
      'name': _t(en, ru, de),
      'emoji': emoji,
      if (en == 'Vacuum cleaner')
        'hint': _t(
          'Eats dust and frightens the cat',
          'Ест пыль и пугает кота',
          'Frisst Staub und erschreckt die Katze',
        ),
    },
];

/// A long name, no emoji and about the longest hint there is.
final Json _hardWord = {
  'name': _t(
    'Uninterruptible power supply',
    'Источник бесперебойного питания',
    'Unterbrechungsfreie Stromversorgung',
  ),
  'hint': _t(
    'A heavy box with a battery inside that beeps in the middle of the night and keeps the server alive for exactly as long as nobody needs it',
    'Тяжёлая коробка с батареей, которая пищит посреди ночи и держит сервер живым ровно столько, сколько никому не нужно, а то и меньше',
    'Eine schwere Kiste mit einem Akku, die mitten in der Nacht piept und den Server genau so lange am Leben hält, wie es niemand braucht',
  ),
};
const _hardGuess = 'та тяжёлая штука, которая пищит посреди ночи под столом';

/// Ten to wear; [presetCharacters] has as many as a real preset.
final List<Json> characters = [
  {
    'name': _t('Sherlock Holmes', 'Шерлок Холмс'),
    'hint': _t('A detective from Baker Street', 'Сыщик с Бейкер-стрит'),
    'emoji': '🔎',
  },
  {
    'name': _t('Pudge', 'Pudge'),
    'hint': _t('A butcher with a hook in Dota 2', 'Мясник с крюком из Dota 2'),
  },
  {
    'name': _t('Baba Yaga', 'Баба-Яга'),
    'hint': _t('Lives in a hut on chicken legs', 'Живёт в избушке'),
    'emoji': '🧹',
  },
  {
    'name': _t(
      'Her Majesty Queen Elizabeth II',
      'Её величество королева Елизавета II',
      'Ihre Majestät Königin Elisabeth II.',
    ),
  },
  {'name': _t('Yoda', 'Йода'), 'emoji': '🟢'},
  {'name': _t('Cleopatra', 'Клеопатра'), 'emoji': '👑'},
  {'name': _t('Winnie-the-Pooh', 'Винни-Пух'), 'emoji': '🍯'},
  {'name': _t('Darth Vader', 'Дарт Вейдер')},
  {'name': _t('Pippi Longstocking', 'Пеппи Длинныйчулок')},
  {'name': _t('Napoleon', 'Наполеон')},
];

final presetCharacters = [
  for (var i = 0; i < 24; i++)
    for (final (j, c) in characters.indexed)
      {
        ...c,
        if (i > 0) 'name': '${(c['name'] as Json)['en']} ${i + 1}',
        if (j == 0) 'aliases': ['Holmes', 'Шерлок'],
      },
];

final List<Json> presets = [
  {
    'id': 'classic',
    'game': 'spy',
    'name': _t('Around the house', 'Всё для дома', 'Rund ums Haus'),
    'description': _t(
      'From the kettle to the ladder: a good first game.',
      'От чайника до лестницы: хорошо для первой игры.',
    ),
    'items': 28,
    'languages': languages.keys.toList(),
    'built_in': true,
    'enabled': true,
  },
  {
    'id': 'dota',
    'game': 'spy',
    'name': _t('Dota 2 items', 'Предметы Dota 2'),
    'items': 31,
    'languages': ['en', 'ru'],
    'built_in': true,
    'enabled': true,
  },
  for (final (i, name) in [
    'Offices',
    'Around the world',
    'Horror films',
    'Space Station',
    'Our town',
    'Kitchen',
  ].indexed)
    {
      'id': 'own-$i',
      'game': 'spy',
      'name': name,
      'items': 12 + i * 9,
      'built_in': false,
      'enabled': true,
    },
  {
    'id': 'people',
    'game': 'who_am_i',
    'name': _t('Everybody knows them', 'Их знают все', 'Bekannte Gesichter'),
    'description': _t('From Cleopatra to Pikachu.', 'От Клеопатры до Пикачу.'),
    'items': 240,
    'languages': languages.keys.toList(),
    'built_in': true,
    'enabled': true,
  },
];

// --- The app around it -------------------------------------------------------

class _Api extends Fake implements Api {
  @override
  Future<List<PresetInfo>> gamePresets() async => [
    for (final p in presets) PresetInfo.fromJson(p),
  ];

  @override
  Future<List<PresetCharacter>> gameCharacters(String channel) async => [
    for (final c in presetCharacters) PresetCharacter.fromJson(c),
  ];
}

class _Session extends Fake implements Session {
  @override
  final Api api = _Api();

  @override
  final Me me = const Me(displayName: 'Alma', id: 'a0', role: 'member');
}

class FakeGateway extends Fake with ChangeNotifier implements Gateway {
  FakeGateway(World world) {
    channels = [
      ChannelView.fromJson({
        'channel': {
          'id': 'c1',
          'name': 'Evening',
          'audio': {'bitrate': 64000, 'stereo': false},
        },
        'permissions': world.manages
            ? 'VIEW | SPEAK | VIDEO | MODERATE | MANAGE'
            : 'VIEW | SPEAK | VIDEO',
        'participants': world.people,
        'game': 'spy',
      }),
    ];
  }

  final heard = StreamController<GatewayEvent>.broadcast(sync: true);

  /// What the app sent, the games' actions alone.
  final actions = <Object?>[];

  @override
  final Session session = _Session();

  @override
  late List<ChannelView> channels;

  @override
  List<GameKind> games = GameKind.values;

  @override
  String? sessionId = 's0';

  @override
  bool get isAdmin => false;

  @override
  Stream<GatewayEvent> get events => heard.stream;

  @override
  ChannelView? channel(String id) =>
      channels.where((c) => c.channel.id == id).firstOrNull;

  @override
  Uri? avatar(String? account, int? version) => null;

  @override
  String nameOf(String? account, String name) => name;

  @override
  void send(String type, [Object? data]) {
    if (type == 'game') actions.add((data! as Map)['action']);
  }
}

class FakeVoice extends Fake with ChangeNotifier implements Voice {
  FakeVoice(this.gateway);

  @override
  final FakeGateway gateway;

  @override
  String nameOf(VideoTile tile) => tile.name;

  @override
  final preferences = Preferences(MemorySecrets())
    ..cues = false
    ..howly = false;

  @override
  String? channel = 'c1';

  @override
  VoiceState state = VoiceState.connected;

  @override
  final speakers = Speakers()..set(const ['s1']);

  @override
  Set<String> micOff = {};

  @override
  List<VideoTile> tiles = [];

  @override
  bool screen = false;

  @override
  bool outOfSight = false;

  @override
  bool hushed = false;

  @override
  void hush(bool on) => hushed = on;

  final cues = <Cue>[];

  @override
  void cue(Cue cue) => cues.add(cue);

  @override
  final qualities = Qualities();

  @override
  late final link = LinkMonitor((_) async => null);

  @override
  bool get camera => tiles.any((t) => t.local);

  @override
  bool get hands => true;

  @override
  bool get muted => false;

  @override
  bool away = false;

  @override
  bool get handRaised => false;

  @override
  bool get canSpeak => true;

  @override
  bool get talking => false;

  @override
  bool get streamingSound => false;

  @override
  bool get canStreamSound => false;

  @override
  bool isAway(Participant p) => p.away;
}

class _Pip extends Fake with ChangeNotifier implements PictureInPicture {
  @override
  void float(VideoTile tile) {}
}

class _Track extends Fake implements lk.VideoTrack {
  @override
  // ignore: invalid_use_of_internal_member
  VideoTrackViewRegistration addViewRegistration({
    lk.AdaptiveStreamPixelDensity pixelDensity =
        lk.AdaptiveStreamPixelDensity.auto,
  }) => VideoTrackViewRegistration();

  @override
  void removeViewRegistration(Object registration) {}
}

/// Never comes up: its tile stays black.
class _Renderer extends Fake implements rtc.RTCVideoRenderer {
  @override
  Function? onResize;

  @override
  Future<void> initialize() => Completer<void>().future;
}

/// Cameras of the first [cameras] people, and a screen.
List<VideoTile> videos({int cameras = 0, bool share = false}) => [
  for (var i = 0; i < cameras; i++)
    VideoTile(
      id: 'camera$i',
      session: 's$i',
      name: _short[i],
      screen: false,
      local: i == 0,
      track: _Track(),
    ),
  if (share)
    VideoTile(
      id: 'screen',
      session: 's2',
      name: _short[2],
      screen: true,
      local: false,
      track: _Track(),
    ),
];

/// The call's stage in the app, with a game on it.
class Stand {
  Stand(this.tester, this.world);

  final WidgetTester tester;
  final World world;
  late final gateway = FakeGateway(world);
  late final voice = FakeVoice(gateway);
  late final table = GameTable(
    gateway,
    voice,
    clock: () => tester.binding.clock.now().millisecondsSinceEpoch,
  );
  final _pip = _Pip();

  /// Sends another view; `null` clears the table. [then] changes it first.
  void show(String? state, {void Function(Json view)? then}) {
    final view = state == null
        ? null
        : world.view(state, tester.binding.clock.now().millisecondsSinceEpoch);
    if (view != null) then?.call(view);
    gateway.heard.add((type: 'game', data: {'channel': 'c1', 'game': view}));
  }

  Future<void> pump({
    Size size = const Size(1160, 860),
    Brightness brightness = Brightness.dark,
    String language = 'en',
    bool still = false,
    double textScale = 1,
  }) async {
    videoTrackRendererFactory = _Renderer.new;
    // What Howly says goes by the preference, not by the widgets' locale.
    voice.preferences.language.value = language;
    addTearDown(() => appLanguage = null);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    final theme = themeFor(brightness);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: localeOf(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: still,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: ListenableBuilder(
              listenable: Listenable.merge([gateway, voice, table]),
              builder: (context, _) => CallArea(
                gateway: gateway,
                voice: voice,
                pip: _pip,
                table: table,
                onPerson: (_, _, _, _) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Takes it all down. Tests end with it: the clock of a phase runs on.
  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    table.dispose();
    voice.dispose();
    gateway.dispose();
  }

  /// Lets every movement come to its end; the clock of the phase goes on, so
  /// nothing ever settles by itself.
  Future<void> rest([int milliseconds = 1500]) async {
    for (var i = 0; i < milliseconds ~/ 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Writes what is on the screen to [path].
  Future<void> shoot(String path) => tester.runAsync(() async {
    final boundary = tester.renderObject(
      find.byKey(const ValueKey('shot')),
    ) as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

const _fonts = TextStyle(
  fontFamily: 'Roboto',
  fontFamilyFallback: ['Emoji', 'CJK'],
);

/// The buttons' styles name no font, and tests have boxes for those.
ThemeData _named(ThemeData theme) {
  ButtonStyle button(ButtonStyle? style) => style!.copyWith(
    textStyle: WidgetStatePropertyAll(
      _fonts.merge(style.textStyle?.resolve(const {})),
    ),
  );
  final text = theme.textTheme.apply(
    fontFamily: _fonts.fontFamily,
    fontFamilyFallback: _fonts.fontFamilyFallback,
  );
  return theme.copyWith(
    textTheme: text,
    filledButtonTheme: FilledButtonThemeData(
      style: button(theme.filledButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button(theme.outlinedButtonTheme.style),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(theme.textButtonTheme.style),
    ),
  );
}

/// Real letters and icons instead of the boxes tests draw. Those of the
/// system only where it has them.
Future<void> loadFonts() async {
  final sdk =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final path in files) {
      final file = File(path);
      if (!file.existsSync()) continue;
      loader.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }

  await load('Roboto', [
    for (final weight in ['Regular', 'Medium', 'Bold'])
      '$sdk/Roboto-$weight.ttf',
  ]);
  withFonts = _named;
  await load('MaterialIcons', ['$sdk/MaterialIcons-Regular.otf']);
  await load('serif', ['/usr/share/fonts/google-noto-vf/NotoSerif[wght].ttf']);
  await load('Emoji', [
    '/usr/share/fonts/google-noto-color-emoji-fonts/Noto-COLRv1.ttf',
  ]);
  await load('CJK', [
    '/usr/share/fonts/google-noto-sans-cjk-vf-fonts/NotoSansCJK-VF.ttc',
  ]);
}
