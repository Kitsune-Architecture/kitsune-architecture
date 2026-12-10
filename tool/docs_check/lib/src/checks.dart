import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'includes.dart';
import 'markdown.dart';
import 'repo.dart';

/// A check: what it is called and what it finds.
typedef Check = List<Violation> Function(DocsRepo repo);

/// Every check, in the order they report.
const Map<String, Check> allChecks = {
  'structure': checkStructure,
  'translations': checkTranslations,
  'links': checkLinks,
  'rules': checkRules,
  'frozen': checkFrozen,
  'versions': checkVersions,
  'private': checkPrivate,
  'includes': checkIncludes,
};

/// Runs every check (or the ones named) and returns what they found.
List<Violation> runChecks(DocsRepo repo, [Iterable<String>? only]) => [
  for (final MapEntry(:key, :value) in allChecks.entries)
    if (only == null || only.contains(key)) ...value(repo),
];

// ---------------------------------------------------------------------------
// structure · the same files in every language, each with its frontmatter

List<Violation> checkStructure(DocsRepo repo) {
  final out = <Violation>[];
  final found = repo.docsLanguages;
  if (found.join(',') != ([...DocsRepo.languages]..sort()).join(',')) {
    out.add(
      Violation(
        'structure',
        'docs/',
        'docs/ must hold exactly ${DocsRepo.languages.join(' and ')}; it holds ${found.isEmpty ? 'nothing' : found.join(', ')}',
      ),
    );
  }
  final source = DocsRepo.sourceLanguage;
  final sourceFiles = repo.filesUnder(p.join(repo.docsDir, source)).toSet();
  for (final language in DocsRepo.languages.skip(1)) {
    final files = repo.filesUnder(p.join(repo.docsDir, language)).toSet();
    // A version written only in other languages is not expected here
    // (versions reports it if its folder is).
    bool expected(String f) => !repo.specs.any(
      (s) => !s.isIn(language) && p.posix.isWithin(s.path, f),
    );
    for (final f in sourceFiles.difference(files).where(expected)) {
      out.add(
        Violation(
          'structure',
          'docs/$language/$f',
          'missing: docs/$source/$f has no $language version',
        ),
      );
    }
    for (final f in files.difference(sourceFiles)) {
      out.add(
        Violation(
          'structure',
          'docs/$language/$f',
          'has no $source source: docs/$source/$f does not exist',
        ),
      );
    }
  }
  for (final language in DocsRepo.languages) {
    for (final MapEntry(key: path, value: file)
        in repo.markdownOf(language).entries) {
      final doc = repo.doc(file);
      final where = 'docs/$language/$path';
      if (doc.frontmatterError != null) {
        out.add(Violation('structure', where, doc.frontmatterError!));
        continue;
      }
      final fm = doc.frontmatter;
      if (fm == null) {
        out.add(
          Violation(
            'structure',
            where,
            'no frontmatter (it needs at least `title`)',
          ),
        );
        continue;
      }
      if (fm['title'] is! String || (fm['title'] as String).trim().isEmpty) {
        out.add(Violation('structure', where, 'frontmatter needs a `title`'));
      }
      if (language != source && fm['source_hash'] is! String) {
        out.add(
          Violation(
            'structure',
            where,
            'a translation needs `source_hash` (run: dart run docs_check:source_hash docs/$source/$path)',
          ),
        );
      }
    }
  }
  return out;
}

// ---------------------------------------------------------------------------
// translations · each one says which source it translates, and matches its shape

