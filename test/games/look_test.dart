import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/games/look.dart';
import 'package:wisetalk/ui/games/mafia/light.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return x > y ? x / y : y / x;
}

void main() {
  test('words can be read on wood, on paper and against every sky', () {
    for (final brightness in Brightness.values) {
      for (final light in [null, ...Light.values]) {
        if (light == Light.night && brightness == Brightness.light) continue;
        final theme = gameTheme(brightness, light?.sky(brightness));
        final palette = theme.extension<Palette>()!;
        final look = theme.extension<GameLook>()!;
        final moonlit = Color.alphaBlend(look.moonlight, look.wood);
        for (final (words, on) in [
          for (final under in [look.wood, moonlit, look.woodLight]) ...[
            (palette.text, under),
            (palette.muted, under),
            (palette.accentText, under),
          ],
          (palette.error, look.wood),
          (GameLook.ink, look.paper),
          (GameLook.ink2, look.paper),
        ]) {
          expect(
            _contrast(words, on),
            greaterThanOrEqualTo(4.5),
            reason: '$brightness $light $words on $on',
          );
        }
      }
    }
  });

  test('paths of an SVG are read as a browser reads them', () {
    Rect of(String d) => svgPath(d).getBounds();
    expect(of('M10 10 H30 V40 h-5 Z'), const Rect.fromLTRB(10, 10, 30, 40));
    expect(of('m5 5 10 0 0 10z'), const Rect.fromLTRB(5, 5, 15, 15));
    expect(of('M0 0L10-5'), const Rect.fromLTRB(0, -5, 10, 0));
    // A smooth curve goes on the way the last one came.
    final wave = svgPath('M0 0 q5 10 10 0 t10 0').computeMetrics().single;
    expect(
      wave.getTangentForOffset(wave.length * 0.75)!.position.dy,
      lessThan(-4),
    );
    final arc = of('M0 10 A10 10 0 0 1 20 10');
    expect(arc.top, closeTo(0, 0.1));
  });
}
