import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'markdown.dart';
import 'repo.dart';

/// An example repository the docs take code from, as `versions.yaml` declares
/// it: the guides do not copy code, they include it from a fixed tag.
final class ExampleRepo {
  const ExampleRepo(
    this.name,
    this.url,
    this.tag,
    this.implements, {
    this.screenshots,
  });

  /// The name the docs use in their includes, and the folder of its clone.
  final String name;
  final String url;

  /// The tag every include reads from. Moving it is a decision: the docs
  /// follow it.
  final String tag;

  /// The spec version the example implements, at that tag.
  final String implements;

  /// Where the docs keep a copy of the example's screenshots
  /// ([screenshotsInExample]), inside `docs/<language>/`, or `null`.
  final String? screenshots;

  /// The folder of the example where its script writes the screenshots.
  static const screenshotsInExample = 'screenshots/images';
}

/// One include in a document: a marker line and the code block under it.
///
///     <!-- include kitsune_task_flow:lib/core/…/projects_service_use.dart#create -->
///     ```dart
///     …the code of that region, at the tag of the example…
///     ```
///
/// The block stays in the Markdown, so the page reads the same on GitHub, in
/// the downloads and for an agent; the check makes sure it is the example's
/// code, and `dart run docs_check:includes` writes it.
final class Include {
  const Include(
    this.example,
    this.path,
    this.region,
    this.line,
    this.fence,
    this.code,
    this.codeStart,
    this.codeEnd,
  );

  final String example;

  /// Path inside the example repository.
  final String path;

  /// The `// #region <name>` to take, or `null` for the whole file.
  final String? region;

  /// Line of the marker in the file.
  final int line;

  /// The opening fence (` ```dart `), or `null` if no code block follows.
  final String? fence;

  /// The code the block holds now.
  final String code;

  /// Body line indexes of the code: from [codeStart] (included) to
  /// [codeEnd] (excluded).
  final int codeStart;
  final int codeEnd;

  String get source => '$example:$path${region == null ? '' : '#$region'}';
}

final _marker = RegExp(r'^<!-- include ([\w-]+):(\S+?)(?:#([\w-]+))? -->$');
final _fence = RegExp(r'^(```+|~~~+)');

/// The includes of [doc], in order.
List<Include> includesOf(MarkdownDoc doc) {
  final lines = doc.bodyLines;
  final out = <Include>[];
  for (var i = 0; i < lines.length; i++) {
    final m = _marker.firstMatch(lines[i].trim());
    if (m == null) continue;
    final line = doc.bodyStartLine + i;
    final open = i + 1 < lines.length
        ? _fence.firstMatch(lines[i + 1].trim())
        : null;
    if (open == null) {
      out.add(Include(m[1]!, m[2]!, m[3], line, null, '', i + 1, i + 1));
      continue;
    }
    var end = i + 2;
    while (end < lines.length && !lines[end].trim().startsWith(open[1]!)) {
      end++;
    }
    out.add(
      Include(
        m[1]!,
        m[2]!,
        m[3],
        line,
        lines[i + 1].trim(),
        lines.sublist(i + 2, end).join('\n'),
        i + 2,
        end,
      ),
    );
    i = end;
  }
  return out;
}

/// Reads the code the includes point to, from the clones of the examples.
final class ExampleSource {
  ExampleSource(this.repo);

  final DocsRepo repo;
  final _files = <String, (String?, String?)>{};

  ExampleRepo? example(String name) {
    for (final e in repo.examples) {
      if (e.name == name) return e;
    }
    return null;
  }

  String cloneOf(ExampleRepo e) => p.join(repo.examplesDir, e.name);

  /// Why the clone of [e] cannot be read, or `null` if it can.
  String? cloneProblem(ExampleRepo e) {
    final clone = cloneOf(e);
    if (!Directory(p.join(clone, '.git')).existsSync() &&
        !File(p.join(clone, '.git')).existsSync()) {
      return 'no clone of ${e.name} at $clone: clone ${e.url} there, or set '
          'KITSUNE_EXAMPLES to the folder that holds it';
    }
    final tag = Process.runSync('git', [
      '-C',
      clone,
      'rev-parse',
      '--verify',
      '--quiet',
      '${e.tag}^{commit}',
    ]);
    if (tag.exitCode != 0) {
      return 'the clone of ${e.name} has no tag ${e.tag} (git fetch --tags)';
    }
    return null;
  }

  /// The file [path] of [e] at its tag, or the reason it cannot be read.
  (String?, String?) file(ExampleRepo e, String path) =>
      _files.putIfAbsent('${e.name}@${e.tag}:$path', () {
        final r = Process.runSync('git', [
          '-C',
          cloneOf(e),
          'show',
          '${e.tag}:$path',
        ], stdoutEncoding: utf8);
        if (r.exitCode != 0) {
          return (null, '$path does not exist in ${e.name} at ${e.tag}');
        }
        return (normalizeNewlines(r.stdout as String), null);
      });

