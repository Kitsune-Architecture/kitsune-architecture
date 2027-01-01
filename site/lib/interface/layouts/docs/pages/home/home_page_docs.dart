import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/views_home_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// The home of a language (`/es/`, `/en/`): it opens with the welcome, and
/// its Markdown (the versions, the downloads, the agents) is its footer.
class HomePageDocs extends StatelessComponent {
  const HomePageDocs({
    required this.site,
    required this.lang,
    required this.child,
    super.key,
  });

  final SiteLogicShared site;
  final String lang;

  /// Its Markdown, rendered.
  final Component child;

  @override
  Component build(BuildContext context) => main_(id: 'content', [
    WelcomeViewHomeDocs(site: site, lang: lang),
    HomeFooterViewHomeDocs(site: site, lang: lang, child: child),
  ]);
}
