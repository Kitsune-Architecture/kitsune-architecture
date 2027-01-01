import 'dart:io';

import 'package:docs_check/docs_check.dart';

import 'docs_check.dart' show repoRoot;

/// Writes the code under every include of the docs from the examples, at the
/// tag `versions.yaml` gives them. The check `includes` then passes.
///
///     dart run docs_check:includes
void main() {
  final repo = DocsRepo(repoRoot());
  final source = ExampleSource(repo);
  var total = 0;
  for (final e in repo.examples.expand(withDraft)) {
    final copied = writeScreenshots(source, e);
    if (copied > 0) stdout.writeln('screenshots of ${e.name}: $copied');
    total += copied;
  }
  for (final language in repo.docsLanguages) {
    for (final MapEntry(key: path, value: file)
        in repo.markdownOf(language).entries) {
      // A frozen version keeps the code it had.
      if (repo.isFrozen(path)) continue;
      final changed = writeIncludes(source, file, language: language, at: path);
      if (changed > 0) {
        stdout.writeln('${DocsRepo.docsFolder}/$language/$path: $changed');
      }
      total += changed;
    }
  }
  stdout.writeln('$total file(s) or block(s) written.');
  final left = runChecks(repo, ['includes']);
  for (final v in left) {
    stdout.writeln(v);
  }
  if (left.isNotEmpty) exit(1);
}
