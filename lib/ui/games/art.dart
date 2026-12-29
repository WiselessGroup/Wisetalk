// The games' pictures, drawn as the web client's GameArt.svelte and
// Owl.svelte draw them. Night in both schemes: they are pictures, not
// surfaces.

import 'package:flutter/material.dart';

import '../../data/games.dart';
import 'look.dart';

const _violet = 0xFF9C87D1;
const _navy = 0xFF404477;
const _cream = 0xFFFEE6DE;
const _pink = 0xFFF48793;

enum Eyes { open, half, closed }

/// The owl of the logo without its headphones, about 650 wide and 890 tall
/// at a [scale] of 1, its beak near [x], [y]. The pupils go to the left with
/// a [look] of -1 and to the right with 1, down with an [up] of -1 and up
/// with 1. The [beak] is shut at 0 and wide open at 1.
void paintOwl(
  Canvas canvas,
  double x,
  double y,
  double scale, {
  Eyes eyes = Eyes.open,
  double look = 0,
  double up = 0,
  double beak = 0,
}) {
  const eye =
      'M396 550 L560 624 C560 660 518 682 476 682 C440 682 392 656 390 596 C390 572 391 558 396 550 Z';
  void twice(VoidCallback half) {
    half();
    canvas
      ..save()
      ..translate(1254, 0)
      ..scale(-1, 1);
    half();
    canvas.restore();
  }

  canvas
    ..save()
    ..translate(x, y)
    ..scale(scale)
    ..translate(-627, -700)
    ..fill(
      'M627 294 A276 276 0 0 0 440 372 C400 395 362 414 350 452 C330 495 306 545 306 600 C306 660 325 715 359 758 C335 785 318 830 330 880 C338 905 352 922 366 934 L402 858 C408 900 440 965 518 1017 L523 962 L560 1010 L627 1086 Z M627 294 A276 276 0 0 1 814 372 C854 395 892 414 904 452 C924 495 948 545 948 600 C948 660 929 715 895 758 C919 785 936 830 924 880 C916 905 902 922 888 934 L852 858 C846 900 814 965 736 1017 L731 962 L694 1010 L627 1086 Z',
      _navy,
    )
    ..fill(
      'M504 882 C506 930 530 990 627 1086 V1040 C610 1020 560 940 504 882 Z M750 882 C748 930 724 990 627 1086 V1040 C644 1020 694 940 750 882 Z',
      _violet,
    );
  twice(() {
    canvas
      ..fill(
        'M366 206 C345 245 322 290 322 330 C322 380 345 420 383 450 L395 392 L528 413 C460 350 400 300 388 270 C380 245 375 225 366 206 Z',
        _violet,
      )
      ..drawOval(
        const Rect.fromLTRB(334, 518, 530, 742),
        Paint()..color = const Color(_violet),
      );
  });
  canvas.fill(
    'M627 644 H621 L600 617 Q515 540 398 494 L386 516 L379 530 L372 548 C362 610 390 680 458 698 L522 700 L545 724 L566 748 L586 772 L605 796 L620 816 L627 830 Z M627 644 H633 L654 617 Q739 540 856 494 L868 516 L875 530 L882 548 C892 610 864 680 796 698 L732 700 L709 724 L688 748 L668 772 L649 796 L634 816 L627 830 Z',
    0xFF1B1E36,
  );
  twice(() {
    canvas.fill('M398 494 Q515 540 600 617 Q500 600 398 494 Z', _violet);
    if (eyes != Eyes.closed) {
      canvas.fill(eye, _cream);
    } else {
      canvas.stroke('M400 604 Q470 668 556 634', _violet, 20, round: true);
    }
  });
  if (eyes != Eyes.closed) {
    final left = svgPath(eye);
    final right = left.transform(
      (Matrix4.translationValues(
        1254,
        0,
        0,
      )..scaleByDouble(-1, 1, 1, 1)).storage,
    );
    for (final (path, x, lid) in [
      (left, 498.0, 'M380 540 H580 V642 L380 606 Z'),
      (right, 756.0, 'M874 540 H674 V642 L874 606 Z'),
    ]) {
      canvas
        ..save()
        ..clipPath(path)
        ..disc(x + look * 34, 600 - up * 26, 44, 0xFF181C31);
      if (eyes == Eyes.half) canvas.fill(lid, 0xFF7566A8);
      canvas.restore();
    }
  }
  if (beak == 0) {
    canvas.fill('M627 631 L671 676 L627 778 L583 676 Z', _pink);
  } else {
    canvas
      ..placed(
        0,
        beak * 105,
        () => canvas.fill('M588 676 H666 L627 778 Z', 0xFFD76A7B),
      )
      ..drawPath(
        Path()
          ..moveTo(627, 631)
          ..lineTo(671, 676)
          ..lineTo(627, 778 - beak * 62)
          ..lineTo(583, 676)
          ..close(),
        Paint()..color = const Color(_pink),
      );
  }
  canvas.restore();
}

