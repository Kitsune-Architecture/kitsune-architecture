import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';

/// A page of the content, rendered from its Markdown: its headings, its
/// code, its tables and its alerts.
class ContentComponentShared extends StatelessComponent {
  const ContentComponentShared({
    required this.child,
    this.classes,
    this.article = true,
    super.key,
  });

  /// The Markdown, rendered.
  final Component child;

  /// The class of whoever places it, to give it its place.
  final String? classes;

  /// An `article`, or a `div` when it is part of something else (the
  /// footer of a home page).
  final bool article;

  @override
  Component build(BuildContext context) {
    final c = 'content-component-shared${classes == null ? '' : ' $classes'}';
    return article
        ? .element(tag: 'article', classes: c, children: [child])
        : div(classes: c, [child]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.content-component-shared').styles(raw: {'max-width': '48rem'}),
    css(
      '.content-component-shared h1, .content-component-shared h2, .content-component-shared h3, .content-component-shared h4',
    ).styles(
      raw: {
        'line-height': '1.25',
        'scroll-margin-top': 'calc(${StylesConstantConfig.topbar} + 1rem)',
      },
    ),
    css('.content-component-shared h1').styles(
      raw: {
        'font-size': '2.1rem',
        'margin': '0.5rem 0 1.25rem',
        'letter-spacing': '-0.01em',
      },
    ),
    css('.content-component-shared h2').styles(
      raw: {
        'font-size': '1.5rem',
        'margin': '2.5rem 0 1rem',
        'padding-bottom': '0.3rem',
        'border-bottom': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.content-component-shared h3')
        .styles(raw: {'font-size': '1.2rem', 'margin': '2rem 0 0.75rem'}),
    css('.content-component-shared h4')
        .styles(raw: {'font-size': '1rem', 'margin': '1.5rem 0 0.5rem'}),
    css('.content-component-shared :is(h1, h2, h3, h4) .anchor').styles(
      raw: {
        'margin-left': '0.4rem',
        'opacity': '0',
        'color': StylesConstantConfig.fgFaint,
        'text-decoration': 'none',
      },
    ),
    css('.content-component-shared :is(h1, h2, h3, h4):hover .anchor')
        .styles(raw: {'opacity': '1'}),
    css('.content-component-shared img').styles(
      raw: {
        'display': 'block',
        'max-width': '100%',
        'max-height': '34rem',
        'width': 'auto',
        'height': 'auto',
        'margin': '1rem auto',
        'border-radius': '8px',
        'border': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.content-component-shared hr').styles(
      raw: {
        'border': '0',
        'border-top': '1px solid ${StylesConstantConfig.line}',
        'margin': '2rem 0',
      },
    ),
    css('.content-component-shared li').styles(raw: {'margin': '0.2rem 0'}),
    css('.content-component-shared blockquote').styles(
      raw: {
        'margin': '1rem 0',
        'padding': '0 1rem',
        'color': StylesConstantConfig.fgSoft,
        'border-left': '3px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.content-component-shared code').styles(
      raw: {
        'font': '0.85em/1.5 ${StylesConstantConfig.mono}',
        'background': StylesConstantConfig.bgSoft,
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '5px',
        'padding': '0.1em 0.35em',
      },
    ),
    css('.content-component-shared pre').styles(
      raw: {
        'position': 'relative',
        'margin': '1.25rem 0',
        'padding': '1rem 1.1rem',
        'overflow-x': 'auto',
        'border-radius': '8px',
        'background': StylesConstantConfig.bgCode,
        'color': '#d4d4d4',
        'border': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.content-component-shared pre code').styles(
      raw: {
        'display': 'block',
        'padding': '0',
        'background': 'none',
        'border': '0',
        'color': 'inherit',
        'font-size': '0.82rem',
        'line-height': '1.6',
        'white-space': 'pre',
      },
    ),
    css('.content-component-shared pre .copy-component-shared').styles(
      raw: {
        'position': 'absolute',
        'top': '0.5rem',
        'right': '0.5rem',
        'padding': '0.2rem 0.55rem',
        'font': '0.75rem ${StylesConstantConfig.sans}',
        'color': '#d4d4d4',
        'background': '#2d2d2d',
        'border': '1px solid #444',
        'border-radius': '5px',
        'cursor': 'pointer',
        'opacity': '0',
        'transition': 'opacity 0.15s',
      },
    ),
    css(
      '.content-component-shared pre:hover .copy-component-shared, .content-component-shared pre .copy-component-shared:focus',
    ).styles(raw: {'opacity': '1'}),
    css('.content-component-shared table').styles(
      raw: {
        'display': 'block',
        'overflow-x': 'auto',
        'border-collapse': 'collapse',
        'margin': '1.25rem 0',
        'font-size': '0.9rem',
      },
    ),
    css('.content-component-shared th, .content-component-shared td').styles(
      raw: {
        'border': '1px solid ${StylesConstantConfig.line}',
        'padding': '0.45rem 0.75rem',
        'text-align': 'left',
        'vertical-align': 'top',
      },
    ),
    css('.content-component-shared th')
        .styles(raw: {'background': StylesConstantConfig.bgSoft}),
    css('.content-component-shared td code, .content-component-shared th code')
        .styles(raw: {'white-space': 'normal'}),
    css('.content-component-shared .markdown-alert').styles(
      raw: {
        'margin': '1.25rem 0',
        'padding': '0.6rem 1rem',
        'border-left': '4px solid ${StylesConstantConfig.note}',
        'border-radius': '0 8px 8px 0',
        'background': StylesConstantConfig.bgSoft,
      },
    ),
    css('.content-component-shared .markdown-alert > :last-child')
        .styles(raw: {'margin-bottom': '0.25rem'}),
    css('.content-component-shared .markdown-alert-title').styles(
      raw: {
        'margin': '0.2rem 0 0.4rem',
        'font-weight': '700',
        'color': StylesConstantConfig.note,
      },
    ),
    css('.content-component-shared .markdown-alert-tip')
        .styles(raw: {'border-color': StylesConstantConfig.tip}),
    css('.content-component-shared .markdown-alert-tip .markdown-alert-title')
        .styles(raw: {'color': StylesConstantConfig.tip}),
    css('.content-component-shared .markdown-alert-important')
        .styles(raw: {'border-color': StylesConstantConfig.important}),
    css(
      '.content-component-shared .markdown-alert-important .markdown-alert-title',
    ).styles(raw: {'color': StylesConstantConfig.important}),
    css('.content-component-shared .markdown-alert-warning')
        .styles(raw: {'border-color': StylesConstantConfig.warning}),
    css(
      '.content-component-shared .markdown-alert-warning .markdown-alert-title',
    ).styles(raw: {'color': StylesConstantConfig.warning}),
    css('.content-component-shared .markdown-alert-caution')
        .styles(raw: {'border-color': StylesConstantConfig.caution}),
    css(
      '.content-component-shared .markdown-alert-caution .markdown-alert-title',
    ).styles(raw: {'color': StylesConstantConfig.caution}),
    // The rules' anchors (`<a id="r1">`) sit in a paragraph of their own.
    css('.content-component-shared p:has(> a[id]:only-child:empty)')
        .styles(raw: {'margin': '0'}),
    css.media(MediaQuery.raw('print'), [
      css('.content-component-shared pre')
          .styles(raw: {'white-space': 'pre-wrap'}),
    ]),
    css.media(MediaQuery.raw('print'), [
      css('.content-component-shared pre .copy-component-shared')
          .styles(raw: {'display': 'none'}),
    ]),
  ];
}
