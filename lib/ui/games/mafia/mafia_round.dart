import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../board.dart';
import '../look.dart';
import '../pieces.dart';
import 'ballots.dart';
import 'ending.dart';
import 'hand.dart';
import 'house.dart';
import 'last_card.dart';
import 'light.dart';
import 'morning.dart';
import 'roles.dart';
import 'town.dart';

/// A round of Mafia on the table, in every phase of it. Made anew only for
/// another round: its state lasts through the phases.
class MafiaRound extends StatefulWidget {
  const MafiaRound({super.key, required this.table, required this.view});

  final GameTable table;
  final MafiaView view;

  @override
  State<MafiaRound> createState() => _MafiaRoundState();
}

class _MafiaRoundState extends State<MafiaRound> {
  /// My card stays as it lies when the table is laid another way.
  final _hand = GlobalKey();
  bool _open = false;

  /// Hardly any height: whom to tap comes before what there is to read.
  bool _low = false;

  String? _chapter;
  Timer? _news;

  GameTable get _table => widget.table;
  MafiaView get _view => widget.view;
  MafiaPhase get _phase => _view.phase;
  MafiaDesk get _desk => MafiaDesk.of(_table);

  /// The news of the phase is out.
  bool get _out => holdsStill(context) || _desk.told == _chapter;

  Light get _light =>
      lightOf(_view, risen: holdsStill(context) || _desk.risen == _chapter);

  bool get _lost => _view.fallenOf(_table.me?.id ?? '') != null;
  bool get _alive => _table.playing && !_lost;

  /// Others may look at my screen.
  bool get _discreet => _table.sharing;
  bool get _secrets => !_discreet || _open;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(MafiaRound old) {
    super.didUpdateWidget(old);
    _follow();
  }

  @override
  void dispose() {
    _news?.cancel();
    super.dispose();
  }

  void _follow() {
    final chapter = chapterOf(_phase);
    if (chapter == _chapter) return;
    _chapter = chapter;
    _news?.cancel();
    // The ballots say themselves when they are counted.
    if (chapter == null || _phase is MafiaVerdict || _out) return;
    _news = Timer(lightFirst, () {
      _tell();
      _news = Timer(
        const Duration(milliseconds: 700),
        () => _desk.risen = chapter,
      );
    });
  }

  void _tell() => _desk.told = _chapter!;

  String _names(List<String> ids) => ids.map(_table.nameOf).join(', ');

  /// What I do tonight.
  String? _task(AppLocalizations texts) {
    final phase = _phase;
    if (phase is! MafiaNight || !_alive) return null;
    final team = _view.team;
    return switch (_view.role) {
      null => null,
      MafiaRole.mafia when phase.meeting =>
        team.isEmpty
            ? texts.gamesMafiaNightMeetAlone
            : texts.gamesMafiaNightMeetTeam(_names(team)),
      MafiaRole.mafia =>
        team.isEmpty
            ? texts.gamesMafiaNightMafia
            : texts.gamesMafiaNightMafiaTeam,
      MafiaRole.doctor when phase.meeting => texts.gamesMafiaNightMeetDoctor,
      MafiaRole.doctor => texts.gamesMafiaNightDoctor,
      MafiaRole.commissioner => texts.gamesMafiaNightCommissioner,
      MafiaRole.civilian => texts.gamesMafiaNightCivilian,
    };
  }

  /// What the paper says of the night.
  ({String headline, String story}) _paper(
    AppLocalizations texts,
    MafiaDay day,
  ) => switch (day.killed) {
    null => (
      headline: texts.gamesMafiaPaperQuiet,
      story: day.day == 1
          ? texts.gamesMafiaPaperFirst
          : texts.gamesMafiaPaperQuietWhy,
    ),
    final killed => (
      headline: killed == _table.me?.id
          ? texts.gamesMafiaPaperYou
          : texts.gamesMafiaPaperKilled(_table.nameOf(killed)),
      story: texts.gamesMafiaRoleSecret,
    ),
  };

