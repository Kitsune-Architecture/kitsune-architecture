/// The application: a `ContentApp.custom`, whose router builds a route for
/// each page of the content and for each page written in code (the homes),
/// all inside the same frame. Composite barrel (R10).
library;

import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:jaspr_content/theme.dart';
import 'package:kitsune_site/interface/app/router/router_app.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

export 'assets/assets_app.dart';
export 'router/router_app.dart';
export 'styles/styles_app.dart';

/// The site, from the documentation its logic [site] has read through
/// `core/`.
Component appInterface(SiteLogicShared site) => ContentApp.custom(
  eagerlyLoadAllPages: true,
  loaders: [LoadersRouterApp(site)],
  configResolver: PageConfig.all(
    parsers: [MarkdownParser()],
    extensions: [
      ExtensionRouterApp(site),
      TableOfContentsExtension(maxHeaderDepth: 3),
    ],
    layouts: [LayoutRouterApp(site)],
    // Without its theme: the site has its own styles.
    theme: ContentTheme.none(),
  ),
);
