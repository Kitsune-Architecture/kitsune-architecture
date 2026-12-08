/// The Kitsune Architecture site: the Markdown in `../docs`, rendered to
/// static pages. `tool/after_build.dart` adds what is not a page: the
/// images, the Markdown itself, the search index, `llms.txt`, the rules in
/// one file and the downloads.
library;

import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:jaspr_content/theme.dart';
import 'package:path/path.dart' as p;

import 'main.server.options.dart';
import 'src/extensions.dart';
import 'src/home.dart';
import 'src/layout.dart';
import 'src/loader.dart';
import 'src/site.dart';

void main() {
  Jaspr.initializeApp(options: defaultServerOptions);

  final site = Site.load();
  runApp(
    ContentApp.custom(
      eagerlyLoadAllPages: true,
      loaders: [
        DocsLoader(p.join(site.repo.root, 'docs')),
        MemoryLoader(pages: homePages(site)),
      ],
      configResolver: PageConfig.all(
        parsers: [MarkdownParser()],
        extensions: [
          DocsExtension(site),
          TableOfContentsExtension(maxHeaderDepth: 3),
        ],
        layouts: [SiteLayout(site)],
        // The site has its own styles (web/styles.css).
        theme: ContentTheme.none(),
      ),
    ),
  );
}
