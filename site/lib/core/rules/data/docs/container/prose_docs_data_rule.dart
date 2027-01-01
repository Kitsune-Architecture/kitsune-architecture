/// A line of a page outside its code blocks.
final class ProseDocsDataRule {
  const ProseDocsDataRule._({required this.line, required this.text});

  factory ProseDocsDataRule.fromParts({
    required int line,
    required String text,
  }) => ProseDocsDataRule._(line: line, text: text);

  /// Its line in the page, from 1.
  final int line;
  final String text;
}
