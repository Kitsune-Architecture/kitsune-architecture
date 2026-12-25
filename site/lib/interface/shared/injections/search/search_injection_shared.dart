import 'package:kitsune_site/core/core.dart';

/// The search index the site serves. It instantiates and composes, nothing
/// more (R27). It is of the browser, so it only instantiates pieces that
/// work in the browser (the Jaspr tutorial, *The two environments*).
SearchConsumerRule searchInjectionShared() =>
    SearchConsumerRule(service: SearchServiceUse());
