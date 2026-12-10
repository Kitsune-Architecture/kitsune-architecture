import 'dart:convert';
import 'dart:io';

import 'tools/hooks.dart';
import 'tools/indexes.dart';
import 'tools/profile.dart';

/// The setup of the Kitsune for Flutter agent: it agrees the working folder
/// with the person, asking, and sets it up.
///
///     dart run <kitsune-architecture>/agents/flutter/setup.dart
///     dart run <kitsune-architecture>/agents/flutter/setup.dart --proyecto <path to project.md>
///     dart run <kitsune-architecture>/agents/flutter/setup.dart --carpeta <working folder>
///
/// 1. The working folder, which holds everything and is not a repository.
/// 2. The profile (`notebook/profile.md`), if there is none: name, role,
///    language, agents, accounts, terminal, editor and GitHub user.
/// 3. The project (`notebook/project.md`), if there is none: its
///    repositories, each with its kind and its integration branch; where the
///    documentation is; the Flutter command, the platform and the branch
///    prefixes. Or taken from a `project.md` someone already wrote
///    (`--proyecto`), the same for the whole team.
/// 4. The repositories, cloned; from the person's forks if they contribute,
///    with the project's as `upstream`. A repository with no address is
///    created empty. An app just cloned or created that has no `AGENTS.md`
///    gets one from the template of Kitsune with agents, uncommitted.
/// 5. `notebook/`: its folders, its files and the seal read from real git, as
///    a local git repository with no remote.
/// 6. The agent in `kitsune/`: the method in the profile's language, the tools
///    and the templates.
/// 7. The index files of each agent the profile names.
///
/// Run again, it overwrites nothing of the person's: it creates what is
/// missing and brings `kitsune/` and the index files up to date. That is how a
/// new version of the agent is installed.
///
/// Dart only, with no packages, so it runs wherever Flutter is installed.
void main(List<String> arguments) {
  stdout.encoding = utf8;
  final options = _options(arguments);
  final kit = File.fromUri(Platform.script).parent;
  final kitsune = kit.parent.parent;
  final sep = Platform.pathSeparator;
  final version = File('${kit.path}${sep}VERSION').readAsStringSync().trim();
  final versions = File('${kitsune.path}${sep}versions.yaml');
  final versionsText = versions.existsSync() ? versions.readAsStringSync() : '';
  final spec =
      RegExp(r'- name: flutter[\s\S]*?spec: "([^"]+)"')
          .firstMatch(versionsText)
          ?.group(1) ??
      '?';
  final site =
      RegExp(
        r'^site: (\S+)',
        multiLine: true,
      ).firstMatch(versionsText)?.group(1) ??
      '';

  stdout.writeln(
    '\nKitsune · the agent for Flutter $version '
    '(Kitsune for Flutter $version, Base $spec)\n',
  );

  // 1 · The working folder.
  final folderAnswer =
      options['carpeta'] ?? _ask('Working folder', Directory.current.path);
  final working = Directory(folderAnswer).absolute;
  working.createSync(recursive: true);
  final w = working.path;
  final notebook = Directory('$w${sep}notebook');
  final profileFile = File('${notebook.path}${sep}profile.md');
  final projectFile = File('${notebook.path}${sep}project.md');

  // The language: the profile's, or asked.
  final existing = Profile.read(profileFile);
  final lang =
      existing?.notebookLanguage ??
      languageCode(
        _ask(
          'Language (English, español)',
          // English by default, as Kitsune is international: the person
          // chooses another here.
          'English',
        ),
      );
  final es = lang == 'es';
  String t(String spanish, String english) => es ? spanish : english;
  final templates = Directory('${kit.path}${sep}templates$sep$lang');
  final common = Directory('${kit.path}${sep}templates${sep}common');
  String template(String name) =>
      File('${templates.path}$sep$name').readAsStringSync();

  // 2 · The profile.
  var profileText = '';
  if (existing == null) {
    stdout.writeln(t('\n· Tu perfil\n', '\n· Your profile\n'));
    final name = _ask(
      t('Tu nombre', 'Your name'),
      _run('git', ['config', 'user.name']),
    );
    final roleAnswer = _ask(
      t('Tu papel: mantiene o colabora', 'Your role: maintains or contributes'),
      t('mantiene', 'maintains'),
    ).toLowerCase();
    final contributes =
        roleAnswer.startsWith('colab') || roleAnswer.startsWith('contrib');
    final found = [
      if (_onPath('claude')) 'Claude Code',
      if (_onPath('opencode')) 'OpenCode',
    ];
    final agents = _ask(
      t('Tus agentes', 'Your agents'),
      found.isEmpty ? 'Claude Code' : found.join(', '),
    );
    final accounts = _ask(
      t(
        'Tus cuentas, si usas varias (prefijo: correo, …)',
        'Your accounts, if you use several (prefix: email, …)',
      ),
    );
    final terminal = _ask(
      t('Tu terminal', 'Your terminal'),
      Platform.isWindows
          ? 'PowerShell'
          : (Platform.environment['SHELL'] ?? 'bash').split('/').last,
    );
    final editor = _ask(
      t('Tu editor', 'Your editor'),
      _onPath('code') ? 'VS Code' : '',
    );
    final github = _ask(t('Tu usuario de GitHub', 'Your GitHub user'));
    String filled(String v) => v.isEmpty ? notFilled[lang]! : v;
    profileText = _fill(template('profile.md'), {
      'name': filled(name),
      'role': contributes
          ? t('colabora', 'contributes')
          : t('mantiene', 'maintains'),
      'language': t('español', 'English'),
      'agents': filled(agents),
      'accounts': filled(accounts),
      'terminal': filled(terminal),
      'editor': filled(editor),
      'folder': w,
      'github': filled(github),
    });
  }
  final profile =
      existing ?? Profile(Fields.read(_temporary(profileText), profileFields)!);
  final github = profile.fields['GitHub'] ?? '';

  // 3 · The project.
  var projectText = '';
  var repositories = repositoriesIn(projectFile);
  final given = options['proyecto'];
  final agreeing = !projectFile.existsSync() && given == null;
  if (!projectFile.existsSync() && given != null) {
    projectText = File(given).readAsStringSync();
    repositories = repositoriesIn(File(given));
  }
  if (agreeing) {
    stdout.writeln(t('\n· El proyecto\n', '\n· The project\n'));
    stdout.writeln(
      t(
        'Sus repositorios, uno a uno: la app y, si va aparte, la documentación.\n'
            'Sin dirección, se crea vacío aquí. Intro en la carpeta para terminar.\n',
        'Its repositories, one by one: the app and, if it is separate, the documentation.\n'
            'With no address, it is created empty here. Enter on the folder to finish.\n',
      ),
    );
    final list = <Repository>[];
    for (var i = 1; ; i++) {
      final folder = _ask(
        t('Repositorio $i · carpeta', 'Repository $i · folder'),
        i == 1 ? 'app' : '',
      );
      if (folder.isEmpty) break;
      final origin = _ask(
        t(
          '  dirección del repositorio del proyecto (vacío: se crea aquí)',
          "  address of the project's repository (empty: created here)",
        ),
      );
      final kind = _ask(
        t('  tipo: app, docs u otro', '  kind: app, docs or other'),
        i == 1 ? 'app' : 'docs',
      );
      final branch = _ask(
        t('  rama de integración', '  integration branch'),
        'main',
      );
      list.add(Repository(folder, _kind(kind), branch, origin));
    }
    if (list.isEmpty) {
      stderr.writeln(
        t(
          'Hace falta al menos un repositorio.',
          'At least one repository is needed.',
        ),
      );
      exit(1);
    }
    repositories = list;
  }

  // 4 · The repositories.
  stdout.writeln(t('\n· Los repositorios\n', '\n· The repositories\n'));
  // The ones cloned or created in this run: only they get an `AGENTS.md`
  // from the setup. A repository that was already there is left as it was.
  final fresh = <String>{};
  for (final r in repositories) {
    final folder = '$w$sep${r.folder}';
    if (Directory(folder).existsSync()) {
      stdout.writeln(
        t('  ${r.folder}: ya estaba', '  ${r.folder}: already there'),
      );
      continue;
    }
    if (r.origin.isEmpty) {
      Directory(folder).createSync(recursive: true);
      final ok = _git(folder, [
        'init',
        '--quiet',
        '--initial-branch=${r.branch}',
      ]);
      if (ok) fresh.add(r.folder);
      stdout.writeln(
        ok
            ? t(
                '  ${r.folder}: creado, en ${r.branch}',
                '  ${r.folder}: created, on ${r.branch}',
              )
            : t(
                '  ${r.folder}: git init falló',
                '  ${r.folder}: git init failed',
              ),
      );
      continue;
    }
    var from = r.origin;
    if (!profile.maintains) {
      from = _ask(
        t('  tu copia (fork) de ${r.folder}', '  your fork of ${r.folder}'),
        _fork(r.origin, github),
      );
    }
    final cloned = _git(w, [
      'clone',
      '--quiet',
      '--branch',
      r.branch,
      from,
      r.folder,
    ]);
    if (!cloned) {
      stdout.writeln(
        t(
          '  ${r.folder}: no se pudo clonar $from en ${r.branch}. Clónalo a mano y vuelve a correr el setup.',
          '  ${r.folder}: $from could not be cloned on ${r.branch}. Clone it by hand and run the setup again.',
        ),
      );
      continue;
    }
    fresh.add(r.folder);
    if (!profile.maintains) {
      _git(folder, ['remote', 'add', 'upstream', r.origin]);
    }
    stdout.writeln(
      t(
        '  ${r.folder}: clonado, en ${r.branch}',
        '  ${r.folder}: cloned, on ${r.branch}',
      ),
    );
  }

  // The rest of the project, asked once the repositories are on disk: what is
  // in them gives the suggestions.
  if (agreeing) {
    stdout.writeln();
    final app = repositories.firstWhere(
      (r) => r.kind == 'app',
      orElse: () => repositories.first,
    );
    final docsRepos = repositories.where((r) => r.kind == 'docs').toList();
    final documentation = docsRepos.isNotEmpty
        ? docsRepos.first.folder
        : _ask(
            t(
              'Carpeta de la documentación, dentro de la app',
              'Documentation folder, inside the app',
            ),
            '${app.folder}/docs',
          );
    final kitsuneDocument = _ask(
      t(
        'Documento que explica cómo aplica Kitsune el proyecto',
        'Document that explains how the project applies Kitsune',
      ),
      '$documentation/kitsune.md',
    );
    final twins =
        docsRepos.isNotEmpty &&
        _yes(
          _ask(
            t(
              '¿Cada rama tiene su gemela en ${docsRepos.first.folder}? (sí/no)',
              'Does every branch have its twin in ${docsRepos.first.folder}? (yes/no)',
            ),
            t('sí', 'yes'),
          ),
        );
    final fvm =
        File('$w$sep${app.folder}$sep.fvmrc').existsSync() ||
        Directory('$w$sep${app.folder}$sep.fvm').existsSync();
    final flutter = _ask(
      t(
        'Comando de Flutter (flutter o fvm flutter)',
        'Flutter command (flutter or fvm flutter)',
      ),
      fvm ? 'fvm flutter' : 'flutter',
    );
    final platform = _ask(
      t('Plataforma en la que se arranca la app', 'Platform the app is run on'),
      Platform.isWindows ? 'windows' : (Platform.isMacOS ? 'macos' : 'linux'),
    );
    final prefixes = _ask(
      t('Prefijos de rama', 'Branch prefixes'),
      'feature/, fix/, refactor/, docs/',
    );
    final codeLanguage = _ask(
      t('Idioma del código', 'Code language'),
      t('inglés', 'English'),
    );
    final notebookLanguage = _ask(
      t(
        'Idioma del cuaderno y de los commits',
        'Language of the notebook and the commits',
      ),
      t('español', 'English'),
    );
    final dart = flutter.startsWith('fvm') ? 'fvm dart' : 'dart';
    projectText = _fill(template('project.md'), {
      'project': working.uri.pathSegments.where((s) => s.isNotEmpty).last,
      'spec': spec,
      'implementation': version,
      'documentation': documentation,
      'kitsune_document': kitsuneDocument,
      'twin_branches': twins ? t('sí', 'yes') : t('no', 'no'),
      'flutter': flutter,
      'platform': platform,
      'prefixes': prefixes,
      'code_language': codeLanguage,
      'notebook_language': notebookLanguage,
      'dart': dart,
      'repositories': [
        for (final r in repositories)
          t(
            '- **${r.folder}** · tipo `${r.kind}` · rama `${r.branch}`'
                '${r.origin.isEmpty ? ' · creado aquí' : ' · origen `${r.origin}`'}',
            '- **${r.folder}** · kind `${r.kind}` · branch `${r.branch}`'
                '${r.origin.isEmpty ? ' · created here' : ' · origin `${r.origin}`'}',
          ),
      ].join('\n'),
    });
  }

  // 5 · notebook/.
  stdout.writeln(t('\n· notebook/\n', '\n· notebook/\n'));
  final today = DateTime.now().toIso8601String().substring(0, 10);
  notebook.createSync(recursive: true);
  final kept = <String>[];
  for (final f in const [
    'plans',
    'records',
    'scripts',
    'reviews',
    'analysis',
    'fixes',
    'references',
    'misc',
  ]) {
    final d = Directory('${notebook.path}$sep$f')..createSync(recursive: true);
    if (d.listSync().isEmpty) {
      File('${d.path}$sep.gitkeep').writeAsStringSync('');
      kept.add('$f/.gitkeep');
    }
  }
  final created = <String>[];
  void create(String name, String content) {
    final f = File('${notebook.path}$sep$name');
    if (f.existsSync()) return;
    f.writeAsStringSync(content);
    created.add(name);
  }

  // The project's `AGENTS.md`, in each app just cloned or created that has
  // none: from the template of Kitsune with agents, with what the setup
  // knows filled in. Before the seal, which records it uncommitted.
  final projectNow = Fields.read(
    projectText.isNotEmpty
        ? _temporary(projectText, 'project')
        : (given != null ? File(given) : projectFile),
    projectFields,
  );
  final agentsMd = <String, int>{};
  for (final r in repositories) {
    if (r.kind != 'app' || !fresh.contains(r.folder) || projectNow == null) {
      continue;
    }
    final holes = _projectAgentsMd(
      repo: Directory('$w$sep${r.folder}'),
      app: r.folder,
      template: File(
        '${kitsune.path}${sep}docs$sep$lang${sep}agents${sep}agents-template.md',
      ),
      lang: lang,
      site: site,
      specPath: _specPath(versionsText, spec),
      spec: spec,
      version: version,
      project: projectNow,
      maintainer: profile.maintains ? profile.fields['Name'] : null,
    );
    if (holes != null) agentsMd[r.folder] = holes;
  }
  for (final MapEntry(key: app, value: holes) in agentsMd.entries) {
    stdout.writeln(
      t(
        '  $app/AGENTS.md y $app/CLAUDE.md: creados desde la plantilla, sin commitear, con $holes huecos por rellenar',
        '  $app/AGENTS.md and $app/CLAUDE.md: created from the template, uncommitted, with $holes gaps to fill',
      ),
    );
  }

  final seal = {
    'date': today,
    'repos': {
      for (final r in repositories)
        if (Directory('$w$sep${r.folder}').existsSync())
          r.folder: {
            'branch': branch('$w$sep${r.folder}'),
            'commit': head('$w$sep${r.folder}'),
            'clean': dirtyCount('$w$sep${r.folder}') == 0,
          },
    },
  };

  create('README.md', template('notebook-readme.md'));
  create(
    'CONTEXT.md',
    template('notebook-context.md')
        .replaceAll('{fecha}', today)
        .replaceAll(
          '{agents_md}',
          [
            for (final MapEntry(key: app, value: holes) in agentsMd.entries)
              t(
                ' En `$app/` se crearon `AGENTS.md` y `CLAUDE.md` desde la plantilla de Kitsune con agentes, **sin commitear**, con $holes huecos por rellenar: **la primera rama los completa y los commitea**.',
                ' In `$app/`, `AGENTS.md` and `CLAUDE.md` were created from the Kitsune with agents template, **uncommitted**, with $holes gaps to fill: **the first branch completes and commits them**.',
              ),
          ].join(),
        ),
  );
  if (profileText.isNotEmpty) create('profile.md', profileText);
  if (projectText.isNotEmpty) create('project.md', projectText);
  create(
    '.gitignore',
    File('${common.path}${sep}notebook-gitignore').readAsStringSync(),
  );
  create(
    '.gitattributes',
    File('${common.path}${sep}notebook-gitattributes').readAsStringSync(),
  );
  create('seal.json', '${const JsonEncoder.withIndent('  ').convert(seal)}\n');
  for (final c in created) {
    stdout.writeln(t('  $c: creado', '  $c: created'));
  }
  if (created.isEmpty) {
    stdout.writeln(t('  ya estaba entera', '  already complete'));
  }

  // 6 · The agent, in kitsune/.
  final agent = Directory('$w${sep}kitsune');
  for (final old in ['tools', 'templates']) {
    final d = Directory('${agent.path}$sep$old');
    if (d.existsSync()) d.deleteSync(recursive: true);
  }
  final tools = Directory('${agent.path}${sep}tools')
    ..createSync(recursive: true);
  for (final f in Directory(
    '${kit.path}${sep}tools',
  ).listSync().whereType<File>()) {
    if (f.path.endsWith('.dart')) {
      f.copySync('${tools.path}$sep${f.uri.pathSegments.last}');
    }
  }
  final installed = Directory('${agent.path}${sep}templates')
    ..createSync(recursive: true);
  for (final d in [common, templates]) {
    for (final f in d.listSync().whereType<File>()) {
      f.copySync('${installed.path}$sep${f.uri.pathSegments.last}');
    }
  }
  File('${agent.path}${sep}VERSION').writeAsStringSync('$version\n');
  File('${agent.path}${sep}LANGUAGE').writeAsStringSync('$lang\n');
  final method = File(
    '${kitsune.path}${sep}docs$sep$lang${sep}agents${sep}flutter${sep}method.md',
  );
  File('${agent.path}${sep}method.md')
      .writeAsStringSync(_forOutside(method.readAsStringSync(), site, lang));
  stdout.writeln(
    t(
      '\n· El agente $version, en kitsune/ (el método en español)',
      '\n· The agent $version, in kitsune/ (the method in English)',
    ),
  );

  // 7 · The index files.
  final agents = Profile.read(profileFile)?.agents ?? profile.agents;
  final changes = bringUpToDate(working, installed, agents);
  for (final c in changes) {
    stdout.writeln('  ${describe(c, lang)}');
  }

  // notebook/ in git, with only what the setup created: whatever the person
  // left uncommitted there is theirs, and stays as it was.
  if (!Directory('${notebook.path}$sep.git').existsSync()) {
    _git(notebook.path, ['init', '--quiet']);
  }
  final added = [...created, ...kept];
  if (added.isNotEmpty &&
      !(_git(notebook.path, ['add', '--', ...added]) &&
          _git(notebook.path, [
            'commit',
            '--quiet',
            '-m',
            t(
              'notebook/ preparada con el setup del agente $version',
              'notebook/ set up with the agent setup $version',
            ),
            '--',
            ...added,
          ]))) {
    stdout.writeln(
      t(
        '\n  notebook/: el commit no se pudo hacer (¿falta git config user.name y user.email?). Hazlo a mano:',
        '\n  notebook/: the commit could not be made (are git config user.name and user.email missing?). Make it by hand:',
      ),
    );
    stdout.writeln('  git -C "${notebook.path}" commit -m "notebook/"');
  }

  stdout.writeln(
    t(
      '\nListo. Abre tu agente en $w: lee el método, tu perfil, el proyecto y CONTEXT.md al empezar.\n'
          'Lo acordado del proyecto está en notebook/project.md, y se cambia a mano.',
      '\nDone. Open your agent in $w: it reads the method, your profile, the project and CONTEXT.md when it starts.\n'
          "What was agreed about the project is in notebook/project.md, and it is changed by hand.",
    ),
  );
}

