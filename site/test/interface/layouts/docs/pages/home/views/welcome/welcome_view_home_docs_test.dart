// The welcome of the home page, rendered in each language. It tests that
// one view, so it imports it in white box; the rest only by its barrels
// (§8.2).
import 'dart:convert';

import 'package:jaspr/server.dart' show Jaspr, renderComponent;
import 'package:kitsune_site/interface/interface.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/welcome_view_home_docs.dart';
import 'package:test/test.dart';

Future<void> main() async {
  final site = await SiteLogicShared.load(base: '/');
  group('welcome', () {
    final rendered = <String, String>{};
    setUpAll(() async {
      Jaspr.initializeApp();
      for (final lang in site.languages) {
        final r = await renderComponent(
          WelcomeViewHomeDocs(site: site, lang: lang),
          standalone: true,
        );
        rendered[lang] = utf8.decode(r.body);
      }
    });
    String html(String lang) => rendered[lang]!;

    test('both languages have the same shape', () {
      // The same elements in the same order: only the words change.
      List<String> shape(String lang) => [
        for (final m in RegExp(r'</?[a-z0-9]+').allMatches(html(lang))) m[0]!,
      ];
      expect(shape('en'), shape('es'));
      for (final lang in site.languages) {
        final h = html(lang);
        // The forms of a project: an app, a server and a terminal.
        expect(RegExp('role="tab"').allMatches(h), hasLength(3));
        // The journey: thirteen steps, and a button for each part and the
        // overview.
        String inside(String part, String end) {
          final at = h.indexOf('class="journey-map-component-shared__$part"');
          return h.substring(at, h.indexOf(end, at));
        }

        expect(
          RegExp('<li').allMatches(inside('steps', '</ol>')),
          hasLength(13),
        );
        expect(
          RegExp('<button').allMatches(inside('scenes', '</div>')),
          hasLength(4),
        );
      }
    });

    test('every link goes to a page of the site or an anchor', () {
      for (final lang in site.languages) {
        final routes = {
          for (final d in site.pagesOf(lang)) site.url(site.routeOfPage(d)),
        };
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
