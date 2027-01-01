/// What the site does to each page after the Markdown is parsed: the ids
/// of its headings, its links and images, the titles of its alerts, the
/// colours of its Dart code and the map of the data flow (the journey map, a shared component).
library;

import 'package:jaspr_content/jaspr_content.dart';
import 'package:path/path.dart' as p;
import 'package:syntax_highlight_lite/syntax_highlight_lite.dart' as hl;

import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// Where a page comes from: its language and its path inside it.
(String lang, String path) sourceOf(Page page) {
  final parts = p.posix.split(page.path.replaceAll(r'\', '/'));
  return (parts.first, p.posix.joinAll(parts.skip(1)));
}

final class ExtensionRouterApp implements PageExtension {
  ExtensionRouterApp(this.site);

  final SiteLogicShared site;

  hl.HighlighterTheme? _theme;

  @override
  Future<List<Node>> apply(Page page, List<Node> nodes) async {
    final (lang, path) = sourceOf(page);
    if (_theme == null) {
      await hl.Highlighter.initialize(['dart']);
      _theme = await hl.HighlighterTheme.loadDarkTheme();
    }
    // The anchors of a page of the content come from core/ with the page;
    // a page written in code (a home) has none, and its headings get the
    // same anchor GitHub would give them.
    final slugs = [...?site.page(lang, path)?.headings.map((h) => h.slug)];
    final headings = <ElementNode>[];
    _collectHeadings(nodes, headings);
    final useSlugs = slugs.length == headings.length;
    final seen = <String, int>{};
    var i = 0;
    String idFor(ElementNode h) {
      if (useSlugs) return slugs[i++];
      final base = anchorOf(h.innerText);
      final n = seen[base];
      seen[base] = (n ?? -1) + 1;
      return n == null ? base : '$base-${n + 1}';
    }

    return _walk(
      nodes,
      (node) {
        if (_isHeading(node.tag)) {
          return ElementNode(node.tag, {
            ...node.attributes,
            'id': idFor(node),
          }, node.children);
        }
        return node;
      },
      lang,
      path,
    );
  }

  static bool _isHeading(String tag) => RegExp(r'^h[1-6]$').hasMatch(tag);

  static void _collectHeadings(List<Node> nodes, List<ElementNode> out) {
    for (final n in nodes) {
      if (n is! ElementNode) continue;
      if (_isHeading(n.tag)) {
        out.add(n);
      } else if (n.children != null) {
        _collectHeadings(n.children!, out);
      }
    }
  }

  List<Node> _walk(
    List<Node> nodes,
    ElementNode Function(ElementNode) onHeading,
    String lang,
    String path,
  ) {
    return [
      for (final n in nodes)
        if (n is ElementNode)
          _element(onHeading(n), onHeading, lang, path)
        else
          n,
    ];
  }

  Node _element(
    ElementNode n,
    ElementNode Function(ElementNode) onHeading,
    String lang,
    String path,
  ) {
    // Dart code: coloured here, so the page needs no script for it.
    if (n case ElementNode(
      tag: 'pre',
      children: [ElementNode(tag: 'code', :final attributes) && final c],
    )) {
      final language = attributes['class']?.replaceFirst('language-', '');
      return ElementNode(
        'pre',
        {...n.attributes, 'data-lang': ?language},
        [
          if (language == 'dart')
            ElementNode('code', attributes, [_highlight(c.innerText)])
          else
            c,
          // The button that copies it, in the browser.
          ComponentNode(
            CopyComponentShared(
              text: c.innerText,
              copy: texts[lang]!['copy']!,
              copied: texts[lang]!['copied']!,
            ),
          ),
        ],
      );
    }
    // The static diagram of the data flow: on the site, the map in its place.
    if (n case ElementNode(
      tag: 'p',
      children: [ElementNode(tag: 'img', :final attributes)],
    )) {
      final map = _journeyMapFor(site, lang, path, attributes['src'] ?? '');
      if (map != null) {
        return ComponentNode(JourneyMapComponentShared(texts: map));
      }
    }
    final attrs = {...n.attributes};
    if (n.tag == 'a' && attrs['href'] != null) {
      attrs['href'] = site.resolveLink(lang, path, attrs['href']!);
      if (attrs['href']!.startsWith('http')) {
        attrs['rel'] = 'noopener';
      }
    }
    if (n.tag == 'img' && attrs['src'] != null) {
      attrs['src'] = site.resolveLink(lang, path, attrs['src']!);
      attrs['loading'] ??= 'lazy';
      // The parser gives the description escaped, and Jaspr escapes it again.
      attrs['alt'] = (attrs['alt'] ?? '')
          .replaceAll('&quot;', '"')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&amp;', '&');
    }
    // `> [!NOTE]` and the others: the title in the page's language.
    if (n.tag == 'div' &&
        (attrs['class'] ?? '').contains('markdown-alert') &&
        n.children != null) {
      final kind = RegExp(
        r'markdown-alert-(note|tip|important|warning|caution)',
      ).firstMatch(attrs['class']!)?.group(1);
      return ElementNode(n.tag, attrs, [
        for (final c in n.children!)
          if (c is ElementNode &&
              (c.attributes['class'] ?? '').contains('markdown-alert-title'))
            ElementNode('p', c.attributes, [
              TextNode(texts[lang]![kind?.toUpperCase() ?? ''] ?? c.innerText),
            ])
          else if (c is ElementNode)
            _element(onHeading(c), onHeading, lang, path)
          else
            c,
      ]);
    }
    return ElementNode(
      n.tag,
      attrs,
      n.children == null ? null : _walk(n.children!, onHeading, lang, path),
    );
  }

  Node _highlight(String source) {
    final span = hl.Highlighter(language: 'dart', theme: _theme!).highlight(
      source.endsWith('\n') ? source.substring(0, source.length - 1) : source,
    );
    return _span(span);
  }

  Node _span(hl.TextSpan s) {
    final style = s.style;
    final children = <Node>[
      if (s.text != null) TextNode(s.text!),
      for (final c in s.children) _span(c),
    ];
    if (style == null) {
      return children.length == 1
          ? children.single
          : ElementNode('span', {}, children);
    }
    final rgb = (style.foreground.argb & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0');
    return ElementNode('span', {
      'style': [
        'color:#$rgb',
        if (style.bold) 'font-weight:bold',
        if (style.italic) 'font-style:italic',
      ].join(';'),
    }, children);
  }
}

/// The journey map that takes the place of the diagram of the data flow, as
/// `<lang>/<path>` of the content resolves it: the current version and a
/// draft show the one of the welcome page. An archived version keeps its
/// diagram.
TextsJourneyMapShared? _journeyMapFor(
  SiteLogicShared site,
  String lang,
  String path,
  String src,
) {
  if (!src.endsWith('diagrams/data-flow.svg')) return null;
  for (final v in site.specs) {
    if (site.statusOf(v) != 'archived' && path.startsWith('${v.path}/')) {
      return journeyMapTexts[lang];
    }
  }
  return null;
}
