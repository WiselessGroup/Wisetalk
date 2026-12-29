// Every state of every game, drawn with real letters into PNGs to look at:
//
//   SHOTS=/some/folder flutter test test/games/shots_test.dart
//
// Without SHOTS it does nothing. ONLY=<regexp> takes the shots whose name
// fits, and SHOT adds one of your own, words apart by spaces:
//
//   SHOT="mafia-night phone light seat=doctor players=9 picked lang=ru"
//
// A state of World.states first, then in any order: desktop, phone, small,
// tablet, wide, lying or 800x600; light; still; long, dropped, gone, picked,
// nomanage, words, hard, used, nolimit; themes=2; accusing, naming; at=300
// (milliseconds after it came), from=spy-hints (the state before it); sharing;
// cameras=3; share; seat=, players=, lang=, scale=1.5; scroll=300; up (my card
// turned over), launch, launched (its settings open), rules, menu.
// The state `none` is an empty table, and `pieces` the shared pieces.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiseless_icons/wiseless_icons.dart';
import 'package:wisetalk/data/game_table.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/ui/call_stage.dart';
import 'package:wisetalk/ui/games/board.dart';
import 'package:wisetalk/ui/games/cards.dart';
import 'package:wisetalk/ui/games/launcher.dart';
import 'package:wisetalk/ui/games/look.dart';
import 'package:wisetalk/ui/games/pieces.dart';

import '../find_icon.dart';
import 'world.dart';

const sizes = {
  'desktop': Size(1160, 860),
  'phone': Size(390, 720),
  'small': Size(320, 568),
  'tablet': Size(820, 1100),
  'wide': Size(1640, 1000),
  'lying': Size(844, 340),
};

final _usual = [
  'lobby-spy', 'lobby-spy light', 'lobby-mafia cameras=4', //
  'lobby-mafia cameras=4 share light', 'lobby-few phone light',
  'lobby-who phone', 'lobby-empty small', 'lobby-mafia players=16 long phone',
  'lobby-spy lying', 'lobby-spy players=12 long wide lang=ru',
  'lobby-spy tablet seat=watcher nomanage lang=de', 'none', 'none launch',
  'pieces',
  'pieces light',
  'none launch phone light',
  'none launched phone',
  'lobby-mafia launched',
  'lobby-who rules', 'lobby-spy menu', 'mafia-day menu phone light',
  for (final state in _states) ...[state, '$state phone light'],
];

const _states = [
  'spy-hints', 'spy-my-turn', 'spy-accusation', 'spy-last-vote', //
  'spy-judging',
  'spy-end-convicted', 'mafia-cards', 'mafia-meeting', 'mafia-night',
  'mafia-day', 'mafia-vote', 'mafia-revote', 'mafia-verdict',
  'mafia-end-town', 'mafia-end-hidden', 'who-choosing', 'who-questions',
  'who-my-turn', 'who-judging', 'who-last', 'who-finished',
];

AppLocalizations texts(BuildContext context) => AppLocalizations.of(context);

