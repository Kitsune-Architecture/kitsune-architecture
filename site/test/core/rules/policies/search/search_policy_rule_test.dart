// How the site searches its index (R41), tested directly, without doubles.
import 'package:kitsune_site/core/core.dart';
import 'package:test/test.dart';

SearchDataRule entry(
  String section, {
  String page = 'Page',
  String text = '',
  String? version,
}) => SearchDataRule.fromParts(
  page: page,
  section: section,
  text: text,
  url: '/${section.hashCode}',
  version: version,
);

List<String> sections(FoundSearchDataRule found) => [
  for (final e in found.entries) e.section,
];

void main() {
  group('SearchPolicyRule', () {
    test('compares without accents or case', () {
      final index = [entry('Versión actual')];
      expect(sections(SearchPolicyRule.find(index, 'VERSION')), [
        'Versión actual',
      ]);
      expect(SearchDataRule.folded('Núcleo Ñ'), 'nucleo n');
    });

    test('words of one or two letters only count when they are alone', () {
      expect(SearchPolicyRule.termsOf('la regla de oro'), ['regla', 'oro']);
      expect(SearchPolicyRule.termsOf('de la'), ['de', 'la']);
      expect(SearchPolicyRule.termsOf('r4 de'), ['r4']);
    });

    test('every word has to be found', () {
      final index = [entry('Consumer rule'), entry('Consumer')];
      expect(sections(SearchPolicyRule.find(index, 'consumer rule')), [
        'Consumer rule',
      ]);
    });

    test("the section's title counts most, then the page, then the text", () {
      final index = [
        entry('Other', text: 'policy'),
        entry('Other', page: 'Policy'),
        entry('Policy'),
      ];
      expect(
        [
          for (final e in SearchPolicyRule.find(index, 'policy').entries)
            '${e.page}/${e.text}',
        ],
        ['Page/', 'Policy/', 'Page/policy'],
      );
    });

    test("a rule's id goes straight to the rule", () {
      final index = [
        entry('Why R41 exists', text: 'R41 R41'),
        entry('R41 · Pure business logic lives in policy rules'),
      ];
      expect(
        SearchPolicyRule.find(index, 'R41').entries.first.section,
        startsWith('R41 ·'),
      );
    });

    test('equal scores keep the order of the index', () {
      final index = [entry('Data b'), entry('Data a'), entry('Data c')];
      expect(sections(SearchPolicyRule.find(index, 'data')), [
        'Data b',
        'Data a',
        'Data c',
      ]);
    });

    test('only the version being read, and what is not versioned', () {
      final index = [
        entry('Rules 2.0', version: '2.0'),
        entry('Rules 2.1', version: '2.1'),
        entry('Rules guide'),
      ];
      expect(sections(SearchPolicyRule.find(index, 'rules', spec: '2.1')), [
        'Rules 2.1',
        'Rules guide',
      ]);
      expect(SearchPolicyRule.find(index, 'rules').entries, hasLength(3));
    });

    test('at most twelve entries', () {
      final index = [for (var i = 0; i < 20; i++) entry('Layer $i')];
      expect(
        SearchPolicyRule.find(index, 'layer').entries,
        hasLength(SearchPolicyRule.maxResults),
      );
    });

    test('nothing to look for finds nothing', () {
      final found = SearchPolicyRule.find([entry('Layer')], '   ');
      expect(found.entries, isEmpty);
      expect(found.terms, isEmpty);
    });

    test('it answers with the words it looked for, to mark them', () {
      final found = SearchPolicyRule.find([entry('Núcleo')], 'Núcleo');
      expect(found.terms, ['nucleo']);
    });
  });
}