/// `--name value` options, with their Spanish and English names.
Map<String, String> _options(List<String> arguments) {
  const names = {
    '--proyecto': 'proyecto',
    '--project': 'proyecto',
    '--carpeta': 'carpeta',
    '--folder': 'carpeta',
  };
  final out = <String, String>{};
  for (var i = 0; i < arguments.length; i++) {
    final name = names[arguments[i]];
    if (name == null) {
      stderr.writeln('?: ${arguments[i]}');
      exit(64);
    }
    if (i + 1 >= arguments.length) {
      stderr.writeln('${arguments[i]} <…>');
      exit(64);
    }
    out[name] = arguments[++i];
  }
  return out;
}

/// Asks [question] and returns the answer, or [suggestion] if it is empty or
/// there is nothing more to read.
String _ask(String question, [String suggestion = '']) {
  stdout.write(
    suggestion.isEmpty ? '$question: ' : '$question [$suggestion]: ',
  );
  final line = stdin.readLineSync(encoding: utf8);
  if (line == null) {
    stdout.writeln();
    return suggestion;
  }
  final answer = line.trim();
  return answer.isEmpty ? suggestion : answer;
}

bool _yes(String answer) {
  final a = answer.trim().toLowerCase();
  return a.startsWith('s') || a.startsWith('y');
}

