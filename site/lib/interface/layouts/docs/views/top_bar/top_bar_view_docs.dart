import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/language_menu_top_bar_view_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/menu_top_bar_view_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/theme_menu_top_bar_view_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/search/search_top_bar_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/version_menu_top_bar_view_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// The bar at the top of every page: the menu on narrow screens, the name,
/// the search box, the version, the language, the theme and GitHub.
class TopBarViewDocs extends StatelessComponent {
  const TopBarViewDocs({
    required this.site,
    required this.lang,
    required this.path,
    this.doc,
    super.key,
  });

  final SiteLogicShared site;

  final String lang;
  final String path;

  /// The page's Markdown, if it is a page of the content.
  final PageDocsDataRule? doc;

  @override
  Component build(BuildContext context) {
    final t = texts[lang]!;
    // The version the page is in, if it is in one.
    final version = doc == null ? null : site.versionOf(path);
    return header(classes: 'top-bar-view-docs', [
      MenuTopBarViewDocs(label: t['menu']!),
      a(href: site.url('/$lang/'), classes: 'top-bar-view-docs__brand', [
        img(src: site.url('logo-64.png'), alt: '', width: 32, height: 32),
        span([.text('Kitsune Architecture')]),
      ]),
      SearchTopBarDocs(
        base: site.base,
        lang: lang,
        spec: site.shownOf(doc, path).version,
        placeholder: t['search']!,
        label: t['searchLabel']!,
        noResults: t['noResults']!,
        unavailable: t['searchUnavailable']!,
      ),
      div(classes: 'top-bar-view-docs__tools', [
        if (version != null)
          VersionMenuTopBarViewDocs(
            label: '${t['version']} ${version.version}',
            shortLabel: version.version,
            links: [
              for (final v in site.specs)
                if (site.routeInVersion(lang, path, v) case final route?)
                  LinkVersionTopBarDocs(
                    version: v.version,
                    status: t[site.statusOf(v)]!,
                    href: site.url(route),
                    active: v.version == version.version,
                  ),
            ],
          ),
        LanguageMenuTopBarViewDocs(
          label: t['languageName']!,
          shortLabel: lang.toUpperCase(),
          title: t['language']!,
          links: [
            for (final l in site.languages)
              LinkLanguageTopBarDocs(
                language: l,
                name: texts[l]!['languageName']!,
                href: site.url(
                  l == lang
                      ? routeOf(lang, path)
                      : site.otherLanguageRoute(lang, path, l),
                ),
                active: l == lang,
              ),
          ],
        ),
        ThemeMenuTopBarViewDocs(
          title: t['theme']!,
          system: t['themeSystem']!,
          light: t['themeLight']!,
          dark: t['themeDark']!,
        ),
        a(
          href: SiteConstantConfig.repoUrl,
          classes: 'top-bar-view-docs__github',
          attributes: {'aria-label': 'GitHub'},
          [.text('GitHub')],
        ),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.top-bar-view-docs').styles(
      raw: {
        'position': 'sticky',
        'top': '0',
        'z-index': '20',
        'display': 'flex',
        'align-items': 'center',
        'gap': '1rem',
        'height': StylesConstantConfig.topbar,
        'padding': '0 1rem',
        'background':
            'color-mix(in srgb, ${StylesConstantConfig.bg} 92%, transparent)',
        'backdrop-filter': 'blur(8px)',
        'border-bottom': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.top-bar-view-docs__brand').styles(
      raw: {
        'display': 'flex',
        'align-items': 'center',
        'gap': '0.5rem',
        'color': StylesConstantConfig.fg,
        'font-weight': '650',
        'text-decoration': 'none',
        'white-space': 'nowrap',
      },
    ),
    css('.top-bar-view-docs__brand img').styles(raw: {'border-radius': '6px'}),
    css('.top-bar-view-docs__tools').styles(
      raw: {
        'margin-left': 'auto',
        'display': 'flex',
        'align-items': 'center',
        'gap': '0.75rem',
        'font-size': '0.9rem',
        'white-space': 'nowrap',
      },
    ),
    css('.top-bar-view-docs__tools > a').styles(
      raw: {'color': StylesConstantConfig.fgSoft, 'text-decoration': 'none'},
    ),
    css('.top-bar-view-docs__tools > a:hover')
        .styles(raw: {'color': StylesConstantConfig.accent}),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.top-bar-view-docs__brand span').styles(raw: {'display': 'none'}),
      css('.top-bar-view-docs__tools .top-bar-view-docs__github')
          .styles(raw: {'display': 'none'}),
    ]),
    css.media(MediaQuery.raw(StylesConstantConfig.phone), [
      css('.top-bar-view-docs').styles(raw: {'gap': '0.6rem'}),
      css('.top-bar-view-docs__tools').styles(raw: {'gap': '0.4rem'}),
    ]),
    css.media(MediaQuery.raw('print'), [
      css('.top-bar-view-docs').styles(raw: {'display': 'none'}),
    ]),
  ];
}
