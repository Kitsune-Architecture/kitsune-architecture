/// The images of the content while writing (`jaspr serve`). The built site
/// gets them from `tool/after_build.dart`, which copies them next to the
/// pages; the server that shows the site while writing has no such copy, and
/// without this it answers 404 to every image of the content (the covers,
/// the diagrams).
///
/// It reads nothing itself: it asks the logic of the site, which reads the
/// content through `core/`, every time, so an image that changes is seen on
/// the next request (the Jaspr tutorial, *The content*).
library;

import 'package:jaspr/server.dart';

import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// What each extension of the content is served as. Any other file is left
/// to the next handler.
const _types = {
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'gif': 'image/gif',
  'webp': 'image/webp',
  'svg': 'image/svg+xml',
  'json': 'application/json',
};

/// The server in front of [inner]: a request for `<base><lang>/<path>` that is
/// a file of the content of [site] gets that file; any other goes on to
/// [inner].
Handler assetsApp(SiteLogicShared site, Handler inner) => (request) async {
  final path = request.requestedUri.path;
  final dot = path.lastIndexOf('.');
  final type = dot < 0 ? null : _types[path.substring(dot + 1).toLowerCase()];
  if (type == null || !path.startsWith(site.base)) return inner(request);
  final bytes = (await site.assets())[path.substring(site.base.length)];
  if (bytes == null) return inner(request);
  return Response.ok(bytes, headers: {'content-type': type});
};