  ({String title, String? detail, String? said}) _words(
    AppLocalizations texts,
    String? task,
  ) {
    switch (_phase) {
      case MafiaCards():
        return (
          title: texts.gamesMafiaCardsTitle,
          detail: _alive
              ? texts.gamesMafiaCardsDetail
              : texts.gamesMafiaCardsWatch,
          said: null,
        );
      case MafiaNight(:final day):
        return (
          title: texts.gamesMafiaNightTitle(day),
          detail: task == null
              ? texts.gamesMafiaNightAsleep
              : _discreet
              ? texts.gamesMafiaNightPrivate
              : task,
          said: null,
        );
      case final MafiaDay phase:
        if (!_out) {
          return (title: texts.gamesMafiaDayWaking, detail: null, said: null);
        }
        final (:headline, :story) = _paper(texts, phase);
        return (
          title: texts.gamesMafiaDayTitle(phase.day),
          detail: _alive && _view.checks.isNotEmpty && !_discreet
              ? texts.gamesMafiaDayCheck
              : texts.gamesMafiaDayTalk,
          said: '$headline. $story',
        );
      case MafiaVote(:final among):
        return among.isEmpty
            ? (
                title: texts.gamesMafiaVoteTitle,
                detail: texts.gamesMafiaVoteDetail,
                said: null,
              )
            : (
                title: texts.gamesMafiaVoteAgain,
                detail: texts.gamesMafiaVoteAmong(_names(among)),
                said: null,
              );
      case MafiaVerdict() when !_out:
        return (
          title: texts.gamesMafiaVerdictCounting,
          detail: texts.gamesMafiaVerdictOpen,
          said: null,
        );
      case MafiaVerdict(:final out, :final votes, :final choosing, :final role):
        final (title, detail) = switch (out) {
          null => (
            texts.gamesMafiaVerdictNobody,
            switch (spared(votes)) {
              Spared.none => texts.gamesMafiaVerdictNone,
              Spared.nobody => texts.gamesMafiaVerdictMost,
              Spared.tie => texts.gamesMafiaVerdictTie,
            },
          ),
          final out when out == _table.me?.id => (
            texts.gamesMafiaVerdictYou,
            texts.gamesMafiaVerdictYourWord,
          ),
          final out => (
            texts.gamesMafiaVerdictOut(_table.nameOf(out)),
            texts.gamesMafiaVerdictWord,
          ),
        };
        return (
          title: title,
          detail: detail,
          said: [
            '$title. $detail',
            if (out != null && !choosing) texts.roleOr(role),
          ].join(' '),
        );
      case MafiaFinished():
        return (title: '', detail: null, said: null);
    }
  }

