import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'includes.dart';
import 'markdown.dart';

/// One problem a check found.
final class Violation {
  const Violation(this.check, this.file, this.message, {this.line});

  /// The check that found it (`links`, `translations`…).
  final String check;

  /// Path relative to the repository root, with `/`.
  final String file;
  final String message;
  final int? line;

  @override
  String toString() =>
      '[$check] $file${line == null ? '' : ':$line'}: $message';
}

/// A spec version as `versions.yaml` declares it.
final class SpecVersion {
  const SpecVersion(
    this.version,
    this.path, {
    required this.frozen,
    this.languages = DocsRepo.languages,
  });

  final String version;

  /// Folder of this version inside `site/content/<language>/`.
  final String path;

  /// A frozen version cannot change: its manifest of hashes says so.
  final bool frozen;

  /// The languages it is written in: all of them, unless `versions.yaml`
  /// says otherwise (a version from before the translations, kept as it was).
  final List<String> languages;

  bool isIn(String language) => languages.contains(language);

  /// **For a draft of the spec, the folder that holds the whole draft**,
  /// with the same folders inside as the content's root: its pages in
  /// `draft/3.0/spec/`, and next to them what is being written for it
  /// (`draft/3.0/implementations/screens/`, `draft/3.0/agents/`…). So a link
  /// between them is already the one it will be when the draft takes the
  /// place of the current version. `null` for any other version.
  String? get draftRoot {
    final root = Edition.draftOf(version);
    return path == '$root/spec' ? root : null;
  }

  /// Whether [pathInLanguage] is part of this version: inside its folder,
  /// or, for a draft, inside the whole draft.
  bool holds(String pathInLanguage) =>
      p.posix.isWithin(path, pathInLanguage) ||
      (draftRoot != null && p.posix.isWithin(draftRoot!, pathInLanguage));
}

/// A tutorial of an implementation: it builds one project step by step, and
/// is named after it.
final class Tutorial {
  const Tutorial(this.name, this.path);

  /// The project it builds: `kitsune_task_flow`.
  final String name;

  /// Folder inside `site/content/<language>/`, inside the tutorials of its
  /// technology: `tutorials/flutter/kitsune-task-flow`.
  final String path;
}

/// Docs with a version of their own, written for one version of the spec:
/// an implementation (`implementations` in `versions.yaml`) or Kitsune with
/// agents (`agents`).
final class Edition {
  const Edition(
    this.name,
    this.path,
    this.version,
    this.spec, {
    this.implementations = const {},
    this.agent,
    this.tutorials = const [],
    this.archived = const [],
    this.root = '',
    this.agentTag,
    this.draft,
    this.isDraft = false,
    this.stage,
  });

  /// `flutter`, or `agents`.
  final String name;

  /// Folder inside `site/content/<language>/`. An implementation without
  /// pages of its own has none: a technology, whose norm is that of the
  /// implementation it builds on, and whose docs are its agent and its
  /// tutorials.
  final String? path;
  final String version;

  /// The version of the spec it implements or is written for.
  final String spec;

  /// For the agents: the version of each implementation it is written for.
  final Map<String, String> implementations;

  /// For an implementation: the folder of the pages of its agent, inside
  /// `site/content/<language>/` (`agents/flutter`), if it has one. Its code
  /// is in the [AgentsRepository], and goes in pair with the implementation.
  final String? agent;

  /// For an implementation: its tutorials, each one in its folder inside
  /// `tutorials/<name>/`. Their pages carry the implementation's version.
  final List<Tutorial> tutorials;

  /// For an implementation: its earlier versions, each one frozen in a
  /// folder of its own ([root]), newest first.
  final List<Edition> archived;

  /// For an earlier version: the folder that holds it whole, with the same
  /// folders inside as the current one has from the content's root:
  /// `archive/flutter/1.0`, with `implementations/flutter/`, `agents/flutter/`
  /// and its tutorials. Empty for the current version. Its [path], [agent]
  /// and [tutorials] already carry it in front.
  final String root;

  /// For an earlier version with an agent: its tag in the repository of the
  /// agents. The current one's is in [AgentsRepository.tags].
  final String? agentTag;

  /// For an implementation or the agents: **what is being written for the
  /// draft of the spec**, in the folder of the draft ([root]: `draft/3.0`),
  /// with the same folders inside as the current one. The version may stay
  /// the same, written for another spec.
  final Edition? draft;

  /// Whether this is the [draft] of an edition.
  final bool isDraft;

  /// What it still is, before its first stable version, if anything:
  /// `alpha` (`stage` in `versions.yaml`). An edition in alpha is a 0.x, and
  /// may change from one version to the next without a migration guide.
  final String? stage;