List<Violation> checkTranslations(DocsRepo repo) {
  final out = <Violation>[];
  final source = DocsRepo.sourceLanguage;
  final sources = repo.markdownOf(source);
  for (final language in DocsRepo.languages.skip(1)) {
    for (final MapEntry(key: path, value: file)
        in repo.markdownOf(language).entries) {
      final sourceFile = sources[path];
      if (sourceFile == null) continue; // structure reports it
      final doc = repo.doc(file);
      final original = repo.doc(sourceFile);
      final where = 'docs/$language/$path';
      final declared = doc.frontmatter?['source_hash'];
      final actual = hashText(File(sourceFile).readAsStringSync());
      if (declared is String && declared != actual) {
        out.add(
          Violation(
            'translations',
            where,
            'out of date: docs/$source/$path changed since it was translated. Update the translation, then set source_hash: $actual',
          ),
        );
      }
      final shape = doc.headings.map((h) => h.level).join(',');
      final sourceShape = original.headings.map((h) => h.level).join(',');
      if (shape != sourceShape) {
        out.add(
          Violation(
            'translations',
            where,
            'headings differ from the source (${original.headings.length} in $source, ${doc.headings.length} here, or at other levels)',
          ),
        );
      }
      if (doc.codeBlockCount != original.codeBlockCount) {
        out.add(
          Violation(
            'translations',
            where,
            '${doc.codeBlockCount} code blocks here, ${original.codeBlockCount} in the source',
          ),
        );
      }
      final ids = {for (final (id, _) in doc.htmlIds) id};
      final sourceIds = {for (final (id, _) in original.htmlIds) id};
      if (ids.length != sourceIds.length || !ids.containsAll(sourceIds)) {
        out.add(
          Violation(
            'translations',
            where,
            'explicit ids differ from the source: ${_difference(sourceIds.difference(ids), ids.difference(sourceIds))}',
          ),
        );
      }
    }
  }
  return out;
}

// ---------------------------------------------------------------------------
// links · every relative link and image points to something that exists

List<Violation> checkLinks(DocsRepo repo) {
  final out = <Violation>[];
  for (final file in repo.allMarkdown) {
    final doc = repo.doc(file);
    final where = repo.rel(file);
    for (final link in doc.links) {
      final t = link.target;
      if (RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(t)) {
        continue;
      }
      final hash = t.indexOf('#');
      final pathPart = Uri.decodeFull(hash < 0 ? t : t.substring(0, hash));
      final anchor = hash < 0 ? null : t.substring(hash + 1);
      final target = pathPart.isEmpty
          ? file
          : p.normalize(
              pathPart.startsWith('/')
                  ? p.join(repo.root, pathPart.substring(1))
                  : p.join(p.dirname(file), pathPart),
            );
      if (!p.isWithin(repo.root, target) && target != repo.root) {
        out.add(
          Violation(
            'links',
            where,
            'leaves the repository: $t',
            line: link.line,
          ),
        );
        continue;
      }
      final exists =
          File(target).existsSync() || Directory(target).existsSync();
      if (!exists) {
        out.add(
          Violation(
            'links',
            where,
            '${link.isImage ? 'image' : 'link'} to a file that does not exist: $t',
            line: link.line,
          ),
        );
        continue;
      }
      if (anchor != null && anchor.isNotEmpty) {
        if (!target.endsWith('.md')) {
          out.add(
            Violation(
              'links',
              where,
              'anchor on a file that is not Markdown: $t',
              line: link.line,
            ),
          );
        } else if (!repo.doc(target).anchors.contains(decodeAnchor(anchor))) {
          out.add(
            Violation(
              'links',
              where,
              'anchor does not exist: $t',
              line: link.line,
            ),
          );
        }
      }
    }
  }
  return out;
}

// ---------------------------------------------------------------------------
// rules · each rule is defined once per version and language, with a stable id

final _ruleId = RegExp(r'^r(\d+)$');
final _ruleCitation = RegExp(r'\bR(\d+)\b');

