import 'package:jaspr/dom.dart';
import 'package:kitsune_site/configs/configs.dart';

/// The rules of the whole site: the colours, light or dark, of the reader's
/// system or of the theme the reader chose (`data-theme` in `html`); the
/// reset; `html` and `body`; and the links.
@css
List<StyleRule> get stylesApp => [
  css(
    ':root',
  ).styles(raw: {'color-scheme': 'light dark', ...StylesConstantConfig.light}),
  css.media(MediaQuery.raw(StylesConstantConfig.darkScheme), [
    css(':root:not([data-theme="light"])')
        .styles(raw: StylesConstantConfig.dark),
  ]),
  css(':root[data-theme="light"]').styles(raw: {'color-scheme': 'light'}),
  css(':root[data-theme="dark"]')
      .styles(raw: {'color-scheme': 'dark', ...StylesConstantConfig.dark}),
  css('*').styles(raw: {'box-sizing': 'border-box'}),
  css('html').styles(
    raw: {'scroll-padding-top': 'calc(${StylesConstantConfig.topbar} + 1rem)'},
  ),
  css('body').styles(
    raw: {
      'margin': '0',
      'font': '16px/1.65 ${StylesConstantConfig.sans}',
      'color': StylesConstantConfig.fg,
      'background': StylesConstantConfig.bg,
      '-webkit-text-size-adjust': '100%',
    },
  ),
  css('a').styles(
    raw: {
      'color': StylesConstantConfig.accent,
      'text-underline-offset': '0.15em',
    },
  ),
  css('a:hover').styles(raw: {'text-decoration-thickness': '2px'}),
];
