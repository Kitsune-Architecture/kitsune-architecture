/// Loads `docs/` like [FilesystemLoader], with one change: a page whose
/// route ends in a segment with a dot (`archive/2.0/index.md`,
/// `migration/v2.0-to-v2.1.md`) gets the route `…/2.0/index.html`.
/// `jaspr build` writes a route whose last segment looks like a file name
/// to a file of that name, not to a folder with an `index.html`, and the
/// links of the site point to folders.
library;

import 'package:file/file.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:path/path.dart' as p;

final class DocsLoader extends FilesystemLoader {
  DocsLoader(super.directory) : super(filterExtensions: const {'.md'});

  @override
  Future<List<FilePageSource>> loadPageSources() async {
    final sources = await super.loadPageSources();
    return [
      for (final s in sources)
        if (p.posix.extension(s.url).isNotEmpty)
          _DottedSource(s.path, s.file, s.loader)
        else
          s,
    ];
  }
}

final class _DottedSource extends FilePageSource {
  _DottedSource(this.realPath, File file, RouteLoaderBase loader)
    : super(_routePath(realPath), file, loader, keepSuffix: true);

  /// `es/archive/2.0/index.md` → `es/archive/2.0/index.html`;
  /// `es/migration/v2.0-to-v2.1.md` → `es/migration/v2.0-to-v2.1/index.html`.
  static String _routePath(String path) {
    final folder = p.posix.basename(path) == 'index.md'
        ? p.posix.dirname(path)
        : p.posix.withoutExtension(path);
    return '$folder/index.html';
  }

  final String realPath;

  @override
  Future<Page> buildPage() async => Page(
    path: realPath,
    url: url,
    content: await file.readAsString(),
    config: config,
    loader: loader,
  );
}
