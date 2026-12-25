import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// The page before and the page after, in the order of the sidebar.
class PagerViewDocDocs extends StatelessComponent {
  const PagerViewDocDocs({
    required this.site,
    required this.groups,
    required this.doc,
    super.key,
  });

  final SiteLogicShared site;

  /// The sidebar of the page, by group.
  final List<GroupNavSiteShared> groups;
  final PageDocsDataRule doc;

  @override
  Component build(BuildContext context) {
    final t = texts[doc.lang]!;
    final flat = SiteLogicShared.readingOrder(groups);
    String label(PageDocsDataRule d) =>
        groups.firstWhere((g) => g.pages.contains(d)).labelOf(site, d);
    final i = flat.indexWhere((d) => d.path == doc.path);
    if (i < 0) return .empty();
    final prev = i > 0 ? flat[i - 1] : null;
    final next = i < flat.length - 1 ? flat[i + 1] : null;
    return nav(classes: 'pager-view-doc-docs', [
      if (prev != null)
        a(
          href: site.url(site.routeOfPage(prev)),
          classes: 'pager-view-doc-docs__prev',
          [
            span(classes: 'pager-view-doc-docs__label', [
              .text(t['previous']!),
            ]),
            span(classes: 'pager-view-doc-docs__title', [.text(label(prev))]),
          ],
        )
      else
        span([]),
      if (next != null)
        a(
          href: site.url(site.routeOfPage(next)),
          classes: 'pager-view-doc-docs__next',
          [
            span(classes: 'pager-view-doc-docs__label', [.text(t['next']!)]),
            span(classes: 'pager-view-doc-docs__title', [.text(label(next))]),
          ],
        ),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.pager-view-doc-docs').styles(
      raw: {
        'display': 'grid',
        'grid-template-columns': '1fr 1fr',
        'gap': '1rem',
        'max-width': '48rem',
        'margin-top': '3rem',
      },
    ),
    css('.pager-view-doc-docs a').styles(
      raw: {
        'display': 'block',
        'padding': '0.75rem 1rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '8px',
        'text-decoration': 'none',
      },
    ),
    css('.pager-view-doc-docs a:hover')
        .styles(raw: {'border-color': StylesConstantConfig.accent}),
    css('.pager-view-doc-docs .pager-view-doc-docs__next')
        .styles(raw: {'text-align': 'right', 'grid-column': '2'}),
    css('.pager-view-doc-docs .pager-view-doc-docs__label').styles(
      raw: {
        'display': 'block',
        'font-size': '0.8rem',
        'color': StylesConstantConfig.fgFaint,
      },
    ),
    css('.pager-view-doc-docs .pager-view-doc-docs__title').styles(
      raw: {
        'display': 'block',
        'color': StylesConstantConfig.fg,
        'font-weight': '600',
      },
    ),
    css.media(MediaQuery.raw('print'), [
      css('.pager-view-doc-docs').styles(raw: {'display': 'none'}),
    ]),
  ];
}
