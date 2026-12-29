import 'package:flutter/material.dart';

import '../look.dart';
import 'light.dart';

/// How long the sky takes, and when it is as far from the one light as from
/// the other.
const _change = Duration(milliseconds: 1600);
const halfDark = Duration(milliseconds: 280);

/// The sky over the whole stage and the town under it, behind the people, the
/// table and the call's buttons. Between two lights the sun and the moon go on
/// their way.
class MafiaBackdrop extends StatefulWidget {
  const MafiaBackdrop({
    super.key,
    required this.light,
    this.beside = false,
    this.crowded = false,
  });

  final Light light;

  /// The table lies on the right, and pictures on the left.
  final bool beside;

  /// Too many people to keep clear of the sun and the moon.
  final bool crowded;

  @override
  State<MafiaBackdrop> createState() => _MafiaBackdropState();
}

class _MafiaBackdropState extends State<MafiaBackdrop>
    with SingleTickerProviderStateMixin {
  late final _way = AnimationController(
    vsync: this,
    duration: _change,
    value: 1,
  );
  _Sky? _from;
  late _Sky _to;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _go();
  }

  @override
  void didUpdateWidget(MafiaBackdrop old) {
    super.didUpdateWidget(old);
    _go();
  }

  void _go() {
    final next = _Sky.of(widget.light, Theme.of(context).brightness);
    if (_from == null) {
      _from = _to = next;
      return;
    }
    if (next == _to) return;
    _from = _Sky.between(_from!, _to, _way.value);
    _to = next;
    if (holdsStill(context)) {
      _way.value = 1;
    } else {
      _way.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _Town(
        _from!,
        _to,
        _way,
        beside: widget.beside,
        crowded: widget.crowded,
      ),
      child: const SizedBox.expand(),
    ),
  );
}

/// Everything of the picture that a light changes.
@immutable
class _Sky {
  const _Sky({
    required this.top,
    required this.bottom,
    required this.sun,
    required this.moon,
    required this.sunDisc,
    required this.paleSun,
    required this.far,
    required this.near,
    required this.night,
  });

  factory _Sky.of(Light light, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final sky = light.sky(brightness);
    final night = light == Light.night;
    const below = 1.3;
    return _Sky(
      top: sky,
      bottom: switch (light) {
        Light.dawn => Color(dark ? 0xFF5E4358 : 0xFFFFD9BF),
        Light.dusk => Color(dark ? 0xFF5A3A52 : 0xFFF3CAB8),
        Light.day || Light.night => sky,
      },
      sun: switch (light) {
        Light.dawn => const Offset(0.08, 0.58),
        Light.day => const Offset(0.82, 0.24),
        Light.dusk => const Offset(0.93, 0.74),
        Light.night => const Offset(0.06, below),
      },
      moon: night ? const Offset(0.9, 0.74) : const Offset(0.2, below),
      sunDisc: Color(dark ? 0xFFF0C187 : 0xFFFFF3CF),
      paleSun: Color(
        !dark
            ? 0xFFFFF3CF
            : light == Light.day
            ? 0xFF46587F
            : 0xFF7F5360,
      ),
      far: night
          ? const Color(0xFF1D2142)
          : Color(dark ? 0x57121122 : 0x29967896),
      near: night
          ? const Color(0xFF12152B)
          : Color(dark ? 0x6B121122 : 0x2B826487),
      night: night ? 1 : 0,
    );
  }

  factory _Sky.between(_Sky a, _Sky b, double t) {
    if (t == 0) return a;
    if (t == 1) return b;
    final air = const Interval(0, 0.56, curve: Curves.easeOut).transform(t);
    final along = Curves.easeInOut.transform(t);
    final up = const Cubic(0.3, 0.9, 0.4, 1).transform(t);
    // Each goes sideways and up at its own pace: together an arc.
    Offset arc(Offset a, Offset b) =>
        Offset(a.dx + (b.dx - a.dx) * along, a.dy + (b.dy - a.dy) * up);
    Color mix(Color a, Color b) => Color.lerp(a, b, air)!;
    return _Sky(
      top: mix(a.top, b.top),
      bottom: mix(a.bottom, b.bottom),
      sun: arc(a.sun, b.sun),
      moon: arc(a.moon, b.moon),
      sunDisc: mix(a.sunDisc, b.sunDisc),
      paleSun: mix(a.paleSun, b.paleSun),
      far: mix(a.far, b.far),
      near: mix(a.near, b.near),
      night: a.night + (b.night - a.night) * air,
    );
  }

  final Color top;
  final Color bottom;

  /// By shares of the stage.
  final Offset sun;
  final Offset moon;
  final Color sunDisc;

  /// Where words run over it.
  final Color paleSun;
  final Color far;
  final Color near;

  /// How much of the stars and the lit windows is seen.
  final double night;

  // The rest follows from these.
  @override
  bool operator ==(Object other) =>
      other is _Sky &&
      other.top == top &&
      other.bottom == bottom &&
      other.sun == sun &&
      other.moon == moon;

  @override
  int get hashCode => Object.hash(top, bottom, sun, moon);
}

class _Town extends CustomPainter {
  _Town(
    this.from,
    this.to,
    this.way, {
    required this.beside,
    required this.crowded,
  }) : super(repaint: way);

  final _Sky from;
  final _Sky to;
  final Animation<double> way;
  final bool beside;
  final bool crowded;

