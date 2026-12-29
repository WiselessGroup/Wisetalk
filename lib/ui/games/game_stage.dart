// The stage of a call, and the table when something is played: the people
// behind its far edge, or beside it when their cameras are on and there is
// room. The buttons of the call lie on it too.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/game_table.dart';
import '../../data/games.dart';
import 'board.dart';
import 'look.dart';
import 'mafia/light.dart';
import 'mafia/mafia_backdrop.dart';
import 'mafia/town.dart';

/// Where the people of the call are.
enum Seating {
  /// All over the stage: nothing is played.
  open,

  /// In rows behind the table.
  behind,

  /// In one row to swipe through, where the table needs the height.
  row,

  /// In a narrow column beside the table.
  beside,
}

class GameStage extends StatefulWidget {
  const GameStage({
    super.key,
    required this.table,
    required this.video,
    required this.enlarged,
    required this.people,
    required this.controls,
  });

  final GameTable table;

  /// Somebody's camera or screen is on the stage.
  final bool video;

  /// One picture was made large: it gets more of the room than the table.
  final bool enlarged;
  final Widget Function(Seating seating) people;
  final Widget controls;

  @override
  State<GameStage> createState() => _GameStageState();
}

class _GameStageState extends State<GameStage> {
  // Videos and a finger on the microphone stay as they are when a game comes
  // or goes, or the window changes its shape.
  final _people = GlobalKey();
  final _controls = GlobalKey();
  final _board = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final controls = KeyedSubtree(key: _controls, child: widget.controls);
    final game = widget.table.game;
    if (game == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _seated(Seating.open)),
          controls,
        ],
      );
    }
    final stage = game.stage;
    final light = stage is MafiaView
        ? lightOf(
            stage,
            risen:
                holdsStill(context) ||
                MafiaDesk.of(widget.table).risen == chapterOf(stage.phase),
          )
        : null;
    final brightness = light == Light.night
        ? Brightness.dark
        : Theme.of(context).brightness;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (light != null)
          ExcludeSemantics(
            child: MafiaBackdrop(
              light: light,
              beside: widget.video,
              crowded: game.players.length > 10,
            ),
          ),
        _Lit(
          theme: gameTheme(brightness, light?.sky(brightness)),
          sky: light != null,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                _room(constraints.biggest, controls, light != null),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: ValueListenableBuilder(
            valueListenable: widget.table.said,
            builder: (context, said, _) => Semantics(
              liveRegion: true,
              label: said,
              child: const SizedBox.square(dimension: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _seated(Seating seating) =>
      KeyedSubtree(key: _people, child: widget.people(seating));

  Widget _room(Size size, Widget controls, bool town) {
    final Size(:width, :height) = size;
    // A phone that lies on its side has room only across.
    final lying = width >= 544 && height < 470;
    final board = Board(key: _board, table: widget.table, low: lying);
    if (lying) {
      // With the keyboard up there is room for the table alone.
      final cramped = height < 220;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Offstage(
            offstage: cramped,
            child: SizedBox(
              width: width * 0.3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _seated(Seating.beside)),
                  controls,
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(cramped ? 8 : 0, 4, 8, 0),
              child: town
                  ? board
                  : Wood(
                      radius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      child: board,
                    ),
            ),
          ),
        ],
      );
    }
    if (widget.video && width >= 832) {
      final share = widget.enlarged
          ? (width * 0.34).clamp(352.0, 640.0)
          : (width * 0.5).clamp(416.0, 960.0);
      return Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _seated(Seating.beside)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 8, 0),
                  child: SizedBox(
                    width: share,
                    child: town
                        ? board
                        : Wood(radius: BorderRadius.circular(28), child: board),
                  ),
                ),
              ],
            ),
          ),
          controls,
        ],
      );
    }
    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: board),
        controls,
      ],
    );
    // With the keyboard up on a phone there is room for the table alone.
    final cramped = height < 400;
    final seats = height * (widget.enlarged ? 0.58 : 0.34);
    final row = width < 640 || height < 720;
    return Column(
      children: [
        Offstage(
          offstage: cramped,
          child: widget.video
              ? SizedBox(
                  width: width,
                  height: seats,
                  child: _seated(Seating.row),
                )
              : ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: height * 0.36),
                  child: _seated(row ? Seating.row : Seating.behind),
                ),
        ),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1152),
            child: town
                ? table
                : Wood(
                    radius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    child: table,
                  ),
          ),
        ),
      ],
    );
  }
}

/// The colors of what lies on the stage. Between day and night the sky takes
/// its time, and the words turn over half way: at once they would have its
/// color for a while.
class _Lit extends StatefulWidget {
  const _Lit({required this.theme, required this.sky, required this.child});

  final ThemeData theme;

  /// There is a sky behind it, not the table.
  final bool sky;
  final Widget child;

  @override
  State<_Lit> createState() => _LitState();
}

class _LitState extends State<_Lit> {
  late ThemeData _theme = widget.theme;
  Timer? _turning;

  @override
  void didUpdateWidget(_Lit old) {
    super.didUpdateWidget(old);
    final turns =
        widget.sky &&
        old.sky &&
        widget.theme.brightness != _theme.brightness &&
        !holdsStill(context);
    if (!turns) {
      _turning?.cancel();
      _turning = null;
      _theme = widget.theme;
      return;
    }
    _turning ??= Timer(halfDark, () {
      _turning = null;
      setState(() => _theme = widget.theme);
    });
  }

  @override
  void dispose() {
    _turning?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Theme(data: _theme, child: widget.child);
}
