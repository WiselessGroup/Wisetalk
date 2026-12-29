// What the table and the things on it are made of, in both schemes, how they
// move, and a pencil for drawing them from the web client's SVG paths.

import 'package:flutter/material.dart';

import '../../theme.dart';

/// Colors of the table. Found with [GameLook.of] anywhere on the stage.
@immutable
class GameLook extends ThemeExtension<GameLook> {
  const GameLook({
    required this.wood,
    required this.woodLight,
    required this.woodDark,
    required this.cork,
    required this.dash,
    required this.paper,
    required this.cardEdge,
    required this.moonlight,
    required this.shadow,
    required this.onSuccess,
    required this.stage,
  });

  static GameLook of(BuildContext context) =>
      Theme.of(context).extension<GameLook>()!;

  final Color wood;
  final Color woodLight;
  final Color woodDark;
  final Color cork;
  final Color dash;

  /// Paper stays paper in the dark, a little dimmer.
  final Color paper;
  final Color cardEdge;
  final Color moonlight;
  final Color shadow;

  /// On `Palette.speaking`, which stands for success here.
  final Color onSuccess;

  /// What the people sit against: rings and dimming blend with it.
  final Color stage;

  /// On [paper].
  static const ink = Color(0xFF2B2A45);
  static const ink2 = Color(0xFF5A5672);

  /// A printed heading on [paper].
  static const print = TextStyle(
    fontFamily: 'serif',
    fontFamilyFallback: [
      'New York',
      'Charter',
      'Cambria',
      'Georgia',
      'Noto Serif',
      'Times New Roman',
    ],
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: ink,
  );

  static const dark = GameLook(
    wood: Color(0xFF2F2838),
    woodLight: Color(0xFF3D3447),
    woodDark: Color(0xFF241E2D),
    cork: Color(0xFFA57C5B),
    dash: Color(0xFF756A83),
    paper: Color(0xFFF3E6D9),
    cardEdge: Color(0xFFC9B7A6),
    moonlight: Color(0x0DA2B7F9),
    shadow: Color(0x6B080710),
    onSuccess: Color(0xFF11111B),
    stage: Color(0xFF1E1E2E),
  );

  static const light = GameLook(
    wood: Color(0xFFE3D2BD),
    woodLight: Color(0xFFEFE2D1),
    woodDark: Color(0xFFCFBBA2),
    cork: Color(0xFFBF9470),
    dash: Color(0xFF8F7D69),
    paper: Color(0xFFFDF5EC),
    cardEdge: Color(0xFFCBB9A4),
    moonlight: Color(0x47FFFFFF),
    shadow: Color(0x475C4228),
    onSuccess: Color(0xFFFFFFFF),
    stage: Color(0xFFEFF1F5),
  );

  /// Against a sky instead of the table: Mafia's town.
  GameLook under(Color sky, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return GameLook(
      wood: sky,
      woodLight: Color.lerp(
        sky,
        dark ? const Color(0xFFA6ADC8) : Colors.white,
        dark ? 0.1 : 0.22,
      )!,
      woodDark: Color.lerp(
        sky,
        dark ? const Color(0xFF0C0B18) : const Color(0xFF4C3A55),
        0.2,
      )!,
      cork: cork,
      dash: dash,
      paper: paper,
      cardEdge: cardEdge,
      moonlight: moonlight,
      shadow: shadow,
      onSuccess: onSuccess,
      stage: sky,
    );
  }

  @override
  GameLook copyWith() => this;

  @override
  GameLook lerp(GameLook? other, double t) => t < 0.5 ? this : (other ?? this);
}

final _themes = <(Brightness, Color?), ThemeData>{};

/// The app's theme with the table's colors, and with words dark enough to be
/// read on wood. With [sky] the people sit against that.
ThemeData gameTheme(Brightness brightness, [Color? sky]) =>
    _themes[(brightness, sky)] ??= _theme(brightness, sky);

ThemeData _theme(Brightness brightness, Color? sky) {
  final dark = brightness == Brightness.dark;
  final look = dark ? GameLook.dark : GameLook.light;
  final palette = dark
      ? Palette.dark.copyWith(muted: const Color(0xFFB0B3CD))
      : Palette.light.copyWith(
          muted: const Color(0xFF514E63),
          accentText: const Color(0xFF963A05),
          error: const Color(0xFFB00D31),
        );
  final theme = themeFor(brightness, colors: palette);
  return theme.copyWith(
    extensions: [palette, sky == null ? look : look.under(sky, brightness)],
  );
}

