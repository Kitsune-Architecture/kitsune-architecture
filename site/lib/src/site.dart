/// What the site knows about the docs: its pages, in each language and
/// version, with their routes. It reads `docs/` and `versions.yaml` through
/// `docs_check`, so the site and the checks see the same repository.
library;

import 'dart:io';

import 'package:docs_check/docs_check.dart';
import 'package:path/path.dart' as p;

/// The repository on GitHub. Links that leave `docs/` go to it.
const repoUrl = 'https://github.com/Kitsune-Architecture/kitsune-architecture';

/// A page of the docs in one language.
final class DocPage {
  DocPage({
    required this.lang,
    required this.path,
    required this.title,
    required this.file,
  });

  /// `es` or `en`.
  final String lang;

  /// Path inside `docs/<lang>/`, with `/`: `spec/07-rules.md`.
  final String path;

  final String title;

  /// Absolute path of the Markdown file.
  final String file;

  /// Route without the base: `/es/spec/07-rules/`, `/es/spec/`.
  String get route => routeOf(lang, path);

  /// Top folder: `spec`, `archive`, `guides`, `implementations`, `tutorials`,
  /// `agents`, `migration`.
  String get area => path.split('/').first;
}

/// Route of a Markdown file inside `docs/<lang>/`, without the base.
String routeOf(String lang, String path) {
  var r = path.substring(0, path.length - '.md'.length);
  if (r == 'index') {
    r = '';
  } else if (r.endsWith('/index')) {
    r = r.substring(0, r.length - 'index'.length);
  } else {
    r = '$r/';
  }
  return '/$lang/$r';
}

/// A group of pages in the sidebar.
final class NavGroup {
  const NavGroup(
    this.title,
    this.pages, {
    this.labels = const {},
    this.back = false,
  });

  final String title;
  final List<DocPage> pages;

  /// What an entry says when it is not its page's title, by its path.
  final Map<String, String> labels;

  /// The way back to the spec from inside an implementation or an agent:
  /// not part of the reading order.
  final bool back;

  String labelOf(Site site, DocPage d) => labels[d.path] ?? site.navTitleOf(d);
}

final class Site {
  Site._(this.repo, this.base);

  /// Reads the repository that holds `site/`. [base] is the path the site
  /// is served under: `/` locally, `/kitsune-architecture/` on GitHub Pages.
  /// It comes from `KITSUNE_SITE_BASE`.
  factory Site.load({String? root, String? base}) {
    final r = root ?? p.join(Directory.current.path, '..');
    var b = base ?? Platform.environment['KITSUNE_SITE_BASE'] ?? '/';
    if (!b.startsWith('/')) b = '/$b';
    if (!b.endsWith('/')) b = '$b/';
    return Site._(DocsRepo(r), b);
  }

  final DocsRepo repo;

  /// Starts and ends with `/`.
  final String base;

  static const languages = DocsRepo.languages;

  /// A route of the site with the base in front: `/es/spec/` →
  /// `/kitsune-architecture/es/spec/`.
  String url(String route) =>
      base + (route.startsWith('/') ? route.substring(1) : route);

  late final Map<String, List<DocPage>> _pages = {
    for (final lang in languages)
      lang: [
        for (final MapEntry(key: path, value: file)
            in repo.markdownOf(lang).entries)
          DocPage(
            lang: lang,
            path: path,
            title: _titleOf(repo.doc(file), path),
            file: file,
          ),
      ],
  };

  static String _titleOf(MarkdownDoc doc, String path) {
    final t = doc.frontmatter?['title']?.toString();
    if (t != null && t.isNotEmpty) return t;
    final h = doc.headings.firstOrNull;
    return h?.text ?? p.posix.basenameWithoutExtension(path);
  }

  /// How a page is named in the sidebar and the pager: the index of a
  /// version has a long title, the one of the whole document.
  String navTitleOf(DocPage d) {
    final v = versionOf(d.path);
    return v != null && d.path == '${v.path}/index.md'
        ? texts[d.lang]!['overview']!
        : d.title;
  }

  List<DocPage> pagesOf(String lang) => _pages[lang] ?? const [];

  DocPage? page(String lang, String path) =>
      pagesOf(lang).where((d) => d.path == path).firstOrNull;

