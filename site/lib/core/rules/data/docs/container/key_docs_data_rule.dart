import 'package:kitsune_site/core/rules/responses/responses_rules.dart';

/// Why the documentation could not be read, when it says more than the type
/// of the failure.
enum KeyDocsDataRule implements KeyFailuresResponseRule {
  /// `versions.yaml` lists no version of the spec.
  noSpecs,

  /// `versions.yaml` names a current version it does not list.
  noCurrent,
}
