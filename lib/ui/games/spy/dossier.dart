import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../art.dart';
import '../cards.dart';
import '../look.dart';
import '../words.dart';
import 'desk.dart';
import 'paper.dart';

/// My folder: the theme on its cover, which everybody knows, and my card in
/// its clip. The two kinds of card are built alike, so that a glance at an
/// open one says little.
class Dossier extends StatelessWidget {
  const Dossier({
    super.key,
    required this.card,
    required this.table,
    required this.view,
    required this.upright,
  });

  /// My card stays as it is wherever in the folder it lies.
  final GlobalKey card;
  final GameTable table;
  final SpyView view;

  /// The theme above the card instead of beside it.
  final bool upright;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final look = GameLook.of(context);
    final manila = manilaOf(context);
    final theme = switch (table.game?.preset) {
      final preset? => texts.say(preset.name),
      null => '',
    };
    final card = _Clipped(
      key: this.card,
      child: switch (view.card) {
        null => PlayingCard(
          up: false,
          front: const SizedBox(),
          width: upright ? 188 : 156,
        ),
        final card => _mine(texts, card, upright ? 188 : 156),
      },
    );
    final cover = Column(
      crossAxisAlignment: upright
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: 5,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Text(
            theme,
            textAlign: upright ? TextAlign.center : null,
            style: GameLook.print.copyWith(
              fontSize: fitted(theme, constraints.maxWidth, 24),
              color: manilaInk,
            ),
          ),
        ),
        Text(
          texts.gamesSpyAmong(view.spies),
          textAlign: upright ? TextAlign.center : null,
          style: const TextStyle(fontSize: 15, color: manilaInk2),
        ),
      ],
    );
    return Semantics(
      label: texts.gamesSpyTheme(theme),
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(left: 16),
              padding: const EdgeInsets.fromLTRB(18, 5, 18, 5),
              decoration: BoxDecoration(
                color: manila.edge,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
              ),
              child: Text(
                view.card == null
                    ? texts.gamesSpySealed
                    : texts.gamesSpyDossier,
                style: GameLook.print.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: manilaInk,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
            decoration: BoxDecoration(
              color: manila.face,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: look.shadow,
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(color: manila.edge, offset: const Offset(0, 3)),
              ],
            ),
            child: upright
                ? Column(spacing: 26, children: [cover, card])
                : Row(
                    spacing: 16,
                    children: [
                      card,
                      Expanded(child: cover),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _mine(AppLocalizations texts, SpyCard card, double width) {
    final (title, hint, picture) = switch (card) {
      TheWord(:final word) => (
        texts.say(word.name),
        word.hint == null ? null : texts.say(word.hint!),
        WordPicture(word: word, name: texts.say(word.name)),
      ),
      TheSpy() => (
        texts.gamesSpyCardSpy,
        texts.gamesSpyCardSpyHint,
        const CustomPaint(painter: _Spy(), child: SizedBox.expand()),
      ),
    };
    final said = card is TheWord ? texts.gamesSpyCardSaid(title) : '$title.';
    return SizedBox(
      width: width,
      child: Builder(
        builder: (context) => Theme(
          data: Theme.of(context).copyWith(
            extensions: [
              context.palette.copyWith(muted: manilaInk2),
              GameLook.of(context),
            ],
          ),
          child: SecretCard(
            table: table,
            width: width,
            said: [said, ?hint].join(' '),
            front: Padding(
              padding: EdgeInsets.all(width * 0.06),
              child: _Face(title: title, hint: hint, picture: picture),
            ),
          ),
        ),
      ),
    );
  }
}

/// The front of a card: a picture, a title, a line.
class _Face extends StatelessWidget {
  const _Face({required this.title, required this.hint, required this.picture});

  final String title;
  final String? hint;
  final Widget picture;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final size =
          width *
          [
            0.15,
            1.5 / longestPart(title),
            0.6 / sqrt(title.length),
          ].reduce(min);
      return Column(
        children: [
          Expanded(
            flex: 36,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: picture,
            ),
          ),
          Expanded(
            flex: 64,
            child: Center(
              // However long the hint and however large the person's letters.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: width,
                  child: Column(
                    spacing: 6,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: GameLook.print.copyWith(
                          fontSize: size,
                          height: 1.05,
                        ),
                      ),
                      if (hint case final hint?)
                        Text(
                          hint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.25,
                            color: GameLook.ink2,
                          ),
                        ),
                    ],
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

class _Spy extends CustomPainter {
  const _Spy();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = min(size.width / 100, size.height / 62);
    canvas
      ..drawColor(const Color(0xFF26314A), BlendMode.src)
      ..translate(size.width / 2 - 50 * scale, size.height / 2 - 31 * scale)
      ..scale(scale);
    paintOwl(canvas, 50, 46, 0.075, look: -1);
    canvas.placed(50, 22, scale: 0.47, () => paintHat(canvas));
  }

  @override
  bool shouldRepaint(_Spy old) => false;
}

/// Dealt into the folder and held there by a paper clip.
class _Clipped extends StatelessWidget {
  const _Clipped({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Enter.deal(
    child: Transform.rotate(
      angle: -0.021,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          const Positioned(
            top: -18,
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment(0.5, 0),
              child: IgnorePointer(
                child: CustomPaint(size: Size(19, 45), painter: _Clip()),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Clip extends CustomPainter {
  const _Clip();

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 24)
    ..stroke(
      'M7 20 V44 a5 5 0 0 0 10 0 V12 a7 7 0 0 0 -14 0 V42',
      0xFF8B90A8,
      2.6,
      round: true,
    );

  @override
  bool shouldRepaint(_Clip old) => false;
}
