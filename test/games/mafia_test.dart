import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/ui/games/cards.dart';
import 'package:wisetalk/ui/games/mafia/house.dart';
import 'package:wisetalk/ui/games/mafia/last_card.dart';
import 'package:wisetalk/ui/games/mafia/light.dart';
import 'package:wisetalk/ui/games/mafia/roles.dart';
import 'package:wisetalk/ui/games/mafia/town.dart';
import 'package:wisetalk/ui/games/pieces.dart';
import 'package:wisetalk/ui/games/pins.dart';

import 'world.dart';

MafiaView _view({
  MafiaRole? role,
  List<String> team = const [],
  String? notAgain,
  List<Fallen> fallen = const [],
  MafiaPhase phase = const MafiaNight(2),
}) => MafiaView(
  mafia: 1,
  commissioner: true,
  doctor: false,
  role: role,
  team: team,
  notAgain: notAgain,
  fallen: fallen,
  phase: phase,
);

Player _player(String id, {String? session = 's'}) =>
    Player(id: id, name: id, session: session);

Fallen _fell(String player, Fall how, int day) =>
    Fallen(player: player, how: how, day: day);

List<Vote> _against(List<String?> who) => [
  for (final (i, against) in who.indexed) (by: 'v$i', against: against),
];

void _town() {
  test('the light of the end tells who won', () {
    Light end(Winner winner) => lightOf(
      _view(
        phase: MafiaFinished(winner: winner, roles: const {}),
      ),
    );
    expect(end(Winner.town), Light.day);
    expect(end(Winner.hidden), Light.night);
    const morning = MafiaDay(1);
    expect(lightOf(_view(phase: morning)), Light.dawn);
    expect(lightOf(_view(phase: morning), risen: true), Light.day);
  });

  test('the talk waits for more than half of the living who are here', () {
    final people = [
      for (final id in ['a', 'b', 'c', 'd']) _player(id),
      _player('lost', session: null),
      _player('dead'),
    ];
    expect(
      readiness(_view(fallen: [_fell('dead', Fall.killed, 2)]), people, [
        'a',
        'dead',
      ]),
      (count: 1, needed: 3),
    );
  });

  test('the deck fills up with civilians', () {
    expect(deck(_view(), 6), [
      (MafiaRole.mafia, 1),
      (MafiaRole.commissioner, 1),
      (MafiaRole.civilian, 4),
    ]);
  });

  test('whom I can choose at night depends on who I am', () {
    final mafia = _view(role: MafiaRole.mafia, team: ['b']);
    expect(refusal(mafia, 'a', 'b'), Refusal.team);
    expect(refusal(mafia, 'a', 'a'), Refusal.self);
    expect(refusal(mafia, 'a', 'c'), isNull);
    final doctor = _view(role: MafiaRole.doctor, notAgain: 'c');
    expect(refusal(doctor, 'a', 'a'), isNull);
    expect(refusal(doctor, 'a', 'c'), Refusal.lastNight);
    final civilian = _view(
      role: MafiaRole.civilian,
      fallen: [_fell('b', Fall.left, 1)],
    );
    expect(refusal(civilian, 'a', 'a'), Refusal.self);
    expect(refusal(civilian, 'a', 'b'), Refusal.fallen);
  });

  test('a second vote is about the tied alone', () {
    final vote = _view(
      role: MafiaRole.mafia,
      team: ['b'],
      phase: const MafiaVote(1, among: ['a', 'b']),
    );
    expect(refusal(vote, 'a', 'b'), isNull);
    expect(refusal(vote, 'a', 'a'), Refusal.self);
    expect(refusal(vote, 'a', 'c'), Refusal.notTied);
  });

  test('the count keeps every ballot and ends with the one that decides', () {
    final cast = _against(['x', 'x', 'y', 'x', null, 'y']);
    final order = counted(cast, 'x');
    expect(order, unorderedEquals(cast));
    expect(order.last.against, 'x');
    // Before the last one nobody is ahead for good.
    final before = order.take(5).map((v) => v.against);
    expect(before.where((a) => a == 'x'), hasLength(2));
    expect(before.where((a) => a == 'y'), hasLength(2));
  });

  test('why a vote took nobody', () {
    expect(spared([]), Spared.none);
    expect(spared(_against([null, null, 'x'])), Spared.nobody);
    expect(spared(_against([null])), Spared.nobody);
    expect(spared(_against([null, 'x'])), Spared.tie);
    expect(spared(_against(['x', 'y'])), Spared.tie);
  });

  test('the story fills in the quiet nights and days', () {
    final told = story(
      _view(
        fallen: [
          _fell('a', Fall.left, 1),
          _fell('b', Fall.votedOut, 2),
          _fell('c', Fall.killed, 3),
        ],
      ),
    );
    expect(
      [for (final c in told) (c.night, c.day, c.fallen?.player)],
      [
        (null, 1, 'a'),
        (true, 1, null),
        (false, 1, null),
        (true, 2, null),
        (false, 2, 'b'),
        (true, 3, 'c'),
      ],
    );
    expect(story(_view()), isEmpty);
  });

  test('rows come out even', () {
    expect(evenRows(9, 7), [5, 4]);
    expect(evenRows(9, 4), [3, 3, 3]);
    expect(evenRows(16, 6), [6, 5, 5]);
    expect(evenRows(5, 16), [5]);
  });
}

