import 'package:kitsune_site/core/rules/data/data_rules.dart';

/// How the site searches its index, pure (R41): what a search looks for,
/// what it can find while a version is being read, and in what order. Only
/// the service use calls it (R42).
abstract final class SearchPolicyRule {
  /// The most entries a search answers with.
  static const maxResults = 12;

  /// **The words [query] looks for**, folded. Words of one or two letters
  /// ("de", "la") match everywhere: they only count when there is nothing
  /// else to look for. A rule's id (`r4`) always counts.
  static List<String> termsOf(String query) {
    final all = SearchDataRule.folded(query).split(RegExp(r'\s+'))
      ..removeWhere((t) => t.isEmpty);
    final long = all.where((t) => t.length > 2 || RegExp(r'^r\d').hasMatch(t));
    return long.isNotEmpty ? long.toList() : all;
  }

  /// **Whether the reader can find an entry of [version] while reading
  /// [spec]**: those of that version and those that are not versioned.
  static bool searchable(String? version, String? spec) =>
      version == null || spec == null || version == spec;

  /// **The best entries of [index] for [query]**, while reading [spec]. An
  /// entry has every word, in its section's title (worth most), its page's
  /// title or its text; a rule's id goes straight to the rule. Equal scores
  /// keep the order of the index.
  static FoundSearchDataRule find(
    List<SearchDataRule> index,
    String query, {
    String? spec,
  }) {
    final terms = termsOf(query);
    if (terms.isEmpty) return FoundSearchDataRule.none;
    final id = RegExp(r'^r\d+$').hasMatch(terms.first) ? terms.first : null;
    final found = <(int, SearchDataRule, int)>[];
    for (final (i, e) in index.indexed) {
      if (!searchable(e.version, spec)) continue;
      final score = _scoreOf(e, terms);
      if (score == null) continue;
      final boost = id != null && e.foldedSection.startsWith('$id ') ? 50 : 0;
      found.add((i, e, score + boost));
    }
    found.sort((a, b) {
      final c = b.$3.compareTo(a.$3);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return FoundSearchDataRule.fromParts(
      entries: [for (final (_, e, _) in found.take(maxResults)) e],
      terms: terms,
    );
  }

  /// What [e] is worth for [terms], or `null` if one of them is not in it.
  static int? _scoreOf(SearchDataRule e, List<String> terms) {
    var score = 0;
    for (final t in terms) {
      var s = 0;
      if (e.foldedSection.contains(t)) s += 6;
      if (e.foldedPage.contains(t)) s += 3;
      if (e.foldedText.contains(t)) s += 1;
      if (s == 0) return null;
      score += s;
    }
    return score;
  }
}