/// The person asked the system for less motion: things are where they go.
bool holdsStill(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// [time], or none for who [holdsStill].
Duration motion(BuildContext context, Duration time) =>
    holdsStill(context) ? Duration.zero : time;

/// Overshoots a little and comes to rest, as a card turned by hand.
class SpringCurve extends Curve {
  const SpringCurve();

  static const _points = [
    (0.0, 0.0),
    (0.012, 0.012),
    (0.044, 0.106),
    (0.146, 0.654),
    (0.196, 0.872),
    (0.252, 1.012),
    (0.305, 1.06),
    (0.36, 1.062),
    (0.52, 1.012),
    (0.64, 0.997),
    (1.0, 1.0),
  ];

  @override
  double transformInternal(double t) {
    final next = _points.indexWhere((p) => p.$1 >= t);
    final (x0, y0) = _points[next - 1];
    final (x1, y1) = _points[next];
    return y0 + (y1 - y0) * (t - x0) / (x1 - x0);
  }
}

enum _Move { deal, stamp, settle }

/// How a thing comes onto the table: once, when it is first there.
class Enter extends StatefulWidget {
  /// Off the pack, one after another: [index] is the place in the row.
  const Enter.deal({super.key, int index = 0, required this.child})
    : delay = 70 * index,
      _move = _Move.deal;

  /// Comes down hard and stays: a stamp, a pin, a vote. [delay] in
  /// milliseconds, here and below.
  const Enter.stamp({super.key, this.delay = 0, required this.child})
    : _move = _Move.stamp;

  /// The next thing after the one before it is gone.
  const Enter.settle({super.key, this.delay = 0, required this.child})
    : _move = _Move.settle;

  final int delay;
  final _Move _move;
  final Widget child;

  @override
  State<Enter> createState() => _EnterState();
}

class _EnterState extends State<Enter> with SingleTickerProviderStateMixin {
  late final int _length = switch (widget._move) {
    _Move.deal => 420,
    _Move.stamp => 260,
    _Move.settle => 280,
  };
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.delay + _length),
  );
  late final Animation<double> _in = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay / (widget.delay + _length),
      1,
      curve: widget._move == _Move.stamp
          ? Curves.easeOutBack
          : Curves.easeOutCubic,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (holdsStill(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _in,
    child: widget.child,
    builder: (context, child) {
      final t = _in.value;
      final u = 1 - t;
      final (opacity, transform) = switch (widget._move) {
        _Move.deal => (
          t * 3,
          Matrix4.translationValues(u * 48, u * -112, 0)..rotateZ(u * 0.42),
        ),
        _Move.stamp => (
          t * 2,
          Matrix4.diagonal3Values(1 + u * 0.7, 1 + u * 0.7, 1),
        ),
        _Move.settle => (t, Matrix4.translationValues(0, u * 12, 0)),
      };
      return Opacity(
        opacity: opacity.clamp(0, 1),
        child: Transform(
          alignment: Alignment.center,
          transform: transform,
          child: child,
        ),
      );
    },
  );
}

// --- Drawing -----------------------------------------------------------------

final _parsed = <String, Path>{};

/// The path of an SVG `d`, kept once it is read. Give it constants only.
Path svgPath(String d) => _parsed[d] ??= _parse(d);

final _token = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?');

Path _parse(String d) {
  final tokens = [for (final m in _token.allMatches(d)) m[0]!];
  final path = Path();
  var at = Offset.zero;
  var start = Offset.zero;
  // The control point a smooth curve goes on from, and of which curve.
  var control = Offset.zero;
  var last = '';
  var i = 0;
  while (i < tokens.length) {
    var command = tokens[i];
    if (double.tryParse(command) == null) {
      i++;
    } else {
      // Numbers go on with the command before them; after a move, with lines.
      command = switch (last) {
        'M' => 'L',
        'm' => 'l',
        _ => last,
      };
    }
    final from = command == command.toLowerCase() ? at : Offset.zero;
    double number() => double.parse(tokens[i++]);
    Offset point() => from + Offset(number(), number());
    Offset mirrored(String of) =>
        of.contains(last.toUpperCase()) && last != '' ? at * 2 - control : at;
    switch (command.toUpperCase()) {
      case 'M':
        start = at = point();
        path.moveTo(at.dx, at.dy);
      case 'L':
        at = point();
        path.lineTo(at.dx, at.dy);
      case 'H':
        at = Offset(from.dx + number(), at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, from.dy + number());
        path.lineTo(at.dx, at.dy);
      case 'C' || 'S':
        final a = command.toUpperCase() == 'C' ? point() : mirrored('CS');
        control = point();
        at = point();
        path.cubicTo(a.dx, a.dy, control.dx, control.dy, at.dx, at.dy);
      case 'Q' || 'T':
        control = command.toUpperCase() == 'Q' ? point() : mirrored('QT');
        at = point();
        path.quadraticBezierTo(control.dx, control.dy, at.dx, at.dy);
      case 'A':
        final radius = Radius.elliptical(number(), number());
        final rotation = number();
        final large = number() == 1;
        final sweep = number() == 1;
        at = point();
        path.arcToPoint(
          at,
          radius: radius,
          rotation: rotation,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        path.close();
        at = start;
      default:
        throw FormatException('not a path', d);
    }
    last = command;
  }
  return path;
}

/// SVG's shapes on a canvas, colors as `0xAARRGGBB`.
extension Pencil on Canvas {
  void fill(String d, int color) =>
      drawPath(svgPath(d), Paint()..color = Color(color));

  void stroke(String d, int color, double width, {bool round = false}) =>
      drawPath(
        svgPath(d),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
          ..color = Color(color),
      );

  void disc(double x, double y, double radius, int color) =>
      drawCircle(Offset(x, y), radius, Paint()..color = Color(color));

  void box(
    double x,
    double y,
    double width,
    double height,
    int color, [
    double radius = 0,
  ]) => drawRRect(
    RRect.fromLTRBR(x, y, x + width, y + height, Radius.circular(radius)),
    Paint()..color = Color(color),
  );

  /// Runs [draw] moved by [x] and [y], turned by [degrees] and [scale]d.
  void placed(
    double x,
    double y,
    VoidCallback draw, {
    double degrees = 0,
    double scale = 1,
  }) {
    save();
    translate(x, y);
    rotate(degrees * 0.017453292519943295);
    this.scale(scale);
    draw();
    restore();
  }
}
