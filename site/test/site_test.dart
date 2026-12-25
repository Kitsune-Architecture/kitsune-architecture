// The site against the real docs of this repository: routes, links, rules,
// the single HTML and the search index. Run from `site/`: `dart test`.
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:jaspr/server.dart' show Request, Response;
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/interface.dart';
import 'package:test/test.dart';

Future<void> main() async {
  final site = await SiteLogicShared.load(base: '/');
  final published = await SiteLogicShared.load(base: '/kitsune-architecture');
  final outputs = await BuildOutputShared.load(site);

  group('routes', () {
    test('a file is a folder; an index is its folder', () {
      expect(routeOf('es', 'spec/07-rules.md'), '/es/spec/07-rules/');
      expect(routeOf('es', 'spec/index.md'), '/es/spec/');
      expect(routeOf('en', 'archive/2.0/index.md'), '/en/archive/2.0/');
      expect(
        routeOf('en', 'migration/v2.0-to-v3.0.md'),
        '/en/migration/v2.0-to-v3.0/',
      );
    });

    test('the base goes in front of every route', () {
      expect(published.base, '/kitsune-architecture/');
      expect(published.url('/es/spec/'), '/kitsune-architecture/es/spec/');
    });

    test('in a folder: its index, its files, then its folders', () {
      // Inside an implementation, the sidebar is its own index: the way
      // back, its files, then a group for each of its folders.
      final nav = site.navOf(
        'es',
        site.current,
        at: 'implementations/screens/kitsune-screens.md',
      );
      expect(nav.map((g) => g.title).toList(), [
        'Volver',
        'Kitsune para pantallas 1.0',
        'Tutoriales',
      ]);
      expect(nav.first.back, isTrue);
      expect(nav.first.pages.single.path, 'spec/index.md');
      expect(nav[1].pages.map((d) => d.path), [
        'implementations/screens/index.md',
        'implementations/screens/kitsune-screens.md',
      ]);
      expect(nav[1].labelOf(site, nav[1].pages.first), 'Introducción');
    });

    test('inside Kitsune for screens, the way to the tutorials', () {
      // It has none of its own: the tutorials of every technology apply it.
      final nav = site.navOf(
        'es',
        site.current,
        at: 'implementations/screens/index.md',
      );
      final tutorials = nav.last;
      expect(tutorials.title, 'Tutoriales');
      // Shown, but not part of the reading order.
      expect(tutorials.aside, isTrue);
      expect(tutorials.pages.map((d) => d.path), [
        'tutorials/flutter/kitsune-task-flow/index.md',
        'tutorials/jaspr/kitsune-task-board/index.md',
      ]);
      expect(
        tutorials.labelOf(site, tutorials.pages.first),
        'kitsune_task_flow 1.0',
      );
    });

    test('inside a tutorial, its own index', () {
      final nav = site.navOf(
        'es',
        site.current,
        at: 'tutorials/flutter/kitsune-task-flow/01-the-ground.md',
      );
      expect(nav.map((g) => g.title).toList(), [
        'Volver',
        'kitsune_task_flow 1.0',
      ]);
      expect(
        nav[1].pages.first.path,
        'tutorials/flutter/kitsune-task-flow/index.md',
      );
      expect(
        nav[1].pages[1].path,
        'tutorials/flutter/kitsune-task-flow/01-the-ground.md',
      );
    });

    test('inside the agent, its own index', () {
      final nav = site.navOf('es', site.current, at: 'agents/agent/method.md');
      expect(nav.map((g) => g.title).toList(), [
        'Volver',
        'Kitsune con agentes 0.1',
        'El agente de Kitsune 0.1',
      ]);
      expect(nav.last.pages.map((d) => d.path), [
        'agents/agent/index.md',
        'agents/agent/method.md',
        'agents/agent/setup.md',
      ]);
    });

    test('the sidebar of a version shows only what is written for it', () {
      Map<String, List<String>> navAt(String version) => {
        for (final g in site.navOf(
          'es',
          site.specs.firstWhere((s) => s.version == version),
        ))
          if (g.pages.isNotEmpty) g.title: [for (final d in g.pages) d.path],
      };
      final old = navAt('1.0');
      expect(old.keys, ['Especificación 1.0', 'Migración']);
      expect(old['Migración'], ['migration/v1.0-to-v3.0.md']);
      expect(navAt('2.0')['Migración'], ['migration/v2.0-to-v3.0.md']);
      final current = navAt('3.0');
      // Each implementation, a single entry. A technology has no pages of
      // its own: its tutorials.
      expect(current['Implementaciones'], ['implementations/screens/index.md']);
      expect(current['Tutoriales'], [
        'tutorials/flutter/kitsune-task-flow/index.md',
        'tutorials/jaspr/kitsune-task-board/index.md',
      ]);
      // The tutorials by technology, each one named after its project.
      final tutorials = site
          .navOf('es', site.current)
          .firstWhere((g) => g.title == 'Tutoriales');
      expect(
        [for (final (title, _) in tutorials.parts) title],
        ['Flutter', 'Jaspr'],
      );
      expect(
        [for (final d in tutorials.pages) tutorials.labelOf(site, d)],
        ['kitsune_task_flow 1.0', 'kitsune_task_board 1.0'],
      );
      // Kitsune with agents, a single entry: its pages are in its own
      // sidebar, and its agent is a group inside.
      expect(current['Con agentes'], ['agents/index.md']);
      final inside = {
        for (final g in site.navOf(
          'es',
          site.current,
          at: 'agents/agents-template.md',
        ))
          g.title: [for (final d in g.pages) d.path],
      };
      expect(inside['Kitsune con agentes 0.1'], [
        'agents/index.md',
        'agents/agents-template.md',
      ]);
      expect(inside['El agente de Kitsune 0.1'], [
        'agents/agent/index.md',
        'agents/agent/method.md',
        'agents/agent/setup.md',
      ]);
      expect(current['Agentes por tecnología'], isNull);
      expect(current['Migración'], hasLength(2));
    });
  });

  group('links', () {
    test('to another page, with its anchor', () {
      expect(
        published.resolveLink('es', 'spec/05-data-flow.md', '07-rules.md#r41'),
        '/kitsune-architecture/es/spec/07-rules/#r41',
      );
      expect(
        site.resolveLink(
          'es',
          'spec/index.md',
          '../guides/adopting-kitsune.md',
        ),
        '/es/guides/adopting-kitsune/',
      );
    });

    test('Kitsune with agents in alpha: each of its pages says so', () {
      expect(site.alphaOf('agents/index.md')?.version, '0.1');
      expect(site.alphaOf('agents/agent/method.md')?.version, '0.1');
      expect(site.alphaOf('spec/index.md'), isNull);
      expect(site.alphaOf('implementations/screens/index.md'), isNull);
    });

    test('to an image, at the same path', () {
      expect(
        site.resolveLink('en', 'spec/index.md', 'images/cover.png'),
        '/en/spec/images/cover.png',
      );
    });

    test('out of the content, to GitHub', () {
      expect(
        site.resolveLink(
          'es',
          'tutorials/flutter/kitsune-task-flow/index.md',
          '../../../../../../CONTRIBUTING.md',
        ),
        '${SiteConstantConfig.repoUrl}/blob/main/CONTRIBUTING.md',
      );
    });

    test('anchors and other sites, as they are', () {
      expect(site.resolveLink('es', 'spec/x.md', '#r1'), '#r1');
      expect(
        site.resolveLink('es', 'spec/x.md', 'https://dart.dev'),
        'https://dart.dev',
      );
    });
  });

  group('rules', () {
    for (final v in site.specs) {
      test('${v.version}: R1…RN in each of its languages, each one whole', () {
        final es = outputs.rulesOf('es', v);
        // A version only in Spanish (1.0) has no rules in English.
        final en = v.isIn('en') ? outputs.rulesOf('en', v) : es;
        expect(es, isNotEmpty);
        expect(en.length, es.length);
        for (final (i, r) in es.indexed) {
          expect(r.number, i + 1);
          expect(r.title, startsWith('R${r.number} '));
          expect(en[i].number, r.number);
        }
        final file = outputs.rulesFile('es', v);
        expect(
          RegExp(r'^### R\d+ ', multiLine: true).allMatches(file).length,
          es.length,
        );
        // A rule's text ends before the next rule's anchor.
        expect(file, isNot(contains('<a id="r')));
      });
    }
  });

  group('single HTML', () {
    for (final v in site.specs) {
      for (final lang in site.languages.where(v.isIn)) {
        test(
          '${v.version} $lang: every link inside it has its target',
          () async {
            final html = await outputs.singleHtml(lang, version: v);
            final ids = {
              for (final m in RegExp(r'\bid="([^"]+)"').allMatches(html))
                m.group(1)!,
            };
            final anchors = [
              for (final m in RegExp(r'href="#([^"]+)"').allMatches(html))
                Uri.decodeComponent(m.group(1)!),
            ];
            expect(anchors, isNotEmpty);
            expect(anchors.where((a) => !ids.contains(a)), isEmpty);
            expect(html, isNot(contains('src="images/')));
          },
        );
      }
    }
  });

  group('search', () {
    test('every entry points to a page of the site', () {
      for (final lang in site.languages) {
        final routes = {
          for (final d in site.pagesOf(lang)) site.url(site.routeOfPage(d)),
        };
        final index = outputs.searchIndex(lang);
        expect(index.length, greaterThan(site.pagesOf(lang).length));
        for (final e in index) {
          final url = (e['u'] as String).split('#').first;
          expect(routes, contains(url));
        }
      }
    });
  });

  group('published as it is', () {
    test('versions.yaml, for the agents, and every skill in its zip', () async {
      final published = await site.published();
      expect(
        utf8.decode(published['versions.yaml']!),
        contains('agents_repository:'),
      );
      final skills = [
        for (final path in published.keys)
          if (path.startsWith('skills/')) path.substring('skills/'.length),
      ];
      expect(
        skills,
        containsAll([
          'kitsune/SKILL.md',
          'kitsune-screens/SKILL.md',
          'kitsune-setup/SKILL.md',
        ]),
      );
      final zip = ZipDecoder().decodeBytes(outputs.skillsZip());
      expect([
        for (final f in zip.files) f.name,
      ], containsAll([...skills, 'LICENSE']));
    });
  });

  group('the images while writing', () {
    Future<Response> get(SiteLogicShared s, String path) async => assetsApp(
      s,
      (_) => Response.notFound('next'),
    )(Request('GET', Uri.parse('http://localhost$path')));

    test('the images of the content', () async {
      for (final path in [
        '/es/spec/images/cover.png',
        '/es/spec/diagrams/data-flow.svg',
      ]) {
        final response = await get(site, path);
        expect(response.statusCode, 200, reason: path);
      }
      final svg = await get(site, '/es/spec/diagrams/data-flow.svg');
      expect(svg.headers['content-type'], 'image/svg+xml');
    });

    test('under the base, and what is not an image goes on', () async {
      final under = await get(
        published,
        '/kitsune-architecture/es/spec/images/cover.png',
      );
      expect(under.statusCode, 200);
      for (final path in [
        '/es/spec/images/missing.png',
        '/es/spec/',
        '/logo-64.png',
      ]) {
        final response = await get(site, path);
        expect(await response.readAsString(), 'next', reason: path);
      }
    });
  });

  group('llms.txt', () {
    test('lists every page of the current spec in both languages', () {
      final text = outputs.llmsTxt();
      for (final lang in site.languages) {
        for (final d in site.pagesOf(lang)) {
          if (site.versionOf(d.path)?.version != site.current.version) continue;
          expect(text, contains('site/content/$lang/${d.path}'));
        }
      }
    });
  });
}
