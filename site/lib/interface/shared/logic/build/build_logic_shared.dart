import 'dart:convert';

import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/shared/injections/injections_shared.dart';

/// What the generation writes into the build besides the pages, through
/// its consumer. Every failure stops the build, said by its type (R30): a
/// site published with half of its files would say something false.
final class BuildLogicShared {
  BuildLogicShared() : _consumer = buildInjectionShared();

  final BuildConsumerRule _consumer;

  /// Stops when there is no build to add to.
  Future<void> check() async => (await _consumer.check()).resolve(
    onSuccess: (_, _) {},
    onFailure: (failure) => throw StateError(switch (failure) {
      NotFoundFailuresResponseRule() =>
        'The build is not there: run `jaspr build` first.',
      _ => 'The build could not be read: ${_why(failure)}',
    }),
  );

  /// Writes [text] at [path], in UTF-8.
  Future<void> write(String path, String text) =>
      writeBytes(path, utf8.encode(text));

  Future<void> writeBytes(String path, List<int> bytes) async =>
      _done(await _consumer.write(path, bytes), path);

  /// Writes at [path] a zip with [files], by their path inside it.
  Future<void> pack(String path, Map<String, List<int>> files) async =>
      _done(await _consumer.pack(path, files), path);

  /// Removes the file or folder at [path], if it is there.
  Future<void> remove(String path) async =>
      _doneOrAbsent(await _consumer.remove(path), path);

  /// Copies [from] to [to], if [from] is there.
  Future<void> copy(String from, String to) async =>
      _doneOrAbsent(await _consumer.copy(from, to), from);

  static void _done(ResponseRule<Unit> response, String path) =>
      response.resolve(
        onSuccess: (_, _) {},
        onFailure: (failure) =>
            throw StateError('$path could not be written: ${_why(failure)}'),
      );

  static void _doneOrAbsent(ResponseRule<Unit> response, String path) =>
      response.resolve(
        onSuccess: (_, _) {},
        onFailure: (failure) => switch (failure) {
          NotFoundFailuresResponseRule() => null,
          _ => throw StateError('$path could not be changed: ${_why(failure)}'),
        },
      );

  static String _why(FailuresResponseRule failure) => switch (failure) {
    InfrastructureFailuresResponseRule() => 'the disk failed',
    NotFoundFailuresResponseRule() => 'it was not found',
    ValidationFailuresResponseRule() => 'it is not valid',
    ConflictFailuresResponseRule() => 'it contradicts what is there',
    UnauthorizedFailuresResponseRule() => 'it could not be opened',
  };
}
