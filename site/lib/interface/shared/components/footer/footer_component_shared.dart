import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';

/// The last line of a page: the way to edit it on GitHub, if it has a
/// Markdown, the author and the license.
class FooterComponentShared extends StatelessComponent {
  const FooterComponentShared({
    required this.license,
    this.edit,
    this.editLabel,
    this.inside = false,
    super.key,
  });

  /// How the license is named in the page's language.
  final String license;

  /// The page's Markdown on GitHub, and how that link is named.
  final String? edit;
  final String? editLabel;

  /// Inside the footer of a home page it is a line, not another footer.
  final bool inside;

  @override
  Component build(BuildContext context) {
    final edit = this.edit;
    return (inside ? div.new : footer.new)(classes: 'footer-component-shared', [
      if (edit != null) a(href: edit, [.text(editLabel ?? edit)]),
      span([
        .text('Kitsune Architecture · © 2026 '),
        a(href: SiteConstantConfig.authorUrl, [
          .text(SiteConstantConfig.authorName),
        ]),
        .text(' · '),
        // The license is the repository's (LICENSE): the site links to it
        // instead of naming it, so it cannot say a different one.
        a(href: '${SiteConstantConfig.repoUrl}/blob/main/LICENSE', [
          .text(license),
        ]),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.footer-component-shared').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'justify-content': 'space-between',
        'gap': '0.5rem',
        'max-width': '48rem',
        'margin-top': '3rem',
        'padding-top': '1rem',
        'border-top': '1px solid ${StylesConstantConfig.line}',
        'font-size': '0.85rem',
        'color': StylesConstantConfig.fgFaint,
      },
    ),
    css('.footer-component-shared a')
        .styles(raw: {'color': StylesConstantConfig.fgSoft}),
  ];
}
