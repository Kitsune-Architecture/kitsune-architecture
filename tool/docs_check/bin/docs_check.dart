import 'dart:io';

import 'package:docs_check/docs_check.dart';
import 'package:path/path.dart' as p;

/// Runs every check on the repository (or the ones named) and exits with 1
/// if any finds a problem.
///
///     dart run docs_check            # from tool/docs_check
///     dart run docs_check links rules
void main(List<String> args) {
  final unknown = args.where((a) => !allChecks.containsKey(a)).toList();
  if (unknown.isNotEmpty) {
    stderr.writeln(
      'Unknown check: ${unknown.join(', ')}. Checks: ${allChecks.keys.join(', ')}',
    );
    exit(64);
  }
  final repo = DocsRepo(repoRoot());
  final violations = runChecks(repo, args.isEmpty ? null : args);
  for (final v in violations) {
    stdout.writeln(v);
  }
  final ran = args.isEmpty ? allChecks.keys : args;
  if (violations.isEmpty) {
    stdout.writeln('OK · ${ran.join(', ')}');
  } else {
    stdout.writeln('${violations.length} problem(s).');
    exit(1);
  }
}

/// The repository root: the nearest folder, from here upwards, that holds
/// `tool/docs_check/`. Works from the root, from this package or in CI.
String repoRoot() {
  var dir = Directory.current.absolute;
  while (true) {
    if (File(p.join(dir.path, 'tool', 'docs_check', 'pubspec.yaml'))
        .existsSync()) {
      return dir.path;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      stderr.writeln('Run it inside the kitsune-architecture repository.');
      exit(64);
    }
    dir = parent;
  }
}
