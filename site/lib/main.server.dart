/// The entry point of the generation: the content of `site/content`,
/// rendered to static pages. `tool/after_build.dart` adds what is not a
/// page: the images, the Markdown itself, the search index, `llms.txt`, the
/// rules in one file and the downloads.
library;

import 'package:jaspr/server.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/interface/interface.dart';

import 'main.server.options.dart';

Future<void> main() async {
  final options = defaultServerOptions;
  Jaspr.initializeApp(
    // Without `clientId`: Jaspr would add the script of the browser from the
    // root of the domain, and the site is served under a base (GitHub
    // Pages). The frame declares it with the base in front.
    options: ServerOptions(
      clients: options.clients,
      stylesId: options.stylesId,
      styles: options.styles,
    ),
  );
  final site = await SiteLogicShared.load();
  // While writing, the server gives the images of the content too: the built
  // site gets them from `tool/after_build.dart`. Once, though the code is
  // reloaded: Jaspr keeps the middleware it was given.
  if (kDebugMode && !_assetsServed) {
    _assetsServed = true;
    ServerApp.addMiddleware((inner) => assetsApp(site, inner));
  }
  runApp(ProviderScope(child: appInterface(site)));
}

/// Whether the server already gives the images of the content.
var _assetsServed = false;
