import 'dart:io';

import 'package:path/path.dart' as p;

import 'checks.dart';
import 'markdown.dart';
import 'repo.dart';

/// Why an implementation could not be archived. Nothing was changed.
final class ArchiveError implements Exception {
  const ArchiveError(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Archives the current version of the implementation [name] and makes
/// [next] the current one, for the spec [spec] (by default, the same one).
///
/// 1. **Copies it whole**, in every language, to `archive/<name>/<version>/`:
///    its pages, its agent's and its tutorials', with the same folders
///    inside. They are copied as they are: their links still work
///    ([DocsRepo.linkTarget]).
/// 2. **Freezes the copy** with its manifest.
/// 3. **Lists it** in `versions.yaml`, under the implementation's
///    `archived`, with its agent's tag.
/// 4. **Raises the current one** to [next]: in `versions.yaml` and in the
///    frontmatter of its pages; a translation that was up to date gets the
///    `source_hash` of its source's new frontmatter.
///
/// Returns what is left to do by hand: what changes in the content of the
/// new version is not for a tool to decide.
List<String> archiveImplementation(
  DocsRepo repo,
  String name, {
  required String next,
  String? spec,
}) {
  final impl = repo.implementations.where((i) => i.name == name).firstOrNull;
  if (impl == null) {
    throw ArchiveError('versions.yaml lists no implementation $name');
  }
  if (next == impl.version || impl.archived.any((a) => a.version == next)) {
    throw ArchiveError('$name $next already exists');
  }
  final newSpec = spec ?? impl.spec;
  if (!repo.specs.any((s) => s.version == newSpec)) {
    throw ArchiveError('spec $newSpec is not one of `specs` in versions.yaml');
  }
  final root = Edition.archiveOf(name, impl.version);
  final folders = [
    ?impl.path,
    ?impl.agent,
    for (final t in impl.tutorials) t.path,
  ];
  for (final language in DocsRepo.languages) {
    if (Directory(p.join(repo.docsDir, language, root)).existsSync()) {
      throw ArchiveError(
        '${DocsRepo.docsFolder}/$language/$root already exists: '
        '$name ${impl.version} is already archived',
      );
    }
    for (final f in folders) {
      if (!Directory(p.join(repo.docsDir, language, f)).existsSync()) {
        throw ArchiveError(
          '${DocsRepo.docsFolder}/$language/$f does not exist',
        );
      }
    }
  }
  final tag = repo.agentsRepository?.tags[name];
  if (impl.agent != null && tag == null) {
    throw ArchiveError(
      'the agent of $name needs its tag in `agents_repository`, to keep it '
      'with the archived version',
    );
  }
  final versions = repo.versionsFile.readAsStringSync();
  final newVersions = _versionsAfter(
    versions,
    impl,
    next: next,
    spec: newSpec,
    agentTag: tag,
  );

  // 1 and 2 · the copy, frozen.
  for (final language in DocsRepo.languages) {
    final dir = p.join(repo.docsDir, language);
    for (final f in folders) {
      _copy(Directory(p.join(dir, f)), Directory(p.join(dir, root, f)));
    }
    final copy = p.join(dir, root);
    File(p.join(copy, manifestName))
        .writeAsStringSync(buildManifest(repo, copy));
  }

  // 3 · versions.yaml.
  repo.versionsFile.writeAsStringSync(newVersions);

  // 4 · the current pages, at their new version.
  final source = DocsRepo.sourceLanguage;
  final hashes = <String, (String, String)>{};
  for (final language in DocsRepo.languages) {
    repo.markdownOf(language).forEach((path, file) {
      if (!folders.any((f) => p.posix.isWithin(f, path))) return;
      if (p.posix.isWithin(root, path)) return;
      final before = File(file).readAsStringSync();
      final after = _raised(before, impl, next: next, spec: newSpec);
      if (after == before) return;
      File(file).writeAsStringSync(after);
      if (language == source) {
        hashes[path] = (hashText(before), hashText(after));
      }
    });
  }
  for (final language in DocsRepo.languages.skip(1)) {
    repo.markdownOf(language).forEach((path, file) {
      final pair = hashes[path];
      if (pair == null) return;
      final (before, after) = pair;
      final text = File(file).readAsStringSync();
      // Only one that was up to date: one that was not still says so.
      final updated = text.replaceFirst(
        RegExp('^source_hash: "?$before"?\$', multiLine: true),
        'source_hash: $after',
      );
      if (updated != text) File(file).writeAsStringSync(updated);
    });
  }

  // What still names the old version, in the source: whether it should say
  // the new one is for whoever writes it to decide.
  final old = RegExp('(?<![\\d.])${RegExp.escape(impl.version)}(?![\\d.])');
  final mentions = <String>[];
  repo.markdownOf(source).forEach((path, file) {
    if (!folders.any((f) => p.posix.isWithin(f, path))) return;
    if (p.posix.isWithin(root, path)) return;
    final lines = File(file).readAsLinesSync();
    for (final (i, line) in lines.indexed) {
      if (old.hasMatch(line) && !line.startsWith('version:')) {
        mentions.add('  ${DocsRepo.docsFolder}/$source/$path:${i + 1}');
      }
    }
  });

  final title = '${name[0].toUpperCase()}${name.substring(1)}';
  return [
    'Archived: $name ${impl.version}, frozen in ${DocsRepo.docsFolder}/<language>/$root.',
    'Now $name $next, for spec $newSpec: in versions.yaml and in the frontmatter of its pages.',
    'Left to do by hand:',
    '- Write what changes in $name $next, and say it in the version table of '
        '${impl.path ?? impl.tutorials.firstOrNull?.path ?? impl.agent}/index.md, '
        'with a link to the archived one.',
    if (impl.agent != null)
      '- In ${repo.agentsRepository!.name}: $name/VERSION says $next; commit, '
          'tag it, and put the tag in `agents_repository` (versions.yaml).',
    '- Kitsune with agents and the skill kitsune-$name say which version of '
        'Kitsune for $title they are written for (`agents` in versions.yaml, '
        'the skills\' `metadata`).',
    '- Each example of a tutorial says it in its pubspec.yaml '
        '(kitsune: $name: "$next"), at the tag versions.yaml gives it.',
    if (mentions.isNotEmpty) ...[
      '- These lines still say ${impl.version}; change the ones that speak of the '
          'current version (and their translations):',
      ...mentions,
    ],
    '- Then: dart run docs_check',
  ];
}

/// Copies [from] into [to], file by file.
void _copy(Directory from, Directory to) {
  for (final e in from.listSync(recursive: true)) {
    if (e is! File) continue;
    final target = File(p.join(to.path, p.relative(e.path, from: from.path)));
    target.parent.createSync(recursive: true);
    e.copySync(target.path);
  }
}

/// [text] with the `version` and `spec` of its frontmatter at [next] and
/// [spec], if they were [impl]'s; and its title, and its first heading, if
/// they end in its version: `Kitsune para Flutter 1.0`.
String _raised(
  String text,
  Edition impl, {
  required String next,
  required String spec,
}) {
  final m = RegExp(
    r'^---\r?\n[\s\S]*?\r?\n---',
    multiLine: false,
  ).matchAsPrefix(text);
  if (m == null) return text;
  final front = m[0]!
      .replaceFirst(
        RegExp('^version: "${RegExp.escape(impl.version)}"', multiLine: true),
        'version: "$next"',
      )
      .replaceFirst(
        RegExp('^spec: "${RegExp.escape(impl.spec)}"', multiLine: true),
        'spec: "$spec"',
      )
      .replaceFirstMapped(
        RegExp(
          '^(title: "?.*) ${RegExp.escape(impl.version)}("?\\r?)\$',
          multiLine: true,
        ),
        (t) => '${t[1]} $next${t[2]}',
      );
  final body = text
      .substring(m.end)
      .replaceFirstMapped(
        RegExp(
          '^(# .*) ${RegExp.escape(impl.version)}(\\r?)\$',
          multiLine: true,
        ),
        (t) => '${t[1]} $next${t[2]}',
      );
  return front + body;
}

/// `versions.yaml` with [impl] at [next] and its current version listed
/// under its `archived`, newest first. The text is edited, not rewritten:
/// its comments stay.
String _versionsAfter(
  String text,
  Edition impl, {
  required String next,
  required String spec,
  required String? agentTag,
}) {
  final nl = text.contains('\r\n') ? '\r\n' : '\n';
  final lines = text.split(RegExp(r'\r?\n'));
  // Under `implementations:`: the examples have names too.
  final section = lines.indexOf('implementations:');
  final start = section < 0
      ? -1
      : lines.indexWhere(
          (l) =>
              RegExp('^  - name: ${RegExp.escape(impl.name)}\\s*\$')
                  .hasMatch(l),
          section,
        );
  if (start < 0) {
    throw ArchiveError(
      'versions.yaml: no `- name: ${impl.name}` under `implementations`',
    );
  }
  var end = start + 1;
  while (end < lines.length &&
      !lines[end].startsWith('  - ') &&
      (lines[end].isEmpty || lines[end].startsWith(' '))) {
    end++;
  }
  // Blank lines at the end belong to what follows.
  while (end > start + 1 && lines[end - 1].trim().isEmpty) {
    end--;
  }
  int find(String key) => lines
      .sublist(start, end)
      .indexWhere((l) => RegExp('^    $key:').hasMatch(l));
  final version = find('version'), specLine = find('spec');
  if (version < 0 || specLine < 0) {
    throw ArchiveError(
      'versions.yaml: ${impl.name} needs `version` and `spec`',
    );
  }
  lines[start + version] = '    version: "$next"';
  lines[start + specLine] = '    spec: "$spec"';
  final entry = [
    '      - version: "${impl.version}"',
    '        spec: "${impl.spec}"',
    if (impl.agent != null) ...[
      '        agent: ${impl.agent}',
      '        agent_tag: $agentTag',
    ],
    if (impl.tutorials.isNotEmpty) ...[
      '        tutorials:',
      for (final t in impl.tutorials) ...[
        '          - name: ${t.name}',
        '            path: ${t.path}',
      ],
    ],
  ];
  final archived = find('archived');
  if (archived >= 0) {
    if (lines[start + archived].trim() != 'archived:') {
      throw ArchiveError(
        'versions.yaml: `archived` of ${impl.name} must be a list, one item per line',
      );
    }
    lines.insertAll(start + archived + 1, entry);
  } else {
    lines.insertAll(end, [
      '    # Its earlier versions, newest first, each one frozen in',
      '    # archive/${impl.name}/<version>/ (dart run docs_check:archive).',
      '    archived:',
      ...entry,
    ]);
  }
  return lines.join(nl);
}
