/// What the site serves besides its pages. `tool/after_build.dart` writes
/// it into `build/jaspr` once `jaspr build` is done:
///
/// - the Markdown and the images of `docs/`, at the same paths;
/// - `<lang>/<version>/kitsune-rules.md`, the rules of each version in one
///   file, taken from their definitions (`<a id="rN">` + `### RN · …`);
/// - `llms.txt` and `llms-full.txt`, for language models;
/// - `<lang>/search.json`, what the search box looks in;
/// - `downloads/`: the docs of each language in a zip and the current spec
///   in a single HTML file. They are not versioned in git (R-11): CI makes
///   them for the site and attaches them to each release.
library;

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:docs_check/docs_check.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:path/path.dart' as p;
import 'package:syntax_highlight_lite/syntax_highlight_lite.dart' as hl;

import 'site.dart';

final class Outputs {
  Outputs(this.site, this.out, {this.siteUrl});

  final Site site;

  /// `build/jaspr`.
  final String out;

  /// Where the site is published, ending in `/`
  /// (`https://<owner>.github.io/<repo>/`). Files that are read away from
  /// the site (`llms.txt`, the downloads) link to it. Without it, they link
  /// to the files on GitHub.
  final String? siteUrl;

  Future<void> writeAll() async {
    cleanBuild();
    copyDocs();
    for (final lang in Site.languages) {
      for (final v in site.specs.where((v) => v.isIn(lang))) {
        _write('$lang/${v.path}/kitsune-rules.md', rulesFile(lang, v));
      }
      _write('$lang/search.json', jsonEncode(searchIndex(lang)));
      _writeBytes('downloads/kitsune-docs-$lang.zip', docsZip(lang));
      _write('downloads/kitsune-spec-$lang.html', await singleHtml(lang));
    }
    // GitHub Pages answers a missing page with 404.html: the landing page,
    // whose links work from any path because they start with the base.
    final landing = File(p.join(out, 'index.html'));
    if (landing.existsSync()) landing.copySync(p.join(out, '404.html'));
    _write('llms.txt', llmsTxt());
    _write('llms-full.txt', llmsFull());
  }

  void _write(String path, String text) {
    final f = File(p.join(out, path))..createSync(recursive: true);
    f.writeAsStringSync(text);
  }

  void _writeBytes(String path, List<int> bytes) {
    final f = File(p.join(out, path))..createSync(recursive: true);
    f.writeAsBytesSync(bytes);
  }

  /// `jaspr build` leaves the files of its web build in the output; the
  /// site has no Dart in the browser, so they are not needed.
  void cleanBuild() {
    for (final name in ['packages', '.dart_tool']) {
      final d = Directory(p.join(out, name));
      if (d.existsSync()) d.deleteSync(recursive: true);
    }
    final m = File(p.join(out, '.build.manifest'));
    if (m.existsSync()) m.deleteSync();
  }

  /// The files of `docs/` that a reader can open: Markdown and images.
  List<String> _docFiles(String lang) => [
    for (final f in site.repo.filesUnder(p.join(site.repo.docsDir, lang)))
      if (!f.endsWith('MANIFEST.sha256') && !f.endsWith('manifest.json')) f,
  ];

  void copyDocs() {
    for (final lang in Site.languages) {
      for (final f in _docFiles(lang)) {
        final to = File(p.join(out, lang, f))..createSync(recursive: true);
        File(p.join(site.repo.docsDir, lang, f)).copySync(to.path);
      }
    }
  }

  // -------------------------------------------------------------------------
  // Links for files read away from the site

  /// A page of the site, as a full URL when [siteUrl] is known.
  String pageUrl(String route) =>
      siteUrl == null ? site.url(route) : siteUrl! + route.substring(1);

  /// The Markdown of a page: on the site when [siteUrl] is known, else on
  /// GitHub.
  String markdownUrl(String lang, String path) => siteUrl == null
      ? '$repoUrl/blob/main/docs/$lang/$path'
      : '$siteUrl$lang/$path';

  /// A link written in `docs/<lang>/<from>`, for a file read away from the
  /// site.
  String absoluteLink(String lang, String from, String target) {
    if (target.startsWith('#')) {
      return pageUrl(routeOf(lang, from)) + target;
    }
    if (RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(target)) {
      return target;
    }
    final hash = target.indexOf('#');
    final file = hash < 0 ? target : target.substring(0, hash);
    final fragment = hash < 0 ? '' : target.substring(hash);
    final inDocs = p.posix.normalize(
      p.posix.join(p.posix.dirname('$lang/$from'), Uri.decodeFull(file)),
    );
    if (inDocs.startsWith('..')) {
      return '$repoUrl/blob/main/${p.posix.normalize('docs/$inDocs')}$fragment';
    }
    final parts = inDocs.split('/');
    if (inDocs.endsWith('.md')) {
      return pageUrl(routeOf(parts.first, parts.skip(1).join('/'))) + fragment;
    }
    return siteUrl == null
        ? '$repoUrl/blob/main/docs/$inDocs'
        : '$siteUrl$inDocs';
  }

