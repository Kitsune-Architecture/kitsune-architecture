import 'search_data_rule.dart';

/// What a search found: the entries, best first, and the words it looked
/// for, folded, so that the interface marks the same ones.
final class FoundSearchDataRule {
  const FoundSearchDataRule._({required this.entries, required this.terms});

  factory FoundSearchDataRule.fromParts({
    required List<SearchDataRule> entries,
    required List<String> terms,
  }) => FoundSearchDataRule._(entries: entries, terms: terms);

  /// Nothing searched, nothing found.
  static const none = FoundSearchDataRule._(entries: [], terms: []);

  /// The entries found, best first.
  final List<SearchDataRule> entries;

  /// The words looked for, as the index compares them
  /// ([SearchDataRule.folded]).
  final List<String> terms;
}
