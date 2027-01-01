import 'dart:async';
import 'dart:math';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// A box inside a column of the board: its folder and the pieces it keeps.
class BoxBoardWelcomeHomeDocs {
  const BoxBoardWelcomeHomeDocs({required this.folder, required this.chips});

  @decoder
  factory BoxBoardWelcomeHomeDocs.fromJson(Map<String, Object?> json) =>
      BoxBoardWelcomeHomeDocs(
        folder: json['folder']! as String,
        chips: [for (final c in json['chips']! as List) c as String],
      );

  final String folder;
  final List<String> chips;

  @encoder
  Map<String, Object?> toJson() => {'folder': folder, 'chips': chips};
}

/// A column of the board: an area of a project and the boxes in it.
class ColumnBoardWelcomeHomeDocs {
  const ColumnBoardWelcomeHomeDocs({
    required this.id,
    required this.name,
    required this.boxes,
  });

  @decoder
  factory ColumnBoardWelcomeHomeDocs.fromJson(Map<String, Object?> json) =>
      ColumnBoardWelcomeHomeDocs(
        id: json['id']! as String,
        name: json['name']! as String,
        boxes: [
          for (final b in json['boxes']! as List)
            BoxBoardWelcomeHomeDocs.fromJson((b as Map).cast()),
        ],
      );

  /// The folder: `configs`, `core` or `interface`.
  final String id;
  final String name;
  final List<BoxBoardWelcomeHomeDocs> boxes;

  @encoder
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'boxes': [for (final b in boxes) b.toJson()],
  };
}

/// The board that goes from mess to order: the pieces of a project, first
/// thrown anywhere and tangled, then each one in its box. It starts in a
/// mess and, once seen, puts itself in order; then it falls apart again, and
/// so on. Without the browser's code it is tidy.
@client
class BoardWelcomeViewHomeDocs extends StatefulComponent {
  const BoardWelcomeViewHomeDocs({
    required this.toggle,
    required this.messy,
    required this.tidy,
    required this.messyCaption,
    required this.tidyCaption,
    required this.columns,
    super.key,
  });

  /// What the two buttons do together, for a screen reader.
  final String toggle;

  /// The two buttons, and what the board says under each.
  final String messy;
  final String tidy;
  final String messyCaption;
  final String tidyCaption;
  final List<ColumnBoardWelcomeHomeDocs> columns;

