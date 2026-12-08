// Each check has to prove it can fail: a clean fixture passes every check,
// and each test breaks one thing and expects exactly that check to see it.
import 'dart:io';

import 'package:docs_check/docs_check.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

late Directory tmp;

void write(String path, String content) {
  final f = File(p.join(tmp.path, path));
  f.parent.createSync(recursive: true);
  f.writeAsStringSync(content);
}

String read(String path) => File(p.join(tmp.path, path)).readAsStringSync();

/// Writes the Spanish source and its English translation with a correct hash.
void writePair(String path, String es, String en) {
  write('docs/es/$path', es);
  final hash = hashText(es);
  write('docs/en/$path', en.replaceFirst('---\n', '---\nsource_hash: $hash\n'));
}

List<Violation> run(String check) => runChecks(DocsRepo(tmp.path), [check]);

const esRules = '''---
title: Reglas
---
# Reglas

<a id="r1"></a>
### R1 · La jerarquía es fija

Texto. Ver [R2](#r2) y [el inicio](../intro.md#el-problema).

<a id="r2"></a>
### R2 · Barril siempre

Cumple R1.

```dart
final a = 1;
```
''';

const enRules = '''---
title: Rules
---
# Rules

<a id="r1"></a>
### R1 · The hierarchy is fixed

Text. See [R2](#r2) and [the start](../intro.md#the-problem).

<a id="r2"></a>
### R2 · Always a barrel

Complies with R1.

```dart
final a = 1;
```
''';

void buildCleanFixture() {
  write(
    'tool/docs_check/private.yaml',
    File(p.join(Directory.current.path, 'private.yaml')).readAsStringSync(),
  );
  write('versions.yaml', '''
current: "2.0"
specs:
  - version: "2.0"
    path: spec
    frozen: false
''');
  write(
    'README.md',
    '# Kitsune\n\nCurrent: **Spec 2.0**. ![logo](assets/logo.svg)\n',
  );
  write('README.es.md', '# Kitsune\n\nActual: **Spec 2.0**.\n');
  write('assets/logo.svg', '<svg xmlns="http://www.w3.org/2000/svg"/>');
  writePair('spec/rules.md', esRules, enRules);
  writePair(
    'intro.md',
    '---\ntitle: Inicio\n---\n# Inicio\n\n## El problema\n\nTexto.\n',
    '---\ntitle: Start\n---\n# Start\n\n## The problem\n\nText.\n',
  );
  write(
    'docs/es/spec/diagrams/flow.svg',
    '<svg xmlns="http://www.w3.org/2000/svg"/>',
  );
  write(
    'docs/en/spec/diagrams/flow.svg',
    '<svg xmlns="http://www.w3.org/2000/svg"/>',
  );
}

