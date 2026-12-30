// The table: its wood, its title and controls, what lies on it, and what can
// be done with the game itself.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../data/game_table.dart';
import '../../data/games.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import '../common.dart';
import '../menus.dart';
import '../settings_sheet.dart';
import 'art.dart';
import 'host.dart';
import 'launcher.dart';
import 'lobby.dart';
import 'look.dart';
import 'mafia/mafia_round.dart';
import 'spy/spy_round.dart';
import 'whoami/whoami_round.dart';
import 'words.dart';

/// Narrower than this, a board puts one thing under the other.
const wideBoard = 640.0;

/// Lower than this, it leaves out what can wait: a phone on its side, or a
/// small one.
const lowBoard = 330.0;

/// Does what cannot be undone, and asks first while the cards are out:
/// somebody would lose the round.
Future<void> _sure(
  BuildContext context,
  GameTable table,
  GameAction then, {
  required String title,
  required String message,
  required String action,
}) async {
  (String, int, bool)? scene() => switch (table.game) {
    null => null,
    final game => (game.id, game.round, game.running),
  };
  final now = scene();
  final sure =
      table.game?.running != true ||
      await confirm(context, title: title, message: message, action: action);
  if (sure && scene() == now) table.send(then);
}

Future<void> endGame(BuildContext context, GameTable table) {
  final texts = AppLocalizations.of(context);
  return _sure(
    context,
    table,
    GameAction.close,
    title: texts.gamesEndTitle,
    message: texts.gamesEndMessage,
    action: texts.gamesEnd,
  );
}

Future<void> _leave(BuildContext context, GameTable table) {
  final texts = AppLocalizations.of(context);
  final setup = table.game?.setup;
  return _sure(
    context,
    table,
    GameAction.leave,
    title: texts.gamesLeaveTitle,
    message: [
      texts.gamesLeaveMessage,
      if (setup is MafiaSetup && setup.hush) texts.gamesMafiaHushFallen,
    ].join(' '),
    action: texts.gamesMenuLeave,
  );
}

Future<void> _remove(BuildContext context, GameTable table, Player player) {
  final texts = AppLocalizations.of(context);
  return _sure(
    context,
    table,
    GameAction.remove(player.id),
    title: texts.gamesRemoveTitle(table.called(player)),
    message: texts.gamesRemoveMessage,
    action: texts.gamesRemoveAction,
  );
}

