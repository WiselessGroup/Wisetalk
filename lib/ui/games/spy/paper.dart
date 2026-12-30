// What the files of the case are made of: paper and manila, a photo of
// somebody, a person in a hat.

import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pieces.dart';
import 'desk.dart';

const stampRed = Color(0xFFB8405A);

/// Of a folder, with its edge.
({Color face, Color edge}) manilaOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? (face: const Color(0xFFBE9869), edge: const Color(0xFFAB844F))
    : (face: const Color(0xFFD8AD77), edge: const Color(0xFFB98A55));

/// On manila.
const manilaInk = Color(0xFF2B2010);
const manilaInk2 = Color(0xFF38280F);

/// The largest size up to [largest] at which the longest word of [text] keeps
/// in one piece in [width].
double fitted(String text, double width, double largest) =>
    (width / (0.66 * longestPart(text))).clamp(8, largest);

/// A sheet of paper with [child] written on it: names and buttons in there
/// take its ink.
class Sheet extends StatelessWidget {
  const Sheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 12),
    this.flat = false,
  });

  final Widget child;
  final EdgeInsets padding;

  /// Lies in a folder instead of on the table.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        extensions: [
          context.palette.copyWith(
            text: GameLook.ink,
            muted: GameLook.ink2,
            accentText: GameLook.ink,
          ),
          GameLook(
            wood: look.paper,
            woodLight: const Color(0xFFFFFAF3),
            woodDark: const Color(0xFFE0CFB9),
            cork: look.cork,
            dash: look.dash,
            paper: look.paper,
            cardEdge: look.cardEdge,
            moonlight: look.moonlight,
            shadow: look.shadow,
            onSuccess: look.onSuccess,
            stage: look.stage,
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.paper,
          borderRadius: BorderRadius.circular(4),
          boxShadow: flat
              ? const [
                  BoxShadow(
                    color: Color(0x4D2B2010),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ]
              : [
                  BoxShadow(color: look.cardEdge, offset: const Offset(0, 1)),
                  BoxShadow(
                    color: look.shadow,
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: GameLook.ink),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// The printed heading of a [Sheet], with a line under it.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, this.detail, {super.key});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: GameLook.print.copyWith(fontSize: 17)),
      ),
      Text(
        detail,
        style: const TextStyle(fontSize: 13, height: 1.4, color: GameLook.ink2),
      ),
    ],
  );
}

/// Somebody's photo from the file, [width] wide.
class Polaroid extends StatelessWidget {
  const Polaroid({
    super.key,
    required this.table,
    required this.player,
    required this.width,
    this.note,
  });

  final GameTable table;
  final Player player;
  final double width;

  /// Written under the name.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final note = this.note;
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(6.5, 6.5, 6.5, 7),
      decoration: BoxDecoration(
        color: look.paper,
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          const BoxShadow(
            color: Color(0x59140E0A),
            blurRadius: 13,
            offset: Offset(0, 5.5),
          ),
          BoxShadow(color: look.cardEdge, offset: const Offset(0, 1)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 5.5,
        children: [
          // Not by the width it is given: what asks for its height does not
          // know that yet.
          SizedBox(
            height: (width - 13) / 1.1,
            width: double.infinity,
            child: ColoredBox(
              // The app's own avatars are dark in the dark.
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF8791BD)
                  : const Color(0xFF3B456A),
              child: Center(
                child: PlayerFace(
                  table: table,
                  player: player,
                  size: width * 0.56,
                ),
              ),
            ),
          ),
          Text(
            player.id == table.me?.id
                ? AppLocalizations.of(context).gamesSeatYou
                : table.called(player),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GameLook.print.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (note != null)
            Text(
              note,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GameLook.print.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: GameLook.ink2,
              ),
            ),
        ],
      ),
    );
  }
}

/// A quill, 48 across: it lies with whoever gives the hint.
void paintQuill(Canvas canvas) => canvas
  ..fill('M7 42 C14 28 24 12 43 5 C44 20 36 33 17 36 Z', 0xFF9C87D1)
  ..fill('M43 5 C44 20 36 33 17 36 C27 27 36 17 43 5 Z', 0xFF7B67B3)
  ..stroke('M4 46 C12 31 24 18 39 9', 0xFF404477, 2);

/// The picture of a word: its emoji, or its first letter.
class WordPicture extends StatelessWidget {
  const WordPicture({super.key, required this.word, required this.name});

  final Character word;
  final String name;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColoredBox(
      color: const Color(0xFF26314A),
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FittedBox(
            child: Text(
              word.emoji ?? name.characters.first,
              textScaler: TextScaler.noScaling,
              style: word.emoji == null
                  ? GameLook.print.copyWith(color: const Color(0xFFFEE6DE))
                  : null,
            ),
          ),
        ),
      ),
    ),
  );
}
