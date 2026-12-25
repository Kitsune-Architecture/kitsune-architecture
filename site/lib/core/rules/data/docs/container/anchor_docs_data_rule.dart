/// An id a page declares with HTML: `<a id="r41"></a>`.
final class AnchorDocsDataRule {
  const AnchorDocsDataRule._({required this.id, required this.line});

  factory AnchorDocsDataRule.fromParts({
    required String id,
    required int line,
  }) => AnchorDocsDataRule._(id: id, line: line);

  /// `r41`.
  final String id;

  /// Its line in the page, from 1.
  final int line;
}
