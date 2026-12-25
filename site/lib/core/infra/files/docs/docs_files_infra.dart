import 'dart:async';

import 'package:jaspr/jaspr.dart' show Import;
import 'package:path/path.dart' as p;

// Of generation: what only exists while generating is imported with
// @Import, so the barrel that gathers it compiles in the browser too
// (Kitsune for Jaspr, *The two environments*).
@Import.onServer('dart:io', show: [#File])
@Import.onServer(
  'package:docs_check/docs_check.dart',
  show: [#DocsRepo, #Edition, #Heading, #MarkdownDoc, #SpecVersion, #Tutorial],
)
@Import.onServer(
  'package:watcher/watcher.dart',
  show: [#Watcher, #DirectoryWatcher, #FileWatcher, #WatchEvent],
)
import 'docs_files_infra.imports.dart';

// The types of what it reads, for the origin. In the browser they are
// stand-ins: as a type, the origin names them with `OrStubbed`.
export 'docs_files_infra.imports.dart'
    show
        DocsRepo,
        DocsRepoOrStubbed,
        EditionOrStubbed,
        MarkdownDocOrStubbed,
        SpecVersionOrStubbed,
        TutorialOrStubbed,
        HeadingOrStubbed;

/// The documentation on disk, as `docs_check` reads it: `site/versions.yaml`
/// and `site/content/`, and what the site publishes as it is. The site and the checks read the same repository, so
/// they cannot disagree about it.
///
/// It is of generation: it reads the disk with `dart:io`.
final class DocsFilesInfra {
  DocsFilesInfra(this.root);

  /// The root of the repository.
  final String root;

  /// Reads the repository, every time from the disk. Throws when
  /// `versions.yaml` is missing or broken: the service use turns it into a
  /// failure (R29).
  DocsRepoOrStubbed read() {
    final repo = DocsRepo(root);
    if (repo.versions == null) {
      throw StateError('versions.yaml is missing or broken');
    }
    return repo;
  }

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
