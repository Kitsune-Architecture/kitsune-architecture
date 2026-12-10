/// What the site does to each page after the Markdown is parsed: the ids
/// of its headings, its links and images, the titles of its alerts, the
/// colours of its Dart code and the map of the data flow (`flowmap.dart`).
library;

import 'package:docs_check/docs_check.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:path/path.dart' as p;
import 'package:syntax_highlight_lite/syntax_highlight_lite.dart' as hl;

import 'flowmap.dart';
import 'site.dart';

/// Where a page comes from: its language and its path inside it.
(String lang, String path) sourceOf(Page page) {
  final parts = p.posix.split(page.path.replaceAll(r'\', '/'));
  return (parts.first, p.posix.joinAll(parts.skip(1)));
}

final class DocsExtension implements PageExtension {
  DocsExtension(this.site);

  final Site site;

  hl.HighlighterTheme? _theme;

  @override
  Future<List<Node>> apply(Page page, List<Node> nodes) async {
    final (lang, path) = sourceOf(page);
    if (_theme == null) {
      await hl.Highlighter.initialize(['dart']);
      _theme = await hl.HighlighterTheme.loadDarkTheme();
    }
    final slugs = MarkdownDoc.parse(page.content).headings
        .map((h) => h.slug)
        .toList();
    final headings = <ElementNode>[];
    _collectHeadings(nodes, headings);
    final useSlugs = slugs.length == headings.length;
    final seen = <String, int>{};
    var i = 0;
    String idFor(ElementNode h) {
      if (useSlugs) return slugs[i++];
      final base = githubSlug(h.innerText);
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
        ],
      );
    }
    // The static diagram of the data flow: on the site, the map in its place.
    if (n
        case ElementNode(
          tag: 'p',
          children: [ElementNode(tag: 'img', :final attributes)],
        )
        when isDataFlowDiagram(site, lang, path, attributes['src'] ?? '')) {
      return TextNode(dataFlowMap(site, lang), raw: true);
    }
    final attrs = {...n.attributes};
    if (n.tag == 'a' && attrs['href'] != null) {
      attrs['href'] = resolveLink(site, lang, path, attrs['href']!);
      if (attrs['href']!.startsWith('http')) {
        attrs['rel'] = 'noopener';
      }
    }
    if (n.tag == 'img' && attrs['src'] != null) {
      attrs['src'] = resolveLink(site, lang, path, attrs['src']!);
      attrs['loading'] ??= 'lazy';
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

/// Where a link or image of `docs/<lang>/<path>` goes on the site.
///
/// - `x.md#a` → the route of x, with the base in front: `/base/es/spec/x/#a`;
/// - a file inside `docs/` (an image) → the same path on the site;
/// - a file outside `docs/` → the file on GitHub;
/// - `#a`, `http…`, `mailto:` → as they are.
String resolveLink(Site site, String lang, String path, String target) {
  if (target.startsWith('#') ||
      RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(target)) {
    return target;
  }
  final hash = target.indexOf('#');
  final file = hash < 0 ? target : target.substring(0, hash);
  final fragment = hash < 0 ? '' : target.substring(hash);
  if (file.isEmpty) return target;
  // Relative to docs/: `es/spec/07-rules.md`.
  final inDocs = p.posix.normalize(
    p.posix.join(p.posix.dirname('$lang/$path'), Uri.decodeFull(file)),
  );
  if (inDocs.startsWith('..')) {
    final inRepo = p.posix.normalize('docs/$inDocs');
    return '$repoUrl/blob/main/$inRepo$fragment';
  }
  final parts = inDocs.split('/');
  // A Markdown file that is a page goes to the page; any other (a
  // generated `kitsune-rules.md`) is served as it is.
  if (inDocs.endsWith('.md') &&
      parts.length > 1 &&
      site.page(parts.first, parts.skip(1).join('/')) != null) {
    return site.url(routeOf(parts.first, parts.skip(1).join('/'))) + fragment;
  }
  // A folder keeps its slash: `es/` is the home of a language.
  final slash = file.endsWith('/') ? '/' : '';
  return site.url(inDocs) + slash + fragment;
}
