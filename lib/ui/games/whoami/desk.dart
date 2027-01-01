// Somebody's picture, a note being written for it, and the characters to
// write: for who picks, and for who guesses.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/app_window.dart';
import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../board.dart';
import '../keys.dart';
import '../look.dart';
import '../words.dart';
import 'fitted.dart';
import 'note.dart';
import 'search.dart';

/// What stands on the note before it is stuck on, or said aloud. [index] is
/// its place in the preset, `null` for my own words.
typedef Draft = ({int? index, GameText name, String? emoji});

/// What the table keeps free around its things, as [BoardScroll] has it.
EdgeInsets boardPadding(double width) {
  final side = width < 480 ? 16.0 : 24.0;
  return EdgeInsets.fromLTRB(side, 12, side, 24);
}

class Desk extends StatefulWidget {
  const Desk({
    super.key,
    required this.table,
    required this.player,
    required this.head,
    required this.label,
    required this.action,
    required this.onSend,
    this.ideas = false,
    this.words,
    this.remark,
    this.autofocus = false,
    this.aside,
    this.foot,
    this.onCancel,
  });

  final GameTable table;

  /// Whose note it is.
  final Player player;

  /// Over all of it: what happens now.
  final Widget head;

  /// Of the search field.
  final String label;

  /// The button that sends the note off.
  final String action;
  final ValueChanged<Draft> onSend;

  /// Offer three at random.
  final bool ideas;

  /// How my own words are offered; left out where they are not taken.
  final ({String Function(String text) name, String detail})? words;

  /// A line about the note as it is now.
  final String Function(Draft draft)? remark;

  /// Opened by a press: on to typing.
  final bool autofocus;

  /// What helps to choose.
  final Widget? aside;
  final Widget? foot;

  /// Leave it for now.
  final VoidCallback? onCancel;

  @override
  State<Desk> createState() => _DeskState();
}

class _DeskState extends State<Desk> {
  final _query = TextEditingController();
  final _keys = FocusNode();
  final _scroll = ScrollController();

  // The keyboard of a phone or a tablet changes the layout under them.
  final _field = GlobalKey();
  final _activeRow = GlobalKey();

  /// Over the search field, where everything scrolls as one.
  final _above = GlobalKey();

  List<Found>? _all;
  bool _failed = false;

  /// In the order of the person's language, near enough.
  List<Found> _sorted = const [];
  List<Found> _drawn = const [];

  /// What fits the search, and whether nothing goes by exactly that. Found
  /// anew when the text or the list changes, not with every build.
  List<Found> _found = const [];
  bool _unknown = false;
  int _round = 0;
  Draft? _draft;

  /// The row the keyboard is on; -1 for none.
  int _active = -1;

  String get _text => _query.text.trim();

  @override
  void initState() {
    super.initState();
    _keys.addListener(_toList);
    unawaited(_load());
  }

