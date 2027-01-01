/// **The comments of an example, in the language of the page.** An example
/// has its comments in one language, the one its `kitsune.json` declares
/// (`language`); a tutorial in another shows them translated, because there
/// the code is read to learn. The code does not change: only its comments do,
/// and each translation goes with the comment it translates, in
/// `site/comments/<language>/<example>.yaml`:
///
/// ```yaml
/// - en: |-
///     Whether it is completed.
///   es: |-
///     Si está terminada.
/// ```
///
/// A comment that changes in the example no longer has a translation, and the
/// check says so.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'markdown.dart';
import 'repo.dart';

/// Where the translations are, from the root.
const commentsFolder = 'site/comments';

/// The file with the comments of [example] in [language], from the root.
String commentsPath(String language, String example) =>
    '$commentsFolder/$language/$example.yaml';

/// The comments of [example], written in [from], in [language]: each one with
/// its translation. Empty if there is no file.
Map<String, String> readComments(
  DocsRepo repo,
  String example, {
  required String from,
  required String language,
}) {
  final file = File(p.join(repo.root, commentsPath(language, example)));
  if (!file.existsSync()) return const {};
  final list = loadYaml(normalizeNewlines(file.readAsStringSync()));
  return {
    if (list is YamlList)
      for (final c in list)
        if (c is YamlMap && c[from] != null && c[language] != null)
          c[from].toString().trim(): c[language].toString().trim(),
  };
}

/// A comment of the code: the lines in a row that hold nothing else, with the
/// same mark, or the end of a line of code.
final class CodeComment {
  const CodeComment(this.start, this.end, this.before, this.text);

  /// Its lines, from [start] (included) to [end] (excluded).
  final int start;
  final int end;

  /// What goes before the words in its first line: the indentation and the
  /// mark, and the code if it has any.
  final String before;

  /// Its words, without marks or indentation.
  final String text;
}

/// What is written for a tool and not for a person.
final _directive = RegExp(
  r'^(#region|#endregion|ignore:|ignore_for_file:|dart format|@dart)',
);

/// The comments of [code], in order. [yaml] says that they start with `#`.
List<CodeComment> commentsOf(String code, {bool yaml = false}) {
  final lines = code.split('\n');
  final mark = yaml ? '#' : '//[/!]?';
  final alone = RegExp('^(\\s*$mark)(?: (.*))?\$');
  final after = RegExp('^(.*\\S\\s+${yaml ? '#' : '//'} )(.*)\$');
  final out = <CodeComment>[];
  for (var i = 0; i < lines.length; i++) {
    final m = alone.firstMatch(lines[i]);
    if (m != null) {
      if (_directive.hasMatch(m[2] ?? '')) continue;
      final words = [m[2] ?? ''];
      var end = i + 1;
      while (end < lines.length) {
        final next = alone.firstMatch(lines[end]);
        if (next == null || next[1] != m[1]) break;
        if (_directive.hasMatch(next[2] ?? '')) break;
        words.add(next[2] ?? '');
        end++;
      }
      out.add(CodeComment(i, end, '${m[1]} ', words.join('\n').trim()));
      i = end - 1;
      continue;
    }
    final t = after.firstMatch(lines[i]);
    // Inside a text, `//` is not a comment.
    if (t == null || "'".allMatches(t[1]!).length.isOdd) continue;
    if (_directive.hasMatch(t[2]!)) continue;
    out.add(CodeComment(i, i + 1, t[1]!, t[2]!.trim()));
  }
  return [
    for (final c in out)
      if (RegExp(r'\p{L}', unicode: true).hasMatch(c.text)) c,
  ];
}

/// [code] with its comments as [translations] says them, and the comments
/// that have none.
(String, List<String>) translateComments(
  String code,
  Map<String, String> translations, {
  bool yaml = false,
}) {
  final lines = code.split('\n');
  final missing = <String>[];
  for (final c in commentsOf(code, yaml: yaml).reversed) {
    final text = translations[c.text];
    if (text == null) {
      missing.insert(0, c.text);
      continue;
    }
    final alone = RegExp(r'^\s*(//[/!]?|#) $').hasMatch(c.before);
    lines.replaceRange(c.start, c.end, [
      if (alone)
        for (final l in text.split('\n')) '${c.before}$l'.trimRight()
      else
        '${c.before}${text.replaceAll('\n', ' ')}',
    ]);
  }
  return (lines.join('\n'), missing);
}