List<Violation> checkRules(DocsRepo repo) {
  final out = <Violation>[];
  for (final spec in repo.specs) {
    final perLanguage = <String, Set<int>>{};
    for (final language in spec.languages) {
      final defined = <int, String>{};
      repo.markdownOf(language).forEach((path, file) {
        if (!p.posix.isWithin(spec.path, path)) return;
        final doc = repo.doc(file);
        final where = 'docs/$language/$path';
        for (final (id, line) in doc.htmlIds) {
          final m = _ruleId.firstMatch(id);
          if (m == null) continue;
          final n = int.parse(m.group(1)!);
          if (defined.containsKey(n)) {
            out.add(
              Violation(
                'rules',
                where,
                'R$n is defined twice in ${spec.version} ($language); the other one is in ${defined[n]}',
                line: line,
              ),
            );
          }
          defined[n] = where;
          final heading = doc.headings.where((h) => h.line > line).firstOrNull;
          if (heading == null ||
              !RegExp('^R$n\\b').hasMatch(heading.text) ||
              heading.line > line + 2) {
            out.add(
              Violation(
                'rules',
                where,
                'the id r$n must be followed by its heading, which starts with "R$n"',
                line: line,
              ),
            );
          }
        }
      });
      final numbers = defined.keys.toSet();
      perLanguage[language] = numbers;
      if (numbers.isNotEmpty) {
        final max = numbers.reduce((a, b) => a > b ? a : b);
        final missing = [
          for (var i = 1; i <= max; i++)
            if (!numbers.contains(i)) 'R$i',
        ];
        if (missing.isNotEmpty) {
          out.add(
            Violation(
              'rules',
              'docs/$language/${spec.path}',
              'rules are never renumbered or removed, but these are missing in ${spec.version}: ${missing.join(', ')}',
            ),
          );
        }
      }
    }
    final source = perLanguage[DocsRepo.sourceLanguage];
    if (source == null) continue; // versions reports it
    for (final language in spec.languages) {
      if (language == DocsRepo.sourceLanguage) continue;
      final these = perLanguage[language]!;
      if (these.length != source.length || !these.containsAll(source)) {
        out.add(
          Violation(
            'rules',
            'docs/$language/${spec.path}',
            'rules of ${spec.version} differ from the source: ${_difference(source.difference(these).map((n) => 'R$n'), these.difference(source).map((n) => 'R$n'))}',
          ),
        );
      }
    }
  }

  // Citations: every R<n> points to a rule of the version the document follows.
  final rulesOf = <String, Set<int>>{};
  for (final language in DocsRepo.languages) {
    repo.markdownOf(language).forEach((path, file) {
      final doc = repo.doc(file);
      final where = 'docs/$language/$path';
      final declared = doc.frontmatter?['spec']?.toString();
      if (declared != null &&
          declared != 'none' &&
          !repo.specs.any((s) => s.version == declared)) {
        out.add(
          Violation(
            'rules',
            where,
            'frontmatter `spec: $declared` is not a version in versions.yaml',
          ),
        );
        return;
      }
      final spec = repo.specOf(language, path, doc);
      if (spec == null) return;
      final known = rulesOf.putIfAbsent('$language ${spec.version}', () {
        final set = <int>{};
        repo.markdownOf(language).forEach((pth, f) {
          if (!p.posix.isWithin(spec.path, pth)) return;
          for (final (id, _) in repo.doc(f).htmlIds) {
            final m = _ruleId.firstMatch(id);
            if (m != null) set.add(int.parse(m.group(1)!));
          }
        });
        return set;
      });
      for (final (line, text) in doc.proseLines) {
        for (final m in _ruleCitation.allMatches(text)) {
          final n = int.parse(m.group(1)!);
          if (!known.contains(n)) {
            out.add(
              Violation(
                'rules',
                where,
                'cites R$n, which is not a rule of ${spec.version}',
                line: line,
              ),
            );
          }
        }
      }
    });
  }
  return out;
}

// ---------------------------------------------------------------------------
// frozen · a frozen version does not change: its manifest of hashes says so

const manifestName = 'MANIFEST.sha256';

/// The manifest of a folder: one `<sha256>  <path>` line per file.
String buildManifest(DocsRepo repo, String dir) {
  final lines = [
    for (final f in repo.filesUnder(dir))
      if (f != manifestName) '${hashFile(p.join(dir, f))}  $f',
  ];
  return '${lines.join('\n')}\n';
}

