// Finding a character by any of its names, in any language, with a slip of
// the finger or two. The same rules as the web client's whoami/search.ts.

import 'dart:math';

import '../../../data/games.dart';

class Found {
  Found(this.index, this.character)
    : keys = {
        for (final name in [...character.name.all, ...character.aliases])
          fold(name),
      }.toList();

  /// The place in the preset, which is how the server knows it.
  final int index;
  final PresetCharacter character;

  /// Every name and alias as [fold] leaves it.
  final List<String> keys;
}

/// Letters with their accents, by the letter without.
const _plain = {
  'a': 'àáâãäåāăąǎạảấầẩẫậắằẳẵặ',
  'c': 'çćĉċč',
  'd': 'ďđð',
  'e': 'èéêëēĕėęěẹẻẽếềểễệ',
  'g': 'ĝğġģ',
  'h': 'ĥħ',
  'i': 'ìíîïĩīĭįıǐỉị',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľŀł',
  'n': 'ñńņňŉ',
  'o': 'òóôõöøōŏőơǒọỏốồổỗộớờởỡợ',
  'r': 'ŕŗř',
  's': 'śŝşšș',
  't': 'ţťŧț',
  'u': 'ùúûüũūŭůűųưǔụủứừửữự',
  'w': 'ŵ',
  'y': 'ýÿŷỳỵỷỹ',
  'z': 'źżž',
  'ae': 'æ',
  'oe': 'œ',
  'ss': 'ß',
  'е': 'ёѐ',
  'и': 'йѝ',
  'і': 'ї',
};
final _letters = {
  for (final MapEntry(key: plain, value: accented) in _plain.entries)
    for (final letter in accented.runes) letter: plain,
};

final _marks = RegExp(r'\p{M}+', unicode: true);
final _between = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Words without case, accents and punctuation; both Japanese syllabaries
/// become one.
String fold(String text) {
  final folded = StringBuffer();
  for (var rune in text.toLowerCase().runes) {
    // Full-width Latin letters and figures of a Japanese keyboard.
    if (rune >= 0xFF01 && rune <= 0xFF5E) rune -= 0xFEE0;
    if (rune >= 0x30A1 && rune <= 0x30F6) rune -= 0x60;
    folded.write(_letters[rune] ?? String.fromCharCode(rune));
  }
  return folded
      .toString()
      .replaceAll(_marks, '')
      .replaceAll(_between, ' ')
      .trim()
      .toLowerCase();
}

String _solid(String key) => key.replaceAll(' ', '');

/// The fewest typos between [query] and some beginning of [key].
int _typos(String query, String key) {
  var row = [for (var i = 0; i <= min(key.length, query.length + 2); i++) i];
  for (var q = 0; q < query.length; q++) {
    final next = [row[0] + 1];
    for (var i = 1; i < row.length; i++) {
      next.add(
        min(
          min(row[i], next[i - 1]) + 1,
          row[i - 1] + (query[q] == key[i - 1] ? 0 : 1),
        ),
      );
    }
    row = next;
  }
  return row.reduce(min);
}

int? _closeness(String query, String key) {
  final (q, k) = (_solid(query), _solid(key));
  if (k == q) return 0;
  if (k.startsWith(q)) return 1;
  final words = key.split(' ');
  if (query.split(' ').every((part) => words.any((w) => w.startsWith(part)))) {
    return 2;
  }
  return k.contains(q) ? 3 : null;
}

/// Those that go by [query], the closest first. Typos count only when nothing
/// else fits.
List<Found> find(List<Found> all, String query) {
  final folded = fold(query);
  if (folded.isEmpty) return all;
  List<Found> ranked(int? Function(String key) rank) {
    final by = <int, List<Found>>{};
    for (final one in all) {
      final ranks = one.keys.map(rank).nonNulls;
      if (ranks.isNotEmpty) (by[ranks.reduce(min)] ??= []).add(one);
    }
    return [for (final rank in by.keys.toList()..sort()) ...by[rank]!];
  }

  final close = ranked((key) => _closeness(folded, key));
  final q = _solid(folded);
  final forgiven = q.length > 5
      ? 2
      : q.length > 3
      ? 1
      : 0;
  if (close.isNotEmpty || forgiven == 0) return close;
  return ranked((key) {
    final off = [
      _solid(key),
      ...key.split(' '),
    ].map((part) => _typos(q, part)).reduce(min);
    return off <= forgiven ? off : null;
  });
}

/// The one that goes by exactly this name, as the server compares them.
Found? named(List<Found> all, String text) {
  final name = _solid(fold(text));
  if (name.isEmpty) return null;
  return all.where((one) => one.keys.any((k) => _solid(k) == name)).firstOrNull;
}

/// Three to choose from, others than the [last] three when there are enough.
List<Found> surprise(List<Found> all, [List<Found> last = const []]) {
  final fresh = [
    for (final one in all)
      if (!last.contains(one)) one,
  ];
  return ((fresh.length < 3 ? [...all] : fresh)..shuffle()).take(3).toList();
}
