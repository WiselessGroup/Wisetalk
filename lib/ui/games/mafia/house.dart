// The town is a street of houses, one for everybody at the table. It stands
// there the whole round; what changes is the light, and what one does with a
// house.

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../look.dart';
import '../pieces.dart';
import 'light.dart';
import 'roles.dart';
import 'town.dart';

/// What the phase makes of somebody's house.
class HouseState {
  const HouseState({
    this.fallen,
    this.done,
    this.tag,
    this.marks = const [],
    this.chosen = false,
    this.quiet = false,
    this.enabled = true,
    this.onPressed,
  });

  final Fallen? fallen;

  /// They did their part, and what it was.
  final String? done;

  /// Why they cannot be chosen, or what I know of them.
  final String? tag;

  /// Who of the mafia marked it.
  final List<String> marks;
  final bool chosen;

  /// Not about them now.
  final bool quiet;
  final bool enabled;
  final VoidCallback? onPressed;
}

class Street extends StatelessWidget {
  const Street({
    super.key,
    required this.table,
    required this.players,
    required this.light,
    required this.stateOf,
    this.doorsteps = false,
    this.arrives = false,
    this.low = false,
    this.label,
  });

  final GameTable table;
  final List<Player> players;
  final Light light;
  final HouseState Function(Player player) stateOf;

  /// Room for marks under the names, in every house and whoever I am.
  final bool doorsteps;

  /// Built up house by house.
  final bool arrives;

  /// Hardly higher than a house: more of them stand in a row.
  final bool low;

  /// What one chooses here.
  final String? label;

  /// Between two houses, half of it on each side.
  static const _gap = 5.0;

