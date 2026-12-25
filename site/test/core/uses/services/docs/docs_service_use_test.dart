// The service against the real docs of this repository. Run from `site/`:
// `dart test`.
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:test/test.dart';

void main() {
  test('cancelling the watch stops it at once (R36)', () async {
    final service = DocsServiceUse(root: SiteEnvironmentConfig.root);
    final subscription = service.watch().listen((_) {});
    // Let the watchers start, with no change on the disk.
    await Future<void>.delayed(const Duration(milliseconds: 200));

    // An `async*` waiting inside an `await for` would not end here until the
    // next change on the disk.
    await subscription.cancel().timeout(const Duration(seconds: 5));
  });
}
