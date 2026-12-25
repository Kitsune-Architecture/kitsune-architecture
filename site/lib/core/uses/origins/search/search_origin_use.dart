import 'dart:convert';

/// The search index as the site serves it (`<lang>/search.json`): a JSON
/// list of entries with short keys (R31: the origin can know its source).
final class SearchOriginUse {
  const SearchOriginUse({required this.entries});

  factory SearchOriginUse.fromJson(String text) => SearchOriginUse(
    entries: (jsonDecode(text) as List<Object?>)
        .whereType<Map<String, Object?>>()
        .toList(),
  );

  /// Each entry as it came: `p` page, `s` section, `t` text, `u` URL, `v`
  /// version.
  final List<Map<String, Object?>> entries;
}
