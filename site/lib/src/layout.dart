/// The one layout of the site: a top bar with the search box, the version
/// and the language; the sidebar; the page; and its table of contents.
/// It needs no Dart in the browser: `web/site.js` is a small script for the
/// search box, the menu on narrow screens and the copy buttons.
library;

import 'package:docs_check/docs_check.dart' show SpecVersion;
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';

import 'extensions.dart';
import 'site.dart';
import 'welcome.dart';

final class SiteLayout implements PageLayout {
  const SiteLayout(this.site);

  final Site site;

  @override
  Pattern get name => RegExp('.*');

  @override
  Component buildLayout(Page page, Component child) {
    final (first, rest) = sourceOf(page);
    // The landing page at `/` has no language of its own.
    final lang = Site.languages.contains(first) ? first : null;
    final path = lang == null ? '' : rest;
    final doc = lang == null ? null : site.page(lang, path);
    final title = page.data.page['title']?.toString() ?? doc?.title ?? '';
    final pageLang = lang ?? Site.languages.first;
    final t = texts[pageLang]!;
    final version = doc == null ? null : site.versionOf(path);
    // The spec in the sidebar: the one the page is in, or the one it cites
    // (its frontmatter `spec`), or the current one.
    final shown =
        version ??
        (doc == null
            ? null
            : site.repo.specOf(lang!, path, site.repo.doc(doc.file))) ??
        site.current;
    final nav = lang == null
        ? const <NavGroup>[]
        : site.navOf(lang, shown, at: path);
    final isHome = page.data.page['home'] == true;

    return Document(
      title: title == 'Kitsune Architecture'
          ? title
          : '$title · Kitsune Architecture',
      lang: pageLang,
      // No <base>: it would send the links to #anchors to the root.
      base: null,
      meta: {
        'description':
            page.data.page['description']?.toString() ?? _description(pageLang),
        'kitsune-base': site.base,
        'kitsune-lang': pageLang,
        'kitsune-spec': shown.version,
      },
      head: [
        link(rel: 'icon', type: 'image/png', href: site.url('logo-64.png')),
        link(rel: 'apple-touch-icon', href: site.url('logo-192.png')),
        link(rel: 'stylesheet', href: site.url('styles.css')),
        for (final other in Site.languages)
          if (lang != null && other != lang)
            link(
              rel: 'alternate',
              href: site.url(_otherLanguageRoute(lang, path, other, page)),
              attributes: {'hreflang': other},
            ),
        script(src: site.url('site.js'), defer: true),
        // The maps with a camera (the welcome's and chapter 5's); before
        // welcome.js, which uses its autoplay.
        if (lang != null) script(src: site.url('map.js'), defer: true),
        if (isHome && lang != null)
          script(src: site.url('welcome.js'), defer: true),
      ],
      body: div(classes: 'page${isHome ? ' home' : ''}', [
        a(href: '#content', classes: 'skip', [
          Component.text(
            pageLang == 'es' ? 'Saltar al contenido' : 'Skip to content',
          ),
        ]),
        _topBar(page, lang, path, doc, version, t),
        div(classes: 'body', [
          if (nav.isNotEmpty && !isHome) _sidebar(nav, doc),
          main_(id: 'content', [
            if (version != null) ?_banner(lang!, path, version, t),
            if (isHome && lang != null) ...[
              // The home of a language opens with the welcome, and its
              // Markdown (versions, downloads, agents) is its footer.
              welcome(site, lang),
              _homeFooter(lang, child, t),
            ] else ...[
              if (isHome) landingArt(site),
              article(classes: 'doc', [child]),
              if (doc != null) _pager(nav, doc, t),
              _footer(lang, doc, t),
            ],
          ]),
          if (!isHome && lang != null) _toc(page, t),
        ]),
      ]),
    );
  }

  static String _description(String lang) => lang == 'es'
      ? 'Kitsune Architecture: una arquitectura de software con una estructura fija, reglas con identificador y una sola pregunta de validación.'
      : 'Kitsune Architecture: a software architecture with a fixed structure, rules with ids and a single validation question.';

