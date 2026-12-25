import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// What the search box shows: whether the index could be loaded, and what
/// the last search found.
typedef StateSearchDocs = ({
  bool loaded,
  bool failed,
  FoundSearchDataRule found,
});

/// The search of the page's language. The first time the reader uses the
/// search box it asks its consumer for the index, and then asks it what
/// each search finds: it keeps the state, and decides nothing (§4.4). It is
/// the entry point of the search in the browser (§5.11).
class SearchLogicDocs extends Notifier<StateSearchDocs> {
  @override
  StateSearchDocs build() =>
      (loaded: false, failed: false, found: FoundSearchDataRule.none);

  final SearchConsumerRule _search = searchInjectionShared();
  List<SearchDataRule> _index = const [];
  String? _spec;
  Future<void>? _loading;

  /// Loads the index once, for the site under [base], in [lang], to search
  /// it while reading [spec].
  Future<void> load({
    required String base,
    required String lang,
    String? spec,
  }) => _loading ??= () async {
    _spec = spec;
    final response = await _search.index(base, lang);
    response.resolve(
      onSuccess: (index, _) {
        _index = index;
        state = (loaded: true, failed: false, found: state.found);
      },
      onFailure: _failed,
    );
  }();

  /// Asks what [query] finds in the index loaded, at once (§5.6).
  void search(String query) {
    if (state.failed) return;
    _search
        .find(index: _index, query: query, spec: _spec)
        .resolve(
          onSuccess: (found, _) {
            state = (loaded: state.loaded, failed: false, found: found);
          },
          onFailure: _failed,
        );
  }

  /// By its type (R30): whatever failed, the box says it cannot search,
  /// instead of saying there is nothing to find.
  void _failed(FailuresResponseRule failure) => switch (failure) {
    InfrastructureFailuresResponseRule() ||
    NotFoundFailuresResponseRule() ||
    ValidationFailuresResponseRule() ||
    ConflictFailuresResponseRule() ||
    UnauthorizedFailuresResponseRule() => state = (
      loaded: true,
      failed: true,
      found: FoundSearchDataRule.none,
    ),
  };
}

/// Written by hand: the generator of Riverpod cannot run with Jaspr 0.23
/// (the Jaspr tutorial, *Where the state lives*).
final searchLogicDocsProvider =
    NotifierProvider<SearchLogicDocs, StateSearchDocs>(SearchLogicDocs.new);
