import 'dart:async';

import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/shared/helpers/helpers_shared.dart';
import 'package:kitsune_site/interface/shared/injections/injections_shared.dart';
import 'package:kitsune_site/interface/shared/texts/texts_shared.dart';
import 'package:path/path.dart' as p;

/// A group of pages in the sidebar.
final class GroupNavSiteShared {
  const GroupNavSiteShared(
    this.title,
    this.pages, {
    this.labels = const {},
    this.back = false,
    this.aside = false,
    this.parts = const [],
  });

  final String title;
  final List<PageDocsDataRule> pages;

  /// What an entry says when it is not its page's title, by its path.
  final Map<String, String> labels;

  /// The way back to the spec from inside an implementation or an agent:
  /// not part of the reading order.
  final bool back;

  /// A way out to other entries (the tutorials of an implementation, from
  /// inside it): shown, but not part of the reading order.
  final bool aside;

  /// The same [pages], split under a subtitle each: the tutorials by
  /// technology. Empty when the group is a single list.
  final List<(String, List<PageDocsDataRule>)> parts;

  String labelOf(SiteLogicShared site, PageDocsDataRule d) =>
      labels[d.path] ?? site.navTitleOf(d);
}

/// The logic of the whole site, read while generating: the documentation,
/// which it gets through its consumer, and what the interface shows of it
/// in each page (the sidebar, the versions, the routes). It is the entry
/// point of the generation (§5.11), and it keeps the documentation as its
/// state: while writing, it subscribes to its changes ([watch]).
final class SiteLogicShared {
  SiteLogicShared._(this._consumer, this._docs, this.base);

  /// Reads the documentation. A failure stops the build: a site published
  /// without its documentation, or with half of it, would say something
  /// false. [base] replaces the one of the environment (tests).
  static Future<SiteLogicShared> load({String? base}) async {
    final consumer = docsInjectionShared();
    final response = await consumer.read();
    return response.resolve(
      onSuccess: (docs, _) => SiteLogicShared._(
        consumer,
        docs,
        SiteEnvironmentConfig.normalizedBase(
          base ?? SiteEnvironmentConfig.base,
        ),
      ),
      onFailure: (failure) =>
          throw StateError('The site cannot be built: ${_why(failure)}'),
    );
  }

  final DocsConsumerRule _consumer;

  StreamSubscription<ResponseRule<DocsDataRule>>? _watching;

  /// Subscribes to the changes of the documentation (§5.6): each one
  /// becomes the new state, and then [onChange] is called. A failure keeps
  /// the state it had and says why: while writing, a page saved half-way
  /// must not take the site down. Whoever subscribes cancels it with
  /// [stopWatching] (R36).
  void watch(void Function() onChange) {
    _watching ??= _consumer.watch().listen(
      (response) => response.resolve(
        onSuccess: (docs, _) {
          _docs = docs;
          onChange();
        },
        onFailure: (failure) =>
            print('The documentation was not reloaded: ${_why(failure)}'),
      ),
    );
  }

  /// Cancels the subscription of [watch], if there is one.
  Future<void> stopWatching() async {
    await _watching?.cancel();
    _watching = null;
  }

  /// The images and the other files of the content that are not pages, by
  /// `<lang>/<path>`. A failure stops the build.
  Future<Map<String, List<int>>> assets() async {
    final response = await _consumer.assets();
    return response.resolve(
      onSuccess: (assets, _) => {
        for (final a in assets) '${a.lang}/${a.path}': a.bytes,
      },
      onFailure: (failure) =>
          throw StateError('The site cannot be built: ${_why(failure)}'),
    );
  }

  /// What the site publishes as it is (`versions.yaml`, the skills), by
  /// where it goes from its root. A failure stops the build.
  Future<Map<String, List<int>>> published() async {
    final response = await _consumer.published();
    return response.resolve(
      onSuccess: (files, _) => {for (final f in files) f.path: f.bytes},
      onFailure: (failure) =>
          throw StateError('The site cannot be built: ${_why(failure)}'),
    );
  }

  /// The license of the documentation, or `null` if the repository has
  /// none. Any other failure stops the build.
  Future<List<int>?> license() async {
    final response = await _consumer.license();
    return response.resolve(
      onSuccess: (bytes, _) => bytes,
      onFailure: (failure) => switch (failure) {
        NotFoundFailuresResponseRule() => null,
        _ => throw StateError('The site cannot be built: ${_why(failure)}'),
      },
    );
  }