/// Those of the logo, for [paintOwl] at the same place and scale: she comes
/// over them.
void paintHeadphones(Canvas canvas, double x, double y, double scale) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(scale)
    ..translate(-627, -700)
    ..stroke('M432.5 282 A196 82 0 0 1 821.5 282', 0xFF91A8E9, 36);
  for (var side = 0; side < 2; side++) {
    canvas
      ..stroke('M320 362 Q302 404 272 452', 0xFFA2B7F9, 36)
      ..fill(
        'M240 500 V690 H222 Q189 690 189 657 V533 Q189 500 222 500 Z',
        0xFFA2B7F9,
      )
      ..fill(
        'M293 462 V726 H262 Q232 726 232 696 V492 Q232 462 262 462 Z',
        0xFF91A8E9,
      )
      ..translate(1254, 0)
      ..scale(-1, 1);
  }
  canvas.restore();
}

/// The spy's, brim at the origin, about 125 wide.
void paintHat(Canvas canvas) => canvas
  ..fill('M-62 11 Q0 -7 62 11 Q58 19 0 15 Q-58 19 -62 11 Z', 0xFF15182B)
  ..fill(
    'M-35 7 Q-33 -23 -10 -21 Q0 -15 10 -21 Q33 -23 35 7 Q0 -1 -35 7 Z',
    0xFF1F233D,
  )
  ..fill('M-35.5 7 L-35 0 Q0 -8 35 0 L35.5 7 Q0 -1 -35.5 7 Z', 0xFFF48793);

/// What a game is, as a scene that fills its box.
class GameArt extends StatelessWidget {
  const GameArt(this.game, {super.key});

  final GameKind game;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _Scene(game),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}

class _Scene extends CustomPainter {
  const _Scene(this.game);

