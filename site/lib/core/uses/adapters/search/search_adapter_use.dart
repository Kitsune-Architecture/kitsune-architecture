import 'package:kitsune_site/core/rules/rules_core.dart';
import 'package:kitsune_site/core/uses/origins/origins_uses.dart';

/// From the search index as the site serves it to its data rules: the
/// firewall (R31). A field that is missing or of another type is left
/// empty.
class SearchAdapterUse {
  const SearchAdapterUse._();

  static List<SearchDataRule> toDataRules(SearchOriginUse origin) => [
    for (final e in origin.entries)
      SearchDataRule.fromParts(
        page: _text(e['p']),
        section: _text(e['s']),
        text: _text(e['t']),
        url: _text(e['u']),
        version: e['v'] is String ? e['v']! as String : null,
      ),
  ];

  static String _text(Object? value) => value is String ? value : '';
}
