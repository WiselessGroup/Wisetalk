import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../board.dart';
import '../keys.dart';
import '../look.dart';
import '../pieces.dart';
import '../words.dart';
import 'case_closed.dart';
import 'desk.dart';
import 'dossier.dart';
import 'interrogation.dart';
import 'moves.dart';
import 'statements.dart';
import 'suspects.dart';
import 'word_list.dart';

/// A round of Spy on the table, in every phase of it. Made anew only for
/// another round: its state lasts through the phases.
class SpyRound extends StatefulWidget {
  const SpyRound({super.key, required this.table, required this.view});

  final GameTable table;
  final SpyView view;

  @override
  State<SpyRound> createState() => _SpyRoundState();
}

class _SpyRoundState extends State<SpyRound> {
  /// From here on the folder lies beside the rest.
  static const _wide = 736.0;

  // An open card and half a note stay as they are when a phase comes to its
  // end or the window changes its shape.
  final _card = GlobalKey();
  final _statements = GlobalKey();
  final _top = GlobalKey();
  final _accuse = FocusNode();

  /// The last suspect the others let go: said until the turn goes on.
  ({String suspect, String turn})? _acquitted;

  GameTable get table => widget.table;
  SpyView get view => widget.view;

  @override
  void didUpdateWidget(SpyRound old) {
    super.didUpdateWidget(old);
    final (was, phase) = (old.view.phase, view.phase);
    if (phase is! SpyHints) {
      deskOf(table).rest();
      _acquitted = null;
    } else if (was is SpyAccusation) {
      _acquitted = (suspect: was.suspect, turn: phase.turn);
    }
    if (was.runtimeType != phase.runtimeType) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _rise());
    }
  }

  /// The news and the buttons of a phase are at the top, and there are only
  /// seconds to vote.
  void _rise() {
    final top = _top.currentContext;
    if (top == null) return;
    unawaited(
      Scrollable.ensureVisible(
        top,
        duration: motion(top, const Duration(milliseconds: 260)),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _accuse.dispose();
    super.dispose();
  }

  void _letGo() {
    deskOf(table).accuse(on: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accuse.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final phase = view.phase;
    if (phase is SpyFinished) {
      return BoardScroll(
        table: table,
        child: CaseClosed(key: _top, table: table, phase: phase),
      );
    }
    final scene = switch (phase) {
      SpyAccusation() || SpyJudging() => Interrogation(
        key: ValueKey(phase.runtimeType),
        table: table,
        phase: phase,
      ),
      _ => null,
    };
    final moves = phase is SpyHints && table.playing
        ? Moves(table: table, view: view, accuse: _accuse)
        : null;
    final people = phase is SpyLastVote
        ? Suspects(table: table, phase: phase)
        : Statements(key: _statements, table: table, phase: phase);
    final words = view.words.isEmpty
        ? null
        : WordList(table: table, words: view.words);
    return BoardScroll(
      table: table,
      child: LayoutBuilder(
        key: _top,
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _wide;
          final dossier = Dossier(
            card: _card,
            table: table,
            view: view,
            upright: wide,
          );
          if (wide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [
                _banner(context),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 28,
                  children: [
                    SizedBox(width: 264, child: dossier),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 20,
                        children: [?scene, ?moves, people, ?words],
                      ),
                    ),
                  ],
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              _banner(context),
              ?scene,
              if (phase is SpyLastVote) people,
              dossier,
              ?moves,
              if (phase is! SpyLastVote) people,
              ?words,
            ],
          );
        },
      ),
    );
  }

  Widget _banner(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final phase = view.phase;
    final me = table.playing ? table.me!.id : null;
    final mine = phase is SpyHints && phase.turn == me;
    final (:title, :detail, :said) = _words(texts, mine: mine);
    if (errandOf(table, view) == Errand.accuse) {
      return PhaseBanner(
        table: table,
        title: texts.gamesSpyAccuseTitle,
        detail: texts.gamesSpyAccuseDetail,
        said: said ?? title,
        until: texts.gamesSpyUntilVote,
        children: [NameTags(table: table, onCancel: _letGo)],
      );
    }
    return PhaseBanner(
      table: table,
      title: title,
      detail: detail,
      said: said,
      turnLeft: phase is SpyHints && !mine ? table.turnLeft : null,
      until: phase is SpyHints ? texts.gamesSpyUntilVote : null,
      children: [
        if (phase is SpyHints && mine)
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(192, 48)),
            onPressed: () => table.send(GameAction.pass(phase.turn)),
            child: _SaidIt(table: table),
          )
        else if (phase is SpyHints && table.manages)
          OutlinedButton(
            onPressed: () => table.send(GameAction.pass(phase.turn)),
            child: Text(texts.gamesSpyTurnPass),
          )
        else if (me != null)
          ?switch (phase) {
            SpyAccusation(:final by, :final suspect, :final yourVote)
                when by != me && suspect != me =>
              _vote(
                texts,
                texts.gamesSpyAccusationYes,
                texts.gamesSpyAccusationNo,
                yourVote,
              ),
            SpyJudging(:final spy, :final yourVote) when spy != me => _vote(
              texts,
              texts.gamesSpyJudgeYes,
              texts.gamesSpyJudgeNo,
              yourVote,
            ),
            _ => null,
          },
      ],
    );
  }

  Widget _vote(AppLocalizations texts, String yes, String no, bool? voted) =>
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: AnswerKeys(
          label: texts.gamesSpyAccusationChoice,
          keys: {Answer.yes: yes, Answer.no: no},
          chosen: switch (voted) {
            null => null,
            true => Answer.yes,
            false => Answer.no,
          },
          onPicked: (answer) =>
              table.send(GameAction.agree(yes: answer == Answer.yes)),
        ),
      );

  /// Of the banner, for what everybody knows: people play with their speakers
  /// on.
  ({String title, String detail, String? said}) _words(
    AppLocalizations texts, {
    required bool mine,
  }) {
    final me = table.me?.id;
    final name = table.nameOf;
    switch (view.phase) {
      case SpyHints(:final turn):
        final title = mine
            ? texts.gamesSpyTurnYours
            : texts.gamesSpyTurnOther(name(turn));
        final acquitted = _acquitted;
        if (acquitted != null &&
            acquitted.turn == turn &&
            table.player(acquitted.suspect)?.gone == false) {
          final detail = texts.gamesSpyAccusationFailed(
            name(acquitted.suspect),
          );
          return (title: title, detail: detail, said: '$detail $title');
        }
        final next = nextAfter(turn, table.game!.players);
        return (
          title: title,
          detail: mine
              ? texts.gamesSpyTurnHow
              : next == null
              ? ''
              : next.id == me
              ? texts.gamesSpyTurnYouNext
              : texts.gamesSpyTurnNext(next.name),
          said: null,
        );
      case SpyAccusation(:final by, :final suspect):
        if (suspect == me) {
          return (
            title: texts.gamesSpyAccusationYou(name(by)),
            detail: texts.gamesSpyAccusationDefend,
            said: null,
          );
        }
        if (by == me) {
          return (
            title: texts.gamesSpyAccusationYours(name(suspect)),
            detail: texts.gamesSpyAccusationConvince,
            said: null,
          );
        }
        final title = texts.gamesSpyAccusationTitle(name(suspect));
        final needed = view.spies > 1
            ? texts.gamesSpyAccusationButOne
            : texts.gamesSpyAccusationAll;
        final detail = '${texts.gamesSpyAccusationBy(name(by))} $needed';
        return (title: title, detail: detail, said: '$title $detail');
      case SpyJudging(:final spy):
        return (
          title: spy == me
              ? texts.gamesSpyJudgeMine
              : texts.gamesSpyJudgeTitle(name(spy)),
          detail: spy == me
              ? texts.gamesSpyJudgeMineDetail
              : table.playing
              ? texts.gamesSpyJudgeDetail
              : texts.gamesSpyJudgeWatch,
          said: null,
        );
      case SpyLastVote(:final yourVote):
        return (
          title: texts.gamesSpyLastTitle(view.spies),
          detail: !table.playing
              ? texts.gamesSpyLastWatch
              : yourVote != null
              ? texts.gamesSpyLastVoted
              : texts.gamesSpyLastTap,
          said: null,
        );
      case SpyFinished():
        return (title: '', detail: '', said: null);
    }
  }
}

/// The one button of my turn, with what is left of it.
class _SaidIt extends StatelessWidget {
  const _SaidIt({required this.table});

  final GameTable table;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: table.turnLeft,
    builder: (context, left, _) => Text.rich(
      semanticsLabel: AppLocalizations.of(context).gamesSpyTurnSaid,
      TextSpan(
        text: AppLocalizations.of(context).gamesSpyTurnSaid,
        children: [
          if (left != null)
            TextSpan(
              text: '   ${clock(left)}',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    ),
  );
}
