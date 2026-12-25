import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';

/// Boxes inside boxes, one per label, the outermost first: the hero and the
/// levels of the welcome page share them. With [logo], the fox sits in
/// the innermost one. With [on], that box (counted from 1) is lit and the
/// ones around it are behind.
class NestComponentHomeDocs extends StatelessComponent {
  const NestComponentHomeDocs({
    required this.labels,
    this.logo,
    this.on,
    super.key,
  });

  final List<String> labels;
  final String? logo;
  final int? on;

  Component _box(int i) {
    final level = i + 1;
    final on = this.on;
    final logo = this.logo;
    return div(
      classes: [
        'nest-component-home-docs__box',
        if (i == 0) 'nest-component-home-docs',
        if (on != null && level == on) 'is-on',
        if (on != null && level < on) 'is-past',
      ].join(' '),
      styles: Styles(raw: {'--i': '$i'}),
      [
        span(classes: 'nest-component-home-docs__label', [.text(labels[i])]),
        if (level < labels.length)
          _box(level)
        else if (logo != null)
          img(
            classes: 'nest-component-home-docs__logo',
            src: logo,
            alt: '',
            width: 96,
            height: 96,
          ),
      ],
    );
  }

  @override
  Component build(BuildContext context) => _box(0);

  @css
  static List<StyleRule> get styles => [
    css('.nest-component-home-docs__box').styles(
      raw: {
        'position': 'relative',
        'display': 'flex',
        'align-items': 'center',
        'justify-content': 'center',
        'padding': '1.55rem 0.7rem 0.7rem',
        'border':
            '2px solid color-mix(in srgb, ${StylesConstantConfig.accent} '
            'calc(30% + var(--i, 0) * 12%), ${StylesConstantConfig.line})',
        'border-radius': '18px',
        'background':
            'color-mix(in srgb, ${StylesConstantConfig.accent} '
            'calc(var(--i, 0) * 3%), ${StylesConstantConfig.bg})',
        'transition': 'border-color 0.3s, background 0.3s, box-shadow 0.3s, transform 0.3s',
      },
    ),
    css('.nest-component-home-docs__box > .nest-component-home-docs__box')
        .styles(raw: {'flex': '1 1 auto', 'align-self': 'stretch'}),
    css('.nest-component-home-docs__label').styles(
      raw: {
        'position': 'absolute',
        'top': '0.3rem',
        'left': '0.8rem',
        'font': '600 0.72rem/1.2 ${StylesConstantConfig.mono}',
        'color': StylesConstantConfig.fgFaint,
        'white-space': 'nowrap',
      },
    ),
    css('.nest-component-home-docs__logo').styles(
      raw: {
        'width': 'clamp(4.5rem, 9vw, 6.5rem)',
        'height': 'auto',
        'margin-top': '0.25rem',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
      css('.nest-component-home-docs, .nest-component-home-docs *').styles(
        raw: {'animation': 'none !important', 'transition': 'none !important'},
      ),
    ]),
  ];
}