  /// Why the build stops, by the type of the failure (R30).
  static String _why(FailuresResponseRule failure) => switch (failure) {
    InfrastructureFailuresResponseRule() =>
      'the repository could not be read (versions.yaml, site/content/)',
    ValidationFailuresResponseRule(key: KeyDocsDataRule.noSpecs) =>
      'versions.yaml lists no version of the spec',
    ValidationFailuresResponseRule(key: KeyDocsDataRule.noCurrent) =>
      'versions.yaml names a current version it does not list',
    ValidationFailuresResponseRule() => 'versions.yaml is not valid',
    NotFoundFailuresResponseRule() => 'the documentation was not found',
    ConflictFailuresResponseRule() => 'the documentation contradicts itself',
    UnauthorizedFailuresResponseRule() =>
      'the documentation could not be opened',
  };

  DocsDataRule _docs;

  /// The documentation as it is now.
  DocsDataRule get docs => _docs;

  /// Starts and ends with `/`.
  final String base;

  List<String> get languages => docs.languages;

  /// A route of the site with the base in front: `/es/spec/` →
  /// `/kitsune-architecture/es/spec/`.
  String url(String route) =>
      base + (route.startsWith('/') ? route.substring(1) : route);

  String routeOfPage(PageDocsDataRule d) => routeOf(d.lang, d.path);

  List<PageDocsDataRule> pagesOf(String lang) => docs.pages[lang] ?? const [];

  PageDocsDataRule? page(String lang, String path) =>
      pagesOf(lang).where((d) => d.path == path).firstOrNull;

  /// The versions of the spec, newest first.
  List<SpecDocsDataRule> get specs => docs.specs;

  SpecDocsDataRule get current => docs.current;

  String get currentVersion => current.version;

  /// The spec version whose folder holds [path], if any.
  SpecDocsDataRule? versionOf(String path) =>
      specs.where((s) => p.posix.isWithin(s.path, path)).firstOrNull;

  /// The spec version a page cites rules of: its frontmatter `spec`, the
  /// version whose folder holds it, or the current one.
  SpecDocsDataRule? specOf(PageDocsDataRule d) {
    final declared = d.spec;
    if (declared == 'none') return null;
    for (final s in specs) {
      if (declared == null && p.posix.isWithin(s.path, d.path)) return s;
      if (declared == s.version) return s;
    }
    return declared == null ? current : null;
  }

  /// How a page is named in the sidebar and the pager: the index of a
  /// version has a long title, the one of the whole document.
  String navTitleOf(PageDocsDataRule d) {
    final v = versionOf(d.path);
    return v != null && d.path == '${v.path}/index.md'
        ? texts[d.lang]!['overview']!
        : d.title;
  }

  /// The same page in [other], or the index of [other] when it lacks it.
  PageDocsDataRule? sameInVersion(
    String lang,
    String path,
    SpecDocsDataRule other,
  ) {
    final from = versionOf(path);
    if (from != null) {
      final rel = p.posix.relative(path, from: from.path);
      final there = page(lang, '${other.path}/$rel');
      if (there != null) return there;
    }
    return page(lang, '${other.path}/index.md');
  }

  /// How a version is labelled: `current`, `draft` or `archived`.
  String statusOf(SpecDocsDataRule v) => v.status.name;

  /// Every version of every implementation: the current ones, the earlier
  /// ones, and what is being written for the draft of the spec.
  List<ImplementationDocsDataRule> get editions => [
    ...docs.implementations,
    for (final i in docs.implementations) ...i.archived,
    for (final i in docs.implementations) ?i.draft,
  ];

  /// The draft of an implementation, or of Kitsune with agents, that holds
  /// [path], and its current version, if [path] is in one.
  (ImplementationDocsDataRule, ImplementationDocsDataRule)? draftOf(
    String path,
  ) {
    for (final i in [...docs.implementations, ?docs.agents]) {
      if (i.draft case final d?
          when (d.path != null && p.posix.isWithin(d.path!, path)) ||
              (d.agent != null && p.posix.isWithin(d.agent!, path)) ||
              d.tutorials.any((t) => p.posix.isWithin(t.path, path))) {
        return (d, i);
      }
    }
    return null;
  }

