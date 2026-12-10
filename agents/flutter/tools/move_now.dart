import 'dart:io';

import 'links.dart';
import 'root.dart';
import 'words.dart';

/// The «NOW» rule (the method, §7): in `notebook/CONTEXT.md` the «NOW» stays
/// about now. The «Before (date)» paragraphs that each new «NOW» leaves
/// underneath are moved whole, without changing a letter of the text, to the
/// very top of `notebook/records/previous-nows.md`, with the targets of
/// their relative links recomputed (`links.dart`).
///
/// It is run right after writing the new «NOW» and renaming the previous one
/// «Before (date)»:
///
///     dart run kitsune/tools/move_now.dart
void main() {
  final notebook = notebookFolder.path;
  final w = notebookWords[installedLanguage]!;
  final context = File('$notebook/CONTEXT.md');
  final lines = context.readAsStringSync().split('\n');

  final now = lines.indexWhere((l) => l.startsWith(w.now));
  if (now < 0) throw StateError('CONTEXT.md: no «${w.now}»');
  if (lines.where((l) => l.startsWith(w.now)).length > 1) {
    throw StateError(
      'CONTEXT.md: more than one «${w.now}»: rename the old one «${w.before}…»',
    );
  }
  final closing = lines.indexWhere((l) => l.startsWith(w.earlier), now);
  if (closing < 0) {
    throw StateError('CONTEXT.md: no «${w.earlier}» note closing the «NOW»');
  }
  final first = lines.indexWhere((l) => l.startsWith(w.before), now);
  if (first < 0 || first > closing) {
    stdout.writeln('nothing to move: only the «NOW» is there');
    return;
  }

  // What moves: from the first «Before» to the closing note, without the empty
  // `>` lines at either end.
  var end = closing;
  while (end > first && lines[end - 1].trim() == '>') {
    end--;
  }
  final moving = lines.sublist(first, end);
  final count = moving.where((l) => l.startsWith(w.before)).length;

  final archive = File('$notebook/records/previous-nows.md');
  final moved = rebaseLinks(moving.join('\n'), notebook, archive.parent.path);
  final anchor = '${w.previousNowsHeading}\n\n';
  if (!archive.existsSync()) {
    archive.parent.createSync(recursive: true);
    archive.writeAsStringSync(
      '${w.previousNowsTitle}\n\n${w.previousNowsNote}\n\n$anchor',
    );
  }
  final archived = archive.readAsStringSync();
  if (!archived.contains(anchor)) {
    throw StateError('${archive.path}: no «${w.previousNowsHeading}»');
  }
  archive.writeAsStringSync(
    archived.replaceFirst(anchor, '$anchor$moved\n>\n'),
  );

  final rebuilt = [...lines.sublist(0, first), ...lines.sublist(closing)];
  context.writeAsStringSync(rebuilt.join('\n'));
  stdout.writeln('moved: $count «Before» (${moving.length} lines)');
}
