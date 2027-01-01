import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// The footer of the home of a language: the fox and what Kitsune is, the
/// columns of its Markdown (one per heading), and the license.
class HomeFooterViewHomeDocs extends StatelessComponent {
  const HomeFooterViewHomeDocs({
    required this.site,
    required this.lang,
    required this.child,
    super.key,
  });

  final SiteLogicShared site;
  final String lang;
  final Component child;

  @override
  Component build(BuildContext context) =>
      footer(classes: 'home-footer-view-home-docs', [
        div(classes: 'home-footer-view-home-docs__inner', [
          div(classes: 'home-footer-view-home-docs__brand', [
            img(src: site.url('logo-64.png'), alt: '', width: 48, height: 48),
            p(classes: 'home-footer-view-home-docs__name', [
              .text('Kitsune Architecture'),
            ]),
            p([.text(texts[lang]!['tagline']!)]),
          ]),
          ContentComponentShared(
            child: child,
            classes: 'home-footer-view-home-docs__links',
            article: false,
          ),
        ]),
        FooterComponentShared(license: texts[lang]!['license']!, inside: true),
      ]);

  @css
  static List<StyleRule> get styles => [
    css('.home-footer-view-home-docs').styles(
      raw: {
        'margin': '2rem calc(50% - 50vw) 0',
        'padding': '3rem max(1.5rem, calc(50vw - 35rem)) 1.25rem',
        'background': StylesConstantConfig.bgSoft,
        'border-top': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.home-footer-view-home-docs__inner').styles(
      raw: {
        'display': 'grid',
        'grid-template-columns': 'minmax(0, 15rem) minmax(0, 1fr)',
        'gap': '2rem 3.5rem',
      },
    ),
    css('.home-footer-view-home-docs__brand p').styles(
      raw: {
        'margin': '0.5rem 0 0',
        'color': StylesConstantConfig.fgSoft,
        'font-size': '0.92rem',
      },
    ),
    css('.home-footer-view-home-docs__brand .home-footer-view-home-docs__name')
        .styles(
          raw: {
            'color': StylesConstantConfig.fg,
            'font-weight': '700',
            'font-size': '1.05rem',
          },
        ),
    css(
      '.home-footer-view-home-docs .home-footer-view-home-docs__links > .content',
    ).styles(
      raw: {
        'display': 'grid',
        'grid-auto-flow': 'column',
        'grid-template-rows': 'auto 1fr',
        'grid-auto-columns': 'minmax(0, 1fr)',
        'gap': '0 2rem',
      },
    ),
    css('.home-footer-view-home-docs .home-footer-view-home-docs__links')
        .styles(
          raw: {
            'max-width': 'none',
            'margin': '0 !important',
            'font-size': '0.92rem',
          },
        ),
    css('.home-footer-view-home-docs .home-footer-view-home-docs__links h2')
        .styles(
          raw: {
            'margin': '0 0 0.6rem',
            'padding': '0',
            'border': '0',
            'font-size': '0.78rem',
            'letter-spacing': '0.08em',
            'text-transform': 'uppercase',
            'color': StylesConstantConfig.fgFaint,
          },
        ),
    css('.home-footer-view-home-docs .home-footer-view-home-docs__links ul')
        .styles(raw: {'margin': '0', 'padding': '0', 'list-style': 'none'}),
    css('.home-footer-view-home-docs .home-footer-view-home-docs__links li')
        .styles(
          raw: {'margin': '0 0 0.55rem', 'color': StylesConstantConfig.fgSoft},
        ),
    css('.home-footer-view-home-docs .home-footer-view-home-docs__links a')
        .styles(raw: {'font-weight': '600'}),
    css('.home-footer-view-home-docs .footer-component-shared')
        .styles(raw: {'max-width': 'none', 'margin-top': '2.5rem'}),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.home-footer-view-home-docs__inner')
          .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
      css(
        '.home-footer-view-home-docs .home-footer-view-home-docs__links > .content',
      ).styles(raw: {'display': 'block'}),
      css('.home-footer-view-home-docs .home-footer-view-home-docs__links h2')
          .styles(raw: {'margin-top': '1.5rem'}),
    ]),
  ];
}
