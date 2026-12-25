import 'package:kitsune_site/core/rules/rules_core.dart';
import 'package:kitsune_site/core/uses/origins/origins_uses.dart';
import 'package:path/path.dart' as p;

/// From the documentation as the files say it to its data rules: the
/// firewall (R31). No path of the disk goes past it.
class DocsAdapterUse {
  const DocsAdapterUse._();

  /// [status] says where each version stands: the service use asks the
  /// policy (R42). [specs] come newest first.
  static DocsDataRule toDataRule(
    DocsOriginUse origin, {
    required String current,
    required int Function(String a, String b) compare,
    required StatusDocsDataRule Function(String version) status,
  }) {
    final specs = [
      for (final s in origin.specs)
        SpecDocsDataRule.fromParts(
          version: s.version,
          path: s.path,
          frozen: s.frozen,
          languages: s.languages,
          status: status(s.version),
        ),
    ]..sort((a, b) => compare(b.version, a.version));
    return DocsDataRule.fromParts(
      languages: origin.languages,
      current: specs.firstWhere((s) => s.version == current),
      specs: specs,
      implementations: [
        for (final i in origin.implementations)
          _implementation(i, [
            for (final a in i.archived as Iterable) _implementation(a, []),
          ], draft: i.draft == null ? null : _implementation(i.draft, [])),
      ],
      agents: switch (origin.agents) {
        null => null,
        final a => _implementation(
          a,
          [],
          draft: a.draft == null ? null : _implementation(a.draft, []),
        ),
      },
      pages: {
        for (final MapEntry(key: lang, value: pages) in origin.pages.entries)
          lang: [for (final page in pages) _page(page)],
      },
    );
  }

  static ImplementationDocsDataRule _implementation(
    dynamic i,
    List<ImplementationDocsDataRule> archived, {
    ImplementationDocsDataRule? draft,
  }) => ImplementationDocsDataRule.fromParts(
    name: i.name as String,
    path: i.path as String?,
    version: i.version as String,
    spec: i.spec as String,
    agent: i.agent as String?,
    tutorials: [
      for (final t in i.tutorials as Iterable)
        TutorialDocsDataRule.fromParts(
          name: t.name as String,
          path: t.path as String,
        ),
    ],
    archived: archived,
    // The same folder says an earlier version or a draft.
    archivedIn: i.isDraft as bool ? '' : i.root as String,
    draft: draft,
    draftIn: i.isDraft as bool ? i.root as String : '',
    stage: i.stage as String?,
  );

  static PageDocsDataRule _page(PageDocsOrigin page) {
    final doc = page.doc;
    final fm = doc.frontmatter;
    final title = fm?['title']?.toString();
    return PageDocsDataRule.fromParts(
      lang: page.lang,
      path: page.path,
      // Its frontmatter title, or its first heading, or its file name.
      title: title != null && title.isNotEmpty
          ? title
          : doc.headings.firstOrNull?.text ??
                p.posix.basenameWithoutExtension(page.path),
      content: doc.raw,
      body: doc.body,
      headings: [
        for (final h in doc.headings)
          HeadingDocsDataRule.fromParts(
            level: h.level,
            text: h.text,
            slug: h.slug,
            line: h.line,
          ),
      ],
      anchors: [
        for (final (id, line) in doc.htmlIds)
          AnchorDocsDataRule.fromParts(id: id, line: line),
      ],
      prose: [
        for (final (line, text) in doc.proseLines)
          ProseDocsDataRule.fromParts(line: line, text: text),
      ],
      spec: fm?['spec']?.toString(),
      from: fm?['from']?.toString(),
      to: fm?['to']?.toString(),
    );
  }

  /// The files that are not pages, by language, in the order they were
  /// read.
  static List<AssetDocsDataRule> toAssets(AssetsDocsOriginUse origin) => [
    for (final MapEntry(key: lang, value: files) in origin.files.entries)
      for (final MapEntry(key: path, value: bytes) in files.entries)
        AssetDocsDataRule.fromParts(lang: lang, path: path, bytes: bytes),
  ];

  static List<FileDocsDataRule> toPublished(PublishedDocsOriginUse origin) => [
    for (final MapEntry(key: path, value: bytes) in origin.files.entries)
      FileDocsDataRule.fromParts(path: path, bytes: bytes),
  ];
}
