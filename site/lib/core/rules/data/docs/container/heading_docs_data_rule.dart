/// A heading of a page.
final class HeadingDocsDataRule {
  const HeadingDocsDataRule._({
    required this.level,
    required this.text,
    required this.slug,
    required this.line,
  });

  factory HeadingDocsDataRule.fromParts({
    required int level,
    required String text,
    required String slug,
    required int line,
  }) => HeadingDocsDataRule._(level: level, text: text, slug: slug, line: line);

  /// 1 for `#`, 2 for `##`…
  final int level;

  /// Its text, as written.
  final String text;

  /// Its anchor: the one GitHub gives it, so a link that works on GitHub
  /// works on the site.
  final String slug;

  /// Its line in the page, from 1.
  final int line;
}
