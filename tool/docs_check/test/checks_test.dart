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

/// The repository of the fixture, with its examples in `examples/`.
DocsRepo repo() =>
    DocsRepo(tmp.path, examplesDir: p.join(tmp.path, 'examples'));

List<Violation> run(String check) => runChecks(repo(), [check]);

/// Runs git in the clone of the example `demo`.
void git(List<String> args) {
  final r = Process.runSync('git', [
    '-C',
    p.join(tmp.path, 'examples', 'demo'),
    '-c',
    'user.name=test',
    '-c',
    'user.email=test@example.com',
    ...args,
  ]);
  if (r.exitCode != 0) throw StateError('git ${args.join(' ')}: ${r.stderr}');
}

const demoCode = """
class Demo {
  // #region greet
  String greet() {
    return 'hola';
  }
  // #endregion greet
}
""";

/// A page that includes the region `greet` of the example `demo`.
String includePage(String title, String code) =>
    '---\ntitle: $title\n---\n# $title\n\n'
    '<!-- include demo:lib/demo.dart#greet -->\n```dart\n$code\n```\n';

const greet = "String greet() {\n  return 'hola';\n}";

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
site: https://example.org/kitsune/
specs:
  - version: "2.0"
    path: spec
    frozen: false
''');
  write(
    'README.md',
    '# Kitsune\n\nCurrent: **Kitsune 2.0**, at https://example.org/kitsune/. ![logo](assets/logo.svg)\n',
  );
  write(
    'README.es.md',
    '# Kitsune\n\nActual: **Kitsune 2.0**, en https://example.org/kitsune/.\n',
  );
  write('assets/logo.svg', '<svg xmlns="http://www.w3.org/2000/svg"/>');
  writePair('spec/rules.md', esRules, enRules);
  writePair(
    'intro.md',
    '---\ntitle: Inicio\n---\n# Inicio\n\n## El problema\n\nTexto.\n',
    '---\ntitle: Start\n---\n# Start\n\n## The problem\n\nText.\n',
  );
  write('versions.yaml', """
examples:
  - name: demo
    repo: https://example.com/demo
    tag: v1.0.0
    implements: "2.0"
    screenshots: guide/images
${read('versions.yaml')}
""");
  write('examples/demo/pubspec.yaml', 'name: demo\nkitsune:\n  spec: "2.0"\n');
  write('examples/demo/lib/demo.dart', demoCode);
  write('examples/demo/screenshots/images/home.png', 'png');
  write('docs/es/guide/images/home.png', 'png');
  write('docs/en/guide/images/home.png', 'png');
  git(['init', '-q']);
  git(['add', '.']);
  git(['commit', '-q', '-m', 'demo']);
  git(['tag', 'v1.0.0']);
  writePair(
    'guide.md',
    includePage('Guía', greet),
    includePage('Guide', greet),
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
    expect(runChecks(repo()), isEmpty);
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
    test('an anchor with an accent, written or encoded', () {
      write(
        'docs/es/intro.md',
        '${read('docs/es/intro.md')}\n## La lógica\n\n'
            '[a](#la-lógica) · [b](#la-l%C3%B3gica) · [c](#la-logica)\n',
      );
      expect(run('links').single.message, contains('#la-logica'));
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
    group('a version in one language only', () {
      void addSpanishOnly() {
        write(
          'versions.yaml',
          '${read('versions.yaml')}  - version: "1.0"\n'
              '    path: archive/1.0\n    languages: [es]\n',
        );
        write('docs/es/archive/1.0/index.md', '---\ntitle: Uno\n---\n# Uno\n');
      }

      test('passes without its other language', () {
        addSpanishOnly();
        expect(runChecks(repo()), isEmpty);
      });
      test('a folder in a language it is not in', () {
        addSpanishOnly();
        write('docs/en/archive/1.0/index.md', '---\ntitle: One\n---\n# One\n');
        expect(run('versions').single.message, contains('1.0 is not in en'));
      });
      test('languages without the source', () {
        write(
          'versions.yaml',
          '${read('versions.yaml')}  - version: "1.0"\n'
              '    path: archive/1.0\n    languages: [en]\n',
        );
        expect(run('versions').single.message, contains('`languages` of 1.0'));
      });
    });
    test('a README that does not name the current version', () {
      write(
        'README.es.md',
        '# Kitsune\n\nActual: **Kitsune 1.0**, en https://example.org/kitsune/.\n',
      );
      expect(run('versions').single.file, 'README.es.md');
    });
    test('a README that only has the number somewhere else', () {
      // 2.0 appears, but not as the version of Kitsune: 2.0.1 and a path.
      write(
        'README.md',
        '# Kitsune\n\nTool 2.0.1, see archive/2.0/. https://example.org/kitsune/\n',
      );
      expect(
        run('versions').single.message,
        contains('does not name the current version'),
      );
    });
    group('an implementation and the agents', () {
      // Kitsune for `demo` 1.0, for spec 2.0, and the agents written for it.
      void addEditions({
        String pageVersion = '1.0',
        String skill = '1.0',
        String agent = '1.0',
        String agentPage = '1.0',
        String tutorialPage = '1.0',
      }) {
        write(
          'versions.yaml',
          '${read('versions.yaml')}implementations:\n'
              '  - name: demo\n    path: implementations/demo\n'
              '    version: "1.0"\n    spec: "2.0"\n'
              '    agent: agents/demo\n'
              '    tutorial: tutorials/demo\n'
              'agents:\n  path: agents\n  version: "1.0"\n  spec: "2.0"\n'
              '  implementations:\n    demo: "1.0"\n',
        );
        writePair(
          'implementations/demo/norm.md',
          '---\ntitle: Norma\nversion: "$pageVersion"\nspec: "2.0"\n---\n# Norma\n',
          '---\ntitle: Norm\nversion: "$pageVersion"\nspec: "2.0"\n---\n# Norm\n',
        );
        writePair(
          'agents/index.md',
          '---\ntitle: Agentes\nversion: "1.0"\nspec: "2.0"\n---\n# Agentes\n',
          '---\ntitle: Agents\nversion: "1.0"\nspec: "2.0"\n---\n# Agents\n',
        );
        write(
          'skills/kitsune-demo/SKILL.md',
          '---\nname: kitsune-demo\nmetadata:\n  version: "$skill"\n'
              '  spec: "2.0"\n  demo: "1.0"\n---\n# Demo\n',
        );
        writePair(
          'agents/demo/index.md',
          '---\ntitle: Agente\nversion: "$agentPage"\nspec: "2.0"\n---\n# Agente\n',
          '---\ntitle: Agent\nversion: "$agentPage"\nspec: "2.0"\n---\n# Agent\n',
        );
        writePair(
          'tutorials/demo/index.md',
          '---\ntitle: Tutorial\nversion: "$tutorialPage"\nspec: "2.0"\n---\n# Tutorial\n',
          '---\ntitle: Tutorial\nversion: "$tutorialPage"\nspec: "2.0"\n---\n# Tutorial\n',
        );
        write('agents/demo/VERSION', '$agent\n');
        write('agents/demo/setup.dart', 'void main() {}\n');
      }

      test('pass when every page and skill says its version', () {
        addEditions();
        expect(run('versions'), isEmpty);
      });
      test('a page with another version', () {
        addEditions(pageVersion: '0.9');
        expect(run('versions').map((v) => v.file), [
          'docs/es/implementations/demo/norm.md',
          'docs/en/implementations/demo/norm.md',
        ]);
      });
      test('an agent that does not go in pair with its implementation', () {
        addEditions(agent: '1.1');
        final v = run('versions').single;
        expect(v.file, 'agents/demo/VERSION');
        expect(v.message, contains('they go in pair'));
      });
      test("a page of an agent without its implementation's version", () {
        addEditions(agentPage: '0.9');
        final found = run('versions');
        expect(found.map((v) => v.file), [
          'docs/es/agents/demo/index.md',
          'docs/en/agents/demo/index.md',
        ]);
        expect(found.first.message, contains('demo agent 1.0'));
      });
      test("a page of a tutorial without its implementation's version", () {
        addEditions(tutorialPage: '0.9');
        final found = run('versions');
        expect(found.map((v) => v.file), [
          'docs/es/tutorials/demo/index.md',
          'docs/en/tutorials/demo/index.md',
        ]);
        expect(found.first.message, contains('demo tutorial 1.0'));
      });
      test('a skill with another version', () {
        addEditions(skill: '0.9');
        expect(run('versions').single.file, 'skills/kitsune-demo/SKILL.md');
      });
      test(
        'agents written for a version of the implementation that is not it',
        () {
          addEditions();
          write(
            'versions.yaml',
            read('versions.yaml')
                .replaceFirst('    demo: "1.0"', '    demo: "2.0"'),
          );
          expect(
            run('versions').map((v) => v.message),
            contains(contains('agents are written for demo 2.0')),
          );
        },
      );
    });
    test('a migration guide that does not say where it goes', () {
      writePair(
        'migration/old.md',
        '---\ntitle: Migrar\nspec: none\nfrom: "2.0"\n---\n# Migrar\n',
        '---\ntitle: Migrate\nspec: none\nfrom: "2.0"\n---\n# Migrate\n',
      );
      expect(
        run('versions').map((v) => v.message),
        everyElement(contains('needs `to:`')),
      );
    });
    test('a README that does not link the site', () {
      write('README.md', '# Kitsune\n\nCurrent: **Kitsune 2.0**.\n');
      expect(
        run('versions').single.message,
        contains('does not link the site'),
      );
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
  group('includes', () {
    test('the region changed after the tag', () {
      write('examples/demo/lib/demo.dart', demoCode.replaceAll('hola', 'hi'));
      git(['commit', '-q', '-am', 'hi']);
      git(['tag', '-f', 'v1.0.0']);
      expect(run('includes'), hasLength(2));
      expect(run('includes').first.message, contains('run `dart run'));
    });
    test('a block edited by hand', () {
      write('docs/es/guide.md', includePage('Guía', '$greet\n// mío'));
      expect(run('includes').single.file, 'docs/es/guide.md');
    });
    test('a region that does not exist', () {
      write(
        'docs/es/guide.md',
        read('docs/es/guide.md').replaceFirst('#greet', '#bye'),
      );
      expect(run('includes').single.message, contains('region `bye`'));
    });
    test('a file that does not exist at the tag', () {
      write(
        'docs/es/guide.md',
        read('docs/es/guide.md').replaceFirst('demo.dart', 'other.dart'),
      );
      expect(run('includes').single.message, contains('does not exist'));
    });
    test('no code block under the include', () {
      write(
        'docs/es/guide.md',
        '---\ntitle: Guía\n---\n# Guía\n\n'
            '<!-- include demo:lib/demo.dart#greet -->\n\nTexto.\n',
      );
      expect(run('includes').single.message, contains('no code block'));
    });
    test('an example that is not declared', () {
      write(
        'docs/es/guide.md',
        read('docs/es/guide.md').replaceFirst('demo:', 'nope:'),
      );
      expect(run('includes').single.message, contains('unknown example'));
    });
    test('a tag the clone does not have', () {
      write(
        'versions.yaml',
        read('versions.yaml').replaceFirst('v1.0.0', 'v9.0.0'),
      );
      expect(run('includes').single.message, contains('no tag v9.0.0'));
    });
    test('no clone of the example', () {
      Directory(p.join(tmp.path, 'examples')).deleteSync(recursive: true);
      expect(run('includes').single.message, contains('no clone of demo'));
    });
    test('an example that implements another version', () {
      write(
        'examples/demo/pubspec.yaml',
        'name: demo\nkitsune:\n  spec: "1.0"\n',
      );
      git(['commit', '-q', '-am', '1.0']);
      git(['tag', '-f', 'v1.0.0']);
      expect(run('includes').single.message, contains('implements 1.0'));
    });
    test('a screenshot that is not the one at the tag', () {
      write('docs/en/guide/images/home.png', 'old');
      expect(run('includes').single.file, 'docs/en/guide/images/home.png');
    });
    test('a screenshot the example does not have', () {
      write('docs/es/guide/images/gone.png', 'png');
      write('docs/en/guide/images/gone.png', 'png');
      expect(run('includes'), hasLength(2));
    });
    test('copying the screenshots makes the check pass', () {
      write('docs/es/guide/images/home.png', 'old');
      write('docs/es/guide/images/gone.png', 'png');
      final r = repo();
      expect(writeScreenshots(ExampleSource(r), r.examples.single), 2);
      expect(run('includes'), isEmpty);
    });
    test('writing the includes makes the check pass', () {
      write('docs/es/guide.md', includePage('Guía', 'viejo'));
      final source = ExampleSource(repo());
      expect(writeIncludes(source, p.join(tmp.path, 'docs/es/guide.md')), 1);
      expect(run('includes'), isEmpty);
    });
  });
}
