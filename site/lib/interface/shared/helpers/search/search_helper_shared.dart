/// How the search box paints what its search found: the words looked for,
/// marked, and the part of the text around them. What is found, and in what
/// order, is decided by `core/` (`SearchPolicyRule`); here the text is only
/// compared as the index compares it ([SearchDataRule.folded]).
library;

import 'package:kitsune_site/core/core.dart';

/// A piece of text, marked when it is one of the terms searched.
typedef PieceSearchShared = ({String text, bool marked});

/// [text] in pieces, with the [terms] marked, comparing without accents or
/// case.
List<PieceSearchShared> markSearch(String text, List<String> terms) {
  final folded = SearchDataRule.folded(text);
  final ranges = <(int, int)>[];
  for (final t in terms) {
    var from = 0;
    int i;
    while (t.isNotEmpty && (i = folded.indexOf(t, from)) >= 0) {
      ranges.add((i, i + t.length));
      from = i + t.length;
    }
  }
  ranges.sort((a, b) => a.$1.compareTo(b.$1));
  final out = <PieceSearchShared>[];
  var at = 0;
  for (final (start, end) in ranges) {
    if (start < at) continue;
    if (start > at) out.add((text: text.substring(at, start), marked: false));
    out.add((text: text.substring(start, end), marked: true));
    at = end;
  }
  if (at < text.length) out.add((text: text.substring(at), marked: false));
  return out;
}

/// The part of [text] around the first term found.
String snippetSearch(String text, List<String> terms) {
  final folded = SearchDataRule.folded(text);
  var first = -1;
  for (final t in terms) {
    final i = folded.indexOf(t);
    if (i >= 0 && (first < 0 || i < first)) first = i;
  }
  if (first < 0) {
    return text.substring(0, text.length < 140 ? text.length : 140);
  }
  final start = first - 50 < 0 ? 0 : first - 50;
  final end = start + 160 > text.length ? text.length : start + 160;
  return '${start > 0 ? '…' : ''}${text.substring(start, end)}…';
}
