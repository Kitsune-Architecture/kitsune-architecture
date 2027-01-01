import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/layouts/docs/logic/logic_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// The menu of the theme: the one of the system, light or dark. It closes
/// when the reader chooses or clicks elsewhere.
@client
class ThemeMenuTopBarViewDocs extends StatefulComponent {
  const ThemeMenuTopBarViewDocs({
    required this.title,
    required this.system,
    required this.light,
    required this.dark,
    super.key,
  });

  /// What the menu chooses, for who does not see it.
  final String title;

  /// The name of each theme.
  final String system;
  final String light;
  final String dark;

  @override
  State<ThemeMenuTopBarViewDocs> createState() =>
      _ThemeMenuTopBarViewDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.theme-menu-top-bar-view-docs').styles(raw: {'position': 'relative'}),
    css('.theme-menu-top-bar-view-docs summary').styles(
      raw: {
        'cursor': 'pointer',
        'list-style': 'none',
        'display': 'flex',
        'align-items': 'center',
        'padding': '0.3rem 0.5rem',
        'min-height': '1.65em',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '6px',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css('.theme-menu-top-bar-view-docs summary::-webkit-details-marker')
        .styles(raw: {'display': 'none'}),
    css('.theme-menu-top-bar-view-docs ul').styles(
      raw: {
        'position': 'absolute',
        'right': '0',
        'margin': '0.35rem 0 0',
        'padding': '0.35rem 0',
        'list-style': 'none',
        'min-width': '10rem',
        'background': StylesConstantConfig.bg,
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '8px',
        'box-shadow': '0 12px 32px rgb(0 0 0 / 0.18)',
      },
    ),
    css('.theme-menu-top-bar-view-docs button').styles(
      raw: {
        'display': 'flex',
        'align-items': 'center',
        'gap': '0.6rem',
        'width': '100%',
        'padding': '0.35rem 0.9rem',
        'font': 'inherit',
        'text-align': 'left',
        'color': StylesConstantConfig.fg,
        'background': 'none',
        'border': '0',
        'cursor': 'pointer',
      },
    ),
    css('.theme-menu-top-bar-view-docs button:hover')
        .styles(raw: {'background': StylesConstantConfig.bgSoft}),
    css(
      '.theme-menu-top-bar-view-docs button.is-active',
    ).styles(raw: {'font-weight': '650', 'color': StylesConstantConfig.accent}),
    // The icon of the theme chosen, by what `html` says: with the state of
    // the piece, each page would show the one of the system for an instant.
    css('.theme-menu-top-bar-view-docs__chosen')
        .styles(raw: {'display': 'none'}),
    css(
      '.theme-menu-top-bar-view-docs__chosen.is-light:is([data-theme="light"] *)',
    ).styles(raw: {'display': 'flex'}),
    css(
      '.theme-menu-top-bar-view-docs__chosen.is-dark:is([data-theme="dark"] *)',
    ).styles(raw: {'display': 'flex'}),
    css(
      '.theme-menu-top-bar-view-docs__chosen.is-system'
      ':not([data-theme="light"] *):not([data-theme="dark"] *)',
    ).styles(raw: {'display': 'flex'}),
    css('.theme-menu-top-bar-view-docs svg').styles(
      raw: {
        'width': '1.1rem',
        'height': '1.1rem',
        'fill': 'none',
        'stroke': 'currentColor',
        'stroke-width': '2',
        'stroke-linecap': 'round',
        'stroke-linejoin': 'round',
      },
    ),
  ];
}

class _ThemeMenuTopBarViewDocsState extends State<ThemeMenuTopBarViewDocs> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    web.EventStreamProviders.clickEvent.forTarget(web.document).listen((e) {
      if (!_open) return;
      if (!isInsideEvent(e, '.theme-menu-top-bar-view-docs')) {
        setState(() => _open = false);
      }
    });
    // After the first build, which has to be the one that was generated.
    context.binding.addPostFrameCallback(
      () => context.read(themeLogicDocsProvider.notifier).load(),
    );
  }

  @override
  Component build(BuildContext context) {
    final (:theme) = context.watch(themeLogicDocsProvider);
    return details(classes: 'theme-menu-top-bar-view-docs', open: _open, [
      summary(
        attributes: {'aria-label': '${component.title}: ${_nameOf(theme)}'},
        events: {
          'click': (e) {
            e.preventDefault();
            setState(() => _open = !_open);
          },
        },
        // The three of them: the styles show the one of the page, which knows
        // its theme before the code of the site has loaded.
        [
          for (final t in ThemeDataRule.values)
            span(classes: 'theme-menu-top-bar-view-docs__chosen is-${t.name}', [
              _iconPartView(t),
            ]),
        ],
      ),
      ul([
        for (final t in ThemeDataRule.values)
          li([
            button(
              classes: t == theme ? 'is-active' : null,
              attributes: {'aria-pressed': '${t == theme}'},
              onClick: () => _choose(t),
              [_iconPartView(t), .text(_nameOf(t))],
            ),
          ]),
      ]),
    ]);
  }

  void _choose(ThemeDataRule theme) {
    context.read(themeLogicDocsProvider.notifier).choose(theme);
    // The same attribute the page takes before it is drawn (`DocsLayout`).
    web.document.documentElement?.setAttribute('data-theme', theme.name);
    setState(() => _open = false);
  }

  String _nameOf(ThemeDataRule theme) => switch (theme) {
    ThemeDataRule.system => component.system,
    ThemeDataRule.light => component.light,
    ThemeDataRule.dark => component.dark,
  };

  /// A screen, a sun or a moon.
  Component _iconPartView(ThemeDataRule theme) => svg(
    viewBox: '0 0 24 24',
    attributes: {'aria-hidden': 'true'},
    [
      path(
        d: switch (theme) {
          ThemeDataRule.system => 'M3 4h18v12H3zM8 20h8M12 16v4',
          ThemeDataRule.light =>
            'M12 8a4 4 0 1 0 0 8a4 4 0 0 0 0-8M12 2v2M12 20v2M2 12h2M20 12h2'
                'M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4',
          ThemeDataRule.dark => 'M21 13A9 9 0 1 1 11 3a7 7 0 0 0 10 10z',
        },
        [],
      ),
    ],
  );
}
