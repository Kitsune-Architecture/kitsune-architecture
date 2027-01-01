import 'package:kitsune_site/core/core.dart';
import 'package:test/test.dart';

void main() {
  test('the versions come newest first, by their numbers', () {
    expect(DocsPolicyRule.newestFirst(['2.9', '1.0', '3.0', '2.10']), [
      '3.0',
      '2.10',
      '2.9',
      '1.0',
    ]);
  });

  test('a version is the current one, a draft or archived', () {
    expect(DocsPolicyRule.statusOf('3.0', '3.0'), StatusDocsDataRule.current);
    expect(DocsPolicyRule.statusOf('3.1', '3.0'), StatusDocsDataRule.draft);
    expect(DocsPolicyRule.statusOf('2.9', '3.0'), StatusDocsDataRule.archived);
  });
}
