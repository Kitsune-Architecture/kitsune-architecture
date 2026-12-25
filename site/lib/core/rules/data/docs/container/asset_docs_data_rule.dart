/// A file of the documentation that is not a page: an image, a diagram.
final class AssetDocsDataRule {
  const AssetDocsDataRule._({
    required this.lang,
    required this.path,
    required this.bytes,
  });

  factory AssetDocsDataRule.fromParts({
    required String lang,
    required String path,
    required List<int> bytes,
  }) => AssetDocsDataRule._(lang: lang, path: path, bytes: bytes);

  /// The language whose content holds it.
  final String lang;

  /// Its path inside the content of its language:
  /// `spec/images/cover.png`.
  final String path;

  final List<int> bytes;
}
