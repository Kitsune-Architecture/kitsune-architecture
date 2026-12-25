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
class LanguageMenuSubViewTopBarDocs extends StatefulComponent {
  const LanguageMenuSubViewTopBarDocs({
    required this.label,
    required this.title,
    required this.links,
    super.key,
  });

  /// The name of the page's language.
  final String label;

  /// What the menu chooses, for who does not see it.
  final String title;
  final List<LinkLanguageTopBarDocs> links;

  @override
  State<LanguageMenuSubViewTopBarDocs> createState() =>
      _LanguageMenuSubViewTopBarDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.language-menu-sub-view-top-bar-docs')
        .styles(raw: {'position': 'relative'}),
    css('.language-menu-sub-view-top-bar-docs summary').styles(
      raw: {
        'cursor': 'pointer',
        'list-style': 'none',
        'padding': '0.3rem 0.6rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '6px',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css('.language-menu-sub-view-top-bar-docs summary::-webkit-details-marker')
        .styles(raw: {'display': 'none'}),
    css('.language-menu-sub-view-top-bar-docs summary::after')
        .styles(raw: {'content': '" ▾"'}),
    css('.language-menu-sub-view-top-bar-docs ul').styles(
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
    css('.language-menu-sub-view-top-bar-docs a').styles(
      raw: {
        'display': 'block',
        'padding': '0.35rem 0.9rem',
        'color': StylesConstantConfig.fg,
        'text-decoration': 'none',
      },
    ),
    css('.language-menu-sub-view-top-bar-docs a:hover')
        .styles(raw: {'background': StylesConstantConfig.bgSoft}),
    css(
      '.language-menu-sub-view-top-bar-docs a.is-active',
    ).styles(raw: {'font-weight': '650', 'color': StylesConstantConfig.accent}),
  ];
}

class _LanguageMenuSubViewTopBarDocsState
    extends State<LanguageMenuSubViewTopBarDocs> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    web.EventStreamProviders.clickEvent.forTarget(web.document).listen((e) {
      if (!_open) return;
      if (!isInsideEvent(e, '.language-menu-sub-view-top-bar-docs')) {
        setState(() => _open = false);
      }
    });
  }

  @override
  Component build(BuildContext context) =>
      details(classes: 'language-menu-sub-view-top-bar-docs', open: _open, [
        summary(
          attributes: {'aria-label': '${component.title}: ${component.label}'},
          events: {
            'click': (e) {
              e.preventDefault();
              setState(() => _open = !_open);
            },
          },
          [.text(component.label)],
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
