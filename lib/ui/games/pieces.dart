// What all three games are put together from: people at the table, votes, the
// candle, the words of a phase, the end of a round.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../data/game_table.dart';
import '../../data/games.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import '../common.dart';
import 'look.dart';
import 'words.dart';

/// Has a screen reader say [text] when it changes. Anybody near may hear it
/// too, so no secrets.
class Announce extends StatefulWidget {
  const Announce({
    super.key,
    required this.table,
    required this.text,
    required this.child,
  });

  final GameTable table;
  final String text;
  final Widget child;

  @override
  State<Announce> createState() => _AnnounceState();
}

class _AnnounceState extends State<Announce> {
  @override
  void initState() {
    super.initState();
    _say();
  }

  @override
  void didUpdateWidget(Announce old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _say();
  }

  void _say() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.table.announce(widget.text);
  });

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Somebody's avatar on wood or paper, which would shine through the app's
/// usual one.
class PlayerFace extends StatelessWidget {
  const PlayerFace({
    super.key,
    required this.table,
    required this.player,
    required this.size,
    this.faded = false,
    this.rings = true,
  });

  final GameTable table;
  final Player player;
  final double size;
  final bool faded;

  /// Ringed in green while they talk.
  final bool rings;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.all(size > 40 ? 6 : 3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.palette.cell,
              ),
            ),
          ),
          Avatar(
            name: table.called(player),
            size: size,
            image: table.avatarOf(player),
            speaking: rings ? table.speaks(player) : null,
            dimmed: faded,
          ),
        ],
      ),
    ),
  );
}

/// Somebody at the table, for the table itself: their tile stays on the
/// stage. With [onPressed] it is a button that picks them.
class PlayerChip extends StatelessWidget {
  const PlayerChip({
    super.key,
    required this.table,
    required this.player,
    this.size = 48,
    this.row = false,
    this.done,
    this.dim = false,
    this.wins = false,
    this.chosen = false,
    this.enabled = true,
    this.onPressed,
    this.child,
  });

  final GameTable table;
  final Player player;

  /// Of the avatar.
  final double size;

  /// The name beside the avatar instead of under it.
  final bool row;

  /// They did their part, and what it was: "Voted", "Ready".
  final String? done;

  /// Out of the round.
  final bool dim;

  /// Show how many rounds they have won.
  final bool wins;

  /// The one I picked.
  final bool chosen;
  final bool enabled;
  final VoidCallback? onPressed;

  /// After the name: vote chips, a role.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final look = GameLook.of(context);
    final texts = AppLocalizations.of(context);
    final (icon, state) = player.gone
        ? (WiselessIcons.logOut, texts.gamesSeatGone)
        : player.dropped
        ? (WiselessIcons.unplug, texts.gamesSeatDropped)
        : (WiselessIcons.check, done);
    final isDone = !player.gone && !player.dropped;
    final name = Text(
      player.id == table.me?.id ? texts.gamesSeatYou : table.called(player),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        height: 1.25,
        fontWeight: FontWeight.w500,
        color: palette.text,
      ),
    );
    final parts = [
      Stack(
        clipBehavior: Clip.none,
        children: [
          PlayerFace(
            table: table,
            player: player,
            size: size,
            faded: dim || player.gone || player.dropped,
          ),
          if (state != null)
            Positioned(
              right: -2,
              bottom: -2,
              child: Tooltip(
                message: state,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? palette.speaking : look.woodDark,
                  ),
                  child: WiselessIcon(
                    icon,
                    size: 13,
                    strokeWidth: 3,
                    color: isDone ? look.onSuccess : palette.text,
                  ),
                ),
              ),
            ),
        ],
      ),
      SizedBox(width: 10, height: row ? 0 : 5),
      if (row) Expanded(child: name) else name,
      if (wins && player.wins > 0)
        Semantics(
          label: texts.gamesSeatWins(player.wins),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WiselessIcon(
                WiselessIcons.trophy,
                size: 13,
                color: palette.muted,
              ),
              const SizedBox(width: 3),
              Text(
                '${player.wins}',
                style: TextStyle(fontSize: 12, color: palette.muted),
              ),
            ],
          ),
        ),
      ?child,
    ];
    final content = Padding(
      padding: row
          ? const EdgeInsets.fromLTRB(6, 6, 10, 6)
          : const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: row
          ? Row(children: parts)
          : Column(mainAxisSize: MainAxisSize.min, children: parts),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: chosen
          ? BorderSide(color: palette.accentText, width: 2)
          : BorderSide.none,
    );
    return MergeSemantics(
      child: Semantics(
        button: onPressed != null,
        enabled: onPressed == null ? null : enabled,
        selected: onPressed == null ? null : chosen,
        child: Material(
          color: chosen ? look.woodLight : Colors.transparent,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            hoverColor: look.woodLight,
            focusColor: look.woodLight,
            onTap: enabled ? onPressed : null,
            child: SizedBox(width: row ? null : 92, child: content),
          ),
        ),
      ),
    );
  }
}

