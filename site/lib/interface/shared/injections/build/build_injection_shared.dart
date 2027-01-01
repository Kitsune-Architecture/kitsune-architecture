import 'package:kitsune_site/core/core.dart';

/// The folder the site is built into. It instantiates and composes, nothing
/// more (R27). Of generation.
BuildConsumerRule buildInjectionShared() =>
    BuildConsumerRule(service: BuildServiceUse());
