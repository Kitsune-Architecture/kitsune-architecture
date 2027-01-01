import 'package:kitsune_site/core/core.dart';
import 'package:test/test.dart';

/// From what the browser keeps to the theme (§5.4).
void main() {
  test('each theme is read as it was kept', () {
    for (final theme in ThemeDataRule.values) {
      expect(ThemeAdapterUse.toDataRule(theme.name), theme);
    }
  });

  test('nothing kept, or something else, is the one of the system', () {
    expect(ThemeAdapterUse.toDataRule(null), ThemeDataRule.system);
    expect(ThemeAdapterUse.toDataRule('sepia'), ThemeDataRule.system);
  });
}
