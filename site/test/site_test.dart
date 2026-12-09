// The site against the real docs of this repository: routes, links, rules,
// the single HTML and the search index. Run from `site/`: `dart test`.
import 'package:kitsune_site/src/extensions.dart';
import 'package:kitsune_site/src/outputs.dart';
import 'package:jaspr/dom.dart' show RawText;
import 'package:kitsune_site/src/site.dart';
import 'package:kitsune_site/src/welcome.dart';
import 'package:test/test.dart';

void main() {
  final site = Site.load(root: '..', base: '/');
  final published = Site.load(root: '..', base: '/kitsune-architecture');

  group('routes', () {
    test('a file is a folder; an index is its folder', () {
      expect(routeOf('es', 'spec/07-rules.md'), '/es/spec/07-rules/');
      expect(routeOf('es', 'spec/index.md'), '/es/spec/');
      expect(routeOf('en', 'archive/2.0/index.md'), '/en/archive/2.0/');
      expect(
        routeOf('en', 'migration/v2.0-to-v2.1.md'),
        '/en/migration/v2.0-to-v2.1/',
      );
    });

    test('the base goes in front of every route', () {
      expect(published.base, '/kitsune-architecture/');
      expect(published.url('/es/spec/'), '/kitsune-architecture/es/spec/');
    });

    test('in a folder: its index, its files, then its folders', () {
      final flutter = site
          .navOf('es', site.current)
          .firstWhere((g) => g.pages.any((d) => d.area == 'implementations'))
          .pages
          .map((d) => d.path)
          .toList();
      expect(flutter.first, 'implementations/flutter/kitsune-flutter.md');
      expect(flutter[1], 'implementations/flutter/guide/index.md');
    });
  });

  group('links', () {
    test('to another page, with its anchor', () {
      expect(
        resolveLink(published, 'es', 'spec/05-data-flow.md', '07-rules.md#r41'),
        '/kitsune-architecture/es/spec/07-rules/#r41',
      );
      expect(
        resolveLink(
          site,
          'es',
          'spec/index.md',
          '../guides/adopting-kitsune.md',
        ),
        '/es/guides/adopting-kitsune/',
      );
    });

    test('to an image, at the same path', () {
      expect(
        resolveLink(site, 'en', 'spec/index.md', 'images/cover.png'),
        '/en/spec/images/cover.png',
      );
    });

    test('out of docs/, to GitHub', () {
      expect(
        resolveLink(
          site,
          'es',
          'implementations/flutter/guide/index.md',
          '../../../../../CONTRIBUTING.md',
        ),
        '$repoUrl/blob/main/CONTRIBUTING.md',
      );
    });

    test('anchors and other sites, as they are', () {
      expect(resolveLink(site, 'es', 'spec/x.md', '#r1'), '#r1');
      expect(
        resolveLink(site, 'es', 'spec/x.md', 'https://dart.dev'),
        'https://dart.dev',
      );
    });
  });

  group('rules', () {
    final outputs = Outputs(site, 'unused');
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
    final outputs = Outputs(site, 'unused');
    for (final v in site.specs) {
      for (final lang in Site.languages.where(v.isIn)) {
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
      final outputs = Outputs(site, 'unused');
      for (final lang in Site.languages) {
        final routes = {for (final d in site.pagesOf(lang)) site.url(d.route)};
        final index = outputs.searchIndex(lang);
        expect(index.length, greaterThan(site.pagesOf(lang).length));
        for (final e in index) {
          final url = (e['u'] as String).split('#').first;
          expect(routes, contains(url));
        }
      }
    });
  });

  group('llms.txt', () {
    test('lists every page of the current spec in both languages', () {
      final text = Outputs(site, 'unused').llmsTxt();
      for (final lang in Site.languages) {
        for (final d in site.pagesOf(lang)) {
          if (site.versionOf(d.path)?.version != site.current.version) continue;
          expect(text, contains('docs/$lang/${d.path}'));
        }
      }
    });
  });

  group('welcome', () {
    String html(String lang) => (welcome(site, lang) as RawText).text;

    test('both languages have the same shape', () {
      // The same elements in the same order: only the words change.
      List<String> shape(String lang) => [
        for (final m in RegExp(r'</?[a-z0-9]+').allMatches(html(lang))) m[0]!,
      ];
      expect(shape('en'), shape('es'));
      for (final lang in Site.languages) {
        final h = html(lang);
        expect(RegExp('role="tab"').allMatches(h), hasLength(6));
        // The journey: eleven steps, and a button for each part and the overview.
        expect(RegExp('<li data-scene').allMatches(h), hasLength(11));
        expect(RegExp(' data-step=').allMatches(h), hasLength(4));
      }
    });

    test('every link goes to a page of the site or an anchor', () {
      for (final lang in Site.languages) {
        final routes = {for (final d in site.pagesOf(lang)) site.url(d.route)};
        for (final m in RegExp(r'href="([^"]+)"').allMatches(html(lang))) {
          final href = m[1]!;
          if (href.startsWith('#')) {
            expect(html(lang), contains('id="${href.substring(1)}"'));
          } else {
            expect(routes, contains(href));
          }
        }
      }
    });
  });
}