  @override
  void dispose() {
    _query.dispose();
    _keys.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final characters = await widget.table.characters();
      if (!mounted) return;
      final texts = AppLocalizations.of(context);
      setState(() {
        final all = _all = [
          for (final (index, one) in characters.indexed) Found(index, one),
        ];
        final by = {
          for (final one in all) one: fold(texts.say(one.character.name)),
        };
        _sorted = [...all]..sort((a, b) => by[a]!.compareTo(by[b]!));
        _drawn = surprise(all);
        _search();
      });
    } on Exception {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// On a phone, who types has to see what is found.
  void _toList() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final above = _above.currentContext;
    if (above == null || !_keys.hasFocus) return;
    unawaited(
      Scrollable.ensureVisible(
        above,
        duration: motion(context, const Duration(milliseconds: 250)),
        curve: Curves.easeOutCubic,
      ),
    );
  });

  void _write(Draft draft) {
    setState(() {
      _draft = draft;
      _active = -1;
    });
    // A phone's list is longer than the screen, and the note is above it.
    if (!isDesktop) _keys.unfocus();
    if (_scroll.hasClients) {
      unawaited(
        _scroll.animateTo(
          0,
          duration: holdsStill(context)
              ? const Duration(milliseconds: 1)
              : const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _take(Found one) => _write((
    index: one.index,
    name: one.character.name,
    emoji: one.character.emoji,
  ));

  void _send() {
    if (_draft case final draft?) widget.onSend(draft);
  }

  void _search() {
    final all = _all ?? const [];
    final text = _text;
    _found = text.isEmpty ? _sorted : find(all, text);
    _unknown = text.isNotEmpty && named(all, text) == null;
  }

  /// My own words, when nothing goes by them.
  String? get _own => widget.words != null && _unknown ? _text : null;

  void _enter() {
    final own = _own;
    if (_active >= 0 && _active < _found.length) {
      _take(_found[_active]);
    } else if (_active >= 0 && own != null) {
      _write((index: null, name: GameText(own), emoji: null));
    } else if (_draft != null) {
      _send();
    } else {
      _keys.unfocus();
    }
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || _query.value.isComposingRangeValid) {
      return KeyEventResult.ignored;
    }
    final count = _found.length + (_own == null ? 0 : 1);
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown when _active < count - 1:
        _move(_active + 1);
      case LogicalKeyboardKey.arrowUp when _active > 0:
        _move(_active - 1);
      case LogicalKeyboardKey.escape when _query.text.isNotEmpty:
        setState(() {
          _query.clear();
          _search();
          _active = -1;
        });
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _move(int to) {
    setState(() => _active = to);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _activeRow.currentContext;
      if (row == null) return;
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        unawaited(Scrollable.ensureVisible(row, alignmentPolicy: policy));
      }
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final Size(:width, :height) = constraints.biggest;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final padding = boardPadding(width);
      return width >= wideBoard && height >= 470 * scale
          ? _spread(context, width, padding)
          : _stacked(context, padding, low: height < 330);
    },
  );

  /// The picture beside the list, which scrolls by itself.
  Widget _spread(BuildContext context, double width, EdgeInsets padding) {
    final aside = width >= 960 ? widget.aside : null;
    return Padding(
      padding: padding.copyWith(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          widget.head,
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: aside == null ? 832 : 1152,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 32,
                  children: [
                    SizedBox(
                      width: 232,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          spacing: 16,
                          children: [
                            _picture(context, face: 116, size: 21, height: 196),
                            if (_remark() case final remark?)
                              Text(
                                remark,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.35,
                                  color: context.palette.muted,
                                ),
                              ),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [_sendButton(), ?_cancelButton()],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          _searchField(context),
                          if (_showsIdeas) _ideas(context),
                          Expanded(
                            child: Material(
                              color: GameLook.of(context).woodLight,
                              borderRadius: BorderRadius.circular(14),
                              clipBehavior: Clip.antiAlias,
                              child: CustomScrollView(
                                primary: false,
                                slivers: [_list(context)],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (aside != null)
                      SizedBox(
                        width: 280,
                        child: SingleChildScrollView(
                          primary: false,
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          child: aside,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          ?widget.foot,
        ],
      ),
    );
  }

  /// One thing under the other, all of it scrolling as one, the search field
  /// staying at the top and the button at the bottom.
  Widget _stacked(
    BuildContext context,
    EdgeInsets padding, {
    required bool low,
  }) {
    final sides = EdgeInsets.symmetric(horizontal: padding.left);
    Widget part(Widget child, {double top = 14}) => SliverPadding(
      padding: sides.copyWith(top: top),
      sliver: SliverToBoxAdapter(child: child),
    );
    final draft = _draft;
    final about =
        _remark() ?? (draft?.index == null ? null : _hintOf(draft!.index!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              part(widget.head, top: padding.top),
              // Where there is no room, an empty note waits out of sight.
              if (!low || draft != null)
                part(
                  Row(
                    spacing: 16,
                    children: [
                      SizedBox(
                        width: 160,
                        child: low
                            ? _picture(context, face: 50, size: 13, height: 84)
                            : _picture(
                                context,
                                face: 76,
                                size: 17,
                                height: 128,
                              ),
                      ),
                      Expanded(
                        child: draft == null
                            ? const SizedBox.shrink()
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 3,
                                children: [
                                  FittedText(
                                    AppLocalizations.of(context)
                                        .say(draft.name),
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      fontSize: 17,
                                      height: 1.25,
                                      fontWeight: FontWeight.w600,
                                      color: context.palette.text,
                                    ),
                                  ),
                                  if (about != null)
                                    Text(
                                      about,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.35,
                                        color: context.palette.muted,
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                  top: 8,
                ),
              if (widget.aside case final aside?) part(aside, top: 18),
              SliverToBoxAdapter(child: SizedBox(key: _above, height: 8)),
              SliverPersistentHeader(
                pinned: true,
                delegate: _Pinned(
                  height: MediaQuery.textScalerOf(context).scale(24) + 38,
                  color: GameLook.of(context).wood,
                  child: Padding(
                    padding: sides.copyWith(top: 8, bottom: 6),
                    child: _searchField(context),
                  ),
                ),
              ),
              if (_showsIdeas) part(_ideas(context), top: 10),
              SliverPadding(
                padding: sides.copyWith(top: 8),
                sliver: DecoratedSliver(
                  decoration: BoxDecoration(
                    color: GameLook.of(context).woodLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  sliver: _list(context),
                ),
              ),
              if (widget.foot case final foot?) part(foot, top: 24),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],
          ),
        ),
        if (draft != null || widget.onCancel != null)
          ActionBar(
            child: Row(
              spacing: 10,
              children: [
                ?_cancelButton(),
                Expanded(child: _sendButton()),
              ],
            ),
          ),
      ],
    );
  }

  String? _remark() => switch ((_draft, widget.remark)) {
    (final draft?, final remark?) => remark(draft),
    _ => null,
  };

  String? _hintOf(int index) => switch (_all?[index].character.hint) {
    null => null,
    final hint => AppLocalizations.of(context).say(hint),
  };

  Widget _sendButton() => FilledButton(
    onPressed: _draft == null ? null : _send,
    child: Text(widget.action, textAlign: TextAlign.center),
  );

  Widget? _cancelButton() => switch (widget.onCancel) {
    null => null,
    final cancel => OutlinedButton(
      onPressed: cancel,
      child: Text(AppLocalizations.of(context).cancel),
    ),
  };

  Widget _picture(
    BuildContext context, {
    required double face,
    required double size,
    required double height,
  }) {
    final seat = widget.table.game!.players.indexWhere(
      (p) => p.id == widget.player.id,
    );
    final draft = _draft;
    // The longest name takes four lines: the picture stays where it is
    // meanwhile.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        // The note is held aside and up.
        child: Padding(
          padding: EdgeInsets.only(top: size * 1.2, right: size),
          child: Portrait(
            table: widget.table,
            player: widget.player,
            face: face,
            note: Transform.translate(
              offset: Offset(size, size * -0.7),
              child: Transform.rotate(
                angle: 0.087,
                child: draft == null
                    ? BlankNote(seat: seat, size: size)
                    : WritingNote(
                        key: ValueKey(draft),
                        seat: seat,
                        size: size,
                        text: AppLocalizations.of(context).say(draft.name),
                        emoji: draft.emoji,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final palette = context.palette;
    final look = GameLook.of(context);
    final texts = AppLocalizations.of(context);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
    return Stack(
      key: _field,
      children: [
        Semantics(
          liveRegion: true,
          label: _text.isEmpty
              ? ''
              : texts.gamesWhoPickFound(_found.length + (_own == null ? 0 : 1)),
          child: const SizedBox.square(dimension: 1),
        ),
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _key,
          child: TextField(
            controller: _query,
            focusNode: _keys,
            autofocus: widget.autofocus,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              LengthLimitingTextInputFormatter(ownWordsMaxChars),
            ],
            onChanged: (_) {
              _toList();
              setState(() {
                _search();
                _active = _text.isEmpty || (_found.isEmpty && _own == null)
                    ? -1
                    : 0;
              });
            },
            onEditingComplete: _enter,
            decoration: InputDecoration(
              hintText: widget.label,
              hintStyle: TextStyle(color: palette.muted),
              prefixIcon: WiselessIcon(
                WiselessIcons.search,
                size: 20,
                color: palette.muted,
              ),
              fillColor: look.woodLight,
              enabledBorder: border(look.woodDark, 1),
              focusedBorder: border(palette.accent, 2),
            ),
          ),
        ),
      ],
    );
  }

  bool get _showsIdeas => widget.ideas && _text.isEmpty && _drawn.isNotEmpty;

  Widget _ideas(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final again = TextButton.icon(
      onPressed: () => setState(() {
        _drawn = surprise(_all!, _drawn);
        _round++;
      }),
      icon: const WiselessIcon(WiselessIcons.shuffle, size: 18),
      label: Text(texts.gamesWhoPickSurprise),
    );
    final notes = Row(
      spacing: 10,
      children: [
        for (final (index, one) in _drawn.indexed)
          Expanded(
            key: ValueKey((_round, index)),
            child: Enter.deal(
              index: index,
              child: Center(
                child: Pressable(
                  chosen: _draft?.index == one.index,
                  onPressed: () => _take(one),
                  child: Opacity(
                    opacity: _draft?.index == one.index ? 0.45 : 1,
                    child: Note(
                      seat: index + _round,
                      size: 14.5,
                      text: texts.say(one.character.name),
                      emoji: one.character.emoji,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return Semantics(
      label: texts.gamesWhoPickIdeas,
      explicitChildNodes: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 440
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 6,
                  children: [notes, again],
                )
              : Row(
                  spacing: 10,
                  children: [
                    Expanded(child: notes),
                    again,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    Widget alone(Widget child) => SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
    final quiet = TextStyle(fontSize: 14, color: palette.muted);
    if (_failed) {
      return alone(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(texts.gamesWhoPickLoadFailed, style: quiet),
            ),
            OutlinedButton(onPressed: _load, child: Text(texts.tryAgain)),
          ],
        ),
      );
    }
    final all = _all;
    if (all == null) return alone(Text(texts.chatLoading, style: quiet));
    final (found, own) = (_found, _own);
    final count = found.length + (own == null ? 0 : 1);
    if (count == 0) return alone(Text(texts.gamesWhoPickNone, style: quiet));
    final pictured = all.any((one) => one.character.emoji != null);
    final scaler = MediaQuery.textScalerOf(context);
    return SliverPadding(
      padding: const EdgeInsets.all(5),
      sliver: SliverFixedExtentList.builder(
        itemExtent: scaler.scale(18) * 1.25 + scaler.scale(13) * 1.25 + 14,
        itemCount: count,
        itemBuilder: (context, index) {
          final active = index == _active;
          final key = active ? _activeRow : null;
          if (index == found.length) {
            return _Row(
              key: key,
              icon: WiselessIcon(
                WiselessIcons.pencilLine,
                size: 18,
                color: active ? palette.onAccent : palette.text,
              ),
              name: widget.words!.name(own!),
              hint: widget.words!.detail,
              active: active,
              taken: _draft != null && _draft!.index == null,
              onTap: () =>
                  _write((index: null, name: GameText(own), emoji: null)),
            );
          }
          final one = found[index];
          final Found(character: PresetCharacter(:name, :hint, :emoji)) = one;
          return _Row(
            key: key,
            icon: pictured
                ? Text(emoji ?? '', style: const TextStyle(fontSize: 18))
                : null,
            name: texts.say(name),
            hint: hint == null ? null : texts.say(hint),
            active: active,
            taken: _draft?.index == one.index,
            onTap: () => _take(one),
          );
        },
      ),
    );
  }
}

/// A character of the list. The search field has the keyboard, the rows only
/// follow it.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.name,
    required this.active,
    required this.taken,
    required this.onTap,
    this.icon,
    this.hint,
  });

  final Widget? icon;
  final String name;
  final String? hint;
  final bool active;

  /// It is on the note.
  final bool taken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hint = this.hint;
    return Semantics(
      button: true,
      selected: taken,
      child: Material(
        color: active
            ? palette.accent
            : taken
            ? palette.fill
            : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              spacing: 10,
              children: [
                if (icon case final icon?)
                  ExcludeSemantics(
                    child: MediaQuery.withNoTextScaling(
                      child: SizedBox(width: 24, child: Center(child: icon)),
                    ),
                  ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: hint == null ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          color: active ? palette.onAccent : palette.text,
                        ),
                      ),
                      if (hint != null)
                        Text(
                          hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.25,
                            color: active ? palette.onAccent : palette.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pinned extends SliverPersistentHeaderDelegate {
  const _Pinned({
    required this.height,
    required this.color,
    required this.child,
  });

  final double height;
  final Color color;
  final Widget child;

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      // The table's own wood shows until the list goes under it.
      ColoredBox(color: overlaps ? color : Colors.transparent, child: child);

  @override
  bool shouldRebuild(_Pinned old) => true;
}

/// What I can do now, always in reach under everything that scrolls.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.separator)),
      ),
      child: Padding(
        padding: boardPadding(constraints.maxWidth).copyWith(top: 8, bottom: 6),
        child: child,
      ),
    ),
  );
}
