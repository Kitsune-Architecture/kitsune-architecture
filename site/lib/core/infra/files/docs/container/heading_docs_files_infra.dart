/// A heading of a page, as it is read.
final class HeadingDocsFilesInfra {
  /// A heading with its line.
  const HeadingDocsFilesInfra({
    required this.level,
    required this.text,
    required this.slug,
    required this.line,
  });

  /// How deep it is: `1` for the title.
  final int level;

  /// What it says.
  final String text;

  /// Its anchor.
  final String slug;

  /// Its line in the file.
  final int line;
}
