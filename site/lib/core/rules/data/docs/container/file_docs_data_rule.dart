/// A file the site publishes as it is, outside the content: `versions.yaml`,
/// which the agents read, or a skill.
final class FileDocsDataRule {
  const FileDocsDataRule._({required this.path, required this.bytes});

  factory FileDocsDataRule.fromParts({
    required String path,
    required List<int> bytes,
  }) => FileDocsDataRule._(path: path, bytes: bytes);

  /// Where the site publishes it, from its root: `versions.yaml`,
  /// `skills/kitsune/SKILL.md`.
  final String path;

  final List<int> bytes;
}
