/// The entry point of the browser: the pieces of the pages that respond to
/// the reader (`@client`), all of them under one `ProviderScope`, so the
/// state that crosses pieces is shared even though each one is hydrated on
/// its own.
library;

import 'package:jaspr/client.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';

import 'main.client.options.dart';

void main() {
  Jaspr.initializeApp(options: defaultClientOptions);
  runApp(const ProviderScope(child: ClientApp()));
}
