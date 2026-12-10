/// Each agent's index files —`CLAUDE.md`, `AGENTS.md`, `opencode.json`,
/// `.claude/settings.json`— and their templates, in `kitsune/templates/`.
///
/// **They are not edited by hand**: they are fixed files that point to the
/// living ones (the method in `kitsune/`; the profile, the project,
/// `CONTEXT.md` and the seal in `notebook/`), and if their template changes they
/// are regenerated. The setup creates them, and the start hook keeps them up to
/// date. What is each person's own goes in their profile, and what in Claude
/// Code belongs to one machine only, in `.claude/settings.local.json`, which
/// nothing regenerates.
///
/// The templates are not named like their destination on purpose: a
/// `CLAUDE.md` inside `kitsune/` would be read by an agent as its own when
/// entering that folder.
library;

import 'dart:convert';
import 'dart:io';

const indexFiles = [
  (template: 'index-claude.md', destination: 'CLAUDE.md', agents: {'claude'}),
  (
    template: 'claude-settings.json',
    destination: '.claude/settings.json',
    agents: {'claude'},
  ),
  (
    template: 'index-agents.md',
    destination: 'AGENTS.md',
    agents: {'opencode', 'other'},
  ),
  (
    template: 'opencode.json',
    destination: 'opencode.json',
    agents: {'opencode'},
  ),
];

/// What happened to an index file when bringing it up to date: created, or
/// regenerated with the lines that come in and the ones that go out.
typedef IndexChange = ({
  String destination,
  bool created,
  List<String> linesIn,
  List<String> linesOut,
});

/// Brings the index files of the working folder [working] up to date from the
/// templates in [templates]. Covers every index file that already exists, and
/// those of the [agents] that are missing. An index file equal to its template
/// is neither touched nor named.
List<IndexChange> bringUpToDate(
  Directory working,
  Directory templates,
  Set<String> agents,
) {
  final done = <IndexChange>[];
  if (!templates.existsSync()) return done;
  for (final i in indexFiles) {
    final template = File('${templates.path}/${i.template}');
    if (!template.existsSync()) continue;
    final destination = File('${working.path}/${i.destination}');
    final exists = destination.existsSync();
    if (!exists && i.agents.intersection(agents).isEmpty) continue;
    final fresh = template.readAsBytesSync();
    if (exists) {
      final old = destination.readAsBytesSync();
      if (_equal(old, fresh)) continue;
      destination.writeAsBytesSync(fresh);
      final before = _lines(old);
      final after = _lines(fresh);
      done.add((
        destination: i.destination,
        created: false,
        linesIn: after.where((l) => !before.contains(l)).toList(),
        linesOut: before.where((l) => !after.contains(l)).toList(),
      ));
    } else {
      destination.parent.createSync(recursive: true);
      destination.writeAsBytesSync(fresh);
      done.add((
        destination: i.destination,
        created: true,
        linesIn: [],
        linesOut: [],
      ));
    }
  }
  return done;
}

bool _equal(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var k = 0; k < a.length; k++) {
    if (a[k] != b[k]) return false;
  }
  return true;
}

List<String> _lines(List<int> b) => utf8
    .decode(b, allowMalformed: true)
    .split('\n')
    .map((l) => l.trimRight())
    .where((l) => l.trim().isNotEmpty)
    .toList();

/// What happened to an index file, in one line and a few of what changed, in
/// [language] (`es` or `en`).
String describe(IndexChange c, String language) {
  final es = language == 'es';
  if (c.created) {
    return es
        ? '${c.destination}: creado desde su plantilla'
        : '${c.destination}: created from its template';
  }
  final b = StringBuffer(
    es
        ? '${c.destination}: regenerado desde su plantilla'
        : '${c.destination}: regenerated from its template',
  );
  if (c.linesIn.isEmpty && c.linesOut.isEmpty) {
    b.write(
      es
          ? ' (solo espacios o finales de línea)'
          : ' (only whitespace or line endings)',
    );
    return b.toString();
  }
  b.write(
    es
        ? ' (${c.linesIn.length} líneas entran, ${c.linesOut.length} salen)'
        : ' (${c.linesIn.length} lines in, ${c.linesOut.length} out)',
  );
  String shorten(String l) {
    final t = l.trim();
    return t.length > 90 ? '${t.substring(0, 90)}…' : t;
  }

  for (final l in c.linesIn.take(4)) {
    b.write('\n    + ${shorten(l)}');
  }
  if (c.linesIn.length > 4) b.write('\n    + …');
  for (final l in c.linesOut.take(4)) {
    b.write('\n    − ${shorten(l)}');
  }
  if (c.linesOut.length > 4) b.write('\n    − …');
  return b.toString();
}
