// Video grid: every tile the same size, as large as the stage allows. The
// same rule as the web client's lib/layout.ts. A stage too small for them all
// has pages.

import 'dart:math';

/// Tries every column count and keeps the one with the largest tiles that
/// still fit [width]×[height], tiles [ratio] wide per unit of height and
/// [gap] pixels apart. The tile width comes back rounded down.
({int columns, double tileWidth}) bestGrid(
  int count,
  double width,
  double height, {
  double gap = 8,
  double ratio = 16 / 9,
}) {
  var best = (columns: 1, tileWidth: 0.0);
  if (count < 1 || width <= 0 || height <= 0) return best;
  for (var columns = 1; columns <= count; columns++) {
    final rows = (count / columns).ceil();
    final byWidth = (width - gap * (columns - 1)) / columns;
    final byHeight = (height - gap * (rows - 1)) / rows * ratio;
    final tile = (byWidth < byHeight ? byWidth : byHeight).floorToDouble();
    if (tile > best.tileWidth) best = (columns: columns, tileWidth: tile);
  }
  return best;
}

/// How many tiles no narrower than [least] the stage holds, one at the very
/// least.
int tilesThatFit(
  double width,
  double height, {
  required double least,
  double gap = 8,
  double ratio = 16 / 9,
}) {
  final columns = (width + gap) ~/ (least + gap);
  final rows = (height + gap) ~/ (least / ratio + gap);
  return max(1, columns) * max(1, rows);
}

/// Who is where on a stage of several pages. Everybody keeps their place,
/// except that whoever is wanted in sight trades places with the one on the
/// first page who has been quiet there for the longest.
class StageOrder {
  final List<String> _places = [];
  final Map<String, int> _heard = {};
  int _now = 0;

  /// The same [ids] by their places, the [wanted] among the [first].
  List<String> arrange(List<String> ids, Set<String> wanted, int first) {
    final here = ids.toSet();
    _places.removeWhere((id) => !here.contains(id));
    _heard.removeWhere((id, _) => !here.contains(id));
    final known = _places.toSet();
    _places.addAll(ids.where((id) => !known.contains(id)));
    _hear(wanted);
    for (final id in wanted) {
      final from = _places.indexOf(id);
      if (from < first) continue;
      int? to;
      for (var i = 0; i < first; i++) {
        if (wanted.contains(_places[i])) continue;
        if (to == null || _since(_places[i]) <= _since(_places[to])) to = i;
      }
      if (to == null) break;
      _places[from] = _places[to];
      _places[to] = id;
    }
    return [..._places];
  }

  /// Notes who [speaks] now; whether that changes who is among the [first].
  bool hear(Set<String> speaks, int first) {
    _hear(speaks);
    return _places.skip(first).any(speaks.contains);
  }

  void _hear(Set<String> ids) {
    _now++;
    for (final id in ids) {
      _heard[id] = _now;
    }
  }

  int _since(String id) => _heard[id] ?? 0;
}
