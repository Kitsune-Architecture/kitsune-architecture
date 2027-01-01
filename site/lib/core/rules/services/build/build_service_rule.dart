import 'package:kitsune_site/core/rules/responses/responses_rules.dart';

/// What can be done with the folder the site is built into. Paths are inside
/// it, with `/`.
abstract class BuildServiceRule {
  /// Whether the build is there to add to: a `NotFound` failure when it is
  /// not.
  Future<ResponseRule<Unit>> check();

  /// Writes [bytes] at [path].
  Future<ResponseRule<Unit>> write(String path, List<int> bytes);

  /// Writes at [path] a zip with [files], by their path inside it.
  Future<ResponseRule<Unit>> pack(String path, Map<String, List<int>> files);

  /// Removes the file or folder at [path]: a `NotFound` failure when it is
  /// not there.
  Future<ResponseRule<Unit>> remove(String path);

  /// Copies the file at [from] to [to]: a `NotFound` failure when [from] is
  /// not there.
  Future<ResponseRule<Unit>> copy(String from, String to);
}
