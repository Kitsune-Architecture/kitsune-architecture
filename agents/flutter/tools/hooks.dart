/// What the two Claude Code hooks, `start_hook.dart` and `stop_hook.dart`, and
/// the setup share: reading their input, git, and the answer.
library;

import 'dart:convert';
import 'dart:io';

/// The input Claude Code gives a hook on standard input, as JSON. Empty when run
/// by hand from a terminal: then it doesn't wait to read it.
Map<String, dynamic> readInput() {
  if (stdin.hasTerminal) return {};
  try {
    final bytes = <int>[];
    for (var b = stdin.readByteSync(); b != -1; b = stdin.readByteSync()) {
      bytes.add(b);
    }
    final raw = utf8.decode(bytes, allowMalformed: true);
    if (raw.trim().isEmpty) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  } on Object {
    return {};
  }
}

/// The byte order mark (U+FEFF), written by its number so it can be seen.
final _byteOrderMark = String.fromCharCode(0xFEFF);

/// Reads a JSON file, without the byte order mark some Windows tools leave.
Map<String, dynamic> readJson(File file) {
  var text = file.readAsStringSync();
  if (text.startsWith(_byteOrderMark)) text = text.substring(1);
  return jsonDecode(text) as Map<String, dynamic>;
}

/// Runs git in [folder] and returns what it says, or empty if it failed.
String git(String folder, List<String> arguments) {
  final r = Process.runSync('git', [
    '-C',
    folder,
    ...arguments,
  ], stdoutEncoding: utf8);
  return r.exitCode == 0 ? (r.stdout as String).trim() : '';
}

/// The commit a repository is at, in seven characters.
String head(String folder) => git(folder, ['rev-parse', '--short=7', 'HEAD']);

/// The branch a repository is on; also in a repository with no commits yet,
/// and `HEAD` when it is on no branch.
String branch(String folder) {
  final name = git(folder, ['symbolic-ref', '--quiet', '--short', 'HEAD']);
  return name.isNotEmpty
      ? name
      : git(folder, ['rev-parse', '--abbrev-ref', 'HEAD']);
}

/// How many paths it has uncommitted.
int dirtyCount(String folder) => git(folder, [
  'status',
  '--porcelain',
]).split('\n').where((l) => l.trim().isNotEmpty).length;

/// Runs `git fetch` in every folder at once, and waits at most [limit] for all
/// of them. Returns the ones that fetched `origin` in time and without error;
/// the rest are cut off. Never asking for credentials: a hook has nobody to ask.
/// `fetch` doesn't touch branches or files.
Future<Set<String>> fetchOrigin(List<String> folders, Duration limit) async {
  final processes = <String, Process>{};
  for (final f in folders) {
    try {
      final p = await Process.start(
        'git',
        ['-C', f, 'fetch', '--quiet', 'origin'],
        environment: {'GIT_TERMINAL_PROMPT': '0'},
      );
      p.stdout.drain<void>();
      p.stderr.drain<void>();
      processes[f] = p;
    } on Object {
      // No git, or no folder: that one is not fetched.
    }
  }
  final fetched = <String>{};
  await Future.wait([
    for (final MapEntry(key: f, value: p) in processes.entries)
      p.exitCode.then((code) {
        if (code == 0) fetched.add(f);
      }),
  ]).timeout(limit, onTimeout: () => []);
  for (final MapEntry(key: f, value: p) in processes.entries) {
    if (fetched.contains(f)) continue;
    // On Windows, killing `git` leaves its child `git-remote-https` alive until
    // the connection gives up: the whole tree is cut.
    if (Platform.isWindows) {
      Process.runSync('taskkill', ['/T', '/F', '/PID', '${p.pid}']);
    } else {
      p.kill();
    }
  }
  return fetched;
}

/// How many commits `origin/<branch>` is ahead of `<branch>`; `null` if either
/// doesn't exist (a work branch, which doesn't live on the remote).
int? aheadCount(String folder, String branch) => int.tryParse(
  git(folder, ['rev-list', '--count', '$branch..origin/$branch']),
);

/// The fingerprint of a file's content, to know whether it changed during the
/// session: git's, because Dart has no SHA-256 without dependencies.
String fingerprint(File file) =>
    file.existsSync() ? git(file.parent.path, ['hash-object', file.path]) : '';

/// Where the start hook leaves how everything was at the start, for the stop
/// hook.
File snapshot(String session) => File(
  '${Directory.systemTemp.path}${Platform.pathSeparator}kitsune-agent-session-$session.json',
);

/// Writes a hook's answer in UTF-8, not depending on the console's code page.
void answer(Map<String, dynamic> response) {
  stdout.encoding = utf8;
  stdout.write(jsonEncode(response));
}
