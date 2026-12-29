import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pieces.dart';
import 'town.dart';

/// What a line of the town lies on, against the sky.
Color sillOf(BuildContext context) => Color(
  Theme.of(context).brightness == Brightness.dark ? 0x5211111B : 0x80FFFFFF,
);

/// The count: the ballots are turned over one after another, and the one that
/// decides comes last, after a breath.
class Ballots extends StatefulWidget {
  const Ballots({
    super.key,
    required this.table,
    required this.phase,
    required this.over,
    required this.onOver,
  });

  final GameTable table;
  final MafiaVerdict phase;

  /// The last ballot has been turned.
  final bool over;
  final VoidCallback onOver;

  @override
  State<Ballots> createState() => _BallotsState();
}

class _BallotsState extends State<Ballots> {
  /// However many ballots there are, half of the phase stays for the last
  /// word.
  static const _count = 5500;
  static const _breath = 900;

  late final _order = counted(widget.phase.votes, widget.phase.out);
  late int _turned = widget.over ? _order.length : 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!widget.over) _wait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait() {
    final left = _order.length - _turned;
    final step = left <= 1 ? _breath : min(480, _count ~/ _order.length);
    _timer = Timer(Duration(milliseconds: step), () {
      if (left <= 0) return widget.onOver();
      setState(() => _turned++);
      _wait();
    });
  }

  @override
  Widget build(BuildContext context) {
    final named = {for (final vote in _order) vote.against};
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final player in widget.table.game!.players)
            if (named.contains(player.id)) _row(context, constraints, player),
          if (named.contains(null)) _row(context, constraints, null),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, BoxConstraints constraints, Player? who) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final table = widget.table;
    final over = widget.over;
    final out = widget.phase.out;
    final goes = over && who != null && who.id == out;
    final rest = over && out != null && !goes;
    final narrow = constraints.maxWidth < 448;
    final ballots = [
      for (final (at, vote) in _order.indexed)
        if (vote.against == who?.id) (by: vote.by, turned: at < _turned),
    ];
    final name = who == null
        ? Padding(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
            child: Text(
              texts.gamesMafiaVoteNobody,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: palette.muted,
              ),
            ),
          )
        : PlayerChip(table: table, player: who, row: true, size: 36, dim: rest);
    // Every ballot has its place from the start, so that the rows keep still.
    final papers = Semantics(
      label: texts.gamesVotedBy(
        ballots.map((b) => table.nameOf(b.by)).join(', '),
      ),
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: rest ? 0.6 : 1,
        duration: motion(context, const Duration(milliseconds: 400)),
        child: Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final ballot in ballots)
              SizedBox(
                key: ValueKey(ballot.by),
                width: 30,
                height: 38,
                child: ballot.turned
                    ? _Ballot(table: table, by: ballot.by)
                    : null,
              ),
          ],
        ),
      ),
    );
    final stamp = goes
        ? ExcludeSemantics(
            child: Enter.stamp(
              delay: 120,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _Stamped(texts.gamesMafiaFallVotedOut),
              ),
            ),
          )
        : null;
    final count = ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 26),
        child: Text(
          '${ballots.where((b) => b.turned).length}',
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: 26,
            height: 1.2,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: palette.text,
          ),
        ),
      ),
    );
    return AnimatedContainer(
      key: ValueKey(who?.id),
      duration: motion(context, const Duration(milliseconds: 400)),
      padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
      decoration: BoxDecoration(
        color: rest ? sillOf(context).withValues(alpha: 0) : sillOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 2,
          color: goes ? palette.error : palette.error.withValues(alpha: 0),
        ),
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Expanded(flex: 3, child: name),
                    if (stamp != null) Flexible(flex: 2, child: stamp),
                    count,
                  ],
                ),
                Padding(padding: const EdgeInsets.only(left: 6), child: papers),
              ],
            )
          : Row(
              spacing: 12,
              children: [
                SizedBox(
                  width: constraints.maxWidth < 560 ? 120 : 168,
                  child: name,
                ),
                Expanded(child: papers),
                // Kept free from the start: the papers do not move for it.
                SizedBox(width: 104, child: stamp),
                count,
              ],
            ),
    );
  }
}

/// One paper, turning over as it comes out of the box.
class _Ballot extends StatelessWidget {
  const _Ballot({required this.table, required this.by});

  final GameTable table;
  final String by;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    final voter = table.player(by);
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: motion(context, const Duration(milliseconds: 380)),
      curve: Curves.easeOutCubic,
      builder: (context, t, face) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.003)
          ..translateByDouble(0, (t - 1) * 14, 0, 1)
          ..rotateX((1 - t) * pi),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: look.paper,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: look.shadow,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          // Blank from behind.
          child: Center(child: t > 0.5 ? face : null),
        ),
      ),
      child: voter == null
          ? null
          : Tooltip(
              message: voter.name,
              child: PlayerFace(
                table: table,
                player: voter,
                size: 24,
                rings: false,
              ),
            ),
    );
  }
}

class _Stamped extends StatelessWidget {
  const _Stamped(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFB00D31);
    return Transform.rotate(
      angle: -0.12,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 164),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: GameLook.of(context).paper.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: red, width: 2.5),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GameLook.print.copyWith(fontSize: 14, color: red),
        ),
      ),
    );
  }
}
