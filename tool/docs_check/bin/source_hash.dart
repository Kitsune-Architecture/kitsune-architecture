import 'dart:io';

import 'package:docs_check/docs_check.dart';

/// Prints the `source_hash` a translation of the given source file needs.
///
///     dart run docs_check:source_hash ../../site/content/es/spec/01-introduccion.md
void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run docs_check:source_hash <source .md file>');
    exit(64);
  }
  stdout.writeln(hashText(File(args.single).readAsStringSync()));
}