  /// **The folder of the draft [draft] that holds [path]**, and the same
  /// folder in its current version [now] (`null` if it has none): one of its
  /// tutorials, its agent or its pages. So the banner names what is being
  /// read, and goes to its current version.
  (String, String?) draftFolderOf(
    String path,
    ImplementationDocsDataRule draft,
    ImplementationDocsDataRule now,
  ) {
    for (final t in draft.tutorials) {
      if (p.posix.isWithin(t.path, path)) {
        return (
          t.path,
          now.tutorials.where((c) => c.name == t.name).firstOrNull?.path,
        );
      }
    }
    if (draft.agent case final agent? when p.posix.isWithin(agent, path)) {
      return (agent, now.agent);
    }
    return (draft.path ?? draft.agent!, now.path ?? now.agent);
  }

  /// **The folder of the whole draft of [v]**, if [v] is a draft written
  /// with the same folders as the content's root: `draft/3.0`, with its
  /// pages in `draft/3.0/spec/` (as `docs_check` reads it,
  /// `SpecVersion.draftRoot`).
  static String? draftRootOf(SpecDocsDataRule v) {
    final root = 'draft/${v.version}';
    return v.path == '$root/spec' ? root : null;
  }

  /// **The draft of the spec whose folder holds [path], out of its own
  /// pages**: a guide or a migration guide written for it
  /// (`draft/3.0/guides/`, `draft/3.0/migration/`), or anything else in
  /// `draft/3.0/`. So the page shows the draft's sidebar and says it is
  /// written for it, even when it cites no version (`spec: none`).
  SpecDocsDataRule? draftSpecOf(String path) {
    for (final s in specs) {
      final root = draftRootOf(s);
      if (root != null &&
          p.posix.isWithin(root, path) &&
          !p.posix.isWithin(s.path, path)) {
        return s;
      }
    }
    return null;
  }

  /// The earlier version of an implementation that holds [path], and the
  /// current version of it, if [path] is in one.
  (ImplementationDocsDataRule, ImplementationDocsDataRule)? archivedOf(
    String path,
  ) {
    for (final i in docs.implementations) {
      for (final a in i.archived) {
        if (p.posix.isWithin(a.archivedIn, path)) return (a, i);
      }
    }
    return null;
  }

  /// **Kitsune with agents, if [path] is one of its current pages and it is
  /// still in alpha** (`stage` in `versions.yaml`): each of its pages says so.
  ImplementationDocsDataRule? alphaOf(String path) => switch (docs.agents) {
    final a? when a.stage == 'alpha' && p.posix.isWithin(a.path!, path) => a,
    _ => null,
  };

  /// The folders that are entries of their own, with their own index
  /// inside: each implementation with pages (`implementations/screens`), each of its
  /// tutorials (`tutorials/flutter/kitsune-task-flow`) and its agent
  /// (`agents/flutter`); and the same of each earlier version. Last, Kitsune
  /// with agents (`agents`, `draft/3.0/agents`), which holds the agents above:
  /// a page goes to the first section that holds it.
  List<String> get sections => [
    for (final i in editions) ?i.path,
    for (final i in editions)
      for (final t in i.tutorials) t.path,
    for (final i in editions) ?i.agent,
    ?docs.agents?.path,
    ?docs.agents?.draft?.path,
  ];

  /// How a technology is named over its tutorials: `flutter` → `Flutter`.
  static String technologyName(String name) =>
      name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