  /// An earlier version does not change; a draft does.
  bool get frozen => root.isNotEmpty && !isDraft;

  /// The folder of the tutorials of an implementation, by technology.
  String get tutorialsFolder => 'tutorials/$name';

  /// Where an earlier version of [name] is kept: `archive/flutter/1.0`.
  static String archiveOf(String name, String version) =>
      'archive/$name/$version';

  /// Where the draft of the spec [spec] is written, whole: `draft/3.0`.
  static String draftOf(String spec) => 'draft/$spec';
}

/// A folder of the docs that does not change: a version of the spec, or an
/// earlier version of an implementation. Its manifest of hashes says so.
final class FrozenFolder {
  const FrozenFolder(this.what, this.path, this.languages);

  /// `2.0`, or `flutter 1.0`.
  final String what;

  /// Inside `site/content/<language>/`.
  final String path;
  final List<String> languages;
}

/// The repository the checks look at.
final class DocsRepo {
  /// [examplesDir] is where the clones of the examples are (see
  /// [ExampleRepo]): `KITSUNE_EXAMPLES`, or else the folder that holds this
  /// repository.
  DocsRepo(String root, {String? examplesDir})
    : root = p.normalize(p.absolute(root)),
      examplesDir = p.normalize(
        p.absolute(
          examplesDir ??
              Platform.environment['KITSUNE_EXAMPLES'] ??
              p.join(root, '..'),
        ),
      );

  /// Languages of the docs. The first one is the source: the others are
  /// translations of it.
  static const languages = ['es', 'en'];
  static String get sourceLanguage => languages.first;

  /// Markdown files at the root that the checks also read.
  static const rootMarkdown = [
    'README.md',
    'README.es.md',
    'AGENTS.md',
    'CLAUDE.md',
    'CHANGELOG.md',
    'CONTRIBUTING.md',
  ];

  final String root;

  /// The folder that holds a clone of each example, by its name.
  final String examplesDir;

  /// Where the docs live, from the root: the content of the site, which
  /// reads them from there.
  static const docsFolder = 'site/content';

  String get docsDir => p.join(root, docsFolder);

  /// Path relative to the root, always with `/`.
  String rel(String path) =>
      p.posix.joinAll(p.split(p.relative(path, from: root)));

  /// Every file under [dir], relative to it and with `/`, sorted.
  List<String> filesUnder(String dir) {
    final d = Directory(dir);
    if (!d.existsSync()) return const [];
    return [
      for (final e in d.listSync(recursive: true))
        if (e is File) p.posix.joinAll(p.split(p.relative(e.path, from: dir))),
    ]..sort();
  }

  /// Folders directly inside `site/content/`.
  List<String> get docsLanguages {
    final d = Directory(docsDir);
    if (!d.existsSync()) return const [];
    return [
      for (final e in d.listSync())
        if (e is Directory) p.basename(e.path),
    ]..sort();
  }

  final _docs = <String, MarkdownDoc>{};

  /// The Markdown document at [path] (absolute), read once.
  MarkdownDoc doc(String path) => _docs.putIfAbsent(
    p.normalize(path),
    () => MarkdownDoc.parse(File(path).readAsStringSync()),
  );

  /// Markdown files of one language: path inside `site/content/<language>/` → absolute path.
  Map<String, String> markdownOf(String language) {
    final dir = p.join(docsDir, language);
    return {
      for (final f in filesUnder(dir))
        if (f.endsWith('.md')) f: p.join(dir, f),
    };
  }

  /// Every Markdown file the checks read: the docs and the root ones.
  List<String> get allMarkdown => [
    for (final language in docsLanguages) ...markdownOf(language).values,
    for (final name in rootMarkdown)
      if (File(p.join(root, name)).existsSync()) p.join(root, name),
  ];

  /// Where `versions.yaml` is, from the root: inside the site, which
  /// publishes it.
  static const versionsPath = 'site/versions.yaml';

  File get versionsFile => File(p.join(root, versionsPath));

  /// The agent skills, one folder each, inside the site, which publishes them.
  static const skillsPath = 'site/skills';

  /// The skills written for the draft of the spec [spec], with the same
  /// folders inside as [skillsPath]: `site/draft/3.0/skills`.
  static String draftSkillsPath(String spec) =>
      'site/${Edition.draftOf(spec)}/skills';

