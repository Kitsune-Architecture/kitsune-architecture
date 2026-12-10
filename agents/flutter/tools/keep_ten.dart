import 'dart:io';

import 'links.dart';
import 'root.dart';
import 'words.dart';

/// The rule of ten (the method, §7): `CONTEXT.md` keeps the ten most recent
/// log entries; the rest go to the very top of `records/log-AAAA-MM.md`
/// of their month, without changing a letter of the text. The targets of their
/// relative links are recomputed, so that from `records/` they lead to the
/// same file (`links.dart`). A month's file that doesn't exist yet is created
/// with its header.
///
///     dart run kitsune/tools/keep_ten.dart
void main() {
  final notebook = notebookFolder.path;
  final w = notebookWords[installedLanguage]!;
  final context = File('$notebook/CONTEXT.md');
  final lines = context.readAsStringSync().split('\n');

  final head = lines.indexWhere(
    (l) => notebookWords.values.any((x) => l.startsWith(x.logHeading)),
  );
  if (head < 0)
    throw StateError('CONTEXT.md: no log heading (${w.logHeading})');
  var end = lines.indexWhere((l) => l.trim() == '---', head);
  if (end < 0) end = lines.length;
  final entries = <List<String>>[];
  for (final line in lines.sublist(head + 1, end)) {
    if (RegExp(r'^- \*\*\d{4}-\d\d-\d\d').hasMatch(line)) {
      entries.add([line]);
    } else if (entries.isNotEmpty) {
      entries.last.add(line);
    }
  }
  for (final entry in entries) {
    while (entry.isNotEmpty && entry.last.trim().isEmpty) {
      entry.removeLast();
    }
  }
  if (entries.length <= 10) {
    stdout.writeln('nothing to move: ${entries.length}');
    return;
  }

  final keep = entries.sublist(0, 10);
  final moving = entries.sublist(10);
  final anchor = '${w.logHeading}\n\n';
  for (final entry in moving.reversed) {
    final month = RegExp(r'\d{4}-\d\d').firstMatch(entry.first)!.group(0)!;
    final archive = File('$notebook/records/log-$month.md');
    if (!archive.existsSync()) {
      archive.parent.createSync(recursive: true);
      archive.writeAsStringSync(
        '${w.logTitle} · $month\n\n${w.logNote}\n\n$anchor',
      );
    }
    final archived = archive.readAsStringSync();
    if (!archived.contains(anchor)) {
      throw StateError('${archive.path}: no «${w.logHeading}»');
    }
    archive.writeAsStringSync(
      archived.replaceFirst(
        anchor,
        '$anchor${rebaseLinks(entry.join('\n'), notebook, archive.parent.path)}\n\n',
      ),
    );
  }

  final rebuilt = [
    ...lines.sublist(0, head + 1),
    '',
    for (final entry in keep) ...[...entry, ''],
    ...lines.sublist(end),
  ];
  context.writeAsStringSync(rebuilt.join('\n'));
  stdout.writeln('moved: ${moving.length}; ${keep.length} left');
}
