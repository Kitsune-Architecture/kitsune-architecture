import 'package:kitsune_site/core/rules/data/data_rules.dart';

/// The rules of the versions, pure (R41): only the service use calls them
/// (R42).
abstract final class DocsPolicyRule {
  /// The [versions], newest first.
  static List<String> newestFirst(Iterable<String> versions) =>
      versions.toList()..sort((a, b) => _compare(b, a));

  /// Compares two versions by their numbers: `2.10` comes after `2.9`.
  static int _compare(String a, String b) {
    final pa = a.split('.').map(int.tryParse).toList();
    final pb = b.split('.').map(int.tryParse).toList();
    for (var i = 0; i < pa.length || i < pb.length; i++) {
      final x = i < pa.length ? pa[i] ?? 0 : 0;
      final y = i < pb.length ? pb[i] ?? 0 : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  /// A version is the current one, a draft if it comes after it, or
  /// archived.
  static StatusDocsDataRule statusOf(String version, String current) {
    if (version == current) return StatusDocsDataRule.current;
    return _compare(version, current) > 0
        ? StatusDocsDataRule.draft
        : StatusDocsDataRule.archived;
  }
}
