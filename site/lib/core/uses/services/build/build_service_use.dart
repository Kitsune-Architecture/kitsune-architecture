import 'package:kitsune_site/core/infra/infra_core.dart';
import 'package:kitsune_site/core/rules/rules_core.dart';

/// Writes into the folder the site is built into. Only simple values reach
/// `infra/` (R32). It is the error boundary (§5.3).
class BuildServiceUse implements BuildServiceRule {
  final BuildFilesInfra _files = BuildFilesInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<Unit>> check() =>
      _boundary(() => _files.exists() ? _done : _notFound);

  @override
  Future<ResponseRule<Unit>> write(String path, List<int> bytes) =>
      _boundary(() {
        _files.write(path, bytes);
        return _done;
      });

  @override
  Future<ResponseRule<Unit>> pack(String path, Map<String, List<int>> files) =>
      _boundary(() {
        _files.pack(path, files);
        return _done;
      });

  @override
  Future<ResponseRule<Unit>> remove(String path) =>
      _boundary(() => _files.remove(path) ? _done : _notFound);

  @override
  Future<ResponseRule<Unit>> copy(String from, String to) =>
      _boundary(() => _files.copy(from, to) ? _done : _notFound);

  static const ResponseRule<Unit> _done = SuccessResponseRule(data: unit);
  static const ResponseRule<Unit> _notFound = FailureResponseRule(
    failure: NotFoundFailuresResponseRule(),
  );

  Future<ResponseRule<Unit>> _boundary(
    ResponseRule<Unit> Function() run,
  ) async {
    try {
      return run();
    } on Object catch (error, stack) {
      _log.error('build', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
