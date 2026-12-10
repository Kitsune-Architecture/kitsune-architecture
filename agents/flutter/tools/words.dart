/// The words of the notebook that the tools look for, and the words they say,
/// in each language the agent is installed in (`kitsune/LANGUAGE`).
///
/// The notebook (`notebook/`) is written in the person's language, so the
/// headings the tools find in `CONTEXT.md` are too. What the hooks say is read
/// by the agent, in the same language as the method it was given.
library;

/// The headings and marks of `CONTEXT.md`.
final class NotebookWords {
  const NotebookWords({
    required this.logHeading,
    required this.now,
    required this.before,
    required this.earlier,
    required this.previousNowsHeading,
    required this.previousNowsTitle,
    required this.previousNowsNote,
    required this.logTitle,
    required this.logNote,
  });

  /// `## Bitácora de sesiones`: the log, the most recent first.
  final String logHeading;

  /// `> **➡ AHORA`: the start of the paragraph about now.
  final String now;

  /// `> **Antes (`: a previous «now», renamed with its date.
  final String before;

  /// `> **Lo anterior**`: the note that closes the «now».
  final String earlier;

  /// The heading `move_now.dart` writes under in `previous-nows.md`.
  final String previousNowsHeading;
  final String previousNowsTitle;
  final String previousNowsNote;

  /// The title and note of a month's log file, `log-AAAA-MM.md`.
  final String logTitle;
  final String logNote;
}

const notebookWords = {
  'es': NotebookWords(
    logHeading: '## Bitácora de sesiones',
    now: '> **➡ AHORA',
    before: '> **Antes (',
    earlier: '> **Lo anterior**',
    previousNowsHeading: '## Los «AHORA» anteriores',
    previousNowsTitle: '# Los «AHORA» anteriores',
    previousNowsNote:
        '> Sacados de `CONTEXT.md` **sin cambiar una letra del texto** por `kitsune/tools/move_now.dart`,\n'
        '> que recalcula los destinos de sus enlaces para que lleven al mismo sitio desde esta carpeta.\n'
        '> **Lo más nuevo arriba** (el método, §7).',
    logTitle: '# Bitácora',
    logNote:
        '> Las entradas de la bitácora de `CONTEXT.md` que pasaron de las diez más recientes,\n'
        '> movidas aquí por `kitsune/tools/keep_ten.dart` **sin cambiar una letra del texto**;\n'
        '> los destinos de sus enlaces, recalculados. Lo más nuevo arriba (el método, §7).',
  ),
  'en': NotebookWords(
    logHeading: '## Session log',
    now: '> **➡ NOW',
    before: '> **Before (',
    earlier: '> **Earlier**',
    previousNowsHeading: '## The previous «NOW»s',
    previousNowsTitle: '# The previous «NOW»s',
    previousNowsNote:
        '> Taken out of `CONTEXT.md` **without changing a letter of the text** by `kitsune/tools/move_now.dart`,\n'
        '> which recomputes the targets of their links so they lead to the same place from this folder.\n'
        '> **The newest at the top** (the method, §7).',
    logTitle: '# Log',
    logNote:
        '> The entries of the `CONTEXT.md` log beyond the ten most recent,\n'
        '> moved here by `kitsune/tools/keep_ten.dart` **without changing a letter of the text**;\n'
        '> the targets of their links, recomputed. The newest at the top (the method, §7).',
  ),
};
