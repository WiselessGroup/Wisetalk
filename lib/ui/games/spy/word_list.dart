import 'package:flutter/material.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../look.dart';
import '../words.dart';
import 'desk.dart';
import 'paper.dart';

/// All the words of the theme, to cross off for myself.
class WordList extends StatefulWidget {
  const WordList({super.key, required this.table, required this.words});

  final GameTable table;
  final List<Character> words;

  @override
  State<WordList> createState() => _WordListState();
}

class _WordListState extends State<WordList> {
  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final crossed = deskOf(widget.table).crossed;
    return Sheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          SheetTitle(texts.gamesSpyWordsTitle, texts.gamesSpyWordsHint),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 156).floor().clamp(2, 6);
              final rows = [
                for (var at = 0; at < widget.words.length; at += columns)
                  widget.words.indexed.skip(at).take(columns).toList(),
              ];
              return Column(
                children: [
                  for (final row in rows)
                    Row(
                      children: [
                        for (var i = 0; i < columns; i++)
                          Expanded(
                            child: i < row.length
                                ? _word(texts, crossed, row[i].$1, row[i].$2)
                                : const SizedBox(),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _word(
    AppLocalizations texts,
    Set<int> crossed,
    int index,
    Character word,
  ) {
    final off = crossed.contains(index);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: off,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(5),
            hoverColor: const Color(0x122B2A45),
            focusColor: const Color(0x292B2A45),
            onTap: () => setState(
              () => off ? crossed.remove(index) : crossed.add(index),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  spacing: 8,
                  children: [
                    if (word.emoji case final emoji?)
                      ExcludeSemantics(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        texts.say(word.name),
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.2,
                          color: off ? GameLook.ink2 : GameLook.ink,
                          decoration: off ? TextDecoration.lineThrough : null,
                          decorationColor: stampRed,
                          decorationThickness: 2.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
