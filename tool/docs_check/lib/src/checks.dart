import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'agent.dart';
import 'comments.dart';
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
        '${DocsRepo.docsFolder}/',
        '${DocsRepo.docsFolder}/ must hold exactly ${DocsRepo.languages.join(' and ')}; it holds ${found.isEmpty ? 'nothing' : found.join(', ')}',
      ),
    );
  }
  final source = DocsRepo.sourceLanguage;
  final sourceFiles = repo.filesUnder(p.join(repo.docsDir, source)).toSet();
  for (final language in DocsRepo.languages.skip(1)) {
    final files = repo.filesUnder(p.join(repo.docsDir, language)).toSet();
    // A version written only in other languages is not expected here
    // (versions reports it if its folder is).
    bool expected(String f) =>
        !repo.specs.any((s) => !s.isIn(language) && s.holds(f));
    for (final f in sourceFiles.difference(files).where(expected)) {
      out.add(
        Violation(
          'structure',
          '${DocsRepo.docsFolder}/$language/$f',
          'missing: ${DocsRepo.docsFolder}/$source/$f has no $language version',
        ),
      );
    }
    for (final f in files.difference(sourceFiles)) {
      out.add(
        Violation(
          'structure',
          '${DocsRepo.docsFolder}/$language/$f',
          'has no $source source: ${DocsRepo.docsFolder}/$source/$f does not exist',
        ),
      );
    }
  }
  for (final language in DocsRepo.languages) {
    for (final MapEntry(key: path, value: file)
        in repo.markdownOf(language).entries) {
      final doc = repo.doc(file);
      final where = '${DocsRepo.docsFolder}/$language/$path';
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
            'a translation needs `source_hash` (run: dart run docs_check:source_hash ${DocsRepo.docsFolder}/$source/$path)',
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
  final sourceWords = _proseWords(repo, source);
  for (final language in DocsRepo.languages.skip(1)) {
    final words = _proseWords(repo, language);
    for (final MapEntry(key: path, value: file)
        in repo.markdownOf(language).entries) {
      final sourceFile = sources[path];
      if (sourceFile == null) continue; // structure reports it
      final doc = repo.doc(file);
      final original = repo.doc(sourceFile);
      final where = '${DocsRepo.docsFolder}/$language/$path';
      final declared = doc.frontmatter?['source_hash'];
      final actual = hashText(File(sourceFile).readAsStringSync());
      if (declared is String && declared != actual) {
        out.add(
          Violation(
            'translations',
            where,
            'out of date: ${DocsRepo.docsFolder}/$source/$path changed since it was translated. Update the translation, then set source_hash: $actual',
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
      final untranslated = {
        for (final (_, line) in original.textLines)
          if (_soundsSpanish(line)) line.trim(),
      };
      final reported = <int>{};
      for (final (line, text) in doc.textLines) {
        if (!untranslated.contains(text.trim())) continue;
        reported.add(line);
        out.add(
          Violation(
            'translations',
            '$where:$line',
            'still in the language of the source: "${text.trim()}"',
          ),
        );
      }
      // The words of a block: one the source uses in its prose and no page of
      // this language does was left behind. A frozen page stays as it is.
      for (final (line, text)
          in path.startsWith('archive/')
              ? const <(int, String)>[]
              : doc.explanations) {
        if (reported.contains(line)) continue;
        final left = _wordsOf(text)
            .where((w) => sourceWords.contains(w) && !words.contains(w))
            .toSet();
        if (left.isEmpty) continue;
        out.add(
          Violation(
            'translations',
            '$where:$line',
            'still in the language of the source (${left.join(', ')}): "${text.trim()}"',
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

/// The words of the prose of the docs in [language], without the frozen pages.
Set<String> _proseWords(DocsRepo repo, String language) => {
  for (final MapEntry(key: path, value: file)
      in repo.markdownOf(language).entries)
    if (!path.startsWith('archive/'))
      for (final (_, line) in repo.doc(file).proseLines) ..._wordsOf(line),
};

/// The words of [text], of four letters or more, that are not code: neither
/// between backticks, nor part of a name or a path.
Iterable<String> _wordsOf(String text) =>
    RegExp(
          r'(?<![\p{L}\d_/.$@-])\p{L}\p{Ll}{3,}(?![\p{L}\d_/(-]|\.\p{L})',
          unicode: true,
        )
        .allMatches(text.replaceAll(RegExp(r'`[^`]*`|\]\([^)]*\)'), ' '))
        .map((m) => m[0]!.toLowerCase());

/// Whether [line] is a sentence in Spanish, and not a name or a path that is
/// written the same in every language: it has a letter only Spanish writes, or
/// two of its most common words. It does not see a loose word without an
/// accent.
bool _soundsSpanish(String line) =>
    RegExp('[áéíóúñ¿¡]', caseSensitive: false).hasMatch(line) ||
    RegExp(
          r'(?<![\w/.-])(el|la|los|las|un|una|del|al|que|se|su|con|por|para|de|en|es|y|lo)(?![\w/-])',
          caseSensitive: false,
        ).allMatches(line).length >=
        2;

// ---------------------------------------------------------------------------
// links · every relative link and image points to something that exists

List<Violation> checkLinks(DocsRepo repo) {
  final out = <Violation>[];
  for (final file in repo.allMarkdown) {
    final doc = repo.doc(file);
    final where = repo.rel(file);
    // A page of the docs: its language and its path inside it, for the
    // links that go somewhere else than they say (DocsRepo.linkTarget).
    final inDocs = p.isWithin(repo.docsDir, file)
        ? p.split(p.relative(file, from: repo.docsDir))
        : null;
    for (final link in doc.links) {
      final t = link.target;
      if (RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(t)) {
        continue;
      }
      final hash = t.indexOf('#');
      final pathPart = Uri.decodeFull(hash < 0 ? t : t.substring(0, hash));
      final anchor = hash < 0 ? null : t.substring(hash + 1);
      var target = pathPart.isEmpty
          ? file
          : p.normalize(
              pathPart.startsWith('/')
                  ? p.join(repo.root, pathPart.substring(1))
                  : p.join(p.dirname(file), pathPart),
            );
      if (inDocs != null) {
        final language = inDocs.first;
        final dir = p.join(repo.docsDir, language);
        if (p.isWithin(dir, target)) {
          final mapped = repo.linkTarget(
            language,
            p.posix.joinAll(inDocs.skip(1)),
            p.posix.joinAll(p.split(p.relative(target, from: dir))),
            spec: doc.frontmatter?['spec']?.toString(),
          );
          target = p.join(dir, mapped);
        }
      }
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
        final where = '${DocsRepo.docsFolder}/$language/$path';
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
              '${DocsRepo.docsFolder}/$language/${spec.path}',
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
            '${DocsRepo.docsFolder}/$language/${spec.path}',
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
      final where = '${DocsRepo.docsFolder}/$language/$path';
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
  for (final spec in repo.frozenFolders) {
    for (final language in spec.languages) {
      final dir = p.join(repo.docsDir, language, spec.path);
      final where = '${DocsRepo.docsFolder}/$language/${spec.path}';
      final manifest = File(p.join(dir, manifestName));
      if (!manifest.existsSync()) {
        out.add(
          Violation(
            'frozen',
            where,
            '${spec.what} is frozen but has no $manifestName',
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
            '${spec.what} is frozen: this file was added after it',
          ),
        );
      }
      for (final MapEntry(key: f, value: hash) in expected.entries) {
        if (!files.contains(f)) {
          out.add(
            Violation(
              'frozen',
              '$where/$f',
              '${spec.what} is frozen: this file was removed',
            ),
          );
        } else if (hashFile(p.join(dir, f)) != hash) {
          out.add(
            Violation(
              'frozen',
              '$where/$f',
              '${spec.what} is frozen: this file changed',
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
  const where = DocsRepo.versionsPath;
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
              'the folder of $version does not exist: ${DocsRepo.docsFolder}/$language/${e['path']}',
            ),
          );
        } else if (!spec.isIn(language) && exists) {
          out.add(
            Violation(
              'versions',
              where,
              '$version is not in $language, but ${DocsRepo.docsFolder}/$language/${e['path']} exists',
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
  const where = DocsRepo.versionsPath;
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
  // The earlier versions of each implementation: each one once, older than
  // the current one, and for a listed spec.
  for (final impl in implementations) {
    final seen = {impl.version};
    for (final a in impl.archived) {
      if (!seen.add(a.version)) {
        out.add(
          Violation(
            'versions',
            where,
            '${impl.name} ${a.version} is listed twice, or archived while it is the current one',
          ),
        );
      }
    }
    final raw = v['implementations'] is YamlList
        ? (v['implementations'] as YamlList).firstWhere(
            (e) => e is YamlMap && e['name']?.toString() == impl.name,
            orElse: () => null,
          )
        : null;
    final rawArchived = raw is YamlMap ? raw['archived'] : null;
    if (rawArchived != null &&
        (rawArchived is! YamlList ||
            rawArchived.length != impl.archived.length)) {
      out.add(
        Violation(
          'versions',
          where,
          '${impl.name}: each archived version needs `version` and `spec`',
        ),
      );
    }
  }
  final archived = [for (final impl in implementations) ...impl.archived];
  // What is being written for the draft of the spec: for a draft, and in its
  // languages.
  final drafts = [
    for (final impl in implementations) ?impl.draft,
    ?repo.agents?.draft,
  ];
  for (final d in drafts) {
    final spec = repo.specs.where((s) => s.version == d.spec).firstOrNull;
    if (spec != null && spec.draftRoot == null) {
      out.add(
        Violation(
          'versions',
          where,
          'the draft of ${d.name} is for spec ${d.spec}, which is not a draft in ${Edition.draftOf(d.spec)}/spec',
        ),
      );
    }
  }
  List<String> languagesOf(Edition ed) => ed.isDraft
      ? repo.specs.where((s) => s.version == ed.spec).firstOrNull?.languages ??
            DocsRepo.languages
      : DocsRepo.languages;
  final editions = [...implementations, ...archived, ...drafts, ?repo.agents];
  // The pages of an implementation's agent, in `site/content/<language>/<agent>`,
  // carry that implementation's version, not that of the agents; and so do
  // the pages of each of its tutorials.
  final pairedPages = [
    for (final impl in [
      ...implementations,
      ...archived,
      for (final i in implementations) ?i.draft,
    ]) ...[
      if (impl.agent case final agent?)
        Edition(
          '${impl.name} agent',
          agent,
          impl.version,
          impl.spec,
          isDraft: impl.isDraft,
        ),
      for (final t in impl.tutorials)
        Edition(
          '${impl.name} tutorial ${t.name}',
          t.path,
          impl.version,
          impl.spec,
          isDraft: impl.isDraft,
        ),
    ],
  ];
  // The tutorials go by technology: each one in a folder of its own inside
  // `tutorials/<implementation>/`, and each one named only once.
  for (final impl in implementations) {
    final raw = (v['implementations'] as YamlList).firstWhere(
      (e) => e is YamlMap && e['name']?.toString() == impl.name,
    );
    final rawTutorials = raw is YamlMap ? raw['tutorials'] : null;
    if (raw is YamlMap && raw.containsKey('tutorial')) {
      out.add(
        Violation(
          'versions',
          where,
          '${impl.name}: `tutorial` is now `tutorials`, a list of `name` and `path`',
        ),
      );
    }
    if (rawTutorials != null &&
        (rawTutorials is! YamlList ||
            rawTutorials.length != impl.tutorials.length)) {
      out.add(
        Violation(
          'versions',
          where,
          '${impl.name}: each tutorial needs `name` and `path`',
        ),
      );
    }
    final seen = <String>{};
    for (final t in impl.tutorials) {
      if (!seen.add(t.name)) {
        out.add(
          Violation(
            'versions',
            where,
            '${impl.name}: the tutorial ${t.name} is listed twice',
          ),
        );
      }
      if (p.posix.dirname(t.path) != impl.tutorialsFolder) {
        out.add(
          Violation(
            'versions',
            where,
            'the tutorial ${t.name} of ${impl.name} goes in a folder of its own inside ${impl.tutorialsFolder}/, not in ${t.path}',
          ),
        );
      }
    }
  }
  final owners = [...editions, ...pairedPages];
  final names = <String>{};
  for (final ed in owners) {
    if (pairedPages.contains(ed) || ed.frozen || ed.isDraft) {
      // Its name is its implementation's, checked there.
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
    // A technology without pages of its own has only its agent and its
    // tutorials, checked as paired pages.
    final edPath = ed.path;
    if (edPath == null) continue;
    for (final language in languagesOf(ed)) {
      if (!Directory(p.join(repo.docsDir, language, edPath)).existsSync()) {
        out.add(
          Violation(
            'versions',
            where,
            'the folder of ${ed.name} does not exist: ${DocsRepo.docsFolder}/$language/$edPath',
          ),
        );
        continue;
      }
      repo.markdownOf(language).forEach((path, file) {
        if (!p.posix.isWithin(edPath, path)) return;
        // A page belongs to the most specific of them.
        final inner = owners.any(
          (o) =>
              o != ed &&
              o.path != null &&
              p.posix.isWithin(edPath, o.path!) &&
              p.posix.isWithin(o.path!, path),
        );
        if (inner) return;
        final fm = repo.doc(file).frontmatter;
        final version = fm?['version']?.toString();
        final spec = fm?['spec']?.toString();
        if (version != ed.version || spec != ed.spec) {
          out.add(
            Violation(
              'versions',
              '${DocsRepo.docsFolder}/$language/$path',
              'it is part of ${ed.name} ${ed.version}, for spec ${ed.spec}: its frontmatter needs `version: "${ed.version}"` and `spec: "${ed.spec}"`',
            ),
          );
        }
      });
    }
  }
  // An implementation's agent goes in pair with it: in the repository of the
  // agents, at the agent's tag, its `VERSION` is the implementation's.
  final agentsRepo = repo.agentsRepository;
  final agentSource = ExampleSource(repo);
  // Each version of the implementation, with its agent at its own tag: the
  // current one's in `agents_repository`, an earlier one's in `agent_tag`.
  for (final impl in [
    ...implementations,
    for (final i in implementations) ...i.archived,
  ]) {
    if (impl.agent == null) continue;
    final tag = impl.frozen ? impl.agentTag : agentsRepo?.tags[impl.name];
    if (agentsRepo == null || tag == null) {
      out.add(
        Violation(
          'versions',
          where,
          impl.frozen
              ? 'the agent of ${impl.name} ${impl.version} needs its `agent_tag`'
              : 'the agent of ${impl.name} needs its tag in `agents_repository`',
        ),
      );
      continue;
    }
    final clone = ExampleRepo(agentsRepo.name, agentsRepo.url, tag, impl.spec);
    final problem = agentSource.cloneProblem(clone);
    if (problem != null) {
      out.add(Violation('versions', where, problem));
      continue;
    }
    final (version, _) = agentSource.file(clone, '${impl.name}/VERSION');
    final (setup, _) = agentSource.file(clone, '${impl.name}/setup.dart');
    final file = '${agentsRepo.name}:${impl.name}/VERSION';
    if (version == null || setup == null) {
      out.add(
        Violation(
          'versions',
          file,
          'the agent of ${impl.name} needs `${impl.name}/VERSION` and `${impl.name}/setup.dart` at $tag',
        ),
      );
      continue;
    }
    final got = version.trim();
    if (got != impl.version) {
      out.add(
        Violation(
          'versions',
          file,
          'the agent of ${impl.name} is $got at $tag, but ${impl.name} is ${impl.version}: they go in pair',
        ),
      );
    }
  }
  // An edition in alpha is a 0.x: its first stable version is a 1.0.
  for (final ed in [
    ...implementations,
    for (final i in implementations) ?i.draft,
    ?repo.agents,
    ?repo.agents?.draft,
  ]) {
    final stage = ed.stage;
    if (stage == null) continue;
    if (stage != 'alpha') {
      out.add(
        Violation(
          'versions',
          where,
          '${ed.name} ${ed.version} has `stage: $stage`; the only stage is `alpha`',
        ),
      );
    } else if (!ed.version.startsWith('0.')) {
      out.add(
        Violation(
          'versions',
          where,
          '${ed.name} ${ed.version} is in alpha, so its version is a 0.x',
        ),
      );
    }
  }
  // The one agent of Kitsune with agents, for any technology: in the
  // repository of the agents, at its tag (`agents` in `agents_repository`),
  // its version, its method, its setup and its skills are the site's.
  if (agentEdition(repo) case final ed?) {
    final tag = agentsRepo?.tags['agents'];
    if (agentsRepo == null || tag == null) {
      out.add(
        Violation(
          'versions',
          where,
          'the agent of Kitsune with agents ${ed.version} needs its tag in `agents_repository` (`agents:`)',
        ),
      );
    } else {
      final clone = ExampleRepo(agentsRepo.name, agentsRepo.url, tag, ed.spec);
      final problem = agentSource.cloneProblem(clone);
      if (problem != null) {
        out.add(Violation('versions', where, problem));
      } else {
        agentDifferences(repo, ed, agentSource, clone).forEach((path, why) {
          out.add(
            Violation(
              'versions',
              '${agentsRepo.name}:$path',
              '$why: run `dart run docs_check:agent` into the clone, commit and move the tag',
            ),
          );
        });
      }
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
  // Each skill says what it is written for, as the agents do; those written
  // for the draft of the spec, in its folder, what its draft says.
  for (final (folder, edition) in [
    (DocsRepo.skillsPath, agents),
    if (agents.draft case final d?) (DocsRepo.draftSkillsPath(d.spec), d),
  ]) {
    final skills = p.join(repo.root, folder);
    if (!Directory(skills).existsSync()) continue;
    for (final f in repo.filesUnder(skills)) {
      if (p.posix.basename(f) != 'SKILL.md') continue;
      final file = '$folder/$f';
      final meta = repo.doc(p.join(skills, f)).frontmatter?['metadata'];
      final wanted = <String, String>{
        'version': edition.version,
        'spec': edition.spec,
        // `kitsune-flutter` is written for Kitsune for Flutter.
        for (final MapEntry(:key, :value) in edition.implementations.entries)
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
  }
  return out;
}

/// A migration guide says which version it goes from and to, so the site
/// shows it next to both. Also the ones written for a draft, in its folder:
/// `draft/3.0/migration/`.
List<Violation> _checkMigrations(DocsRepo repo) {
  final out = <Violation>[];
  final folders = [
    'migration',
    for (final s in repo.specs)
      if (s.draftRoot case final root?) '$root/migration',
  ];
  for (final language in DocsRepo.languages) {
    repo.markdownOf(language).forEach((path, file) {
      if (!folders.any((f) => p.posix.isWithin(f, path))) return;
      final fm = repo.doc(file).frontmatter;
      for (final key in ['from', 'to']) {
        final version = fm?[key]?.toString();
        if (version == null || !repo.specs.any((s) => s.version == version)) {
          out.add(
            Violation(
              'versions',
              '${DocsRepo.docsFolder}/$language/$path',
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
    for (final name in DocsRepo.rootMarkdown)
      if (File(p.join(repo.root, name)).existsSync()) p.join(repo.root, name),
  ];
  final site = p.join(repo.root, 'site');
  for (final f in repo.filesUnder(site)) {
    if (f.startsWith('build/') ||
        f.startsWith('.dart_tool/') ||
        f.contains('/.dart_tool/')) {
      continue;
    }
    if (text.contains(p.extension(f).toLowerCase())) out.add(p.join(site, f));
  }
  // The content lives inside the site: each file once.
  return [
    ...{for (final f in out) p.normalize(f)},
  ];
}

/// What the private check reads, each with where it is: the public text
/// files of this repository, and those of the repository of the agents at the
/// tag of each agent, which is published too.
Iterable<(String, String)> _publicTexts(DocsRepo repo) sync* {
  for (final file in _publicTextFiles(repo)) {
    yield (repo.rel(file), File(file).readAsStringSync());
  }
  final agents = repo.agentsRepository;
  if (agents == null) return;
  final source = ExampleSource(repo);
  for (final tag in {...agents.tags.values}) {
    final clone = ExampleRepo(agents.name, agents.url, tag, '');
    if (source.cloneProblem(clone) != null) continue;
    for (final path in source.filesAt(clone)) {
      if (path == 'LICENSE') continue;
      final (text, _) = source.file(clone, path);
      if (text != null) yield ('${agents.name}@$tag:$path', text);
    }
  }
}

/// The one line that names a person on purpose: the author, as the footer of
/// the site signs them.
bool _isAuthorLine(String where, String line) =>
    where == 'site/lib/configs/constants/site/site_constant_config.dart' &&
    line.trimLeft().startsWith('static const authorName =');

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
  for (final (where, text) in _publicTexts(repo)) {
    final lines = normalizeNewlines(text).split('\n');
    for (var i = 0; i < lines.length; i++) {
      for (final m in token.allMatches(lines[i])) {
        final reason = words[hashText(m.group(0)!.toLowerCase())];
        if (reason != null && !_isAuthorLine(where, lines[i])) {
          out.add(
            Violation(
              'private',
              where,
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
              where,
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
  const where = DocsRepo.versionsPath;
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
  if (declared is YamlList) {
    for (final d in declared) {
      if (d is YamlMap &&
          d['draft'] != null &&
          repo.examples.any((e) => e.name == d['name'] && e.draft == null)) {
        out.add(
          Violation(
            'includes',
            where,
            'the draft of ${d['name']} needs `tag` and `implements`',
          ),
        );
      }
    }
  }
  final source = ExampleSource(repo);
  final unreadable = <String>{};
  for (final e in repo.examples.expand(withDraft)) {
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
      unreadable.add('${e.name}@${e.tag}');
      out.add(Violation('includes', where, problem));
      continue;
    }
    final (spec, said) = source.specOf(e);
    if (spec != e.implements) {
      out.add(
        Violation(
          'includes',
          where,
          '${e.name} at ${e.tag} says in $said that it '
              'implements ${spec ?? 'nothing'}, not ${e.implements}',
        ),
      );
    }
    // And the version of the implementation whose tutorial it builds:
    // `kitsune: flutter: "1.0"`. Since 3.0 an example declares only its
    // Base, in kitsune.json: the version of its tutorial is the tutorial's.
    final (pubspec, _) = source.file(e, 'pubspec.yaml');
    final declaresKitsune = said.startsWith('pubspec.yaml');
    for (final impl
        in declaresKitsune ? repo.implementations : const <Edition>[]) {
      if (!impl.tutorials.any((t) => t.name == e.name)) continue;
      final said = pubspec == null
          ? null
          : RegExp(
              '^kitsune:\\s*\\n(?:[ \\t]+.*\\n)*?[ \\t]+${RegExp.escape(impl.name)}:\\s*"?([\\d.]+)"?',
              multiLine: true,
            ).firstMatch(pubspec)?[1];
      if (said != impl.version) {
        out.add(
          Violation(
            'includes',
            where,
            '${e.name} at ${e.tag} says in pubspec.yaml (kitsune: ${impl.name}:) '
                'that it follows ${impl.name} ${said ?? 'nothing'}, not ${impl.version}',
          ),
        );
      }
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
    for (final language in screenshotLanguages(repo, e)) {
      final dir = p.join(repo.docsDir, language, copies);
      final at = '${DocsRepo.docsFolder}/$language/$copies';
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
  final shown = <String, Set<String>>{};
  for (final language in repo.docsLanguages) {
    for (final MapEntry(key: path, value: file)
        in repo.markdownOf(language).entries) {
      // A frozen version keeps the code of its example as it was: its
      // manifest guards it, and the example's tag moved on.
      if (repo.isFrozen(path)) continue;
      final at = '${DocsRepo.docsFolder}/$language/$path';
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
        final from = source.example(include.example, at: path);
        if (from != null && unreadable.contains('${from.name}@${from.tag}')) {
          continue;
        }
        final (original, problem) = source.code(include, at: path);
        if (original == null) {
          out.add(Violation('includes', at, problem!, line: include.line));
          continue;
        }
        final (code, missing) = source.inLanguage(
          include,
          original,
          language,
          at: path,
        );
        shown
            .putIfAbsent('$language/${include.example}', () => {})
            .addAll(
              commentsOf(
                original,
                yaml: !include.path.endsWith('.dart'),
              ).map((c) => c.text),
            );
        for (final comment in missing) {
          out.add(
            Violation(
              'includes',
              at,
              'a comment of ${include.source} is not in '
                  '${commentsPath(language, include.example)}: "$comment"',
              line: include.line,
            ),
          );
        }
        if (code != include.code) {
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
  // A translation no page shows is of a comment that changed or is gone.
  for (final e in repo.examples) {
    if (unreadable.contains('${e.name}@${e.tag}')) continue;
    for (final language in repo.docsLanguages) {
      final comments = source.commentsIn(e, language)?.keys ?? const [];
      for (final comment in comments) {
        if (shown['$language/${e.name}']?.contains(comment) ?? false) continue;
        out.add(
          Violation(
            'includes',
            commentsPath(language, e.name),
            'no page shows this comment of ${e.name}: "$comment"',
          ),
        );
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