/// Who voted for something, as their small faces landing one after another.
class VoteChips extends StatelessWidget {
  const VoteChips({
    super.key,
    required this.table,
    required this.by,
    this.from = 0,
    this.step = 0,
  });

  final GameTable table;

  /// Ids of players.
  final List<String> by;

  /// How many landed before these, so that several rows make one reveal.
  final int from;

  /// Milliseconds between two votes; 0 for votes that come in by themselves.
  final int step;

  @override
  Widget build(BuildContext context) {
    if (by.isEmpty) return const SizedBox.shrink();
    final wood = GameLook.of(context).wood;
    return Semantics(
      label: AppLocalizations.of(context)
          .gamesVotedBy(by.map(table.nameOf).join(', ')),
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final (index, id) in by.indexed)
            if (table.player(id) case final voter?)
              Enter.stamp(
                key: ValueKey(id),
                delay: (from + index) * step,
                // Each a little over the one before it.
                child: Align(
                  widthFactor: 0.8,
                  child: Tooltip(
                    message: table.called(voter),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: wood,
                      ),
                      child: PlayerFace(
                        table: table,
                        player: voter,
                        size: 28,
                        rings: false,
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// What is left of the phase: a candle that burns down, and the figures.
class Countdown extends StatelessWidget {
  const Countdown({super.key, required this.table, this.until});

  final GameTable table;

  /// What it burns down to, where that is not the end of what the banner says.
  final String? until;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: table.left,
    builder: (context, left, _) {
      if (left == null) return const SizedBox.shrink();
      final palette = context.palette;
      final texts = AppLocalizations.of(context);
      final late = left <= 10;
      final share = table.span == 0
          ? 0.0
          : (left * 1000 / table.span).clamp(0.0, 1.0);
      // Where a second takes off less than a pixel, frames in between would
      // show nothing and keep the screen busy for the whole phase.
      final smooth =
          _Candle.burns *
              MediaQuery.devicePixelRatioOf(context) *
              1000 /
              table.span >
          1;
      return RepaintBoundary(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder(
              tween: Tween<double>(end: share),
              duration: smooth
                  ? motion(context, const Duration(seconds: 1))
                  : Duration.zero,
              builder: (context, share, _) => CustomPaint(
                size: const Size(20, 44),
                painter: _Candle(share, GameLook.of(context).woodDark),
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              liveRegion: late,
              label: late && left > 0
                  ? texts.gamesTenSeconds
                  : texts.gamesTimeLeft(clock(left)),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clock(left),
                    style: TextStyle(
                      fontSize: 21,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: late ? palette.error : palette.text,
                    ),
                  ),
                  if (until case final until?)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 96),
                      child: Text(
                        until,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          color: palette.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Candle extends CustomPainter {
  const _Candle(this.share, this.foot);

  final double share;
  final Color foot;

  /// How much of the wax burns down; a stub always stays.
  static const burns = _wax * 0.86;
  static const _wax = 27.0;

  @override
  void paint(Canvas canvas, Size size) {
    final wax = _wax - burns * (1 - share);
    final down = _wax - wax;
    canvas
      ..drawOval(const Rect.fromLTRB(1, 38.5, 19, 43.5), Paint()..color = foot)
      ..box(5, 14 + down, 10, wax, 0xFFFEE6DE, 1.5)
      ..box(11.5, 14 + down, 3.5, wax, 0xFFECD0C8, 1.5)
      ..translate(0, down)
      ..stroke('M10 14 V10.5', 0xFF404477, 1.2)
      ..fill(
        'M10 0.5 C13.5 5 14 7 14 8.5 A4 4 0 0 1 6 8.5 C6 7 6.5 5 10 0.5 Z',
        0xFFF9B26B,
      )
      ..fill(
        'M10 5 C11.5 7.2 12 8.2 12 9.3 A2 2 0 0 1 8 9.3 C8 8.2 8.5 7.2 10 5 Z',
        0xFFFDEAC0,
      );
  }

  @override
  bool shouldRepaint(_Candle old) => old.share != share || old.foot != foot;
}

/// What happens now, what I do about it and how long there is. A screen
/// reader hears [said], or the title, when it changes: a secret goes in
/// neither.
class PhaseBanner extends StatelessWidget {
  const PhaseBanner({
    super.key,
    required this.table,
    required this.title,
    this.detail,
    this.said,
    this.turnLeft,
    this.until,
    this.children = const [],
  });

  final GameTable table;
  final String title;
  final String? detail;
  final String? said;

  /// Seconds left of what the title says, when the phase goes on after it.
  final ValueListenable<int?>? turnLeft;

  /// What the candle burns down to then.
  final String? until;

  /// Buttons under the words.
  final List<Widget> children;

  Widget _title(Palette palette) {
    final style = TextStyle(
      fontSize: 21,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: palette.text,
    );
    final turnLeft = this.turnLeft;
    if (turnLeft == null) return Text(title, style: style);
    return ValueListenableBuilder(
      valueListenable: turnLeft,
      builder: (context, left, _) => Text.rich(
        semanticsLabel: title,
        TextSpan(
          text: title,
          children: [
            if (left != null)
              TextSpan(
                text: '  ${clock(left)}',
                style: TextStyle(
                  color: left <= 10 ? palette.error : palette.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        style: style,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Announce(
      table: table,
      text: said ?? title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 16,
            children: [
              Expanded(
                child: Enter.settle(
                  key: ValueKey(title),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(header: true, child: _title(palette)),
                      if (detail case final detail?)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            detail,
                            style: TextStyle(
                              fontSize: 15,
                              color: palette.muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Countdown(table: table, until: until),
            ],
          ),
          if (children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(spacing: 8, runSpacing: 8, children: children),
            ),
        ],
      ),
    );
  }
}

/// The end of a round: who won and why, whatever the game turns over
/// ([child]), and the way to the next one.
class Results extends StatelessWidget {
  const Results({
    super.key,
    required this.table,
    required this.title,
    required this.winners,
    this.detail,
    this.roster = true,
    this.child,
  });

  final GameTable table;
  final String title;
  final String? detail;

  /// Ids of those who won; empty when nobody did.
  final List<String> winners;

  /// Show the winners in a row; off when [child] has them already.
  final bool roster;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final detail = this.detail;
    return Announce(
      table: table,
      text: detail == null ? title : '$title. $detail',
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            SizedBox(width: constraints.maxWidth),
            // Behind the words.
            if (winners.contains(table.me?.id))
              const Positioned(
                left: 0,
                right: 0,
                top: -32,
                height: 320,
                child: Feathers(),
              ),
            Column(
              spacing: 24,
              children: [
                Enter.stamp(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 544),
                    child: Column(
                      spacing: 8,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: (16 + constraints.maxWidth * 0.03)
                                  .clamp(24, 40),
                              height: 1.1,
                              letterSpacing: -0.4,
                              fontWeight: FontWeight.w700,
                              color: palette.text,
                            ),
                          ),
                        ),
                        if (detail != null)
                          Text(
                            detail,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: palette.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (table.manages)
                  FilledButton.icon(
                    icon: const WiselessIcon(WiselessIcons.rotateCcw, size: 18),
                    label: Text(texts.gamesResultsAgain),
                    onPressed: () => table.send(GameAction.again),
                  )
                else
                  Text(
                    texts.gamesResultsWait,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.muted),
                  ),
                if (roster && winners.isNotEmpty)
                  Semantics(
                    label: texts.gamesResultsWinners,
                    explicitChildNodes: true,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 4,
                      children: [
                        for (final (index, id) in winners.indexed)
                          if (table.player(id) case final player?)
                            Enter.settle(
                              delay: 250 + index * 90,
                              child: PlayerChip(
                                table: table,
                                player: player,
                                wins: true,
                              ),
                            ),
                      ],
                    ),
                  ),
                ?child,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// For who won: a few owl feathers come down over the table, once.
class Feathers extends StatefulWidget {
  const Feathers({super.key});

  @override
  State<Feathers> createState() => _FeathersState();
}

class _FeathersState extends State<Feathers>
    with SingleTickerProviderStateMixin {
  late final _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3960),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!holdsStill(context) && _fall.isDismissed) _fall.forward();
  }

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _Falling(_fall))),
  );
}

class _Falling extends CustomPainter {
  _Falling(this.fall) : super(repaint: fall);

  final Animation<double> fall;

  /// Where across, after how many milliseconds, turned how, how large.
  static const _feathers = [
    (0.08, 0, -40.0, 24.0, 0xFF9C87D1),
    (0.24, 380, 30.0, 18.0, 0xFFA2B7F9),
    (0.41, 140, -20.0, 29.0, 0xFFFEE6DE),
    (0.58, 560, 45.0, 19.0, 0xFF9C87D1),
    (0.73, 240, -35.0, 26.0, 0xFFA2B7F9),
    (0.90, 460, 25.0, 21.0, 0xFFFEE6DE),
  ];

  /// On the way down: when, how far aside and down, turned how much of the
  /// feather's own turn, how much there is to see.
  static const _way = [
    (0.0, 0.0, -32.0, 1.0, 0.0),
    (0.12, 9.6, 4.0, 0.4, 1.0),
    (0.35, 28.8, 80.0, -0.7, 1.0),
    (0.65, -19.2, 176.0, 0.8, 1.0),
    (1.0, 12.8, 288.0, -0.5, 0.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final now = fall.value * 3960;
    for (final (x, delay, turn, width, color) in _feathers) {
      final t = (now - delay) / 3400;
      if (t <= 0 || t >= 1) continue;
      final next = _way.indexWhere((at) => at.$1 > t);
      final (t0, x0, y0, r0, o0) = _way[next - 1];
      final (t1, x1, y1, r1, o1) = _way[next];
      final part = Curves.easeInOut.transform((t - t0) / (t1 - t0));
      double between(double a, double b) => a + (b - a) * part;
      final alpha = (between(o0, o1) * 255).round() << 24;
      int seen(int color) => alpha | (color & 0xFFFFFF);
      canvas.placed(
        size.width * x + between(x0, x1),
        between(y0, y1),
        degrees: turn * between(r0, r1),
        scale: width / 20,
        () => canvas
          ..fill('M10 0 C20 10 19 27 10.5 37 C1 27 0 10 10 0 Z', seen(color))
          ..stroke('M10 7 L10.5 47', seen(0x404477), 1.2, round: true),
      );
    }
  }

  @override
  bool shouldRepaint(_Falling old) => old.fall != fall;
}