  HouseState _house(AppLocalizations texts, Player player) {
    final phase = _phase;
    final me = _table.me;
    final id = player.id;
    final choosing = _alive && (phase is MafiaNight || phase is MafiaVote);
    final no = choosing ? refusal(_view, me!.id, id) : null;
    // While others may look, a door that stays shut must not tell on me
    // either.
    final shut =
        no != null && (_secrets || no == Refusal.fallen || no == Refusal.self);
    final fallen = phase is MafiaDay && phase.killed == id && !_out
        ? null
        : _view.fallenOf(id);
    return HouseState(
      fallen: fallen,
      done: switch (phase) {
        MafiaVote(:final voted) when voted.contains(id) =>
          texts.gamesMafiaVoteVoted,
        MafiaCards(:final ready) ||
        MafiaDay(:final ready) when ready.contains(id) => texts.gamesMafiaReady,
        _ => null,
      },
      tag: !shut
          ? null
          : switch (no) {
              Refusal.team => texts.gamesMafiaTagTeam,
              Refusal.lastNight => texts.gamesMafiaTagLastNight,
              Refusal.fallen || Refusal.self || Refusal.notTied => null,
            },
      marks: [
        if (phase is MafiaNight && _secrets)
          for (final pick in _view.teamPicks)
            if (pick.against == id) pick.by,
      ],
      chosen: switch (phase) {
        MafiaNight() => _view.yourPick == id,
        MafiaVote(:final yourVote) => yourVote == id,
        _ => false,
      },
      quiet:
          phase is MafiaVote &&
          phase.among.isNotEmpty &&
          !phase.among.contains(id),
      enabled: !shut,
      onPressed: !choosing || fallen != null
          ? null
          : () => _table.send(
              phase is MafiaNight
                  ? GameAction.pick(id)
                  : GameAction.voteOut(id),
            ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _low = constraints.maxHeight < lowBoard;
      final foot = _foot(context, wide: constraints.maxWidth >= wideBoard);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _board(context, talk: foot == null)),
          if (foot != null) BoardFoot(child: foot),
        ],
      );
    },
  );

  /// What a short phase waits for: in sight whatever is scrolled.
  Widget? _foot(BuildContext context, {required bool wide}) {
    if (!_alive) return null;
    final texts = AppLocalizations.of(context);
    return switch (_phase) {
      final MafiaVote phase => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        runSpacing: 6,
        children: [_nobody(texts, phase), _Hint(_voted(texts, phase))],
      ),
      final MafiaDay phase when !wide => Talk(
        table: _table,
        view: _view,
        phase: phase,
        out: _out,
      ),
      _ => null,
    };
  }

  /// [talk]: how many are ready to vote has its place under the news.
  Widget _board(BuildContext context, {required bool talk}) {
    final phase = _phase;
    if (phase is MafiaFinished) {
      return BoardScroll(
        table: _table,
        child: Ending(table: _table, view: _view, phase: phase),
      );
    }
    final texts = AppLocalizations.of(context);
    final task = _task(texts);
    final words = _words(texts, task);
    // Not even I know yet that I did not wake up.
    final unaware = phase is MafiaDay && phase.killed == _table.me?.id && !_out;
    // Whom the day took, for the evening after it.
    final exiled = phase is MafiaNight
        ? _view.fallen
              .where((f) => f.how == Fall.votedOut && f.day == phase.day - 1)
              .firstOrNull
        : null;
    final asides = [
      if (_table.me != null && _lost && !unaware)
        _Line(text: texts.gamesMafiaFallenYou),
      if (_view.hush && !unaware)
        _Line(
          icon: WiselessIcons.micOff,
          text: !_table.playing
              ? texts.gamesMafiaHushLeft
              : _lost
              ? texts.gamesMafiaHushFallen
              : texts.gamesMafiaHushNight,
        ),
      if (exiled != null)
        Padding(
          key: ValueKey(exiled.player),
          padding: const EdgeInsets.only(top: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Enter.stamp(
              delay: 500,
              child: _Exiled(table: _table, fallen: exiled),
            ),
          ),
        ),
    ];
    return BoardScroll(
      table: _table,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhaseBanner(
            table: _table,
            title: words.title,
            detail: words.detail,
            said: words.said,
          ),
          if (!_low) ...asides,
          SizedBox(height: _low ? 10 : 20),
          LayoutBuilder(
            builder: (context, constraints) =>
                _scene(texts, task, constraints.maxWidth, talk: talk),
          ),
          if (_low) ...asides,
        ],
      ),
    );
  }

  Widget _scene(
    AppLocalizations texts,
    String? task,
    double width, {
    required bool talk,
  }) {
    final phase = _phase;
    final town = _town(texts, width, talk: talk);
    final role = _view.role;
    if (role == null) return town;
    final dealt = phase is MafiaCards;
    final wide = width >= 688;
    final narrow = width < 448;
    final card = !dealt
        ? 120.0
        : wide
        ? 208.0
        : _low
        ? 120.0
        : narrow
        ? 150.0
        : 208.0;
    final hand = Hand(
      key: _hand,
      table: _table,
      view: _view,
      role: role,
      width: card,
      open: _open,
      onTurned: (open) => setState(() => _open = open),
      task: _discreet ? task : null,
    );
    if (dealt) {
      final start = _alive ? _start(texts, phase) : const SizedBox();
      return wide
          ? Row(
              spacing: 24,
              children: [
                SizedBox(
                  width: 272,
                  child: Column(spacing: 14, children: [hand, start]),
                ),
                Expanded(child: town),
              ],
            )
          : Column(
              spacing: 20,
              children: [
                // Side by side, so that the button is in sight above the
                // controls of the call.
                if (narrow || _low)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 14,
                    children: [
                      SizedBox(width: card + 10, child: hand),
                      Flexible(child: start),
                    ],
                  )
                else ...[
                  hand,
                  start,
                ],
                town,
              ],
            );
    }
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              Expanded(child: town),
              SizedBox(width: 224, child: hand),
            ],
          )
        : Column(
            spacing: 24,
            // While the screen is shared the card has the words of the phase:
            // it goes first.
            children: _discreet ? [hand, town] : [town, hand],
          );
  }

  Widget _start(AppLocalizations texts, MafiaCards phase) {
    final ready = phase.ready.contains(_table.me!.id);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        FilledButton(
          onPressed: ready ? null : () => _table.send(GameAction.ready),
          child: Text(
            ready ? texts.gamesMafiaReady : texts.gamesMafiaCardsReady,
            textAlign: TextAlign.center,
          ),
        ),
        if (ready) Enter.settle(child: _Hint(texts.gamesMafiaWaiting)),
      ],
    );
  }

  Widget _town(AppLocalizations texts, double width, {required bool talk}) {
    final phase = _phase;
    final players = _table.game!.players;
    if (phase is MafiaVerdict) return _verdict(phase, width);
    final choosing = _alive && (phase is MafiaNight || phase is MafiaVote);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (phase is MafiaDay)
          Padding(
            key: ValueKey(phase.day),
            padding: const EdgeInsets.only(bottom: 20),
            child: _morning(texts, phase, talk: talk),
          ),
        if (phase is MafiaCards)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _Deck(deck(_view, players.length)),
          ),
        Street(
          key: const ValueKey('street'),
          table: _table,
          players: players,
          light: _light,
          stateOf: (player) => _house(texts, player),
          doorsteps: phase is MafiaNight,
          arrives: phase is MafiaCards,
          low: _low,
          label: choosing ? _words(texts, null).title : null,
        ),
        if (choosing)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: _Hint(texts.gamesMafiaChange),
          ),
      ],
    );
  }

  Widget _morning(
    AppLocalizations texts,
    MafiaDay phase, {
    required bool talk,
  }) {
    final (:headline, :story) = _paper(texts, phase);
    return Morning(
      table: _table,
      view: _view,
      phase: phase,
      headline: headline,
      story: story,
      out: _out,
      talk: talk,
    );
  }

  Widget _verdict(MafiaVerdict phase, double width) {
    final shown = _out && phase.out != null;
    final beside = width >= 940;
    final ballots = Ballots(
      key: ValueKey(phase.day),
      table: _table,
      phase: phase,
      over: _out,
      onOver: _tell,
    );
    final last = shown
        ? LastCard(table: _table, phase: phase, width: beside ? 120 : 96)
        : null;
    final above = last == null
        ? const SizedBox(width: double.infinity)
        : Padding(padding: const EdgeInsets.only(bottom: 20), child: last);
    // The buttons come before the count there: twenty seconds are not for
    // scrolling.
    return beside
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [
              Expanded(flex: 4, child: ballots),
              Expanded(flex: 3, child: last ?? const SizedBox()),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // It cannot be told to take no time.
              if (holdsStill(context))
                above
              else
                AnimatedSize(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  child: above,
                ),
              ballots,
            ],
          );
  }

  String _voted(AppLocalizations texts, MafiaVote phase) {
    final voters = present(_view, _table.game!.players);
    return texts.gamesMafiaVoteCount(
      voters.where((p) => phase.voted.contains(p.id)).length,
      voters.length,
    );
  }

  Widget _nobody(AppLocalizations texts, MafiaVote phase) {
    final palette = context.palette;
    final chosen =
        phase.yourVote == null && phase.voted.contains(_table.me?.id);
    return Semantics(
      selected: chosen,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: chosen ? palette.accent : sillOf(context),
          foregroundColor: chosen ? palette.onAccent : palette.text,
        ),
        onPressed: () => _table.send(GameAction.voteOut(null)),
        child: Text(texts.gamesMafiaVoteNobody),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: 13, color: context.palette.muted),
  );
}

