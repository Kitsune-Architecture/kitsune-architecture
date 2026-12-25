import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';

/// The documentation, read from the repository the site is built in. It
/// instantiates and composes, nothing more (R27). Of generation.
DocsConsumerRule docsInjectionShared() =>
    DocsConsumerRule(service: DocsServiceUse(root: SiteEnvironmentConfig.root));
