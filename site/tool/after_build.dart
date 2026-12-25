/// Run after `jaspr build`, from `site/`:
///
///     dart run -DKITSUNE_SITE_BASE=… -DKITSUNE_SITE_URL=… tool/after_build.dart
///
/// It adds to `build/jaspr` what is not a page (see
/// `lib/interface/shared/outputs/build/build_output_shared.dart`). It only
/// starts: the documentation is read and the files are written through
/// `core/`, by the logics of the site and of the build.
/// `KITSUNE_SITE_BASE` is the path the site is served under (`/` by
/// default) and `KITSUNE_SITE_URL` its full address, for the files that are
/// read away from the site.
library;

import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/interface.dart';

Future<void> main() async {
  final site = await SiteLogicShared.load();
  final outputs = await BuildOutputShared.load(
    site,
    siteUrl: SiteEnvironmentConfig.url,
  );
  await outputs.writeAll(BuildLogicShared());
  print(
    'Wrote the files that are not pages into '
    '${SiteConstantConfig.buildFolder}.',
  );
}
