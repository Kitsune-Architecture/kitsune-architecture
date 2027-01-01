import 'package:kitsune_site/core/infra/infra_core.dart';
import 'package:kitsune_site/core/rules/rules_core.dart';
import 'package:kitsune_site/core/uses/adapters/adapters_uses.dart';

/// Keeps the theme the reader chose in their browser. It is the error
/// boundary (§5.3).
class ThemeServiceUse implements ThemeServiceRule {
  final LocalStorageInfra _storage = LocalStorageInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  /// The name it is kept under. Every site of the organization shares its
  /// address, and with it what the browser keeps.
  static const _key = 'kitsune-theme';

  @override
  ResponseRule<ThemeDataRule> chosen() =>
      _guarded(() => ThemeAdapterUse.toDataRule(_storage.read(_key)));

  @override
  ResponseRule<Unit> choose(ThemeDataRule theme) => _guarded(() {
    _storage.write(_key, theme.name);
    return unit;
  });

  @override
  ResponseRule<String> beforeLoading() =>
      _guarded(() => _storage.expression(_key));

  ResponseRule<T> _guarded<T>(T Function() work) {
    try {
      return SuccessResponseRule(data: work());
    } on Object catch (error, stack) {
      _log.error('theme', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
