/// The two files of `notebook/` that the tools read by their fields:
/// `profile.md`, what is the person's, and `project.md`, what was agreed about
/// the project when the working folder was set up.
///
/// A field is one line, `- **Field:** value`. They are written in the
/// language of whoever set up the folder, so each field is known by its Spanish
/// and its English name. A field that is empty, not filled in or still holds a
/// template placeholder (`<…>`) counts as missing.
library;

import 'dart:io';

/// The fields of the profile, by their English name, with their Spanish one.
const profileFields = {
  'Name': 'Nombre',
  'Role': 'Papel',
  'Language': 'Idioma',
  'Agents': 'Agentes',
  'Accounts': 'Cuentas',
  'Terminal': 'Terminal',
  'Editor': 'Editor',
  'Folder': 'Carpeta',
  'GitHub': 'GitHub',
};

/// The fields of the project, by their English name, with their Spanish one.
const projectFields = {
  'Project': 'Proyecto',
  'Kitsune': 'Kitsune',
  'Kitsune for Flutter': 'Kitsune para Flutter',
  'Documentation': 'Documentación',
  'Kitsune document': 'Documento de Kitsune',
  'Twin branches': 'Ramas gemelas',
  'Flutter command': 'Comando de Flutter',
  'Platform': 'Plataforma',
  'Branch prefixes': 'Prefijos de rama',
  'Code language': 'Idioma del código',
  'Notebook and commit language': 'Idioma del cuaderno y de los commits',
};

/// What is written in a field that was left unanswered, in each language.
const notFilled = {'es': '(sin rellenar)', 'en': '(not filled in)'};

final _field = RegExp(r'^- \*\*([^*:]+):\*\*\s*(.*)$');

/// A file of fields: the profile or the project.
final class Fields {
  Fields(this.values);

  /// What each field says, by its English name.
  final Map<String, String> values;

  /// Reads [file], knowing each field by either of its names in [names];
  /// `null` if it doesn't exist.
  static Fields? read(File file, Map<String, String> names) {
    if (!file.existsSync()) return null;
    final byName = {
      for (final MapEntry(:key, :value) in names.entries) ...{
        key.toLowerCase(): key,
        value.toLowerCase(): key,
      },
    };
    final values = <String, String>{};
    for (final line in file.readAsLinesSync()) {
      final m = _field.firstMatch(line.trimRight());
      if (m == null) continue;
      final key = byName[m.group(1)!.trim().toLowerCase()];
      if (key != null) values.putIfAbsent(key, () => m.group(2)!.trim());
    }
    return Fields(values);
  }

  /// A field, or `null` if it is missing or not filled in.
  String? operator [](String name) {
    final v = values[name]?.trim();
    if (v == null || v.isEmpty || notFilled.values.contains(v)) return null;
    if (v.startsWith('<') || v.startsWith(r'\<')) return null;
    return v;
  }
}

/// The profile, `notebook/profile.md`.
final class Profile {
  Profile(this.fields);

  final Fields fields;

  static Profile? read(File file) {
    final f = Fields.read(file, profileFields);
    return f == null ? null : Profile(f);
  }

  /// How the person is named in the messages, or [fallback].
  String nameOr(String fallback) => fields['Name'] ?? fallback;

  /// Whether they merge into the integration branches, or open pull requests.
  bool get maintains {
    final role = fields['Role']?.toLowerCase() ?? '';
    return !(role.startsWith('colabora') || role.startsWith('contribut'));
  }

  /// The agents they use, in their short form: `claude`, `opencode`, `other`.
  Set<String> get agents => agentsIn(fields['Agents'] ?? '');

  /// The language of the notebook and the method, from the profile's language:
  /// `es` for Spanish, `en` for anything else.
  String get notebookLanguage => languageCode(fields['Language'] ?? '');
}

/// `es` if [language] names Spanish (`español`, `es`, `Spanish`…), else `en`.
String languageCode(String language) {
  final l = language.trim().toLowerCase();
  return l.startsWith('es') || l.startsWith('spani') || l.startsWith('castell')
      ? 'es'
      : 'en';
}

/// The agents in a text like the agents field: «Claude Code, OpenCode».
Set<String> agentsIn(String text) => {
  for (final a in text.split(RegExp(r'[,;]')))
    if (a.trim().isNotEmpty) shortAgent(a),
};

/// `Claude Code` → `claude`; `OpenCode` → `opencode`; anything else → `other`.
String shortAgent(String name) {
  final n = name.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  if (n.startsWith('claude')) return 'claude';
  if (n.startsWith('opencode')) return 'opencode';
  return 'other';
}

/// How each short agent is written in the profile.
const agentDisplayName = {
  'claude': 'Claude Code',
  'opencode': 'OpenCode',
  'other': 'other',
};

/// A repository of the project, as `project.md` lists it:
/// `- **<folder>** · <kind> `app` · <branch> `main` · <origin> `<url>``, in
/// either language, read by position. A repository created in the working
/// folder has no origin.
final class Repository {
  const Repository(this.folder, this.kind, this.branch, this.origin);

  /// The folder inside the working folder.
  final String folder;

  /// `app`, `docs` or `other`.
  final String kind;

  /// Its integration branch.
  final String branch;

  /// Where it is cloned from; empty for a repository created here.
  final String origin;
}

final _repository = RegExp(
  r'^- \*\*([^*]+)\*\* · [^`]*`([^`]+)` · [^`]*`([^`]+)`(?: · [^`]*`([^`]*)`)?',
);

/// The repositories `project.md` lists.
List<Repository> repositoriesIn(File project) {
  if (!project.existsSync()) return const [];
  return [
    for (final line in project.readAsLinesSync())
      if (_repository.firstMatch(line.trim()) case final m?)
        Repository(
          m.group(1)!.trim(),
          m.group(2)!,
          m.group(3)!,
          m.group(4) ?? '',
        ),
  ];
}
