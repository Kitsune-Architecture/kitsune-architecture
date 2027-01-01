import 'package:kitsune_site/core/rules/data/data_rules.dart';
import 'package:kitsune_site/core/rules/responses/responses_rules.dart';

/// What can be asked of the theme the reader chose. Nothing waits, so
/// everything answers at once (§5.6).
abstract class ThemeServiceRule {
  /// The theme chosen in an earlier visit, or the one of the system.
  ResponseRule<ThemeDataRule> chosen();

  /// Remembers [theme] for the next pages and visits.
  ResponseRule<Unit> choose(ThemeDataRule theme);

  /// How a page asks for the theme chosen before the code of the site has
  /// loaded, so that it is drawn with it from the start. What the page reads
  /// with it is the name of a [ThemeDataRule], or nothing.
  ResponseRule<String> beforeLoading();
}