  String _otherLanguageRoute(
    String lang,
    String path,
    String other,
    Page page,
  ) {
    // A version not written in [other] goes to the page that says so.
    if (site.versionOf(path) case final v? when !v.isIn(other)) {
      return routeOf(other, '${v.path}/index.md');
    }
    if (path.isEmpty || site.page(other, path) == null) {
      // Pages of the site itself (`es/index.md`) mirror each other.
      return '/$other/';
    }
    return routeOf(other, path);
  }

  Component _topBar(
    Page page,
    String? lang,
    String path,
    DocPage? doc,
    SpecVersion? version,
    Map<String, String> t,
  ) {
    return header(classes: 'topbar', [
      if (lang != null)
        button(
          classes: 'menu-toggle',
          attributes: {
            'aria-label': t['menu']!,
            'aria-controls': 'sidebar',
            'aria-expanded': 'false',
          },
          [Component.text('☰')],
        ),
      a(href: site.url(lang == null ? '/' : '/$lang/'), classes: 'brand', [
        img(src: site.url('logo-64.png'), alt: '', width: 32, height: 32),
        span([Component.text('Kitsune Architecture')]),
      ]),
      if (lang != null)
        div(classes: 'search', [
          input(
            type: InputType.search,
            id: 'search',
            attributes: {
              'placeholder': t['search']!,
              'aria-label': t['searchLabel']!,
              'autocomplete': 'off',
              'data-no-results': t['noResults']!,
            },
          ),
          div(id: 'search-results', attributes: {'role': 'listbox'}, []),
        ]),
      div(classes: 'tools', [
        if (version != null && lang != null)
          _versionMenu(lang, path, version, t),
        if (lang != null)
          for (final other in Site.languages)
            if (other != lang)
              a(
                href: site.url(_otherLanguageRoute(lang, path, other, page)),
                classes: 'lang',
                attributes: {'hreflang': other, 'lang': other},
                [Component.text(texts[lang]!['otherLanguage']!)],
              ),
        a(
          href: repoUrl,
          classes: 'github',
          attributes: {'aria-label': 'GitHub'},
          [Component.text('GitHub')],
        ),
      ]),
    ]);
  }

  Component _versionMenu(
    String lang,
    String path,
    SpecVersion version,
    Map<String, String> t,
  ) {
    return details(classes: 'version-menu', [
      summary([Component.text('${t['version']} ${version.version}')]),
      ul([
        for (final v in site.specs)
          // A version not written in [lang] goes to the page that says so.
          if (site.sameInVersion(lang, path, v)?.route ??
                  (v.isIn(lang) ? null : routeOf(lang, '${v.path}/index.md'))
              case final route?)
            li([
              a(
                href: site.url(route),
                classes: v.version == version.version ? 'active' : null,
                [
                  Component.text(v.version),
                  span(classes: 'status', [
                    Component.text(' · ${t[site.statusOf(v)]}'),
                  ]),
                ],
              ),
            ]),
      ]),
    ]);
  }

  Component _sidebar(List<NavGroup> nav, DocPage? doc) {
    return nav_(id: 'sidebar', classes: 'sidebar', [
      for (final g in nav)
        if (g.pages.isNotEmpty)
          div(classes: 'group', [
            p(classes: 'group-title', [Component.text(g.title)]),
            ul([
              for (final d in g.pages)
                li([
                  a(
                    href: site.url(d.route),
                    classes: d.path == doc?.path ? 'active' : null,
                    attributes: {
                      if (d.path == doc?.path) 'aria-current': 'page',
                    },
                    [Component.text(g.labelOf(site, d))],
                  ),
                ]),
            ]),
          ]),
    ]);
  }

