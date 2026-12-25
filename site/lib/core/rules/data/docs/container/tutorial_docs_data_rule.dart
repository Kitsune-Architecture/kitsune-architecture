/// A tutorial of an implementation, named after the project it builds.
final class TutorialDocsDataRule {
  const TutorialDocsDataRule._({required this.name, required this.path});

  factory TutorialDocsDataRule.fromParts({
    required String name,
    required String path,
  }) => TutorialDocsDataRule._(name: name, path: path);

  /// `kitsune_task_flow`.
  final String name;

  /// `tutorials/flutter/kitsune-task-flow`.
  final String path;
}
