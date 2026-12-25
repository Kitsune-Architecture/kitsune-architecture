import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/core/infra/infra_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The service of the build, over a folder of its own.
void main() {
  late Directory root;

  // The resource is replaced in infra/ (§8.3): the root, a test folder.
  setUp(() {
    root = Directory.systemTemp.createTempSync('site_build_test_');
    BuildFilesInfra.instance.root = root.path;
  });
  tearDown(() {
    BuildFilesInfra.instance.root = SiteConstantConfig.buildFolder;
    root.deleteSync(recursive: true);
  });

  test('packs the files it is given, by their path inside the zip', () async {
    final response = await BuildServiceUse().pack('downloads/a.zip', {
      'folder/page.md': utf8.encode('# Página'),
      'LICENSE': utf8.encode('MIT'),
    });
    expect(response.isSuccess, isTrue);
    final zip = ZipDecoder().decodeBytes(
      File(p.join(root.path, 'downloads', 'a.zip')).readAsBytesSync(),
    );
    expect(
      {for (final f in zip.files) f.name: utf8.decode(f.content)},
      {'folder/page.md': '# Página', 'LICENSE': 'MIT'},
    );
  });

  test('what is not there is not found', () async {
    final response = await BuildServiceUse().remove('nothing');
    expect(
      (response as FailureResponseRule).failure,
      isA<NotFoundFailuresResponseRule>(),
    );
  });
}
