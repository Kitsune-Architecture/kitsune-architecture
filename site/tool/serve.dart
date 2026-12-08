/// Serves the built site (`build/jaspr`) to look at it before publishing,
/// as GitHub Pages would: under `KITSUNE_SITE_BASE`, a folder by its
/// `index.html`. From `site/`:
///
///     dart run tool/serve.dart [port]
library;

import 'dart:io';

import 'package:path/path.dart' as p;

const _types = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.md': 'text/markdown; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.zip': 'application/zip',
};

Future<void> main(List<String> args) async {
  var base = Platform.environment['KITSUNE_SITE_BASE'] ?? '/';
  if (!base.startsWith('/')) base = '/$base';
  if (!base.endsWith('/')) base = '$base/';
  // site/build/jaspr, wherever it is run from.
  final site = p.dirname(p.dirname(p.fromUri(Platform.script)));
  final root = p.join(site, 'build', 'jaspr');
  final port = args.isEmpty ? 8080 : int.parse(args.first);
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Serving $root at http://localhost:$port$base');
  await for (final request in server) {
    final path = Uri.decodeComponent(request.uri.path);
    final response = request.response;
    if (!path.startsWith(base)) {
      response
        ..statusCode = HttpStatus.found
        ..headers.set('location', base);
      await response.close();
      continue;
    }
    var file = File(p.normalize(p.join(root, path.substring(base.length))));
    if (!p.isWithin(root, file.path) && file.path != root) {
      response.statusCode = HttpStatus.forbidden;
      await response.close();
      continue;
    }
    if (Directory(file.path).existsSync()) {
      if (!path.endsWith('/')) {
        response
          ..statusCode = HttpStatus.movedPermanently
          ..headers.set('location', '$path/');
        await response.close();
        continue;
      }
      file = File(p.join(file.path, 'index.html'));
    }
    if (!file.existsSync()) {
      response.statusCode = HttpStatus.notFound;
      response.write('Not found: $path');
      await response.close();
      continue;
    }
    response.headers.set(
      'content-type',
      _types[p.extension(file.path)] ?? 'application/octet-stream',
    );
    await response.addStream(file.openRead());
    await response.close();
  }
}
