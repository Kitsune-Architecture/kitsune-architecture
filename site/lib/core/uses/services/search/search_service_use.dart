import 'package:kitsune_site/core/infra/infra_core.dart';
import 'package:kitsune_site/core/rules/rules_core.dart';
import 'package:kitsune_site/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_site/core/uses/origins/origins_uses.dart';

/// Reads the search index the site serves, from the browser, and searches
/// it with its policy (R42). It is the error boundary (§5.3).
class SearchServiceUse implements SearchServiceRule {
  final SiteHttpInfra _http = SiteHttpInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<List<SearchDataRule>>> index(
    String base,
    String lang,
  ) async {
    try {
      final origin = SearchOriginUse.fromJson(
        await _http.text('$base$lang/search.json'),
      );
      return SuccessResponseRule(data: SearchAdapterUse.toDataRules(origin));
    } on Object catch (error, stack) {
      _log.error('search', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }

  @override
  ResponseRule<FoundSearchDataRule> find({
    required List<SearchDataRule> index,
    required String query,
    String? spec,
  }) {
    try {
      return SuccessResponseRule(
        data: SearchPolicyRule.find(index, query, spec: spec),
      );
    } on Object catch (error, stack) {
      _log.error('search', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
