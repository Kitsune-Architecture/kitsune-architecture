import 'dart:io';

import 'package:kitsune_generator/flutter/flutter_gen.dart';
import 'package:kitsune_generator/shared/file_gen.dart';
import 'package:kitsune_generator/universal/universal_gen.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Ensures the generator produces the expected folder structure.
/// Asegura que el generador produzca la estructura de carpetas esperada.
void main() {
  // ---------------------------------------------------------------------------
  // FileGenerator
  // ---------------------------------------------------------------------------

  group('FileGenerator', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kitsune_file_gen_');
    });

    tearDown(() => tempDir.delete(recursive: true));

    test('force: false throws FileSystemException on existing file', () async {
      const gen = FileGenerator(force: false, dryRun: false);
      final path = p.join(tempDir.path, 'existing.dart');
      await gen.writeFile(absolutePath: path, content: 'v1');

      expect(
        () => gen.writeFile(absolutePath: path, content: 'v2'),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('force: true overwrites an existing file', () async {
      const gen = FileGenerator(force: true, dryRun: false);
      final path = p.join(tempDir.path, 'overwrite.dart');
      await gen.writeFile(absolutePath: path, content: 'v1\n');
      await gen.writeFile(absolutePath: path, content: 'v2\n');

      expect(File(path).readAsStringSync(), contains('v2'));
    });

    test('dry-run: true does not create any file', () async {
      const gen = FileGenerator(force: false, dryRun: true);
      final path = p.join(tempDir.path, 'ghost.dart');
      await gen.writeFile(absolutePath: path, content: 'content\n');

      expect(File(path).existsSync(), isFalse);
    });
  });

  // ---------------------------------------------------------------------------
  // FlutterGen
  // ---------------------------------------------------------------------------

  group('FlutterGen', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kitsune_flutter_');
    });

    tearDown(() => tempDir.delete(recursive: true));

    test('generates all expected scaffold files', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();

      const expectedPaths = <String>[
        // configs
        'lib/configs/configs.dart',
        // core
        'lib/core/core.dart',
        'lib/core/rules/rules_core.dart',
        'lib/core/rules/response/response_rule.dart',
        'lib/core/rules/data/data_rules.dart',
        'lib/core/rules/services/services_rules.dart',
        'lib/core/rules/consumers/consumers_rules.dart',
        'lib/core/uses/uses_core.dart',
        'lib/core/uses/services/services_uses.dart',
        'lib/core/uses/origins/origins_uses.dart',
        'lib/core/uses/adapters/adapters_uses.dart',
        'lib/core/infra/infra_core.dart',
        // interface
        'lib/interface/interface.dart',
        'lib/interface/app/app.dart',
        'lib/interface/app/router/router_app.dart',
        'lib/interface/app/router/pages/pages_router.dart',
        'lib/interface/shared/shared_interface.dart',
        'lib/interface/shared/injections/injections_shared.dart',
        'lib/interface/shared/components/components_shared.dart',
        'lib/interface/shared/extensions/extensions_shared.dart',
        'lib/interface/shared/logic/logic_shared.dart',
        'lib/interface/pages/pages.dart',
        'lib/interface/layouts/layouts.dart',
        // entrypoints
        'lib/main.dart',
        'test/widget_test.dart',
      ];

      for (final relative in expectedPaths) {
        expect(
          File(p.join(tempDir.path, relative)).existsSync(),
          isTrue,
          reason: '$relative should exist',
        );
      }
    });

    test('dry-run: true writes no files to disk', () async {
      await FlutterGen(
        dryRun: true,
        basePath: tempDir.path,
      ).generate();

      final dartFiles = tempDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

      expect(dartFiles, isEmpty);
    });

    test('force: false throws on second generation over same directory',
        () async {
      await FlutterGen(basePath: tempDir.path).generate();

      expect(
        () => FlutterGen(basePath: tempDir.path).generate(),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('core.dart does NOT export infra/ (DIP boundary)', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(p.join(tempDir.path, 'lib/core/core.dart')).readAsStringSync();
      expect(content, isNot(contains("export 'infra")));
      expect(content, contains("export 'rules/rules_core.dart'"));
      expect(content, contains("export 'uses/uses_core.dart'"));
    });

    test('interface.dart exports all four sub-trees', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(tempDir.path, 'lib/interface/interface.dart'),
          ).readAsStringSync();
      expect(content, contains("export 'app/app.dart'"));
      expect(content, contains("export 'layouts/layouts.dart'"));
      expect(content, contains("export 'pages/pages.dart'"));
      expect(content, contains("export 'shared/shared_interface.dart'"));
    });

    test('shared_interface.dart exports all four sub-barrels', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(
              tempDir.path,
              'lib/interface/shared/shared_interface.dart',
            ),
          ).readAsStringSync();
      expect(content, contains("export 'components/components_shared.dart'"));
      expect(content, contains("export 'extensions/extensions_shared.dart'"));
      expect(content, contains("export 'injections/injections_shared.dart'"));
      expect(content, contains("export 'logic/logic_shared.dart'"));
    });

    test('rules_core.dart exports all four rules structures', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(tempDir.path, 'lib/core/rules/rules_core.dart'),
          ).readAsStringSync();
      expect(content, contains("export 'response/response_rule.dart'"));
      expect(content, contains("export 'data/data_rules.dart'"));
      expect(content, contains("export 'services/services_rules.dart'"));
      expect(content, contains("export 'consumers/consumers_rules.dart'"));
    });

    test('uses_core.dart exports all three uses structures', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(tempDir.path, 'lib/core/uses/uses_core.dart'),
          ).readAsStringSync();
      expect(content, contains("export 'services/services_uses.dart'"));
      expect(content, contains("export 'origins/origins_uses.dart'"));
      expect(content, contains("export 'adapters/adapters_uses.dart'"));
    });

    test('app.dart is a composite barrel exporting router/', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(tempDir.path, 'lib/interface/app/app.dart'),
          ).readAsStringSync();
      expect(content, contains("export 'router/router_app.dart'"));
      expect(content, contains('class App extends StatelessWidget'));
    });

    test('router_app.dart exports pages/ and has no external dependencies',
        () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(
              tempDir.path,
              'lib/interface/app/router/router_app.dart',
            ),
          ).readAsStringSync();
      expect(content, contains("export 'pages/pages_router.dart'"));
      expect(content, isNot(contains('import ')));
    });

    test('main.dart imports flutter and calls runApp', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(p.join(tempDir.path, 'lib/main.dart')).readAsStringSync();
      expect(content, contains("import 'package:flutter/material.dart'"));
      expect(content, contains('runApp(const App())'));
    });

    test('widget_test.dart imports flutter_test and uses testWidgets',
        () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(p.join(tempDir.path, 'test/widget_test.dart')).readAsStringSync();
      expect(
        content,
        contains("import 'package:flutter_test/flutter_test.dart'"),
      );
      expect(content, contains('testWidgets'));
    });

    test('no barrel contains library; directive', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final dartFiles = Directory(p.join(tempDir.path, 'lib'))
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        expect(
          content,
          isNot(contains('library;')),
          reason: '${file.path} should not contain library;',
        );
      }
    });

    test('configs.dart does not generate constants_config.dart', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      expect(
        File(
          p.join(tempDir.path, 'lib/configs/constants/constants_config.dart'),
        ).existsSync(),
        isFalse,
      );
    });

    test('infra_core.dart is empty — no database/ subfolder', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      expect(
        Directory(
          p.join(tempDir.path, 'lib/core/infra/database'),
        ).existsSync(),
        isFalse,
      );
    });

    test('response_rule.dart contains all algebraic types', () async {
      await FlutterGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(tempDir.path, 'lib/core/rules/response/response_rule.dart'),
          ).readAsStringSync();
      expect(content, contains('abstract class ResponseRule'));
      expect(content, contains('final class SuccessResponseRule'));
      expect(content, contains('final class FailureResponseRule'));
      expect(content, contains('final class Unit'));
    });

    test('custom logger receives generation messages', () async {
      final messages = <String>[];
      await FlutterGen(
        force: true,
        basePath: tempDir.path,
        logger: messages.add,
      ).generate();

      expect(
        messages.any((m) => m.contains('Generating Kitsune Architecture')),
        isTrue,
      );
      expect(
        messages.any((m) => m.contains('Scaffolding configs layer')),
        isTrue,
      );
      expect(
        messages.any((m) => m.contains('Scaffolding core layer')),
        isTrue,
      );
    });
  });

  // ---------------------------------------------------------------------------
  // UniversalGen
  // ---------------------------------------------------------------------------

  group('UniversalGen', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kitsune_universal_');
    });

    tearDown(() => tempDir.delete(recursive: true));

    test('generates configs, core, empty interface barrel, and agnostic main',
        () async {
      await UniversalGen(force: true, basePath: tempDir.path).generate();

      expect(
        File(p.join(tempDir.path, 'lib/configs/configs.dart')).existsSync(),
        isTrue,
      );
      expect(
        File(p.join(tempDir.path, 'lib/core/core.dart')).existsSync(),
        isTrue,
      );
      expect(
        File(
          p.join(tempDir.path, 'lib/interface/interface.dart'),
        ).existsSync(),
        isTrue,
      );
      expect(
        File(p.join(tempDir.path, 'lib/main.dart')).existsSync(),
        isTrue,
      );
      expect(
        File(
          p.join(
            tempDir.path,
            'test/kitsune_architecture_smoke_test.dart',
          ),
        ).existsSync(),
        isTrue,
      );
    });

    test('dry-run: true writes no files to disk', () async {
      await UniversalGen(
        dryRun: true,
        basePath: tempDir.path,
      ).generate();

      final dartFiles = tempDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

      expect(dartFiles, isEmpty);
    });

    test('interface.dart is an empty barrel — no exports', () async {
      await UniversalGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(tempDir.path, 'lib/interface/interface.dart'),
          ).readAsStringSync();
      expect(content, isNot(contains('export ')));
    });

    test('smoke_test.dart imports package:test and asserts true', () async {
      await UniversalGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(
            p.join(
              tempDir.path,
              'test/kitsune_architecture_smoke_test.dart',
            ),
          ).readAsStringSync();
      expect(content, contains("import 'package:test/test.dart'"));
      expect(content, contains('expect(true, isTrue)'));
    });

    test('main.dart contains void main() with no Flutter dependency', () async {
      await UniversalGen(force: true, basePath: tempDir.path).generate();
      final content =
          File(p.join(tempDir.path, 'lib/main.dart')).readAsStringSync();
      expect(content, isNot(contains('package:flutter')));
      expect(content, contains('void main()'));
    });

    test('does NOT generate Flutter-specific interface files', () async {
      await UniversalGen(force: true, basePath: tempDir.path).generate();

      expect(
        File(
          p.join(tempDir.path, 'lib/interface/app/app.dart'),
        ).existsSync(),
        isFalse,
      );
      expect(
        File(
          p.join(tempDir.path, 'lib/interface/shared/shared_interface.dart'),
        ).existsSync(),
        isFalse,
      );
    });
  });
}
