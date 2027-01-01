import 'dart:io';

import 'package:docs_check/docs_check.dart';
import 'package:path/path.dart' as p;

/// Writes the manifest that freezes a folder of the docs. Run it once, when a
/// version is archived; after that, the `frozen` check fails if it changes.
///
///     dart run docs_check:freeze ../../site/content/es/archive/2.0
void main(List<String> args) {
  if (args.length != 1 || !Directory(args.single).existsSync()) {
    stderr.writeln('Usage: dart run docs_check:freeze <folder>');
    exit(64);
  }
  final dir = p.normalize(p.absolute(args.single));
  final manifest = File(p.join(dir, manifestName));
  if (manifest.existsSync()) {
    stderr.writeln('$dir is already frozen. A frozen version does not change.');
    exit(1);
  }
  manifest.writeAsStringSync(buildManifest(DocsRepo(dir), dir));
  stdout.writeln('Frozen: ${manifest.path}');
}
