// The real repository passes every check. This is the test CI runs on each
// pull request; checks_test.dart proves each check can fail.
import 'dart:io';

import 'package:docs_check/docs_check.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final repo = DocsRepo(p.join(Directory.current.path, '..', '..'));
  for (final name in allChecks.keys) {
    test('the repository passes `$name`', () {
      final found = runChecks(repo, [name]);
      expect(found, isEmpty, reason: found.join('\n'));
    });
  }
}