/// Hash of a file: text files with normalized line endings, the rest as bytes.
String hashFile(String path) {
  const text = {
    '.md',
    '.svg',
    '.txt',
    '.yaml',
    '.yml',
    '.json',
    '.html',
    '.css',
    '.dart',
    '.js',
  };
  final file = File(path);
  if (text.contains(p.extension(path).toLowerCase())) {
    return hashText(file.readAsStringSync());
  }
  return hashBytes(file.readAsBytesSync());
}

List<Violation> checkFrozen(DocsRepo repo) {
  final out = <Violation>[];
  for (final spec in repo.specs.where((s) => s.frozen)) {
    for (final language in spec.languages) {
      final dir = p.join(repo.docsDir, language, spec.path);
      final where = 'docs/$language/${spec.path}';
      final manifest = File(p.join(dir, manifestName));
      if (!manifest.existsSync()) {
        out.add(
          Violation(
            'frozen',
            where,
            '${spec.version} is frozen but has no $manifestName',
          ),
        );
        continue;
      }
      final expected = <String, String>{};
      for (final line in normalizeNewlines(
        manifest.readAsStringSync(),
      ).split('\n')) {
        final m = RegExp(r'^([0-9a-f]{64})  (.+)$').firstMatch(line);
        if (m != null) expected[m.group(2)!] = m.group(1)!;
      }
      final files = repo
          .filesUnder(dir)
          .where((f) => f != manifestName)
          .toSet();
      for (final f in files.difference(expected.keys.toSet())) {
        out.add(
          Violation(
            'frozen',
            '$where/$f',
            '${spec.version} is frozen: this file was added after it',
          ),
        );
      }
      for (final MapEntry(key: f, value: hash) in expected.entries) {
        if (!files.contains(f)) {
          out.add(
            Violation(
              'frozen',
              '$where/$f',
              '${spec.version} is frozen: this file was removed',
            ),
          );
        } else if (hashFile(p.join(dir, f)) != hash) {
          out.add(
            Violation(
              'frozen',
              '$where/$f',
              '${spec.version} is frozen: this file changed',
            ),
          );
        }
      }
    }
  }
  return out;
}

// ---------------------------------------------------------------------------
// versions · versions.yaml is valid and the READMEs name the current version

