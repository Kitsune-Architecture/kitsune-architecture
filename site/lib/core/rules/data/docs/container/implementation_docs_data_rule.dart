import 'tutorial_docs_data_rule.dart';

/// An implementation with its own version: Kitsune for screens, with its
/// pages, or a technology that builds on one, whose docs are only its agent
/// and its tutorials.
final class ImplementationDocsDataRule {
  const ImplementationDocsDataRule._({
    required this.name,
    required this.path,
    required this.version,
    required this.spec,
    required this.agent,
    required this.tutorials,
    required this.archived,
    required this.archivedIn,
    required this.draft,
    required this.draftIn,
    required this.stage,
  });

  factory ImplementationDocsDataRule.fromParts({
    required String name,
    required String? path,
    required String version,
    required String spec,
    String? agent,
    List<TutorialDocsDataRule> tutorials = const [],
    List<ImplementationDocsDataRule> archived = const [],
    String archivedIn = '',
    ImplementationDocsDataRule? draft,
    String draftIn = '',
    String? stage,
  }) => ImplementationDocsDataRule._(
    name: name,
    path: path,
    version: version,
    spec: spec,
    agent: agent,
    tutorials: tutorials,
    archived: archived,
    archivedIn: archivedIn,
    draft: draft,
    draftIn: draftIn,
    stage: stage,
  );

  /// `flutter`.
  final String name;

  /// `implementations/screens`; in an earlier version, with its [archivedIn]
  /// in front. A technology without pages of its own has none.
  final String? path;
  final String version;

  /// The version of the spec it implements.
  final String spec;

  /// The folder of the pages of its agent, if it has one: `agents/flutter`.
  final String? agent;

  final List<TutorialDocsDataRule> tutorials;

  /// Its earlier versions, newest first: each one frozen in its [archivedIn].
  final List<ImplementationDocsDataRule> archived;

  /// For an earlier version, the folder that holds it whole, with the same
  /// folders inside as the content's root: `archive/flutter/1.0`. Empty for
  /// the current one.
  final String archivedIn;

  /// What is being written of it for the draft of the spec, if anything:
  /// in [draftIn], with the same folders inside as this one.
  final ImplementationDocsDataRule? draft;

  /// For a draft, the folder of the whole draft of the spec: `draft/3.0`.
  /// Empty otherwise.
  final String draftIn;

  /// What it still is, before its first stable version: `alpha`, or `null`.
  final String? stage;

  /// An earlier version, which does not change.
  bool get frozen => archivedIn.isNotEmpty;
}
