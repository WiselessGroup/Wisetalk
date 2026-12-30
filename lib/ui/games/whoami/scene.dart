// Whoever's turn it is in the middle of the table, the others around them with
// their answers, and how a turn ends.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../art.dart';
import '../look.dart';
import '../pieces.dart';
import '../words.dart';
import 'fitted.dart';
import 'memory.dart';
import 'note.dart';
import 'once.dart';

extension AnswerLook on Answer {
  WiselessIconData get icon => switch (this) {
    Answer.yes => WiselessIcons.check,
    Answer.no => WiselessIcons.x,
    Answer.unsure => WiselessIcons.minus,
  };

  /// The ink of its stamp, under white.
  Color get ink => switch (this) {
    Answer.yes => const Color(0xFF2F7A3F),
    Answer.no => const Color(0xFFB02A45),
    Answer.unsure => const Color(0xFF5B5F7D),
  };
}

extension WhoAmIWords on AppLocalizations {
  String answer(Answer answer) => switch (answer) {
    Answer.yes => gamesWhoAnswerYes,
    Answer.no => gamesWhoAnswerNo,
    Answer.unsure => gamesWhoAnswerUnsure,
  };

  /// What an end of a turn comes to, in a sentence.
  String outcome(GameTable table, WhoAmIView view, Happened event) {
    final player = event.player;
    final name = table.nameOf(player);
    final mine = player == table.me?.id;
    final place = view.standingOf(player)?.place ?? 0;
    return switch (event) {
      Quit() => mine ? gamesWhoRevealGaveUpMine : gamesWhoRevealGaveUp(name),
      Asked() => mine ? gamesWhoRevealNoMine : gamesWhoRevealNo(name),
      Tried(right: false) =>
        mine ? gamesWhoRevealWrongMine : gamesWhoRevealWrong(name),
      Tried() =>
        mine
            ? gamesWhoRevealRightMine(place)
            : gamesWhoRevealRight(name, place),
    };
  }
}

/// An answer as a small round stamp.
class AnswerMark extends StatelessWidget {
  const AnswerMark(this.answer, {super.key, this.size = 24});

  final Answer answer;
  final double size;

  @override
  Widget build(BuildContext context) => Enter.stamp(
    key: ValueKey(answer),
    child: Semantics(
      label: AppLocalizations.of(context).answer(answer),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: answer.ink),
        child: WiselessIcon(
          answer.icon,
          size: size * 0.7,
          strokeWidth: 3,
          color: Colors.white,
        ),
      ),
    ),
  );
}

/// Small faces in a row, each with what they have done so far, if anything.
class Faces extends StatelessWidget {
  const Faces({
    super.key,
    required this.table,
    required this.players,
    required this.mark,
    this.alignment = WrapAlignment.center,
  });

  final GameTable table;
  final List<Player> players;
  final WrapAlignment alignment;

