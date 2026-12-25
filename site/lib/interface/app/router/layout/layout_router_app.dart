import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/app/router/extension/extension_router_app.dart';
import 'package:kitsune_site/interface/layouts/layouts_interface.dart';
import 'package:kitsune_site/interface/layouts/layouts_interface.dart'
    as docs
    show DocsLayout;
import 'package:kitsune_site/interface/pages/pages_interface.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// The piece `jaspr_content` wraps every page with. It is not a component:
/// it only returns the page of the interface that draws it, inside the
/// frame, which is declared here once.
final class LayoutRouterApp implements PageLayout {
  const LayoutRouterApp(this.site);

  final SiteLogicShared site;

  @override
  Pattern get name => RegExp('.*');

  @override
  Component buildLayout(Page page, Component child) {
    final (lang, path) = sourceOf(page);
    // The root has no language of its own: it opens the default one.
    if (!site.languages.contains(lang)) {
      return RedirectPage(
        to: site.url('/${SiteConstantConfig.defaultLanguage}/'),
      );
    }
    final doc = site.page(lang, path);
    final home = page.data.page['home'] == true;
    final toc = page.data['toc'];
    return docs.DocsLayout(
      site: site,
      lang: lang,
      path: path,
      doc: doc,
      title: page.data.page['title']?.toString() ?? doc?.title ?? '',
      description: page.data.page['description']?.toString(),
      home: home,
      child: home
          ? HomePageDocs(site: site, lang: lang, child: child)
          : DocPageDocs(
              site: site,
              lang: lang,
              path: path,
              doc: doc,
              toc: toc is TableOfContents ? toc : null,
              child: child,
            ),
    );
  }
}