  double _house(BuildContext context, double width) {
    final count = players.length;
    if (width < 448) {
      return (width / (count <= 6 ? 3 : 4) - _gap).floorToDouble();
    }
    if (low) return (width / count.clamp(5, 7) - _gap).floorToDouble();
    // A screen as tall as this has the room, and is looked at from further
    // away.
    if (MediaQuery.heightOf(context) >= 1120) return 152;
    return count <= 6
        ? 132
        : count > 10
        ? 100
        : 116;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    explicitChildNodes: true,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final house = _house(context, width);
        final dark = Theme.of(context).brightness == Brightness.dark;
        final most = (width / (house + _gap)).floor().clamp(1, 16);
        var index = 0;
        return Column(
          spacing: 10,
          children: [
            for (final row in evenRows(players.length, most))
              // The pavement runs on under the whole row.
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 6,
                      color: Color(dark ? 0xFF2A2E55 : 0xFFA894A3),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < row; i++)
                        _plot(players[index], index++, house),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _plot(Player player, int index, double width) => Padding(
    key: ValueKey(player.id),
    padding: const EdgeInsets.symmetric(horizontal: _gap / 2),
    child: Enter.settle(
      delay: arrives ? 300 + index * 45 : 0,
      child: _House(
        table: table,
        player: player,
        index: index,
        light: light,
        width: width,
        doorstep: doorsteps,
        state: stateOf(player),
      ),
    ),
  );
}

/// Where somebody of the town lives: their face is in the window. One that is
/// chosen has its lamp on and a lantern at its door.
class _House extends StatefulWidget {
  const _House({
    required this.table,
    required this.player,
    required this.index,
    required this.light,
    required this.width,
    required this.doorstep,
    required this.state,
  });

  final GameTable table;
  final Player player;

  /// The place in the street decides what the house looks like.
  final int index;
  final Light light;
  final double width;
  final bool doorstep;
  final HouseState state;

  @override
  State<_House> createState() => _HouseState();
}

class _HouseState extends State<_House> {
  bool _near = false;
  bool _focused = false;

  _Paint _paint(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;
    if (state.fallen != null) {
      return dark
          ? const _Paint(
              Color(0xFF35344A),
              Color(0xFF24233A),
              Color(0xFF1C1B2C),
            )
          : const _Paint(
              Color(0xFFD5D0D6),
              Color(0xFF8D8794),
              Color(0xFF8E8896),
            );
    }
    final index = widget.index;
    var (wall, roof) = (dark
        ? _darkPaints
        : _paints)[(index * 3 + index ~/ 5) % 5];
    if (dark && (widget.light == Light.dawn || widget.light == Light.day)) {
      // By day the sun is on them; at dusk the same colors are dim.
      wall = Color.lerp(wall, const Color(0xFFCDD6F4), 0.2)!;
      roof = Color.lerp(roof, const Color(0xFFCDD6F4), 0.2)!;
    }
    return _Paint(
      wall,
      roof,
      Color(
        widget.light == Light.night
            ? 0xFF10132A
            : dark
            ? 0xFF46507A
            : 0xFFFDF7EA,
      ),
      lamp: state.chosen || widget.light == Light.dusk
          ? 1
          : state.enabled && state.onPressed != null && (_near || _focused)
          ? 0.55
          : 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final HouseState(:fallen, :chosen, :onPressed) = widget.state;
    final player = widget.player;
    final width = widget.width;
    final scaler = MediaQuery.textScalerOf(context);
    final step = scaler.scale(11) * 1.25;
    final marks = widget.doorstep && step < 24 ? 24.0 : step;
    final words = width * 0.97 + scaler.scale(13) * 1.25 + marks + 6;
    final height = words > width * 1.367 ? words : width * 1.367;
    final small = TextStyle(fontSize: 11, height: 1.2, color: palette.text);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(width * 0.45)),
      side: _focused
          ? BorderSide(color: palette.accentText, width: 3)
          : BorderSide.none,
    );
    final house = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: TweenAnimationBuilder(
            tween: _PaintTween(end: _paint(context)),
            duration: motion(
              context,
              Duration(milliseconds: _near || chosen ? 160 : 900),
            ),
            // The name on it is made for the new color from the start.
            curve: Curves.easeOutQuart,
            builder: (context, paint, _) => CustomPaint(
              painter: _Walls(
                paint,
                _roofs[(widget.index * 2 + widget.index ~/ 5) % 5],
              ),
            ),
          ),
        ),
        Positioned(
          top: width * 0.4,
          left: width * 0.25,
          child: PlayerFace(
            table: widget.table,
            player: player,
            size: width * 0.5,
            faded: fallen != null || player.gone || player.dropped,
          ),
        ),
        Positioned(
          top: width * 0.97,
          left: 5,
          right: 5,
          child: Column(
            children: [
              Text(
                player.id == widget.table.me?.id
                    ? texts.gamesSeatYou
                    : widget.table.called(player),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: palette.text,
                ),
              ),
              if (fallen != null)
                Text(
                  switch (fallen.role) {
                    final role? => texts.role(role),
                    null => texts.fall(fallen.how),
                  },
                  semanticsLabel: [
                    texts.fall(fallen.how),
                    if (fallen.role case final role?) texts.role(role),
                  ].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small,
                )
              else if (widget.state.tag case final tag?)
                Text(
                  tag,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small,
                )
              else if (widget.state.marks.isNotEmpty)
                SizedBox(
                  height: 24,
                  child: FittedBox(
                    child: VoteChips(
                      table: widget.table,
                      by: widget.state.marks,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (fallen != null) ...[
          Positioned.fill(
            child: Enter.stamp(child: const CustomPaint(painter: _Boards())),
          ),
          Positioned(
            left: width * -0.02,
            top: width * 0.68,
            child: Gravestone(size: width * 0.26),
          ),
          if (fallen.role case final role?)
            Positioned(
              right: width * 0.02,
              top: width * 0.67,
              child: Enter.stamp(
                delay: 200,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: GameLook.of(context).paper,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: ExcludeSemantics(
                      child: RoleCoin(role, size: width * 0.26),
                    ),
                  ),
                ),
              ),
            ),
        ] else if (chosen)
          Positioned(
            right: width * 0.03,
            top: width * 0.63,
            child: _Lantern(width: width * 0.17),
          ),
        if (_mark(context, small) case final mark?)
          Positioned(top: width * 0.7, left: width * 0.57, child: mark),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: onPressed != null,
        enabled: onPressed == null ? null : widget.state.enabled,
        selected: onPressed == null ? null : chosen,
        child: AnimatedOpacity(
          opacity: widget.state.quiet && fallen == null ? 0.5 : 1,
          duration: motion(context, const Duration(milliseconds: 300)),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            child: InkWell(
              customBorder: shape,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              onHover: (on) => setState(() => _near = on),
              onFocusChange: (on) => setState(() => _focused = on),
              onTap: widget.state.enabled ? onPressed : null,
              child: SizedBox(width: width, height: height, child: house),
            ),
          ),
        ),
      ),
    );
  }

  Widget? _mark(BuildContext context, TextStyle small) {
    final player = widget.player;
    final palette = context.palette;
    final look = GameLook.of(context);
    final texts = AppLocalizations.of(context);
    final (icon, state) = player.gone
        ? (WiselessIcons.logOut, texts.gamesSeatGone)
        : player.dropped
        ? (WiselessIcons.unplug, texts.gamesSeatDropped)
        : (WiselessIcons.check, widget.state.done);
    // The stone says enough of the others.
    if (state == null || widget.state.fallen != null) return null;
    final done = !player.gone && !player.dropped;
    final size = (widget.width * 0.17).clamp(14.0, 20.0);
    return Tooltip(
      message: state,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? palette.speaking : look.woodDark,
        ),
        child: WiselessIcon(
          icon,
          size: size * 0.65,
          strokeWidth: 3,
          color: done ? look.onSuccess : palette.text,
        ),
      ),
    );
  }
}

