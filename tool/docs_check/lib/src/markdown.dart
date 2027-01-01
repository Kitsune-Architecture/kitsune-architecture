import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:yaml/yaml.dart';

/// Normalizes line endings so a hash is the same on Windows and in CI.
String normalizeNewlines(String text) => text.replaceAll('\r\n', '\n');

/// SHA-256 of a text, after normalizing its line endings.
String hashText(String text) =>
    sha256.convert(utf8.encode(normalizeNewlines(text))).toString();

/// SHA-256 of raw bytes (images).
String hashBytes(List<int> bytes) => sha256.convert(bytes).toString();

/// A heading of a Markdown document.
final class Heading {
  const Heading(this.level, this.text, this.slug, this.line);

  final int level;
  final String text;
  final String slug;
  final int line;
}

/// A link or image target written in a Markdown document.
final class Link {
  const Link(this.target, this.line, {required this.isImage});

  final String target;
  final int line;
  final bool isImage;
}

/// A Markdown document: its frontmatter and what the checks need from its body.
final class MarkdownDoc {
  MarkdownDoc._(
    this.raw,
    this.frontmatter,
    this.frontmatterError,
    this.body,
    this.bodyStartLine,
  );

  /// Parses [text]. A frontmatter is optional; [frontmatterError] says why
  /// it could not be read, if it was there and broken.
  factory MarkdownDoc.parse(String text) {
    final raw = normalizeNewlines(text);
    if (!raw.startsWith('---\n')) {
      return MarkdownDoc._(raw, null, null, raw, 1);
    }
    final end = raw.indexOf('\n---\n', 3);
    if (end < 0) {
      return MarkdownDoc._(raw, null, 'frontmatter is not closed', raw, 1);
    }
    final yamlText = raw.substring(4, end);
    final body = raw.substring(end + 5);
    final bodyStart = '\n'.allMatches(raw.substring(0, end + 5)).length + 1;
    try {
      final node = loadYaml(yamlText);
      if (node is! YamlMap) {
        return MarkdownDoc._(
          raw,
          null,
          'frontmatter is not a map',
          body,
          bodyStart,
        );
      }
      return MarkdownDoc._(
        raw,
        Map<String, Object?>.from(node),
        null,
        body,
        bodyStart,
      );
    } on YamlException catch (e) {
      return MarkdownDoc._(
        raw,
        null,
        'frontmatter: ${e.message}',
        body,
        bodyStart,
      );
    }
  }

  final String raw;
  final Map<String, Object?>? frontmatter;
  final String? frontmatterError;
  final String body;
  final int bodyStartLine;

  late final List<String> bodyLines = body.split('\n');

  /// Body lines outside fenced code blocks, with their line number in the file.
  late final List<(int, String)> proseLines = () {
    final out = <(int, String)>[];
    String? fence;
    for (var i = 0; i < bodyLines.length; i++) {
      final line = bodyLines[i];
      final trimmed = line.trimLeft();
      final open = RegExp(r'^(`{3,}|~{3,})').firstMatch(trimmed);
      if (fence == null && open != null) {
        fence = open.group(1)!;
        continue;
      }
      if (fence != null) {
        if (trimmed.startsWith(fence)) fence = null;
        continue;
      }
      out.add((bodyStartLine + i, line));
    }
    return out;
  }();

  /// The lines someone has to translate, with their number in the file: the
  /// prose, and the blocks that hold text and not code (a tree with its
  /// explanations, a template in Markdown).
  late final List<(int, String)> textLines = () {
    final out = <(int, String)>[];
    String? fence;
    var text = true;
    for (var i = 0; i < bodyLines.length; i++) {
      final trimmed = bodyLines[i].trimLeft();
      if (fence == null) {
        final open = RegExp(r'^(`{3,}|~{3,})\s*(\w*)').firstMatch(trimmed);
        if (open != null) {
          fence = open[1]!;
          text = const {'', 'text', 'markdown', 'md'}.contains(open[2]);
          continue;
        }
      } else if (trimmed.startsWith(fence)) {
        fence = null;
        continue;
      }
      if (fence == null || text) out.add((bodyStartLine + i, bodyLines[i]));
    }
    return out;
  }();