  /// What stands beside a face.
  final Widget? Function(Player player) mark;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final wood = GameLook.of(context).wood;
    return Wrap(
      alignment: alignment,
      spacing: 4,
      runSpacing: 10,
      children: [
        for (final player in players)
          MergeSemantics(
            key: ValueKey(player.id),
            child: SizedBox(
              width: 68,
              child: Column(
                spacing: 3,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PlayerFace(
                        table: table,
                        player: player,
                        size: 38,
                        faded: player.dropped,
                      ),
                      if (mark(player) case final mark?)
                        Positioned(
                          left: 23,
                          top: 17,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: wood,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: mark,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    player.id == table.me?.id
                        ? texts.gamesSeatYou
                        : table.called(player),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                      color: context.palette.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Did their part.
class DoneMark extends StatelessWidget {
  const DoneMark(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Enter.stamp(
    child: Semantics(
      label: label,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.palette.speaking,
        ),
        child: WiselessIcon(
          WiselessIcons.check,
          size: 14,
          strokeWidth: 3,
          color: GameLook.of(context).onSuccess,
        ),
      ),
    ),
  );
}

/// A vote that lies folded until all are in.
class _Slip extends StatelessWidget {
  const _Slip();

  @override
  Widget build(BuildContext context) => Enter.stamp(
    child: Semantics(
      label: AppLocalizations.of(context).gamesWhoJudgeVoted,
      child: SizedBox.square(
        dimension: 22,
        child: Center(
          child: Transform.rotate(
            angle: -7 * pi / 180,
            child: Container(
              width: 21,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.6],
                  colors: [
                    Color.alphaBlend(
                      const Color(0x382B2A45),
                      GameLook.of(context).paper,
                    ),
                    GameLook.of(context).paper,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What somebody says they are, on a slip with a corner towards them.
class Speech extends StatelessWidget {
  const Speech(this.guess, {super.key, required this.beside});

  final String guess;

  /// The picture is at the left of it, not above.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final paper = GameLook.of(context).paper;
    return Padding(
      padding: beside
          ? const EdgeInsets.only(left: 6)
          : const EdgeInsets.only(top: 10),
      child: CustomPaint(
        painter: _Corner(paper, beside: beside),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(13),
          ),
          child: FittedText(
            AppLocalizations.of(context).gamesWhoRevealSays(guess),
            style: GameLook.print.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _Corner extends CustomPainter {
  const _Corner(this.color, {required this.beside});

  final Color color;
  final bool beside;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(beside ? 1 : size.width / 2, beside ? size.height / 2 : 1)
      ..rotate(pi / 4)
      ..drawRect(
        Rect.fromCircle(center: Offset.zero, radius: 6),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_Corner old) => old.color != color || old.beside != beside;
}

/// The picture in the middle and the words about it, under it or beside it.
class _Middle extends StatelessWidget {
  const _Middle({
    super.key,
    required this.beside,
    required this.picture,
    required this.words,
  });

  final bool beside;
  final Widget picture;
  final List<Widget> words;

  @override
  Widget build(BuildContext context) {
    final about = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: beside
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: words,
    );
    return beside
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 14,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: picture,
              ),
              Flexible(child: about),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 256),
                child: picture,
              ),
              about,
            ],
          );
  }
}

/// The moment a turn ends: a guess with its drumroll, a no, somebody giving
/// up. The game goes on already, so it takes only the middle of the table, and
/// only for a few seconds.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.table,
    required this.view,
    required this.event,
    required this.face,
    required this.beside,
    required this.onEnd,
  });

  final GameTable table;
  final WhoAmIView view;
  final Happened event;
  final double face;
  final bool beside;
  final VoidCallback onEnd;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      Duration(milliseconds: widget.event is Asked ? 1700 : 3800),
      widget.onEnd,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Reveal(:table, :view, :event, :face, :beside) = widget;
    final player = table.player(event.player);
    if (player == null) return const SizedBox.shrink();
    final texts = AppLocalizations.of(context);
    final palette = context.palette;
    final drums = event is Tried;
    final delay = drums ? drumroll : 0;
    final size = beside ? 19.0 : 25.0;
    // I see on my own forehead what was a question mark until now.
    final own = player.id == table.me?.id
        ? view.characters[event.player]
        : null;
    final worn = WornNote(
      table: table,
      view: view,
      player: player,
      size: size,
      slap: own == null ? null : 0,
    );
    final stamp = switch (event) {
      Asked(:final answer) => answer,
      Tried(:final right) => right ? Answer.yes : Answer.no,
      Quit() => null,
    };
    final stampInk = stamp == Answer.yes
        ? Theme.of(context).brightness == Brightness.dark
              ? palette.speaking
              : const Color(0xFF256B34)
        : palette.error;
    return _Middle(
      beside: beside,
      picture: Portrait(
        table: table,
        player: player,
        face: face,
        struck: own == null ? null : delay,
        note: own != null && drums
            ? OwnNote(
                seat: table.game!.players.indexOf(player),
                size: size,
                text: texts.say(own.name),
                emoji: own.emoji,
              )
            : drums
            ? Tremble(child: worn)
            : worn,
      ),
      words: [
        if (event case Tried(:final words?)) Speech(words, beside: beside),
        const SizedBox(height: 8),
        Once(
          delay: delay,
          length: 260,
          builder: (context, t, child) {
            final u = 1 - Curves.easeOutCubic.transform(t);
            return Opacity(
              opacity: 1 - u,
              child: Transform.scale(
                scale: 1 + 0.35 * u,
                alignment: beside ? Alignment.centerLeft : Alignment.center,
                child: child,
              ),
            );
          },
          child: Column(
            crossAxisAlignment: beside
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            spacing: 6,
            children: [
              if (stamp != null)
                Transform.rotate(
                  angle: -4 * pi / 180,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: stampInk, width: 3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      texts.answer(stamp),
                      style: GameLook.print.copyWith(
                        fontSize: beside ? 21 : 25,
                        height: 1.3,
                        color: stampInk,
                      ),
                    ),
                  ),
                ),
              FittedText(
                texts.outcome(table, view, event),
                textAlign: beside ? TextAlign.start : TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                  color: palette.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class Scene extends StatelessWidget {
  const Scene({
    super.key,
    required this.table,
    required this.view,
    required this.turn,
    required this.memory,
    required this.face,
    required this.wide,
    this.actions,
  });

  final GameTable table;
  final WhoAmIView view;
  final Player turn;
  final Memory memory;

  /// How large the picture in the middle is.
  final double face;

  /// The others stand on both sides, not under.
  final bool wide;

  /// What I can do, under all of it.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final phase = view.phase;
    final mine = turn.id == table.me?.id;
    final hint = mine || table.sharing ? null : view.characters[turn.id]?.hint;
    final asked = view.askedBy(turn.id);
    final guess = phase is WhoAmIJudging ? phase.guess : null;

    Widget? mark(Player player) => switch (phase) {
      WhoAmIQuestions(:final answers) => switch (answers[player.id]) {
        null => null,
        final answer => AnswerMark(answer, size: 22),
      },
      WhoAmIJudging(:final voted) when voted.contains(player.id) =>
        const _Slip(),
      _ => null,
    };

    final event = memory.event;
    final quiet = event is Asked && event.answer != Answer.no;
    final middle = event != null && !quiet
        ? Reveal(
            key: ObjectKey(event),
            table: table,
            view: view,
            event: event,
            face: face,
            beside: !wide,
            onEnd: memory.shown,
          )
        : _Middle(
            key: ValueKey(turn.id),
            beside: !wide,
            picture: Portrait(
              table: table,
              player: turn,
              face: face,
              note: WornNote(
                table: table,
                view: view,
                player: turn,
                size: wide ? 25 : 19,
              ),
            ),
            words: [
              if (guess != null)
                Speech(guess, beside: !wide)
              else
                Padding(
                  padding: EdgeInsets.only(top: wide ? 8 : 0),
                  child: FittedText(
                    mine ? texts.gamesSeatYou : table.called(turn),
                    maxLines: 2,
                    textAlign: wide ? TextAlign.center : TextAlign.start,
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: palette.text,
                    ),
                  ),
                ),
              if (hint != null)
                Padding(
                  padding: EdgeInsets.only(top: guess == null ? 2 : 8),
                  child: FittedText(
                    texts.say(hint),
                    textAlign: wide ? TextAlign.center : TextAlign.start,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      color: palette.text,
                    ),
                  ),
                ),
              if (guess == null && asked > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    [
                      texts.gamesWhoQuestions(asked),
                      if (memory.streak > 1)
                        texts.gamesWhoStreak(memory.streak),
                    ].join(' · '),
                    style: TextStyle(fontSize: 13, color: palette.muted),
                  ),
                ),
            ],
          );

    final others = [
      for (final player in table.game!.players)
        if (player.id != turn.id && !player.gone) player,
    ];
    final half = (others.length / 2).ceil();
    // So that the buttons under it stay where they are when a reveal takes
    // its place.
    final stage = ConstrainedBox(
      constraints: BoxConstraints(minHeight: wide ? face * 2.15 : face * 1.6),
      child: Align(
        alignment: wide ? Alignment.bottomCenter : Alignment.center,
        heightFactor: 1,
        child: middle,
      ),
    );
    Widget faces(Iterable<Player> players, WrapAlignment alignment) =>
        Semantics(
          label: texts.gamesWhoOthers,
          explicitChildNodes: true,
          child: Faces(
            table: table,
            players: players.toList(),
            alignment: alignment,
            mark: mark,
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: wide ? 18 : 14,
      children: [
        if (wide)
          Row(
            spacing: 12,
            children: [
              Expanded(
                flex: 5,
                child: faces(others.take(half), WrapAlignment.end),
              ),
              Expanded(flex: 7, child: stage),
              Expanded(
                flex: 5,
                child: faces(others.skip(half), WrapAlignment.start),
              ),
            ],
          )
        else ...[
          stage,
          faces(others, WrapAlignment.center),
        ],
        ?actions,
      ],
    );
  }
}

/// Somebody here is writing a note for me: an owl that will not let me look.
class Writer extends StatelessWidget {
  const Writer({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 220 / 190,
      child: RepaintBoundary(
        child: Once(
          delay: 600,
          length: 2700,
          builder: (context, t, _) =>
              CustomPaint(painter: _Writer(t, GameLook.of(context).shadow)),
        ),
      ),
    ),
  );
}

class _Writer extends CustomPainter {
  const _Writer(this.t, this.shadow);

  final double t;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 220)
      ..drawOval(
        const Rect.fromLTRB(20, 172, 204, 188),
        Paint()..color = shadow,
      );
    paintOwl(canvas, 112, 84, 0.2, look: -1);
    canvas
      ..placed(112, 150, degrees: -4, () {
        canvas
          ..box(-62, -28, 124, 62, 0xFFCBB487, 3)
          ..box(-62, -32, 124, 62, 0xFFFBE3A6, 3)
          ..fill('M-62 -32 h124 v9 h-124 Z', 0xFFECD08A)
          ..stroke(
            'M-46 -6 q6 -9 11 0 t11 0 t11 0 t11 0 M-46 12 q6 -7 11 0 t11 0',
            0x592B2A45,
            3,
            round: true,
          );
      })
      // A few strokes, then it thinks.
      ..placed(
        sin(t * 3 * 2 * pi) * -6,
        sin(t * 3 * 2 * pi) * 2,
        () => canvas
          ..fill('M116 146 L122 130 L160 92 L171 103 L133 141 Z', 0xFFF0A35E)
          ..fill('M160 92 L171 103 L165 109 L154 98 Z', 0xFFD97B8C)
          ..fill('M116 146 L122 130 L133 141 Z', 0xFFFBE8D0)
          ..fill('M116 146 L118.4 139.5 L122.6 143.6 Z', 0xFF2B2A45),
      );
  }

  @override
  bool shouldRepaint(_Writer old) => old.t != t || old.shadow != shadow;
}
