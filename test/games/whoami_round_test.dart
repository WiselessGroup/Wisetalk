// Who Am I on the table, phase after phase. With SHOTS=/some/folder it also
// leaves PNGs of the moments that pass by, see shots_test.dart.

import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiseless_icons/wiseless_icons.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/ui/games/keys.dart';
import 'package:wisetalk/ui/games/pins.dart';
import 'package:wisetalk/ui/games/whoami/desk.dart';
import 'package:wisetalk/ui/games/whoami/memory.dart';
import 'package:wisetalk/ui/games/whoami/note.dart';
import 'package:wisetalk/ui/games/whoami/podium.dart';
import 'package:wisetalk/ui/games/whoami/roster.dart';
import 'package:wisetalk/ui/games/whoami/scene.dart';
import 'package:wisetalk/ui/games/whoami/search.dart' show debugSearches;

import '../find_icon.dart';
import 'world.dart';

const _phone = Size(390, 720);

class _BrokenApi extends Fake implements Api {
  bool broken = true;

  @override
  Future<List<PresetCharacter>> gameCharacters(String channel) async => broken
      ? throw const SocketException('offline')
      : [for (final c in characters) PresetCharacter.fromJson(c)];
}

class _BrokenSession extends Fake implements Session {
  @override
  final _BrokenApi api = _BrokenApi();

  @override
  final Me me = const Me(displayName: 'Alma', id: 'a0', role: 'member');
}

class _BrokenGateway extends FakeGateway {
  _BrokenGateway(super.world);

  @override
  // ignore: overridden_fields
  final _BrokenSession session = _BrokenSession();
}

class _BrokenStand extends Stand {
  _BrokenStand(super.tester, super.world);

  @override
  // ignore: overridden_fields
  late final _BrokenGateway gateway = _BrokenGateway(world);
}

final _drums = find.descendant(
  of: find.byType(SeatPin),
  matching: findIcon(WiselessIcons.circleQuestionMark),
);

