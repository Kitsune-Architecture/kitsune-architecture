/// Run after `tool/after_build.dart`, from `site/`:
///
///     dart run tool/check_links.dart
///
/// Checks every link of the built site that stays on it: the page or file
/// it points to exists in `build/jaspr`, and so does its `#anchor`. The
/// links that leave the site are not followed. `KITSUNE_SITE_BASE` must be
/// the one the site was built with. Exits with 1 if a link is broken.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

void main() {
  var base = Platform.environment['KITSUNE_SITE_BASE'] ?? '/';
  if (!base.startsWith('/')) base = '/$base';
  if (!base.endsWith('/')) base = '$base/';
  final out = p.join('build', 'jaspr');
  final broken = checkSite(out, base);
  for (final b in broken) {
    stderr.writeln(b);
  }
  if (broken.isNotEmpty) {
    stderr.writeln('${broken.length} broken links.');
    exit(1);
  }
  stdout.writeln('Every link of the site works.');
}

final _href = RegExp(r'''\b(href|src)="([^"]*)"''');
final _id = RegExp(r'''\bid="([^"]*)"''');

String _unescape(String s) => s
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

String _decode(String s) {
  try {
    return Uri.decodeComponent(s);
  } on ArgumentError {
    return s;
  }
}

List<String> checkSite(String out, String base) {
  final broken = <String>[];
  final idsOf = <String, Set<String>>{};
  Set<String> ids(File f) => idsOf.putIfAbsent(f.path, () {
    return {
      for (final m in _id.allMatches(f.readAsStringSync()))
        _unescape(m.group(1)!),
    };
  });

  final pages = Directory(out)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.html'));
  for (final page in pages) {
    final where = p.posix.joinAll(p.split(p.relative(page.path, from: out)));
    // The downloads link to themselves or away from the site.
    if (where.startsWith('downloads/')) continue;
    final html = page.readAsStringSync();
    for (final m in _href.allMatches(html)) {
      final link = _unescape(m.group(2)!);
      if (link.isEmpty) {
        broken.add('$where: empty ${m.group(1)}');
        continue;
      }
      if (link.startsWith('#')) {
        final anchor = _decode(link.substring(1));
        if (anchor.isNotEmpty && !ids(page).contains(anchor)) {
          broken.add('$where: $link is not on the page');
        }
        continue;
      }
      if (RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(link)) {
        continue;
      }
      if (!link.startsWith(base)) {
        broken.add('$where: $link does not start with the base $base');
        continue;
      }
      final hash = link.indexOf('#');
      final path = _decode(
        (hash < 0 ? link : link.substring(0, hash)).substring(base.length),
      );
      final anchor = hash < 0 ? '' : _decode(link.substring(hash + 1));
      final target = File(
        p.join(
          out,
          path.isEmpty || path.endsWith('/') ? '${path}index.html' : path,
        ),
      );
      if (!target.existsSync()) {
        broken.add('$where: $link does not exist');
        continue;
      }
      if (anchor.isNotEmpty &&
          target.path.endsWith('.html') &&
          !ids(target).contains(anchor)) {
        broken.add('$where: $link: #$anchor is not on that page');
      }
    }
  }
  return broken;
}