  /// Rewrites the Markdown links of [text] with [absoluteLink].
  String absoluteLinks(String lang, String from, String text) =>
      text.replaceAllMapped(
        RegExp(r'(!?\[(?:[^\[\]]|\[[^\]]*\])*\])\(\s*<?([^)\s>]+)>?\)'),
        (m) => '${m.group(1)}(${absoluteLink(lang, from, m.group(2)!)})',
      );

  // -------------------------------------------------------------------------
  // kitsune-rules.md

  /// The rules of [v] in [lang], in one file, taken from where each one is
  /// defined: from its `<a id="rN">` to the next rule or heading.
  String rulesFile(String lang, SpecVersion v) {
    final es = lang == 'es';
    final rules = rulesOf(lang, v);
    final b = StringBuffer();
    b.writeln(
      es
          ? '# Kitsune Architecture ${v.version} · Reglas'
          : '# Kitsune Architecture ${v.version} · Rules',
    );
    b.writeln();
    b.writeln(
      es
          ? '<!-- Generado a partir de docs/$lang/${v.path}/ por site/tool/after_build.dart. No se edita a mano. -->'
          : '<!-- Generated from docs/$lang/${v.path}/ by site/tool/after_build.dart. Not edited by hand. -->',
    );
    b.writeln();
    b.writeln(
      es
          ? 'Las ${rules.length} reglas de la versión ${v.version} (${site.statusOf(v) == 'current' ? 'la actual' : texts[lang]![site.statusOf(v)]}), con su identificador, tal como las define la especificación. Cada regla enlaza a su definición, donde está su contexto.'
          : 'The ${rules.length} rules of version ${v.version} (${site.statusOf(v) == 'current' ? 'the current one' : texts[lang]![site.statusOf(v)]}), with their ids, as the specification defines them. Each rule links to its definition, where its context is.',
    );
    String? section;
    for (final r in rules) {
      if (r.section != section) {
        section = r.section;
        b.writeln();
        b.writeln('## $section');
      }
      b.writeln();
      b.writeln('### ${r.title}');
      b.writeln();
      b.writeln(
        es
            ? '[Definición](${pageUrl(routeOf(lang, r.file))}#r${r.number})'
            : '[Definition](${pageUrl(routeOf(lang, r.file))}#r${r.number})',
      );
      if (r.body.isNotEmpty) {
        b.writeln();
        b.writeln(absoluteLinks(lang, r.file, r.body));
      }
    }
    return b.toString();
  }

  List<Rule> rulesOf(String lang, SpecVersion v) {
    final out = <Rule>[];
    final files = site.repo.markdownOf(lang);
    for (final path in files.keys.where((f) => p.posix.isWithin(v.path, f))) {
      final doc = site.repo.doc(files[path]!);
      final lines = doc.raw.split('\n');
      final ids = [
        for (final (id, line) in doc.htmlIds)
          if (RegExp(r'^r(\d+)$').firstMatch(id) case final m?)
            (int.parse(m.group(1)!), line),
      ];
      for (final (i, (n, line)) in ids.indexed) {
        final heading = doc.headings.where((h) => h.line > line).firstOrNull;
        if (heading == null) continue;
        final section = doc.headings
            .where((h) => h.line < line && h.level == 2)
            .lastOrNull;
        final nextId = i + 1 < ids.length ? ids[i + 1].$2 : lines.length + 1;
        final nextHeading =
            doc.headings
                .where((h) => h.line > heading.line && h.level <= heading.level)
                .firstOrNull
                ?.line ??
            lines.length + 1;
        final end = nextId < nextHeading ? nextId : nextHeading;
        final body = lines
            .sublist(heading.line, end - 1)
            .join('\n')
            .replaceAll(RegExp(r'(\n\s*)*(\n---\s*)?(\n\s*)*$'), '')
            .trim();
        out.add(Rule(n, heading.text, section?.text ?? '', path, body));
      }
    }
    return out..sort((a, b) => a.number.compareTo(b.number));
  }

  // -------------------------------------------------------------------------
  // llms.txt