  final GameKind game;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / 320) > (size.height / 180)
        ? size.width / 320
        : size.height / 180;
    // The spy stays in the middle; the others keep their left side.
    final left = game == GameKind.spy ? (size.width - 320 * scale) / 2 : 0.0;
    canvas
      ..translate(left, (size.height - 180 * scale) / 2)
      ..scale(scale);
    switch (game) {
      case GameKind.spy:
        _spy(canvas);
      case GameKind.mafia:
        _mafia(canvas);
      case GameKind.whoAmI:
        _whoAmI(canvas);
    }
  }

  /// Three have the same word, and one in a hat has none.
  void _spy(Canvas c) {
    c
      ..box(0, 0, 320, 180, 0xFF26314A)
      ..fill('M206 0 H262 L196 180 H116 Z', 0xFF2E3B58);
    paintOwl(c, 160, 74, 0.16, look: -1);
    c.placed(160, 24, () => paintHat(c));
    c
      ..fill('M0 122 L320 112 V180 H0 Z', 0xFF7A5A4C)
      ..fill('M0 122 L320 112 V116 L0 126 Z', 0xFF94705F);
    void card(double x, double y, double degrees, VoidCallback face) =>
        c.placed(x, y, degrees: degrees, () {
          c
            ..box(-18, -24, 40, 54, 0x4015182B, 4)
            ..box(-21, -28, 42, 56, 0xFFFBF1E6, 4);
          face();
        });
    for (final (x, y, degrees) in const [
      (44.0, 142.0, -9.0),
      (102.0, 148.0, 4.0),
      (276.0, 138.0, 8.0),
    ]) {
      card(x, y, degrees, () {
        c
          ..box(-16, -23, 32, 28, 0xFFA9C4BD, 2)
          ..disc(0, -9, 8, 0xFFD8596F)
          ..stroke('M0 -17 Q1 -21 5 -21', 0xFF2F7A4D, 2.5)
          ..stroke('M-13 13 H13 M-8 20 H8', 0xFF5A5672, 3, round: true);
      });
    }
    card(196, 142, -4, () {
      c
        ..stroke(
          'M-8 -9 Q-8 -18 1 -18 Q10 -18 10 -10 Q10 -4 4 0 Q1 2 1 7',
          0xFFC4556A,
          5,
          round: true,
        )
        ..disc(1, 16, 3.2, 0xFFC4556A);
    });
  }

  /// A town asleep, but for two windows and somebody on the roof.
  void _mafia(Canvas c) {
    c
      ..box(0, 0, 320, 180, 0xFF1C1F3B)
      ..disc(222, 66, 62, 0xFF252A4D)
      ..disc(222, 66, 44, 0xFF323861)
      ..disc(222, 66, 27, _cream)
      ..disc(213, 60, 5, 0xFFECD0C8)
      ..disc(230, 75, 3.5, 0xFFECD0C8)
      ..disc(229, 56, 2, 0xFFECD0C8);
    for (final (x, y, r) in const [
      (34.0, 28.0, 1.3),
      (84.0, 48.0, 1.0),
      (140.0, 20.0, 1.3),
      (296.0, 26.0, 1.3),
      (58.0, 70.0, 1.0),
      (168.0, 52.0, 1.0),
    ]) {
      c.disc(x, y, r, 0xFFA2B7F9);
    }
    c.fill(
      'M0 118 H22 V102 L38 88 L54 102 V112 H86 V96 H98 V84 H110 V96 H124 V120 H168 V104 L184 92 L200 104 V116 H236 V100 H262 V112 L276 98 L292 112 V120 H320 V180 H0 Z',
      0xFF2B305A,
    );
    c.placed(94, 78, () {
      paintOwl(c, 0, 0, 0.068, look: 1);
      c
        ..fill(
          'M-25 -17 Q0 -25 25 -17 Q23 -13 0 -15 Q-23 -13 -25 -17 Z',
          0xFF0F1122,
        )
        ..fill(
          'M-14 -18 Q-13 -31 -4 -30 Q0 -27 4 -30 Q13 -31 14 -18 Q0 -22 -14 -18 Z',
          0xFF0F1122,
        );
    });
    c.fill(
      'M0 142 L24 122 L48 142 V136 H66 V106 H122 V146 H138 L162 126 L186 146 V134 H204 V120 H216 V134 H252 V150 L278 128 L304 150 H320 V180 H0 Z',
      0xFF121428,
    );
    for (final (x, y, w, h, lit) in const [
      (82.0, 120.0, 8.0, 11.0, true),
      (156.0, 146.0, 11.0, 12.0, true),
      (98.0, 120.0, 8.0, 11.0, false),
      (82.0, 140.0, 8.0, 11.0, false),
      (98.0, 140.0, 8.0, 11.0, false),
      (19.0, 146.0, 10.0, 12.0, false),
      (222.0, 144.0, 8.0, 11.0, false),
      (236.0, 144.0, 8.0, 11.0, false),
      (273.0, 150.0, 10.0, 12.0, false),
    ]) {
      c.box(x, y, w, h, lit ? 0xFFF9D98F : 0xFF23274A, 1);
    }
    c
      ..stroke('M190 180 V151 M190 151 q0 -5 7 -5', 0xFF4A5085, 2.5)
      ..fill('M192 146 h11 l-3 6 h-5 Z', 0xFFF9D98F);
  }

  /// One wears a note and does not know; the other knows and says nothing.
  void _whoAmI(Canvas c) {
    c
      ..box(0, 0, 320, 180, 0xFF3B3557)
      ..fill('M44 0 H110 L62 180 H0 V120 Z', 0xFF443D64);
    paintOwl(c, 112, 104, 0.2, look: 1);
    paintOwl(c, 238, 122, 0.165, look: -1);
    c.placed(112, 46, degrees: -6, () {
      c
        ..placed(
          2,
          5,
          () => c.fill('M-34 -24 H34 V20 L25 28 H-34 Z', 0x4D1B1E36),
        )
        ..fill('M-34 -24 H34 V20 L25 28 H-34 Z', 0xFFF9E2AF)
        ..fill('M34 20 L25 28 V20 Z', 0xFFDCBF7D)
        ..fill('M-34 -24 H34 V-14 H-34 Z', 0xFFF2D794)
        ..stroke(
          'M-7 -4 Q-7 -12 1 -12 Q9 -12 9 -5 Q9 0 4 3 Q1 5 1 10',
          _navy,
          4.5,
          round: true,
        )
        ..disc(1, 18, 2.9, _navy);
    });
    c
      ..fill('M0 162 L320 154 V180 H0 Z', 0xFF7A5A4C)
      ..fill('M0 162 L320 154 V158 L0 166 Z', 0xFF94705F);
    c.placed(180, 164, degrees: 8, () {
      c
        ..fill('M-22 -8 H22 V8 H-22 Z', 0xFFF9E2AF)
        ..stroke('M-14 -2 H12 M-14 3 H4', 0xFFC9AB69, 2, round: true);
    });
  }

  @override
  bool shouldRepaint(_Scene old) => old.game != game;
}
