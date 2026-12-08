/// Run after `jaspr build`, from `site/`:
///
///     dart run tool/after_build.dart
///
/// It adds to `build/jaspr` what is not a page (see `lib/src/outputs.dart`).
/// `KITSUNE_SITE_BASE` is the path the site is served under (`/` by
/// default) and `KITSUNE_SITE_URL` its full address, for the files that are
/// read away from the site.
library;

import 'dart:io';

import 'package:kitsune_site/src/outputs.dart';
import 'package:kitsune_site/src/site.dart';
import 'package:path/path.dart' as p;

Future<void> main() async {
  final out = p.join('build', 'jaspr');
  if (!Directory(out).existsSync()) {
    stderr.writeln('build/jaspr does not exist: run `jaspr build` first.');
    exit(1);
  }
  var siteUrl = Platform.environment['KITSUNE_SITE_URL'];
  if (siteUrl != null && siteUrl.isNotEmpty && !siteUrl.endsWith('/')) {
    siteUrl = '$siteUrl/';
  }
  final site = Site.load();
  await Outputs(
    site,
    out,
    siteUrl: siteUrl == null || siteUrl.isEmpty ? null : siteUrl,
  ).writeAll();
  stdout.writeln('Wrote the files that are not pages into $out.');
}