  /// The screenshots of [e] at its tag: file name → bytes.
  Map<String, List<int>> screenshotsOf(ExampleRepo e) {
    final dir = ExampleRepo.screenshotsInExample;
    final list = Process.runSync('git', [
      '-C',
      cloneOf(e),
      'ls-tree',
      '--name-only',
      '${e.tag}:$dir',
    ]);
    if (list.exitCode != 0) return const {};
    return {
      for (final name in LineSplitter.split(list.stdout as String))
        if (name.isNotEmpty)
          name:
              Process.runSync('git', [
                    '-C',
                    cloneOf(e),
                    'show',
                    '${e.tag}:$dir/$name',
                  ], stdoutEncoding: null).stdout
                  as List<int>,
    };
  }

  /// The code an include stands for, or the reason it cannot be read.
  (String?, String?) code(Include include) {
    final e = example(include.example);
    if (e == null) {
      return (null, 'unknown example `${include.example}`: see versions.yaml');
    }
    final problem = cloneProblem(e);
    if (problem != null) return (null, problem);
    final (text, error) = file(e, include.path);
    if (text == null) return (null, error);
    if (include.region == null) return (text.trimRight(), null);
    final region = extractRegion(text, include.region!);
    if (region == null) {
      return (
        null,
        'region `${include.region}` does not exist in ${include.path} at ${e.tag}',
      );
    }
    return (region, null);
  }
}

/// The lines between `// #region <name>` and `// #endregion <name>`, without
/// the indentation they share, or `null` if the region is not there.
String? extractRegion(String text, String name) {
  final lines = text.split('\n');
  final start = lines.indexWhere((l) => l.trim() == '// #region $name');
  if (start < 0) return null;
  final end = lines.indexWhere((l) => l.trim() == '// #endregion $name', start);
  if (end < 0) return null;
  final body = lines.sublist(start + 1, end);
  final indent = body
      .where((l) => l.trim().isNotEmpty)
      .map((l) => l.length - l.trimLeft().length)
      .fold<int?>(null, (a, b) => a == null || b < a ? b : a);
  return [
    for (final l in body) l.trim().isEmpty ? '' : l.substring(indent ?? 0),
  ].join('\n').trimRight();
}

/// The examples `versions.yaml` declares.
List<ExampleRepo> examplesOf(YamlMap? versions) {
  final list = versions?['examples'];
  if (list is! YamlList) return const [];
  return [
    for (final e in list)
      if (e is YamlMap &&
          e['name'] != null &&
          e['repo'] != null &&
          e['tag'] != null &&
          e['implements'] != null)
        ExampleRepo(
          e['name'].toString(),
          e['repo'].toString(),
          e['tag'].toString(),
          e['implements'].toString(),
          screenshots: e['screenshots']?.toString(),
        ),
  ];
}

/// Copies the screenshots of [e] at its tag into every language of the docs,
/// and removes the ones it no longer has. Returns how many files changed.
int writeScreenshots(ExampleSource source, ExampleRepo e) {
  if (e.screenshots == null || source.cloneProblem(e) != null) return 0;
  final images = source.screenshotsOf(e);
  var changed = 0;
  for (final language in source.repo.docsLanguages) {
    final dir = Directory(p.join(source.repo.docsDir, language, e.screenshots))
      ..createSync(recursive: true);
    for (final MapEntry(key: name, value: bytes) in images.entries) {
      final f = File(p.join(dir.path, name));
      if (f.existsSync() && sameBytes(f.readAsBytesSync(), bytes)) continue;
      f.writeAsBytesSync(bytes);
      changed++;
    }
    for (final f in dir.listSync().whereType<File>()) {
      if (!images.containsKey(p.basename(f.path))) {
        f.deleteSync();
        changed++;
      }
    }
  }
  return changed;
}

/// Whether two files hold the same bytes.
bool sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Rewrites every include of [file] with the example's code. Returns how
/// many blocks changed; an include that cannot be read is left as it is.
int writeIncludes(ExampleSource source, String file) {
  final doc = MarkdownDoc.parse(File(file).readAsStringSync());
  final lines = [...doc.bodyLines];
  var changed = 0;
  for (final include in includesOf(doc).reversed) {
    final (code, _) = source.code(include);
    if (code == null || code == include.code) continue;
    if (include.fence == null) {
      lines.insertAll(include.codeStart, ['```dart', code, '```']);
    } else {
      lines.replaceRange(include.codeStart, include.codeEnd, [code]);
    }
    changed++;
  }
  if (changed > 0) {
    final head = doc.raw.substring(0, doc.raw.length - doc.body.length);
    File(file).writeAsStringSync('$head${lines.join('\n')}');
  }
  return changed;
}
