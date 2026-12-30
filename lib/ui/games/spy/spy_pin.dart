import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../look.dart';
import '../pins.dart';
import 'desk.dart';
import 'paper.dart';

Pin? spyPin(
  BuildContext context,
  GameTable table,
  SpyView view,
  Player player,
  PinPlace place,
) {
  final texts = AppLocalizations.of(context);
  final errand = errandOf(table, view);
  // The photos of the last vote are on the table; of the people themselves
  // only cameras show more.
  final mine =
      errand != null &&
      player.id != table.me?.id &&
      (errand == Errand.accuse || place == PinPlace.tile);
  final (ring, mark) = switch (view.phase) {
    SpyHints(:final turn) when turn == player.id => (PinRing.turn, null),
    SpyAccusation(:final suspect) when suspect == player.id => (
      PinRing.danger,
      texts.gamesSpyTagSuspect,
    ),
    SpyJudging(:final spy) when spy == player.id => (
      PinRing.danger,
      texts.gamesSpyTagSpy,
    ),
    SpyFinished(:final spies) when spies.contains(player.id) => (
      PinRing.danger,
      texts.gamesSpyTagSpy,
    ),
    SpyLastVote(:final yourVote) when yourVote == player.id => (
      PinRing.danger,
      null,
    ),
    _ => (null, null),
  };
  if (ring == null && !mine) return null;
  return Pin(
    ring: ring,
    badge: ring == PinRing.turn && !(mine && place == PinPlace.avatar)
        ? Tooltip(
            message: texts.gamesSpyTurnOther(table.called(player)),
            child: const CustomPaint(size: Size.square(17), painter: _Quill()),
          )
        : null,
    note: mine
        ? _Tag(
            text: errand == Errand.accuse
                ? texts.gamesSpyTagAccuse
                : texts.gamesSpyTagVote,
            place: place,
            red: errand == Errand.accuse || ring == PinRing.danger,
            onPressed: () => pick(table, errand, player.id),
          )
        : mark == null
        ? null
        : _Tag(text: mark, place: place, red: true),
  );
}

class _Quill extends CustomPainter {
  const _Quill();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    paintQuill(canvas);
  }

  @override
  bool shouldRepaint(_Quill old) => false;
}

/// The tags on the table do the same and speak: this one is for the pointer.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.text,
    required this.place,
    required this.red,
    this.onPressed,
  });

  final String text;
  final PinPlace place;
  final bool red;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tile = place == PinPlace.tile;
    final tag = Container(
      height: tile ? 28 : 18,
      padding: EdgeInsets.symmetric(horizontal: tile ? 12 : 6),
      decoration: BoxDecoration(
        color: red ? stampRed : const Color(0xFFFBF1E6),
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: tile ? 13 : 12,
            height: 1,
            fontWeight: FontWeight.w600,
            color: red ? Colors.white : GameLook.ink,
          ),
        ),
      ),
    );
    return Enter.stamp(
      key: ValueKey(text),
      child: onPressed == null
          // On an avatar in the gap over the name, so that nobody moves when
          // somebody is accused.
          ? IgnorePointer(
              child: tile
                  ? tag
                  : Align(
                      alignment: Alignment.bottomCenter,
                      widthFactor: 1,
                      heightFactor: 0.55,
                      child: tag,
                    ),
            )
          : ExcludeSemantics(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onPressed,
                  child: tag,
                ),
              ),
            ),
    );
  }
}
