import 'package:kitsune_site/core/rules/data/data_rules.dart';
import 'package:kitsune_site/core/rules/responses/responses_rules.dart';

/// What can be asked of the documentation.
abstract class DocsServiceRule {
  /// The versions, the implementations and the pages with their text, as
  /// they are now (one-off).
  Future<ResponseRule<DocsDataRule>> read();

  /// The documentation again, every time it changes (continuous, §5.6).
  Stream<ResponseRule<DocsDataRule>> watch();

  /// The files of the documentation that are not pages: the images.
  Future<ResponseRule<List<AssetDocsDataRule>>> assets();

  /// What the site publishes as it is: `versions.yaml` and the skills.
  Future<ResponseRule<List<FileDocsDataRule>>> published();

  /// The license the documentation is published under.
  Future<ResponseRule<List<int>>> license();
}
