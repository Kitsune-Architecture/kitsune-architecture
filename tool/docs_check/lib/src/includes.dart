import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'comments.dart';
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
    this.draft,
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
  /// ([screenshotsInExample]), inside `site/content/<language>/`, or `null`.
  final String? screenshots;

  /// **The example as the draft of a spec reads it**: its own tag, and the
  /// spec it implements there. The pages inside that draft's folder
  /// (`draft/3.0/`) take their code from it; the others, from [tag]. Its
  /// screenshots go inside the draft's folder too. `null` if it has none.
  final ExampleRepo? draft;

  /// The example that serves the page [pathInLanguage]: [draft], for a page
  /// inside its draft's folder, or this one.
  ExampleRepo servingPage(String? pathInLanguage) => switch (draft) {
    final d?
        when pathInLanguage != null &&
            p.posix.isWithin(Edition.draftOf(d.implements), pathInLanguage) =>
      d,
    _ => this,
  };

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
  final _comments = <String, Map<String, String>>{};

  /// The example [name], as the page [at] reads it (see
  /// [ExampleRepo.servingPage]).
  ExampleRepo? example(String name, {String? at}) {
    for (final e in repo.examples) {
      if (e.name == name) return e.servingPage(at);
    }
    return null;
  }

  /// The version of the spec that [e] says it implements at its tag, and
  /// where it says it. Since 3.0 it is `base` in its `kitsune.json`; before,
  /// `kitsune: spec:` in its `pubspec.yaml`.
  (String?, String) specOf(ExampleRepo e) {
    final (json, _) = file(e, 'kitsune.json');
    if (json != null) {
      final decoded = _tryJson(json);
      final base = decoded is Map ? decoded['base'] : null;
      return (base?.toString(), 'kitsune.json (base)');
    }
    final (pubspec, _) = file(e, 'pubspec.yaml');
    return (
      pubspec == null
          ? null
          : RegExp(
              r'^kitsune:\s*\n\s+spec:\s*"?([\d.]+)"?',
              multiLine: true,
            ).firstMatch(pubspec)?[1],
      'pubspec.yaml (kitsune: spec:)',
    );
  }

  /// The language of the comments of [e]: `language` in its `kitsune.json`, or
  /// `null` if it does not say it.
  String? languageOf(ExampleRepo e) {
    final (json, _) = file(e, 'kitsune.json');
    final decoded = json == null ? null : _tryJson(json);
    return decoded is Map ? decoded['language']?.toString() : null;
  }

  /// The comments of [e] in [language], by the comment each one translates,
  /// or `null` if [e] is already in that language.
  Map<String, String>? commentsIn(ExampleRepo e, String language) {
    final from = languageOf(e);
    if (from == null || from == language) return null;
    return _comments.putIfAbsent(
      '$language/${e.name}@${e.tag}',
      () => readComments(repo, e.name, from: from, language: language),
    );
  }

  /// [code] of [include] as a page in [language] shows it, and the comments
  /// that are not translated (see `comments.dart`).
  (String, List<String>) inLanguage(
    Include include,
    String code,
    String language, {
    String? at,
  }) {
    final e = example(include.example, at: at);
    final comments = e == null ? null : commentsIn(e, language);
    if (comments == null) return (code, const []);
    return translateComments(
      code,
      comments,
      yaml: !include.path.endsWith('.dart'),
    );
  }

  /// The clone of [e]: inside the folder of the examples, or else next to
  /// this repository.
  String cloneOf(ExampleRepo e) {
    final inside = p.join(repo.examplesDir, e.name);
    final next = p.join(repo.root, '..', e.name);
    return !Directory(inside).existsSync() && Directory(next).existsSync()
        ? p.normalize(next)
        : inside;
  }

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

  /// Every file of [e] at its tag, by its path.
  List<String> filesAt(ExampleRepo e) {
    final r = Process.runSync('git', [
      '-C',
      cloneOf(e),
      'ls-tree',
      '-r',
      '--name-only',
      e.tag,
    ]);
    if (r.exitCode != 0) return const [];
    return [
      for (final f in LineSplitter.split(r.stdout as String))
        if (f.isNotEmpty) f,
    ];
  }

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
  (String?, String?) code(Include include, {String? at}) {
    final e = example(include.example, at: at);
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
          draft: switch (e['draft']) {
            {'tag': final Object tag, 'implements': final Object spec} =>
              ExampleRepo(
                e['name'].toString(),
                e['repo'].toString(),
                tag.toString(),
                spec.toString(),
                screenshots: e['screenshots'] == null
                    ? null
                    : '${Edition.draftOf(spec.toString())}/${e['screenshots']}',
              ),
            _ => null,
          },
        ),
  ];
}

/// [e] and, if it has one, its draft: each is read at its own tag.
List<ExampleRepo> withDraft(ExampleRepo e) => [e, ?e.draft];

/// The languages [e]'s screenshots are copied into: for a draft, the ones its
/// spec is written in.
List<String> screenshotLanguages(DocsRepo repo, ExampleRepo e) {
  final spec = repo.specs.where((s) => s.version == e.implements).firstOrNull;
  return [
    for (final language in repo.docsLanguages)
      if (spec == null || spec.isIn(language)) language,
  ];
}

Object? _tryJson(String text) {
  try {
    return jsonDecode(text);
  } on FormatException {
    return null;
  }
}

/// Copies the screenshots of [e] at its tag into every language of the docs,
/// and removes the ones it no longer has. Returns how many files changed.
int writeScreenshots(ExampleSource source, ExampleRepo e) {
  if (e.screenshots == null || source.cloneProblem(e) != null) return 0;
  final images = source.screenshotsOf(e);
  var changed = 0;
  for (final language in screenshotLanguages(source.repo, e)) {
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
/// [at] is its path inside its language: a page of a draft reads the
/// example's draft. [language] is the page's: its comments go in it.
int writeIncludes(
  ExampleSource source,
  String file, {
  required String language,
  String? at,
}) {
  final doc = MarkdownDoc.parse(File(file).readAsStringSync());
  final lines = [...doc.bodyLines];
  var changed = 0;
  for (final include in includesOf(doc).reversed) {
    final (original, _) = source.code(include, at: at);
    if (original == null) continue;
    final (code, _) = source.inLanguage(include, original, language, at: at);
    if (code == include.code) continue;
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