List<Violation> checkVersions(DocsRepo repo) {
  final out = <Violation>[];
  const where = 'versions.yaml';
  if (!repo.versionsFile.existsSync()) {
    return [const Violation('versions', where, 'missing')];
  }
  final v = repo.versions;
  if (v == null) {
    return [const Violation('versions', where, 'is not a valid YAML map')];
  }
  final list = v['specs'];
  if (list is! YamlList || list.isEmpty) {
    out.add(
      const Violation(
        'versions',
        where,
        '`specs` must list at least one version',
      ),
    );
  } else {
    final seen = <String>{};
    for (final e in list) {
      if (e is! YamlMap || e['version'] == null || e['path'] == null) {
        out.add(
          const Violation(
            'versions',
            where,
            'each spec needs `version` and `path`',
          ),
        );
        continue;
      }
      final version = e['version'].toString();
      if (!seen.add(version)) {
        out.add(
          Violation('versions', where, 'version $version is listed twice'),
        );
      }
      if (e['frozen'] != null && e['frozen'] is! bool) {
        out.add(
          Violation(
            'versions',
            where,
            '`frozen` of $version must be true or false',
          ),
        );
      }
      final languages = e['languages'];
      if (languages != null &&
          (languages is! YamlList ||
              !languages.contains(DocsRepo.sourceLanguage) ||
              languages.any((l) => !DocsRepo.languages.contains(l)))) {
        out.add(
          Violation(
            'versions',
            where,
            '`languages` of $version must list some of ${DocsRepo.languages.join(', ')}, ${DocsRepo.sourceLanguage} among them',
          ),
        );
        continue;
      }
      final spec = repo.specs.firstWhere((s) => s.version == version);
      for (final language in DocsRepo.languages) {
        final exists = Directory(
          p.join(repo.docsDir, language, e['path'].toString()),
        ).existsSync();
        if (spec.isIn(language) && !exists) {
          out.add(
            Violation(
              'versions',
              where,
              'the folder of $version does not exist: docs/$language/${e['path']}',
            ),
          );
        } else if (!spec.isIn(language) && exists) {
          out.add(
            Violation(
              'versions',
              where,
              '$version is not in $language, but docs/$language/${e['path']} exists',
            ),
          );
        }
      }
    }
  }
  final current = repo.currentVersion;
  if (current == null) {
    out.add(const Violation('versions', where, '`current` is missing'));
  } else {
    if (!repo.specs.any((s) => s.version == current)) {
      out.add(
        Violation(
          'versions',
          where,
          '`current: $current` is not one of `specs`',
        ),
      );
    }
    // "Kitsune 2.1" or "Kitsune Architecture 2.1", and not 2.10: a loose
    // "2.1" anywhere (a link, another version) would not say it is current.
    final named = RegExp(
      'Kitsune(?: Architecture)? ${RegExp.escape(current)}(?![0-9.])',
    );
    final site = repo.siteUrl;
    for (final readme in ['README.md', 'README.es.md']) {
      final f = File(p.join(repo.root, readme));
      if (!f.existsSync()) continue;
      final text = f.readAsStringSync();
      if (!named.hasMatch(text)) {
        out.add(
          Violation(
            'versions',
            readme,
            'does not name the current version as "Kitsune $current"',
          ),
        );
      }
      if (site != null && !text.contains(site)) {
        out.add(
          Violation(
            'versions',
            readme,
            'does not link the site of versions.yaml, $site',
          ),
        );
      }
    }
  }
  out
    ..addAll(_checkEditions(repo, v))
    ..addAll(_checkMigrations(repo));
  return out;
}

