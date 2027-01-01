/// What the site publishes as it is, as the disk gives it.
final class PublishedDocsOriginUse {
  const PublishedDocsOriginUse({required this.files});

  /// Where it goes from the root of the site → bytes.
  final Map<String, List<int>> files;
}