Future<void> showRules(BuildContext context, GameKind game) =>
    showSettingsSheet<void>(
      context,
      builder: (_) => Builder(
        builder: (context) {
          final texts = AppLocalizations.of(context);
          final palette = context.palette;
          return SettingsSheet(
            title: texts.gamesRulesTitle(texts.gameName(game)),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: GameArt(game),
                    ),
                  ),
                ),
              ),
              Column(
                spacing: 12,
                children: [
                  for (final (index, rule) in texts.gameRules(game).indexed)
                    MergeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${index + 1}.',
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: palette.muted,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              rule,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: palette.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );

/// Asks first, unless it is nearly over anyway.
Future<void> skipPhase(BuildContext context, GameTable table) async {
  final texts = AppLocalizations.of(context);
  (Type, int?, String?)? moment() => switch (table.game) {
    null => null,
    final game => (phaseOf(game.stage), game.deadline, turnOf(game.stage)),
  };
  final now = moment();
  final skip = switch (table.game) {
    null => null,
    final game => texts.skipOf(game.stage),
  };
  // The phase ended under the open menu.
  if (skip == null) return;
  final sure =
      (table.left.value ?? 11) <= 10 ||
      await confirm(
        context,
        title: texts.gamesSkipTitle,
        message: texts.gamesSkipMessage,
        action: skip,
      );
  if (sure && moment() == now) table.send(GameAction.next);
}

/// From the ⋯ of the table and from its right button.
Future<void> showGameMenu(
  BuildContext context,
  Offset at,
  GameTable table,
) async {
  final game = table.game;
  if (game == null || table.reconnecting) return;
  final texts = AppLocalizations.of(context);
  final others = [
    for (final p in game.players)
      if (p.id != game.you && !p.gone) p,
  ];
  // The game may be over by the time something is chosen.
  PopupMenuEntry<VoidCallback> item(
    String label,
    VoidCallback then, {
    bool danger = false,
  }) => menuAction(context, label, () {
    if (context.mounted) then();
  }, danger: danger);
  await showActions(context, at, [
    item(texts.gamesRulesOpen, () => showRules(context, game.setup.kind)),
    if (table.playing)
      item(
        game.running ? texts.gamesMenuLeave : texts.gamesLobbyGetUp,
        () => _leave(context, table),
      ),
    if (table.manages) ...[
      const PopupMenuDivider(),
      if (texts.skipOf(game.stage) case final skip?)
        item(skip, () => skipPhase(context, table))
      else if (game.stage is Lobby)
        item(texts.gamesMenuChange, () => launchGame(context, table)),
      if (others.isNotEmpty)
        item(
          texts.gamesMenuRemove,
          () => showActions(context, at, [
            for (final player in others)
              item(table.called(player), () => _remove(context, table, player)),
          ]),
        ),
      item(texts.gamesEnd, () => endGame(context, table), danger: true),
    ],
  ]);
}

class Board extends StatelessWidget {
  const Board({super.key, required this.table, this.low = false});

  final GameTable table;

  /// On a phone that lies on its side: every line counts.
  final bool low;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final game = table.game!;
    final stage = game.stage;
    final frozen = table.reconnecting;
    return Semantics(
      label: texts.gamesTable(texts.gameName(game.setup.kind)),
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        child: MenuArea(
          onMenu: (at) => unawaited(showGameMenu(context, at, table)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => _Header(
                  table: table,
                  game: game,
                  width: constraints.maxWidth,
                  low: low,
                ),
              ),
              Expanded(
                // The connection is on its way back: what is here cannot be
                // used, and looks it.
                child: AbsorbPointer(
                  absorbing: frozen,
                  child: ExcludeFocus(
                    excluding: frozen,
                    child: AnimatedOpacity(
                      opacity: frozen ? 0.5 : 1,
                      duration: motion(
                        context,
                        const Duration(milliseconds: 200),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey((game.id, game.round, stage.runtimeType)),
                        child: switch (stage) {
                          Lobby() => LobbyTable(table: table, game: game),
                          SpyView() => SpyRound(table: table, view: stage),
                          MafiaView() => MafiaRound(table: table, view: stage),
                          WhoAmIView() => WhoAmIRound(
                            table: table,
                            view: stage,
                          ),
                          UnknownStage() => BoardScroll(
                            table: table,
                            child: Center(child: Text(texts.gamesNewer)),
                          ),
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the table keeps free at its left and right.
double _side(double width) => width < 480 ? 16 : 24;

class _Header extends StatelessWidget {
  const _Header({
    required this.table,
    required this.game,
    required this.width,
    required this.low,
  });

  final double width;
  final GameTable table;
  final GameView game;

  /// The name and the round share a line.
  final bool low;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final muted = palette.muted;
    final name = Semantics(
      header: true,
      child: Text(
        texts.gameName(game.setup.kind),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: low ? 15 : 17,
          fontWeight: FontWeight.w700,
          color: palette.text,
        ),
      ),
    );
    final round = game.stage is Lobby
        ? null
        : Text(
            [
              if (game.preset case final preset?) texts.say(preset.name),
              texts.gamesRound(game.round),
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: muted),
          );
    final style = low
        ? IconButton.styleFrom(
            minimumSize: const Size(48, 36),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )
        : null;
    return Padding(
      padding: EdgeInsets.fromLTRB(_side(width), low ? 2 : 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Host(
              table: table,
              game: game,
              size: low
                  ? HostSize.low
                  : width < 704
                  ? HostSize.small
                  : HostSize.large,
              child: low
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      spacing: 10,
                      children: [
                        Flexible(child: name),
                        if (round != null) Flexible(child: round),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [name, ?round],
                    ),
            ),
          ),
          IconButton(
            style: style,
            tooltip: texts.gamesRulesOpen,
            icon: WiselessIcon(
              WiselessIcons.circleQuestionMark,
              size: 20,
              color: muted,
            ),
            onPressed: () => showRules(context, game.setup.kind),
          ),
          Builder(
            builder: (button) => IconButton(
              style: style,
              tooltip: texts.gamesMenuTitle,
              icon: const WiselessIcon(WiselessIcons.ellipsis),
              color: muted,
              onPressed: table.reconnecting
                  ? null
                  : () {
                      final box = button.findRenderObject()! as RenderBox;
                      unawaited(
                        showGameMenu(
                          context,
                          box.localToGlobal(box.size.bottomLeft(Offset.zero)),
                          table,
                        ),
                      );
                    },
            ),
          ),
        ],
      ),
    );
  }
}

/// Everything on the table that may be higher than it: scrolls, is at least as
/// high as the table, fades where there is more, and says to who watches that
/// they do.
class BoardScroll extends StatefulWidget {
  const BoardScroll({
    super.key,
    required this.table,
    required this.child,
    this.padding,
  });

  final GameTable table;
  final Widget child;

  /// Follows the width of the table when not given.
  final EdgeInsets? padding;

  @override
  State<BoardScroll> createState() => _BoardScrollState();
}

class _BoardScrollState extends State<BoardScroll> {
  static const _fade = 24.0;

  /// The content keeps its state when the fade comes and goes.
  final _content = GlobalKey();

  final _scroller = ScrollController();
  Object? _chapter;

  /// What happens now, and what I do about it, stands at the top.
  Object? get _chapterNow => switch (widget.table.game) {
    null => null,
    final game => (game.id, game.round, phaseOf(game.stage)),
  };

  @override
  void initState() {
    super.initState();
    _chapter = _chapterNow;
  }

  @override
  void didUpdateWidget(BoardScroll old) {
    super.didUpdateWidget(old);
    final chapter = _chapterNow;
    if (chapter == _chapter) return;
    _chapter = chapter;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroller.hasClients) return;
      if (holdsStill(context)) return _scroller.jumpTo(0);
      unawaited(
        _scroller.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  @override
  void dispose() {
    _scroller.dispose();
    super.dispose();
  }

  /// How much of it is out of sight over and under the table, as far as it
  /// matters to the fade.
  var _hidden = (above: 0.0, below: 0.0);

  void _measure(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return;
    final hidden = (
      above: metrics.extentBefore.clamp(0.0, _fade),
      below: metrics.extentAfter.clamp(0.0, _fade),
    );
    if (hidden != _hidden && mounted) setState(() => _hidden = hidden);
  }

  Shader _shade(Rect bounds) {
    const seen = Color(0xFFFFFFFF);
    Color edge(double hidden) => seen.withValues(alpha: 1 - hidden / _fade);
    final share = (_fade / bounds.height).clamp(0.0, 0.5);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, share, 1 - share, 1],
      colors: [edge(_hidden.above), seen, seen, edge(_hidden.below)],
    ).createShader(bounds);
  }

  @override
  Widget build(BuildContext context) {
    final content = NotificationListener<ScrollMetricsNotification>(
      key: _content,
      onNotification: (event) {
        if (event.depth == 0) _measure(event.metrics);
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (event) {
          if (event.depth == 0) _measure(event.metrics);
          return false;
        },
        child: LayoutBuilder(builder: _scroll),
      ),
    );
    return _hidden == (above: 0.0, below: 0.0)
        ? content
        : ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: _shade,
            child: content,
          );
  }

  Widget _scroll(BuildContext context, BoxConstraints constraints) {
    final side = _side(constraints.maxWidth);
    final padding =
        widget.padding ??
        EdgeInsets.fromLTRB(
          side,
          constraints.maxHeight < lowBoard ? 4 : 12,
          side,
          24,
        );
    return SingleChildScrollView(
      controller: _scroller,
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (constraints.maxHeight - padding.vertical).clamp(
            0,
            double.infinity,
          ),
        ),
        child: widget.table.game?.running == true && !widget.table.playing
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [const _Watching(), widget.child],
              )
            : widget.child,
      ),
    );
  }
}

/// Under a [BoardScroll]: what has to stay in reach whatever is scrolled.
class BoardFoot extends StatelessWidget {
  const BoardFoot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = _side(constraints.maxWidth);
      return Padding(
        padding: EdgeInsets.fromLTRB(side, 8, side, 10),
        child: child,
      );
    },
  );
}

