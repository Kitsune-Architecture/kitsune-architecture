import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// A version of the spec in the menu: its number, where it stands, and the
/// same page in it.
class LinkVersionTopBarDocs {
  const LinkVersionTopBarDocs({
    required this.version,
    required this.status,
    required this.href,
    required this.active,
  });

  @decoder
  factory LinkVersionTopBarDocs.fromJson(Map<String, Object?> json) =>
      LinkVersionTopBarDocs(
        version: json['version']! as String,
        status: json['status']! as String,
        href: json['href']! as String,
        active: json['active']! as bool,
      );

  final String version;

  /// Where it stands, in the page's language: `actual`, `archived`…
  final String status;
  final String href;

  /// The version the page is in.
  final bool active;

  @encoder
  Map<String, Object?> toJson() => {
    'version': version,
    'status': status,
    'href': href,
    'active': active,
  };
}

/// The menu of the versions of the spec. It closes when the reader clicks
/// elsewhere.
@client
class VersionMenuTopBarViewDocs extends StatefulComponent {
  const VersionMenuTopBarViewDocs({
    required this.label,
    required this.shortLabel,
    required this.links,
    super.key,
  });

  /// `Versión 3.0`.
  final String label;

  /// The same on a phone, where there is no room for it: `3.0`.
  final String shortLabel;
  final List<LinkVersionTopBarDocs> links;

  @override
  State<VersionMenuTopBarViewDocs> createState() =>
      _VersionMenuTopBarViewDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.version-menu-top-bar-view-docs')
        .styles(raw: {'position': 'relative'}),
    css('.version-menu-top-bar-view-docs summary').styles(
      raw: {
        'cursor': 'pointer',
        'list-style': 'none',
        'padding': '0.3rem 0.6rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '6px',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css('.version-menu-top-bar-view-docs summary::-webkit-details-marker')
        .styles(raw: {'display': 'none'}),
    css('.version-menu-top-bar-view-docs summary::after')
        .styles(raw: {'content': '" ▾"'}),
    css('.version-menu-top-bar-view-docs__short')
        .styles(raw: {'display': 'none'}),
    css.media(MediaQuery.raw(StylesConstantConfig.phone), [
      css('.version-menu-top-bar-view-docs__label')
          .styles(raw: {'display': 'none'}),
      css('.version-menu-top-bar-view-docs__short')
          .styles(raw: {'display': 'inline'}),
    ]),
    css('.version-menu-top-bar-view-docs ul').styles(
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
    css('.version-menu-top-bar-view-docs a').styles(
      raw: {
        'display': 'block',
        'padding': '0.35rem 0.9rem',
        'color': StylesConstantConfig.fg,
        'text-decoration': 'none',
      },
    ),
    css('.version-menu-top-bar-view-docs a:hover')
        .styles(raw: {'background': StylesConstantConfig.bgSoft}),
    css(
      '.version-menu-top-bar-view-docs a.is-active',
    ).styles(raw: {'font-weight': '650', 'color': StylesConstantConfig.accent}),
    css(
      '.version-menu-top-bar-view-docs .version-menu-top-bar-view-docs__status',
    ).styles(
      raw: {'color': StylesConstantConfig.fgFaint, 'font-weight': '400'},
    ),
  ];
}

class _VersionMenuTopBarViewDocsState extends State<VersionMenuTopBarViewDocs> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    web.EventStreamProviders.clickEvent.forTarget(web.document).listen((e) {
      if (!_open) return;
      if (!isInsideEvent(e, '.version-menu-top-bar-view-docs')) {
        setState(() => _open = false);
      }
    });
  }

  @override
  Component build(BuildContext context) =>
      details(classes: 'version-menu-top-bar-view-docs', open: _open, [
        summary(
          attributes: {'aria-label': component.label},
          events: {
            'click': (e) {
              e.preventDefault();
              setState(() => _open = !_open);
            },
          },
          [
            span(classes: 'version-menu-top-bar-view-docs__label', [
              .text(component.label),
            ]),
            span(classes: 'version-menu-top-bar-view-docs__short', [
              .text(component.shortLabel),
            ]),
          ],
        ),
        ul([
          for (final l in component.links)
            li([
              a(href: l.href, classes: l.active ? 'is-active' : null, [
                .text(l.version),
                span(classes: 'version-menu-top-bar-view-docs__status', [
                  .text(' · ${l.status}'),
                ]),
              ]),
            ]),
        ]),
      ]);
}