  /// The repository of the agents, as `versions.yaml` declares it, if it does.
  AgentsRepository? get agentsRepository {
    final e = versions?['agents_repository'];
    if (e is! YamlMap || e['name'] == null || e['repo'] == null) return null;
    final tags = e['tags'];
    return AgentsRepository(
      e['name'].toString(),
      e['repo'].toString(),
      tags is YamlMap
          ? {
              for (final MapEntry(:key, :value) in tags.entries)
                key.toString(): value.toString(),
            }
          : const {},
    );
  }

  /// `versions.yaml`, or `null` if it is missing or broken (the versions
  /// check says why).
  late final YamlMap? versions = () {
    if (!versionsFile.existsSync()) return null;
    try {
      final node = loadYaml(versionsFile.readAsStringSync());
      return node is YamlMap ? node : null;
    } on YamlException {
      return null;
    }
  }();

  String? get currentVersion => versions?['current']?.toString();

  /// The address of the published site (`site` in `versions.yaml`), which
  /// the READMEs link to.
  String? get siteUrl => versions?['site']?.toString();

  /// The examples the docs include code from.
  List<ExampleRepo> get examples => examplesOf(versions);

  List<SpecVersion> get specs {
    final list = versions?['specs'];
    if (list is! YamlList) return const [];
    return [
      for (final e in list)
        if (e is YamlMap && e['version'] != null && e['path'] != null)
          SpecVersion(
            e['version'].toString(),
            e['path'].toString(),
            frozen: e['frozen'] == true,
            languages: e['languages'] is YamlList
                ? [for (final l in e['languages'] as YamlList) l.toString()]
                : languages,
          ),
    ];
  }

  /// The implementations `versions.yaml` lists, each with its version.
  List<Edition> get implementations {
    final list = versions?['implementations'];
    if (list is! YamlList) return const [];
    return [
      for (final e in list)
        ?_edition(e, e is YamlMap ? e['name']?.toString() : null),
    ];
  }

  /// Kitsune with agents, as `versions.yaml` declares it, if it does.
  Edition? get agents => _edition(versions?['agents'], 'agents');

  static Edition? _edition(Object? e, String? name) {
    if (e is! YamlMap || name == null) return null;
    final path = e['path'], version = e['version'], spec = e['spec'];
    if (version == null || spec == null) return null;
    // Kitsune with agents always has its pages; a technology may have none.
    if (path == null && name == 'agents') return null;
    final impls = e['implementations'];
    final tutorials = e['tutorials'];
    final archived = e['archived'];
    final draft = e['draft'];
    return Edition(
      name,
      path?.toString(),
      version.toString(),
      spec.toString(),
      draft: _drafted(draft, e, name),
      stage: e['stage']?.toString(),
      archived: archived is YamlList
          ? [for (final a in archived) ?_archived(a, name, path?.toString())]
          : const [],
      implementations: impls is YamlMap
          ? {
              for (final MapEntry(:key, :value) in impls.entries)
                key.toString(): value.toString(),
            }
          : const {},
      agent: e['agent']?.toString(),
      tutorials: tutorials is YamlList
          ? [
              for (final t in tutorials)
                if (t is YamlMap && t['name'] != null && t['path'] != null)
                  Tutorial(t['name'].toString(), t['path'].toString()),
            ]
          : const [],
    );
  }

  /// An earlier version of the implementation [name], whose current one is
  /// in [path]: inside its folder, the same folders as the current one.
  static Edition? _archived(Object? a, String name, String? path) {
    if (a is! YamlMap || a['version'] == null || a['spec'] == null) {
      return null;
    }
    final version = a['version'].toString();
    final root = Edition.archiveOf(name, version);
    final tutorials = a['tutorials'];
    return Edition(
      name,
      path == null ? null : '$root/$path',
      version,
      a['spec'].toString(),
      root: root,
      agent: a['agent'] == null ? null : '$root/${a['agent']}',
      agentTag: a['agent_tag']?.toString(),
      tutorials: tutorials is YamlList
          ? [
              for (final t in tutorials)
                if (t is YamlMap && t['name'] != null && t['path'] != null)
                  Tutorial(t['name'].toString(), '$root/${t['path']}'),
            ]
          : const [],
    );
  }