  String llmsTxt() {
    final current = site.current;
    final b = StringBuffer();
    b.writeln('# Kitsune Architecture');
    b.writeln();
    b.writeln(
      '> Kitsune is a structural organization architecture for software projects. It defines precisely where each element of the system lives, what responsibility it has, and how it relates to the others, independently of the language, framework, or technology used. The current version is ${current.version}.',
    );
    b.writeln();
    b.writeln(
      'Every page is Markdown. Spanish is the source and English its translation; both say the same. The rules have stable ids (R1, R2…): cite them by id. `kitsune-rules.md` has every rule of a version in one file.',
    );
    for (final lang in ['en', 'es']) {
      final name = lang == 'en' ? 'English' : 'Spanish, the source';
      b.writeln();
      b.writeln('## Specification ${current.version} ($name)');
      b.writeln();
      for (final d in _ordered(lang, current.path)) {
        b.writeln('- [${d.title}](${markdownUrl(lang, d.path)})');
      }
      b.writeln(
        '- [Rules ${current.version}, in one file](${siteUrl == null ? site.url('$lang/${current.path}/kitsune-rules.md') : '$siteUrl$lang/${current.path}/kitsune-rules.md'})',
      );
      b.writeln();
      b.writeln('## Implementing it ($name)');
      b.writeln();
      for (final folder in [
        'implementations/flutter',
        'guides',
        'agents',
        'migration',
      ]) {
        for (final d in _ordered(lang, folder)) {
          b.writeln('- [${d.title}](${markdownUrl(lang, d.path)})');
        }
      }
    }
    final older = [
      for (final v in site.specs)
        if (v.version != current.version) v,
    ];
    if (older.isNotEmpty) {
      b.writeln();
      b.writeln('## Optional');
      b.writeln();
      for (final v in older) {
        for (final lang in ['en', 'es'].where(v.isIn)) {
          b.writeln(
            '- [Specification ${v.version}, ${site.statusOf(v)} ($lang)](${markdownUrl(lang, '${v.path}/index.md')})',
          );
        }
      }
    }
    return b.toString();
  }

  /// The current spec in English, whole, for a model that reads one file.
  String llmsFull() {
    final current = site.current;
    final b = StringBuffer()
      ..writeln('# Kitsune Architecture ${current.version}')
      ..writeln()
      ..writeln(
        '> The whole specification, in English, in one file. Spanish is the source; this is its translation. Links point to the site.',
      );
    for (final d in _ordered('en', current.path)) {
      final doc = site.repo.doc(d.file);
      b
        ..writeln()
        ..writeln('<!-- ${d.path} -->')
        ..writeln()
        ..writeln(absoluteLinks('en', d.path, doc.body.trim()));
    }
    return b.toString();
  }

  /// The pages under [folder], in the order of the sidebar.
  List<DocPage> _ordered(String lang, String folder) => [
    for (final d in site.pagesOf(lang))
      if (p.posix.isWithin(folder, d.path)) d,
  ]..sort(Site.compareFiles);

  // -------------------------------------------------------------------------
  // search.json

  /// One entry per section of each page: page title, section title, URL
  /// (with the base) and its text without Markdown.
  List<Map<String, Object?>> searchIndex(String lang) {
    final out = <Map<String, Object?>>[];
    for (final d in site.pagesOf(lang)) {
      final doc = site.repo.doc(d.file);
      final version = site.versionOf(d.path)?.version;
      final prose = doc.proseLines;
      final headings = doc.headings.where((h) => h.level <= 3).toList();
      void add(String section, String anchor, int from, int to) {
        final text = _plain(
          prose.where((l) => l.$1 > from && l.$1 < to).map((l) => l.$2),
        );
        out.add({
          'p': d.title,
          's': section,
          'u': site.url(d.route) + (anchor.isEmpty ? '' : '#$anchor'),
          'v': ?version,
          't': text.length > 600 ? text.substring(0, 600) : text,
        });
      }

      final firstLine = headings.isEmpty ? 1 << 30 : headings.first.line;
      add('', '', 0, firstLine);
      for (final (i, h) in headings.indexed) {
        final end = i + 1 < headings.length ? headings[i + 1].line : 1 << 30;
        add(h.level == 1 ? '' : _plain([h.text]), h.slug, h.line, end);
      }
    }
    return [
      for (final e in out)
        if ((e['t'] as String).isNotEmpty || (e['s'] as String).isNotEmpty) e,
    ];
  }

