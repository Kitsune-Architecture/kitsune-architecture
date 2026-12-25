import 'package:jaspr/jaspr.dart' show Import;

// Of generation: what only exists while generating is imported with
// @Import, so the barrel that gathers it compiles in the browser too
// (the Jaspr tutorial, *The two environments*).
@Import.onServer(
  'dart:io',
  show: [#Directory, #File, #FileSystemEntity, #FileSystemEntityType],
)
import 'build_files_infra.imports.dart';

import 'package:archive/archive.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:path/path.dart' as p;

/// The folder the site is built into (`build/jaspr`): what is written there
/// besides the pages that `jaspr build` writes.
///
/// It is of generation: it writes the disk with `dart:io`. It receives only
/// simple values (R32).
final class BuildFilesInfra {
  BuildFilesInfra._();

  /// The only instance.
  static final BuildFilesInfra instance = BuildFilesInfra._();

  /// The folder of the build: the one configs/ gives. A test changes it for
  /// a folder of its own (§8.3).
  String root = SiteConstantConfig.buildFolder;

  /// Whether `jaspr build` has left its folder.
  bool exists() => Directory(root).existsSync();

  /// Writes [bytes] at [path], inside the build, creating its folders.
  void write(String path, List<int> bytes) {
    final file = File(p.join(root, path))..createSync(recursive: true);
    file.writeAsBytesSync(bytes);
  }

  /// Writes at [path] a zip with [files], by their path inside it, in order.
  void pack(String path, Map<String, List<int>> files) {
    final archive = Archive();
    for (final MapEntry(key: name, value: bytes) in files.entries) {
      archive.addFile(ArchiveFile.bytes(name, bytes));
    }
    write(path, ZipEncoder().encode(archive));
  }

  /// Removes the file or folder at [path], if it is there. Says whether it
  /// was.
  bool remove(String path) {
    final full = p.join(root, path);
    // With `==` and not `case`: in the browser these are stand-ins, not
    // constants.
    final type = FileSystemEntity.typeSync(full);
    if (type == FileSystemEntityType.directory) {
      Directory(full).deleteSync(recursive: true);
      return true;
    }
    if (type == FileSystemEntityType.notFound) return false;
    File(full).deleteSync();
    return true;
  }

  /// Copies the file at [from] to [to], both inside the build. Says whether
  /// [from] was there.
  bool copy(String from, String to) {
    final file = File(p.join(root, from));
    if (!file.existsSync()) return false;
    file.copySync(p.join(root, to));
    return true;
  }
}
