/// The constants of the site.
abstract final class SiteConstantConfig {
  /// Who writes and maintains Kitsune, and their profile on GitHub.
  static const authorName = 'Diego Moreano Merino (UTOQINGAPP)';
  static const authorUrl = 'https://github.com/UTOQINGAPP';

  /// The repository on GitHub. Links that leave the content go to it.
  static const repoUrl =
      'https://github.com/Kitsune-Architecture/kitsune-architecture';

  /// Where the content is in the repository, for the links to it on GitHub.
  static const contentFolder = 'site/content';

  /// The language the root of the site opens in. The top bar changes it.
  static const defaultLanguage = 'en';

  /// Where `jaspr build` writes the site, from `site/`.
  static const buildFolder = 'build/jaspr';
}
