import 'anchor_docs_data_rule.dart';
import 'heading_docs_data_rule.dart';
import 'prose_docs_data_rule.dart';

/// A page of the documentation in one language, with its text.
final class PageDocsDataRule {
  const PageDocsDataRule._({
    required this.lang,
    required this.path,
    required this.title,
    required this.content,
    required this.body,
    required this.headings,
    required this.anchors,
    required this.prose,
    this.spec,
    this.from,
    this.to,
  });

  factory PageDocsDataRule.fromParts({
    required String lang,
    required String path,
    required String title,
    required String content,
    required String body,
    required List<HeadingDocsDataRule> headings,
    required List<AnchorDocsDataRule> anchors,
    required List<ProseDocsDataRule> prose,
    String? spec,
    String? from,
    String? to,
  }) => PageDocsDataRule._(
    lang: lang,
    path: path,
    title: title,
    content: content,
    body: body,
    headings: headings,
    anchors: anchors,
    prose: prose,
    spec: spec,
    from: from,
    to: to,
  );

  /// `es` or `en`.
  final String lang;

  /// Its path inside the content of its language: `spec/07-rules.md`. A
  /// name of the page, not a place on the disk.
  final String path;

  final String title;

  /// Its whole Markdown, with its frontmatter.
  final String content;

  /// Its Markdown without the frontmatter.
  final String body;

  /// Its headings, in order.
  final List<HeadingDocsDataRule> headings;

  /// The ids it declares with HTML (`<a id="r41"></a>`), in order.
  final List<AnchorDocsDataRule> anchors;

  /// The lines of its body outside the code blocks, in order.
  final List<ProseDocsDataRule> prose;

  /// What its frontmatter says: the version of the spec it is written for
  /// (`none` when it cites none), and, for a migration guide, the versions
  /// it goes `from` and `to`.
  final String? spec;
  final String? from;
  final String? to;

  /// Its top folder: `spec`, `archive`, `implementations`…
  String get area => path.split('/').first;
}
