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
  write('site/content/es/$path', es);
  final hash = hashText(es);
  write(
    'site/content/en/$path',
    en.replaceFirst('---\n', '---\nsource_hash: $hash\n'),
  );
}

/// The repository of the fixture, with its examples in `examples/`.
DocsRepo repo() =>
    DocsRepo(tmp.path, examplesDir: p.join(tmp.path, 'examples'));

List<Violation> run(String check) => runChecks(repo(), [check]);

/// Runs git in the clone of the example `demo`, or in another one inside
/// `examples/` ([clone]).
void git(List<String> args, {String clone = 'demo'}) {
  final r = Process.runSync('git', [
    '-C',
    p.join(tmp.path, 'examples', clone),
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
  write('site/versions.yaml', '''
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
  write('site/versions.yaml', """
examples:
  - name: demo
    repo: https://example.com/demo
    tag: v1.0.0
    implements: "2.0"
    screenshots: guide/images
${read('site/versions.yaml')}
""");
  write('examples/demo/pubspec.yaml', 'name: demo\nkitsune:\n  spec: "2.0"\n');
  write('examples/demo/lib/demo.dart', demoCode);
  write('examples/demo/screenshots/images/home.png', 'png');
  write('site/content/es/guide/images/home.png', 'png');
  write('site/content/en/guide/images/home.png', 'png');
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
    'site/content/es/spec/diagrams/flow.svg',
    '<svg xmlns="http://www.w3.org/2000/svg"/>',
  );
  write(
    'site/content/en/spec/diagrams/flow.svg',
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
      write('site/content/es/solo.md', '---\ntitle: Solo\n---\n# Solo\n');
      expect(run('structure'), [
        isA<Violation>().having(
          (v) => v.file,
          'file',
          'site/content/en/solo.md',
        ),
      ]);
    });
    test('a diagram only in one language', () {
      File(p.join(tmp.path, 'site/content/en/spec/diagrams/flow.svg'))
          .deleteSync();
      expect(run('structure'), hasLength(1));
    });
    test('no title', () {
      write(
        'site/content/es/intro.md',
        '---\nfoo: 1\n---\n# Inicio\n\n## El problema\n',
      );
      expect(
        run('structure').map((v) => v.message),
        contains(contains('title')),
      );
    });
    test('a translation without source_hash', () {
      write(
        'site/content/en/intro.md',
        '---\ntitle: Start\n---\n# Start\n\n## The problem\n',
      );
      expect(
        run('structure').map((v) => v.message),
        contains(contains('source_hash')),
      );
    });
    test('a language folder that is not expected', () {
      write('site/content/fr/intro.md', '---\ntitle: x\n---\n');
      expect(
        run('structure').map((v) => v.message),
        contains(contains('exactly')),
      );
    });
  });

  group('translations', () {
    test('the source changed after translating', () {
      write(
        'site/content/es/intro.md',
        '${read('site/content/es/intro.md')}\nUn párrafo nuevo.\n',
      );
      expect(run('translations').single.message, contains('out of date'));
    });
    test('a Windows line ending is not a change', () {
      write(
        'site/content/es/intro.md',
        read('site/content/es/intro.md').replaceAll('\n', '\r\n'),
      );
      expect(run('translations'), isEmpty);
    });
    test('a heading missing in the translation', () {
      final en = read('site/content/en/spec/rules.md')
          .replaceFirst('### R2 · Always a barrel\n', 'R2 · Always a barrel\n');
      write('site/content/en/spec/rules.md', en);
      expect(
        run('translations').map((v) => v.message),
        contains(contains('headings')),
      );
    });
    test('a code block missing in the translation', () {
      write(
        'site/content/en/spec/rules.md',
        read('site/content/en/spec/rules.md')
            .replaceAll('```dart\nfinal a = 1;\n```\n', ''),
      );
      expect(
        run('translations').map((v) => v.message),
        contains(contains('code blocks')),
      );
    });
    test('a line left in Spanish, in the prose or in a block of text', () {
      const row = '| `La lógica combina tarea y usuario` | `core/rules/` |';
      const tree = '├── files/   Los archivos de las copias';
      const code = "final a = 'No hay proyectos aún';";
      String page(String title, String heading, String prose) =>
          '---\ntitle: $title\n---\n# $title\n\n## $heading\n\n$prose\n\n'
          '$row\n\n```text\n$tree\n```\n\n```dart\n$code\n```\n\n'
          '### Consumer Rule: core/rules/consumers/\n';
      writePair(
        'intro.md',
        page('Inicio', 'El problema', 'Lo que se hace.'),
        page('Start', 'The problem', 'What is done.'),
      );
      // The code is the example's, and a name is the same in both.
      expect(run('translations').map((v) => v.message), [
        contains('La lógica'),
        contains('Los archivos'),
      ]);
    });
  });

  group('a word left in Spanish in a block', () {
    String page(String prose, String block) =>
        '---\ntitle: T\n---\n# T\n\n## El problema\n\n$prose\n\n$block\n\n'
        '### Consumer Rule: core/rules/consumers/\n';
    List<String> left(String es, String en) {
      writePair(
        'intro.md',
        page('Hay que formatear sin barril: una consulta concreta entra.', es),
        page('Format it without a barrel: a concrete query goes in.', en),
      );
      return [for (final v in run('translations')) v.message];
    }

    test('it is seen alone, in half a line and in a comment', () {
      expect(left('```\n<formatear>\n```', '```\n<formatear>\n```'), [
        contains('(formatear)'),
      ]);
      expect(
        left(
          '```text\na/   ← barril de a/: b no entra\n```',
          '```text\na/   ← barrel of a/: b no entra\n```',
        ),
        [contains('(entra)')],
      );
      expect(
        left(
          '```dart\nf() { /* consulta concreta */ }\n```',
          '```dart\nf() { /* consulta concreta */ }\n```',
        ),
        [contains('(consulta, concreta)')],
      );
    });
    test('code is not prose, and a frozen page does not change', () {
      const code =
          "```dart\nfinal barril = entra('consulta concreta'); // a barrel\n```";
      expect(left(code, code), isEmpty);
      const tree = '```text\nformatear/barril.dart   ← `consulta`\n```';
      expect(left(tree, tree), isEmpty);
      const old = '---\ntitle: T\n---\n# T\n\n```\n<formatear>\n```\n';
      writePair('archive/1.0/a.md', old, old);
      expect(
        run('translations').where((v) => '$v'.contains('archive')),
        isEmpty,
      );
    });
  });

  group('links', () {
    test('a link to a file that does not exist', () {
      write(
        'site/content/es/intro.md',
        read('site/content/es/intro.md').replaceFirst('Texto.', '[x](nada.md)'),
      );
      expect(run('links').single.message, contains('does not exist'));
    });
    test('an anchor that does not exist', () {
      write(
        'site/content/es/spec/rules.md',
        read('site/content/es/spec/rules.md')
            .replaceFirst('#el-problema', '#otro'),
      );
      expect(run('links').single.message, contains('anchor'));
    });
    test('an anchor with an accent, written or encoded', () {
      write(
        'site/content/es/intro.md',
        '${read('site/content/es/intro.md')}\n## La lógica\n\n'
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
        'site/content/es/intro.md',
        '${read('site/content/es/intro.md')}\n`[x](nada.md)`\n\n```\n[y](nada.md)\n```\n',
      );
      expect(run('links'), isEmpty);
    });
    test('a link to a repeated heading uses its suffix', () {
      write(
        'site/content/es/intro.md',
        '${read('site/content/es/intro.md')}\n## El problema\n\n[a](#el-problema-1)\n',
      );
      expect(run('links'), isEmpty);
    });
  });

  group('rules', () {
    test('a rule defined twice', () {
      write(
        'site/content/es/spec/rules.md',
        '${read('site/content/es/spec/rules.md')}\n<a id="r2"></a>\n### R2 · Otra vez\n',
      );
      expect(run('rules').map((v) => v.message), contains(contains('twice')));
    });
    test('a citation of a rule that does not exist', () {
      write(
        'site/content/es/intro.md',
        '${read('site/content/es/intro.md')}\nSegún R9.\n',
      );
      expect(run('rules').single.message, contains('R9'));
    });
    test('a gap in the numbering', () {
      write(
        'site/content/es/spec/rules.md',
        read('site/content/es/spec/rules.md')
            .replaceAll('r2', 'r3')
            .replaceAll('R2', 'R3'),
      );
      expect(run('rules').map((v) => v.message), contains(contains('missing')));
    });
    test('an id whose heading is another rule', () {
      write(
        'site/content/es/spec/rules.md',
        read('site/content/es/spec/rules.md')
            .replaceFirst('### R2 ·', '### R7 ·'),
      );
      expect(
        run('rules').map((v) => v.message),
        contains(contains('followed by its heading')),
      );
    });
    test('a translation with other rules', () {
      write(
        'site/content/en/spec/rules.md',
        '${read('site/content/en/spec/rules.md')}\n<a id="r3"></a>\n### R3 · Extra\n',
      );
      expect(
        run('rules').map((v) => v.message),
        contains(contains('differ from the source')),
      );
    });
    test('a document that declares a spec that does not exist', () {
      write(
        'site/content/es/intro.md',
        read('site/content/es/intro.md')
            .replaceFirst('title: Inicio', 'title: Inicio\nspec: "9.9"'),
      );
      expect(run('rules').single.message, contains('9.9'));
    });
  });

  group('frozen', () {
    void freeze() {
      write(
        'site/versions.yaml',
        read('site/versions.yaml')
            .replaceFirst('frozen: false', 'frozen: true'),
      );
      for (final l in DocsRepo.languages) {
        final dir = p.join(tmp.path, 'site', 'content', l, 'spec');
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
        'site/versions.yaml',
        read('site/versions.yaml')
            .replaceFirst('frozen: false', 'frozen: true'),
      );
      expect(run('frozen'), hasLength(2));
    });
    test('a frozen file that changed', () {
      freeze();
      write(
        'site/content/es/spec/rules.md',
        '${read('site/content/es/spec/rules.md')}x',
      );
      expect(run('frozen').single.message, contains('changed'));
    });
    test('a file added to a frozen version', () {
      freeze();
      write('site/content/es/spec/new.md', 'x');
      expect(run('frozen').single.message, contains('added'));
    });
    test('a file removed from a frozen version', () {
      freeze();
      File(p.join(tmp.path, 'site/content/en/spec/diagrams/flow.svg'))
          .deleteSync();
      expect(run('frozen').single.message, contains('removed'));
    });
  });

  group('versions', () {
    test('no versions.yaml', () {
      File(p.join(tmp.path, 'site/versions.yaml')).deleteSync();
      expect(run('versions').single.message, 'missing');
    });
    test('current is not a listed version', () {
      write(
        'site/versions.yaml',
        read('site/versions.yaml')
            .replaceFirst('current: "2.0"', 'current: "2.1"'),
      );
      expect(
        run('versions').map((v) => v.message),
        contains(contains('not one of')),
      );
    });
    test('a version whose folder does not exist', () {
      write(
        'site/versions.yaml',
        '${read('site/versions.yaml')}  - version: "1.0"\n    path: archive/1.0\n',
      );
      expect(run('versions'), hasLength(2));
    });
    group('a version in one language only', () {
      void addSpanishOnly() {
        write(
          'site/versions.yaml',
          '${read('site/versions.yaml')}  - version: "1.0"\n'
              '    path: archive/1.0\n    languages: [es]\n',
        );
        write(
          'site/content/es/archive/1.0/index.md',
          '---\ntitle: Uno\n---\n# Uno\n',
        );
      }

      test('passes without its other language', () {
        addSpanishOnly();
        expect(runChecks(repo()), isEmpty);
      });
      test('a folder in a language it is not in', () {
        addSpanishOnly();
        write(
          'site/content/en/archive/1.0/index.md',
          '---\ntitle: One\n---\n# One\n',
        );
        expect(run('versions').single.message, contains('1.0 is not in en'));
      });
      test('languages without the source', () {
        write(
          'site/versions.yaml',
          '${read('site/versions.yaml')}  - version: "1.0"\n'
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
        String tutorialPath = 'tutorials/demo/demo-app',
        bool norm = true,
      }) {
        write(
          'site/versions.yaml',
          '${read('site/versions.yaml')}implementations:\n'
              '  - name: demo\n${norm ? '    path: implementations/demo\n' : ''}'
              '    version: "1.0"\n    spec: "2.0"\n'
              '    agent: agents/demo\n'
              '    tutorials:\n'
              '      - name: demo_app\n'
              '        path: $tutorialPath\n'
              'agents:\n  path: agents\n  version: "1.0"\n  spec: "2.0"\n'
              '  implementations:\n    demo: "1.0"\n'
              'agents_repository:\n  name: agents\n'
              '  repo: https://example.com/agents\n'
              '  tags:\n    demo: demo-v1.0.0\n',
        );
        if (norm) {
          writePair(
            'implementations/demo/norm.md',
            '---\ntitle: Norma\nversion: "$pageVersion"\nspec: "2.0"\n---\n# Norma\n',
            '---\ntitle: Norm\nversion: "$pageVersion"\nspec: "2.0"\n---\n# Norm\n',
          );
        }
        writePair(
          'agents/index.md',
          '---\ntitle: Agentes\nversion: "1.0"\nspec: "2.0"\n---\n# Agentes\n',
          '---\ntitle: Agents\nversion: "1.0"\nspec: "2.0"\n---\n# Agents\n',
        );
        write(
          'site/skills/kitsune-demo/SKILL.md',
          '---\nname: kitsune-demo\nmetadata:\n  version: "$skill"\n'
              '  spec: "2.0"\n  demo: "1.0"\n---\n# Demo\n',
        );
        writePair(
          'agents/demo/index.md',
          '---\ntitle: Agente\nversion: "$agentPage"\nspec: "2.0"\n---\n# Agente\n',
          '---\ntitle: Agent\nversion: "$agentPage"\nspec: "2.0"\n---\n# Agent\n',
        );
        writePair(
          '$tutorialPath/index.md',
          '---\ntitle: Tutorial 1.0\nversion: "$tutorialPage"\nspec: "2.0"\n---\n# Tutorial\n',
          '---\ntitle: Tutorial 1.0\nversion: "$tutorialPage"\nspec: "2.0"\n---\n# Tutorial\n',
        );
        // Its code, in the repository of the agents, at its tag.
        write('examples/agents/demo/VERSION', '$agent\n');
        write('examples/agents/demo/setup.dart', 'void main() {}\n');
        git(['init', '-q'], clone: 'agents');
        git(['add', '.'], clone: 'agents');
        git(['commit', '-q', '-m', 'agents'], clone: 'agents');
        git(['tag', 'demo-v1.0.0'], clone: 'agents');
      }

      test('pass when every page and skill says its version', () {
        addEditions();
        expect(run('versions'), isEmpty);
      });
      test('a technology without pages of its own: its agent and tutorial', () {
        // Its norm is that of the implementation it builds on; its docs are
        // its agent and its tutorials, which still carry its version.
        addEditions(norm: false);
        expect(run('versions'), isEmpty);
        expect(repo().implementations.single.path, isNull);
      });
      test(
        'a technology without pages, with a tutorial of another version',
        () {
          addEditions(norm: false, tutorialPage: '0.9');
          expect(run('versions').map((v) => v.file), [
            'site/content/es/tutorials/demo/demo-app/index.md',
            'site/content/en/tutorials/demo/demo-app/index.md',
          ]);
        },
      );
      test('a page with another version', () {
        addEditions(pageVersion: '0.9');
        expect(run('versions').map((v) => v.file), [
          'site/content/es/implementations/demo/norm.md',
          'site/content/en/implementations/demo/norm.md',
        ]);
      });
      test('an agent that does not go in pair with its implementation', () {
        addEditions(agent: '1.1');
        final v = run('versions').single;
        expect(v.file, 'agents:demo/VERSION');
        expect(v.message, contains('they go in pair'));
      });
      test('an agent without its tag in the repository of the agents', () {
        addEditions();
        write(
          'site/versions.yaml',
          read('site/versions.yaml')
              .replaceFirst('    demo: demo-v1.0.0\n', ''),
        );
        expect(
          run('versions').single.message,
          contains('needs its tag in `agents_repository`'),
        );
      });
      test('an agent whose repository has no clone', () {
        addEditions();
        Directory(p.join(tmp.path, 'examples', 'agents'))
            .deleteSync(recursive: true);
        expect(run('versions').single.message, contains('no clone of agents'));
      });
      test('a private word in the repository of the agents', () {
        addEditions();
        final word = String.fromCharCodes([65, 108, 112, 105, 110, 97]);
        write('examples/agents/demo/notes.md', 'Como en $word.\n');
        git(['add', '.'], clone: 'agents');
        git(['commit', '-q', '-m', 'notes'], clone: 'agents');
        git(['tag', '-f', 'demo-v1.0.0'], clone: 'agents');
        expect(run('private').single.file, 'agents@demo-v1.0.0:demo/notes.md');
      });
      test("a page of an agent without its implementation's version", () {
        addEditions(agentPage: '0.9');
        final found = run('versions');
        expect(found.map((v) => v.file), [
          'site/content/es/agents/demo/index.md',
          'site/content/en/agents/demo/index.md',
        ]);
        expect(found.first.message, contains('demo agent 1.0'));
      });
      test("a page of a tutorial without its implementation's version", () {
        addEditions(tutorialPage: '0.9');
        final found = run('versions');
        expect(found.map((v) => v.file), [
          'site/content/es/tutorials/demo/demo-app/index.md',
          'site/content/en/tutorials/demo/demo-app/index.md',
        ]);
        expect(found.first.message, contains('demo tutorial demo_app 1.0'));
      });
      test('a tutorial outside the tutorials of its technology', () {
        addEditions(tutorialPath: 'tutorials/demo-app');
        final v = run('versions').single;
        expect(v.file, 'site/versions.yaml');
        expect(v.message, contains('inside tutorials/demo/'));
      });
      test('a tutorial with the old single `tutorial`', () {
        addEditions();
        write(
          'site/versions.yaml',
          read('site/versions.yaml').replaceFirst(
            '    tutorials:\n      - name: demo_app\n        path: tutorials/demo/demo-app\n',
            '    tutorial: tutorials/demo\n',
          ),
        );
        final found = run('versions');
        expect(
          found.map((v) => v.message),
          contains(contains('is now `tutorials`')),
        );
      });
      test('a skill with another version', () {
        addEditions(skill: '0.9');
        expect(
          run('versions').single.file,
          'site/skills/kitsune-demo/SKILL.md',
        );
      });
      test(
        'agents written for a version of the implementation that is not it',
        () {
          addEditions();
          write(
            'site/versions.yaml',
            read('site/versions.yaml')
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
    test('a migration guide of the draft that does not say where it goes', () {
      // Written for the draft, in its folder: it is checked the same.
      write(
        'site/versions.yaml',
        read('site/versions.yaml').replaceFirst(
          'specs:\n',
          'specs:\n  - version: "3.0"\n    path: draft/3.0/spec\n'
              '    frozen: false\n    languages: [es]\n',
        ),
      );
      write(
        'site/content/es/draft/3.0/spec/index.md',
        '---\ntitle: Borrador\n---\n# Borrador\n',
      );
      write(
        'site/content/es/draft/3.0/migration/old.md',
        '---\ntitle: Migrar\nspec: none\nfrom: "2.0"\n---\n# Migrar\n',
      );
      expect(
        run('versions').map((v) => v.message),
        contains(contains('needs `to:`')),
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
        'site/content/es/intro.md',
        '${read('site/content/es/intro.md')}\nComo en $word.\n',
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
        'site/content/en/intro.md',
        '${read('site/content/en/intro.md')}\nSince 2.1-prueba.23.\n',
      );
      expect(run('private').single.message, contains('draft'));
    });
    test('a dated decision', () {
      write(
        'site/content/es/intro.md',
        '${read('site/content/es/intro.md')}\nLo decidió el equipo, aprobado el 2026-12-07.\n',
      );
      expect(run('private').single.message, contains('dated decision'));
    });
    test('a private name in the site', () {
      final word = String.fromCharCodes([97, 108, 112, 105, 110, 97]);
      write('site/lib/main.dart', '// $word\n');
      write('site/build/x.html', word);
      expect(run('private').single.file, 'site/lib/main.dart');
    });
    test('only the line of the author may name a person', () {
      final word = String.fromCharCodes([97, 108, 112, 105, 110, 97]);
      const file = 'site/lib/configs/constants/site/site_constant_config.dart';
      write(file, "  static const authorName = '$word';\n");
      expect(run('private'), isEmpty);
      write(file, "  static const authorName = '$word';\n// $word\n");
      expect(run('private'), hasLength(1));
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
      write('site/content/es/guide.md', includePage('Guía', '$greet\n// mío'));
      expect(run('includes').single.file, 'site/content/es/guide.md');
    });
    test('a region that does not exist', () {
      write(
        'site/content/es/guide.md',
        read('site/content/es/guide.md').replaceFirst('#greet', '#bye'),
      );
      expect(run('includes').single.message, contains('region `bye`'));
    });
    test('a file that does not exist at the tag', () {
      write(
        'site/content/es/guide.md',
        read('site/content/es/guide.md')
            .replaceFirst('demo.dart', 'other.dart'),
      );
      expect(run('includes').single.message, contains('does not exist'));
    });
    test('no code block under the include', () {
      write(
        'site/content/es/guide.md',
        '---\ntitle: Guía\n---\n# Guía\n\n'
            '<!-- include demo:lib/demo.dart#greet -->\n\nTexto.\n',
      );
      expect(run('includes').single.message, contains('no code block'));
    });
    test('an example that is not declared', () {
      write(
        'site/content/es/guide.md',
        read('site/content/es/guide.md').replaceFirst('demo:', 'nope:'),
      );
      expect(run('includes').single.message, contains('unknown example'));
    });
    test('a tag the clone does not have', () {
      write(
        'site/versions.yaml',
        read('site/versions.yaml').replaceFirst('v1.0.0', 'v9.0.0'),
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
      write('site/content/en/guide/images/home.png', 'old');
      expect(
        run('includes').single.file,
        'site/content/en/guide/images/home.png',
      );
    });
    test('a screenshot the example does not have', () {
      write('site/content/es/guide/images/gone.png', 'png');
      write('site/content/en/guide/images/gone.png', 'png');
      expect(run('includes'), hasLength(2));
    });
    test('copying the screenshots makes the check pass', () {
      write('site/content/es/guide/images/home.png', 'old');
      write('site/content/es/guide/images/gone.png', 'png');
      final r = repo();
      expect(writeScreenshots(ExampleSource(r), r.examples.single), 2);
      expect(run('includes'), isEmpty);
    });
    test('writing the includes makes the check pass', () {
      write('site/content/es/guide.md', includePage('Guía', 'viejo'));
      final source = ExampleSource(repo());
      expect(
        writeIncludes(
          source,
          p.join(tmp.path, 'site/content/es/guide.md'),
          language: 'es',
        ),
        1,
      );
      expect(run('includes'), isEmpty);
    });
    group('the comments of an example in English, on a page in Spanish', () {
      const code = """
// #region greet
/// Greets.
/// It is **short**.
String greet() {
  // ignore: a_rule
  final url = 'https://a.b // c';
  return 'hola'; // Said once.
}
// #endregion greet""";
      const comments = '''
- en: |-
    Greets.
    It is **short**.
  es: Saluda.
- en: Said once.
  es: Se dice una vez.
''';
      const file = 'site/comments/es/demo.yaml';
      void tagged(String code) {
        write('examples/demo/lib/demo.dart', code);
        write('examples/demo/kitsune.json', '{"base":"2.0","language":"en"}');
        git(['add', '.']);
        git(['commit', '-q', '-m', 'comments']);
        git(['tag', '-f', 'v1.0.0']);
      }

      void writeAll() {
        for (final l in ['es', 'en']) {
          writeIncludes(
            ExampleSource(repo()),
            p.join(tmp.path, 'site/content/$l/guide.md'),
            language: l,
          );
        }
      }

      test('they are written in its language, and the code is the same', () {
        tagged(code);
        write(file, comments);
        writeAll();
        expect(run('includes'), isEmpty);
        expect(read('site/content/en/guide.md'), contains('/// Greets.\n'));
        expect(
          read('site/content/es/guide.md'),
          contains(
            '/// Saluda.\n'
            'String greet() {\n'
            '  // ignore: a_rule\n'
            "  final url = 'https://a.b // c';\n"
            "  return 'hola'; // Se dice una vez.\n"
            '}\n',
          ),
        );
      });
      test('one that changes in the example is seen on both sides', () {
        tagged(code);
        write(file, comments);
        writeAll();
        tagged(code.replaceFirst('Said once.', 'Said twice.'));
        writeAll();
        expect(run('includes').map((v) => v.message), [
          contains('is not in $file: "Said twice."'),
          contains('no page shows this comment of demo: "Said once."'),
        ]);
      });
      test('the code of the page cannot change', () {
        tagged(code);
        write(file, comments);
        writeAll();
        const page = 'site/content/es/guide.md';
        write(page, read(page).replaceFirst("'hola'", "'adiós'"));
        expect(run('includes').single.file, page);
      });
      test('the comments of a YAML file start with another mark', () {
        final (text, missing) = translateComments(
          "# Fixed.\na: 1 # One.\nb: '# no'\n",
          {'Fixed.': 'Fijo.', 'One.': 'Uno.'},
          yaml: true,
        );
        expect(text, "# Fijo.\na: 1 # Uno.\nb: '# no'\n");
        expect(missing, isEmpty);
      });
    });
    group('in a draft', () {
      // A draft of the spec, 3.0, in Spanish only. The example has moved on
      // for it: its draft tag says hi, and declares its Base in kitsune.json.
      const hi = "String greet() {\n  return 'hi';\n}";
      void draft() {
        write(
          'site/versions.yaml',
          read('site/versions.yaml')
              .replaceFirst(
                '    screenshots: guide/images\n',
                '    screenshots: guide/images\n'
                    '    draft:\n      tag: draft-3.0\n      implements: "3.0"\n',
              )
              .replaceFirst(
                'specs:\n',
                'specs:\n  - version: "3.0"\n    path: draft/3.0/spec\n'
                    '    frozen: false\n    languages: [es]\n',
              ),
        );
        write(
          'site/content/es/draft/3.0/spec/index.md',
          '---\ntitle: Borrador\n---\n# Borrador\n',
        );
        write('examples/demo/lib/demo.dart', demoCode.replaceAll('hola', 'hi'));
        write('examples/demo/kitsune.json', '{"base": "3.0"}');
        git(['add', '.']);
        git(['commit', '-q', '-m', '3.0']);
        git(['tag', 'draft-3.0']);
        write('site/content/es/draft/3.0/guide/images/home.png', 'png');
        write('site/content/es/draft/3.0/guide.md', includePage('Guía', hi));
      }

      test('a page of the draft reads the draft of its example', () {
        draft();
        expect(run('includes'), isEmpty);
        // The current page still reads the current tag.
        write('site/content/es/guide.md', includePage('Guía', hi));
        expect(run('includes').single.file, 'site/content/es/guide.md');
      });
      test('its example says its Base in kitsune.json', () {
        draft();
        write('examples/demo/kitsune.json', '{"base": "2.0"}');
        git(['commit', '-q', '-am', '2.0']);
        git(['tag', '-f', 'draft-3.0']);
        expect(
          run('includes').single.message,
          allOf(contains('draft-3.0'), contains('kitsune.json (base)')),
        );
      });
      test('its screenshots, only in the languages of its spec', () {
        draft();
        File(
          p.join(tmp.path, 'site/content/es/draft/3.0/guide/images/home.png'),
        ).deleteSync();
        expect(
          run('includes').single.file,
          'site/content/es/draft/3.0/guide/images/home.png',
        );
        final r = repo();
        expect(writeScreenshots(ExampleSource(r), r.examples.single.draft!), 1);
        expect(run('includes'), isEmpty);
      });
      test('writing the includes of a draft page takes the draft', () {
        draft();
        const page = 'site/content/es/draft/3.0/guide.md';
        write(page, includePage('Guía', greet));
        expect(run('includes').single.file, page);
        expect(
          writeIncludes(
            ExampleSource(repo()),
            p.join(tmp.path, page),
            language: 'es',
            at: 'draft/3.0/guide.md',
          ),
          1,
        );
        expect(read(page), contains("return 'hi';"));
        expect(run('includes'), isEmpty);
      });
      test('a draft needs its tag and the spec it implements', () {
        draft();
        write(
          'site/versions.yaml',
          read('site/versions.yaml')
              .replaceFirst('      implements: "3.0"\n', ''),
        );
        expect(
          run('includes').map((v) => v.message).join('\n'),
          contains('needs `tag` and `implements`'),
        );
      });
    });
  });
  group('archive', () {
    // An implementation, Kitsune for Demo 1.0 for spec 2.0, with a tutorial
    // that builds the example `demo`, which says its version.
    void implementation() {
      write('site/versions.yaml', '''
${read('site/versions.yaml')}
implementations:
  - name: demo
    path: implementations/demo
    version: "1.0"
    spec: "2.0"
    tutorials:
      - name: demo
        path: tutorials/demo/demo
''');
      writePair(
        'implementations/demo/index.md',
        '---\ntitle: Demo\nversion: "1.0"\nspec: "2.0"\n---\n# Demo\n\n'
            'Ver [R1](../../spec/rules.md#r1) y '
            '[el tutorial](../../tutorials/demo/demo/index.md).\n',
        '---\ntitle: Demo\nversion: "1.0"\nspec: "2.0"\n---\n# Demo\n\n'
            'See [R1](../../spec/rules.md#r1) and '
            '[the tutorial](../../tutorials/demo/demo/index.md).\n',
      );
      writePair(
        'tutorials/demo/demo/index.md',
        '---\ntitle: Tutorial 1.0\nversion: "1.0"\nspec: "2.0"\n---\n# Tutorial 1.0\n\n'
            '[Inicio](../../../intro.md)\n',
        '---\ntitle: Tutorial 1.0\nversion: "1.0"\nspec: "2.0"\n---\n# Tutorial 1.0\n\n'
            '[Start](../../../intro.md)\n',
      );
      write(
        'examples/demo/pubspec.yaml',
        'name: demo\nkitsune:\n  spec: "2.0"\n  demo: "1.0"\n',
      );
      git(['commit', '-q', '-am', 'version']);
      git(['tag', '-f', 'v1.0.0']);
    }

    test('an implementation with its version in the pubspec passes', () {
      implementation();
      expect(runChecks(repo()), isEmpty);
    });
    test("an example that does not say its implementation's version", () {
      implementation();
      write(
        'examples/demo/pubspec.yaml',
        'name: demo\nkitsune:\n  spec: "2.0"\n',
      );
      git(['commit', '-q', '-am', 'no version']);
      git(['tag', '-f', 'v1.0.0']);
      expect(run('includes').single.message, contains('kitsune: demo:'));
    });
    test('archiving freezes it and raises the current one', () {
      implementation();
      final left = archiveImplementation(repo(), 'demo', next: '1.1');
      expect(left.join('\n'), contains('pubspec.yaml'));
      expect(
        read('site/content/es/archive/demo/1.0/implementations/demo/index.md'),
        contains('version: "1.0"'),
      );
      expect(
        read('site/content/en/archive/demo/1.0/MANIFEST.sha256'),
        contains('tutorials/demo/demo/index.md'),
      );
      expect(
        read('site/content/es/implementations/demo/index.md'),
        contains('version: "1.1"'),
      );
      // Its title and its heading, when they end in its version.
      expect(
        read('site/content/es/tutorials/demo/demo/index.md'),
        allOf(contains('title: Tutorial 1.1'), contains('# Tutorial 1.1')),
      );
      final r = repo();
      expect(r.implementations.single.version, '1.1');
      final old = r.implementations.single.archived.single;
      expect(old.path, 'archive/demo/1.0/implementations/demo');
      expect(old.tutorials.single.path, 'archive/demo/1.0/tutorials/demo/demo');
      // Everything holds, but the example still says 1.0: that is left to do.
      final all = runChecks(r);
      expect(all.single.check, 'includes');
      expect(all.single.message, contains('not 1.1'));
    });
    test('an archived version does not change', () {
      implementation();
      archiveImplementation(repo(), 'demo', next: '1.1');
      const page =
          'site/content/es/archive/demo/1.0/implementations/demo/index.md';
      write(page, '${read(page)}x');
      expect(run('frozen').single.message, contains('demo 1.0 is frozen'));
    });
    test('the same version cannot be archived twice', () {
      implementation();
      archiveImplementation(repo(), 'demo', next: '1.1');
      expect(
        () => archiveImplementation(repo(), 'demo', next: '1.0'),
        throwsA(isA<ArchiveError>()),
      );
    });
    test('a link to the spec goes to the version the page is for', () {
      write(
        'site/versions.yaml',
        read('site/versions.yaml').replaceFirst(
          'specs:\n',
          'specs:\n  - version: "1.0"\n    path: archive/1.0\n    frozen: false\n',
        ),
      );
      final r = repo();
      expect(
        r.linkTarget('es', 'guide.md', 'spec/rules.md', spec: '1.0'),
        'archive/1.0/rules.md',
      );
      expect(
        r.linkTarget('es', 'guide.md', 'spec/rules.md', spec: '2.0'),
        'spec/rules.md',
      );
      // Not from inside a version of the spec: its links say where they go.
      expect(
        r.linkTarget('es', 'archive/1.0/x.md', 'spec/rules.md', spec: '1.0'),
        'spec/rules.md',
      );
    });
  });

  group('draft', () {
    // A draft of the spec, 3.0, in Spanish only, in draft/3.0/spec/; and
    // Kitsune for demo being written for it, in draft/3.0/.
    void draft({String draftVersion = '1.0', String draftSpec = '3.0'}) {
      write('site/versions.yaml', '''
${read('site/versions.yaml')}  - version: "3.0"
    path: draft/3.0/spec
    frozen: false
    languages: [es]
implementations:
  - name: demo
    path: implementations/demo
    version: "1.0"
    spec: "2.0"
    draft:
      version: "$draftVersion"
      spec: "$draftSpec"
''');
      writePair(
        'implementations/demo/index.md',
        '---\ntitle: Demo\nversion: "1.0"\nspec: "2.0"\n---\n# Demo\n',
        '---\ntitle: Demo\nversion: "1.0"\nspec: "2.0"\n---\n# Demo\n',
      );
      write(
        'site/content/es/draft/3.0/spec/index.md',
        '---\ntitle: Borrador\n---\n# Borrador\n\n'
            '[Demo](../implementations/demo/index.md)\n',
      );
      write(
        'site/content/es/draft/3.0/implementations/demo/index.md',
        '---\ntitle: Demo\nversion: "1.0"\nspec: "3.0"\n---\n# Demo\n\n'
            '[La norma](../../spec/index.md)\n',
      );
    }

    test('a draft of an implementation, in the languages of its spec', () {
      draft();
      expect(run('versions'), isEmpty);
      expect(run('structure'), isEmpty);
      expect(run('links'), isEmpty);
      final d = repo().implementations.single.draft!;
      expect(d.path, 'draft/3.0/implementations/demo');
      expect(d.frozen, isFalse);
    });
    test(
      'a draft keeps the agent of its implementation, or says it has none',
      () {
        draft();
        String agentOf(String yaml) {
          write('site/versions.yaml', yaml);
          return '${repo().implementations.single.draft!.agent}';
        }

        final base = read('site/versions.yaml').replaceFirst(
          '    path: implementations/demo\n',
          '    path: implementations/demo\n    agent: agents/demo\n',
        );
        expect(agentOf(base), 'draft/3.0/agents/demo');
        expect(
          agentOf(
            base.replaceFirst(
              '      spec: "3.0"\n',
              '      spec: "3.0"\n      agent: ~\n',
            ),
          ),
          'null',
        );
      },
    );
    test('its pages say the version and the spec of the draft', () {
      draft();
      write(
        'site/content/es/draft/3.0/implementations/demo/index.md',
        '---\ntitle: Demo\nversion: "1.0"\nspec: "2.0"\n---\n# Demo\n',
      );
      expect(run('versions').single.message, contains('spec: "3.0"'));
    });
    test('a draft is for a draft of the spec', () {
      draft(draftSpec: '2.0');
      expect(
        run('versions').map((v) => v.message).join('\n'),
        contains('which is not a draft'),
      );
    });
    test('the skills of a draft say its version and its spec', () {
      draft();
      write(
        'site/versions.yaml',
        '${read('site/versions.yaml')}'
            'agents:\n  path: agents\n  version: "1.0"\n  spec: "2.0"\n'
            '  draft:\n    version: "1.0"\n    spec: "3.0"\n',
      );
      const file = 'site/draft/3.0/skills/kitsune/SKILL.md';
      List<String> about() => [
        for (final v in run('versions'))
          if (v.file == file) v.message,
      ];
      write(
        file,
        '---\nname: kitsune\nmetadata:\n  version: "1.0"\n  spec: "2.0"\n---\n# K\n',
      );
      expect(about().single, contains('spec: "3.0"'));
      write(
        file,
        '---\nname: kitsune\nmetadata:\n  version: "1.0"\n  spec: "3.0"\n---\n# K\n',
      );
      expect(about(), isEmpty);
    });
    group('the one agent of Kitsune with agents', () {
      // Kitsune with agents 0.1, in alpha, written for the draft, with its
      // one agent in draft/3.0/agents/agent/ and its code at v0.1.0.
      void addAgent({String version = '0.1'}) {
        draft();
        write(
          'site/versions.yaml',
          '${read('site/versions.yaml')}'
              'agents:\n  path: agents\n  version: "1.0"\n  spec: "2.0"\n'
              '  draft:\n    version: "$version"\n    spec: "3.0"\n'
              '    stage: alpha\n'
              'agents_repository:\n  name: agents\n'
              '  repo: https://example.com/agents\n'
              '  tags:\n    agents: v0.1.0\n',
        );
        const front = '---\ntitle: T\nversion: "0.1"\nspec: "3.0"\n---\n';
        write(
          'site/content/es/draft/3.0/agents/agent/index.md',
          '$front# El agente\n',
        );
        write(
          'site/content/es/draft/3.0/agents/agent/method.md',
          '$front# El método\n\nLa [instalación](setup.md#1), '
              '`[no](x.md)` y [la Base](../../spec/index.md).\n',
        );
        write(
          'site/content/es/draft/3.0/agents/agent/setup.md',
          '$front# La instalación\n\nEl [agente](index.md).\n',
        );
        write(
          'site/draft/3.0/skills/kitsune/SKILL.md',
          '---\nname: kitsune\nmetadata:\n  version: "0.1"\n  spec: "3.0"\n---\n# K\n',
        );
        final clone = p.join(tmp.path, 'examples', 'agents');
        Directory(clone).createSync(recursive: true);
        git(['init', '-q'], clone: 'agents');
        final r = repo();
        writeAgent(r, agentEdition(r)!, clone);
        write('examples/agents/README.md', '# Agents\n');
        git(['add', '.'], clone: 'agents');
        git(['commit', '-q', '-m', 'agent'], clone: 'agents');
        git(['tag', 'v0.1.0'], clone: 'agents');
      }

      List<String> aboutAgent() => [
        for (final v in run('versions'))
          if (v.file.startsWith('agents:') ||
              v.message.contains('alpha') ||
              v.message.contains('`agents:`'))
            '${v.file}: ${v.message}',
      ];

      test('its pages, outside the site: no frontmatter, links to it', () {
        addAgent();
        final method = read('examples/agents/method/es.md');
        expect(method, startsWith('# El método'));
        expect(
          method,
          contains(
            '[instalación](https://example.org/kitsune/es/draft/3.0/agents/agent/setup/#1)',
          ),
        );
        expect(method, contains('`[no](x.md)`'));
        expect(
          method,
          contains('[la Base](https://example.org/kitsune/es/draft/3.0/spec/)'),
        );
        expect(
          read('examples/agents/setup/es.md'),
          contains('(https://example.org/kitsune/es/draft/3.0/agents/agent/)'),
        );
        expect(read('examples/agents/VERSION'), '0.1\n');
        expect(
          read('examples/agents/skills/kitsune/SKILL.md'),
          contains('# K'),
        );
      });
      test('its pages in English take the place of the Spanish ones', () {
        addAgent();
        write(
          'site/content/en/draft/3.0/agents/agent/method.md',
          '---\ntitle: T\nversion: "0.1"\nspec: "3.0"\n---\n# The method\n',
        );
        final r = repo();
        writeAgent(r, agentEdition(r)!, p.join(tmp.path, 'examples', 'agents'));
        expect(read('examples/agents/method/en.md'), '# The method\n');
        expect(
          File(p.join(tmp.path, 'examples/agents/method/es.md')).existsSync(),
          isFalse,
        );
        expect(
          File(p.join(tmp.path, 'examples/agents/setup/es.md')).existsSync(),
          isTrue,
        );
      });
      test('passes when the repository of the agents is the site', () {
        addAgent();
        expect(aboutAgent(), isEmpty);
      });
      test('sees a page that changed on the site', () {
        addAgent();
        write(
          'site/content/es/draft/3.0/agents/agent/setup.md',
          '---\ntitle: T\nversion: "0.1"\nspec: "3.0"\n---\n# Otra\n',
        );
        expect(aboutAgent().single, contains('agents:setup/es.md'));
        expect(aboutAgent().single, contains('differs from the site'));
      });
      test('sees what the site no longer has', () {
        addAgent();
        write('examples/agents/skills/old/SKILL.md', '# Old\n');
        git(['add', '.'], clone: 'agents');
        git(['commit', '-q', '-m', 'old'], clone: 'agents');
        git(['tag', '-f', 'v0.1.0'], clone: 'agents');
        expect(aboutAgent().single, contains('is not on the site'));
      });
      test('needs its tag', () {
        addAgent();
        write(
          'site/versions.yaml',
          read('site/versions.yaml').replaceFirst('    agents: v0.1.0\n', ''),
        );
        expect(aboutAgent().single, contains('needs its tag'));
      });
      test('in alpha, its version is a 0.x', () {
        addAgent(version: '1.0');
        expect(
          aboutAgent(),
          contains(contains('is in alpha, so its version is a 0.x')),
        );
      });
    });
    test('what the draft does not hold yet is read from the root', () {
      draft();
      final r = repo();
      // Written as it will be: the draft's own page, once it exists.
      expect(
        r.linkTarget(
          'es',
          'draft/3.0/spec/index.md',
          'draft/3.0/implementations/demo/index.md',
        ),
        'draft/3.0/implementations/demo/index.md',
      );
      // Meanwhile, the current one.
      expect(
        r.linkTarget('es', 'draft/3.0/spec/index.md', 'draft/3.0/guides/x.md'),
        'guides/x.md',
      );
    });
  });
}
