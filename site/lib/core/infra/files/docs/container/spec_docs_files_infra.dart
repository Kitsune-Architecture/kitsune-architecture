/// A version of the specification, as `versions.yaml` says it.
final class SpecDocsFilesInfra {
  /// A version with its folder.
  const SpecDocsFilesInfra({
    required this.version,
    required this.path,
    required this.frozen,
    required this.languages,
  });

  /// Its number (`3.0`).
  final String version;

  /// Its folder inside the content of a language.
  final String path;

  /// Whether it no longer changes.
  final bool frozen;

  /// The languages it is written in.
  final List<String> languages;
}
