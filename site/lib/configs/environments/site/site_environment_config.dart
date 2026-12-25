/// Where the site is built and published, from the environment it is built
/// with (§4.2), read with what the language gives and without importing
/// anything, so it compiles in both environments: the working folder, from
/// `Uri.base`, and two definitions of compilation (`jaspr build
/// --dart-define=…`, `dart run -D…`).
abstract final class SiteEnvironmentConfig {
  /// The root of the repository: the folder that holds `site/`, from where
  /// the site is built.
  static String get root => Uri.base.resolve('..').toFilePath();

  /// The path the site is served under, starting and ending with `/`: `/`
  /// locally, `/kitsune-architecture/` on GitHub Pages
  /// (`KITSUNE_SITE_BASE`).
  static String get base =>
      normalizedBase(const String.fromEnvironment('KITSUNE_SITE_BASE'));

  /// Its full address, ending in `/`, for the files read away from the site
  /// (`KITSUNE_SITE_URL`), or `null`.
  static String? get url {
    const u = String.fromEnvironment('KITSUNE_SITE_URL');
    if (u.isEmpty) return null;
    return u.endsWith('/') ? u : '$u/';
  }

  static String normalizedBase(String base) {
    var b = base;
    if (!b.startsWith('/')) b = '/$b';
    if (!b.endsWith('/')) b = '$b/';
    return b;
  }
}
