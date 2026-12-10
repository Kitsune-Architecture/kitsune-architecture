import 'dart:convert';
import 'dart:io';

import 'hooks.dart';
import 'indexes.dart';
import 'profile.dart';
import 'root.dart';

/// Claude Code's start hook (SessionStart).
///
/// Compares `notebook/seal.json` with the real git state of the repositories it
/// names, and puts the result in front of the agent: one line if they match; if
/// not, what doesn't match and what to do (the method, §0). It also fetches
/// `origin`, with a time limit, and warns if it is ahead —a pull request merged
/// on GitHub and not pulled yet—; brings the index files up to date from their
/// templates (`indexes.dart`); and notes how everything was at the start, so the
/// stop hook knows whether something shared was touched in the session.
///
/// What it says is in the language the agent was installed in, like the method
/// the agent was given.
Future<void> main() async {
  final input = readInput();
  final session = (input['session_id'] as String?) ?? 'no-id';
  final working = workingFolder.path;
  final notebook = notebookFolder.path;
  final sep = Platform.pathSeparator;
  final es = installedLanguage == 'es';
  String t(String spanish, String english) => es ? spanish : english;

  final profile = Profile.read(File('$notebook${sep}profile.md'));
  final person =
      profile?.nameOr(t('la persona', 'the person')) ??
      t('la persona', 'the person');

  final sealFile = File('$notebook${sep}seal.json');
  final seal = sealFile.existsSync() ? readJson(sealFile) : <String, dynamic>{};
  final repos = (seal['repos'] as Map<String, dynamic>?) ?? {};

  // Origin first, all at once: it is the only thing that waits on the network.
  const limit = Duration(seconds: 8);
  final folders = [for (final name in repos.keys) '$working$sep$name'];
  final fetched = await fetchOrigin(folders, limit);

  final lines = <String>[];
  final warnings = <String>[];
  var mismatch = false;
  final heads = <String, String>{};

  for (final MapEntry(key: name, value: value) in repos.entries) {
    final wanted = value as Map<String, dynamic>;
    final folder = '$working$sep$name';
    final itsBranch = branch(folder);
    final itsCommit = head(folder);
    final itsDirty = dirtyCount(folder);
    heads[name] = itsCommit;

    final wantedBranch = '${wanted['branch']}';
    final wantedCommit = '${wanted['commit']}';
    final problems = <String>[];
    if (itsBranch != wantedBranch) {
      problems.add(
        t(
          'rama $itsBranch (el sello dice $wantedBranch)',
          'branch $itsBranch (the seal says $wantedBranch)',
        ),
      );
    }
    // A repository created by the setup has no commit yet, and the seal says so.
    final sameCommit = itsCommit.isEmpty || wantedCommit.isEmpty
        ? itsCommit == wantedCommit
        : itsCommit.startsWith(wantedCommit) ||
              wantedCommit.startsWith(itsCommit);
    if (!sameCommit) {
      problems.add(
        t(
          'commit $itsCommit (el sello dice $wantedCommit)',
          'commit $itsCommit (the seal says $wantedCommit)',
        ),
      );
    }
    if (wanted['clean'] == true && itsDirty > 0) {
      problems.add(
        t('$itsDirty cambios sin commitear', '$itsDirty uncommitted changes'),
      );
    }

    if (problems.isNotEmpty) {
      mismatch = true;
      lines.add('- $name: ${problems.join('; ')}');
    } else if (wanted['dirty_on_purpose'] == true) {
      lines.add(
        t(
          '- $name: sucio a propósito, como dice el sello ($itsDirty rutas). NO reconciliar.',
          '- $name: dirty on purpose, as the seal says ($itsDirty paths). Do NOT reconcile.',
        ),
      );
    }

    if (fetched.contains(folder)) {
      final ahead = aheadCount(folder, wantedBranch) ?? 0;
      if (ahead > 0) {
        warnings.add(
          t(
            '- $name: origin/$wantedBranch va $ahead commits por delante de tu $wantedBranch: '
                'hay fusiones sin traer. Díselo a $person (git pull origin $wantedBranch), y el sello después.',
            '- $name: origin/$wantedBranch is $ahead commits ahead of your $wantedBranch: '
                'there are merges not pulled yet. Tell $person (git pull origin $wantedBranch), and the seal after.',
          ),
        );
      }
    }
  }
  final notFetched = folders.where((f) => !fetched.contains(f)).length;
  if (notFetched > 0) {
    warnings.add(
      t(
        '- origin: no se pudo comprobar en $notFetched de ${folders.length} repositorios '
            '(sin red, sin remoto, o sin respuesta en ${limit.inSeconds} s). El sello se comprobó contra lo local.',
        '- origin: could not be checked in $notFetched of ${folders.length} repositories '
            '(no network, no remote, or no answer in ${limit.inSeconds} s). The seal was checked against what is local.',
      ),
    );
  }

  // notebook/ too: whatever was left uncommitted in another session.
  final notebookDirty = dirtyCount(notebook);
  if (notebookDirty > 0) {
    mismatch = true;
    lines.add(
      t(
        '- notebook/: $notebookDirty cambios sin commitear de una sesión anterior.',
        '- notebook/: $notebookDirty uncommitted changes from an earlier session.',
      ),
    );
  }

  // The index files, up to date with their templates.
  final changedIndexes = bringUpToDate(
    workingFolder,
    Directory('${agentFolder.path}${sep}templates'),
    profile?.agents ?? {},
  );

  // How everything was at the start, for the stop hook.
  snapshot(session).writeAsStringSync(
    jsonEncode({
      'start': DateTime.now().toIso8601String(),
      'heads': heads,
      'notebook': head(notebook),
      'context': fingerprint(File('$notebook${sep}CONTEXT.md')),
    }),
  );

  final date = seal['date'] ?? '?';
  final parts = <String>[];
  if (!sealFile.existsSync()) {
    parts.add(
      t(
        'No hay notebook/seal.json: no se puede comprobar el estado de los repositorios. '
            'Pregúntale a $person y propón correr el setup del agente (el método, §6).',
        'There is no notebook/seal.json: the state of the repositories cannot be checked. '
            'Ask $person and suggest running the agent\'s setup (the method, §6).',
      ),
    );
  } else if (mismatch) {
    parts.add(
      t(
        'SELLO: git real NO coincide con notebook/seal.json (puesto el $date).\n'
            '${lines.join('\n')}\n'
            'Antes de trabajar (el método, §0): mira el «AHORA» de notebook/CONTEXT.md. Si es la rama en curso que dice, no es un desfase. '
            'Si no, reconcilia —lee git real, pon CONTEXT.md y seal.json al día— y avisa a $person antes de empezar.',
        'SEAL: real git does NOT match notebook/seal.json (set on $date).\n'
            '${lines.join('\n')}\n'
            'Before working (the method, §0): look at the «NOW» of notebook/CONTEXT.md. If it is the branch in progress it names, it is not a gap. '
            'If not, reconcile —read real git, bring CONTEXT.md and seal.json up to date— and tell $person before starting.',
      ),
    );
  } else {
    parts.add(
      t(
            'Sello comprobado: git real coincide con notebook/seal.json (puesto el $date).',
            'Seal checked: real git matches notebook/seal.json (set on $date).',
          ) +
          (lines.isEmpty ? '' : '\n${lines.join('\n')}'),
    );
  }
  if (warnings.isNotEmpty) {
    parts.add('${t('Y origin:', 'And origin:')}\n${warnings.join('\n')}');
  }
  if (profile == null) {
    parts.add(
      t(
        'No hay notebook/profile.md: no sabes cómo se llama la persona, si mantiene el proyecto ni en qué terminal le das los comandos. '
            'Pregúntaselo antes de suponer, y propón correr el setup del agente, que lo crea preguntando.',
        'There is no notebook/profile.md: you don\'t know the person\'s name, whether they maintain the project, or which terminal to give them commands for. '
            'Ask before assuming, and suggest running the agent\'s setup, which creates it by asking.',
      ),
    );
  }
  if (!File('$notebook${sep}project.md').existsSync()) {
    parts.add(
      t(
        'No hay notebook/project.md: no sabes los repositorios, las ramas ni los comandos del proyecto. Pregúntalo y propón correr el setup.',
        'There is no notebook/project.md: you don\'t know the project\'s repositories, branches or commands. Ask, and suggest running the setup.',
      ),
    );
  }
  if (changedIndexes.isNotEmpty) {
    parts.add(
      t(
            'Índices puestos al día desde kitsune/templates/ (no se editan a mano):',
            'Index files brought up to date from kitsune/templates/ (not edited by hand):',
          ) +
          '\n${changedIndexes.map((c) => '- ${describe(c, installedLanguage)}').join('\n')}\n' +
          t(
            'Esta sesión ya cargó los de antes: lo nuevo vale desde la siguiente. Díselo a $person.',
            'This session already loaded the old ones: the new ones apply from the next. Tell $person.',
          ),
    );
  }

  answer({
    'hookSpecificOutput': {
      'hookEventName': 'SessionStart',
      'additionalContext': parts.join('\n\n'),
    },
  });
  // A cut-off `fetch` may leave its child alive (on Windows,
  // `git-remote-https`), and with it the pipe Dart waits to be closed: it exits
  // without waiting.
  await stdout.flush();
  exit(0);
}