  static const _stars = [
    (4, 12), (11, 30), (17, 8), (23, 22), (31, 13), //
    (37, 34), (44, 7), (52, 24), (58, 11), (66, 31),
    (71, 6), (77, 19), (85, 36), (89, 10), (95, 25),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final sky = _Sky.between(from, to, way.value);
    final Size(:width, :height) = size;
    // Where words run over them the lights shine less.
    final pale = crowded || beside || width < 768 || height < 800;
    final all = Offset.zero & size;
    canvas
      ..clipRect(all)
      ..drawRect(
        all,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sky.top, sky.bottom],
            stops: const [0.3, 1],
          ).createShader(all),
      );
    if (sky.night > 0) {
      final star = Paint()
        ..color = const Color(0xFFA2B7F9).withValues(alpha: sky.night);
      for (final (i, (x, y)) in _stars.indexed) {
        canvas.drawCircle(
          Offset(width * x / 100, height * y / 100),
          i % 3 == 0 ? 1.5 : 1,
          star,
        );
      }
    }
    if (sky.sun.dy < 1.25) {
      final at = Offset(_clear(sky.sun.dx, width) * width, sky.sun.dy * height);
      final disc = pale ? sky.paleSun : sky.sunDisc;
      for (final (radius, alpha) in const [(101.0, 0.16), (69.0, 0.2)]) {
        canvas.drawCircle(
          at,
          radius,
          Paint()..color = disc.withValues(alpha: alpha),
        );
      }
      canvas.drawCircle(at, 44, Paint()..color = disc);
    }
    if (sky.moon.dy < 1.25) {
      final crater = pale ? 0xFF323862 : 0xFFECD0C8;
      canvas.placed(
        sky.moon.dx * width,
        sky.moon.dy * height,
        scale: 1.04,
        () => canvas
          ..disc(0, 0, 100, 0xFF1C2040)
          ..disc(0, 0, 74, 0xFF252A50)
          ..disc(0, 0, 48, pale ? 0xFF39406F : 0xFFFEE6DE)
          ..disc(-16, -12, 9, crater)
          ..disc(15, 16, 6, crater)
          ..disc(13, -18, 3.5, crater),
      );
    }
    // The town fills its strip from side to side and stands on the ground.
    final low = (height * 0.4).clamp(144.0, 416.0);
    final broad = width * 0.225 < height * 0.55 ? width * 0.225 : height * 0.55;
    final strip = low > broad ? low : broad;
    final scale = width / 1600 > strip / 360 ? width / 1600 : strip / 360;
    canvas
      ..translate((width - 1600 * scale) / 2, height - 360 * scale)
      ..scale(scale)
      ..fill(_far, sky.far.toARGB32())
      ..fill(_near, sky.near.toARGB32());
    if (sky.night > 0 && !pale) {
      canvas.fill(
        _windows,
        const Color(0xFFF3CD7A).withValues(alpha: sky.night).toARGB32(),
      );
    }
  }

  /// On a stage much wider than the table the candle would stand in the sun
  /// of the day, at 0.82: it moves on to the middle of what is free beside
  /// the table, and the rest of its way with it.
  double _clear(double x, double width) {
    if (beside || width <= 1300 || x <= 0.5) return x;
    final aside = 0.75 + 288 / width - 0.82;
    return x + aside * (x < 0.82 ? (x - 0.5) / 0.32 : (0.93 - x) / 0.11);
  }

  @override
  bool shouldRepaint(_Town old) =>
      old.from != from ||
      old.to != to ||
      old.beside != beside ||
      old.crowded != crowded;
}

const _far =
    'M0 170 h60 v-30 l34 -28 l34 28 v44 h46 v-66 h52 v66 h34 l40 -34 l40 34 '
    'h30 v-92 l22 -44 l22 44 v92 h70 v-34 h60 v24 h38 l36 -30 l36 30 v-52 '
    'h74 v52 h44 v-28 l40 -32 l40 32 v28 h60 v-116 l18 -50 l18 50 v116 h54 '
    'v-46 h56 v46 h40 l38 -34 l38 34 v-18 h66 v38 h52 l34 -28 l34 28 v-60 '
    'h50 v60 h82 H1600 V360 H0 Z';

const _near =
    'M0 262 l52 -40 l52 40 v-10 h70 v-52 h84 v62 h32 l46 -38 l46 38 v-24 '
    'h22 v-22 h22 v22 h52 v44 h60 l54 -44 l54 44 v-68 h16 v-14 h50 v14 h16 '
    'v68 h76 v-32 h92 v24 h36 l50 -42 l50 42 v12 h54 v-72 h72 v72 h38 l44 '
    '-36 l44 36 v-14 h24 v-26 h60 v26 h20 v22 h50 l42 -34 l42 34 H1600 V360 '
    'H0 Z';

const _windows =
    'M196 222 h12 v16 h-12 Z M226 246 h12 v16 h-12 Z M330 262 h13 v16 h-13 '
    'Z M640 234 h12 v17 h-12 Z M668 234 h12 v17 h-12 Z M806 252 h13 v17 '
    'h-13 Z M1108 226 h12 v16 h-12 Z M1134 250 h12 v16 h-12 Z M1352 240 h12 '
    'v16 h-12 Z M1530 262 h13 v16 h-13 Z';
