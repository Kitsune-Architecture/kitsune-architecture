/// The one frame of the site: the document with its head, the top bar with
/// the search box, the version, the language and the theme, and the body where its
/// pages go. Composite barrel of the layout (R10).
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/layouts/docs/logic/logic_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/views/views_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

export 'pages/pages_docs.dart';

class DocsLayout extends StatelessComponent {
  const DocsLayout({
    required this.site,
    required this.lang,
    required this.path,
    required this.title,
    required this.child,
    this.doc,
    this.description,
    this.home = false,
    super.key,
  });

  final SiteLogicShared site;

  final String lang;

  /// The page's path inside the content of its language.
  final String path;

  final String title;

  /// Its Markdown, if it is a page of the content.
  final PageDocsDataRule? doc;

  /// What its frontmatter says it is about, if it says.
  final String? description;

  /// The home of a language.
  final bool home;

  /// The page: what goes in the body, next to the frame.
  final Component child;

  @css
  static List<StyleRule> get styles => [
    css('.docs-layout__skip').styles(
      raw: {
        'position': 'absolute',
        'left': '-999px',
        'top': '0.5rem',
        'z-index': '100',
        'background': StylesConstantConfig.bg,
        'padding': '0.5rem 1rem',
      },
    ),
    css('.docs-layout__skip:focus').styles(raw: {'left': '0.5rem'}),
    css('.docs-layout__body').styles(
      raw: {
        'display': 'grid',
        'grid-template-columns': '17rem minmax(0, 1fr) 15rem',
        'max-width': '90rem',
        'margin': '0 auto',
      },
    ),
    css('.docs-layout main')
        .styles(raw: {'min-width': '0', 'padding': '1.5rem 2.5rem 4rem'}),
    // The home of a language: one column, wider.
    css('.docs-layout.is-home').styles(raw: {'overflow-x': 'clip'}),
    css('.docs-layout.is-home .docs-layout__body').styles(
      raw: {'grid-template-columns': 'minmax(0, 1fr)', 'max-width': '72rem'},
    ),
    css('.docs-layout.is-home main').styles(raw: {'padding-top': '2rem'}),
    css('.docs-layout.is-home main:has(.home-footer-view-home-docs)')
        .styles(raw: {'padding-bottom': '0'}),
    css('.docs-layout.is-home .content-component-shared')
        .styles(raw: {'margin': '0 auto'}),
    css('.docs-layout.is-home .content-component-shared h1')
        .styles(raw: {'font-size': '2.6rem'}),
    css.media(MediaQuery.raw(StylesConstantConfig.wide), [
      css('.docs-layout__body')
          .styles(raw: {'grid-template-columns': '16rem minmax(0, 1fr)'}),
    ]),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.docs-layout__body')
          .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
      css('.docs-layout main').styles(raw: {'padding': '1.25rem 1rem 3rem'}),
    ]),
    css.media(MediaQuery.raw('print'), [
      css('.docs-layout__body').styles(raw: {'display': 'block'}),
    ]),
  ];

  @override
  Component build(BuildContext context) {
    final t = texts[lang]!;
    final chosen = context
        .read(themeLogicDocsProvider.notifier)
        .beforeLoading();
    return Document(
      title: title == 'Kitsune Architecture'
          ? title
          : '$title · Kitsune Architecture',
      lang: lang,
      // No <base>: it would send the links to #anchors to the root.
      base: null,
      meta: {
        'description': description ?? t['description']!,
        'kitsune-base': site.base,
        'kitsune-lang': lang,
        'kitsune-spec': site.shownOf(doc, path).version,
      },
      head: [
        link(rel: 'icon', type: 'image/png', href: site.url('logo-64.png')),
        link(rel: 'apple-touch-icon', href: site.url('logo-192.png')),
        for (final other in site.languages)
          if (other != lang)
            link(
              rel: 'alternate',
              href: site.url(site.otherLanguageRoute(lang, path, other)),
              attributes: {'hreflang': other},
            ),
        // The theme the reader chose, before anything is drawn: without it,
        // each page would show the one of the system for an instant.
        if (chosen != null)
          script(
            content:
                'try{document.documentElement.dataset.theme='
                '$chosen||"${ThemeDataRule.system.name}"}catch(e){}',
          ),
        // The pieces that respond to the reader, with the base in front:
        // Jaspr would write it from the root.
        script(src: site.url('main.client.dart.js'), defer: true),
      ],
      body: div(classes: 'docs-layout${home ? ' is-home' : ''}', [
        a(href: '#content', classes: 'docs-layout__skip', [.text(t['skip']!)]),
        TopBarViewDocs(site: site, lang: lang, path: path, doc: doc),
        div(classes: 'docs-layout__body', [child]),
      ]),
    );
  }
}