  /// The sidebar of [version], with only the pages written for it: those
  /// whose frontmatter `spec` is that version, and the migration guides that
  /// go `from` or `to` it. In the order of their files.
  ///
  /// Each implementation, tutorial and agent is a single entry, its first
  /// page; on a page inside one of them ([at]), the sidebar is that one's
  /// own index instead, with the way back to the spec.
  List<GroupNavSiteShared> navOf(
    String lang,
    SpecDocsDataRule version, {
    String? at,
  }) {
    final t = texts[lang]!;
    final all = pagesOf(lang);
    final v = version.version;
    bool isFor(PageDocsDataRule d) => d.spec == v || d.from == v || d.to == v;

    // In a draft, what is written for it lives in its folder, with the same
    // folders inside as the content's root: `draft/3.0/agents/`.
    final root = draftRootOf(version);
    List<PageDocsDataRule> under(String folder, {bool all_ = false}) => [
      for (final d in all)
        if ((p.posix.isWithin(folder, d.path) ||
                (root != null && p.posix.isWithin('$root/$folder', d.path))) &&
            (all_ || isFor(d)))
          d,
    ]..sort(compareFiles);

    // The first page of each implementation, tutorial and agent written for
    // this version: its index, which carries its name and version.
    List<PageDocsDataRule> entries(Iterable<String> folders) => [
      for (final f in folders)
        if (page(lang, '$f/index.md') case final d? when isFor(d)) d,
    ];

    final section = at == null
        ? null
        : sections.where((s) => p.posix.isWithin(s, at)).firstOrNull;
    if (section != null) {
      final spec = page(lang, '${version.path}/index.md');
      // Not the pages of a section inside this one, like an agent of a
      // technology inside Kitsune with agents: that one is an entry of its own.
      final pages = [
        for (final d in under(section))
          if (!sections.any(
            (s) =>
                s != section &&
                p.posix.isWithin(section, s) &&
                p.posix.isWithin(s, d.path),
          ))
            d,
      ];
      final groups = <String, List<PageDocsDataRule>>{};
      for (final d in pages) {
        final rel = p.posix.relative(d.path, from: section).split('/');
        groups.putIfAbsent(rel.length == 1 ? '' : rel.first, () => []).add(d);
      }
      String titleOf(String folder) =>
          page(lang, p.posix.join(section, folder, 'index.md'))?.title ??
          folder;
      // From an implementation, the way to its tutorials; from one that has
      // none of its own, like Kitsune for screens, to those that apply it.
      final impl = editions.where((i) => i.path == section).firstOrNull;
      final tutorials = impl == null
          ? const <PageDocsDataRule>[]
          : entries([
              for (final tut
                  in impl.tutorials.isNotEmpty
                      ? impl.tutorials
                      : [for (final i in docs.implementations) ...i.tutorials])
                tut.path,
            ]);
      return [
        if (spec != null)
          GroupNavSiteShared(
            t['back']!,
            [spec],
            labels: {spec.path: '${t['spec']} $v'},
            back: true,
          ),
        for (final MapEntry(key: folder, value: inside) in groups.entries)
          GroupNavSiteShared(
            titleOf(folder),
            inside,
            labels: {p.posix.join(section, folder, 'index.md'): t['intro']!},
          ),
        if (tutorials.isNotEmpty)
          GroupNavSiteShared(t['tutorials']!, tutorials, aside: true),
      ];
    }

    // Kitsune with agents is one entry, its index, like an implementation: its
    // pages are in its own sidebar. Apart, the agents of a technology that
    // still has one (an earlier version): one doesn't replace the other.
    final agents = entries([?docs.agents?.path, ?docs.agents?.draft?.path]);
    final byImplementation = entries([for (final i in editions) ?i.agent]);
    // Each technology once, with the tutorials of all its versions.
    final tutorials = [
      for (final i in docs.implementations)
        if (entries([
              for (final edition in [i, ...i.archived, ?i.draft])
                for (final tut in edition.tutorials) tut.path,
            ])
            case final pages when pages.isNotEmpty)
          (technologyName(i.name), pages),
    ];
    return [
      GroupNavSiteShared('${t['spec']} $v', under(version.path, all_: true)),
      GroupNavSiteShared(t['guides']!, under('guides')),
      GroupNavSiteShared(
        t['implementations']!,
        entries([for (final i in editions) ?i.path]),
      ),
      // The tutorials by technology, each one named after its project.
      GroupNavSiteShared(t['tutorials']!, [
        for (final (_, pages) in tutorials) ...pages,
      ], parts: tutorials),
      GroupNavSiteShared(t['agents']!, agents),
      GroupNavSiteShared(t['agentsByTechnology']!, byImplementation),
      GroupNavSiteShared(t['migration']!, under('migration')),
    ];
  }

