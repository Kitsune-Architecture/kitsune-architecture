/// Barrel of the `failures/` domain: the sealed taxonomy of the Base, with
/// its five types composed by `part`, so that `interface/` resolves them
/// exhaustively (R30).
library;

part 'container/not_found_failures_response_rule.dart';
part 'container/validation_failures_response_rule.dart';
part 'container/conflict_failures_response_rule.dart';
part 'container/unauthorized_failures_response_rule.dart';
part 'container/infrastructure_failures_response_rule.dart';
part 'container/key_failures_response_rule.dart';

/// The base of the taxonomy. **A failure carries no sentence for people**
/// (§5.3): `core/` says why, and `interface/` decides how to say it.
sealed class FailuresResponseRule {
  const FailuresResponseRule({this.key});

  /// Why it failed, in the terms of its domain, if it says more than its
  /// type.
  final KeyFailuresResponseRule? key;
}
