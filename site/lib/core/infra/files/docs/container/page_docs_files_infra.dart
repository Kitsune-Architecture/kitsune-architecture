import 'package:kitsune_site/core/infra/files/docs/container/heading_docs_files_infra.dart';

/// A page of the content, as it is read.
final class PageDocsFilesInfra {
  /// A page with what its Markdown has.
  const PageDocsFilesInfra({
    required this.raw,
    required this.frontmatter,
    required this.body,
    required this.headings,
    required this.htmlIds,
    required this.proseLines,
  });

  /// Its whole Markdown, with its frontmatter.
  final String raw;

  /// Its frontmatter, if it has one.
  final Map<String, Object?>? frontmatter;

  /// Its Markdown without the frontmatter.
  final String body;

  /// Its headings, in order.
  final List<HeadingDocsFilesInfra> headings;

  /// The anchors written as HTML, with their line in the file.
  final List<(String, int)> htmlIds;

  /// Its lines outside the blocks of code, with their number in the file.
  final List<(int, String)> proseLines;
}