  Component? _banner(
    String lang,
    String path,
    SpecVersion version,
    Map<String, String> t,
  ) {
    final status = site.statusOf(version);
    if (status == 'current') return null;
    final current = site.current;
    final target = site.sameInVersion(lang, path, current);
    final text = t[status == 'draft' ? 'draftBanner' : 'archivedBanner']!
        .replaceAll('{v}', version.version)
        .replaceAll('{c}', current.version);
    return div(classes: 'banner $status', [
      span([Component.text(text)]),
      if (target != null)
        a(href: site.url(target.route), [Component.text(t['goToCurrent']!)]),
    ]);
  }

  Component _pager(List<NavGroup> nav, DocPage doc, Map<String, String> t) {
    final flat = [
      for (final g in nav)
        if (!g.back) ...g.pages,
    ];
    String label(DocPage d) =>
        nav.firstWhere((g) => g.pages.contains(d)).labelOf(site, d);
    final i = flat.indexWhere((d) => d.path == doc.path);
    if (i < 0) return Component.fragment([]);
    final prev = i > 0 ? flat[i - 1] : null;
    final next = i < flat.length - 1 ? flat[i + 1] : null;
    return nav_(classes: 'pager', [
      if (prev != null)
        a(href: site.url(prev.route), classes: 'prev', [
          span(classes: 'label', [Component.text(t['previous']!)]),
          span(classes: 'title', [Component.text(label(prev))]),
        ])
      else
        span([]),
      if (next != null)
        a(href: site.url(next.route), classes: 'next', [
          span(classes: 'label', [Component.text(t['next']!)]),
          span(classes: 'title', [Component.text(label(next))]),
        ]),
    ]);
  }

  /// The footer of the home of a language: the fox and what Kitsune is, the
  /// columns of its Markdown (one per heading), and the license.
  Component _homeFooter(String lang, Component child, Map<String, String> t) {
    return footer(classes: 'home-footer', [
      div(classes: 'home-footer-inner', [
        div(classes: 'home-footer-brand', [
          img(src: site.url('logo-64.png'), alt: '', width: 48, height: 48),
          p(classes: 'name', [Component.text('Kitsune Architecture')]),
          p([Component.text(t['tagline']!)]),
        ]),
        div(classes: 'doc home-footer-links', [child]),
      ]),
      _footer(lang, null, t, inside: true),
    ]);
  }

  Component _footer(
    String? lang,
    DocPage? doc,
    Map<String, String> t, {
    bool inside = false,
  }) {
    // Inside the footer of a home page it is a line, not another footer.
    return (inside ? div.new : footer.new)(classes: 'footer', [
      if (doc != null)
        a(href: '$repoUrl/blob/main/docs/${doc.lang}/${doc.path}', [
          Component.text(t['editOnGitHub']!),
        ]),
      span([
        Component.text('Kitsune Architecture · '),
        // The license is the repository's (LICENSE): the site links to it
        // instead of naming it, so it cannot say a different one.
        a(href: '$repoUrl/blob/main/LICENSE', [
          Component.text(lang == 'en' ? 'license' : 'licencia'),
        ]),
      ]),
    ]);
  }

  Component _toc(Page page, Map<String, String> t) {
    final toc = page.data['toc'];
    if (toc is! TableOfContents || toc.entries.isEmpty) {
      return aside(classes: 'toc', []);
    }
    Iterable<Component> entries(List<TocEntry> list) sync* {
      for (final e in list) {
        yield li([
          a(href: '#${e.id}', [Component.text(e.text)]),
          if (e.children.isNotEmpty) ul([...entries(e.children)]),
        ]);
      }
    }

    return aside(classes: 'toc', [
      p(classes: 'toc-title', [Component.text(t['onThisPage']!)]),
      ul([...entries(toc.entries)]),
    ]);
  }
}

// `main` and `nav` are taken by Dart and by this file's imports.
Component main_(List<Component> children, {String? id}) =>
    Component.element(tag: 'main', id: id, children: children);

Component nav_(List<Component> children, {String? id, String? classes}) =>
    Component.element(tag: 'nav', id: id, classes: classes, children: children);
