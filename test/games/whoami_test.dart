import 'package:flutter_test/flutter_test.dart' hide find;
import 'package:wisetalk/data/games.dart';
import 'package:wisetalk/ui/games/whoami/memory.dart';
import 'package:wisetalk/ui/games/whoami/search.dart';

List<Found> _people(List<(Object, List<String>)> people) => [
  for (final (index, (name, aliases)) in people.indexed)
    Found(
      index,
      PresetCharacter(name: GameText.fromJson(name), aliases: aliases),
    ),
];

final _all = _people([
  (
    {'en': 'Sherlock Holmes', 'ru': 'Шерлок Холмс'},
    ['Detective of Baker Street'],
  ),
  ({'en': 'Baba Yaga', 'ru': 'Баба-Яга'}, []),
  ({'en': 'Pippi Longstocking', 'de': 'Pippi Langstrumpf'}, []),
  ({'en': 'Pokémon Trainer', 'ja': 'ポケモントレーナー'}, []),
  ('Holmgang', []),
]);

List<int> _names(String query) => [
  for (final one in find(_all, query)) one.index,
];

typedef _Row = ({int questions, int? place, bool gaveUp});
const _Row _none = (questions: 0, place: null, gaveUp: false);

WhoAmIView _view(WhoAmIPhase phase, [_Row me = _none, _Row mira = _none]) =>
    WhoAmIView(
      characters: const {},
      standings: [
        for (final (player, row) in [('me', me), ('mira', mira)])
          Standing(
            player: player,
            questions: row.questions,
            place: row.place,
            gaveUp: row.gaveUp,
          ),
      ],
      phase: phase,
    );

WhoAmIQuestions _asking(String turn, [LastAnswer? last, int? left]) =>
    WhoAmIQuestions(turn: turn, answers: const {}, last: last, left: left);

LastAnswer _said(Answer answer, [String? guess]) =>
    LastAnswer(player: 'me', answer: answer, guess: guess);

_Row _asked(int questions, {int? place, bool gaveUp = false}) =>
    (questions: questions, place: place, gaveUp: gaveUp);

