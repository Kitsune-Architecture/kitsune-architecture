import 'dart:async';

import 'package:kitsune_site/core/infra/infra_core.dart';
import 'package:kitsune_site/core/rules/rules_core.dart';
import 'package:kitsune_site/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_site/core/uses/origins/origins_uses.dart';

/// Reads the documentation from the repository the site is in. It is the
/// error boundary (§5.3): it catches what the disk throws, records it and
/// turns it into a typed failure; no exception goes past it (R29).
class DocsServiceUse implements DocsServiceRule {
  final FolderDocsFilesInfra _files = FolderDocsFilesInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<DocsDataRule>> read() => _boundary(() async {
    final source = _files.read();
    final origin = DocsOriginUse(
      languages: _files.languages,
      current: source.current,
      specs: source.specs,
      implementations: source.implementations,
      agents: source.agents,
      pages: source.pages,
    );
    final current = origin.current;
    if (origin.specs.isEmpty) {
      return const FailureResponseRule(
        failure: ValidationFailuresResponseRule(key: KeyDocsDataRule.noSpecs),
      );
    }
    if (current == null || !origin.specs.any((s) => s.version == current)) {
      return const FailureResponseRule(
        failure: ValidationFailuresResponseRule(key: KeyDocsDataRule.noCurrent),
      );
    }
    return SuccessResponseRule(
      data: DocsAdapterUse.toDataRule(
        origin,
        current: current,
        status: {
          for (final version in DocsPolicyRule.newestFirst(
            origin.specs.map((s) => s.version),
          ))
            version: DocsPolicyRule.statusOf(version, current),
        },
      ),
    );
  });

  /// Continuous (§5.6): each change on disk is the documentation read
  /// again, as a `ResponseRule`. An error also arrives as an emission, never
  /// as an exception: it is recorded, the failure is emitted and the stream
  /// ends.
  ///
  /// **It transforms the stream of `infra/`, and is not an `async*`**:
  /// cancelling an `async*` that waits inside an `await for` does not end
  /// until its next `yield`, and the disk watcher would stay open until the
  /// next change (R36). This way, cancelling reaches `infra/` at once.
  @override
  Stream<ResponseRule<DocsDataRule>> watch() => _files
      .watch()
      .asyncMap((_) => read())
      .transform(
        StreamTransformer<
          ResponseRule<DocsDataRule>,
          ResponseRule<DocsDataRule>
        >.fromHandlers(
          handleError: (error, stack, sink) {
            _log.error('docs', error, stack);
            sink
              ..add(
                const FailureResponseRule(
                  failure: InfrastructureFailuresResponseRule(),
                ),
              )
              ..close();
          },
        ),
      );

  @override
  Future<ResponseRule<List<AssetDocsDataRule>>> assets() => _boundary(() async {
    final origin = AssetsDocsOriginUse(
      files: {for (final lang in _files.languages) lang: _files.files(lang)},
    );
    return SuccessResponseRule(data: DocsAdapterUse.toAssets(origin));
  });

  @override
  Future<ResponseRule<List<FileDocsDataRule>>> published() =>
      _boundary(() async {
        final origin = PublishedDocsOriginUse(files: _files.published());
        return SuccessResponseRule(data: DocsAdapterUse.toPublished(origin));
      });

  @override
  Future<ResponseRule<List<int>>> license() => _boundary(() async {
    final bytes = _files.license();
    if (bytes == null) {
      return const FailureResponseRule(failure: NotFoundFailuresResponseRule());
    }
    return SuccessResponseRule(data: DocsAdapterUse.toValue(bytes));
  });

  Future<ResponseRule<T>> _boundary<T>(
    Future<ResponseRule<T>> Function() run,
  ) async {
    try {
      return await run();
    } on Object catch (error, stack) {
      _log.error('docs', error, stack);
      return FailureResponseRule(
        failure: const InfrastructureFailuresResponseRule(),
      );
    }
  }
}
