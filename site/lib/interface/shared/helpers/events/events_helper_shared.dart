import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// Whether [event] happened inside an element that matches [selector]: to
/// close a menu when the reader clicks out of it. Only in the browser.
bool isInsideEvent(web.Event event, String selector) {
  final target = event.target;
  return target != null &&
      target.isA<web.Element>() &&
      (target as web.Element).closest(selector) != null;
}
