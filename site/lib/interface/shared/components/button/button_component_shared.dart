import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';

/// A round button: a link with [href], a button with [onPressed]. The
/// [main] one is filled with the accent.
class ButtonComponentShared extends StatelessComponent {
  const ButtonComponentShared({
    required this.children,
    this.href,
    this.onPressed,
    this.main = false,
    this.label,
    super.key,
  });

  final List<Component> children;
  final String? href;
  final void Function()? onPressed;
  final bool main;

  /// What a screen reader says, when the button only shows a sign.
  final String? label;

  @override
  Component build(BuildContext context) {
    final classes = 'button-component-shared${main ? ' is-main' : ''}';
    final href = this.href;
    if (href != null) return a(href: href, classes: classes, children);
    return button(
      type: ButtonType.button,
      classes: classes,
      attributes: {'aria-label': ?label},
      onClick: onPressed,
      children,
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.button-component-shared').styles(
      raw: {
        'display': 'inline-flex',
        'align-items': 'center',
        'justify-content': 'center',
        'gap': '0.4rem',
        'min-height': '2.75rem',
        'padding': '0.55rem 1.2rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '999px',
        'background': StylesConstantConfig.bg,
        'color': StylesConstantConfig.fg,
        'font': 'inherit',
        'font-weight': '600',
        'text-decoration': 'none',
        'cursor': 'pointer',
        'transition': 'transform 0.15s, box-shadow 0.15s, background 0.15s',
      },
    ),
    css('.button-component-shared:hover').styles(
      raw: {
        'transform': 'translateY(-1px)',
        'box-shadow': '0 6px 18px rgb(0 0 0 / 0.08)',
      },
    ),
    css('.button-component-shared.is-main').styles(
      raw: {
        'background': StylesConstantConfig.accent,
        'border-color': StylesConstantConfig.accent,
        'color': '#fff',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.darkScheme), [
      css('.button-component-shared.is-main')
          .styles(raw: {'color': StylesConstantConfig.onAccentDark}),
    ]),
    css('.button-component-shared:focus-visible').styles(
      raw: {
        'outline':
            '3px solid color-mix(in srgb, ${StylesConstantConfig.accent} 55%, transparent)',
        'outline-offset': '2px',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
      css('.button-component-shared')
          .styles(raw: {'transition': 'none !important'}),
    ]),
  ];
}