void main() {
  final folder = Platform.environment['SHOTS'];
  final own = Platform.environment['SHOT'];
  final only = RegExp(Platform.environment['ONLY'] ?? '');
  setUpAll(loadFonts);

  for (final shot in own == null ? _usual : own.split(';')) {
    final words = shot.trim().split(' ');
    final name = words.join('_').replaceAll('=', '-');
    if (!only.hasMatch(name)) continue;
    testWidgets(name, skip: folder == null, (tester) async {
      debugDisableShadows = false;
      String? value(String key) => words
          .where((w) => w.startsWith('$key='))
          .firstOrNull
          ?.substring(key.length + 1);
      final stand = Stand(
        tester,
        World(
          count: int.parse(value('players') ?? '7'),
          seat: Seat.values.byName(value('seat') ?? 'player'),
          manages: !words.contains('nomanage'),
          long: words.contains('long'),
          picked: words.contains('picked'),
          dropped: words.contains('dropped'),
          gone: words.contains('gone'),
          words: words.contains('words'),
          hard: words.contains('hard'),
          used: words.contains('used'),
          limit: !words.contains('nolimit'),
          themes: int.parse(value('themes') ?? '9'),
        ),
      );
      stand.voice
        ..screen = words.contains('sharing')
        ..tiles = videos(
          cameras: int.parse(value('cameras') ?? '0'),
          share: words.contains('share'),
        );
      final custom = words
          .map((w) => RegExp(r'^(\d+)x(\d+)$').firstMatch(w))
          .nonNulls
          .firstOrNull;
      await stand.pump(
        size: custom != null
            ? Size(double.parse(custom[1]!), double.parse(custom[2]!))
            : sizes[words.where(sizes.containsKey).firstOrNull ?? 'desktop']!,
        brightness: words.contains('light')
            ? Brightness.light
            : Brightness.dark,
        language: value('lang') ?? 'en',
        still: words.contains('still'),
        textScale: double.parse(value('scale') ?? '1'),
      );
      if (words.first == 'pieces') {
        stand.show('spy-hints');
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('shot'),
            child: MaterialApp(
              theme: gameTheme(
                words.contains('light') ? Brightness.light : Brightness.dark,
              ),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: Material(
                child: Wood(
                  radius: BorderRadius.zero,
                  child: _Pieces(stand.table),
                ),
              ),
            ),
          ),
        );
        await stand.rest();
        await tester.tap(find.byType(SecretCard));
        await stand.rest(1600);
        await stand.shoot('$folder/$name.png');
        debugDisableShadows = true;
        return stand.close();
      }
      if (value('from') case final before?) {
        stand.show(before);
        await stand.rest(4500);
      }
      stand.show(words.first == 'none' ? null : words.first);
      await stand.rest(int.parse(value('at') ?? '4500'));
      if (words.contains('up')) {
        await tester.tap(find.byType(SecretCard));
        await stand.rest();
      }
      final context = tester.element(find.byType(CallArea));
      if (words.any((w) => w.startsWith('launch'))) {
        unawaited(launchGame(context, stand.table));
        await stand.rest();
      }
      if (words.contains('launched')) {
        await tester.scrollUntilVisible(
          find.text(texts(context).gamesLaunchSettings),
          200,
          scrollable: find
              .descendant(
                of: find.byType(GameLauncher),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(find.text(texts(context).gamesLaunchSettings));
        await stand.rest();
      }
      if (words.contains('accusing')) {
        await tester.ensureVisible(findIcon(WiselessIcons.gavel));
        await stand.rest();
        await tester.tap(findIcon(WiselessIcons.gavel));
        await stand.rest();
      }
      if (words.contains('naming')) {
        await tester.ensureVisible(findIcon(WiselessIcons.messageSquareQuote));
        await stand.rest();
        await tester.tap(findIcon(WiselessIcons.messageSquareQuote));
        await stand.rest();
        await tester.enterText(find.byType(TextField).last, 'la');
        await stand.rest();
      }
      if (value('scroll') case final down?) {
        await tester.drag(
          find
              .descendant(
                of: find.byType(BoardScroll),
                matching: find.byType(Scrollable),
              )
              .first,
          Offset(0, -double.parse(down)),
        );
        await stand.rest();
      }
      if (words.contains('rules')) {
        unawaited(showRules(context, stand.table.game!.setup.kind));
        await stand.rest();
      }
      if (words.contains('menu')) {
        await tester.tap(findIcon(WiselessIcons.ellipsis));
        await stand.rest();
      }
      await stand.shoot('$folder/$name.png');
      debugDisableShadows = true;
      await stand.close();
    });
  }
}

class _Pieces extends StatelessWidget {
  const _Pieces(this.table);

  final GameTable table;

  @override
  Widget build(BuildContext context) {
    final players = table.game!.players;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 24,
        children: [
          PhaseBanner(
            table: table,
            title: 'Lena asks, Mira answers',
            detail: 'After that Mira asks somebody else.',
            children: [
              OutlinedButton(onPressed: () {}, child: const Text('Pass')),
            ],
          ),
          Row(
            spacing: 40,
            children: [
              SecretCard(
                table: table,
                said: 'a card',
                front: const Center(
                  child: Text('Ocean liner', style: GameLook.print),
                ),
              ),
              for (final (up, awake) in [(false, true), (false, false)])
                PlayingCard(up: up, awake: awake, front: const SizedBox()),
              Expanded(
                child: Wrap(
                  children: [
                    PlayerChip(table: table, player: players[1], done: 'Voted'),
                    PlayerChip(
                      table: table,
                      player: players[2],
                      chosen: true,
                      onPressed: () {},
                    ),
                    PlayerChip(table: table, player: players[3], dim: true),
                    PlayerChip(
                      table: table,
                      player: players[4],
                      onPressed: () {},
                      child: VoteChips(table: table, by: const ['p1', 'p3']),
                    ),
                    PlayerChip(
                      table: table,
                      player: players[5],
                      row: true,
                      child: VoteChips(
                        table: table,
                        by: const ['p1', 'p3', 'p5'],
                        step: 90,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Results(
            table: table,
            title: 'The town wins',
            detail: 'No mafioso is left.',
            winners: const ['p0', 'p1', 'p3'],
          ),
        ],
      ),
    );
  }
}
