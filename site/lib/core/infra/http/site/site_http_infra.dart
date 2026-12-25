import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// The files the site serves, asked for over the network.
///
/// It is of the browser: it uses `fetch`. While generating there is no
/// browser to ask with, and nothing calls it.
final class SiteHttpInfra {
  SiteHttpInfra._();

  /// The only instance.
  static final SiteHttpInfra instance = SiteHttpInfra._();

  /// The text of the file at [url]. Throws when the answer is not a 2xx:
  /// the service use turns it into a failure (R29).
  Future<String> text(String url) async {
    final response = await web.window.fetch(url.toJS).toDart;
    if (!response.ok) {
      throw StateError('$url answered ${response.status}');
    }
    return (await response.text().toDart).toDart;
  }
}
