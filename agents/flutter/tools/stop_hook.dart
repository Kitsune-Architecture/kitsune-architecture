import 'dart:io';

import 'hooks.dart';
import 'profile.dart';
import 'root.dart';

/// Claude Code's stop hook (Stop).
///
/// Claude Code runs it every time the agent finishes answering. If something
/// shared was touched in this session —a commit in any repository, or
/// `notebook/` changed— and `CONTEXT.md` doesn't have today's log line written
/// in this session, or `notebook/` is left uncommitted, it doesn't let it finish
/// and says what is missing (the method, §7).
///
/// If nothing shared was touched, it says nothing: `CONTEXT.md` is not saved
/// again out of habit. And if it already asked once and the agent carries on,
/// it lets it through, so as not to loop.
void main() {
  final input = readInput();
  if (input['stop_hook_active'] == true) return;

  final session = (input['session_id'] as String?) ?? 'no-id';
  final snapshotFile = snapshot(session);

  // Without the start hook's snapshot it can't know what changed: it doesn't
  // block blindly.
  if (!snapshotFile.existsSync()) return;
  final start = readJson(snapshotFile);

  final working = workingFolder.path;
  final notebook = notebookFolder.path;
  final sep = Platform.pathSeparator;
  final es = installedLanguage == 'es';
  String t(String spanish, String english) => es ? spanish : english;

  final touched = <String>[];
  for (final MapEntry(key: name, value: before)
      in ((start['heads'] as Map<String, dynamic>?) ?? {}).entries) {
    final now = head('$working$sep$name');
    if (now.isNotEmpty && now != before) {
      touched.add(t('commits en $name', 'commits in $name'));
    }
  }
  if (head(notebook) != start['notebook']) {
    touched.add(t('commits en notebook/', 'commits in notebook/'));
  }
  final pending = dirtyCount(notebook);
  if (pending > 0) {
    touched.add(
      t(
        '$pending cambios sin commitear en notebook/',
        '$pending uncommitted changes in notebook/',
      ),
    );
  }
  if (touched.isEmpty) return;

  final person =
      Profile.read(File('$notebook${sep}profile.md'))
          ?.nameOr(t('la persona', 'the person')) ??
      t('la persona', 'the person');
  final context = File('$notebook${sep}CONTEXT.md');
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final changed = fingerprint(context) != start['context'];
  final hasLine =
      context.existsSync() &&
      context.readAsLinesSync().any((l) => l.startsWith('- **$today'));

  final missing = <String>[
    if (!(changed && hasLine))
      t(
        'una línea de bitácora de hoy ($today) en notebook/CONTEXT.md, escrita en esta sesión: qué hizo el agente y qué hizo $person',
        'a log line for today ($today) in notebook/CONTEXT.md, written in this session: what the agent did and what $person did',
      ),
    if (pending > 0)
      t(
        'el commit de notebook/ (git -C notebook add -A, y commit)',
        'the commit of notebook/ (git -C notebook add -A, and commit)',
      ),
  ];
  if (missing.isEmpty) return;

  answer({
    'decision': 'block',
    'reason': t(
      'En esta sesión se tocó algo compartido (${touched.join(', ')}), y falta: ${missing.join('; ')}. '
          'El método, §7 (kitsune/method.md). El sello solo se pone después de que $person confirme el merge y el push. '
          'Si en la bitácora hay más de diez entradas, corre dart run kitsune/tools/keep_ten.dart.',
      'Something shared was touched in this session (${touched.join(', ')}), and this is missing: ${missing.join('; ')}. '
          'The method, §7 (kitsune/method.md). The seal is set only after $person confirms the merge and the push. '
          'If the log has more than ten entries, run dart run kitsune/tools/keep_ten.dart.',
    ),
  });
}
