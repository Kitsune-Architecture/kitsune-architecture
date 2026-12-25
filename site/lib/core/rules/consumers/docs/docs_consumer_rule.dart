import 'package:kitsune_site/core/rules/data/data_rules.dart';
import 'package:kitsune_site/core/rules/responses/responses_rules.dart';
import 'package:kitsune_site/core/rules/services/services_rules.dart';

/// How `interface/` reaches the documentation (R13).
class DocsConsumerRule {
  const DocsConsumerRule({required DocsServiceRule service})
    // The service stays private: interface/ only sees what the consumer
    // exposes.
    // ignore: prefer_initializing_formals
    : _service = service;

  final DocsServiceRule _service;

  /// The documentation as it is now (one-off).
  Future<ResponseRule<DocsDataRule>> read() => _service.read();

  /// The documentation every time it changes (continuous). Whoever listens
  /// cancels it (R36).
  Stream<ResponseRule<DocsDataRule>> watch() => _service.watch();

  /// The images and the other files that are not pages.
  Future<ResponseRule<List<AssetDocsDataRule>>> assets() => _service.assets();

  /// What the site publishes as it is.
  Future<ResponseRule<List<FileDocsDataRule>>> published() =>
      _service.published();

  /// The license of the documentation.
  Future<ResponseRule<List<int>>> license() => _service.license();
}
