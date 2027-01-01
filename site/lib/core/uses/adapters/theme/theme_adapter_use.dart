import 'package:kitsune_site/core/rules/rules_core.dart';

/// From what the browser keeps to the theme: the firewall (R31). It is a
/// single value, so it needs no origin (§5.4).
class ThemeAdapterUse {
  const ThemeAdapterUse._();

  /// The theme kept as [stored]. What is not one of them (nothing kept yet,
  /// or a value written by something else) is the one of the system, which
  /// is the theme of who has chosen none.
  static ThemeDataRule toDataRule(String? stored) =>
      ThemeDataRule.values.asNameMap()[stored] ?? ThemeDataRule.system;
}
