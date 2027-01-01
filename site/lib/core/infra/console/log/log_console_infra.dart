/// The record of failures: what the error boundary of a service use catches
/// is written here and does not travel in the failure (§5.3, §7.6).
///
/// Domain `log` of the `console/` structure. It writes with `print`, which
/// ends in the console in both environments: the terminal while
/// generating, the console of the browser in the browser.
final class LogConsoleInfra {
  LogConsoleInfra._();

  /// The only instance.
  static final LogConsoleInfra instance = LogConsoleInfra._();

  /// Records an error caught at the error boundary of [domain].
  void error(String domain, Object error, StackTrace stack) =>
      print('[kitsune_site.$domain] $error\n$stack');
}
