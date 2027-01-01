/// Barrel of the `core/` layer: the documentation, the build and the search
/// index, each one through its consumer. `infra/` is not exported: only
/// `uses/` reaches it. It gathers the two environments, and compiles
/// in both: what reads the disk imports it with `@Import` (the Jaspr tutorial,
///  *The two environments*).
library;

export 'rules/rules_core.dart';
export 'uses/uses_core.dart';
