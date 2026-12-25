import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/layouts/docs/logic/logic_docs.dart';

/// The button that opens the sidebar on a narrow screen.
@client
class MenuSubViewTopBarDocs extends StatelessComponent {
  const MenuSubViewTopBarDocs({required this.label, super.key});

  /// What a screen reader says it is.
  final String label;

  @override
  Component build(BuildContext context) {
    final open = context.watch(menuLogicDocsProvider);
    return button(
      classes: 'menu-sub-view-top-bar-docs',
      attributes: {
        'aria-label': label,
        'aria-controls': 'sidebar',
        'aria-expanded': '$open',
      },
      onClick: () => context.read(menuLogicDocsProvider.notifier).toggle(),
      [.text('☰')],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.menu-sub-view-top-bar-docs').styles(
      raw: {
        'display': 'none',
        'font-size': '1.25rem',
        'background': 'none',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '6px',
        'color': StylesConstantConfig.fg,
        'width': '2.25rem',
        'height': '2.25rem',
        'cursor': 'pointer',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.menu-sub-view-top-bar-docs').styles(raw: {'display': 'block'}),
    ]),
  ];
}
