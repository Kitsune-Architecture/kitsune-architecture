import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/sidebar/container/panel_sub_view_sidebar_doc_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// The pages of the version, by group, with the current one marked. What it
/// shows is decided here, while generating; its panel opens and closes in
/// the browser.
class SidebarViewDocDocs extends StatelessComponent {
  const SidebarViewDocDocs({
    required this.site,
    required this.groups,
    this.doc,
    super.key,
  });

  final SiteLogicShared site;

  /// The sidebar of the page, by group.
  final List<GroupNavSiteShared> groups;
  final PageDocsDataRule? doc;

  @override
  Component build(BuildContext context) {
    LinkSidebarDocDocs link(GroupNavSiteShared g, PageDocsDataRule d) =>
        LinkSidebarDocDocs(
          label: g.labelOf(site, d),
          href: site.url(site.routeOfPage(d)),
          active: d.path == doc?.path,
        );
    return PanelSubViewSidebarDocDocs(
      groups: [
        for (final g in groups)
          if (g.pages.isNotEmpty)
            GroupSidebarDocDocs(
              title: g.title,
              subtitles: g.parts.isEmpty
                  ? const [null]
                  : [for (final (subtitle, _) in g.parts) subtitle],
              parts: g.parts.isEmpty
                  ? [
                      [for (final d in g.pages) link(g, d)],
                    ]
                  : [
                      for (final (_, pages) in g.parts)
                        [for (final d in pages) link(g, d)],
                    ],
            ),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.sidebar-view-doc-docs').styles(
      raw: {
        'position': 'sticky',
        'top': StylesConstantConfig.topbar,
        'align-self': 'start',
        'max-height': 'calc(100vh - ${StylesConstantConfig.topbar})',
        'overflow-y': 'auto',
        'padding': '1.5rem 1rem 3rem',
        'font-size': '0.875rem',
      },
    ),
    css(
      '.sidebar-view-doc-docs',
    ).styles(raw: {'border-right': '1px solid ${StylesConstantConfig.line}'}),
    css('.sidebar-view-doc-docs .sidebar-view-doc-docs__group')
        .styles(raw: {'margin-bottom': '1.25rem'}),
    css('.sidebar-view-doc-docs .sidebar-view-doc-docs__title').styles(
      raw: {
        'margin': '0 0 0.35rem',
        'font-size': '0.75rem',
        'font-weight': '700',
        'letter-spacing': '0.04em',
        'text-transform': 'uppercase',
        'color': StylesConstantConfig.fgFaint,
      },
    ),
    css('.sidebar-view-doc-docs .sidebar-view-doc-docs__subtitle').styles(
      raw: {
        'margin': '0.5rem 0 0.2rem 0.6rem',
        'font-size': '0.8rem',
        'font-weight': '600',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css('.sidebar-view-doc-docs ul')
        .styles(raw: {'list-style': 'none', 'margin': '0', 'padding': '0'}),
    css('.sidebar-view-doc-docs a').styles(
      raw: {
        'display': 'block',
        'padding': '0.25rem 0.6rem',
        'border-radius': '6px',
        'color': StylesConstantConfig.fgSoft,
        'text-decoration': 'none',
        'line-height': '1.4',
      },
    ),
    css('.sidebar-view-doc-docs a:hover').styles(
      raw: {
        'color': StylesConstantConfig.fg,
        'background': StylesConstantConfig.bgSoft,
      },
    ),
    css('.sidebar-view-doc-docs a.is-active').styles(
      raw: {
        'color': StylesConstantConfig.accent,
        'background': StylesConstantConfig.accentSoft,
        'font-weight': '600',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.sidebar-view-doc-docs').styles(
        raw: {
          'position': 'fixed',
          'top': StylesConstantConfig.topbar,
          'left': '0',
          'bottom': '0',
          'width': 'min(20rem, 85vw)',
          'max-height': 'none',
          'z-index': '15',
          'background': StylesConstantConfig.bg,
          'transform': 'translateX(-100%)',
          'transition': 'transform 0.2s',
          'box-shadow': '0 0 32px rgb(0 0 0 / 0.25)',
        },
      ),
      css('.sidebar-view-doc-docs.is-open').styles(raw: {'transform': 'none'}),
    ]),
    css.media(MediaQuery.raw('print'), [
      css('.sidebar-view-doc-docs').styles(raw: {'display': 'none'}),
    ]),
  ];
}