/// The implementations and Kitsune with agents: each one has a version, is
/// written for a listed spec, and every page of it says both.
List<Violation> _checkEditions(DocsRepo repo, YamlMap v) {
  final out = <Violation>[];
  const where = 'versions.yaml';
  bool listed(String version) => repo.specs.any((s) => s.version == version);

  final implementations = repo.implementations;
  final raw = v['implementations'];
  final rawCount = raw is YamlList ? raw.length : (raw == null ? 0 : 1);
  if (raw != null && (raw is! YamlList || implementations.length != rawCount)) {
    out.add(
      const Violation(
        'versions',
        where,
        'each implementation needs `name`, `path`, `version` and `spec`',
      ),
    );
  }
  if (v.containsKey('agents') && repo.agents == null) {
    out.add(
      const Violation(
        'versions',
        where,
        '`agents` needs `path`, `version` and `spec`',
      ),
    );
  }
  final editions = [...implementations, ?repo.agents];
  // The pages of an implementation's agent, in `docs/<language>/<agent>`,
  // carry that implementation's version, not that of the agents; and so do
  // the pages of its tutorial.
  final pairedPages = [
    for (final impl in implementations) ...[
      if (impl.agent case final agent?)
        Edition('${impl.name} agent', agent, impl.version, impl.spec),
      if (impl.tutorial case final tutorial?)
        Edition('${impl.name} tutorial', tutorial, impl.version, impl.spec),
    ],
  ];
  final owners = [...editions, ...pairedPages];
  final names = <String>{};
  for (final ed in owners) {
    if (pairedPages.contains(ed)) {
      // Its name and spec are its implementation's, checked there.
    } else if (!names.add(ed.name)) {
      out.add(Violation('versions', where, '${ed.name} is listed twice'));
    }
    if (!pairedPages.contains(ed) && !listed(ed.spec)) {
      out.add(
        Violation(
          'versions',
          where,
          '${ed.name} ${ed.version} is for spec ${ed.spec}, which is not one of `specs`',
        ),
      );
    }
    for (final language in DocsRepo.languages) {
      if (!Directory(p.join(repo.docsDir, language, ed.path)).existsSync()) {
        out.add(
          Violation(
            'versions',
            where,
            'the folder of ${ed.name} does not exist: docs/$language/${ed.path}',
          ),
        );
        continue;
      }
      repo.markdownOf(language).forEach((path, file) {
        if (!p.posix.isWithin(ed.path, path)) return;
        // A page belongs to the most specific of them.
        final inner = owners.any(
          (o) =>
              o != ed &&
              p.posix.isWithin(ed.path, o.path) &&
              p.posix.isWithin(o.path, path),
        );
        if (inner) return;
        final fm = repo.doc(file).frontmatter;
        final version = fm?['version']?.toString();
        final spec = fm?['spec']?.toString();
        if (version != ed.version || spec != ed.spec) {
          out.add(
            Violation(
              'versions',
              'docs/$language/$path',
              'it is part of ${ed.name} ${ed.version}, for spec ${ed.spec}: its frontmatter needs `version: "${ed.version}"` and `spec: "${ed.spec}"`',
            ),
          );
        }
      });
    }
  }
  // An implementation's agent goes in pair with it: the same version.
  for (final impl in implementations) {
    final agent = impl.agent;
    if (agent == null) continue;
    final version = File(p.join(repo.root, agent, 'VERSION'));
    final setup = File(p.join(repo.root, agent, 'setup.dart'));
    if (!version.existsSync() || !setup.existsSync()) {
      out.add(
        Violation(
          'versions',
          where,
          'the agent of ${impl.name} needs `$agent/VERSION` and `$agent/setup.dart`',
        ),
      );
      continue;
    }
    final got = version.readAsStringSync().trim();
    if (got != impl.version) {
      out.add(
        Violation(
          'versions',
          '$agent/VERSION',
          'the agent of ${impl.name} is $got, but ${impl.name} is ${impl.version}: they go in pair',
        ),
      );
    }
  }
  final agents = repo.agents;
  if (agents == null) return out;
  agents.implementations.forEach((name, version) {
    final impl = implementations.where((i) => i.name == name).firstOrNull;
    if (impl == null || impl.version != version) {
      out.add(
        Violation(
          'versions',
          where,
          'agents are written for $name $version, but versions.yaml has ${impl == null ? 'no $name' : '$name ${impl.version}'}',
        ),
      );
    }
  });
  // Each skill says what it is written for, as the agents do.
  final skills = p.join(repo.root, 'skills');
  for (final f in repo.filesUnder(skills)) {
    if (p.posix.basename(f) != 'SKILL.md') continue;
    final file = 'skills/$f';
    final meta = repo.doc(p.join(skills, f)).frontmatter?['metadata'];
    final wanted = <String, String>{
      'version': agents.version,
      'spec': agents.spec,
      // `kitsune-flutter` is written for Kitsune for Flutter.
      for (final MapEntry(:key, :value) in agents.implementations.entries)
        if (p.posix.dirname(f) == 'kitsune-$key') key: value,
    };
    for (final MapEntry(:key, :value) in wanted.entries) {
      final got = meta is YamlMap ? meta[key]?.toString() : null;
      if (got != value) {
        out.add(
          Violation(
            'versions',
            file,
            'its `metadata` needs `$key: "$value"`, as versions.yaml says for the agents',
          ),
        );
      }
    }
  }
  return out;
}

/// A migration guide says which version it goes from and to, so the site
/// shows it next to both.
List<Violation> _checkMigrations(DocsRepo repo) {
  final out = <Violation>[];
  for (final language in DocsRepo.languages) {
    repo.markdownOf(language).forEach((path, file) {
      if (!p.posix.isWithin('migration', path)) return;
      final fm = repo.doc(file).frontmatter;
      for (final key in ['from', 'to']) {
        final version = fm?[key]?.toString();
        if (version == null || !repo.specs.any((s) => s.version == version)) {
          out.add(
            Violation(
              'versions',
              'docs/$language/$path',
              'a migration guide needs `$key:` in its frontmatter, a version of `specs`',
            ),
          );
        }
      }
    });
  }
  return out;
}