  static String _plain(Iterable<String> lines) => lines
      .join(' ')
      .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), '')
      .replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (m) => m.group(1)!)
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll(RegExp(r'\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]'), '')
      .replaceAll(RegExp(r'[`*_>|#]'), '')
      .replaceAll(RegExp(r'-{3,}'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // -------------------------------------------------------------------------
  // Downloads

  /// `docs/<lang>/` in a zip, inside a folder `kitsune-docs-<lang>/`, with
  /// the license.
  List<int> docsZip(String lang) {
    final archive = Archive();
    final root = 'kitsune-docs-$lang';
    for (final f in _docFiles(lang)) {
      final bytes = File(p.join(site.repo.docsDir, lang, f)).readAsBytesSync();
      archive.addFile(ArchiveFile.bytes('$root/$f', bytes));
    }
    final license = File(p.join(site.repo.root, 'LICENSE'));
    if (license.existsSync()) {
      archive.addFile(
        ArchiveFile.bytes('$root/LICENSE', license.readAsBytesSync()),
      );
    }
    return ZipEncoder().encode(archive);
  }

  /// The current spec of [lang] in one HTML file that needs nothing else:
  /// its styles and images are inside it.
  Future<String> singleHtml(String lang, {SpecVersion? version}) async {
    final current = version ?? site.current;
    final pages = _ordered(lang, current.path);
    final keys = {for (final d in pages) d.path: _key(d.path)};
    await hl.Highlighter.initialize(['dart']);
    final theme = await hl.HighlighterTheme.loadLightTheme();
    final body = StringBuffer();
    for (final d in pages) {
      final doc = site.repo.doc(d.file);
      final nodes = md.Document(extensionSet: md.ExtensionSet.gitHubWeb)
          .parseLines(doc.body.split('\n'));
      final slugs = doc.headings.map((h) => h.slug).toList();
      final key = keys[d.path]!;
      var i = 0;
      void visit(List<md.Node> list) {
        for (final (j, n) in list.indexed) {
          if (n is md.Text && n.text.contains('id="')) {
            list[j] = md.Text(
              n.text.replaceAllMapped(
                RegExp(r'''\bid="([^"]+)"'''),
                (m) => 'id="$key--${m.group(1)}"',
              ),
            );
          }
          if (n is! md.Element) continue;
          if (RegExp(r'^h[1-6]$').hasMatch(n.tag)) {
            final slug = i < slugs.length ? slugs[i] : 'h$i';
            i++;
            n.attributes['id'] = '$key--$slug';
          }
          if (n.tag == 'a' && n.attributes['href'] != null) {
            n.attributes['href'] = _inDocument(
              lang,
              d.path,
              n.attributes['href']!,
              keys,
            );
          }
          if (n.tag == 'img' && n.attributes['src'] != null) {
            n.attributes['src'] = _dataUri(lang, d.path, n.attributes['src']!);
          }
          if (n.tag == 'p' &&
              (n.attributes['class'] ?? '') == 'markdown-alert-title') {
            final kind = n.textContent.trim().toUpperCase();
            final word = texts[lang]![kind];
            if (word != null) {
              n.children!
                ..clear()
                ..add(md.Text(word));
            }
          }
          if (n
              case md.Element(
                tag: 'pre',
                children: [
                  md.Element(tag: 'code', :final attributes) && final code,
                  ...,
                ],
              )
              when attributes['class'] == 'language-dart') {
            // The parser escapes the code; the highlighter needs it as is.
            final source = _unescape(code.textContent)
                .replaceAll(RegExp(r'\n$'), '');
            final span = hl.Highlighter(
              language: 'dart',
              theme: theme,
            ).highlight(source);
            code.children!
              ..clear()
              ..add(md.Text(_spanHtml(span)));
          }
          if (n.children != null) visit(n.children!);
        }
      }

      visit(nodes);
      body
        ..writeln('<section id="$key" class="chapter">')
        ..writeln(md.renderToHtml(nodes))
        ..writeln('</section>');
    }
    final es = lang == 'es';
    final title = es
        ? 'Kitsune Architecture ${current.version} · Especificación'
        : 'Kitsune Architecture ${current.version} · Specification';
    return '''<!DOCTYPE html>
<html lang="$lang">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${const HtmlEscape().convert(title)}</title>
<style>$_singleCss</style>
</head>
<body>
<nav class="contents">
<p><strong>$title</strong></p>
<ol>
${[for (final d in pages) '<li><a href="#${keys[d.path]}">${const HtmlEscape().convert(d.title)}</a></li>'].join('\n')}
</ol>
<p class="source">${es ? 'Generado a partir de' : 'Generated from'} <a href="$repoUrl/tree/main/docs/$lang/${current.path}">docs/$lang/${current.path}</a>.</p>
</nav>
$body
</body>
</html>
''';
  }

  static String _key(String path) =>
      p.posix.basenameWithoutExtension(path).replaceAll('.', '-');

  /// A link of the single HTML: to a chapter inside it when it can, to the
  /// site or GitHub when it cannot.
  String _inDocument(
    String lang,
    String from,
    String target,
    Map<String, String> keys,
  ) {
    if (target.startsWith('#')) return '#${keys[from]}--${target.substring(1)}';
    if (RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(target)) {
      return target;
    }
    final hash = target.indexOf('#');
    final file = hash < 0 ? target : target.substring(0, hash);
    final fragment = hash < 0 ? '' : target.substring(hash + 1);
    final path = p.posix.normalize(
      p.posix.join(p.posix.dirname(from), Uri.decodeFull(file)),
    );
    if (keys[path] case final key?) {
      return fragment.isEmpty ? '#$key' : '#$key--$fragment';
    }
    return absoluteLink(lang, from, target);
  }

  String _dataUri(String lang, String from, String src) {
    if (src.startsWith('data:') || src.contains('://')) return src;
    final file = File(
      p.join(site.repo.docsDir, lang, p.posix.dirname(from), src),
    );
    if (!file.existsSync()) return src;
    final ext = p.extension(file.path).substring(1).toLowerCase();
    final mime = switch (ext) {
      'svg' => 'image/svg+xml',
      'jpg' || 'jpeg' => 'image/jpeg',
      _ => 'image/$ext',
    };
    return 'data:$mime;base64,${base64Encode(file.readAsBytesSync())}';
  }

  static String _unescape(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');

  static String _spanHtml(hl.TextSpan s) {
    final inner = StringBuffer();
    if (s.text != null) inner.write(const HtmlEscape().convert(s.text!));
    for (final c in s.children) {
      inner.write(_spanHtml(c));
    }
    final style = s.style;
    if (style == null) return inner.toString();
    final rgb = (style.foreground.argb & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0');
    final css = [
      'color:#$rgb',
      if (style.bold) 'font-weight:bold',
      if (style.italic) 'font-style:italic',
    ].join(';');
    return '<span style="$css">$inner</span>';
  }
}

/// A rule as the spec defines it.
final class Rule {
  const Rule(this.number, this.title, this.section, this.file, this.body);

  final int number;

  /// `R1 · La jerarquía es fija y no se invierte`.
  final String title;

  /// The `##` heading it is under.
  final String section;

  /// Path inside `docs/<lang>/`.
  final String file;

  /// Its Markdown, without the heading.
  final String body;
}

const _singleCss = '''
:root{color-scheme:light dark;--fg:#1f2328;--muted:#59636e;--bg:#fff;--line:#d1d9e0;--code:#f6f8fa;--accent:#d9480f}
@media (prefers-color-scheme:dark){:root{--fg:#e6edf3;--muted:#9198a1;--bg:#0d1117;--line:#3d444d;--code:#151b23;--accent:#ff8a4c}}
*{box-sizing:border-box}
body{margin:0 auto;max-width:52rem;padding:2rem 1.25rem 4rem;font:16px/1.65 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;color:var(--fg);background:var(--bg)}
a{color:var(--accent)}
img{max-width:100%;height:auto}
h1,h2,h3,h4{line-height:1.25;margin:2rem 0 1rem}
h1{font-size:2rem;border-bottom:1px solid var(--line);padding-bottom:.3em}
h2{font-size:1.5rem;border-bottom:1px solid var(--line);padding-bottom:.3em}
code{font:.875em/1.5 ui-monospace,SFMono-Regular,Consolas,monospace;background:var(--code);padding:.15em .35em;border-radius:4px}
pre{background:var(--code);padding:1rem;border-radius:6px;overflow:auto}
pre code{padding:0;background:none;font-size:.85em}
table{border-collapse:collapse;display:block;overflow:auto}
th,td{border:1px solid var(--line);padding:.4rem .7rem;text-align:left;vertical-align:top}
blockquote{margin:0;padding:0 1rem;color:var(--muted);border-left:.25em solid var(--line)}
.markdown-alert{padding:.5rem 1rem;margin:1rem 0;border-left:.25em solid var(--accent);background:var(--code);border-radius:0 6px 6px 0}
.markdown-alert-title{font-weight:600;margin:.25rem 0}
.contents{border:1px solid var(--line);border-radius:8px;padding:1rem 1.5rem;margin-bottom:2rem}
.contents .source{color:var(--muted);font-size:.875rem}
.chapter{border-top:2px solid var(--line);margin-top:3rem}
@media print{.chapter{break-before:page;border:0}a{color:inherit}}
''';
