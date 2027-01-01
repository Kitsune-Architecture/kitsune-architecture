import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// What the page is drawn with: the theme.
typedef StateThemeDocs = ({ThemeDataRule theme});

/// The theme the page is read with. It starts with the one of the system,
/// which is how the page is generated, and in the browser it takes the one
/// the reader chose.
class ThemeLogicDocs extends Notifier<StateThemeDocs> {
  @override
  StateThemeDocs build() => (theme: ThemeDataRule.system);

  final ThemeConsumerRule _theme = themeInjectionShared();

  /// Takes the theme chosen in an earlier visit.
  void load() => _theme.chosen().resolve(
    onSuccess: (theme, _) => state = (theme: theme),
    onFailure: _notKept,
  );

  /// Reads the page with [theme], and remembers it.
  void choose(ThemeDataRule theme) {
    state = (theme: theme);
    _theme.choose(theme).resolve(onSuccess: (_, _) {}, onFailure: _notKept);
  }

  /// What the page writes to ask for the theme chosen before the code of
  /// the site has loaded, or `null` if it cannot be asked for.
  String? beforeLoading() => _theme.beforeLoading().resolve(
    onSuccess: (expression, _) => expression,
    onFailure: (failure) {
      _notKept(failure);
      return null;
    },
  );

  /// By its type (R30): whatever failed, the browser keeps nothing for the
  /// site. The theme chosen holds while the page is open, and there is
  /// nothing the reader can do about it, so nothing is said.
  void _notKept(FailuresResponseRule failure) => switch (failure) {
    InfrastructureFailuresResponseRule() ||
    NotFoundFailuresResponseRule() ||
    ValidationFailuresResponseRule() ||
    ConflictFailuresResponseRule() ||
    UnauthorizedFailuresResponseRule() => null,
  };
}

/// Written by hand: the generator of Riverpod cannot run with Jaspr 0.23
/// (the Jaspr tutorial, *Where the state lives*).
final themeLogicDocsProvider = NotifierProvider<ThemeLogicDocs, StateThemeDocs>(
  ThemeLogicDocs.new,
);
