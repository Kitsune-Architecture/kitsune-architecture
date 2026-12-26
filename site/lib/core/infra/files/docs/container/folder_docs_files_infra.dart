import 'dart:async';

import 'package:jaspr/jaspr.dart' show Import;
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/infra/files/docs/container/edition_docs_files_infra.dart';
import 'package:kitsune_site/core/infra/files/docs/container/heading_docs_files_infra.dart';
import 'package:kitsune_site/core/infra/files/docs/container/page_docs_files_infra.dart';
import 'package:kitsune_site/core/infra/files/docs/container/spec_docs_files_infra.dart';
import 'package:kitsune_site/core/infra/files/docs/container/tutorial_docs_files_infra.dart';
import 'package:path/path.dart' as p;

// Of generation: what only exists while generating is imported with
// @Import, so the barrel that gathers it compiles in the browser too
// (the Jaspr tutorial, *The two environments*).
@Import.onServer('dart:io', show: [#File])
@Import.onServer(
  'package:docs_check/docs_check.dart',
  show: [#DocsRepo, #Edition, #Heading, #MarkdownDoc, #SpecVersion, #Tutorial],
)
@Import.onServer(
  'package:watcher/watcher.dart',
  show: [#Watcher, #DirectoryWatcher, #FileWatcher, #WatchEvent],
)
import 'folder_docs_files_infra.imports.dart';

/// The documentation on disk, as `docs_check` reads it: `site/versions.yaml`
/// and `site/content/`, and what the site publishes as it is. The site and the checks read the same repository, so
/// they cannot disagree about it.
///
/// It is of generation: it reads the disk with `dart:io`. What it gives are
/// types of its own (§5.2.4), which also exist in the browser.
final class FolderDocsFilesInfra {
  FolderDocsFilesInfra._();

  /// The only instance.
  static final FolderDocsFilesInfra instance = FolderDocsFilesInfra._();

  /// The root of the repository: the one configs/ gives. A test changes it
  /// for a folder of its own (§8.3).
  String root = SiteEnvironmentConfig.root;

  /// The languages of the content; the first one is the source.
  List<String> get languages => DocsRepo.languages;

  /// Reads the repository whole, every time from the disk: `versions.yaml`
  /// and every page, by language and by its path inside it. What it gives is
  /// already read, so nobody else touches the disk (R51). Throws when
  /// `versions.yaml` is missing or broken: the service use turns it into a
  /// failure (R29).
  ({
    String? current,
    List<SpecDocsFilesInfra> specs,
    List<EditionDocsFilesInfra> implementations,
    EditionDocsFilesInfra? agents,
    Map<String, Map<String, PageDocsFilesInfra>> pages,
  })
  read() {
    final repo = DocsRepo(root);
    if (repo.versions == null) {
      throw StateError('versions.yaml is missing or broken');
    }
    return (
      current: repo.currentVersion,
      specs: [
        for (final s in repo.specs)
          SpecDocsFilesInfra(
            version: s.version,
            path: s.path,
            frozen: s.frozen,
            languages: s.languages,
          ),
      ],
      implementations: [for (final i in repo.implementations) _edition(i)],
      agents: switch (repo.agents) {
        null => null,
        final a => _edition(a),
      },
      pages: {
        for (final lang in languages)
          lang: {
            for (final MapEntry(key: path, value: file)
                in repo.markdownOf(lang).entries)
              path: _page(repo.doc(file)),
          },
      },
    );
  }

  static EditionDocsFilesInfra _edition(EditionOrStubbed e) =>
      EditionDocsFilesInfra(
        name: e.name,
        path: e.path,
        version: e.version,
        spec: e.spec,
        agent: e.agent,
        tutorials: [
          for (final t in e.tutorials)
            TutorialDocsFilesInfra(name: t.name, path: t.path),
        ],
        archived: [for (final a in e.archived) _edition(a)],
        root: e.root,
        draft: switch (e.draft) {
          null => null,
          final d => _edition(d),
        },
        isDraft: e.isDraft,
        stage: e.stage,
      );

  static PageDocsFilesInfra _page(MarkdownDocOrStubbed doc) =>
      PageDocsFilesInfra(
        raw: doc.raw,
        frontmatter: doc.frontmatter,
        body: doc.body,
        headings: [
          for (final h in doc.headings)
            HeadingDocsFilesInfra(
              level: h.level,
              text: h.text,
              slug: h.slug,
              line: h.line,
            ),
        ],
        htmlIds: doc.htmlIds,
        proseLines: doc.proseLines,
      );

  /// The files of the content of [lang] that are not Markdown (the images),
  /// by their path inside it, with `/`, in order.
  Map<String, List<int>> files(String lang) {
    final dir = p.join(root, DocsRepo.docsFolder, lang);
    return {
      for (final f in DocsRepo(root).filesUnder(dir))
        if (!f.endsWith('.md')) f: File(p.join(dir, f)).readAsBytesSync(),
    };
  }

  /// **What the site publishes as it is**, by where it goes from its root:
  /// `versions.yaml`, which the agents read, and the skills
  /// (`skills/<name>/SKILL.md`), in order.
  Map<String, List<int>> published() {
    final skills = p.join(root, DocsRepo.skillsPath);
    return {
      'versions.yaml': File(p.join(root, DocsRepo.versionsPath))
          .readAsBytesSync(),
      for (final f in DocsRepo(root).filesUnder(skills))
        'skills/$f': File(p.join(skills, f)).readAsBytesSync(),
    };
  }

  /// The license of the repository, or `null` if it has none.
  List<int>? license() {
    final f = File(p.join(root, 'LICENSE'));
    return f.existsSync() ? f.readAsBytesSync() : null;
  }

  /// Every change in `site/content/` and in `site/versions.yaml`: the path that
  /// changed. A subscription (§5.6): whoever listens cancels it.
  Stream<String> watch() {
    final subscriptions = <StreamSubscription<WatchEventOrStubbed>>[];
    late final StreamController<String> controller;
    controller = StreamController<String>(
      onListen: () {
        for (final watcher in <WatcherOrStubbed>[
          DirectoryWatcher(p.join(root, DocsRepo.docsFolder)),
          FileWatcher(p.join(root, DocsRepo.versionsPath)),
        ]) {
          subscriptions.add(
            watcher.events.listen(
              (event) => controller.add(event.path),
              onError: controller.addError,
            ),
          );
        }
      },
      onCancel: () => Future.wait([for (final s in subscriptions) s.cancel()]),
    );
    return controller.stream;
  }
}
