import 'package:kitsune_site/core/rules/responses/responses_rules.dart';
import 'package:kitsune_site/core/rules/services/services_rules.dart';

/// How `interface/` writes what the site serves besides its pages (R13).
class BuildConsumerRule {
  const BuildConsumerRule({required BuildServiceRule service})
    // ignore: prefer_initializing_formals
    : _service = service;

  final BuildServiceRule _service;

  Future<ResponseRule<Unit>> check() => _service.check();

  Future<ResponseRule<Unit>> write(String path, List<int> bytes) =>
      _service.write(path, bytes);

  Future<ResponseRule<Unit>> pack(String path, Map<String, List<int>> files) =>
      _service.pack(path, files);

  Future<ResponseRule<Unit>> remove(String path) => _service.remove(path);

  Future<ResponseRule<Unit>> copy(String from, String to) =>
      _service.copy(from, to);
}