class _Watching extends StatelessWidget {
  const _Watching();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: GameLook.of(context).woodLight,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        spacing: 10,
        children: [
          WiselessIcon(
            WiselessIcons.eye,
            size: 17,
            color: context.palette.text,
          ),
          Expanded(
            child: Text(
              AppLocalizations.of(context).gamesWatching,
              style: TextStyle(fontSize: 14, color: context.palette.text),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The slab the game lies on, with the moon through a window of four panes.
class Wood extends StatelessWidget {
  const Wood({super.key, required this.child, required this.radius});

  final Widget child;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: look.shadow,
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      // Only the wood is cut to its shape: Howly looks over its edge.
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: radius,
            child: RepaintBoundary(child: CustomPaint(painter: _Grain(look))),
          ),
          child,
        ],
      ),
    );
  }
}

class _Grain extends CustomPainter {
  const _Grain(this.look);

  final GameLook look;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawColor(look.wood, BlendMode.src)
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width, 3),
        Paint()..color = look.woodLight,
      );
    final scale = (size.width / 800) > (size.height / 600)
        ? size.width / 800
        : size.height / 600;
    canvas
      ..translate((size.width - 800 * scale) / 2, 0)
      ..scale(scale);
    final grain = look.woodDark.withValues(alpha: 0.45).toARGB32();
    for (final line in const [
      'M-10 74 C140 58 220 96 400 82 S690 60 810 78',
      'M-10 150 C100 160 200 132 330 146 S600 178 810 150',
      'M-10 236 C160 214 280 250 420 240 S660 214 810 232',
      'M-10 330 C120 346 260 312 380 326 S640 356 810 330',
      'M-10 424 C150 404 250 440 430 428 S700 404 810 420',
      'M-10 520 C130 534 240 502 390 516 S650 544 810 520',
    ]) {
      canvas.stroke(line, grain, 2);
    }
    canvas.fill(
      'M520 0 H606 L530 150 H444 Z M616 0 H702 L626 150 H540 Z '
      'M439 160 H525 L444 320 H358 Z M535 160 H621 L540 320 H454 Z',
      look.moonlight.toARGB32(),
    );
  }

  @override
  bool shouldRepaint(_Grain old) => old.look != look;
}