  /// What the blocks explain in words, with its number in the file: the blocks
  /// that hold text and not code, and the comments of the ones that hold code.
  late final List<(int, String)> explanations = () {
    final out = <(int, String)>[];
    String? fence;
    var text = true;
    for (var i = 0; i < bodyLines.length; i++) {
      final trimmed = bodyLines[i].trimLeft();
      if (fence == null) {
        final open = RegExp(r'^(`{3,}|~{3,})\s*(\w*)').firstMatch(trimmed);
        if (open != null) {
          fence = open[1]!;
          text = const {'', 'text', 'markdown', 'md'}.contains(open[2]);
        }
      } else if (trimmed.startsWith(fence)) {
        fence = null;
      } else if (text) {
        out.add((bodyStartLine + i, bodyLines[i]));
      } else {
        final comment = RegExp(r'(?:^|\s)(?://+|/\*+|#|--|<!--)\s(.*)')
            .firstMatch(bodyLines[i]);
        if (comment != null) out.add((bodyStartLine + i, comment[1]!));
      }
    }
    return out;
  }();

  /// Number of fenced code blocks in the body.
  late final int codeBlockCount = () {
    var count = 0;
    String? fence;
    for (final line in bodyLines) {
      final trimmed = line.trimLeft();
      final open = RegExp(r'^(`{3,}|~{3,})').firstMatch(trimmed);
      if (fence == null && open != null) {
        fence = open.group(1)!;
        count++;
      } else if (fence != null && trimmed.startsWith(fence)) {
        fence = null;
      }
    }
    return count;
  }();

  late final List<Heading> headings = () {
    final out = <Heading>[];
    final seen = <String, int>{};
    for (final (line, text) in proseLines) {
      final m = RegExp(r'^(#{1,6})\s+(.+?)\s*#*\s*$').firstMatch(text);
      if (m == null) continue;
      final title = m.group(2)!;
      final base = githubSlug(title);
      final n = seen[base];
      seen[base] = (n ?? -1) + 1;
      final slug = n == null ? base : '$base-${n + 1}';
      out.add(Heading(m.group(1)!.length, title, slug, line));
    }
    return out;
  }();

  /// Ids declared with HTML (`<a id="r41"></a>`), with their line, in order.
  late final List<(String, int)> htmlIds = () {
    final out = <(String, int)>[];
    for (final (line, text) in proseLines) {
      for (final m in RegExp(r'''\bid=["']([^"']+)["']''').allMatches(text)) {
        out.add((m.group(1)!, line));
      }
    }
    return out;
  }();

  /// Every anchor a link can point to: heading slugs and HTML ids.
  late final Set<String> anchors = {
    for (final h in headings) h.slug,
    for (final (id, _) in htmlIds) id,
  };

  late final List<Link> links = () {
    final out = <Link>[];
    final md = RegExp(
      r'(!?)\[(?:[^\[\]]|\[[^\]]*\])*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)',
    );
    final html = RegExp(r'''<(img|a)\b[^>]*?\b(src|href)=["']([^"']+)["']''');
    for (final (line, text) in proseLines) {
      final noCode = text.replaceAll(RegExp(r'`[^`]*`'), '');
      for (final m in md.allMatches(noCode)) {
        out.add(Link(m.group(2)!, line, isImage: m.group(1) == '!'));
      }
      for (final m in html.allMatches(noCode)) {
        out.add(Link(m.group(3)!, line, isImage: m.group(1) == 'img'));
      }
    }
    return out;
  }();
}

/// The anchor GitHub gives a heading. The site uses the same one, so a link
/// that works on GitHub works on the site.
String githubSlug(String heading) {
  var text = heading
      .replaceAllMapped(RegExp(r'!?\[([^\]]*)\]\([^)]*\)'), (m) => m.group(1)!)
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('`', '')
      .replaceAll('*', '')
      .toLowerCase();
  text = text.replaceAll(RegExp(r'[^\p{L}\p{N}\p{M} _-]', unicode: true), '');
  return text.replaceAll(' ', '-');
}
