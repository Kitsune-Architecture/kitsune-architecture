import 'dart:io';

import 'package:docs_check/docs_check.dart';

import 'docs_check.dart' show repoRoot;

/// Archives the current version of an implementation and makes the next one
/// current, when a new version of it starts. See [archiveImplementation].
///
///     dart run docs_check:archive flutter --next 1.1
///     dart run docs_check:archive flutter --next 2.0 --spec 2.2
void main(List<String> args) {
  String? option(String name) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final next = option('next');
  final name = args.isEmpty || args.first.startsWith('--') ? null : args.first;
  if (name == null || next == null) {
    stderr.writeln(
      'Usage: dart run docs_check:archive <implementation> --next <version> [--spec <version>]',
    );
    exit(64);
  }
  final repo = DocsRepo(repoRoot());
  try {
    final left = archiveImplementation(
      repo,
      name,
      next: next,
      spec: option('spec'),
    );
    left.forEach(stdout.writeln);
  } on ArchiveError catch (e) {
    stderr.writeln(e.message);
    exit(1);
  }
}
