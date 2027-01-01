import 'package:kitsune_site/core/infra/infra_core.dart';
import 'package:kitsune_site/core/rules/rules_core.dart';
import 'package:kitsune_site/core/uses/origins/origins_uses.dart';
import 'package:path/path.dart' as p;

/// From the documentation as the files say it to its data rules: the
/// firewall (R31). No path of the disk goes past it.
class DocsAdapterUse {
  const DocsAdapterUse._();

  /// [status] says where each version of the spec stands, newest first: the
  /// service use asked the policy (R42), and the versions come in its order.
  static DocsDataRule toDataRule(
    DocsOriginUse origin, {
    required String current,
    required Map<String, StatusDocsDataRule> status,
  }) {
    final specs = [
      for (final MapEntry(key: version, value: status) in status.entries)
        for (final s in origin.specs.where((s) => s.version == version))
          SpecDocsDataRule.fromParts(
            version: version,
            path: s.path,
            frozen: s.frozen,
            languages: s.languages,
            status: status,
          ),
    ];
    return DocsDataRule.fromParts(
      languages: origin.languages,
      current: specs.firstWhere((s) => s.version == current),
      specs: specs,
      implementations: [
        for (final i in origin.implementations)
          _implementation(
            i,
            [for (final a in i.archived) _implementation(a, [])],
            draft: switch (i.draft) {
              null => null,
              final d => _implementation(d, []),
            },
          ),
      ],
      agents: switch (origin.agents) {
        null => null,
        final a => _implementation(
          a,
          [],
          draft: switch (a.draft) {
            null => null,
            final d => _implementation(d, []),
          },
        ),
      },
      pages: {
        for (final MapEntry(key: lang, value: pages) in origin.pages.entries)
          lang: [for (final path in pages.keys) _page(origin, lang, path)],
      },
    );
  }

  static ImplementationDocsDataRule _implementation(
    EditionDocsFilesInfra i,
    List<ImplementationDocsDataRule> archived, {
    ImplementationDocsDataRule? draft,
  }) => ImplementationDocsDataRule.fromParts(
    name: i.name,
    path: i.path,
    version: i.version,
    spec: i.spec,
    agent: i.agent,
    tutorials: [
      for (final t in i.tutorials)
        TutorialDocsDataRule.fromParts(name: t.name, path: t.path),
    ],
    archived: archived,
    // The same folder says an earlier version or a draft.
    archivedIn: i.isDraft ? '' : i.root,
    draft: draft,
    draftIn: i.isDraft ? i.root : '',
    stage: i.stage,
  );

  static PageDocsDataRule _page(
    DocsOriginUse origin,
    String lang,
    String path,
  ) {
    final doc = origin.pages[lang]![path]!;
    final fm = doc.frontmatter;
    final title = fm?['title']?.toString();
    return PageDocsDataRule.fromParts(
      lang: lang,
      path: path,
      // Its frontmatter title, or its first heading, or its file name.
      title: title != null && title.isNotEmpty
          ? title
          : doc.headings.firstOrNull?.text ??
                p.posix.basenameWithoutExtension(path),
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

  /// A file that is a single value, the license: its bytes (§5.4).
  static List<int> toValue(List<int> raw) => List.unmodifiable(raw);
}
