import 'package:kitsune_site/core/core.dart';

/// The theme the reader chose. It instantiates and composes, nothing more
/// (R27).
ThemeConsumerRule themeInjectionShared() =>
    ThemeConsumerRule(service: ThemeServiceUse());
