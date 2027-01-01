import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// A language in the menu: its code, its own name for itself, and the same
/// page in it.
class LinkLanguageTopBarDocs {
  const LinkLanguageTopBarDocs({
    required this.language,
    required this.name,
    required this.href,
    required this.active,
  });

  @decoder
  factory LinkLanguageTopBarDocs.fromJson(Map<String, Object?> json) =>
      LinkLanguageTopBarDocs(
        language: json['language']! as String,
        name: json['name']! as String,
        href: json['href']! as String,
        active: json['active']! as bool,
      );

  final String language;
  final String name;
  final String href;

  /// The language the page is in.
  final bool active;

  @encoder
  Map<String, Object?> toJson() => {
    'language': language,
    'name': name,
    'href': href,
    'active': active,
  };
}

/// The menu of the languages of the docs. It closes when the reader clicks
/// elsewhere.
@client
class LanguageMenuTopBarViewDocs extends StatefulComponent {
  const LanguageMenuTopBarViewDocs({
    required this.label,
    required this.shortLabel,
    required this.title,
    required this.links,
    super.key,
  });

  /// The name of the page's language.
  final String label;

  /// The same on a phone, where there is no room for it: `ES`.
  final String shortLabel;

  /// What the menu chooses, for who does not see it.
  final String title;
  final List<LinkLanguageTopBarDocs> links;

  @override
  State<LanguageMenuTopBarViewDocs> createState() =>
      _LanguageMenuTopBarViewDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.language-menu-top-bar-view-docs')
        .styles(raw: {'position': 'relative'}),
    css('.language-menu-top-bar-view-docs summary').styles(
      raw: {
        'cursor': 'pointer',
        'list-style': 'none',
        'padding': '0.3rem 0.6rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '6px',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css('.language-menu-top-bar-view-docs summary::-webkit-details-marker')
        .styles(raw: {'display': 'none'}),
    css('.language-menu-top-bar-view-docs summary::after')
        .styles(raw: {'content': '" ▾"'}),
    css('.language-menu-top-bar-view-docs__short')
        .styles(raw: {'display': 'none'}),
    css.media(MediaQuery.raw(StylesConstantConfig.phone), [
      css('.language-menu-top-bar-view-docs__label')
          .styles(raw: {'display': 'none'}),
      css('.language-menu-top-bar-view-docs__short')
          .styles(raw: {'display': 'inline'}),
    ]),
    css('.language-menu-top-bar-view-docs ul').styles(
      raw: {
        'position': 'absolute',
        'right': '0',
        'margin': '0.35rem 0 0',
        'padding': '0.35rem 0',
        'list-style': 'none',
        'min-width': '12rem',
        'background': StylesConstantConfig.bg,
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '8px',
        'box-shadow': '0 12px 32px rgb(0 0 0 / 0.18)',
      },
    ),
    css('.language-menu-top-bar-view-docs a').styles(
      raw: {
        'display': 'block',
        'padding': '0.35rem 0.9rem',
        'color': StylesConstantConfig.fg,
        'text-decoration': 'none',
      },
    ),
    css('.language-menu-top-bar-view-docs a:hover')
        .styles(raw: {'background': StylesConstantConfig.bgSoft}),
    css(
      '.language-menu-top-bar-view-docs a.is-active',
    ).styles(raw: {'font-weight': '650', 'color': StylesConstantConfig.accent}),
  ];
}

class _LanguageMenuTopBarViewDocsState
    extends State<LanguageMenuTopBarViewDocs> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    web.EventStreamProviders.clickEvent.forTarget(web.document).listen((e) {
      if (!_open) return;
      if (!isInsideEvent(e, '.language-menu-top-bar-view-docs')) {
        setState(() => _open = false);
      }
    });
  }

  @override
  Component build(BuildContext context) =>
      details(classes: 'language-menu-top-bar-view-docs', open: _open, [
        summary(
          attributes: {'aria-label': '${component.title}: ${component.label}'},
          events: {
            'click': (e) {
              e.preventDefault();
              setState(() => _open = !_open);
            },
          },
          [
            span(classes: 'language-menu-top-bar-view-docs__label', [
              .text(component.label),
            ]),
            span(classes: 'language-menu-top-bar-view-docs__short', [
              .text(component.shortLabel),
            ]),
          ],
        ),
        ul([
          for (final l in component.links)
            li([
              a(
                href: l.href,
                classes: l.active ? 'is-active' : null,
                attributes: {'hreflang': l.language, 'lang': l.language},
                [.text(l.name)],
              ),
            ]),
        ]),
      ]);
}