// ---------------------------------------------------------------------------
// private · nothing private reaches the public docs

/// Text files the private check reads.
List<String> _publicTextFiles(DocsRepo repo) {
  const text = {
    '.md',
    '.svg',
    '.txt',
    '.yaml',
    '.yml',
    '.json',
    '.html',
    '.css',
    '.dart',
    '.js',
  };
  final out = <String>[
    for (final f in repo.filesUnder(repo.docsDir))
      if (text.contains(p.extension(f).toLowerCase())) p.join(repo.docsDir, f),
    for (final name in [...DocsRepo.rootMarkdown, 'versions.yaml'])
      if (File(p.join(repo.root, name)).existsSync()) p.join(repo.root, name),
  ];
  // The agent skills and the agents are read and installed outside this
  // repository.
  for (final folder in ['skills', 'agents']) {
    for (final f in repo.filesUnder(p.join(repo.root, folder))) {
      if (text.contains(p.extension(f).toLowerCase()) ||
          p.extension(f).isEmpty) {
        out.add(p.join(repo.root, folder, f));
      }
    }
  }
  final site = p.join(repo.root, 'site');
  for (final f in repo.filesUnder(site)) {
    if (f.startsWith('build/') ||
        f.startsWith('.dart_tool/') ||
        f.contains('/.dart_tool/')) {
      continue;
    }
    if (text.contains(p.extension(f).toLowerCase())) out.add(p.join(site, f));
  }
  return out;
}

List<Violation> checkPrivate(DocsRepo repo) {
  final out = <Violation>[];
  final config = File(p.join(repo.root, 'tool', 'docs_check', 'private.yaml'));
  if (!config.existsSync()) {
    return [
      const Violation('private', 'tool/docs_check/private.yaml', 'missing'),
    ];
  }
  final yaml = loadYaml(config.readAsStringSync()) as YamlMap;
  final words = <String, String>{
    for (final e in (yaml['hashed_words'] as YamlList? ?? YamlList()))
      (e as YamlMap)['sha256'].toString(): e['reason'].toString(),
  };
  final patterns = <RegExp, String>{
    for (final e in (yaml['patterns'] as YamlList? ?? YamlList()))
      RegExp(
        (e as YamlMap)['regex'].toString(),
        caseSensitive: e['case_sensitive'] == true,
        unicode: true,
      ): e['reason']
          .toString(),
  };
  final token = RegExp(r'[\p{L}\p{N}]+', unicode: true);
  for (final file in _publicTextFiles(repo)) {
    final lines = normalizeNewlines(File(file).readAsStringSync()).split('\n');
    for (var i = 0; i < lines.length; i++) {
      for (final m in token.allMatches(lines[i])) {
        final reason = words[hashText(m.group(0)!.toLowerCase())];
        if (reason != null) {
          out.add(
            Violation(
              'private',
              repo.rel(file),
              'a private word ($reason): "${m.group(0)}"',
              line: i + 1,
            ),
          );
        }
      }
      for (final MapEntry(key: re, value: reason) in patterns.entries) {
        final m = re.firstMatch(lines[i]);
        if (m != null) {
          out.add(
            Violation(
              'private',
              repo.rel(file),
              '$reason: "${m.group(0)}"',
              line: i + 1,
            ),
          );
        }
      }
    }
  }
  return out;
}

/// "missing a, b; extra c", leaving out the side that is empty.
String _difference(Iterable<Object> missing, Iterable<Object> extra) => [
  if (missing.isNotEmpty) 'missing ${missing.join(', ')}',
  if (extra.isNotEmpty) 'extra ${extra.join(', ')}',
].join('; ');