String _kind(String answer) {
  final a = answer.trim().toLowerCase();
  if (a.startsWith('app')) return 'app';
  if (a.startsWith('doc')) return 'docs';
  return 'other';
}

/// [template] with each `{key}` replaced.
String _fill(String template, Map<String, String> values) {
  var out = template;
  for (final MapEntry(:key, :value) in values.entries) {
    out = out.replaceAll('{$key}', value);
  }
  return out;
}

/// The fork of [origin] under [user] on GitHub, as a suggestion.
String _fork(String origin, String user) {
  final m = RegExp(r'github\.com[:/][^/]+/(.+)$').firstMatch(origin);
  if (m == null || user.isEmpty) return '';
  return 'https://github.com/$user/${m.group(1)}';
}

/// What a command says, or empty if it failed or doesn't exist.
String _run(String command, List<String> arguments) {
  try {
    final r = Process.runSync(command, arguments, stdoutEncoding: utf8);
    return r.exitCode == 0 ? (r.stdout as String).trim() : '';
  } on ProcessException {
    return '';
  }
}

bool _onPath(String command) =>
    _run(Platform.isWindows ? 'where' : 'which', [command]).isNotEmpty;

bool _git(String folder, List<String> arguments) {
  final r = Process.runSync('git', ['-C', folder, ...arguments]);
  if (r.exitCode != 0) stderr.write(r.stderr);
  return r.exitCode == 0;
}

