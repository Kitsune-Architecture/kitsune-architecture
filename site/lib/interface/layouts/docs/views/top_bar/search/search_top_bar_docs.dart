import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/layouts/docs/logic/logic_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// The search box. The first time the reader uses it, it asks its logic for
/// the search index of its language, and shows the best twelve sections as
/// they type. `/` takes the reader to it from anywhere in the page.
@client
class SearchTopBarDocs extends StatefulComponent {
  const SearchTopBarDocs({
    required this.base,
    required this.lang,
    required this.placeholder,
    required this.label,
    required this.noResults,
    required this.unavailable,
    this.spec,
    super.key,
  });

  /// Where the site is served: `/` or `/kitsune-architecture/`.
  final String base;
  final String lang;

  /// The version of the spec being read: only its sections are found, and
  /// the pages that are not versioned.
  final String? spec;
  final String placeholder;
  final String label;
  final String noResults;

  /// What it says when the index could not be loaded.
  final String unavailable;

  @override
  State<SearchTopBarDocs> createState() => _SearchTopBarDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.search-top-bar-docs').styles(
      raw: {
        'position': 'relative',
        'flex': '1',
        'max-width': '26rem',
        'margin-left': 'auto',
      },
    ),
    css('.search-top-bar-docs input').styles(
      raw: {
        'width': '100%',
        'font': 'inherit',
        'font-size': '0.9rem',
        'padding': '0.4rem 0.75rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '8px',
        'background': StylesConstantConfig.bgSoft,
        'color': StylesConstantConfig.fg,
      },
    ),
    css('.search-top-bar-docs input:focus').styles(
      raw: {
        'outline': '2px solid ${StylesConstantConfig.accent}',
        'outline-offset': '-1px',
      },
    ),
    css('.search-top-bar-docs__results').styles(
      raw: {
        'display': 'none',
        'position': 'absolute',
        'top': 'calc(100% + 0.35rem)',
        'left': '0',
        'right': '0',
        'max-height': '70vh',
        'overflow': 'auto',
        'background': StylesConstantConfig.bg,
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '8px',
        'box-shadow': '0 12px 32px rgb(0 0 0 / 0.18)',
      },
    ),
    css('.search-top-bar-docs__results.is-open')
        .styles(raw: {'display': 'block'}),
    css('.search-top-bar-docs__results a').styles(
      raw: {
        'display': 'block',
        'padding': '0.55rem 0.8rem',
        'color': StylesConstantConfig.fg,
        'text-decoration': 'none',
        'border-bottom': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.search-top-bar-docs__results a:last-child')
        .styles(raw: {'border-bottom': '0'}),
    css(
      '.search-top-bar-docs__results a:hover, .search-top-bar-docs__results a.is-selected',
    ).styles(raw: {'background': StylesConstantConfig.accentSoft}),
    css('.search-top-bar-docs__results .search-top-bar-docs__where').styles(
      raw: {
        'display': 'block',
        'font-size': '0.75rem',
        'color': StylesConstantConfig.fgFaint,
      },
    ),
    css('.search-top-bar-docs__results .search-top-bar-docs__what').styles(
      raw: {'display': 'block', 'font-weight': '600', 'font-size': '0.9rem'},
    ),
    css('.search-top-bar-docs__results .search-top-bar-docs__text').styles(
      raw: {
        'display': 'block',
        'font-size': '0.8rem',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css('.search-top-bar-docs__results mark').styles(
      raw: {
        'background': 'none',
        'color': StylesConstantConfig.accent,
        'font-weight': '650',
      },
    ),
    css('.search-top-bar-docs__results .search-top-bar-docs__empty').styles(
      raw: {
        'padding': '0.75rem',
        'color': StylesConstantConfig.fgFaint,
        'font-size': '0.9rem',
      },
    ),
  ];
}

class _SearchTopBarDocsState extends State<SearchTopBarDocs> {
  bool _failed = false;
  String _query = '';
  FoundSearchDataRule _found = FoundSearchDataRule.none;
  int _selected = -1;
  bool _open = false;

  static const _root = '.search-top-bar-docs';

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    web.EventStreamProviders.keyDownEvent.forTarget(web.document).listen((e) {
      final active = web.document.activeElement;
      final typing =
          active != null &&
          RegExp(r'^(INPUT|TEXTAREA|SELECT)$').hasMatch(active.tagName);
      if (e.key == '/' && !typing) {
        e.preventDefault();
        _input?.focus();
      }
    });
    web.EventStreamProviders.clickEvent.forTarget(web.document).listen((e) {
      if (_open && !isInsideEvent(e, _root)) setState(() => _open = false);
    });
  }

  web.HTMLInputElement? get _input =>
      web.document.querySelector('$_root input') as web.HTMLInputElement?;

  /// Asks the logic for the index, once (R13: never the network itself).
  Future<void> _load() => context
      .read(searchLogicDocsProvider.notifier)
      .load(base: component.base, lang: component.lang, spec: component.spec);

  /// Asks the logic what [query] finds: it decides nothing here.
  Future<void> _search(String query) async {
    _query = query;
    await _load();
    context.read(searchLogicDocsProvider.notifier).search(_query);
    final search = context.read(searchLogicDocsProvider);
    setState(() {
      _selected = -1;
      _open = _query.trim().isNotEmpty;
      _failed = search.failed;
      _found = search.found;
    });
  }

  List<SearchDataRule> get _hits => _found.entries;

  void _select(int i) {
    if (_hits.isEmpty) return;
    setState(() => _selected = (i + _hits.length) % _hits.length);
    // Once drawn, the selected one in sight.
    Timer.run(() {
      web.document
          .querySelector('$_root a.is-selected')
          ?.scrollIntoView(web.ScrollIntoViewOptions(block: 'nearest'));
    });
  }

  void _onKey(web.Event event) {
    final e = event as web.KeyboardEvent;
    switch (e.key) {
      case 'ArrowDown':
        e.preventDefault();
        _select(_selected + 1);
      case 'ArrowUp':
        e.preventDefault();
        _select(_selected - 1);
      case 'Enter':
        if (_hits.isEmpty) return;
        e.preventDefault();
        web.window.location.href = _hits[_selected < 0 ? 0 : _selected].url;
      case 'Escape':
        _input?.value = '';
        _input?.blur();
        _search('');
    }
  }

  List<Component> _marked(
    ({String text, String folded}) found,
    List<String> terms,
  ) => [
    for (final piece in markSearch(found, terms))
      if (piece.marked)
        .element(tag: 'mark', children: [.text(piece.text)])
      else
        .text(piece.text),
  ];

  @override
  Component build(BuildContext context) {
    final terms = _found.terms;
    return div(classes: 'search-top-bar-docs', [
      input(
        type: InputType.search,
        id: 'search',
        attributes: {
          'placeholder': component.placeholder,
          'aria-label': component.label,
          'autocomplete': 'off',
        },
        onInput: (String value) => _search(value),
        events: {'focus': (_) => _load(), 'keydown': _onKey},
      ),
      div(
        classes: 'search-top-bar-docs__results${_open ? ' is-open' : ''}',
        attributes: {'role': 'listbox'},
        [
          if (_open && _hits.isEmpty)
            div(classes: 'search-top-bar-docs__empty', [
              .text(_failed ? component.unavailable : component.noResults),
            ])
          else
            for (final (i, e) in _hits.indexed)
              a(
                href: e.url,
                classes: i == _selected ? 'is-selected' : null,
                attributes: {'role': 'option'},
                [
                  span(classes: 'search-top-bar-docs__where', [
                    .text(
                      e.page + (e.version == null ? '' : ' · ${e.version}'),
                    ),
                  ]),
                  span(
                    classes: 'search-top-bar-docs__what',
                    _marked(
                      e.section.isEmpty
                          ? (text: e.page, folded: e.foldedPage)
                          : (text: e.section, folded: e.foldedSection),
                      terms,
                    ),
                  ),
                  if (e.text.isNotEmpty)
                    span(
                      classes: 'search-top-bar-docs__text',
                      _marked(
                        snippetSearch((
                          text: e.text,
                          folded: e.foldedText,
                        ), terms),
                        terms,
                      ),
                    ),
                ],
              ),
        ],
      ),
    ]);
  }
}