  /// **The draft of the edition [current]** (its entry in `versions.yaml`,
  /// named [name]), if it has one: `version` and `spec`, and its tutorials if
  /// they are not the current ones. Inside the folder of the draft, the same
  /// folders as the current one.
  static Edition? _drafted(Object? d, YamlMap current, String name) {
    if (d is! YamlMap || d['version'] == null || d['spec'] == null) {
      return null;
    }
    final spec = d['spec'].toString();
    final root = Edition.draftOf(spec);
    String? inside(Object? path) => path == null ? null : '$root/$path';
    final tutorials = d['tutorials'] ?? current['tutorials'];
    final impls = d['implementations'] ?? current['implementations'];
    return Edition(
      name,
      inside(current['path']),
      d['version'].toString(),
      spec,
      root: root,
      isDraft: true,
      stage: d['stage']?.toString(),
      implementations: impls is YamlMap
          ? {
              for (final MapEntry(:key, :value) in impls.entries)
                key.toString(): value.toString(),
            }
          : const {},
      // A draft may say it has no agent (`agent: ~`): its technology keeps
      // its tutorials, and the one agent of Kitsune with agents is not its.
      agent: inside(d.containsKey('agent') ? d['agent'] : current['agent']),
      tutorials: tutorials is YamlList
          ? [
              for (final t in tutorials)
                if (t is YamlMap && t['name'] != null && t['path'] != null)
                  Tutorial(t['name'].toString(), '$root/${t['path']}'),
            ]
          : const [],
    );
  }

  /// The folders that do not change: the frozen versions of the spec and
  /// the earlier versions of each implementation.
  List<FrozenFolder> get frozenFolders => [
    for (final s in specs)
      if (s.frozen) FrozenFolder(s.version, s.path, s.languages),
    for (final i in implementations)
      for (final a in i.archived)
        FrozenFolder('${i.name} ${a.version}', a.root, languages),
  ];

  /// Whether the file at [pathInLanguage] is inside a folder that does not
  /// change.
  bool isFrozen(String pathInLanguage) =>
      frozenFolders.any((f) => p.posix.isWithin(f.path, pathInLanguage));

  /// Where a link of the page [from] to [to] goes, both inside the content
  /// of [language]. [spec] is the version the page says it is written for.
  ///
  /// - **In an earlier version of an implementation, what its folder does
  ///   not hold is read from the root**: its pages were copied as they were,
  ///   and `../../spec/` still means the spec.
  /// - **A link to the spec goes to the version the page is written for**:
  ///   from a page for 2.1, once 2.1 is archived, `spec/x.md` is
  ///   `archive/2.1/x.md`. Not from inside a version of the spec, whose links
  ///   say where they go.
  String linkTarget(String language, String from, String to, {String? spec}) {
    var target = to;
    for (final i in implementations) {
      for (final a in i.archived) {
        if (p.posix.isWithin(a.root, from) &&
            p.posix.isWithin(a.root, target) &&
            !_exists(language, target)) {
          target = p.posix.relative(target, from: a.root);
        }
      }
    }
    // In a draft, what it does not hold yet is read from the root: the link
    // is already the one it will be, and goes to the current page meanwhile.
    for (final s in specs) {
      if (s.draftRoot case final root?
          when p.posix.isWithin(root, from) &&
              p.posix.isWithin(root, target) &&
              !_exists(language, target)) {
        target = p.posix.relative(target, from: root);
      }
    }
    final current = specs.where((s) => s.version == currentVersion).firstOrNull;
    final written = specs.where((s) => s.version == spec).firstOrNull;
    if (current != null &&
        written != null &&
        written != current &&
        (target == current.path || p.posix.isWithin(current.path, target)) &&
        !specs.any((s) => p.posix.isWithin(s.path, from))) {
      target = written.path + target.substring(current.path.length);
    }
    return target;
  }

  bool _exists(String language, String path) {
    final abs = p.join(docsDir, language, path);
    return File(abs).existsSync() || Directory(abs).existsSync();
  }

  /// The spec version a document cites rules of: its frontmatter `spec`, the
  /// version whose folder holds it, or the current one.
  SpecVersion? specOf(String language, String pathInLanguage, MarkdownDoc doc) {
    final declared = doc.frontmatter?['spec']?.toString();
    if (declared == 'none') return null;
    for (final s in specs) {
      if (declared == null && p.posix.isWithin(s.path, pathInLanguage)) {
        return s;
      }
      if (declared == s.version) return s;
    }
    if (declared != null) return null;
    for (final s in specs) {
      if (s.version == currentVersion) return s;
    }
    return null;
  }
}

/// The repository of the agents (`agents_repository` in `versions.yaml`):
/// one folder per implementation that has an agent, named after it, with its
/// `setup.dart` and its `VERSION`. Each agent has its own tag, and at that tag
/// its `VERSION` is its implementation's version.
final class AgentsRepository {
  const AgentsRepository(this.name, this.url, this.tags);

  /// The folder of its clone.
  final String name;
  final String url;

  /// The tag of each agent, by its implementation: `flutter` →
  /// `flutter-v1.0.0`.
  final Map<String, String> tags;
}
