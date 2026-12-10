/// The relative links of a Markdown text, recomputed when the text moves to
/// another folder: `move_now.dart` and `keep_ten.dart` take text out of
/// `notebook/CONTEXT.md`, at the root of `notebook/`, into `notebook/records/`,
/// one folder further down.
///
/// Both move the text without changing a letter, so as not to lose what was
/// written; a link that stops opening also loses something, so the words stay
/// and only the targets change.
library;

/// A `](target)` link.
final _link = RegExp(r'\]\(([^)\s]+)\)');

/// A line that opens or closes a code block, also inside a quote (`> ````).
final _fence = RegExp(r'^[\s>]*```');

/// [text] with every relative link rewritten so that, read from the folder
/// [to], it leads to the same file it led to from the folder [from].
///
/// External links (`https:`, `mailto:`), anchors of the same file (`#…`) and
/// what is inside code —a block or inline— are left as they are. The anchor
/// and the percent-encoding of the target are kept as written.
String rebaseLinks(String text, String from, String to) {
  if (_normalize(from) == _normalize(to)) return text;
  final lines = text.split('\n');
  var inCode = false;
  for (var i = 0; i < lines.length; i++) {
    final l = lines[i];
    if (_fence.hasMatch(l)) inCode = !inCode;
    if (inCode) continue;
    final spans = RegExp(r'`[^`]*`').allMatches(l).toList();
    lines[i] = l.replaceAllMapped(_link, (m) {
      if (spans.any((t) => m.start >= t.start && m.end <= t.end)) {
        return m.group(0)!;
      }
      final raw = m.group(1)!;
      if (raw.startsWith('#') ||
          RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(raw)) {
        return m.group(0)!;
      }
      final hash = raw.indexOf('#');
      final path = hash < 0 ? raw : raw.substring(0, hash);
      final fragment = hash < 0 ? '' : raw.substring(hash);
      final target = _normalize('$from/$path');
      return '](${relativePath(to, target)}$fragment)';
    });
  }
  return lines.join('\n');
}

/// The path that leads from the folder [fromFolder] to [target], with `/`.
String relativePath(String fromFolder, String target) {
  final a = _segments(_normalize(fromFolder));
  final b = _segments(_normalize(target));
  var i = 0;
  while (i < a.length && i < b.length && _same(a[i], b[i])) {
    i++;
  }
  return [for (var k = i; k < a.length; k++) '..', ...b.sublist(i)].join('/');
}

/// `\` to `/`, and `.` and `..` resolved.
String _normalize(String path) {
  final out = <String>[];
  for (final s in _segments(path)) {
    if (s.isEmpty && out.isNotEmpty) continue;
    if (s == '.') continue;
    if (s == '..' && out.isNotEmpty && out.last != '..') {
      out.removeLast();
      continue;
    }
    out.add(s);
  }
  return out.join('/');
}

List<String> _segments(String path) => path.replaceAll('\\', '/').split('/');

/// A drive letter may come in either case on Windows (`D:` and `d:`).
bool _same(String a, String b) =>
    a == b ||
    (a.length == 2 && a[1] == ':' && a.toLowerCase() == b.toLowerCase());
