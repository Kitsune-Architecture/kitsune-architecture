import 'package:kitsune_site/core/rules/data/data_rules.dart';
import 'package:kitsune_site/core/rules/responses/responses_rules.dart';
import 'package:kitsune_site/core/rules/services/services_rules.dart';

/// How `interface/` reaches the theme the reader chose (R13).
class ThemeConsumerRule {
  const ThemeConsumerRule({required ThemeServiceRule service})
    // ignore: prefer_initializing_formals
    : _service = service;

  final ThemeServiceRule _service;

  ResponseRule<ThemeDataRule> chosen() => _service.chosen();

  ResponseRule<Unit> choose(ThemeDataRule theme) => _service.choose(theme);

  ResponseRule<String> beforeLoading() => _service.beforeLoading();
}
