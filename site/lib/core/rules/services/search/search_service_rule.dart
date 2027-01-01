import 'package:kitsune_site/core/rules/data/data_rules.dart';
import 'package:kitsune_site/core/rules/responses/responses_rules.dart';

/// What can be asked of the search index the site serves.
abstract class SearchServiceRule {
  /// The entries of the index of [lang], from the site served under [base]
  /// (`/` or `/kitsune-architecture/`).
  Future<ResponseRule<List<SearchDataRule>>> index(String base, String lang);

  /// What [query] finds in [index], already loaded, while reading [spec]. It
  /// waits for nothing, so it answers at once (§5.6).
  ResponseRule<FoundSearchDataRule> find({
    required List<SearchDataRule> index,
    required String query,
    String? spec,
  });
}
