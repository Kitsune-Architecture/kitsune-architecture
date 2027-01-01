import 'dart:convert';

import 'package:universal_web/web.dart' as web;

/// The values the browser keeps for the site between visits
/// (`localStorage`).
///
/// It is of the browser. While generating there is nothing kept, and only
/// [expression] is called, which reads nothing.
final class LocalStorageInfra {
  LocalStorageInfra._();

  /// The only instance.
  static final LocalStorageInfra instance = LocalStorageInfra._();

  /// What is kept under [key], or `null`. Throws when the browser keeps
  /// nothing for the site, because its reader does not allow it.
  String? read(String key) => web.window.localStorage.getItem(key);

  /// Keeps [value] under [key]. Throws like [read], and when it is full.
  void write(String key, String value) =>
      web.window.localStorage.setItem(key, value);

  /// How a page asks for what is kept under [key] before the code of the
  /// site has loaded: the same as [read], in JavaScript.
  String expression(String key) => 'localStorage.getItem(${jsonEncode(key)})';
}
