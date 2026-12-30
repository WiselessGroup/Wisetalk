import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiseless_icons/wiseless_icons.dart';
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/ui/call_stage.dart';
import 'package:wisetalk/ui/games/board.dart';
import 'package:wisetalk/ui/games/cards.dart';
import 'package:wisetalk/ui/games/launcher.dart';
import 'package:wisetalk/ui/games/pieces.dart';
import 'package:wisetalk/ui/games/spy/ballots.dart';
import 'package:wisetalk/ui/games/spy/desk.dart';
import 'package:wisetalk/ui/games/spy/paper.dart';

import '../find_icon.dart';
import 'world.dart';

Player seat(String id, {bool out = false, bool gone = false}) =>
    Player(id: id, name: id, session: out || gone ? null : 's$id', gone: gone);

String ids(Iterable<Player> players) => players.map((p) => p.id).join();

void main() {
  setUpAll(loadFonts);

  group('people', () {
    final four = [for (final id in 'abcd'.split('')) seat(id)];
    final thinned = [
      seat('a'),
      seat('b'),
      seat('c', out: true),
      seat('d', gone: true),
    ];

    test(
      'may be suspected when they dropped out, but never me or who left',
      () {
        expect(ids(suspectsOf(thinned, 'a')), 'bc');
      },
    );

    test('vote, but for the suspect and whoever named the word', () {
      const accusation = SpyAccusation(
        by: 'a',
        suspect: 'b',
        voted: ['a'],
        clockLeft: 1000,
      );
      const judging = SpyJudging(spy: 'c', guess: 'boat', voted: []);
      expect(ids(votersOf(accusation, four)), 'acd');
      expect(ids(votersOf(judging, four)), 'abd');
      expect(ids(votersOf(const SpyLastVote(voted: []), four)), 'abcd');
    });

    test('speak in the order they sit, without those out of the call', () {
      expect(nextAfter('a', thinned)?.id, 'b');
      expect(nextAfter('b', thinned)?.id, 'a');
      expect(nextAfter('a', [thinned[0], thinned[3]]), isNull);
    });
  });

  test('themes lead by votes, together when level, and not without any', () {
    SpyTheme theme(String id, String votes) => SpyTheme(
      PresetInfo(id: id, game: GameKind.spy, name: GameText(id), items: 9),
      votes.split('').where((v) => v.isNotEmpty).toList(),
    );
    String led(List<SpyTheme> themes) =>
        leadersOf(themes).map((t) => t.preset.id).join();
    expect(led([theme('x', ''), theme('y', '')]), '');
    expect(led([theme('x', 'a'), theme('y', 'bc')]), 'y');
    expect(led([theme('x', 'a'), theme('y', 'b'), theme('z', '')]), 'xy');
  });

  testWidgets('the lobby votes for a theme, and takes a vote back', (
    tester,
  ) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1400));
    stand.show('lobby-spy');
    await stand.rest();
    expect(find.text('Played if nobody votes'), findsOne);
    await tester.tap(find.text('Offices'));
    stand.show('lobby-spy-votes');
    await stand.rest();
    expect(find.text('Leads the vote'), findsOne);
    expect(find.text('Dota 2 items leads the vote.'), findsOne);
    await tester.tap(find.text('Dota 2 items').last);
    expect(stand.gateway.actions, [
      {'do': 'vote_theme', 'preset': 'own-0'},
      {'do': 'vote_theme', 'preset': null},
    ]);
    await tester.enterText(find.byType(TextField), 'kitchen');
    await stand.rest();
    expect(find.text('Kitchen'), findsOne);
    expect(find.text('Offices'), findsNothing);
    await stand.close();
  });

  testWidgets('who watches sees the votes and has none', (tester) async {
    final stand = Stand(tester, World(seat: Seat.watcher, manages: false));
    await stand.pump(size: const Size(1160, 1400));
    stand.show('lobby-spy-tie');
    await stand.rest();
    expect(find.text('A tie: chance decides'), findsOne);
    expect(find.text('Those who sit at the table vote.'), findsOne);
    await tester.tap(find.text('Offices'));
    expect(stand.gateway.actions, isEmpty);
    await stand.close();
  });

  testWidgets('the settings of Spy', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1400));
    stand.show('lobby-spy');
    await stand.rest();
    await tester.tap(find.text('Change…'));
    await stand.rest();
    expect(find.byType(GameLauncher), findsOne);
    expect(find.text('Players vote for the theme at the table.'), findsOne);
    await tester.tap(find.text('Settings'));
    await stand.rest();
    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text).last);
      await stand.rest();
      await tester.tap(find.text(text).last);
      await stand.rest();
    }

    await tap('Show all the words');
    await tap('Theme if nobody votes');
    await tap('Dota 2 items');
    await tap('Time for one hint');
    await tap('No limit');
    await tester.tap(find.text('Change').last);
    await stand.rest();
    expect(stand.gateway.actions, [
      {
        'do': 'change',
        'setup': {
          'game': 'spy',
          'preset': 'dota',
          'minutes': null,
          'spies': null,
          'turn_secs': null,
          'words_shown': true,
        },
      },
    ]);
    await stand.close();
  });

  testWidgets('hints: whose turn, my note, and passing it on', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-hints');
    await stand.rest();
    expect(find.textContaining('Mira gives a hint'), findsOne);
    expect(find.text('Next: Anton'), findsOne);
    await tester.tap(find.text('Pass the Turn On'));
    await tester.enterText(find.byType(TextField).at(2), ' it floats ');
    expect(deskOf(stand.table).notes, {'p2': 'it floats'});
    stand.show('spy-next-me');
    await stand.rest();
    expect(find.text('You are next. Think of a hint.'), findsOne);
    stand.show('spy-my-turn');
    await stand.rest();
    expect(find.text('Your turn: give a hint'), findsOne);
    await tester.tap(find.textContaining('Said It'));
    expect(stand.gateway.actions, [
      {'do': 'pass', 'player': 'p1'},
      {'do': 'pass', 'player': 'p0'},
    ]);
    // The note comes back under the photo of the last vote.
    expect(find.text(' it floats '), findsOne);
    stand.show('spy-last-vote');
    await stand.rest();
    expect(find.text('it floats'), findsOne);
    await stand.close();
  });

  testWidgets('a player passes only their own turn', (tester) async {
    final stand = Stand(tester, World(manages: false));
    await stand.pump();
    stand.show('spy-hints');
    await stand.rest();
    expect(find.text('Pass the Turn On'), findsNothing);
    stand.show('spy-my-turn');
    await stand.rest();
    expect(find.textContaining('Said It'), findsOne);
    await stand.close();
  });

  testWidgets('to accuse: from the table, from a person, and never mind', (
    tester,
  ) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-hints');
    await stand.rest();
    final accuse = find.widgetWithText(FilledButton, 'Accuse…');
    await tester.tap(accuse);
    await stand.rest();
    expect(find.text('Whom do you accuse?'), findsOne);
    expect(find.text('Accuse'), findsNWidgets(6));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await stand.rest();
    expect(find.text('Whom do you accuse?'), findsNothing);
    expect(find.text('Accuse'), findsNothing);
    expect(stand.gateway.actions, isEmpty);
    // The keyboard is back where it was.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await stand.rest();
    await tester.tap(find.widgetWithText(PlayerChip, 'Lena').first);
    await stand.rest();
    expect(find.text('Whom do you accuse?'), findsNothing);
    await tester.tap(accuse);
    await stand.rest();
    await tester.tap(find.text('Accuse').first, kind: PointerDeviceKind.mouse);
    // Kirill has his hand raised and is first on the stage.
    expect(stand.gateway.actions, [
      {'do': 'accuse', 'player': 'p3'},
      {'do': 'accuse', 'player': 'p4'},
    ]);
    // An accusation of somebody else puts mine off.
    await stand.rest();
    await tester.tap(accuse);
    stand.show('spy-accusation');
    await stand.rest();
    stand.show('spy-hints');
    await stand.rest();
    expect(find.text('Whom do you accuse?'), findsNothing);
    await stand.close();
  });

  testWidgets('no accusation before everybody has hinted', (tester) async {
    final stand = Stand(tester, World(early: true, seat: Seat.spy));
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-hints');
    await stand.rest();
    expect(
      find.text('You may accuse somebody once everybody has given a hint.'),
      findsOne,
    );
    await tester.tap(find.text('Accuse…'));
    await stand.rest();
    expect(find.text('Whom do you accuse?'), findsNothing);
    await tester.tap(find.text('Name the Word…'));
    await stand.rest();
    expect(find.text('Name the Word'), findsOne);
    await stand.close();
  });

  testWidgets('one accusation a round', (tester) async {
    final stand = Stand(tester, World(used: true));
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-hints');
    await stand.rest();
    expect(
      find.text('You have made your accusation for this round.'),
      findsOne,
    );
    await tester.tap(find.text('Accuse…'));
    await stand.rest();
    expect(find.text('Whom do you accuse?'), findsNothing);
    await stand.close();
  });

  testWidgets('an accusation: the vote, and what it came to', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-hints');
    stand.show('spy-accusation');
    await stand.rest();
    expect(find.text('Is Anton a spy?'), findsOne);
    expect(find.text('Mira thinks so. Everybody has to agree.'), findsOne);
    expect(find.text('The clock has stopped with 3:04 left'), findsOne);
    expect(find.text('Accused'), findsOne);
    // The suspect has no vote.
    expect(
      find.descendant(
        of: find.byType(Ballots),
        matching: findIcon(WiselessIcons.check),
      ),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: find.byType(Ballots), matching: find.text('Anton')),
      findsNothing,
    );
    await tester.tap(find.text('Yes, a spy'));
    await tester.tap(find.text('No'));
    expect(stand.gateway.actions, [
      {'do': 'agree', 'yes': true},
      {'do': 'agree', 'yes': false},
    ]);
    stand.show('spy-hints');
    await stand.rest();
    const acquitted = 'Not enough votes against Anton. The hints go on.';
    expect(find.text(acquitted), findsOne);
    stand.show('spy-my-turn');
    await stand.rest();
    expect(find.text(acquitted), findsNothing);
    await stand.close();
  });

  testWidgets('the accused and who accuses have no buttons', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    stand.show('spy-accused');
    await stand.rest();
    expect(find.text('Mira accuses you'), findsOne);
    expect(find.text('Yes, a spy'), findsNothing);
    stand.show(
      'spy-accusation',
      then: (view) => ((view['stage'] as Json)['phase'] as Json)['by'] = 'p0',
    );
    await stand.rest();
    expect(find.text('You accuse Anton'), findsOne);
    expect(find.text('Yes, a spy'), findsNothing);
    await stand.close();
  });

  testWidgets('judging: the others compare, a second spy too', (tester) async {
    for (final seat in [Seat.player, Seat.spy]) {
      final stand = Stand(tester, World(count: 9, seat: seat));
      await stand.pump();
      // Not my guess in the spy's seat either: another spy named the word.
      stand.show('spy-judging-other');
      await stand.rest();
      expect(find.text('Mira is the spy. Does it count?'), findsOne);
      expect(find.text('that thing that eats dust'), findsOne);
      await tester.tap(find.text('It Counts'));
      expect(stand.gateway.actions, [
        {'do': 'agree', 'yes': true},
      ]);
      await stand.close();
    }
    final stand = Stand(tester, World(seat: Seat.spy));
    await stand.pump();
    stand.show('spy-judging');
    await stand.rest();
    expect(find.text('The others decide'), findsOne);
    expect(find.text('It Counts'), findsNothing);
    await stand.close();
  });

  testWidgets('the last vote circles a photo', (tester) async {
    final stand = Stand(tester, World(picked: true));
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-last-vote');
    await stand.rest();
    expect(find.text('Time is up. Who is the spy?'), findsOne);
    // Everybody but me.
    expect(find.byType(Polaroid), findsNWidgets(6));
    await tester.tap(find.widgetWithText(Polaroid, 'Lena'));
    expect(stand.gateway.actions, [
      {'do': 'vote_out', 'player': 'p3'},
    ]);
    await stand.close();
  });

  testWidgets('every end says who won and why', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1200));
    for (final (state, title, detail, stamp) in const [
      (
        'convicted',
        'The spy is caught',
        'The votes were right about Anton.',
        'Solved',
      ),
      (
        'innocent',
        'The spy wins',
        'The votes went against Mira, who was no spy.',
        'Unsolved',
      ),
      (
        'guessed',
        'The spy wins',
        'Anton named the word: vacuum cleaner.',
        'Unsolved',
      ),
      (
        'wrong',
        'The spy is caught',
        'Anton named the wrong word: Sofa.',
        'Solved',
      ),
      (
        'no-verdict',
        'The spy wins',
        'The last vote did not settle on anybody.',
        'Unsolved',
      ),
      (
        'called-off',
        'The round is called off',
        'The spy left, or too few players stayed. Nobody wins.',
        'Called off',
      ),
    ]) {
      stand.show('spy-end-$state');
      await stand.rest();
      expect(find.text(title), findsOne, reason: state);
      expect(find.text(detail), findsOne, reason: state);
      expect(find.text(stamp), findsOne, reason: state);
      expect(find.text('Vacuum cleaner'), findsOne, reason: state);
      expect(find.widgetWithText(Polaroid, 'Anton'), findsOne, reason: state);
    }
    await stand.close();
  });

  group('no screen tells the spy from the rest:', () {
    /// What is there to see, and what a screen reader says.
    List<String> seen(WidgetTester tester) => [
      for (final text in tester.widgetList<RichText>(find.byType(RichText)))
        text.text.toPlainText(),
    ];

    for (final size in const [Size(1160, 1200), Size(390, 720)]) {
      testWidgets('the same words and layout at ${size.width}', (tester) async {
        final screens = <Seat, List<Object>>{};
        for (final seat in [Seat.player, Seat.spy]) {
          final stand = Stand(tester, World(seat: seat, words: true));
          await stand.pump(size: size);
          final screen = screens[seat] = [];
          for (final state in const [
            'spy-hints', 'spy-my-turn', 'spy-accusation', 'spy-accused', //
            'spy-judging-other', 'spy-last-vote',
          ]) {
            stand.show(state);
            await stand.rest();
            screen
              ..addAll(seen(tester))
              ..add(tester.getRect(find.byType(PlayingCard)))
              ..add(stand.table.said.value);
          }
          expect(find.textContaining('You are the spy'), findsNothing);
          await stand.close();
        }
        expect(screens[Seat.spy], screens[Seat.player]);
      });
    }

    testWidgets('both cards are turned over alike', (tester) async {
      final rects = <Rect>{};
      for (final seat in [Seat.player, Seat.spy]) {
        final stand = Stand(tester, World(seat: seat));
        await stand.pump();
        stand.show('spy-hints');
        await stand.rest();
        await tester.tap(find.byType(SecretCard));
        await stand.rest();
        expect(
          find.text(seat == Seat.spy ? 'You are the spy' : 'Vacuum cleaner'),
          findsOne,
        );
        rects.add(tester.getRect(find.byType(SecretCard)));
        await stand.close();
      }
      expect(rects, hasLength(1));
    });

    testWidgets('all can name the word, and only the spy does', (tester) async {
      for (final seat in [Seat.player, Seat.spy]) {
        final stand = Stand(tester, World(seat: seat, words: true));
        await stand.pump(size: const Size(1160, 1200));
        stand.show('spy-hints');
        await stand.rest();
        await tester.tap(find.text('Name the Word…'));
        await stand.rest();
        await tester.enterText(find.byType(TextField).last, 'lad');
        await stand.rest();
        await tester.tap(find.text('Ladder').last);
        await stand.rest();
        await tester.tap(find.text('Name It'));
        await stand.rest();
        expect(find.text('Name It'), findsNothing);
        expect(stand.gateway.actions, [
          if (seat == Seat.spy) {'do': 'guess', 'text': 'Ladder'},
        ]);
        await stand.close();
      }
    });

    testWidgets('who watches has no card to turn and nothing to press', (
      tester,
    ) async {
      final stand = Stand(tester, World(seat: Seat.watcher, manages: false));
      await stand.pump(size: const Size(1160, 1200));
      stand.show('spy-hints');
      await stand.rest();
      expect(find.byType(SecretCard), findsNothing);
      expect(find.text('Sealed file'), findsOne);
      expect(find.text('Accuse…'), findsNothing);
      stand.show('spy-accusation');
      await stand.rest();
      expect(find.text('Yes, a spy'), findsNothing);
      stand.show('spy-last-vote');
      await stand.rest();
      await tester.tap(find.widgetWithText(Polaroid, 'Lena'));
      expect(stand.gateway.actions, isEmpty);
      await stand.close();
    });
  });

  testWidgets('naming the word ends when somebody is accused', (tester) async {
    final stand = Stand(tester, World(seat: Seat.spy));
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-hints');
    await stand.rest();
    await tester.tap(find.text('Name the Word…'));
    await stand.rest();
    stand.show('spy-accusation');
    await stand.rest();
    expect(find.text('Name It'), findsNothing);
    expect(find.text('Is Anton a spy?'), findsOne);
    await stand.close();
  });

  for (final size in const [Size(1160, 860), Size(390, 780)]) {
    testWidgets('the sheet closes once at ${size.width}, whoever is faster', (
      tester,
    ) async {
      final stand = Stand(tester, World(seat: Seat.spy));
      await stand.pump(size: size);
      for (final leaves in ['Name It', 'Cancel']) {
        stand.show('spy-hints');
        await stand.rest();
        await tester.ensureVisible(find.text('Name the Word…'));
        await stand.rest();
        await tester.tap(find.text('Name the Word…'));
        await stand.rest();
        await tester.enterText(find.byType(TextField).last, 'Ladder');
        await tester.pump();
        await tester.tap(find.text(leaves));
        await tester.pump(const Duration(milliseconds: 60));
        stand.show('spy-judging');
        await stand.rest();
        expect(find.byType(CallArea), findsOne);
        expect(find.text('Name It'), findsNothing);
      }
      await stand.close();
    });
  }

  testWidgets('the stamp of the end is in sight', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    stand.show('spy-end-convicted');
    await stand.rest(3000);
    final board = tester.getRect(find.byType(BoardScroll));
    final stamp = tester.getRect(find.text('Solved'));
    expect(stamp.bottom, lessThan(board.bottom));
    await stand.close();
  });

  testWidgets('an open card and half a note outlive a phase and a new shape', (
    tester,
  ) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-hints');
    await stand.rest();
    await tester.tap(find.byType(SecretCard));
    await stand.rest();
    await tester.enterText(find.byType(TextField).at(1), 'half a');
    stand.show('spy-accusation');
    await stand.rest();
    tester.view.physicalSize = const Size(390, 2400);
    stand.show('spy-hints');
    await stand.rest();
    expect(find.text('Vacuum cleaner'), findsOne);
    expect(find.text('half a'), findsOne);
    await stand.close();
  });

  testWidgets('a vote comes into sight for who was far down the table', (
    tester,
  ) async {
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(390, 720));
    stand.show('spy-hints');
    await stand.rest();
    await tester.ensureVisible(find.text('Dana').last);
    await stand.rest();
    expect(find.text('Pass the Turn On').hitTestable(), findsNothing);
    stand.show('spy-accusation');
    await stand.rest();
    expect(find.text('Yes, a spy').hitTestable(), findsOne);
    await stand.close();
  });

  testWidgets('words are crossed off for the round', (tester) async {
    final stand = Stand(tester, World(words: true));
    await stand.pump(size: const Size(1160, 1800));
    stand.show('spy-hints');
    await stand.rest();
    TextDecoration? line() =>
        tester.widget<Text>(find.text('Kettle')).style!.decoration;
    await tester.tap(find.text('Kettle'));
    await stand.rest();
    expect(line(), TextDecoration.lineThrough);
    stand.show('spy-end-guessed');
    stand.show('spy-hints');
    await stand.rest();
    expect(line(), TextDecoration.lineThrough);
    await tester.tap(find.text('Kettle'));
    await stand.rest();
    expect(line(), isNull);
    await stand.close();
  });

  testWidgets('a screen reader hears what happens, and no secret', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final stand = Stand(tester, World());
    await stand.pump(size: const Size(1160, 1200));
    stand.show('spy-accusation');
    await stand.rest();
    expect(
      stand.table.said.value,
      'Is Anton a spy? Mira thinks so. Everybody has to agree.',
    );
    expect(find.bySemanticsLabel('Mira: Has voted'), findsOne);
    expect(find.bySemanticsLabel('Kirill: Has not voted yet'), findsOne);
    expect(find.bySemanticsLabel(RegExp('Vacuum')), findsNothing);
    stand.show('spy-hints');
    await stand.rest();
    expect(find.bySemanticsLabel('Your note on Anton'), findsOne);
    expect(find.bySemanticsLabel(RegExp('^Theme: Around')), findsOne);
    semantics.dispose();
    await stand.close();
  });
}
