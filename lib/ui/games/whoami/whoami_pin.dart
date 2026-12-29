import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pins.dart';
import 'memory.dart';
import 'note.dart';
import 'once.dart';
import 'scene.dart';

/// The note itself is only on a camera's picture: without one the table has
/// the faces and the notes.
Pin? whoAmIPin(
  BuildContext context,
  GameTable table,
  WhoAmIView view,
  Player player,
  PinPlace place,
) => Pin(
  ring: view.turn == player.id ? PinRing.turn : null,
  badge: _badge(context, table, view, player),
  note: place == PinPlace.tile && view.phase is! WhoAmIChoosing
      ? LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final strip = width < 104;
            return WornNote(
              table: table,
              view: view,
              player: player,
              size: strip ? 10 : (width * 0.085).clamp(10.5, 17),
              lines: strip ? 1 : 2,
              strip: strip,
            );
          },
        )
      : null,
);

Widget? _badge(
  BuildContext context,
  GameTable table,
  WhoAmIView view,
  Player player,
) {
  final texts = AppLocalizations.of(context);
  final palette = context.palette;
  Widget icon(WiselessIconData icon, String label, Color color) => Enter.stamp(
    key: ValueKey(label),
    child: Tooltip(
      message: label,
      child: WiselessIcon(icon, size: 16, strokeWidth: 3, color: color),
    ),
  );
  Widget mark(Answer answer) =>
      icon(answer.icon, texts.answer(answer), switch (answer) {
        Answer.yes => palette.speaking,
        Answer.no => palette.error,
        Answer.unsure => palette.muted,
      });
  Widget rank(int place) => Enter.stamp(
    child: Tooltip(
      message: texts.gamesWhoPlace(place),
      child: Text(
        '$place',
        semanticsLabel: texts.gamesWhoPlace(place),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFE9BD5B)
              : const Color(0xFF7A5200),
        ),
      ),
    ),
  );

  /// The table says it first, after its drums. Until then a right guess looks
  /// like a wrong one.
  Widget tried(String guess, {required bool right}) => Once(
    key: ValueKey(guess),
    length: drumroll,
    builder: (context, t, _) => t < 1
        ? WiselessIcon(
            WiselessIcons.circleQuestionMark,
            size: 16,
            color: palette.text,
          )
        : right
        ? rank(view.standingOf(player.id)!.place!)
        : mark(Answer.no),
  );
  Widget done(String label) =>
      icon(WiselessIcons.check, label, palette.speaking);

  final id = player.id;
  final event = Memory.of(table).event;
  return switch (view.phase) {
    WhoAmIChoosing(:final ready) when ready.contains(id) => done(
      texts.gamesWhoReady,
    ),
    WhoAmIJudging(:final voted) when voted.contains(id) => done(
      texts.gamesWhoJudgeVoted,
    ),
    WhoAmIQuestions(:final answers) when answers.containsKey(id) => mark(
      answers[id]!,
    ),
    WhoAmIQuestions(last: LastAnswer(:final guess?, :final answer), :final left)
        when view.justTurnedOver(id) =>
      tried('$guess $left', right: answer == Answer.yes),
    WhoAmIFinished() when event is Tried && event.player == id => tried(
      'the last',
      right: event.right,
    ),
    _ => switch (view.standingOf(id)?.place) {
      null => null,
      final place => rank(place),
    },
  };
}