void main() {
  group('finding a character', () {
    test('folds case, accents, punctuation and syllabaries', () {
      expect(fold('  Pokémon—Ёлка!  '), 'pokemon елка');
      expect(fold('Groß Ærø'), 'gross aero');
      expect(fold('Pokémon'), 'pokemon', reason: 'an accent by itself');
      expect(fold('ポケモン'), fold('ぽけもん'));
      expect(fold('Ｙｏｄａ'), 'yoda');
    });

    test('knows every language and alias, the closest first', () {
      expect(_names('шерлок'), [0]);
      expect(_names('langst'), [2]);
      expect(_names('ぽけもん'), [3]);
      expect(_names('baker det'), [0]);
      expect(_names('holm'), [4, 0]);
      expect(_names('бабаяга'), [1]);
    });

    test('forgives a typo only when nothing else fits, never in a short '
        'word', () {
      expect(_names('shrelock'), [0]);
      expect(_names('longstoking'), [2]);
      expect(_names('пипи лонг'), isEmpty);
      expect(_names('bxb'), isEmpty);
      expect(_names('quidditch'), isEmpty);
    });

    test(
      'gives everybody for nothing',
      () => expect(_names(' '), hasLength(5)),
    );

    test('tells a name the server knows from words of my own', () {
      expect(named(_all, 'баба яга')?.index, 1);
      expect(named(_all, 'HOLMGANG!')?.index, 4);
      expect(named(_all, 'Holm'), isNull);
      expect(named(_all, '…'), isNull);
    });

    test('draws three others when there are enough', () {
      final six = _people([
        for (final name in ['a', 'b', 'c', 'd', 'e', 'f']) (name, []),
      ]);
      final first = surprise(six);
      expect({...first, ...surprise(six, first)}, hasLength(6));
      expect(surprise(six.take(2).toList(), first), hasLength(2));
    });
  });

  group('what happened between two views', () {
    final mine = _view(_asking('me'), _asked(1));

    test('an answer, when the count of questions went up', () {
      final after = _view(_asking('mira', _said(Answer.no)), _asked(2));
      expect(
        happened(mine, after),
        isA<Asked>()
            .having((e) => e.player, 'player', 'me')
            .having((e) => e.answer, 'answer', Answer.no),
      );
      expect(happened(after, after), isNull);
    });

    test('a guess, judged or not', () {
      expect(
        happened(
          mine,
          _view(_asking('mira', _said(Answer.no, 'Yoda')), _asked(1)),
        ),
        isA<Tried>()
            .having((e) => e.right, 'right', false)
            .having((e) => e.words, 'words', 'Yoda'),
      );
      expect(
        happened(
          _view(
            const WhoAmIJudging(turn: 'me', guess: 'the green one', voted: []),
          ),
          _view(const WhoAmIFinished(), _asked(0, place: 2)),
        ),
        isA<Tried>()
            .having((e) => e.right, 'right', true)
            .having((e) => e.words, 'words', 'the green one'),
      );
    });

    test('the same wrong guess twice, by the questions left', () {
      final once = _view(_asking('me', _said(Answer.no, 'Yoda'), 2));
      final twice = _view(_asking('me', _said(Answer.no, 'Yoda'), 1));
      final still = _view(_asking('me', _said(Answer.no, 'Yoda'), 2));
      expect(happened(once, twice), isA<Tried>());
      expect(happened(once, still), isNull);
    });

    test('somebody giving up', () {
      final after = _view(_asking('me'), _asked(1), _asked(0, gaveUp: true));
      expect(
        happened(mine, after),
        isA<Quit>().having((e) => e.player, 'player', 'mira'),
      );
    });

    test('nothing, when the turn just went on', () {
      expect(happened(mine, _view(_asking('mira'), _asked(1))), isNull);
    });
  });

  test('the drums roll for whoever has just guessed, and for all at the '
      'end', () {
    final guess = _view(
      _asking('mira', _said(Answer.yes, 'Yoda')),
      _asked(1, place: 1),
    );
    expect(guess.justTurnedOver('me'), isTrue);
    expect(guess.justTurnedOver('mira'), isFalse);
    expect(
      _view(_asking('mira', _said(Answer.no))).justTurnedOver('me'),
      isFalse,
    );
    expect(_view(const WhoAmIFinished()).justTurnedOver('mira'), isTrue);
  });

  group('the memory of a round', () {
    test('keeps each answer with what I wrote, and the streak', () {
      final memory = Memory()..take(_view(_asking('me')), 'me');
      memory.open!.words = 'Am I alive?';
      memory.take(_view(_asking('me', _said(Answer.yes)), _asked(1)), 'me');
      expect(memory.streak, 1);
      memory.take(_view(_asking('me', _said(Answer.unsure)), _asked(2)), 'me');
      expect(memory.streak, 2);
      memory.take(_view(_asking('mira', _said(Answer.no)), _asked(3)), 'me');
      expect(memory.streak, 0);
      expect(
        [for (final line in memory.lines) (line.words, line.answer)],
        [('Am I alive?', Answer.yes), ('', Answer.unsure), ('', Answer.no)],
      );
    });

    test('writes a wrong guess apart from the question I was putting down', () {
      final memory = Memory()..take(_view(_asking('me', null, 3)), 'me');
      memory.open!.words = 'Am I real?';
      memory.take(_view(_asking('me', _said(Answer.no, 'Yoda'), 2)), 'me');
      expect(memory.lines[0].words, 'Am I real?');
      expect(memory.lines[1].guess, 'Yoda');
      expect(memory.lines[1].answer, Answer.no);
    });

    test('keeps the news until the game goes on', () {
      final memory = Memory()..take(_view(_asking('me')), 'me');
      WhoAmIView after() => _view(_asking('mira', _said(Answer.no)), _asked(1));
      memory
        ..take(after(), 'me')
        ..shown()
        ..take(after(), 'me');
      expect(memory.event, isNull);
      expect(memory.news, isA<Asked>());
      memory.take(
        _view(
          const WhoAmIJudging(turn: 'mira', guess: 'Yoda', voted: []),
          _asked(1),
        ),
        'me',
      );
      expect(memory.news, isNull);
    });

    test('notes nothing of the answers to others, nor for who watches', () {
      for (final me in ['mira', null]) {
        final memory = Memory()
          ..take(_view(_asking('me')), me)
          ..take(_view(_asking('mira', _said(Answer.no)), _asked(1)), me);
        expect(memory.lines.where((line) => line.answer != null), isEmpty);
        expect(memory.event?.player, 'me');
      }
    });
  });
}
