import 'dart:io';

import 'package:docs_check/docs_check.dart';
import 'package:path/path.dart' as p;

import 'docs_check.dart' show repoRoot;

/// Writes into a clone of the repository of the agents what it takes from
/// the site: the version of Kitsune with agents, the method and the setup of
/// its agent, and its skills (see `agentFiles`). Run it after changing them
/// on the site; the `versions` check then compares the clone, at its tag,
/// with the site.
///
///     dart run docs_check:agent ../../../kitsune-agents
void main(List<String> args) {
  if (args.length != 1 || !Directory(args.single).existsSync()) {
    stderr.writeln('Usage: dart run docs_check:agent <kitsune-agents folder>');
    exit(64);
  }
  final repo = DocsRepo(repoRoot());
  final ed = agentEdition(repo);
  if (ed == null) {
    stderr.writeln(
      'No agent of Kitsune with agents on the site (agents/$agentFolder/).',
    );
    exit(1);
  }
  final into = p.normalize(p.absolute(args.single));
  final (written, removed) = writeAgent(repo, ed, into);
  for (final f in written) {
    stdout.writeln('Written: $f');
  }
  for (final f in removed) {
    stdout.writeln('Removed: $f');
  }
  if (written.isEmpty && removed.isEmpty) {
    stdout.writeln('Already the same as the site: $into');
  }
}
