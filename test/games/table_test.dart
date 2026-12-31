import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/game_table.dart';
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/data/language.dart';
import 'package:wisetalk/data/problem.dart';
import 'package:wisetalk/data/sounds.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/ui/games/words.dart';

import 'world.dart';

GameView view(Json stage, {Json more = const {}}) => GameView.fromJson({
  'id': 'g',
  'revision': 1,
  'opened_by': 'Mira',
  'round': 1,
  'setup': {'game': 'spy', 'preset': 'x'},
  'players': [
    {'id': 'p1', 'session': 's0', 'name': 'Me', 'wins': 0},
    {'id': 'p2', 'name': 'Mira', 'wins': 1},
  ],
  'you': 'p1',
  'now': 0,
  'stage': stage,
  ...more,
})!;

const Json lobby = {'stage': 'lobby'};
Json hinting(String turn, {int? ends}) => {
  'stage': 'spy',
  'spies': 1,
  'accused': <String>[],
  'phase': {'phase': 'hints', 'turn': turn, 'circle': 1, 'turn_ends': ends},
};
Json mafia(Json phase, {bool hush = false}) => {
  'stage': 'mafia',
  'mafia': 1,
  'commissioner': true,
  'doctor': false,
  'fallen': <Json>[],
  'hush': hush,
  'phase': phase,
};
final night = mafia({'phase': 'night', 'day': 2}, hush: true);
final day = mafia({'phase': 'day', 'day': 2, 'ready': <String>[]});