  @override
  State<BoardWelcomeViewHomeDocs> createState() =>
      _BoardWelcomeViewHomeDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.board-welcome-view-home-docs')
        .styles(raw: {'display': 'grid', 'gap': '1rem'}),
    css('.board-welcome-view-home-docs__toggle').styles(
      raw: {
        'justify-self': 'start',
        'display': 'inline-flex',
        'padding': '0.25rem',
        'border-radius': '999px',
        'background': StylesConstantConfig.bgSoft,
        'border': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.board-welcome-view-home-docs__toggle button').styles(
      raw: {
        'min-height': '2.5rem',
        'padding': '0.4rem 1.1rem',
        'border': '0',
        'border-radius': '999px',
        'background': 'none',
        'color': StylesConstantConfig.fgSoft,
        'font': 'inherit',
        'font-weight': '600',
        'cursor': 'pointer',
      },
    ),
    css('.board-welcome-view-home-docs__toggle button[aria-pressed="true"]')
        .styles(
          raw: {
            'background': StylesConstantConfig.bg,
            'color': StylesConstantConfig.fg,
            'box-shadow': '0 1px 4px rgb(0 0 0 / 0.12)',
          },
        ),
    css('.board-welcome-view-home-docs__toggle button:focus-visible').styles(
      raw: {
        'outline':
            '3px solid color-mix(in srgb, ${StylesConstantConfig.accent} 55%, transparent)',
        'outline-offset': '2px',
      },
    ),
    css('.board-welcome-view-home-docs__board').styles(
      raw: {
        'position': 'relative',
        'display': 'grid',
        'grid-template-columns': 'repeat(3, minmax(0, 1fr))',
        'gap': '1rem',
        'min-height': '20rem',
        'padding': '1rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '20px',
        'background': StylesConstantConfig.bgSoft,
        'overflow': 'hidden',
      },
    ),
    css('.board-welcome-view-home-docs__column').styles(
      raw: {
        'position': 'relative',
        'display': 'flex',
        'flex-direction': 'column',
        'align-items': 'flex-start',
        'gap': '0.5rem',
        'padding': '0.9rem',
        'border-radius': '14px',
        'border':
            '2px solid color-mix(in srgb, var(--board-color) 50%, transparent)',
        'background':
            'color-mix(in srgb, var(--board-color) 7%, ${StylesConstantConfig.bg})',
        'transition': 'border-color 0.5s, background 0.5s',
      },
    ),
    css('.board-welcome-view-home-docs__name').styles(
      raw: {
        'margin': '0 0 0.25rem',
        'font-weight': '700',
        'transition': 'opacity 0.4s',
      },
    ),
    css('.board-welcome-view-home-docs__name code')
        .styles(raw: {'font-weight': '400'}),
    css('.board-welcome-view-home-docs__box').styles(
      raw: {
        'align-self': 'stretch',
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.35rem',
        'padding': '0.4rem 0.55rem 0.55rem',
        'border':
            '1.5px solid color-mix(in srgb, var(--board-color) 35%, ${StylesConstantConfig.line})',
        'border-radius': '12px',
        'background': StylesConstantConfig.bg,
        'transition': 'border-color 0.5s, background 0.5s',
      },
    ),
    css('.board-welcome-view-home-docs__folder').styles(
      raw: {
        'flex-basis': '100%',
        'font': '600 0.76rem/1.3 ${StylesConstantConfig.mono}',
        'color': 'var(--board-color)',
        'transition': 'opacity 0.4s',
      },
    ),
    css('.board-welcome-view-home-docs__chip').styles(
      raw: {
        'position': 'relative',
        'z-index': '1',
        'padding': '0.3rem 0.75rem',
        'border-radius': '999px',
        'border':
            '1px solid color-mix(in srgb, var(--board-color) 45%, transparent)',
        'background': StylesConstantConfig.bg,
        'color': StylesConstantConfig.fg,
        'font-size': '0.9rem',
        'box-shadow': '0 2px 6px rgb(0 0 0 / 0.06)',
        'transition': 'transform 0.9s cubic-bezier(0.3, 0.7, 0.2, 1)',
      },
    ),
    css('.board-welcome-view-home-docs__chip::before').styles(
      raw: {
        'content': '""',
        'display': 'inline-block',
        'width': '0.55rem',
        'height': '0.55rem',
        'margin-right': '0.45rem',
        'border-radius': '50%',
        'background': 'var(--board-color)',
      },
    ),
    css('.board-welcome-view-home-docs__tangle').styles(
      raw: {
        'position': 'absolute',
        'inset': '0',
        'width': '100%',
        'height': '100%',
        'pointer-events': 'none',
        'opacity': '0',
        'transition': 'opacity 0.5s',
      },
    ),
    css('.board-welcome-view-home-docs__tangle path').styles(
      raw: {
        'stroke': StylesConstantConfig.caution,
        'stroke-width': '1.5',
        'stroke-dasharray': '4 5',
        'fill': 'none',
        'opacity': '0.55',
      },
    ),
    css(
      '.board-welcome-view-home-docs__board.is-messy '
      '.board-welcome-view-home-docs__tangle',
    ).styles(raw: {'opacity': '1', 'transition-delay': '0.5s'}),
    css(
      '.board-welcome-view-home-docs__board.is-messy '
      ':is(.board-welcome-view-home-docs__column, .board-welcome-view-home-docs__box)',
    ).styles(raw: {'border-color': 'transparent', 'background': 'transparent'}),
    css(
      '.board-welcome-view-home-docs__board.is-messy '
      ':is(.board-welcome-view-home-docs__name, .board-welcome-view-home-docs__folder)',
    ).styles(raw: {'opacity': '0'}),
    css('.board-welcome-view-home-docs__caption').styles(
      raw: {
        'margin': '0',
        'color': StylesConstantConfig.fgSoft,
        'font-weight': '600',
        'min-height': '1.6em',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.board-welcome-view-home-docs__board')
          .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
    ]),
    css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
      css('.board-welcome-view-home-docs *').styles(
        raw: {'animation': 'none !important', 'transition': 'none !important'},
      ),
    ]),
  ];
}

class _BoardWelcomeViewHomeDocsState extends State<BoardWelcomeViewHomeDocs> {
  static const _colors = {
    'configs': StylesConstantConfig.note,
    'core': StylesConstantConfig.accent,
    'interface': StylesConstantConfig.tip,
  };

  final _board = GlobalNodeKey<web.HTMLElement>();
  final _random = Random();
  StreamSubscription<web.Event>? _resize;
  bool _messy = false;

  /// Where each piece was thrown, in the order of the columns.
  List<String?> _moves = const [];