/// A file holding [text], to read a profile or a project not written yet
/// with the same reader as one on disk.
File _temporary(String text, [String name = 'profile']) {
  final f = File(
    '${Directory.systemTemp.path}${Platform.pathSeparator}kitsune-agent-$name-$pid.md',
  )..writeAsStringSync(text);
  return f;
}

/// The folder of the spec [version] inside `docs/<language>/`, as
/// `versions.yaml` says: `spec` for the one being written, `archive/<v>`
/// for a published one.
String _specPath(String versions, String version) =>
    RegExp('- version: "${RegExp.escape(version)}"\\s*\\n\\s*path: (\\S+)')
        .firstMatch(versions)
        ?.group(1) ??
    'spec';

/// Writes the project's `AGENTS.md` in [repo], from the template of Kitsune
/// with agents in [lang], and a `CLAUDE.md` that imports it, if they are
/// missing. Returns how many gaps (`<…>`) are left for the first branch to
/// fill, or `null` if the repository already had an `AGENTS.md`.
///
/// It fills in what the setup knows: the project, the versions, the links to
/// the spec and to Kitsune for Flutter, the project's document, who
/// maintains the architecture (if it is the person) and the commands. The
/// section for a technology with no implementation goes away: Flutter has
/// one. What the template asks and the setup doesn't know stays as a gap,
/// and the gaps are counted, so that a change in the template shows up as
/// more of them, never as a wrong value.
int? _projectAgentsMd({
  required Directory repo,
  required String app,
  required File template,
  required String lang,
  required String site,
  required String specPath,
  required String spec,
  required String version,
  required Fields project,
  required String? maintainer,
}) {
  final sep = Platform.pathSeparator;
  final agents = File('${repo.path}${sep}AGENTS.md');
  if (agents.existsSync() || !template.existsSync()) return null;
  final page = template.readAsStringSync();
  final block = RegExp(r'```markdown\n([\s\S]*?)\n```\n')
      .firstMatch(page)
      ?.group(1);
  if (block == null) return null;

  final es = lang == 'es';
  final flutter = project['Flutter command'] ?? 'flutter';
  final dart = flutter.startsWith('fvm') ? 'fvm dart' : 'dart';
  final url = site.isEmpty ? '' : '$site$lang/';
  // The project's document, as seen from this repository.
  final document = project['Kitsune document'];
  final documentRef = document == null
      ? null
      : document.startsWith('$app/')
      ? '`${document.substring(app.length + 1)}`'
      : es
      ? '`${document.split('/').skip(1).join('/')}`, en el repositorio `${document.split('/').first}`'
      : '`${document.split('/').skip(1).join('/')}`, in the repository `${document.split('/').first}`';

  // Each gap by its words, which may be split across lines.
  RegExp gap(String words) =>
      RegExp(RegExp.escape(words).replaceAll(' ', r'\s+'));
  final fills = <(RegExp, String?)>[
    if (es) ...[
      (gap('<Nombre del proyecto>'), project['Project']),
      (
        gap('**Kitsune Architecture <versión>**'),
        '**Kitsune Architecture $spec**',
      ),
      (
        gap('**Kitsune para <tecnología> <versión>**'),
        '**Kitsune para Flutter $version**',
      ),
      (
        gap('<enlace a la versión>'),
        url.isEmpty ? null : '$url$specPath/index.md',
      ),
      (
        gap('<enlace a su `kitsune-rules.md`>'),
        url.isEmpty ? null : '$url$specPath/kitsune-rules.md',
      ),
      (
        gap('Kitsune para <tecnología>: <enlace>'),
        url.isEmpty
            ? null
            : 'Kitsune para Flutter: ${url}implementations/flutter/kitsune-flutter.md',
      ),
      (gap('<enlace al documento del proyecto>'), documentRef),
      (gap('<quién mantiene la arquitectura>'), maintainer),
      (gap('en <dónde>.'), 'en el documento del proyecto.'),
      (
        gap('`<comando>` **antes de dar'),
        '`$flutter test test/architecture` **antes de dar',
      ),
      (gap('Instalar: `<comando>`'), 'Instalar: `$flutter pub get`'),
      (gap('Analizar: `<comando>`'), 'Analizar: `$dart analyze`'),
      (gap('Probar: `<comando>`'), 'Probar: `$flutter test`'),
    ] else ...[
      (gap('<Project name>'), project['Project']),
      (
        gap('**Kitsune Architecture <version>**'),
        '**Kitsune Architecture $spec**',
      ),
      (
        gap('**Kitsune for <technology> <version>**'),
        '**Kitsune for Flutter $version**',
      ),
      (
        gap('<link to the version>'),
        url.isEmpty ? null : '$url$specPath/index.md',
      ),
      (
        gap('<link to its `kitsune-rules.md`>'),
        url.isEmpty ? null : '$url$specPath/kitsune-rules.md',
      ),
      (
        gap('Kitsune for <technology>: <link>'),
        url.isEmpty
            ? null
            : 'Kitsune for Flutter: ${url}implementations/flutter/kitsune-flutter.md',
      ),
      (gap("<link to the project's document>"), documentRef),
      (gap('<who maintains the architecture>'), maintainer),
      (gap('in <where>.'), "in the project's document."),
      (
        gap('`<command>` **before calling'),
        '`$flutter test test/architecture` **before calling',
      ),
      (gap('Install: `<command>`'), 'Install: `$flutter pub get`'),
      (gap('Analyse: `<command>`'), 'Analyse: `$dart analyze`'),
      (gap('Test: `<command>`'), 'Test: `$flutter test`'),
    ],
  ];
  var text = block;
  for (final (pattern, value) in fills) {
    if (value != null) text = text.replaceAll(pattern, value);
  }
  // Flutter has an implementation: the section for writing one goes away.
  text = text.replaceFirst(
    RegExp(
      es
          ? r'## Si el proyecto escribe su implementación\n[\s\S]*?\n(?=## )'
          : r'## If the project writes its implementation\n[\s\S]*?\n(?=## )',
    ),
    '',
  );
  agents.writeAsStringSync('$text\n');
  final claude = File('${repo.path}${sep}CLAUDE.md');
  if (!claude.existsSync()) claude.writeAsStringSync('@AGENTS.md\n');
  return RegExp(r'<[^<>]+>').allMatches(text).length;
}

/// The method as it is read outside this repository: without its frontmatter,
/// and with its relative links leading to the same pages on the site.
String _forOutside(String page, String site, String lang) {
  var text = page;
  if (text.startsWith('---')) {
    final end = text.indexOf('\n---', 3);
    text = text.substring(text.indexOf('\n', end + 1) + 1).trimLeft();
  }
  if (site.isEmpty) return text;
  final base = Uri.parse('$site$lang/agents/flutter/');
  return text.replaceAllMapped(RegExp(r'\]\(([^)\s#][^)\s]*)\)'), (m) {
    final target = m.group(1)!;
    if (RegExp(r'^[a-z][a-z0-9+.-]*:').hasMatch(target)) return m.group(0)!;
    final hash = target.indexOf('#');
    var path = hash < 0 ? target : target.substring(0, hash);
    final fragment = hash < 0 ? '' : target.substring(hash);
    if (path.endsWith('index.md')) {
      path = path.substring(0, path.length - 'index.md'.length);
    } else if (path.endsWith('.md')) {
      path = '${path.substring(0, path.length - 3)}/';
    }
    return '](${base.resolve(path)}$fragment)';
  });
}