void main() {
  setUp(() {
    tmp = Directory.systemTemp.createTempSync('docs_check_');
    buildCleanFixture();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('the clean fixture passes every check', () {
    expect(runChecks(DocsRepo(tmp.path)), isEmpty);
  });

  group('structure', () {
    test('a file only in one language', () {
      write('docs/es/solo.md', '---\ntitle: Solo\n---\n# Solo\n');
      expect(run('structure'), [
        isA<Violation>().having((v) => v.file, 'file', 'docs/en/solo.md'),
      ]);
    });
    test('a diagram only in one language', () {
      File(p.join(tmp.path, 'docs/en/spec/diagrams/flow.svg')).deleteSync();
      expect(run('structure'), hasLength(1));
    });
    test('no title', () {
      write(
        'docs/es/intro.md',
        '---\nfoo: 1\n---\n# Inicio\n\n## El problema\n',
      );
      expect(
        run('structure').map((v) => v.message),
        contains(contains('title')),
      );
    });
    test('a translation without source_hash', () {
      write(
        'docs/en/intro.md',
        '---\ntitle: Start\n---\n# Start\n\n## The problem\n',
      );
      expect(
        run('structure').map((v) => v.message),
        contains(contains('source_hash')),
      );
    });
    test('a language folder that is not expected', () {
      write('docs/fr/intro.md', '---\ntitle: x\n---\n');
      expect(
        run('structure').map((v) => v.message),
        contains(contains('exactly')),
      );
    });
  });

  group('translations', () {
    test('the source changed after translating', () {
      write(
        'docs/es/intro.md',
        '${read('docs/es/intro.md')}\nUn párrafo nuevo.\n',
      );
      expect(run('translations').single.message, contains('out of date'));
    });
    test('a Windows line ending is not a change', () {
      write(
        'docs/es/intro.md',
        read('docs/es/intro.md').replaceAll('\n', '\r\n'),
      );
      expect(run('translations'), isEmpty);
    });
    test('a heading missing in the translation', () {
      final en = read('docs/en/spec/rules.md')
          .replaceFirst('### R2 · Always a barrel\n', 'R2 · Always a barrel\n');
      write('docs/en/spec/rules.md', en);
      expect(
        run('translations').map((v) => v.message),
        contains(contains('headings')),
      );
    });
    test('a code block missing in the translation', () {
      write(
        'docs/en/spec/rules.md',
        read('docs/en/spec/rules.md')
            .replaceAll('```dart\nfinal a = 1;\n```\n', ''),
      );
      expect(
        run('translations').map((v) => v.message),
        contains(contains('code blocks')),
      );
    });
  });

  group('links', () {
    test('a link to a file that does not exist', () {
      write(
        'docs/es/intro.md',
        read('docs/es/intro.md').replaceFirst('Texto.', '[x](nada.md)'),
      );
      expect(run('links').single.message, contains('does not exist'));
    });
    test('an anchor that does not exist', () {
      write(
        'docs/es/spec/rules.md',
        read('docs/es/spec/rules.md').replaceFirst('#el-problema', '#otro'),
      );
      expect(run('links').single.message, contains('anchor'));
    });
    test('an image that does not exist', () {
      write(
        'README.md',
        read('README.md').replaceFirst('logo.svg', 'logo.png'),
      );
      expect(run('links').single.message, contains('image'));
    });
    test('a link inside inline code or a code block is not a link', () {
      write(
        'docs/es/intro.md',
        '${read('docs/es/intro.md')}\n`[x](nada.md)`\n\n```\n[y](nada.md)\n```\n',
      );
      expect(run('links'), isEmpty);
    });
    test('a link to a repeated heading uses its suffix', () {
      write(
        'docs/es/intro.md',
        '${read('docs/es/intro.md')}\n## El problema\n\n[a](#el-problema-1)\n',
      );
      expect(run('links'), isEmpty);
    });
  });

  group('rules', () {
    test('a rule defined twice', () {
      write(
        'docs/es/spec/rules.md',
        '${read('docs/es/spec/rules.md')}\n<a id="r2"></a>\n### R2 · Otra vez\n',
      );
      expect(run('rules').map((v) => v.message), contains(contains('twice')));
    });
    test('a citation of a rule that does not exist', () {
      write('docs/es/intro.md', '${read('docs/es/intro.md')}\nSegún R9.\n');
      expect(run('rules').single.message, contains('R9'));
    });
    test('a gap in the numbering', () {
      write(
        'docs/es/spec/rules.md',
        read('docs/es/spec/rules.md')
            .replaceAll('r2', 'r3')
            .replaceAll('R2', 'R3'),
      );
      expect(run('rules').map((v) => v.message), contains(contains('missing')));
    });
    test('an id whose heading is another rule', () {
      write(
        'docs/es/spec/rules.md',
        read('docs/es/spec/rules.md').replaceFirst('### R2 ·', '### R7 ·'),
      );
      expect(
        run('rules').map((v) => v.message),
        contains(contains('followed by its heading')),
      );
    });
    test('a translation with other rules', () {
      write(
        'docs/en/spec/rules.md',
        '${read('docs/en/spec/rules.md')}\n<a id="r3"></a>\n### R3 · Extra\n',
      );
      expect(
        run('rules').map((v) => v.message),
        contains(contains('differ from the source')),
      );
    });
    test('a document that declares a spec that does not exist', () {
      write(
        'docs/es/intro.md',
        read('docs/es/intro.md')
            .replaceFirst('title: Inicio', 'title: Inicio\nspec: "9.9"'),
      );
      expect(run('rules').single.message, contains('9.9'));
    });
  });

  group('frozen', () {
    void freeze() {
      write(
        'versions.yaml',
        read('versions.yaml').replaceFirst('frozen: false', 'frozen: true'),
      );
      for (final l in DocsRepo.languages) {
        final dir = p.join(tmp.path, 'docs', l, 'spec');
        File(p.join(dir, manifestName))
            .writeAsStringSync(buildManifest(DocsRepo(tmp.path), dir));
      }
    }

    test('a frozen version untouched passes', () {
      freeze();
      expect(run('frozen'), isEmpty);
    });
    test('a frozen version without manifest', () {
      write(
        'versions.yaml',
        read('versions.yaml').replaceFirst('frozen: false', 'frozen: true'),
      );
      expect(run('frozen'), hasLength(2));
    });
    test('a frozen file that changed', () {
      freeze();
      write('docs/es/spec/rules.md', '${read('docs/es/spec/rules.md')}x');
      expect(run('frozen').single.message, contains('changed'));
    });
    test('a file added to a frozen version', () {
      freeze();
      write('docs/es/spec/new.md', 'x');
      expect(run('frozen').single.message, contains('added'));
    });
    test('a file removed from a frozen version', () {
      freeze();
      File(p.join(tmp.path, 'docs/en/spec/diagrams/flow.svg')).deleteSync();
      expect(run('frozen').single.message, contains('removed'));
    });
  });

  group('versions', () {
    test('no versions.yaml', () {
      File(p.join(tmp.path, 'versions.yaml')).deleteSync();
      expect(run('versions').single.message, 'missing');
    });
    test('current is not a listed version', () {
      write(
        'versions.yaml',
        read('versions.yaml').replaceFirst('current: "2.0"', 'current: "2.1"'),
      );
      expect(
        run('versions').map((v) => v.message),
        contains(contains('not one of')),
      );
    });
    test('a version whose folder does not exist', () {
      write(
        'versions.yaml',
        '${read('versions.yaml')}  - version: "1.0"\n    path: archive/1.0\n',
      );
      expect(run('versions'), hasLength(2));
    });
    test('a README that does not name the current version', () {
      write('README.es.md', '# Kitsune\n\nActual: **Spec 1.0**.\n');
      expect(run('versions').single.file, 'README.es.md');
    });
  });

  group('private', () {
    test('a private name in the docs', () {
      // Built from parts, so this test does not publish the word either.
      final word = String.fromCharCodes([65, 108, 112, 105, 110, 97]);
      write(
        'docs/es/intro.md',
        '${read('docs/es/intro.md')}\nComo en $word.\n',
      );
      expect(run('private').single.message, contains('private word'));
    });
    test('the name inside a longer identifier', () {
      final word = String.fromCharCodes([97, 108, 112, 105, 110, 97]);
      write('README.md', '${read('README.md')}\n`${word}_app/lib`\n');
      expect(run('private'), hasLength(1));
    });
    test('an internal draft version', () {
      write(
        'docs/en/intro.md',
        '${read('docs/en/intro.md')}\nSince 2.1-prueba.23.\n',
      );
      expect(run('private').single.message, contains('draft'));
    });
    test('a dated decision', () {
      write(
        'docs/es/intro.md',
        '${read('docs/es/intro.md')}\nLo decidió el equipo, aprobado el 2026-12-07.\n',
      );
      expect(run('private').single.message, contains('dated decision'));
    });
    test('a private name in the site', () {
      final word = String.fromCharCodes([97, 108, 112, 105, 110, 97]);
      write('site/lib/main.dart', '// $word\n');
      write('site/build/x.html', word);
      expect(run('private').single.file, 'site/lib/main.dart');
    });
  });
}
