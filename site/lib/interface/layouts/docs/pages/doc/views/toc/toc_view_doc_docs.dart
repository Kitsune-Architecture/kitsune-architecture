import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart'
    show TableOfContents, TocEntry;
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/toc/entries/entries_toc_doc_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// The headings of the page, to jump to them.
class TocViewDocDocs extends StatelessComponent {
  const TocViewDocDocs({required this.lang, this.toc, super.key});

  final String lang;

  /// The headings, as `jaspr_content` collects them.
  final TableOfContents? toc;

  @override
  Component build(BuildContext context) {
    List<LinkEntriesTocDocDocs> entries(List<TocEntry> list) => [
      for (final e in list)
        LinkEntriesTocDocDocs(
          id: e.id,
          text: e.text,
          children: entries(e.children),
        ),
    ];
    return EntriesTocDocDocs(
      title: texts[lang]!['onThisPage']!,
      entries: entries(toc?.entries ?? const []),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.toc-view-doc-docs').styles(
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
    css('.toc-view-doc-docs .toc-view-doc-docs__title').styles(
      raw: {
        'margin': '0 0 0.5rem',
        'font-weight': '650',
        'color': StylesConstantConfig.fg,
      },
    ),
    css('.toc-view-doc-docs ul')
        .styles(raw: {'list-style': 'none', 'margin': '0', 'padding': '0'}),
    css('.toc-view-doc-docs ul ul').styles(raw: {'padding-left': '0.8rem'}),
    css('.toc-view-doc-docs a').styles(
      raw: {
        'display': 'block',
        'padding': '0.2rem 0',
        'color': StylesConstantConfig.fgFaint,
        'text-decoration': 'none',
        'line-height': '1.35',
      },
    ),
    css('.toc-view-doc-docs a:hover, .toc-view-doc-docs a.is-active')
        .styles(raw: {'color': StylesConstantConfig.accent}),
    css.media(MediaQuery.raw(StylesConstantConfig.wide), [
      css('.toc-view-doc-docs').styles(raw: {'display': 'none'}),
    ]),
    css.media(MediaQuery.raw('print'), [
      css('.toc-view-doc-docs').styles(raw: {'display': 'none'}),
    ]),
  ];
}
