import 'status_docs_data_rule.dart';

/// A version of the specification.
final class SpecDocsDataRule {
  const SpecDocsDataRule._({
    required this.version,
    required this.path,
    required this.frozen,
    required this.languages,
    required this.status,
  });

  factory SpecDocsDataRule.fromParts({
    required String version,
    required String path,
    required bool frozen,
    required List<String> languages,
    required StatusDocsDataRule status,
  }) => SpecDocsDataRule._(
    version: version,
    path: path,
    frozen: frozen,
    languages: languages,
    status: status,
  );

  /// `3.0`.
  final String version;

  /// Its folder inside the content of a language: `spec`, `archive/2.0`.
  final String path;

  /// A frozen version does not change.
  final bool frozen;

  /// The languages it is written in.
  final List<String> languages;

  final StatusDocsDataRule status;

  bool isIn(String language) => languages.contains(language);
}