void main() {
  group('views', () {
    test('every state of every seat is read', () {
      for (final seat in Seat.values) {
        for (final count in [5, 9, 16]) {
          final world = World(count: count, seat: seat, picked: true);
          for (final state in world.states.keys) {
            final game = GameView.fromJson(world.view(state, 0))!;
            expect(game.stage, isNot(isA<UnknownStage>()), reason: state);
            expect(
              game.running,
              !state.startsWith('lobby') &&
                  !state.contains('-end-') &&
                  state != 'who-finished',
              reason: state,
            );
          }
        }
      }
    });

    test('hold what the server sent', () {
      final world = World(count: 9, seat: Seat.commissioner);
      final game = GameView.fromJson(world.view('mafia-verdict', 0))!;
      final stage = game.stage as MafiaView;
      expect(stage.role, MafiaRole.commissioner);
      expect(stage.checks, {'p1': true, 'p4': true});
      expect(stage.fallenOf('p8')?.how, Fall.killed);
      expect((stage.phase as MafiaVerdict).votes.first, (
        by: 'p0',
        against: 'p2',
      ));
      expect(game.players[3].account, isNull);
    });

    test('of a newer server leave the table standing', () {
      for (final stage in [
        {'stage': 'chess'},
        mafia({'phase': 'siesta'}),
        {
          ...mafia({'phase': 'night', 'day': 1}),
          'role': 'jester',
        },
      ]) {
        expect(view(stage).stage, isA<UnknownStage>());
      }
      expect(view(mafia({'phase': 'siesta'}, hush: true)).stage.hush, isTrue);
      expect(view({...lobby, 'moon': 'full'}).stage, isA<Lobby>());
      expect(
        GameView.fromJson({
          'setup': {'game': 'chess'},
        }),
        isNull,
      );
      expect(GameKind.listOf(['spy', 'chess', 'who_am_i']), [
        GameKind.spy,
        GameKind.whoAmI,
      ]);
      expect(GameKind.listOf(null), isEmpty);
    });

    test('of a setup go back as they came', () {
      final who = WhoAmISetup(preset: 'x', turnSecs: null);
      expect((who.copy() as WhoAmISetup).turnSecs, isNull);
      expect(who.toJson(), containsPair('turn_secs', null));
      final mafia = MafiaSetup(doctor: false, daySecs: 90);
      expect(mafia.copy().toJson(), mafia.toJson());
    });

    test("a setup's numbers are those of core", () {
      for (var players = 5; players <= 16; players++) {
        for (final wanted in [null, 1, 5]) {
          final hidden = MafiaSetup(mafia: wanted).mafiaAmong(players);
          expect(hidden >= 1 && hidden * 2 < players, isTrue);
        }
      }
      final spy = SpySetup(preset: 'x', spies: 2);
      expect(spy.spiesAmong(4), 1);
      expect(spy.spiesAmong(7), 2);
      expect([3, 5, 8, 12].map(spy.minutesAmong), [6, 7, 8, 10]);
      expect(MafiaSetup().daySecsFor(5), 150);
      expect(MafiaSetup().doctorAmong(8), isTrue);
    });

    test('a text is in my language, else in English', () {
      final text = GameText.fromJson({'en': 'Bank', 'zh-Hant': '銀行'});
      expect(textsFor('zh-Hant').say(text), '銀行');
      expect(textsFor('pt-BR').say(text), 'Bank');
      expect(textsFor('ru').say(const GameText('Dota 2')), 'Dota 2');
      expect(textsFor('ru').duration(300), '5 минут');
      expect(textsFor('en').duration(90), '90 seconds');
    });

    test('a preset is found by every word in any language', () {
      final classic = PresetInfo.fromJson(presets.first);
      expect(classic.matches('дома around'), isTrue);
      expect(classic.matches('around submarine'), isFalse);
      expect(classic.matches(''), isTrue);
    });
  });

  test('the problems of games have sentences of their own', () {
    final texts = appTexts;
    String text(Json problem) => problemText(texts, problem, 'english');
    for (final key in const [
      'only_managers_stream_sound', 'sound_title_length', 'game_off', //
      'only_managers_run_games', 'no_game', 'game_already_open', 'not_now',
      'game_setup_invalid', 'not_a_player', 'game_text_invalid',
      'no_such_preset', 'preset_built_in', 'too_many_presets',
      'preset_invalid', 'sound_stream_taken',
    ]) {
      expect(text({'key': key}), isNot('english'), reason: key);
    }
    expect(text({'key': 'game_needs_players', 'min': 5}), contains('5'));
    expect(text({'key': 'game_full', 'max': 12}), contains('12'));
  });

  group('the table', () {
    late FakeGateway gateway;
    late FakeVoice voice;
    late GameTable table;
    late int now;

    void sit(WidgetTester tester, {bool manages = true}) {
      gateway = FakeGateway(World(manages: manages));
      voice = FakeVoice(gateway);
      now = tester.binding.clock.now().millisecondsSinceEpoch;
      table = GameTable(
        gateway,
        voice,
        clock: () => tester.binding.clock.now().millisecondsSinceEpoch,
      );
    }

    void deal(Json? stage, {String channel = 'c1', Json more = const {}}) =>
        gateway.heard.add((
          type: 'game',
          data: {
            'channel': channel,
            'game': stage == null
                ? null
                : {
                    'id': 'g',
                    'revision': 1,
                    'setup': {'game': 'mafia'},
                    'players': [
                      {'id': 'p1', 'session': 's1', 'name': 'Me'},
                      {'id': 'p2', 'name': 'Mira'},
                    ],
                    'you': 'p1',
                    'now': now,
                    'stage': stage,
                    ...more,
                  },
          },
        ));

    testWidgets('keeps the newest view, and takes another game at once', (
      tester,
    ) async {
      sit(tester);
      deal(lobby, more: {'revision': 7});
      deal(night, more: {'revision': 6});
      expect(table.game?.stage, isA<Lobby>());
      deal(night, more: {'id': 'another'});
      expect(table.game?.id, 'another');
      deal(null);
      expect(table.game, isNull);
      table.dispose();
    });

    testWidgets('is empty in another channel', (tester) async {
      sit(tester);
      deal(lobby, channel: 'elsewhere');
      expect(table.game, isNull);
      deal(lobby);
      voice.channel = 'elsewhere';
      expect(table.game, isNull);
      table.dispose();
    });

    testWidgets('forgets a game that ended while I was away', (tester) async {
      for (final type in ['ready', 'voice_granted']) {
        sit(tester);
        deal(lobby);
        gateway.heard.add((type: type, data: <String, dynamic>{}));
        expect(table.game, isNotNull);
        gateway.channels = [];
        gateway.heard.add((type: type, data: <String, dynamic>{}));
        expect(table.game, isNull);
        table.dispose();
      }
    });

    testWidgets('knows who I am here', (tester) async {
      sit(tester);
      deal(day);
      expect(table.playing, isTrue);
      expect(table.manages, isTrue);
      expect(table.seatOf('s1')?.id, 'p1');
      expect(table.speaks(table.me!)!.value, isTrue);
      expect(table.speaks(table.player('p2')!), isNull);
      deal(
        day,
        more: {
          'players': [
            {'id': 'p1', 'name': 'Me', 'gone': true},
          ],
        },
      );
      expect(table.playing, isFalse);
      deal(day, more: {'you': null});
      expect(table.me, isNull);
      table.send(GameAction.voteOut(null));
      expect(gateway.actions, [
        {'do': 'vote_out', 'player': null},
      ]);
      table.dispose();
      sit(tester, manages: false);
      expect(table.manages, isFalse);
      table.dispose();
    });

    testWidgets('counts down by the clock of the server', (tester) async {
      sit(tester);
      final there = now + 3600000;
      deal(day, more: {'now': there, 'deadline': there + 90000});
      final seen = <int?>[];
      void look() => seen.add(table.left.value);
      table.left.addListener(look);
      expect(table.left.value, 90);
      expect(table.span, 90000);
      await tester.pump(const Duration(milliseconds: 2500));
      expect(seen, [89, 88]);
      await tester.pump(const Duration(minutes: 3));
      expect(table.left.value, 0);
      table.left.removeListener(look);
      table.dispose();
    });

    testWidgets('hushes when the rules say so, and stops with the game', (
      tester,
    ) async {
      sit(tester);
      deal(night);
      expect(voice.hushed, isTrue);
      deal(null);
      expect(voice.hushed, isFalse);
      deal(night);
      voice
        ..channel = null
        ..notifyListeners();
      expect(voice.hushed, isFalse);
      table.dispose();
    });

    testWidgets('hoots once when ten seconds are left', (tester) async {
      sit(tester);
      deal(day, more: {'deadline': now + 30000});
      deal(day, more: {'deadline': now + 30000, 'revision': 2});
      await tester.pump(const Duration(seconds: 19));
      expect(voice.cues, isEmpty);
      await tester.pump(const Duration(minutes: 1));
      expect(voice.cues, [Cue.time]);
      table.dispose();
    });

    testWidgets('does not hoot in another call', (tester) async {
      sit(tester);
      deal(day, more: {'deadline': now + 30000});
      voice
        ..channel = 'elsewhere'
        ..notifyListeners();
      await tester.pump(const Duration(minutes: 1));
      expect(voice.cues, isEmpty);
      table.dispose();
    });

    testWidgets('sends nothing while the call comes back', (tester) async {
      sit(tester);
      deal(day);
      voice.state = VoiceState.joining;
      table.send(GameAction.ready);
      expect(gateway.actions, isEmpty);
      voice.state = VoiceState.connected;
      table.send(GameAction.ready);
      expect(gateway.actions, hasLength(1));
      table.dispose();
    });

    testWidgets('counts the turn too, against a candle of the whole round', (
      tester,
    ) async {
      sit(tester);
      deal(
        hinting('p2', ends: now + 45000),
        more: {
          'deadline': now + 100000,
          'setup': {'game': 'spy', 'preset': 'x', 'minutes': 5},
        },
      );
      expect(table.turnLeft.value, 45);
      expect(table.left.value, 100);
      expect(table.span, 300000);
      deal(day);
      expect(table.turnLeft.value, isNull);
      table.dispose();
    });

    testWidgets('a vote in the last seconds does not silence the hoot', (
      tester,
    ) async {
      sit(tester);
      final ends = now + 20000;
      deal(day, more: {'deadline': ends});
      await tester.pump(const Duration(seconds: 7));
      deal(day, more: {'deadline': ends, 'now': now + 7000, 'revision': 2});
      await tester.pump(const Duration(seconds: 5));
      expect(voice.cues, [Cue.time]);
      table.dispose();
    });

    testWidgets('keeps the desk of a round until the next', (tester) async {
      sit(tester);
      deal(day, more: {'round': 1});
      final desk = table.desk(() => <int>[]);
      deal(night, more: {'round': 1});
      expect(table.desk(() => <int>[]), same(desk));
      deal(day, more: {'round': 2});
      expect(table.desk(() => <int>[]), isNot(same(desk)));
      expect(await table.characters(), hasLength(presetCharacters.length));
      table.dispose();
    });
  });

  group('hoots', () {
    test('follow what everybody sees', () {
      expect(cueFor(null, view(night)), isNull);
      expect(cueFor(view(lobby), view(hinting('p2'))), Cue.deal);
      expect(cueFor(view(day), view(night)), Cue.nightfall);
      expect(cueFor(view(night), view(day)), Cue.dawn);
      expect(cueFor(view(night), view(night)), isNull);
      expect(cueFor(view(day, more: {'id': 'old'}), view(night)), isNull);
    });

    test('call only the one whose turn it is', () {
      expect(cueFor(view(hinting('p2')), view(hinting('p1'))), Cue.turn);
      expect(cueFor(view(hinting('p1')), view(hinting('p1'))), isNull);
      expect(cueFor(view(hinting('p1')), view(hinting('p2'))), isNull);
    });

    test('hurry players, and nobody at night or who watches', () {
      Json ends(int at) => {'deadline': at};
      expect(hurryFor(view(day, more: ends(9))), 9);
      expect(hurryFor(view(night, more: ends(9))), isNull);
      expect(hurryFor(view(day, more: {...ends(9), 'you': null})), isNull);
    });

    test("hurry somebody whose turn ends, and the rest at the clock's end", () {
      const more = {'deadline': 90};
      expect(hurryFor(view(hinting('p1', ends: 30), more: more)), 30);
      expect(hurryFor(view(hinting('p1'), more: more)), 90);
      expect(hurryFor(view(hinting('p2', ends: 30), more: more)), 90);
    });

    test('are sounds, none of them clipped or silent', () {
      for (final cue in Cue.values) {
        final samples = synthesize(cue).buffer.asInt16List();
        final loudest = samples
            .map((s) => s.abs())
            .reduce((a, b) => a > b ? a : b);
        expect(loudest, inInclusiveRange(1000, 8000), reason: cue.name);
        expect(samples.last.abs(), lessThan(50), reason: cue.name);
      }
    });
  });

  test('a clock shows a second until it is over', () {
    expect(secondsUntil(10000, 9001), 1);
    expect(secondsUntil(10000, 10000), 0);
    expect(secondsUntil(10000, 12000), 0);
    expect(clock(65), '1:05');
    expect(clock(600), '10:00');
  });
}
