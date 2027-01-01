import 'package:kitsune_site/core/infra/files/docs/container/tutorial_docs_files_infra.dart';

/// An implementation, or Kitsune with agents, as `versions.yaml` says it.
final class EditionDocsFilesInfra {
  /// An edition, with its earlier versions and its draft.
  const EditionDocsFilesInfra({
    required this.name,
    required this.path,
    required this.version,
    required this.spec,
    required this.agent,
    required this.tutorials,
    required this.archived,
    required this.root,
    required this.draft,
    required this.isDraft,
    required this.stage,
  });

  /// `flutter`, or `agents`.
  final String name;

  /// Its folder inside the content of a language, if it has pages.
  final String? path;

  /// Its version.
  final String version;

  /// The version of the specification it is written for.
  final String spec;

  /// The folder of the pages of its agent, if it has one.
  final String? agent;

  /// Its tutorials.
  final List<TutorialDocsFilesInfra> tutorials;

  /// Its earlier versions, newest first.
  final List<EditionDocsFilesInfra> archived;

  /// The folder that holds it whole, if it is an earlier version or a draft.
  final String root;

  /// What is being written for the next version of the specification.
  final EditionDocsFilesInfra? draft;

  /// Whether it is the draft of another.
  final bool isDraft;

  /// What it still is before its first stable version (`alpha`), if anything.
  final String? stage;
}
