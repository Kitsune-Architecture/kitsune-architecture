import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';

/// A rounded tab, filled with the accent when it is the one [on]. As a tab
/// of a `tablist` it carries its [id] and the panel it [controls]; without
/// them it is a button that stays pressed.
class TabComponentShared extends StatelessComponent {
  const TabComponentShared({
    required this.children,
    required this.on,
    required this.onPressed,
    this.id,
    this.controls,
    super.key,
  });

  final List<Component> children;
  final bool on;
  final void Function() onPressed;
  final String? id;
  final String? controls;

  @override
  Component build(BuildContext context) {
    final controls = this.controls;
    return button(
      type: ButtonType.button,
      id: id,
      classes: 'tab-component-shared',
      attributes: controls == null
          ? {'aria-pressed': '$on'}
          : {
              'role': 'tab',
              'aria-controls': controls,
              'aria-selected': '$on',
              'tabindex': on ? '0' : '-1',
            },
      onClick: onPressed,
      children,
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.tab-component-shared').styles(
      raw: {
        'display': 'inline-flex',
        'align-items': 'center',
        'gap': '0.35rem',
        'min-height': '2.5rem',
        'padding': '0.35rem 0.8rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '999px',
        'background': StylesConstantConfig.bgSoft,
        'color': StylesConstantConfig.fgSoft,
        'font': 'inherit',
        'font-size': '0.9rem',
        'cursor': 'pointer',
      },
    ),
    css(
      '.tab-component-shared[aria-selected="true"], '
      '.tab-component-shared[aria-pressed="true"]',
    ).styles(
      raw: {
        'background': StylesConstantConfig.accent,
        'border-color': StylesConstantConfig.accent,
        'color': '#fff',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.darkScheme), [
      css(
        '.tab-component-shared[aria-selected="true"], '
        '.tab-component-shared[aria-pressed="true"]',
      ).styles(raw: {'color': StylesConstantConfig.onAccentDark}),
    ]),
    css('.tab-component-shared:focus-visible').styles(
      raw: {
        'outline':
            '3px solid color-mix(in srgb, ${StylesConstantConfig.accent} 55%, transparent)',
        'outline-offset': '2px',
      },
    ),
  ];
}