// ---------------------------------------------------------------------------
// includes · the code of the guides is the example's, at its tag

List<Violation> checkIncludes(DocsRepo repo) {
  final out = <Violation>[];
  const where = 'versions.yaml';
  final declared = repo.versions?['examples'];
  if (declared != null &&
      (declared is! YamlList || declared.length != repo.examples.length)) {
    out.add(
      const Violation(
        'includes',
        where,
        'each example needs `name`, `repo`, `tag` and `implements`',
      ),
    );
  }
  final source = ExampleSource(repo);
  final unreadable = <String>{};
  for (final e in repo.examples) {
    if (!repo.specs.any((s) => s.version == e.implements)) {
      out.add(
        Violation(
          'includes',
          where,
          '${e.name} implements ${e.implements}, which is not one of `specs`',
        ),
      );
    }
    final problem = source.cloneProblem(e);
    if (problem != null) {
      unreadable.add(e.name);
      out.add(Violation('includes', where, problem));
      continue;
    }
    final (pubspec, _) = source.file(e, 'pubspec.yaml');
    final spec = pubspec == null
        ? null
        : RegExp(
            r'^kitsune:\s*\n\s+spec:\s*"?([\d.]+)"?',
            multiLine: true,
          ).firstMatch(pubspec)?[1];
    if (spec != e.implements) {
      out.add(
        Violation(
          'includes',
          where,
          '${e.name} at ${e.tag} says in pubspec.yaml (kitsune: spec:) that it '
              'implements ${spec ?? 'nothing'}, not ${e.implements}',
        ),
      );
    }
    final copies = e.screenshots;
    if (copies == null) continue;
    final images = source.screenshotsOf(e);
    if (images.isEmpty) {
      out.add(
        Violation(
          'includes',
          where,
          '${e.name} has no ${ExampleRepo.screenshotsInExample}/ at ${e.tag}',
        ),
      );
    }
    for (final language in repo.docsLanguages) {
      final dir = p.join(repo.docsDir, language, copies);
      final at = 'docs/$language/$copies';
      for (final MapEntry(key: name, value: bytes) in images.entries) {
        final f = File(p.join(dir, name));
        if (!f.existsSync() || !sameBytes(f.readAsBytesSync(), bytes)) {
          out.add(
            Violation(
              'includes',
              '$at/$name',
              'is not the screenshot of ${e.name} at ${e.tag}: run '
                  '`dart run docs_check:includes` to copy it',
            ),
          );
        }
      }
      for (final name in repo.filesUnder(dir)) {
        if (!images.containsKey(name)) {
          out.add(
            Violation(
              'includes',
              '$at/$name',
              'is not a screenshot of ${e.name} at ${e.tag}',
            ),
          );
        }
      }
    }
  }
  for (final language in repo.docsLanguages) {
    for (final MapEntry(key: path, value: file)
        in repo.markdownOf(language).entries) {
      final at = 'docs/$language/$path';
      for (final include in includesOf(repo.doc(file))) {
        if (include.fence == null) {
          out.add(
            Violation(
              'includes',
              at,
              'no code block under the include of ${include.source}',
              line: include.line,
            ),
          );
          continue;
        }
        if (unreadable.contains(include.example)) continue;
        final (code, problem) = source.code(include);
        if (code == null) {
          out.add(Violation('includes', at, problem!, line: include.line));
        } else if (code != include.code) {
          out.add(
            Violation(
              'includes',
              at,
              'the block is not ${include.source} at its tag: run '
                  '`dart run docs_check:includes` to write it',
              line: include.line,
            ),
          );
        }
      }
    }
  }
  return out;
}

/// An anchor as a heading's slug: `%C3%AD` and a written `í` are the same.
/// GitHub, and the browsers, take both.
String decodeAnchor(String anchor) {
  if (!anchor.contains('%')) return anchor;
  try {
    return Uri.decodeComponent(anchor);
  } on ArgumentError {
    return anchor;
  }
}