void main() {
  setUpAll(loadFonts);
  final folder = Platform.environment['SHOTS'];

  Future<Stand> stand(
    WidgetTester tester,
    String state, {
    World? world,
    Size size = const Size(1160, 860),
    Brightness brightness = Brightness.dark,
    bool still = false,
    bool sharing = false,
    int cameras = 0,
  }) async {
    if (folder != null) debugDisableShadows = false;
    final stand = Stand(tester, world ?? World())
      ..voice.screen = sharing
      ..voice.tiles = videos(cameras: cameras);
    await stand.pump(size: size, brightness: brightness, still: still);
    stand.show(state);
    await stand.rest();
    return stand;
  }

  Future<void> shoot(Stand stand, String name) async {
    if (folder != null) await stand.shoot('$folder/$name.png');
  }

  Future<void> close(Stand stand) async {
    debugDisableShadows = true;
    await stand.close();
  }

  /// The standing of [player] in a view on its way to the app.
  Json standing(Json view, String player) =>
      ((view['stage'] as Json)['standings'] as List).cast<Json>().firstWhere(
        (s) => s['player'] == player,
      );

  /// How the last question ended.
  void last(Json view, Json last) =>
      ((view['stage'] as Json)['phase'] as Json)['last'] = last;

  Finder on(Type widget, String text) =>
      find.descendant(of: find.byType(widget), matching: find.text(text));

  group('picking for somebody', () {
    testWidgets('from the list, by a search in any language', (tester) async {
      final table = await stand(tester, 'who-choosing');
      expect(find.text('Who is Mira?'), findsOne);
      final stick = find.widgetWithText(FilledButton, 'Stick It On');
      expect(tester.widget<FilledButton>(stick).enabled, isFalse);

      await tester.enterText(find.byType(TextField), 'клеопатра');
      await table.rest();
      await tester.tap(on(CustomScrollView, 'Cleopatra').first);
      await table.rest(300);
      await shoot(table, 'pick-writing');
      await table.rest();
      expect(on(WritingNote, '👑'), findsOne);
      await tester.tap(stick);
      expect(table.gateway.actions.single, {'do': 'choose', 'character': 5});
      await close(table);
    });

    testWidgets('by the keyboard alone', (tester) async {
      final table = await stand(tester, 'who-choosing');
      await tester.enterText(find.byType(TextField), 'yoda');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await table.rest();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(table.gateway.actions.single, {'do': 'choose', 'character': 4});
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await table.rest();
      expect(find.text('Surprise Me'), findsOne);
      await close(table);
    });

    testWidgets('a letter is one search, and a rebuild none', (tester) async {
      final table = await stand(tester, 'who-choosing');
      debugSearches = 0;
      await tester.enterText(find.byType(TextField), 'nobody goes by it');
      await table.rest();
      expect(debugSearches, 1);
      tester.element(find.byType(Desk)).markNeedsBuild();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(debugSearches, 1);
      await close(table);
    });

    testWidgets('in my own words, only where the setup takes them', (
      tester,
    ) async {
      for (final own in [true, false]) {
        final table = await stand(tester, 'who-choosing', size: _phone);
        table.show(
          'who-choosing',
          then: (view) => (view['setup'] as Json)['own_words'] = own,
        );
        await tester.enterText(find.byType(TextField), 'Our neighbour');
        await table.rest();
        if (own) {
          await tester.ensureVisible(find.text('Write “Our neighbour”'));
          await tester.tap(find.text('Write “Our neighbour”'));
          await table.rest();
          await shoot(table, 'pick-own-words');
          await tester.tap(find.text('Stick It On'));
          expect(table.gateway.actions.single, {
            'do': 'choose',
            'words': 'Our neighbour',
          });
        } else {
          expect(find.text('Write “Our neighbour”'), findsNothing);
          expect(find.text('No character by that name here.'), findsOne);
        }
        await close(table);
      }
    });

    testWidgets('one of three, and another after that', (tester) async {
      final table = await stand(tester, 'who-choosing');
      final ideas = find.descendant(
        of: find.byType(Desk),
        matching: find.byType(Note),
      );
      List<String> drawn() => [
        for (final note in tester.widgetList<Note>(ideas))
          if (note.text.isNotEmpty) note.text,
      ];
      final before = drawn();
      expect(before, hasLength(3));
      await tester.tap(find.text('Surprise Me'));
      await table.rest();
      expect(drawn(), hasLength(3));
      expect(drawn(), isNot(before));

      final picked = World(picked: true);
      await close(table);
      final after = await stand(tester, 'who-choosing', world: picked);
      expect(find.text('Your note is on Mira'), findsOne);
      expect(on(Portrait, 'Pudge'), findsOne);
      // Whoever sits near hears no more than whom it is for.
      expect(after.table.said.value, isNot(contains('Pudge')));
      await tester.tap(find.text('Pick Another'));
      await after.rest();
      expect(find.byType(Desk), findsOne);
      await tester.tap(find.text('Cancel'));
      await after.rest();
      expect(find.text('Your note is on Mira'), findsOne);
      expect(after.gateway.actions, isEmpty);
      await close(after);
    });

    testWidgets('tries again when the characters did not come', (tester) async {
      final table = _BrokenStand(tester, World());
      await table.pump();
      table.show('who-choosing');
      await table.rest();
      expect(find.text('Cannot load the characters.'), findsOne);
      table.gateway.session.api.broken = false;
      await tester.tap(find.text('Try Again'));
      await table.rest();
      expect(on(CustomScrollView, 'Cleopatra'), findsOne);
      await close(table);
    });

    testWidgets('is only watched by who came late', (tester) async {
      final table = await stand(
        tester,
        'who-choosing',
        world: World(seat: Seat.watcher),
      );
      expect(find.text('The notes are being written'), findsOne);
      expect(find.byType(Desk), findsNothing);
      await close(table);
    });
  });

  group('somebody asks', () {
    testWidgets('and I answer, and change my mind', (tester) async {
      final table = await stand(tester, 'who-questions', size: _phone);
      expect(on(Scene, 'Pudge'), findsOne);
      await tester.tap(find.text('Yes'));
      await tester.tap(find.text('Can’t Say'));
      expect(table.gateway.actions, [
        {'do': 'answer', 'answer': 'yes'},
        {'do': 'answer', 'answer': 'unsure'},
      ]);
      await close(table);
    });

    testWidgets('and nothing on the table tells a watcher who they are', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final table = await stand(
        tester,
        'who-questions',
        world: World(seat: Seat.watcher),
        cameras: 3,
      );
      for (final note in tester.widgetList<Note>(find.byType(Note))) {
        expect(note.text, isEmpty);
        expect(note.child, isNull, reason: 'folded');
      }
      expect(find.byType(AnswerKeys), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('Note of Mira: folded')),
        findsWidgets,
      );
      semantics.dispose();
      await close(table);
    });

    testWidgets('while I show my screen: the notes unfold for a press alone', (
      tester,
    ) async {
      final table = await stand(tester, 'who-questions', sharing: true);
      final note = find.descendant(
        of: find.byType(Scene),
        matching: find.byType(WornNote),
      );
      expect(find.text('Pudge'), findsNothing);
      expect(find.text('A butcher with a hook in Dota 2'), findsNothing);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      await mouse.moveTo(tester.getCenter(note));
      await table.rest();
      expect(find.text('Pudge'), findsNothing);
      await tester.tap(note);
      await table.rest();
      expect(find.text('Pudge'), findsOne);
      await tester.tapAt(const Offset(500, 700));
      await table.rest();
      expect(find.text('Pudge'), findsNothing);
      await mouse.removePointer();
      await close(table);
    });

    testWidgets('and a finger or the keyboard brings up the hint of a note', (
      tester,
    ) async {
      final table = await stand(tester, 'who-questions');
      final more = find.textContaining(
        'Lives in a hut on chicken legs',
        findRichText: true,
      );
      final note = find.descendant(
        of: find.byType(Roster),
        matching: find.text('Baba Yaga'),
      );
      expect(more, findsNothing);
      await tester.tap(note);
      await table.rest(500);
      expect(more, findsOne);
      await shoot(table, 'note-hint');
      await tester.tapAt(const Offset(500, 700));
      await table.rest(500);
      expect(more, findsNothing);
      await close(table);
    });
  });

  group('my turn', () {
    testWidgets('the notebook keeps what I write, with the answers', (
      tester,
    ) async {
      final table = await stand(tester, 'who-my-turn');
      await tester.enterText(find.byType(TextFormField), 'Am I alive?');
      table.show(
        'who-my-turn',
        then: (view) => standing(view, 'p0')['questions'] = 1,
      );
      await table.rest();
      expect(find.text('Am I alive?'), findsOne);
      expect(find.text('They said yes. Ask on.'), findsOne);
      table.show(
        'who-my-turn',
        then: (view) {
          standing(view, 'p0')['questions'] = 2;
          last(view, {'player': 'p0', 'answer': 'unsure'});
        },
      );
      await table.rest();
      expect(find.text('2 questions · 2 in a row'), findsOne);
      expect(find.byType(TextFormField), findsNWidgets(3));
      await shoot(table, 'my-notebook');

      table.show(
        'who-questions',
        then: (view) {
          standing(view, 'p0')['questions'] = 3;
          last(view, {'player': 'p0', 'answer': 'no'});
        },
      );
      await table.rest(700);
      expect(find.text('They said no. The turn passes.'), findsOne);
      await shoot(table, 'my-no');
      expect(
        table.table.said.value,
        'They said no. The turn passes. Mira asks.',
      );
      await table.rest();
      expect(find.byType(Reveal), findsNothing);
      expect(find.text('Am I alive?'), findsOne);
      await close(table);
    });

    testWidgets('I pass', (tester) async {
      final table = await stand(tester, 'who-my-turn', size: _phone);
      await tester.tap(find.text('Pass'));
      expect(table.gateway.actions.single, {'do': 'pass', 'player': 'p0'});
      await close(table);
    });

    testWidgets('I guess, from the list or in my own words', (tester) async {
      for (final size in [const Size(1160, 860), _phone]) {
        final table = await stand(tester, 'who-my-turn', size: size);
        await tester.tap(find.text('I Know Who I Am'));
        await table.rest();
        expect(find.text('Who are you?', skipOffstage: false), findsOne);
        await shoot(table, 'guess-${size.width.round()}-open');
        await tester.enterText(
          find.widgetWithText(TextField, 'Your guess'),
          'holmes',
        );
        await table.rest(500);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await table.rest();
        expect(
          find.text('You will know at once whether it is right.'),
          findsOne,
        );
        await shoot(table, 'guess-${size.width.round()}');
        await tester.tap(find.text('That’s Me'));
        expect(table.gateway.actions.single, {
          'do': 'guess',
          'text': 'Sherlock Holmes',
        });
        await table.rest();
        expect(find.byType(Desk), findsNothing);
        await close(table);
      }
    });

    testWidgets('a guess I was writing is put away with my turn', (
      tester,
    ) async {
      final table = await stand(tester, 'who-my-turn');
      await tester.tap(find.text('I Know Who I Am'));
      await table.rest();
      table.show('who-questions');
      await table.rest(4000);
      expect(find.byType(Desk), findsNothing);
      table.show('who-my-turn');
      await table.rest(4000);
      expect(find.byType(Desk), findsNothing);
      await close(table);
    });

    testWidgets('I give up, once I am sure', (tester) async {
      final table = await stand(tester, 'who-questions');
      await tester.scrollUntilVisible(
        find.text('Give Up'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Give Up'));
      await table.rest();
      await tester.tap(find.text('Cancel'));
      await table.rest();
      expect(table.gateway.actions, isEmpty);
      await tester.tap(find.text('Give Up'));
      await table.rest();
      await tester.tap(find.text('Give Up').last);
      await table.rest();
      expect(table.gateway.actions.single, {'do': 'give_up'});
      await close(table);
    });
  });

  group('a guess is judged', () {
    testWidgets('by me', (tester) async {
      final table = await stand(tester, 'who-judging', size: _phone);
      expect(find.text('I am that fat butcher from Dota'), findsOne);
      await tester.tap(find.text('It Counts'));
      await tester.tap(find.text('It Doesn’t'));
      expect(table.gateway.actions, [
        {'do': 'agree', 'yes': true},
        {'do': 'agree', 'yes': false},
      ]);
      await close(table);
    });

    testWidgets('but not when it is mine', (tester) async {
      final table = await stand(tester, 'who-judged');
      expect(find.text('The others decide'), findsOne);
      expect(find.byType(AnswerKeys), findsNothing);
      await close(table);
    });
  });

  group('the drums', () {
    /// Mira's guess, or mine, as the next view after her or my turn.
    Future<Stand> guess(
      WidgetTester tester, {
      required String by,
      required bool right,
      Size size = const Size(1160, 860),
      int cameras = 0,
      bool still = false,
    }) async {
      final table = await stand(
        tester,
        by == 'p0' ? 'who-my-turn' : 'who-questions',
        size: size,
        cameras: cameras,
        still: still,
      );
      table.show(
        'who-wrong',
        then: (view) {
          last(view, {
            'player': by,
            'answer': right ? 'yes' : 'no',
            'guess': 'Pudge',
          });
          standing(view, 'p1')['questions'] = 3;
          if (!right) return;
          standing(view, by)['place'] = 2;
          if (by == 'p0') {
            ((view['stage'] as Json)['characters'] as List).add({
              'player': 'p0',
              'character': characters[0],
            });
          }
        },
      );
      await tester.pump();
      return table;
    }

    testWidgets('keep a right guess and a wrong one alike until they stop', (
      tester,
    ) async {
      Future<List<String?>> read(Stand table) async => [
        for (final text in tester.widgetList<Text>(find.byType(Text)))
          text.data,
      ];
      final seen = <List<String?>>[];
      for (final right in [true, false]) {
        final table = await guess(tester, by: 'p1', right: right);
        expect(_drums, findsOne);
        await table.rest(700);
        await shoot(table, 'drums-$right');
        final opacity = tester.widget<Opacity>(
          find
              .ancestor(
                of: find.text(
                  right
                      ? 'Mira takes place 2'
                      : 'Wrong guess: Mira goes on looking',
                ),
                matching: find.byType(Opacity),
              )
              .first,
        );
        expect(opacity.opacity, 0);
        seen.add([
          for (final text in await read(table))
            if (text != 'Yes' &&
                text != 'No' &&
                text != 'Mira takes place 2' &&
                text != 'Wrong guess: Mira goes on looking')
              text,
        ]);
        await table.rest(1200);
        await shoot(table, 'told-$right');
        expect(_drums, findsNothing);
        await table.rest(3000);
        expect(find.byType(Reveal), findsNothing);
        expect(on(Roster, 'Place 2'), right ? findsOne : findsNothing);
        await close(table);
      }
      expect(seen[0], seen[1]);
    });

    testWidgets('turn my question mark into who I am', (tester) async {
      final table = await guess(tester, by: 'p0', right: true, size: _phone);
      final note = find.descendant(
        of: find.byType(Reveal),
        matching: find.text('Sherlock Holmes'),
      );
      double seen() => tester
          .widget<Opacity>(
            find.ancestor(of: note, matching: find.byType(Opacity)).first,
          )
          .opacity;
      await table.rest(1000);
      expect(seen(), 0);
      await table.rest(500);
      await shoot(table, 'mine-slap');
      await table.rest(700);
      expect(seen(), 1);
      await shoot(table, 'mine-told');
      expect(find.text('That is you. Your place: 2'), findsOne);
      await close(table);
    });

    testWidgets('are not there for who asked for less motion', (tester) async {
      final table = await guess(tester, by: 'p0', right: true, still: true);
      await tester.pump();
      expect(_drums, findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.text('That is you. Your place: 2'), findsOne);
      await table.rest(4000);
      await close(table);
    });

    testWidgets('come before the podium when the round ends with a guess', (
      tester,
    ) async {
      final table = await stand(tester, 'who-last');
      table.show(
        'who-finished',
        then: (view) => standing(view, 'p1').remove('gave_up'),
      );
      await tester.pump();
      expect(find.byType(Reveal), findsOne);
      expect(find.byType(Podium), findsNothing);
      await table.rest(4000);
      expect(find.byType(Podium), findsOne);
      await table.rest(300);
      await shoot(table, 'podium-landing');
      await table.rest(3000);
      await close(table);
    });
  });

  group('the end', () {
    testWidgets('has the winner in the middle and everybody unfolded', (
      tester,
    ) async {
      final table = await stand(
        tester,
        'who-finished',
        world: World(seat: Seat.watcher),
      );
      await table.rest(3000);
      expect(find.text('Timur guessed first'), findsOne);
      double x(String place) => tester
          .getCenter(
            find
                .descendant(of: find.byType(Podium), matching: find.text(place))
                .first,
          )
          .dx;
      expect(x('2'), lessThan(x('1')));
      expect(x('1'), lessThan(x('3')));
      expect(find.byType(Note), findsNWidgets(7));
      expect(on(Podium, 'Winnie-the-Pooh'), findsOne);
      await close(table);
    });

    testWidgets('says that nobody won when nobody did', (tester) async {
      final table = await stand(tester, 'who-questions');
      table.show(
        'who-finished',
        then: (view) {
          for (final row in (view['stage'] as Json)['standings'] as List) {
            (row as Json).remove('place');
          }
        },
      );
      await table.rest(4000);
      expect(find.text('Nobody guessed'), findsOne);
      expect(find.text('Did not guess'), findsWidgets);
      await shoot(table, 'nobody');
      await close(table);
    });
  });

  testWidgets('the notebook goes on while the table is out of sight', (
    tester,
  ) async {
    final table = await stand(tester, 'who-my-turn');
    await tester.pumpWidget(const SizedBox());
    table.show(
      'who-my-turn',
      then: (view) => standing(view, 'p0')['questions'] = 1,
    );
    expect(Memory.of(table.table).lines.first.answer, Answer.yes);
    await close(table);
  });
}