  /// The versions of the spec, newest first.
  late final List<SpecVersion> specs = [...repo.specs]
    ..sort((a, b) => _compareVersions(b.version, a.version));

  static int _compareVersions(String a, String b) {
    final pa = a.split('.').map(int.tryParse).toList();
    final pb = b.split('.').map(int.tryParse).toList();
    for (var i = 0; i < pa.length || i < pb.length; i++) {
      final x = i < pa.length ? pa[i] ?? 0 : 0;
      final y = i < pb.length ? pb[i] ?? 0 : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  String? get currentVersion => repo.currentVersion;

  SpecVersion get current =>
      specs.where((s) => s.version == currentVersion).firstOrNull ??
      specs.first;

  /// The spec version whose folder holds [path], if any.
  SpecVersion? versionOf(String path) =>
      specs.where((s) => p.posix.isWithin(s.path, path)).firstOrNull;

  /// The same page in [other], or the index of [other] when it lacks it.
  DocPage? sameInVersion(String lang, String path, SpecVersion other) {
    final from = versionOf(path);
    if (from != null) {
      final rel = p.posix.relative(path, from: from.path);
      final there = page(lang, '${other.path}/$rel');
      if (there != null) return there;
    }
    return page(lang, '${other.path}/index.md');
  }

  /// How a version is labelled: `current`, `draft` or `archived`.
  String statusOf(SpecVersion v) {
    if (v.version == currentVersion) return 'current';
    final cur = current;
    return _compareVersions(v.version, cur.version) > 0 ? 'draft' : 'archived';
  }

  /// The folders that are entries of their own, with their own index
  /// inside: each implementation (`implementations/flutter`), its tutorial
  /// (`tutorials/flutter`) and its agent (`agents/flutter`).
  List<String> get sections => [
    for (final i in repo.implementations) i.path,
    for (final i in repo.implementations) ?i.tutorial,
    for (final i in repo.implementations) ?i.agent,
  ];

  /// The sidebar of [version], with only the pages written for it: those
  /// whose frontmatter `spec` is that version, and the migration guides that
  /// go `from` or `to` it. In the order of their files.
  ///
  /// Each implementation and each agent is a single entry, its first page;
  /// on a page inside one of them ([at]), the sidebar is that one's own
  /// index instead, with the way back to the spec.
  List<NavGroup> navOf(String lang, SpecVersion version, {String? at}) {
    final t = texts[lang]!;
    final all = pagesOf(lang);
    final v = version.version;
    bool isFor(DocPage d) {
      final fm = repo.doc(d.file).frontmatter;
      return fm?['spec']?.toString() == v ||
          fm?['from']?.toString() == v ||
          fm?['to']?.toString() == v;
    }

    List<DocPage> under(String folder, {bool all_ = false}) => [
      for (final d in all)
        if (p.posix.isWithin(folder, d.path) && (all_ || isFor(d))) d,
    ]..sort(compareFiles);

    final section = at == null
        ? null
        : sections.where((s) => p.posix.isWithin(s, at)).firstOrNull;
    if (section != null) {
      final spec = page(lang, '${version.path}/index.md');
      final pages = under(section);
      final groups = <String, List<DocPage>>{};
      for (final d in pages) {
        final rel = p.posix.relative(d.path, from: section).split('/');
        groups.putIfAbsent(rel.length == 1 ? '' : rel.first, () => []).add(d);
      }
      String titleOf(String folder) =>
          page(lang, p.posix.join(section, folder, 'index.md'))?.title ??
          folder;
      return [
        if (spec != null)
          NavGroup(
            t['back']!,
            [spec],
            labels: {spec.path: '${t['spec']} $v'},
            back: true,
          ),
        for (final MapEntry(key: folder, value: inside) in groups.entries)
          NavGroup(
            titleOf(folder),
            inside,
            labels: {p.posix.join(section, folder, 'index.md'): t['intro']!},
          ),
      ];
    }

    // The first page of each implementation and of each agent written for
    // this version: its index, which carries its name and version.
    List<DocPage> entries(Iterable<String> folders) => [
      for (final f in folders)
        if (page(lang, '$f/index.md') case final d? when isFor(d)) d,
    ];
    // With agents, the general apart from the agents by implementation:
    // one doesn't replace the other.
    final agents = [
      for (final d in under('agents'))
        if (!sections.any((s) => p.posix.isWithin(s, d.path))) d,
    ];
    final byImplementation = entries([
      for (final s in sections)
        if (p.posix.isWithin('agents', s)) s,
    ]);
    return [
      NavGroup('${t['spec']} $v', under(version.path, all_: true)),
      NavGroup(t['guides']!, under('guides')),
      NavGroup(
        t['implementations']!,
        entries([for (final i in repo.implementations) i.path]),
      ),
      NavGroup(
        t['tutorials']!,
        entries([for (final i in repo.implementations) ?i.tutorial]),
      ),
      NavGroup(t['agents']!, agents),
      NavGroup(t['agentsByImplementation']!, byImplementation),
      NavGroup(t['migration']!, under('migration')),
    ];
  }

  /// In a folder: its `index.md` first, then its files by name, then its
  /// folders, each one in the same order.
  static int compareFiles(DocPage a, DocPage b) {
    final x = a.path.split('/');
    final y = b.path.split('/');
    for (var i = 0; i < x.length && i < y.length; i++) {
      if (x[i] == y[i]) continue;
      int rank(List<String> s) =>
          i == s.length - 1 ? (s[i] == 'index.md' ? 0 : 1) : 2;
      final r = rank(x).compareTo(rank(y));
      return r != 0 ? r : x[i].compareTo(y[i]);
    }
    return x.length.compareTo(y.length);
  }
}

/// Words of the site's own interface, by language.
const texts = <String, Map<String, String>>{
  'es': {
    'spec': 'Especificación',
    'guides': 'Llevarla a un proyecto',
    'implementations': 'Implementaciones',
    'tutorials': 'Tutoriales',
    'agentsByImplementation': 'Agentes por implementación',
    'back': 'Volver',
    'intro': 'Introducción',
    'agents': 'Con agentes',
    'migration': 'Migración',
    'overview': 'Portada e índice',
    'onThisPage': 'En esta página',
    'search': 'Buscar…',
    'searchLabel': 'Buscar en la documentación',
    'noResults': 'Sin resultados',
    'menu': 'Menú',
    'version': 'Versión',
    'current': 'actual',
    'draft': 'en preparación',
    'archived': 'archivada',
    'otherLanguage': 'English',
    'previous': 'Anterior',
    'next': 'Siguiente',
    'editOnGitHub': 'Ver en GitHub',
    'tagline': 'Una forma de ordenar un proyecto de software para que siga siendo fácil de entender cuando crece.',
    'archivedBanner':
        'Estás leyendo la versión {v}, archivada. La versión actual es la {c}.',
    'draftBanner': 'Estás leyendo la versión {v}, que aún está en preparación. La versión actual es la {c}.',
    'goToCurrent': 'Ir a la versión actual',
    'copy': 'Copiar',
    'copied': 'Copiado',
    'NOTE': 'Nota',
    'TIP': 'Consejo',
    'IMPORTANT': 'Importante',
    'WARNING': 'Advertencia',
    'CAUTION': 'Precaución',
  },
  'en': {
    'spec': 'Specification',
    'guides': 'Bringing it into a project',
    'implementations': 'Implementations',
    'tutorials': 'Tutorials',
    'agentsByImplementation': 'Agents by implementation',
    'back': 'Back',
    'intro': 'Introduction',
    'agents': 'With agents',
    'migration': 'Migration',
    'overview': 'Overview and contents',
    'onThisPage': 'On this page',
    'search': 'Search…',
    'searchLabel': 'Search the docs',
    'noResults': 'No results',
    'menu': 'Menu',
    'version': 'Version',
    'current': 'current',
    'draft': 'in preparation',
    'archived': 'archived',
    'otherLanguage': 'Español',
    'previous': 'Previous',
    'next': 'Next',
    'editOnGitHub': 'View on GitHub',
    'tagline': 'A way of organizing a software project so that it stays easy to understand as it grows.',
    'archivedBanner': 'You are reading version {v}, which is archived. The current version is {c}.',
    'draftBanner': 'You are reading version {v}, which is still in preparation. The current version is {c}.',
    'goToCurrent': 'Go to the current version',
    'copy': 'Copy',
    'copied': 'Copied',
    'NOTE': 'Note',
    'TIP': 'Tip',
    'IMPORTANT': 'Important',
    'WARNING': 'Warning',
    'CAUTION': 'Caution',
  },
};