/// The house of somebody in the street.
Finder _house(String name) =>
    find.descendant(of: find.byType(Street), matching: find.text(name));

final _stones = find.descendant(
  of: find.byType(SeatPin),
  matching: find.byType(Gravestone),
);

void main() {
  group('the town', _town);

  Future<Stand> sit(
    WidgetTester tester, {
    Seat seat = Seat.player,
    bool picked = false,
    bool still = false,
    int count = 9,
    Size size = const Size(1160, 860),
  }) async {
    final stand = Stand(
      tester,
      World(count: count, seat: seat, picked: picked),
    );
    await stand.pump(still: still, size: size);
    return stand;
  }

  testWidgets('the cards: mine is mine alone, and I say when I am ready', (
    tester,
  ) async {
    final stand = await sit(tester, seat: Seat.commissioner);
    stand.show('mafia-cards');
    await stand.rest();
    expect(find.byType(RoleCard), findsNothing);
    expect(find.text('× 4'), findsNothing);
    expect(find.text('× 5'), findsOne);
    await tester.tap(find.byType(SecretCard));
    await stand.rest();
    expect(
      tester.widget<RoleCard>(find.byType(RoleCard)).role.name,
      'commissioner',
    );
    expect(find.text('No checks yet.'), findsNothing);
    await tester.tap(find.text('I Am Ready'));
    expect(stand.gateway.actions, [
      {'do': 'ready'},
    ]);
    stand.show(
      'mafia-cards',
      then: (view) =>
          ((view['stage'] as Json)['phase'] as Json)['ready'] = ['p0'],
    );
    await stand.rest();
    expect(find.text('I Am Ready'), findsNothing);
    expect(find.text('Waiting for the others.'), findsOne);
    await stand.close();
  });

  testWidgets('at night everybody has somebody to choose', (tester) async {
    for (final (seat, task, own) in [
      (Seat.player, 'Whom do you suspect?', false),
      (Seat.mafia, 'Whom does the town lose tonight?', false),
      (Seat.commissioner, 'Whom do you check tonight?', false),
      (Seat.doctor, 'Whom do you protect tonight?', true),
    ]) {
      final stand = await sit(tester, seat: seat);
      stand.show('mafia-night');
      await stand.rest(2500);
      expect(find.textContaining(task), findsOne);
      await tester.tap(_house('Lena'));
      expect(stand.gateway.actions, [
        {'do': 'pick', 'player': 'p3'},
      ], reason: '$seat');
      stand.gateway.actions.clear();
      await tester.tap(_house('You'));
      await tester.tap(_house('Vera'), warnIfMissed: false);
      expect(stand.gateway.actions, hasLength(own ? 1 : 0), reason: '$seat');
      await stand.close();
    }
  });

  testWidgets('who works at night sees what holds for them', (tester) async {
    var stand = await sit(tester, seat: Seat.mafia);
    stand.show('mafia-night');
    await stand.rest();
    expect(find.text('With you'), findsOne);
    expect(
      find.descendant(
        of: find.byType(Street),
        matching: find.byType(VoteChips),
      ),
      findsOne,
    );
    await tester.tap(_house('Kirill'));
    expect(stand.gateway.actions, isEmpty);
    await stand.close();

    stand = await sit(tester, seat: Seat.doctor);
    stand.show('mafia-night');
    await stand.rest();
    expect(find.text('Last night'), findsOne);
    await tester.tap(_house('Mira'));
    expect(stand.gateway.actions, isEmpty);
    await stand.close();
  });

  testWidgets('the keyboard chooses a house', (tester) async {
    final stand = await sit(tester);
    stand.show('mafia-vote');
    await stand.rest();
    final mira = _house('Mira');
    for (var i = 0; i < 40; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final at = FocusManager.instance.primaryFocus!.context!;
      if (find
          .descendant(of: find.byWidget(at.widget), matching: mira)
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(stand.gateway.actions, [
      {'do': 'vote_out', 'player': 'p1'},
    ]);
    await stand.close();
  });

  // Whoever looks at my screen in the call sees the same whatever I am.
  testWidgets('a shared screen says nothing of me', (tester) async {
    for (final state in [
      'mafia-cards',
      'mafia-meeting',
      'mafia-night',
      'mafia-day',
      'mafia-vote',
      'mafia-revote',
      'mafia-verdict-hidden',
    ]) {
      Uint8List? first;
      List<String>? words;
      for (final seat in [
        Seat.player,
        Seat.mafia,
        Seat.commissioner,
        Seat.doctor,
      ]) {
        final stand = await sit(tester, seat: seat, still: true, picked: true);
        stand.voice.screen = true;
        stand.show(
          state,
          then: (view) {
            // The same choice, whoever it is that could make it.
            final stage = view['stage'] as Json;
            if (stage.containsKey('your_pick')) stage['your_pick'] = 'p3';
          },
        );
        await stand.rest();
        final said = [
          for (final text in tester.widgetList<Text>(find.byType(Text)))
            text.data ?? text.textSpan!.toPlainText(),
        ];
        final pixels = await tester.runAsync(() async {
          final boundary = tester.renderObject(
            find.byKey(const ValueKey('shot')),
          ) as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!.buffer.asUint8List();
        });
        expect(said, words ??= said, reason: '$state $seat');
        expect(
          listEquals(pixels, first ??= pixels),
          isTrue,
          reason: '$state $seat',
        );
        await stand.close();
      }
    }
  });

  testWidgets('the morning: it gets light, then the news, then the talk', (
    tester,
  ) async {
    final stand = await sit(tester);
    stand.show('mafia-night');
    await stand.rest();
    stand.show('mafia-day');
    await stand.rest(1000);
    expect(find.text('The town wakes up'), findsOne);
    // No tile and no house tells it first, nor what a screen reader hears.
    expect(_stones, findsNothing);
    expect(
      find.descendant(
        of: find.byType(Street),
        matching: find.byType(Gravestone),
      ),
      findsNothing,
    );
    expect(stand.table.said.value, 'The town wakes up');
    expect(find.bySemanticsLabel('Vera did not wake up'), findsNothing);
    await tester.tap(find.text('Ready to Vote'), warnIfMissed: false);
    expect(stand.gateway.actions, isEmpty);

    await stand.rest();
    expect(find.text('Day 2'), findsWidgets);
    expect(find.text('Ready: 2 of 5 needed'), findsOne);
    expect(_stones, findsOne);
    expect(
      stand.table.said.value,
      'Vera did not wake up. The role stays a secret until the end.',
    );
    await tester.tap(find.text('Ready to Vote'));
    expect(stand.gateway.actions, [
      {'do': 'ready'},
    ]);
    await stand.close();
  });

  testWidgets('I learn from the paper that it was me', (tester) async {
    final stand = await sit(tester, seat: Seat.fallen);
    const out = 'You are out of the round.';
    stand.show('mafia-day');
    await stand.rest(1000);
    expect(find.textContaining(out), findsNothing);
    expect(find.textContaining('Your microphone'), findsNothing);
    await stand.rest();
    expect(find.text('You did not wake up'), findsOne);
    expect(find.textContaining(out), findsOne);
    expect(
      find.text('Your microphone stays off until the round is over.'),
      findsOne,
    );
    expect(find.text('Ready to Vote'), findsNothing);
    await stand.close();
  });

  testWidgets('with less motion the news is there at once', (tester) async {
    final stand = await sit(tester, still: true);
    stand.show('mafia-day');
    await tester.pump();
    expect(find.text('Vera did not wake up'), findsOne);
    expect(_stones, findsOne);
    await stand.close();
  });

  testWidgets('a vote is for somebody or for nobody', (tester) async {
    final stand = await sit(tester);
    stand.show('mafia-vote');
    await stand.rest();
    expect(find.text('Voted: 3 of 8'), findsOne);
    await tester.tap(_house('Mira'));
    await tester.tap(_house('You'));
    await tester.tap(_house('Vera'), warnIfMissed: false);
    await tester.tap(find.text('Nobody'));
    expect(stand.gateway.actions, [
      {'do': 'vote_out', 'player': 'p1'},
      {'do': 'vote_out', 'player': null},
    ]);
    stand.gateway.actions.clear();

    stand.show('mafia-revote');
    await stand.rest();
    expect(find.textContaining('Only between Mira, Anton.'), findsOne);
    await tester.tap(_house('Lena'));
    expect(stand.gateway.actions, isEmpty);
    await tester.tap(_house('Anton'));
    expect(stand.gateway.actions, hasLength(1));
    await stand.close();
  });

  testWidgets('the count ends before anybody is named', (tester) async {
    final stand = await sit(tester);
    stand.show('mafia-verdict');
    await stand.rest(2000);
    expect(find.text('Counting the votes'), findsOne);
    expect(find.byType(LastCard), findsNothing);
    expect(find.text('Voted out'), findsNothing);
    await stand.rest(5000);
    expect(find.text('Mira leaves the town'), findsOne);
    expect(find.text('Voted out'), findsOne);
    expect(find.text('Mira decides whether to show the card.'), findsOne);
    expect(find.text('Show My Card'), findsNothing);
    expect(stand.table.said.value, isNot(contains('Role')));

    stand.show('mafia-verdict-shown');
    await stand.rest();
    expect(find.text('Role: Mafia'), findsOne);
    expect(stand.table.said.value, endsWith('Role: Mafia'));
    stand.show('mafia-verdict-hidden');
    await stand.rest();
    expect(find.text('The role stays a secret until the end.'), findsOne);
    expect(find.byType(RoleCard), findsNothing);
    await stand.close();
  });

  for (final (label, yes) in [
    ('Show My Card', true),
    ('Keep It Hidden', false),
  ]) {
    testWidgets('who goes may choose: $label', (tester) async {
      final stand = await sit(tester, size: const Size(390, 720));
      stand.show('mafia-verdict-me');
      await stand.rest(7000);
      expect(find.text('You leave the town'), findsOne);
      expect(find.text('If you do not choose, it stays hidden.'), findsOne);
      await tester.tap(find.text(label));
      expect(stand.gateway.actions, [
        {'do': 'reveal', 'yes': yes},
      ]);
      await stand.close();
    });
  }

  testWidgets('the evening remembers whom the day took', (tester) async {
    final stand = await sit(tester);
    stand.show('mafia-night');
    await stand.rest();
    expect(find.text('The town voted Timur out. Role: Civilian'), findsOne);
    stand.show(
      'mafia-night',
      then: (view) {
        for (final one in (view['stage'] as Json)['fallen'] as List) {
          (one as Json).remove('role');
        }
      },
    );
    await stand.rest();
    expect(
      find.text(
        'The town voted Timur out. The role stays a secret until the end.',
      ),
      findsOne,
    );
    await stand.close();
  });

  testWidgets('the end turns every card over, and the tiles wait for it', (
    tester,
  ) async {
    final stand = await sit(tester, seat: Seat.commissioner);
    stand.show('mafia-end-town');
    await tester.pump(const Duration(milliseconds: 300));
    final coins = find.descendant(
      of: find.byType(SeatPin),
      matching: find.byType(RoleCoin),
    );
    expect(find.byType(RoleCard), findsNothing);
    expect(coins, findsNothing);
    await stand.rest(4000);
    expect(find.byType(RoleCard), findsNWidgets(9));
    expect(coins, findsNWidgets(9));
    expect(find.text('The town wins'), findsOne);
    expect(find.text('Vera did not wake up. Role: Civilian'), findsOne);
    expect(find.text('Your notebook'), findsOne);
    await stand.close();
  });

  testWidgets('who gave up their seat is told why they are not heard', (
    tester,
  ) async {
    final stand = await sit(tester, seat: Seat.watcher);
    stand.show(
      'mafia-day-quiet',
      then: (view) => (view['stage'] as Json)['hush'] = true,
    );
    await stand.rest(2500);
    expect(
      find.text(
        'You left the round. Your microphone stays off until it is '
        'over.',
      ),
      findsOne,
    );
    expect(find.byType(SecretCard), findsNothing);
    expect(find.text('Ready to Vote'), findsNothing);
    await stand.close();
  });

  testWidgets('a verdict to its very end fits every table', (tester) async {
    for (final (size, scale) in const [
      (Size(320, 568), 1.0),
      (Size(390, 720), 1.6),
      (Size(844, 300), 1.0),
      (Size(1160, 860), 1.3),
    ]) {
      for (final language in ['de', 'ru', 'ja']) {
        final stand = Stand(tester, World(count: 16, long: true));
        await stand.pump(
          size: size,
          textScale: scale,
          language: language,
          still: true,
        );
        for (final state in [
          'mafia-verdict-me',
          'mafia-verdict-shown',
          'mafia-verdict-nobody',
          'mafia-end-hidden',
        ]) {
          stand.show(state);
          await stand.rest();
          expect(tester.takeException(), isNull, reason: '$size $state');
        }
        await stand.close();
      }
    }
  });
}
