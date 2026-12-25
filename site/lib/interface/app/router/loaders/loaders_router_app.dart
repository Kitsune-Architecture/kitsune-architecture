/// The pages of the site for `jaspr_content`, as its logic gives them: the
/// content, read by `core/`, and the pages written in code (the homes). It
/// reads nothing itself (the Jaspr tutorial, *The content*).
///
/// One change on how `jaspr_content` names routes: a page whose route ends
/// in a segment with a dot (`archive/2.0/index.md`,
/// `migration/v2.0-to-v3.0.md`) gets the route `…/2.0/index.html`.
/// `jaspr build` writes a route whose last segment looks like a file name
/// to a file of that name, not to a folder with an `index.html`, and the
/// links of the site point to folders.
library;

import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:jaspr_router/jaspr_router.dart' show RouteBase;
import 'package:path/path.dart' as p;

import 'package:kitsune_site/interface/app/router/pages/pages_router_app.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

final class LoadersRouterApp extends RouteLoaderBase<MemoryPageSource> {
  LoadersRouterApp(this.site);

  final SiteLogicShared site;

  /// While writing (`jaspr serve`), the logic subscribes to the changes of
  /// the content, and each one invalidates the pages: `jaspr_content` asks
  /// for them again on the next request (§5.6).
  @override
  Future<List<RouteBase>> loadRoutes(ConfigResolver resolver, bool eager) {
    if (kDebugMode) site.watch(invalidateAll);
    return super.loadRoutes(resolver, eager);
  }

  /// Jaspr reloads the code: the subscription ends with it (R36).
  @override
  void onReassemble() => site.stopWatching();

  @override
  Future<List<MemoryPageSource>> loadPageSources() async => [
    for (final page in [
      ...contentPagesRouterApp(site),
      ...homePagesRouterApp(site),
    ])
      ..._sources(page),
  ];

  /// While writing, a page with a dot keeps its usual route as well: there
  /// is no `index.html` folder to fall back on, and the links of the site
  /// point to `…/2.0/`. `jaspr build` gets only the `index.html` route.
  List<MemoryPageSource> _sources(MemoryPage page) {
    final source = MemoryPageSource(
      page,
      page.path,
      this,
      keepSuffix: page.keepSuffix,
    );
    if (p.posix.extension(source.url).isEmpty) return [source];
    return [_DottedMemorySource(page, this), if (kDebugMode) source];
  }
}

/// The pages of the content, as the logic has them now: each one at
/// `<lang>/<path>`, with its Markdown.
List<MemoryPage> contentPagesRouterApp(SiteLogicShared site) => [
  for (final lang in site.languages)
    for (final d in site.pagesOf(lang))
      MemoryPage(path: '$lang/${d.path}', content: d.content),
];

final class _DottedMemorySource extends MemoryPageSource {
  _DottedMemorySource(this.memoryPage, RouteLoaderBase loader)
    : super(memoryPage, _routePath(memoryPage.path), loader, keepSuffix: true);

  /// `es/archive/2.0/index.md` → `es/archive/2.0/index.html`;
  /// `es/migration/v2.0-to-v3.0.md` → `es/migration/v2.0-to-v3.0/index.html`.
  static String _routePath(String path) {
    final folder = p.posix.basename(path) == 'index.md'
        ? p.posix.dirname(path)
        : p.posix.withoutExtension(path);
    return '$folder/index.html';
  }

  final MemoryPage memoryPage;

  @override
  Future<Page> buildPage() async => Page(
    path: memoryPage.path,
    url: url,
    content: memoryPage.content ?? '',
    initialData: memoryPage.initialData,
    config: config,
    loader: loader,
  );
}
