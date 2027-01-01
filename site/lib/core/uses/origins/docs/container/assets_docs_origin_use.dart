/// The files of the content that are not pages, as read: by language, by
/// their path inside it.
final class AssetsDocsOriginUse {
  const AssetsDocsOriginUse({required this.files});

  /// Language → path → bytes.
  final Map<String, Map<String, List<int>>> files;
}
