import 'package:kitsune_site/core/infra/infra_core.dart';

/// The documentation as `docs_check` reads it from disk: its boundary DTO. It
/// knows its source, and keeps what was read without transforming it (R23).
final class DocsOriginUse {
  const DocsOriginUse({
    required this.languages,
    required this.current,
    required this.specs,
    required this.implementations,
    required this.agents,
    required this.pages,
  });

  final List<String> languages;
  final String? current;
  final List<SpecDocsFilesInfra> specs;
  final List<EditionDocsFilesInfra> implementations;

  /// Kitsune with agents, if `versions.yaml` declares it.
  final EditionDocsFilesInfra? agents;

  /// Language → path inside its content → the document read.
  final Map<String, Map<String, PageDocsFilesInfra>> pages;
}
