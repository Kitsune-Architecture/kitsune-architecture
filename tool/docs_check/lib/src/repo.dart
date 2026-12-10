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

  /// Folder of this version inside `docs/<language>/`.
  final String path;

  /// A frozen version cannot change: its manifest of hashes says so.
  final bool frozen;

  /// The languages it is written in: all of them, unless `versions.yaml`
  /// says otherwise (a version from before the translations, kept as it was).
  final List<String> languages;

  bool isIn(String language) => languages.contains(language);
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
    this.tutorial,
  });

  /// `flutter`, or `agents`.
  final String name;

  /// Folder inside `docs/<language>/`.
  final String path;
  final String version;

  /// The version of the spec it implements or is written for.
  final String spec;

  /// For the agents: the version of each implementation it is written for.
  final Map<String, String> implementations;

  /// For an implementation: the folder of its agent, from the root of the
  /// repository (`agents/flutter`), if it has one. Its `VERSION` goes in pair
  /// with the implementation's.
  final String? agent;

  /// For an implementation: the folder of its tutorial inside
  /// `docs/<language>/` (`tutorials/flutter`), if it has one. Its pages carry
  /// the implementation's version.
  final String? tutorial;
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

  String get docsDir => p.join(root, 'docs');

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

  /// Folders directly inside `docs/`.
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

  /// Markdown files of one language: path inside `docs/<language>/` → absolute path.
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

  File get versionsFile => File(p.join(root, 'versions.yaml'));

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
    if (path == null || version == null || spec == null) return null;
    final impls = e['implementations'];
    return Edition(
      name,
      path.toString(),
      version.toString(),
      spec.toString(),
      implementations: impls is YamlMap
          ? {
              for (final MapEntry(:key, :value) in impls.entries)
                key.toString(): value.toString(),
            }
          : const {},
      agent: e['agent']?.toString(),
      tutorial: e['tutorial']?.toString(),
    );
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