/// What holds for me besides the phase.
class _Line extends StatelessWidget {
  const _Line({this.icon, required this.text});

  final WiselessIconData? icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = context.palette.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        spacing: 7,
        children: [
          if (icon case final icon?) WiselessIcon(icon, size: 15, color: muted),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 15, color: muted)),
          ),
        ],
      ),
    );
  }
}

/// Who had to go today, and what they were if they showed it.
class _Exiled extends StatelessWidget {
  const _Exiled({required this.table, required this.fallen});

  final GameTable table;
  final Fallen fallen;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final role = fallen.role;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: sillOf(context),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 7, 16, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            if (role == null)
              const Gravestone(size: 28)
            else
              RoleCoin(role, size: 30),
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: texts.gamesMafiaStoryVotedOut(
                    table.nameOf(fallen.player),
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  children: [
                    TextSpan(
                      text: ' ${texts.roleOr(role)}',
                      style: const TextStyle(fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 15,
                  height: 1.35,
                  color: context.palette.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How many of each role were dealt.
class _Deck extends StatelessWidget {
  const _Deck(this.roles);

  final List<(MafiaRole, int)> roles;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            texts.gamesMafiaCardsDeck,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: palette.text,
            ),
          ),
        ),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            for (final (role, count) in roles)
              MergeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 7,
                  children: [
                    RoleCoin(role, size: 30),
                    Text(
                      texts.role(role),
                      style: TextStyle(fontSize: 15, color: palette.text),
                    ),
                    if (count > 1)
                      Text(
                        '× $count',
                        style: TextStyle(fontSize: 15, color: palette.muted),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
