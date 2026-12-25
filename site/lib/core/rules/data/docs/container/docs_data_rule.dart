import 'implementation_docs_data_rule.dart';
import 'page_docs_data_rule.dart';
import 'spec_docs_data_rule.dart';

/// The documentation: its versions, its implementations, Kitsune with agents
/// and its pages.
final class DocsDataRule {
  const DocsDataRule._({
    required this.languages,
    required this.current,
    required this.specs,
    required this.implementations,
    required this.agents,
    required this.pages,
  });

  factory DocsDataRule.fromParts({
    required List<String> languages,
    required SpecDocsDataRule current,
    required List<SpecDocsDataRule> specs,
    required List<ImplementationDocsDataRule> implementations,
    ImplementationDocsDataRule? agents,
    required Map<String, List<PageDocsDataRule>> pages,
  }) => DocsDataRule._(
    languages: languages,
    current: current,
    specs: specs,
    implementations: implementations,
    agents: agents,
    pages: pages,
  );

  /// The languages of the docs; the first one is the source.
  final List<String> languages;

  /// The current version of the spec.
  final SpecDocsDataRule current;

  /// The versions of the spec, newest first.
  final List<SpecDocsDataRule> specs;

  final List<ImplementationDocsDataRule> implementations;

  /// Kitsune with agents: it has its own version and pages, like an
  /// implementation, and may have a [ImplementationDocsDataRule.draft].
  final ImplementationDocsDataRule? agents;

  /// The pages of each language, by language.
  final Map<String, List<PageDocsDataRule>> pages;
}
