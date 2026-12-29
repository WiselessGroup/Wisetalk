// Who somebody is, as a picture: an owl for every role, the card it is on, and
// the stone of who is out.

import 'package:flutter/material.dart';

import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../art.dart';
import '../look.dart';
import 'town.dart';

/// A square portrait, still told apart at the size of a coin.
class RoleArt extends StatelessWidget {
  const RoleArt(this.role, {super.key});

  final MafiaRole role;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _Portrait(role),
      child: const SizedBox.expand(),
    ),
  );
}

class RoleCoin extends StatelessWidget {
  const RoleCoin(this.role, {super.key, required this.size});

  final MafiaRole role;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipOval(child: RoleArt(role)),
  );
}

/// The front of a card. What the role does is on it where there is room to
/// read it.
class RoleCard extends StatelessWidget {
  const RoleCard(this.role, {super.key, this.about});

  final MafiaRole role;
  final String? about;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final about = width < 160 ? null : this.about;
      final art = width * (about == null ? 0.88 : 0.78);
      return Column(
        children: [
          SizedBox(height: width * 0.06),
          SizedBox.square(
            dimension: art,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(width * 0.04),
              child: RoleArt(role),
            ),
          ),
          SizedBox(height: width * 0.03),
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppLocalizations.of(context).role(role),
                  style: GameLook.print.copyWith(
                    fontSize: (width * 0.115).clamp(11, 24),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          if (about != null)
            Expanded(
              flex: 3,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width * 0.86,
                  child: Text(
                    about,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.3,
                      color: GameLook.ink2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// A stone with a candle at its foot.
class Gravestone extends StatelessWidget {
  const Gravestone({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _Stone());
}

class _Stone extends CustomPainter {
  const _Stone();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    paintStone(canvas);
  }

  @override
  bool shouldRepaint(_Stone old) => false;
}

/// 24 by 24.
void paintStone(Canvas canvas) => canvas
  ..fill('M4 21 V10 a7 7 0 0 1 14 0 V21 Z', 0xFF9AA0BD)
  ..fill('M15 21 V10 a7 7 0 0 0 -2.6 -5.5 A7 7 0 0 1 18 10 V21 Z', 0xFF7D83A3)
  ..stroke('M8 11.5 h5 M8 14.5 h5', 0xFF5D6285, 1.4, round: true)
  ..stroke('M2.5 21 h19', 0xFF6D7295, 2, round: true)
  ..box(18.8, 15.5, 2.6, 5, 0xFFFEE6DE, 0.6)
  ..fill('M20.1 11.8 q1.7 2 0 3.5 q-1.7 -1.5 0 -3.5 Z', 0xFFF9B26B);

class _Portrait extends CustomPainter {
  const _Portrait(this.role);

  final MafiaRole role;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..scale(size.width / 100);
    switch (role) {
      case MafiaRole.mafia:
        _mafia(canvas);
      case MafiaRole.commissioner:
        _commissioner(canvas);
      case MafiaRole.doctor:
        _doctor(canvas);
      case MafiaRole.civilian:
        _civilian(canvas);
    }
  }

  @override
  bool shouldRepaint(_Portrait old) => old.role != role;
}

void _mafia(Canvas c) {
  c.box(0, 0, 100, 100, 0xFF4B2037);
  c.disc(50, 42, 45, 0xFF5E2942);
  c.disc(50, 42, 33, 0xFF743450);
  paintOwl(c, 50, 63, 0.1, look: -0.7);
  c.fill('M12 100 L30 83 L50 97 L70 83 L88 100 Z', 0xFF171A30);
  c.fill('M30 83 L50 97 L43 100 H27 Z M70 83 L50 97 L57 100 H73 Z', 0xFF2A2E50);
  c.fill('M47.5 95 h5 l-1.2 5 h-2.6 Z', 0xFFD8596F);
  c.fill(
    'M31 33 C30 14 38 9 45 11 Q50 14 55 11 C62 9 70 14 69 33 Q50 27 31 33 Z',
    0xFF171A30,
  );
  c.fill(
    'M30.8 33.5 L30.6 27 Q50 20.5 69.4 27 L69.2 33.5 Q50 27.5 30.8 33.5 Z',
    0xFFD8596F,
  );
  c.fill(
    'M10 38 Q26 27 50 28 Q74 27 90 38 Q70 34 50 35 Q30 34 10 38 Z',
    0xFF171A30,
  );
}

void _commissioner(Canvas c) {
  c.box(0, 0, 100, 100, 0xFF1F4D57);
  c.fill('M62 0 H100 V100 H4 Z', 0xFF2A616B);
  c.fill('M78 0 H100 V72 Z', 0xFF357580);
  paintOwl(c, 48, 63, 0.1, look: 0.8);
  c.fill('M20 30 Q17 15 48 11 Q79 15 76 30 Q48 21 20 30 Z', 0xFF1D2140);
  c.fill('M25 37 L24 29 Q48 21 72 29 L71 37 Q48 30 25 37 Z', 0xFF3B4177);
  c.fill('M23 38 Q48 28 73 38 Q66 43 48 41 Q30 43 23 38 Z', 0xFF14172B);
  c.fill(
    'M48 15.5 L50 20 L55 20.6 L51.3 24 L52.3 28.8 L48 26.3 L43.7 28.8 L44.7 24 L41 20.6 L46 20 Z',
    0xFFF2D794,
  );
  c.stroke('M83 90 L93 101', 0xFF8F5F3C, 6, round: true);
  c.disc(74, 80, 14, 0xFFCFE8EA);
  c.stroke('M65 81 A9.5 9.5 0 0 1 75 70', 0xFFFFFFFF, 2.5, round: true);
  c.stroke('M60 80 a14 14 0 1 1 28 0 a14 14 0 1 1 -28 0 Z', 0xFFE0B86A, 3.5);
}

void _doctor(Canvas c) {
  c.box(0, 0, 100, 100, 0xFFA9CDBD);
  c.disc(50, 46, 41, 0xFFBFDCCF);
  paintOwl(c, 50, 62, 0.1);
  c.fill('M8 100 L29 82 L50 98 L71 82 L92 100 Z', 0xFFFBF6EF);
  c.fill('M29 82 L50 98 L44 100 H34 Z M71 82 L50 98 L56 100 H66 Z', 0xFFDFE6E2);
  c.stroke(
    'M31 81 Q30 93 40 94 M69 81 Q71 91 64 94',
    0xFF3A5F72,
    2.6,
    round: true,
  );
  c.disc(64, 94, 4, 0xFFE8EDF0);
  c.stroke('M60 94 a4 4 0 1 1 8 0 a4 4 0 1 1 -8 0 Z', 0xFF3A5F72, 1.8);
  c.fill('M24 35 Q50 20 76 35 L75 29.5 Q50 15 25 29.5 Z', 0xFFFBF6EF);
  c.disc(50, 22, 9.5, 0xFFD5E3EA);
  c.stroke(
    'M40.5 22 a9.5 9.5 0 1 1 19 0 a9.5 9.5 0 1 1 -19 0 Z',
    0xFF3A5F72,
    2,
  );
  c.stroke('M44.5 20 A6 6 0 0 1 50 16', 0xFFFFFFFF, 2, round: true);
  c.disc(50, 22, 2.2, 0xFF3A5F72);
}

void _civilian(Canvas c) {
  c.box(0, 0, 100, 100, 0xFFEFC584);
  c.disc(50, 50, 42, 0xFFF7D9A3);
  c.fill(
    'M0 0 H14 Q17 50 5 100 H0 Z M100 0 H86 Q83 50 95 100 H100 Z',
    0xFFC9775F,
  );
  c.fill(
    'M0 0 H7 Q9 50 2 100 H0 Z M100 0 H93 Q91 50 98 100 H100 Z',
    0xFFB5654F,
  );
  paintOwl(c, 50, 63, 0.1, look: 0.3);
  c.fill(
    'M29 35 Q31 13 52 10 Q73 6 85 33 Q76 25 68 27 L71 35 Q50 26 29 35 Z',
    0xFF6F8FC9,
  );
  c.fill(
    'M41 16 L47 30 L56 29.5 L51 10.2 Z M63 11 L63.5 29 L68 27 Q74 25.5 77 26.5 L72 14.5 Z',
    0xFFE8EEFB,
  );
  c.fill('M26.5 39 Q50 26.5 73.5 39 L72 32 Q50 20.5 28 32 Z', 0xFFFBF6EF);
  c.disc(86, 36, 5.5, 0xFFFBF6EF);
  c.fill('M57 84 h20 v9 q0 7 -7 7 h-6 q-7 0 -7 -7 Z', 0xFFFBF6EF);
  c.stroke('M77 87 q7 0 6 5 q-1 4 -6.5 4', 0xFFFBF6EF, 2.6);
  c.fill('M57 88 h20 v3 h-20 Z', 0xFFC9775F);
}
