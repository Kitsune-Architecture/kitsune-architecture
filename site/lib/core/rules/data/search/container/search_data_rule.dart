/// An entry of the search index: a section of a page.
final class SearchDataRule {
  SearchDataRule._({
    required this.page,
    required this.section,
    required this.text,
    required this.url,
    required this.version,
  });

  factory SearchDataRule.fromParts({
    required String page,
    required String section,
    required String text,
    required String url,
    String? version,
  }) => SearchDataRule._(
    page: page,
    section: section,
    text: text,
    url: url,
    version: version,
  );

  /// The page's title.
  final String page;

  /// The section's title, or empty for the top of the page.
  final String section;

  /// The section's text, without Markdown.
  final String text;

  /// Its address on the site.
  final String url;

  /// The version of the spec it belongs to, or `null` if it is not
  /// versioned.
  final String? version;

  /// The page's title as it is compared, worked out once (R22: a value
  /// derived from its own fields).
  late final String foldedPage = folded(page);

  /// The section's title as it is compared.
  late final String foldedSection = folded(section);

  /// The section's text as it is compared.
  late final String foldedText = folded(text);

  /// **A text as the index compares it**: lower case and without accents,
  /// `Versión` → `version`. Its canonical form (R22). It keeps the length,
  /// letter by letter, so a place in the folded text is the same place in
  /// the text.
  static String folded(String text) {
    const from = 'áàäâãåéèëêíìïîóòöôõúùüûñçÁÀÄÂÃÅÉÈËÊÍÌÏÎÓÒÖÔÕÚÙÜÛÑÇ';
    const to = 'aaaaaaeeeeiiiiooooouuuuncaaaaaaeeeeiiiiooooouuuunc';
    final b = StringBuffer();
    for (final c in text.toLowerCase().split('')) {
      final i = from.indexOf(c);
      b.write(i < 0 ? c : to[i]);
    }
    return b.toString();
  }
}
