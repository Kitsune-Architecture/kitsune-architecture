import 'package:kitsune_site/core/infra/infra_core.dart';

/// A page as the files say it: its language, its path inside the content of
/// that language and the document `docs_check` read (R31: the origin can
/// know its source).
typedef PageDocsOrigin = ({String lang, String path, MarkdownDocOrStubbed doc});

/// The documentation as `docs_check` reads it from disk: its boundary DTO.
/// It keeps what was read, without transforming it (R23).
final class DocsOriginUse {
  const DocsOriginUse({
    required this.languages,
    required this.current,
    required this.specs,
    required this.implementations,
    required this.agents,
    required this.pages,
  });

  factory DocsOriginUse.fromRepo(DocsRepoOrStubbed repo) => DocsOriginUse(
    languages: DocsRepo.languages,
    current: repo.currentVersion,
    specs: repo.specs,
    implementations: repo.implementations,
    agents: repo.agents,
    pages: {
      for (final lang in DocsRepo.languages)
        lang: [
          for (final MapEntry(key: path, value: file)
              in repo.markdownOf(lang).entries)
            (lang: lang, path: path, doc: repo.doc(file)),
        ],
    },
  );

  final List<String> languages;
  final String? current;
  final List<SpecVersionOrStubbed> specs;
  final List<EditionOrStubbed> implementations;

  /// Kitsune with agents, if `versions.yaml` declares it.
  final EditionOrStubbed? agents;
  final Map<String, List<PageDocsOrigin>> pages;
}