  /// The threads between pieces that should not know each other.
  String? _view;
  String? _threads;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    _resize = web.EventStreamProviders.resizeEvent.forTarget(web.window).listen(
      (_) {
        if (_messy) _scatter();
      },
    );
    context.binding.addPostFrameCallback(() => _set(messy: true));
  }

  @override
  void dispose() {
    unawaited(_resize?.cancel());
    super.dispose();
  }

  void _set({required bool messy}) {
    if (messy) {
      _messy = true;
      _scatter();
    } else {
      setState(() {
        _messy = false;
        _moves = const [];
      });
    }
  }

  void _scatter() {
    final board = _board.currentNode;
    if (board == null) return;
    final box = board.getBoundingClientRect();
    final chips = board.querySelectorAll('.board-welcome-view-home-docs__chip');
    final moves = <String?>[];
    final centres = <(double, double)>[];
    for (var i = 0; i < chips.length; i++) {
      final chip = chips.item(i)! as web.HTMLElement;
      chip.style.transform = '';
      final r = chip.getBoundingClientRect();
      final x = _random.nextDouble() * max(0, box.width - r.width);
      final y = _random.nextDouble() * max(0, box.height - r.height);
      final dx = x - (r.left - box.left);
      final dy = y - (r.top - box.top);
      final turn = (_random.nextDouble() - 0.5) * 24;
      final move = 'translate(${dx}px, ${dy}px) rotate(${turn}deg)';
      chip.style.transform = move;
      moves.add(move);
      centres.add((x + r.width / 2, y + r.height / 2));
    }
    final threads = StringBuffer();
    for (var i = 0; i < centres.length; i++) {
      final j = (i * 7 + 3) % centres.length;
      if (i == j) continue;
      final (x1, y1) = centres[i];
      final (x2, y2) = centres[j];
      threads.write(
        'M${x1.toStringAsFixed(0)} ${y1.toStringAsFixed(0)} '
        'L${x2.toStringAsFixed(0)} ${y2.toStringAsFixed(0)} ',
      );
    }
    setState(() {
      _moves = moves;
      _view = '0 0 ${box.width} ${box.height}';
      _threads = threads.toString();
    });
  }

  Duration _beat() {
    _set(messy: !_messy);
    return Duration(milliseconds: _messy ? 2600 : 5200);
  }

  @override
  Component build(BuildContext context) {
    var n = 0;
    return AutoplayComponentShared(
      tag: 'div',
      classes: 'board-welcome-view-home-docs',
      beat: _beat,
      first: const Duration(milliseconds: 1600),
      children: [
        div(
          classes: 'board-welcome-view-home-docs__toggle',
          attributes: {'role': 'group', 'aria-label': component.toggle},
          [
            for (final (messy, label) in [
              (true, component.messy),
              (false, component.tidy),
            ])
              button(
                type: ButtonType.button,
                attributes: {'aria-pressed': '${messy == _messy}'},
                onClick: () => _set(messy: messy),
                [.text(label)],
              ),
          ],
        ),
        div(
          key: _board,
          classes: [
            'board-welcome-view-home-docs__board',
            if (_messy) 'is-messy',
          ].join(' '),
          [
            svg(
              classes: 'board-welcome-view-home-docs__tangle',
              viewBox: _view,
              attributes: {'aria-hidden': 'true'},
              [if (_threads case final d?) path(d: d, [])],
            ),
            for (final col in component.columns)
              div(
                classes: 'board-welcome-view-home-docs__column',
                styles: Styles(raw: {'--board-color': _colors[col.id]!}),
                [
                  p(classes: 'board-welcome-view-home-docs__name', [
                    .text('${col.name} '),
                    code([.text('${col.id}/')]),
                  ]),
                  for (final box in col.boxes)
                    div(classes: 'board-welcome-view-home-docs__box', [
                      span(classes: 'board-welcome-view-home-docs__folder', [
                        .text(box.folder),
                      ]),
                      for (final chip in box.chips)
                        span(
                          classes: 'board-welcome-view-home-docs__chip',
                          styles: switch (_moves.elementAtOrNull(n++)) {
                            final move? => Styles(raw: {'transform': move}),
                            null => null,
                          },
                          [.text(chip)],
                        ),
                    ]),
                ],
              ),
          ],
        ),
        p(
          classes: 'board-welcome-view-home-docs__caption',
          attributes: {'aria-live': 'polite'},
          [.text(_messy ? component.messyCaption : component.tidyCaption)],
        ),
      ],
    );
  }
}