  /// In a folder: its `index.md` first, then its files by name, then its
  /// folders, each one in the same order.
  static int compareFiles(PageDocsDataRule a, PageDocsDataRule b) {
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

  /// The spec a page shows in its sidebar and its meta: the one the page is
  /// in, the draft whose folder holds it, or the one it cites (its
  /// frontmatter `spec`), or the current one.
  SpecDocsDataRule shownOf(PageDocsDataRule? doc, String path) =>
      (doc == null
          ? null
          : versionOf(path) ?? draftSpecOf(path) ?? specOf(doc)) ??
      current;

  /// The route of the page at [path] of [lang] in the language [other].
  String otherLanguageRoute(String lang, String path, String other) {
    // A version not written in [other] goes to the page that says so.
    if (versionOf(path) case final v? when !v.isIn(other)) {
      return routeOf(other, '${v.path}/index.md');
    }
    if (path.isEmpty || page(other, path) == null) {
      // Pages of the site itself (`es/index.md`) mirror each other.
      return '/$other/';
    }
    return routeOf(other, path);
  }

  /// The route of [v] from the page at [path] of [lang]: the same page in
  /// it, or its index; a version not written in [lang] goes to the page
  /// that says so.
  String? routeInVersion(String lang, String path, SpecDocsDataRule v) {
    if (sameInVersion(lang, path, v) case final d?) return routeOfPage(d);
    return v.isIn(lang) ? null : routeOf(lang, '${v.path}/index.md');
  }

  /// The pages of [nav] in reading order: what the pager walks.
  static List<PageDocsDataRule> readingOrder(List<GroupNavSiteShared> nav) => [
    for (final g in nav)
      if (!g.back && !g.aside) ...g.pages,
  ];

  /// The folder of the content in the repository: `site/content`.
  static const contentFolder = SiteConstantConfig.contentFolder;

  /// The link of a page to its Markdown on GitHub.
  String githubOf(PageDocsDataRule d) =>
      '${SiteConstantConfig.repoUrl}/blob/main/$contentFolder/${d.lang}/${d.path}';

  /// Where a link of the page [from] to [to] goes, both inside the content
  /// of [lang], as `docs_check` reads it too (`DocsRepo.linkTarget`):
  ///
  /// - **in an earlier version of an implementation, a page its folder does
  ///   not hold is read from the root**: its pages were copied as they were;
  /// - **in a draft, too**: a link is already the one it will be, and goes
  ///   to the current page while the draft does not hold it;
  /// - **a link to the spec goes to the version the page is written for**,
  ///   but not from inside a version of the spec.
  String linkTarget(String lang, String from, String to) {
    var target = to;
    if (archivedOf(from) case (final a, _)
        when p.posix.isWithin(a.archivedIn, target) &&
            // A page or a folder; an image of its own is copied with it.
            (target.endsWith('.md') || p.posix.extension(target).isEmpty) &&
            page(lang, target) == null &&
            page(lang, p.posix.join(target, 'index.md')) == null) {
      target = p.posix.relative(target, from: a.archivedIn);
    }
    for (final s in specs) {
      if (draftRootOf(s) case final root?
          when p.posix.isWithin(root, from) &&
              p.posix.isWithin(root, target) &&
              (target.endsWith('.md') || p.posix.extension(target).isEmpty) &&
              page(lang, target) == null &&
              page(lang, p.posix.join(target, 'index.md')) == null) {
        target = p.posix.relative(target, from: root);
      }
    }
    final written = page(lang, from)?.spec;
    final version = specs.where((s) => s.version == written).firstOrNull;
    if (version != null &&
        version != current &&
        (target == current.path || p.posix.isWithin(current.path, target)) &&
        versionOf(from) == null) {
      target = version.path + target.substring(current.path.length);
    }
    return target;
  }

  /// Where a link or image of the content page `<lang>/<path>` goes on the
  /// site.
  ///
  /// - `x.md#a` → the route of x, with the base in front: `/base/es/spec/x/#a`;
  /// - a file inside the content (an image) → the same path on the site;
  /// - a file outside the content → the file on GitHub;
  /// - `#a`, `http…`, `mailto:` → as they are.
  String resolveLink(String lang, String path, String target) {
    if (target.startsWith('#') ||
        RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(target)) {
      return target;
    }
    final hash = target.indexOf('#');
    final file = hash < 0 ? target : target.substring(0, hash);
    final fragment = hash < 0 ? '' : target.substring(hash);
    if (file.isEmpty) return target;
    // Relative to the content: `es/spec/07-rules.md`.
    var inContent = p.posix.normalize(
      p.posix.join(p.posix.dirname('$lang/$path'), Uri.decodeFull(file)),
    );
    if (inContent.startsWith('$lang/')) {
      inContent =
          '$lang/${linkTarget(lang, path, inContent.substring(lang.length + 1))}';
    }
    if (inContent.startsWith('..')) {
      final inRepo = p.posix.normalize('$contentFolder/$inContent');
      return '${SiteConstantConfig.repoUrl}/blob/main/$inRepo$fragment';
    }
    final parts = inContent.split('/');
    // A Markdown file that is a page goes to the page; any other (a
    // generated `kitsune-rules.md`) is served as it is.
    if (inContent.endsWith('.md') &&
        parts.length > 1 &&
        page(parts.first, parts.skip(1).join('/')) != null) {
      return url(routeOf(parts.first, parts.skip(1).join('/'))) + fragment;
    }
    // A folder keeps its slash: `es/` is the home of a language.
    final slash = file.endsWith('/') ? '/' : '';
    return url(inContent) + slash + fragment;
  }
}