const _paints = [
  (Color(0xFFFBE5DA), Color(0xFFA9604F)),
  (Color(0xFFF7E8C8), Color(0xFF7D6A86)),
  (Color(0xFFDBE8DA), Color(0xFF5F7F7A)),
  (Color(0xFFDAE4F1), Color(0xFF5E739B)),
  (Color(0xFFEEDFE9), Color(0xFF85607F)),
];
const _darkPaints = [
  (Color(0xFF5A3F52), Color(0xFF6A3D4C)),
  (Color(0xFF665044), Color(0xFF4A4166)),
  (Color(0xFF3A5150), Color(0xFF2F4D55)),
  (Color(0xFF3B4A6E), Color(0xFF33457A)),
  (Color(0xFF53426A), Color(0xFF5C3F70)),
];

const _roofs = [
  'M2 52 L60 6 L118 52 Z',
  'M6 52 V40 H20 V28 H34 V17 H48 V7 H72 V17 H86 V28 H100 V40 H114 V52 Z',
  'M2 52 L18 20 H102 L118 52 Z',
  'M6 52 C6 34 28 38 32 22 Q40 5 60 5 Q80 5 88 22 C92 38 114 34 114 52 Z',
  'M2 52 L60 16 L118 52 Z M80 32 V8 H96 V42 Z',
];

@immutable
class _Paint {
  const _Paint(this.wall, this.roof, this.glass, {this.lamp = 0});

  final Color wall;
  final Color roof;
  final Color glass;

  /// Somebody is at home: 0 to 1.
  final double lamp;

  @override
  bool operator ==(Object other) =>
      other is _Paint &&
      other.wall == wall &&
      other.roof == roof &&
      other.glass == glass &&
      other.lamp == lamp;

  @override
  int get hashCode => Object.hash(wall, roof, glass, lamp);
}

class _PaintTween extends Tween<_Paint> {
  _PaintTween({super.end});

  @override
  _Paint lerp(double t) => _Paint(
    Color.lerp(begin!.wall, end!.wall, t)!,
    Color.lerp(begin!.roof, end!.roof, t)!,
    Color.lerp(begin!.glass, end!.glass, t)!,
    lamp: begin!.lamp + (end!.lamp - begin!.lamp) * t,
  );
}

/// 120 wide; the wall goes down as far as there is room.
class _Walls extends CustomPainter {
  const _Walls(this.paint_, this.roof);

  final _Paint paint_;
  final String roof;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 120;
    final wall = paint_.wall.toARGB32();
    final trim = Color.lerp(paint_.wall, paint_.roof, 0.72)!.toARGB32();
    canvas
      ..scale(scale)
      ..fill(roof, paint_.roof.toARGB32())
      ..box(6, 50, 108, size.height / scale - 50, wall)
      ..box(2, 50, 116, 5, trim)
      ..fill('M25 112 V74 a35 35 0 0 1 70 0 V112 Z', trim)
      ..fill(_pane, paint_.glass.toARGB32());
    if (paint_.lamp > 0) {
      canvas.fill(
        _pane,
        const Color(0xFFF9D27C).withValues(alpha: paint_.lamp).toARGB32(),
      );
    }
    canvas.box(20, 109, 80, 6, trim);
  }

  static const _pane = 'M29 109 V74 a31 31 0 0 1 62 0 V109 Z';

  @override
  bool shouldRepaint(_Walls old) => old.paint_ != paint_ || old.roof != roof;
}

/// Over the window of who is lost.
class _Boards extends CustomPainter {
  const _Boards();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120);
    for (final board in const [
      'M20 70 L98 88 L96 97 L18 79 Z',
      'M100 66 L22 92 L25 101 L103 75 Z',
    ]) {
      canvas
        ..fill(board, 0xFF7B604F)
        ..stroke(board, 0xFF5E483C, 1.5);
    }
  }

  @override
  bool shouldRepaint(_Boards old) => false;
}

class _Lantern extends StatelessWidget {
  const _Lantern({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(begin: 0, end: 1),
    duration: motion(context, const Duration(milliseconds: 700)),
    curve: const SpringCurve(),
    builder: (context, t, child) => Opacity(
      opacity: t.clamp(0, 1),
      child: Transform.rotate(
        angle: (1 - t) * 0.49,
        alignment: Alignment.topCenter,
        child: child,
      ),
    ),
    child: CustomPaint(
      size: Size(width, width * 40 / 24),
      painter: const _Lit(),
    ),
  );
}

class _Lit extends CustomPainter {
  const _Lit();

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 24)
    ..stroke('M12 0 V9', 0xFF4B3A33, 2)
    ..fill('M6 15 L12 8 L18 15 Z', 0xFF4B3A33)
    ..fill('M6 15 H18 L16.5 30 H7.5 Z', 0xFFFBDC8C)
    ..fill(
      'M12 17 C14.5 21 15 22.5 15 24.5 a3 3 0 0 1 -6 0 C9 22.5 9.5 21 12 17 Z',
      0xFFF09A4A,
    )
    ..fill('M6 30 H18 V33 H6 Z', 0xFF4B3A33);

  @override
  bool shouldRepaint(_Lit old) => false;
}
