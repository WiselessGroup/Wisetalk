import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:wiseless_icons/wiseless_icons.dart';
import 'package:wisetalk/data/chat.dart';
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/data/language.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/ui/call_stage.dart';
import 'package:wisetalk/ui/games/board.dart';
import 'package:wisetalk/ui/games/cards.dart';
import 'package:wisetalk/ui/games/host.dart';
import 'package:wisetalk/ui/games/launcher.dart';
import 'package:wisetalk/ui/games/look.dart';
import 'package:wisetalk/ui/games/pieces.dart';
import 'package:wisetalk/ui/games/pins.dart';
import 'package:wisetalk/ui/games/words.dart';
import 'package:wisetalk/ui/manage.dart';

import '../find_icon.dart';
import 'world.dart';

class _Chats extends Fake implements Chats {}

final texts = appTexts;

void main() {
  setUpAll(loadFonts);

  // Whatever overflows throws.
  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(390, 720), 1.6),
    (Size(844, 300), 1.0),
    (Size(1160, 860), 1.0),
    (Size(2560, 1400), 1.0),
  ]) {
    testWidgets('every state fits ${size.width} at $scale', (tester) async {
      for (final (world, cameras) in [
        (World(count: 5, long: true, dropped: true, hard: true), 0),
        (World(count: 9, long: true, seat: Seat.watcher, manages: false), 3),
        (World(count: 16, long: true, gone: true, seat: Seat.mafia), 0),
        (World(count: 12, long: true, seat: Seat.spy, words: true), 0),
      ]) {
        final stand = Stand(tester, world)
          ..voice.tiles = videos(cameras: cameras, share: cameras > 0);
        await stand.pump(size: size, textScale: scale, language: 'de');
        for (final state in world.states.keys) {
          stand.show(state);
          await tester.pump();
          await tester.pump(const Duration(seconds: 4));
          expect(tester.takeException(), isNull, reason: state);
        }
        await stand.close();
      }
    });
  }

  testWidgets('a lobby: sit down, start, change and end', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    stand.show('lobby-few');
    await stand.rest();
    expect(find.text('3 more players are needed.'), findsOne);
    await tester.tap(find.text('Start'));
    await tester.tap(find.text('Sit here').first);
    expect(stand.gateway.actions, [
      {'do': 'join'},
    ]);
    stand.show('lobby-mafia');
    await stand.rest();
    await tester.tap(find.text('Start'));
    expect(stand.gateway.actions.last, {'do': 'start'});

    await tester.tap(find.text('Change…'));
    await stand.rest();
    await tester.tap(find.text('Spy'));
    await stand.rest();
    await tester.tap(find.text('Change').last);
    await stand.rest();
    expect(stand.gateway.actions.last, {
      'do': 'change',
      'setup': {
        'game': 'spy',
        'preset': 'classic',
        'minutes': null,
        'spies': null,
        'turn_secs': 45,
        'words_shown': false,
      },
    });

    // Before a round it ends at once, in the middle of one it asks.
    Future<void> end() async {
      await tester.tap(find.byTooltip('Game options'));
      await stand.rest();
      await tester.tap(find.text('End the Game'));
      await stand.rest();
    }

    await end();
    expect(stand.gateway.actions.last, {'do': 'close'});
    stand.gateway.actions.clear();
    stand.show('mafia-day');
    await stand.rest();
    await end();
    expect(stand.gateway.actions, isEmpty);
    await tester.tap(find.text('End the Game'));
    await stand.rest();
    expect(stand.gateway.actions, [
      {'do': 'close'},
    ]);
    await stand.close();
  });

  testWidgets('who does not manage has no word in it', (tester) async {
    final stand = Stand(tester, World(manages: false));
    await stand.pump();
    stand.show('lobby-spy');
    await stand.rest();
    expect(find.text('Start'), findsNothing);
    expect(find.text('Change…'), findsNothing);
    stand.show('spy-hints');
    await stand.rest();
    expect(find.text('Pass the Turn On'), findsNothing);
    await tester.tap(find.byTooltip('Game options'));
    await stand.rest();
    expect(find.text('Go to the Vote'), findsNothing);
    expect(find.text('Leave the Game'), findsOne);
    expect(find.text('End the Game'), findsNothing);
    await stand.close();
  });

  testWidgets('a phase ends early, but no vote and no night', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    Future<void> menu(String state) async {
      stand.show(state);
      await stand.rest();
      await tester.tap(find.byTooltip('Game options'));
      await stand.rest();
    }

    await menu('spy-hints');
    await tester.tap(find.text('Go to the Vote'));
    await stand.rest();
    expect(stand.gateway.actions, isEmpty);
    await tester.tap(find.text('Go to the Vote'));
    await stand.rest();
    expect(stand.gateway.actions, [
      {'do': 'next'},
    ]);
    for (final state in const [
      'spy-accusation', 'spy-judging', 'spy-last-vote', 'mafia-night', //
      'mafia-vote', 'who-judging', 'spy-end-guessed',
    ]) {
      await menu(state);
      expect(texts.skipOf(stand.table.game!.stage), isNull, reason: state);
      await tester.tapAt(Offset.zero);
      await stand.rest();
    }
    await stand.close();
  });

  testWidgets('leaving and removing ask first in a round', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    Future<void> menu(String item) async {
      await tester.tap(find.byTooltip('Game options'));
      await stand.rest();
      await tester.tap(find.text(item));
      await stand.rest();
    }

    stand.show('mafia-day');
    await stand.rest();
    await menu('Leave the Game');
    expect(
      find.textContaining('You cannot come back into this round. '),
      findsOne,
    );
    await tester.tap(find.text('Cancel'));
    await stand.rest();
    expect(stand.gateway.actions, isEmpty);
    await menu('Remove a Player');
    await tester.tap(find.text('Mira').last);
    await stand.rest();
    expect(stand.gateway.actions, isEmpty);
    await tester.tap(find.text('Remove'));
    await stand.rest();
    expect(stand.gateway.actions, [
      {'do': 'remove', 'player': 'p1'},
    ]);

    // The round ended while I thought about it.
    stand.gateway.actions.clear();
    await menu('Leave the Game');
    stand.show('mafia-end-town');
    await stand.rest();
    await tester.tap(find.text('Leave the Game'));
    await stand.rest();
    expect(stand.gateway.actions, isEmpty);
    await stand.close();
  });

  testWidgets('a menu outlives its phase and its game', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    for (final (next, item) in [
      ('mafia-vote', 'Go to the Vote'),
      (null, 'Go to the Vote'),
      (null, 'Leave the Game'),
    ]) {
      stand.show('mafia-day');
      await stand.rest();
      await tester.tap(find.byTooltip('Game options'));
      await stand.rest();
      stand.show(next);
      await stand.rest();
      await tester.tap(find.text(item));
      await stand.rest();
      expect(tester.takeException(), isNull);
      expect(find.byType(AlertDialog), findsNothing);
    }
    expect(stand.gateway.actions, isEmpty);
    await stand.close();
  });

  testWidgets('the table is of no use while the call comes back', (
    tester,
  ) async {
    final stand = Stand(tester, World());
    await stand.pump();
    stand.show('lobby-mafia');
    await stand.rest();
    void state(VoiceState state) => stand.voice
      ..state = state
      ..notifyListeners();
    state(VoiceState.joining);
    await stand.rest();
    await tester.tap(find.text('Change…'), warnIfMissed: false);
    await tester.tap(find.byTooltip('Game options'));
    await tester.tapAt(
      tester.getCenter(find.text('Change…')),
      buttons: kSecondaryButton,
    );
    await stand.rest();
    expect(find.byType(GameLauncher), findsNothing);
    expect(find.text('End the Game'), findsNothing);
    state(VoiceState.connected);
    await stand.rest();
    await tester.tap(find.text('Change…'));
    await stand.rest();
    expect(find.byType(GameLauncher), findsOne);
    await stand.close();
  });

  testWidgets('the lobby names who has not sat down', (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    stand.show('lobby-spy');
    await stand.rest();
    expect(find.textContaining('Not at the table yet: Guest Owl'), findsOne);
    expect(stand.table.said.value, contains('Guest Owl'));
    stand.show('lobby-few');
    await stand.rest();
    expect(find.textContaining('Not at the table yet'), findsNothing);
    await stand.close();
  });

  testWidgets('people in a row: whose turn it is comes into sight', (
    tester,
  ) async {
    final stand = Stand(tester, World(count: 12));
    stand.voice.speakers.set(const []);
    await stand.pump(size: const Size(320, 568));
    Finder seat(String session) =>
        find.byWidgetPredicate((w) => w is SeatPin && w.session == session);
    stand.show('spy-hints');
    await stand.rest();
    // Only the name that matters shows; a screen reader has them all.
    expect(find.text('Mira'), findsWidgets);
    expect(
      find.descendant(of: seat('s2').first, matching: find.text('Anton')),
      findsNothing,
    );
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(find.bySemanticsLabel('Kirill'), findsWidgets);
    semantics.dispose();
    expect(tester.getRect(seat('s1')).left, greaterThanOrEqualTo(0));
    expect(tester.getRect(seat('s11')).left, greaterThan(320));
    stand.show(
      'spy-hints',
      then: (view) =>
          ((view['stage'] as Json)['phase'] as Json)['turn'] = 'p11',
    );
    await stand.rest();
    expect(tester.getRect(seat('s11')).right, lessThanOrEqualTo(320));
    await stand.close();
  });

  testWidgets('people in a row: who talks comes into sight with a name', (
    tester,
  ) async {
    final stand = Stand(tester, World(count: 12));
    stand.voice.speakers.set(const []);
    await stand.pump(size: const Size(320, 568));
    stand.show('lobby-mafia');
    await stand.rest();
    Finder seat(String session) =>
        find.byWidgetPredicate((w) => w is SeatPin && w.session == session);
    final name = find.descendant(
      of: find.byKey(const ValueKey('s11')).first,
      matching: find.text('Pavel'),
    );
    expect(tester.getRect(seat('s11')).left, greaterThan(320));
    expect(name, findsNothing);

    stand.voice.speakers.set(['s11']);
    await stand.rest();
    expect(tester.getRect(seat('s11')).right, lessThanOrEqualTo(320));
    expect(name, findsOne);
    stand.voice.speakers.set(const []);
    await tester.pump();
    expect(name, findsNothing);
    await stand.close();
  });

  testWidgets('Howly looks at the loudest', (tester) async {
    final stand = Stand(tester, World());
    stand.voice.speakers.set(const []);
    await stand.pump(size: const Size(700, 860));
    stand.show('lobby-mafia');
    await stand.rest();
    double look() =>
        tester
                .widgetList<CustomPaint>(
                  find.descendant(
                    of: find.byType(Host),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .map((paint) => paint.painter as dynamic)
                .firstWhere((painter) => '${painter.runtimeType}' == '_Owl')
                .look
                .dx
            as double;
    double at(String session) => SeatPin.placeOf(session)!.dx;
    final people = [for (var i = 0; i < 7; i++) 's$i']
      ..sort((a, b) => at(a).compareTo(at(b)));
    stand.voice.speakers.set([people.first, people.last]);
    await stand.rest(500);
    final left = look();
    // The same two talk, the other one louder.
    stand.voice.speakers.set([people.last, people.first]);
    await stand.rest(500);
    expect(look(), greaterThan(left));
    await stand.close();
  });

  for (final (state, size, items) in const [
    ('mafia-night', Size(320, 568), ['Lena']),
    ('mafia-vote', Size(320, 568), ['Nobody', 'Lena']),
    ('mafia-day', Size(320, 568), ['Ready to Vote']),
    ('mafia-verdict-me', Size(320, 568), ['Show My Card', 'Keep It Hidden']),
    ('mafia-night', Size(844, 340), ['Lena']),
    ('mafia-vote', Size(844, 340), ['Nobody', 'Lena']),
    ('mafia-day', Size(844, 340), ['Ready to Vote']),
    ('mafia-cards', Size(844, 340), ['I Am Ready']),
    ('mafia-verdict-me', Size(844, 340), ['Show My Card', 'Keep It Hidden']),
    ('spy-last-vote', Size(844, 340), ['Lena']),
  ]) {
    testWidgets('$state at ${size.width}: what to tap is in sight', (
      tester,
    ) async {
      final stand = Stand(tester, World());
      await stand.pump(size: size);
      stand.show(state);
      await stand.rest(8000);
      final board = tester.getRect(find.byType(Board));
      for (final item in items) {
        final text = tester.getRect(
          find
              .descendant(of: find.byType(Board), matching: find.text(item))
              .first,
        );
        expect(text.bottom, lessThan(board.bottom), reason: item);
      }
      await stand.close();
    });
  }

  testWidgets('what happens now stands at the top', (tester) async {
    final stand = Stand(tester, World(count: 12));
    await stand.pump(size: const Size(390, 720));
    stand.show('mafia-day');
    await stand.rest(4500);
    double scrolled() => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(BoardScroll),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .pixels;
    await tester.drag(find.byType(BoardScroll), const Offset(0, -200));
    await stand.rest();
    expect(scrolled(), greaterThan(0));
    stand.show('mafia-day');
    await stand.rest();
    expect(scrolled(), greaterThan(0));
    stand.show('mafia-vote');
    await stand.rest();
    expect(scrolled(), 0);
    await stand.close();
  });

  testWidgets('the videos live through a game', (tester) async {
    final stand = Stand(tester, World())
      ..voice.tiles = videos(cameras: 2, share: true);
    await stand.pump();
    final video = find.byType(lk.VideoTrackRenderer);
    List<State> states() => tester.stateList(video).toList();
    final before = states();
    expect(before, hasLength(3));
    for (final state in ['lobby-spy', 'spy-hints', 'mafia-night', null]) {
      stand.show(state);
      await stand.rest();
      expect(states(), before);
    }
    tester.view.physicalSize = const Size(390, 720);
    stand.show('mafia-day');
    await stand.rest();
    expect(states(), before);
    await stand.close();
  });

  testWidgets('night closes the microphone and darkens a light stage', (
    tester,
  ) async {
    final stand = Stand(tester, World());
    await stand.pump(brightness: Brightness.light);
    Brightness stage() =>
        Theme.of(tester.element(find.byType(Countdown))).brightness;
    stand.show('mafia-day');
    await stand.rest();
    expect(stage(), Brightness.light);
    expect(findIcon(WiselessIcons.mic), findsOne);
    stand.show('mafia-night');
    await tester.pump();
    // The sky is still light: words of the night could not be read on it.
    await tester.pump(const Duration(milliseconds: 100));
    expect(stage(), Brightness.light);
    await stand.rest();
    expect(stage(), Brightness.dark);
    expect(findIcon(WiselessIcons.mic), findsNothing);
    expect(
      find.byTooltip('The game keeps your microphone off for now'),
      findsOne,
    );
    await stand.close();
  });

  testWidgets("the channel's menu starts a game and ends it", (tester) async {
    final stand = Stand(tester, World());
    await stand.pump();
    final manager = Manager(
      gateway: stand.gateway,
      voice: stand.voice,
      chats: _Chats(),
      table: stand.table,
      preferences: stand.voice.preferences,
      toast: (_) {},
      openSettings: () {},
    );
    Future<void> open() async {
      manager.channelMenu(
        tester.element(find.byType(CallArea)),
        Offset.zero,
        stand.gateway.channels.single,
      );
      await stand.rest();
    }

    Future<void> away() async {
      await tester.tapAt(const Offset(1100, 700));
      await stand.rest();
    }

    void play(GameKind? game) {
      final view = stand.gateway.channels.single;
      stand.gateway.channels = [
        ChannelView(
          channel: view.channel,
          locked: false,
          permissions: view.permissions,
          participants: view.participants,
          game: game,
        ),
      ];
    }

    await open();
    expect(find.text('End the Game'), findsOne);
    await away();
    play(null);
    await open();
    await tester.tap(find.text('Start a Game…'));
    await stand.rest();
    expect(find.byType(GameLauncher), findsOne);
    await tester.tap(find.text('Open the Table'));
    await stand.rest();
    expect((stand.gateway.actions.single! as Map)['do'], 'open');
    stand.gateway.games = [];
    await open();
    expect(find.text('Start a Game…'), findsNothing);
    await away();
    await stand.close();
  });

  group('my card', () {
    late Stand stand;
    late List<bool> turned;

    Future<void> lay(WidgetTester tester) async {
      stand = Stand(tester, World());
      turned = [];
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(400, 600);
      addTearDown(tester.view.reset);
      stand.show('spy-hints');
      await tester.pumpWidget(
        MaterialApp(
          theme: gameTheme(Brightness.dark),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                height: 1200,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SecretCard(
                    table: stand.table,
                    said: 'The spy',
                    onTurned: turned.add,
                    front: const Text('secret'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final card = find.byType(PlayingCard);

    testWidgets('a hold peeks, a tap turns it over and back', (tester) async {
      await lay(tester);
      expect(find.text('secret'), findsNothing);
      final finger = await tester.startGesture(tester.getCenter(card));
      await stand.rest();
      expect(find.text('secret'), findsOne);
      await finger.up(timeStamp: const Duration(seconds: 2));
      await stand.rest();
      expect(find.text('secret'), findsNothing);
      await tester.tap(card);
      await stand.rest();
      expect(find.text('secret'), findsOne);
      await tester.tap(card);
      await stand.rest();
      expect(find.text('secret'), findsNothing);
      expect(turned, [true, false, true, false]);
      await stand.close();
    });

    testWidgets('a finger that scrolls leaves it as it was', (tester) async {
      await lay(tester);
      await tester.drag(card, const Offset(0, -120));
      await stand.rest();
      expect(find.text('secret'), findsNothing);
      await stand.close();
    });

    testWidgets('the keyboard and a screen reader turn it too', (tester) async {
      final semantics = tester.ensureSemantics();
      await lay(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await stand.rest();
      expect(find.text('secret'), findsOne);
      expect(find.bySemanticsLabel('The spy'), findsOne);
      tester.semantics.tap(find.semantics.byLabel('Your card'));
      await stand.rest();
      expect(find.text('secret'), findsNothing);
      expect(find.bySemanticsLabel('The spy'), findsNothing);
      semantics.dispose();
      await stand.close();
    });

    testWidgets('is covered when the app goes out of sight', (tester) async {
      await lay(tester);
      await tester.tap(card, kind: PointerDeviceKind.mouse);
      await stand.rest();
      expect(find.text('secret'), findsOne);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await stand.rest();
      expect(find.text('secret'), findsNothing);
      await stand.close();
    });
  });

  testWidgets('nothing moves for who asked the system for that', (
    tester,
  ) async {
    final stand = Stand(tester, World());
    await stand.pump(still: true);
    stand.show('lobby-spy');
    await tester.pump();
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
    stand.show('spy-end-convicted');
    await tester.pump();
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
    await stand.close();
  });
}
