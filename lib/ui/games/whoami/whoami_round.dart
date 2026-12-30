import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../../common.dart';
import '../board.dart';
import '../keys.dart';
import '../pieces.dart';
import '../words.dart';
import 'desk.dart';
import 'memory.dart';
import 'note.dart';
import 'notebook.dart';
import 'podium.dart';
import 'roster.dart';
import 'scene.dart';

/// A round of Who Am I on the table, in every phase of it. Made anew only for
/// another round: its state lasts through the phases.
class WhoAmIRound extends StatefulWidget {
  const WhoAmIRound({super.key, required this.table, required this.view});

  final GameTable table;
  final WhoAmIView view;

  @override
  State<WhoAmIRound> createState() => _WhoAmIRoundState();
}

class _WhoAmIRoundState extends State<WhoAmIRound> {
  late final Memory _memory = Memory.of(widget.table);

  /// I want another character for whom I have picked already.
  bool _repick = false;
  bool _guessing = false;

  /// The button that led to the characters: the keyboard goes back to it.
  final _back = FocusNode();

  GameTable get _table => widget.table;
  WhoAmIView get _view => widget.view;

  @override
  void initState() {
    super.initState();
    // What happened while the table was out of sight is no news any more.
    _memory.event = null;
  }

  @override
  void didUpdateWidget(WhoAmIRound old) {
    super.didUpdateWidget(old);
    if (_view.turn != _table.game!.you) _guessing = false;
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _return() {
    setState(() => _repick = _guessing = false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _back.requestFocus());
  }

  void _stick(Draft draft) {
    setState(() => _repick = false);
    final index = draft.index;
    _table.send(
      index == null
          ? GameAction.chooseWords(AppLocalizations.of(context).say(draft.name))
          : GameAction.choose(index),
    );
  }

  void _guess(Draft draft) {
    setState(() => _guessing = false);
    _table.send(GameAction.guess(AppLocalizations.of(context).say(draft.name)));
  }

  Future<void> _giveUp() async {
    final texts = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: texts.gamesWhoGiveUpTitle,
      message: texts.gamesWhoGiveUpMessage,
      action: texts.gamesWhoGiveUp,
    );
    if (sure && mounted && !_view.over && _view.guesses(_table.me?.id)) {
      _table.send(GameAction.giveUp);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _memory,
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final me = _table.playing ? _table.me : null;
        return switch (_view.phase) {
          final WhoAmIChoosing phase => _choosing(phase, me, size),
          WhoAmIQuestions() || WhoAmIJudging() => _playing(me, size),
          WhoAmIFinished() => BoardScroll(
            table: _table,
            child: _memory.event is Tried
                ? Center(child: _reveal(size))
                : Podium(table: _table, view: _view),
          ),
        };
      },
    ),
  );

  double _face(Size size) => size.width >= wideBoard
      ? (size.height * 0.22).clamp(84, 150)
      : size.height < 330
      ? 60
      : 80;

  Widget _reveal(Size size) => Reveal(
    key: ObjectKey(_memory.event),
    table: _table,
    view: _view,
    event: _memory.event!,
    face: _face(size),
    beside: size.width < wideBoard,
    onEnd: _memory.shown,
  );

  Widget _head(String title, String? detail, {String? said, Player? target}) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        PhaseBanner(table: _table, title: title, detail: detail, said: said),
        if (_table.playing && _table.sharing)
          _Sharing(
            target == null
                ? texts.gamesWhoSharing
                : texts.gamesWhoSharingPick(_table.called(target)),
          ),
      ],
    );
  }

  // --- The notes are written -------------------------------------------------

  Widget _choosing(WhoAmIChoosing phase, Player? me, Size size) {
    final texts = AppLocalizations.of(context);
    final target = me == null ? null : _table.player(phase.yourTarget);
    final choice = phase.yourChoice;
    final ready = _Ready(table: _table, ready: phase.ready);
    if (target != null && (choice == null || _repick)) {
      final setup = _table.game!.setup;
      return Desk(
        key: ValueKey(target.id),
        table: _table,
        player: target,
        head: _head(
          texts.gamesWhoPickTitle(_table.called(target)),
          texts.gamesWhoPickDetail(_table.called(target)),
          target: target,
        ),
        label: texts.gamesWhoPickSearch,
        ideas: true,
        words: setup is WhoAmISetup && setup.ownWords
            ? (
                name: texts.gamesWhoPickWords,
                detail: texts.gamesWhoPickWordsDetail,
              )
            : null,
        action: texts.gamesWhoPickStick,
        onSend: _stick,
        autofocus: _repick,
        onCancel: choice == null ? null : _return,
        foot: ready,
      );
    }
    final wide = size.width >= wideBoard;
    return BoardScroll(
      table: _table,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          if (target != null && choice != null) ...[
            _head(
              texts.gamesWhoPickedTitle(_table.called(target)),
              texts.gamesWhoPickedDetail,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: wide ? 40 : 20,
              children: [
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 256 : 160),
                    child: _picked(target, choice, wide: wide),
                  ),
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 208 : 128),
                    child: const Writer(),
                  ),
                ),
              ],
            ),
            Center(
              child: OutlinedButton(
                focusNode: _back,
                onPressed: () => setState(() => _repick = true),
                child: Text(texts.gamesWhoPickedChange),
              ),
            ),
          ] else ...[
            _head(texts.gamesWhoWaitTitle, texts.gamesWhoWaitDetail),
            const Center(child: SizedBox(width: 176, child: Writer())),
          ],
          ready,
        ],
      ),
    );
  }

  Widget _picked(Player target, Character choice, {required bool wide}) {
    final seat = _table.game!.players.indexOf(target);
    final size = wide ? 25.0 : 19.0;
    final name = AppLocalizations.of(context).say(choice.name);
    return Portrait(
      key: ValueKey(name),
      table: _table,
      player: target,
      face: wide ? 144 : 96,
      struck: 0,
      note: Slap(
        size: size,
        // Whom it is about would read it off my screen.
        child: _table.sharing
            ? Note.folded(seat: seat, size: size)
            : Note(seat: seat, size: size, text: name, emoji: choice.emoji),
      ),
    );
  }

  // --- The questions ---------------------------------------------------------

  Widget _playing(Player? me, Size size) {
    final texts = AppLocalizations.of(context);
    final turn = _table.player(_view.turn);
    final low = size.height < 330;
    final (:title, :detail, :left) = _banner(me);
    Widget head = _head(
      title,
      // A phone on its side has hardly any room.
      low && !_guessing
          ? switch (_view.phase) {
              WhoAmIJudging(:final guess) => texts.gamesWhoRevealSays(guess),
              _ => left,
            }
          : [detail, ?left].join(' '),
      said: _said(me, title, detail),
    );
    if (size.height < 200 && turn != null && _memory.event == null) {
      head = Row(
        spacing: 16,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: WornNote(
              table: _table,
              view: _view,
              player: turn,
              size: 14,
              lines: 2,
            ),
          ),
          Expanded(child: head),
        ],
      );
    }
    if (turn == null) return BoardScroll(table: _table, child: head);

    final asking = me?.id == turn.id && _view.phase is WhoAmIQuestions;
    final guesses = me != null && _view.guesses(me.id);
    final notebook = me != null && (guesses || _memory.lines.isNotEmpty)
        ? Notebook(memory: _memory, asking: asking)
        : null;
    if (asking && _guessing) {
      return Desk(
        table: _table,
        player: turn,
        head: head,
        label: texts.gamesWhoGuessSearch,
        words: (
          name: texts.gamesWhoGuessWords,
          detail: texts.gamesWhoGuessWordsDetail,
        ),
        action: texts.gamesWhoGuessSay,
        remark: (draft) => draft.index == null
            ? texts.gamesWhoGuessWordsDetail
            : texts.gamesWhoGuessKnown,
        onSend: _guess,
        autofocus: true,
        aside: _memory.lines.any((line) => line.answer != null)
            ? notebook
            : null,
        onCancel: _return,
      );
    }

    final wide = size.width >= wideBoard;
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final actions = me == null ? null : _actions(me, turn);
    // Where not everything fits, what I have to press stays in reach.
    final below = !wide || size.height < 520 * scale;
    final event = _memory.event;
    final aside = [
      ?notebook,
      Roster(
        table: _table,
        view: _view,
        players: [
          for (final player in _table.game!.players)
            if (_view.standingOf(player.id) != null) player,
        ],
        hold: event is Tried ? event.player : null,
      ),
    ];
    final giveUp = guesses
        ? Center(
            child: TextButton(
              onPressed: _giveUp,
              child: Text(texts.gamesWhoGiveUp),
            ),
          )
        : null;
    final scene = Scene(
      table: _table,
      view: _view,
      turn: turn,
      memory: _memory,
      face: _face(size),
      wide: wide,
      actions: below ? null : actions,
    );
    final scroll = BoardScroll(
      table: _table,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: low ? 4 : 16,
        children: [
          head,
          if (size.width >= 900)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 36,
              children: [
                Expanded(child: scene),
                SizedBox(
                  width: 296,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: [...aside, ?giveUp],
                  ),
                ),
              ],
            )
          else ...[
            scene,
            const SizedBox(height: 4),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 28,
                children: [for (final one in aside) Expanded(child: one)],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 28,
                children: aside,
              ),
            ?giveUp,
          ],
        ],
      ),
    );
    return below && actions != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: scroll),
              ActionBar(child: actions),
            ],
          )
        : scroll;
  }

  Widget? _actions(Player me, Player turn) {
    final texts = AppLocalizations.of(context);
    final mine = turn.id == me.id;
    return switch (_view.phase) {
      WhoAmIQuestions() when mine => Center(
        heightFactor: 1,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            FilledButton(
              focusNode: _back,
              onPressed: () => setState(() => _guessing = true),
              child: Text(texts.gamesWhoGuessOpen),
            ),
            OutlinedButton(
              onPressed: () => _table.send(GameAction.pass(turn.id)),
              child: Text(texts.gamesWhoPass),
            ),
          ],
        ),
      ),
      WhoAmIQuestions(:final answers) => _keys(
        label: texts.gamesWhoAnswerYours,
        keys: {for (final one in Answer.values) one: texts.answer(one)},
        chosen: answers[me.id],
        onPicked: (answer) => _table.send(GameAction.answer(answer)),
      ),
      WhoAmIJudging(:final yourVote) when !mine => _keys(
        label: texts.gamesWhoJudgeTitle,
        keys: {
          Answer.yes: texts.gamesWhoJudgeYes,
          Answer.no: texts.gamesWhoJudgeNo,
        },
        chosen: switch (yourVote) {
          null => null,
          true => Answer.yes,
          false => Answer.no,
        },
        onPicked: (vote) =>
            _table.send(GameAction.agree(yes: vote == Answer.yes)),
      ),
      _ => null,
    };
  }

  Widget _keys({
    required String label,
    required Map<Answer, String> keys,
    required Answer? chosen,
    required ValueChanged<Answer> onPicked,
  }) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: keys.length * 186 - 10),
      child: AnswerKeys(
        label: label,
        keys: keys,
        chosen: chosen,
        onPicked: onPicked,
      ),
    ),
  );

  ({String title, String detail, String? left}) _banner(Player? me) {
    final texts = AppLocalizations.of(context);
    final name = _table.nameOf(_view.turn ?? '');
    final mine = me != null && _view.turn == me.id;
    switch (_view.phase) {
      case WhoAmIJudging():
        if (mine) {
          return (
            title: texts.gamesWhoJudgeMine,
            detail: texts.gamesWhoJudgeMineDetail,
            left: null,
          );
        }
        return (
          title: texts.gamesWhoJudgeTitle,
          detail: me == null
              ? texts.gamesWhoJudgeWatch
              : texts.gamesWhoJudgeDetail(name),
          left: null,
        );
      case WhoAmIQuestions(:final answers, :final last, :final left):
        final got =
            last != null && last.guess == null && last.player == _view.turn
            ? last.answer
            : null;
        final detail = mine
            ? _guessing
                  ? texts.gamesWhoGuessDetail
                  : switch (got) {
                      Answer.yes => texts.gamesWhoTurnYes,
                      Answer.unsure => texts.gamesWhoTurnUnsure,
                      _ => texts.gamesWhoTurnMineDetail,
                    }
            : me == null
            ? texts.gamesWhoTurnWatch
            : answers.containsKey(me.id)
            ? texts.gamesWhoTurnAnswered
            : texts.gamesWhoTurnListen;
        return (
          title: !mine
              ? texts.gamesWhoTurnOther(name)
              : _guessing
              ? texts.gamesWhoGuessTitle
              : texts.gamesWhoTurnMine,
          detail: detail,
          left: left == null ? null : texts.gamesWhoLeft(left),
        );
      case WhoAmIChoosing() || WhoAmIFinished():
        return (title: '', detail: '', left: null);
    }
  }

  /// For screen readers: how the last question or guess ended, then what comes
  /// now.
  String _said(Player? me, String title, String detail) {
    final event = _memory.news;
    final turn = _view.turn;
    if (event == null || turn == null) return title;
    final texts = AppLocalizations.of(context);
    return switch (event) {
      Asked(:final answer) when answer != Answer.no => _sentences([
        title,
        if (me?.id == turn) detail else texts.answer(answer),
        texts.gamesWhoQuestions(_view.askedBy(turn)),
      ]),
      _ => _sentences([texts.outcome(_table, _view, event), title]),
    };
  }

  static String _sentences(List<String> parts) => [
    for (final part in parts)
      part.endsWith('.') || part.endsWith('。') ? part : '$part.',
  ].join(' ');
}

/// How many have picked, and who.
class _Ready extends StatelessWidget {
  const _Ready({required this.table, required this.ready});

  final GameTable table;
  final List<String> ready;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final seated = [
      for (final player in table.game!.players)
        if (!player.gone) player,
    ];
    return Column(
      spacing: 8,
      children: [
        Text(
          texts.gamesWhoReadyCount(ready.length, seated.length),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: context.palette.text,
          ),
        ),
        Faces(
          table: table,
          players: seated,
          mark: (player) =>
              ready.contains(player.id) ? DoneMark(texts.gamesWhoReady) : null,
        ),
      ],
    );
  }
}

class _Sharing extends StatelessWidget {
  const _Sharing(this.text);

  final String text;

  static const _ink = Color(0xFF1E1E2E);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFF9E2AF),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        spacing: 10,
        children: [
          const WiselessIcon(WiselessIcons.monitorUp, size: 17, color: _ink),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.35, color: _ink),
            ),
          ),
        ],
      ),
    ),
  );
}
