/// How the search box paints what its search found: the words looked for,
/// marked, and the part of the text around them. What is found, and in what
/// order, is decided by `core/` (`SearchPolicyRule`); here the text is only
/// compared in the form the index gives with each text (`folded`).
library;

/// A piece of text, marked when it is one of the terms searched.
typedef PieceSearchShared = ({String text, bool marked});

/// The text of [found] in pieces, with the [terms] marked, comparing without
/// accents or case.
List<PieceSearchShared> markSearch(
  ({String text, String folded}) found,
  List<String> terms,
) {
  final (:text, :folded) = found;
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

/// The part of [found] around the first term found.
({String text, String folded}) snippetSearch(
  ({String text, String folded}) found,
  List<String> terms,
) {
  final (:text, :folded) = found;
  var first = -1;
  for (final t in terms) {
    final i = folded.indexOf(t);
    if (i >= 0 && (first < 0 || i < first)) first = i;
  }
  if (first < 0) {
    final end = text.length < 140 ? text.length : 140;
    return (text: text.substring(0, end), folded: folded.substring(0, end));
  }
  final start = first - 50 < 0 ? 0 : first - 50;
  final end = start + 160 > text.length ? text.length : start + 160;
  String cut(String of) =>
      '${start > 0 ? '…' : ''}${of.substring(start, end)}…';
  return (text: cut(text), folded: cut(folded));
}
