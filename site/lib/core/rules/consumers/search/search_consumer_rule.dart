import 'package:kitsune_site/core/rules/data/data_rules.dart';
import 'package:kitsune_site/core/rules/responses/responses_rules.dart';
import 'package:kitsune_site/core/rules/services/services_rules.dart';

/// How `interface/` reaches the search index, from the browser (R13).
class SearchConsumerRule {
  const SearchConsumerRule({required SearchServiceRule service})
    // ignore: prefer_initializing_formals
    : _service = service;

  final SearchServiceRule _service;

  Future<ResponseRule<List<SearchDataRule>>> index(String base, String lang) =>
      _service.index(base, lang);

  /// What [query] finds in [index] while reading [spec], at once (§5.6).
  ResponseRule<FoundSearchDataRule> find({
    required List<SearchDataRule> index,
    required String query,
    String? spec,
  }) => _service.find(index: index, query: query, spec: spec);
}
