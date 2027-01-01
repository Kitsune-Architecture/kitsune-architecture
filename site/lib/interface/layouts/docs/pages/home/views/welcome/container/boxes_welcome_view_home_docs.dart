import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';

/// A box of the drawing: when it shows up ([order]), how it shares the room
/// with the ones beside it ([flex]) and the boxes [inside] it.
class _Box {
  const _Box(this.order, {this.flex = '1', this.inside = const []})
    : last = false;

  /// The one that falls into its place when all the others are in theirs.
  const _Box.last() : order = 0, flex = '1', inside = const [], last = true;

  final int order;
  final String flex;
  final List<_Box> inside;
  final bool last;
}

/// The drawing of the hero: a project is one big box with many small ones,
/// of every size, some with others inside and some without. They come one by
/// one, a gap is left, the last one falls into it and the fox jumps; then it
/// starts again, and a pointer over it holds it still.
///
/// The three areas are those of every project, and so are the boxes of
/// `core/`: five in `rules/`, three in `uses/`; the ones of `infra/` and of
/// the other two areas are an example.
class BoxesWelcomeViewHomeDocs extends StatelessComponent {
  const BoxesWelcomeViewHomeDocs({required this.logo, super.key});

  /// The address of the fox.
  final String logo;

  static const _core = [
    _Box(
      1,
      flex: '1.7',
      inside: [
        _Box(4, flex: '1 1 40%'),
        _Box(13, flex: '1 1 25%'),
        _Box(8, flex: '1 1 25%'),
        _Box(16, flex: '1 1 25%'),
        _Box(6, flex: '1 1 40%'),
      ],
    ),
    _Box(
      2,
      flex: '1.3',
      inside: [
        _Box(10),
        _Box(5, flex: '1.5'),
        _Box.last(),
      ],
    ),
    _Box(
      3,
      inside: [
        _Box(15, flex: '2'),
        _Box(9),
      ],
    ),
  ];

  static const _configs = [
    [_Box(7), _Box(12, flex: '1.6')],
  ];

  static const _interface = [
    [_Box(3)],
    [
      _Box(
        5,
        inside: [
          _Box(11, flex: '1 1 100%'),
          _Box(17),
          _Box(14),
        ],
      ),
    ],
    [_Box(9), _Box(18, flex: '1.7')],
  ];

  Component _box(_Box box) {
    if (box.last) {
      return span(classes: 'boxes-welcome-view-home-docs__gap', [
        span(
          classes:
              'boxes-welcome-view-home-docs__box '
              'boxes-welcome-view-home-docs__box--last',
          [],
        ),
      ]);
    }
    return span(
      classes: [
        'boxes-welcome-view-home-docs__box',
        if (box.inside.isNotEmpty) 'boxes-welcome-view-home-docs__box--holds',
      ].join(' '),
      styles: Styles(raw: {'--order': '${box.order}', 'flex': box.flex}),
      [for (final b in box.inside) _box(b)],
    );
  }

  Component _area(String id, int order, List<Component> children) => div(
    classes:
        'boxes-welcome-view-home-docs__area '
        'boxes-welcome-view-home-docs__area--$id',
    styles: Styles(raw: {'--order': '$order'}),
    [
      span(classes: 'boxes-welcome-view-home-docs__name', [.text('$id/')]),
      ...children,
    ],
  );

  List<Component> _rows(List<List<_Box>> rows) => [
    for (final row in rows)
      div(classes: 'boxes-welcome-view-home-docs__row', [
        for (final b in row) _box(b),
      ]),
  ];

  @override
  Component build(BuildContext context) =>
      div(classes: 'boxes-welcome-view-home-docs', [
        img(
          classes: 'boxes-welcome-view-home-docs__fox',
          src: logo,
          alt: '',
          width: 80,
          height: 80,
        ),
        div(classes: 'boxes-welcome-view-home-docs__project', [
          _area('core', 0, [for (final b in _core) _box(b)]),
          _area('configs', 1, _rows(_configs)),
          _area('interface', 2, _rows(_interface)),
        ]),
      ]);

  /// One round of the drawing, the same for every piece of it.
  static const _round = '12s infinite both';

  @css
  static List<StyleRule> get styles => [
    css('.boxes-welcome-view-home-docs')
        .styles(raw: {'position': 'relative', 'padding-top': '4.2rem'}),
    css('.boxes-welcome-view-home-docs__fox').styles(
      raw: {
        'position': 'absolute',
        'top': '0',
        'right': '9%',
        'width': '5rem',
        'height': 'auto',
        'animation': 'boxes-welcome-view-home-docs__hop $_round',
      },
    ),
    css('.boxes-welcome-view-home-docs__project').styles(
      raw: {
        'position': 'relative',
        'display': 'grid',
        'grid-template-columns': 'minmax(0, 1.45fr) minmax(0, 1fr)',
        'grid-template-rows': 'auto minmax(0, 1fr)',
        'gap': '0.8rem',
        'aspect-ratio': '1.12',
        'padding': '0.9rem',
        'border':
            '3px solid color-mix(in srgb, ${StylesConstantConfig.accent} 55%, ${StylesConstantConfig.line})',
        'border-radius': '24px',
        'background':
            'color-mix(in srgb, ${StylesConstantConfig.accent} 3%, ${StylesConstantConfig.bg})',
        'animation': 'boxes-welcome-view-home-docs__open $_round',
      },
    ),
    css('.boxes-welcome-view-home-docs__area').styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'gap': '0.45rem',
        'min-width': '0',
        'padding': '0.5rem',
        'border':
            '2px solid color-mix(in srgb, var(--boxes-color) 50%, ${StylesConstantConfig.line})',
        'border-radius': '16px',
        'background':
            'color-mix(in srgb, var(--boxes-color) 6%, ${StylesConstantConfig.bg})',
        'animation': 'boxes-welcome-view-home-docs__pop $_round',
        'animation-delay': 'calc(0.25s + var(--order) * 0.14s)',
      },
    ),
    css('.boxes-welcome-view-home-docs__area--core').styles(
      raw: {'--boxes-color': StylesConstantConfig.accent, 'grid-row': '1 / 3'},
    ),
    css('.boxes-welcome-view-home-docs__area--configs').styles(
      raw: {'--boxes-color': StylesConstantConfig.note, 'min-height': '6.2rem'},
    ),
    css('.boxes-welcome-view-home-docs__area--interface')
        .styles(raw: {'--boxes-color': StylesConstantConfig.tip}),
    css('.boxes-welcome-view-home-docs__name').styles(
      raw: {
        'padding-left': '0.2rem',
        'font': '600 0.78rem/1.2 ${StylesConstantConfig.mono}',
        'color': 'var(--boxes-color)',
      },
    ),
    css('.boxes-welcome-view-home-docs__row')
        .styles(raw: {'display': 'flex', 'flex': '1', 'gap': '0.45rem'}),
    // The row whose box holds others takes more room.
    css(
      '.boxes-welcome-view-home-docs__row:has(.boxes-welcome-view-home-docs__box--holds)',
    ).styles(raw: {'flex': '1.8'}),
    css('.boxes-welcome-view-home-docs__box').styles(
      raw: {
        'box-sizing': 'border-box',
        'min-width': '0',
        'min-height': '1.1rem',
        'border':
            '1.5px solid color-mix(in srgb, var(--boxes-color) 55%, ${StylesConstantConfig.line})',
        'border-radius': '9px',
        'background':
            'color-mix(in srgb, var(--boxes-color) 26%, ${StylesConstantConfig.bg})',
        'animation': 'boxes-welcome-view-home-docs__pop $_round',
        'animation-delay': 'calc(0.7s + var(--order) * 0.085s)',
      },
    ),
    css('.boxes-welcome-view-home-docs__box--holds').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.3rem',
        'padding': '0.3rem',
        'background':
            'color-mix(in srgb, var(--boxes-color) 4%, ${StylesConstantConfig.bg})',
      },
    ),
    css('.boxes-welcome-view-home-docs__gap').styles(
      raw: {
        'display': 'flex',
        'flex': '1',
        'border-radius': '9px',
        'outline': '1.5px dashed var(--boxes-color)',
        'outline-offset': '-1.5px',
        'animation': 'boxes-welcome-view-home-docs__hole $_round',
      },
    ),
    css('.boxes-welcome-view-home-docs__box--last').styles(
      raw: {
        'flex': '1',
        'border-color': 'var(--boxes-color)',
        'background':
            'color-mix(in srgb, var(--boxes-color) 85%, ${StylesConstantConfig.bg})',
        'animation': 'boxes-welcome-view-home-docs__drop $_round',
      },
    ),
    css(
      '.boxes-welcome-view-home-docs:hover, .boxes-welcome-view-home-docs:hover *',
    ).styles(raw: {'animation-play-state': 'paused'}),
    css.keyframes('boxes-welcome-view-home-docs__open', {
      '0%': Styles(raw: {'opacity': '0', 'transform': 'scale(0.9)'}),
      '4%, 93%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '98%, 100%': Styles(raw: {'opacity': '0', 'transform': 'scale(0.97)'}),
    }),
    css.keyframes('boxes-welcome-view-home-docs__pop', {
      '0%': Styles(raw: {'opacity': '0', 'transform': 'scale(0.4)'}),
      '3.5%': Styles(raw: {'opacity': '1', 'transform': 'scale(1.07)'}),
      '5.5%, 82%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '90%, 100%': Styles(raw: {'opacity': '0', 'transform': 'none'}),
    }),
    css.keyframes('boxes-welcome-view-home-docs__hole', {
      '0%, 26%': Styles(raw: {'opacity': '0'}),
      '30%, 90%': Styles(raw: {'opacity': '1'}),
      '96%, 100%': Styles(raw: {'opacity': '0'}),
    }),
    css.keyframes('boxes-welcome-view-home-docs__drop', {
      '0%, 33%': Styles(
        raw: {'opacity': '0', 'transform': 'translateY(-9rem) rotate(-18deg)'},
      ),
      '35%': Styles(
        raw: {'opacity': '1', 'transform': 'translateY(-9rem) rotate(-18deg)'},
      ),
      '41%': Styles(raw: {'transform': 'translateY(0)'}),
      '42.5%': Styles(raw: {'transform': 'translateY(-0.5rem)'}),
      '44%, 90%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '96%, 100%': Styles(raw: {'opacity': '0', 'transform': 'none'}),
    }),
    css.keyframes('boxes-welcome-view-home-docs__hop', {
      '0%': Styles(raw: {'opacity': '0', 'transform': 'translateY(20px)'}),
      '5%, 30%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '33%': Styles(raw: {'transform': 'translateY(5px) scaleY(0.94)'}),
      '35%': Styles(raw: {'transform': 'translateY(-12px)'}),
      '39%, 44%': Styles(raw: {'transform': 'none'}),
      '47%': Styles(raw: {'transform': 'translateY(-10px)'}),
      '50%, 90%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '96%, 100%': Styles(raw: {'opacity': '0', 'transform': 'none'}),
    }),
    css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
      css('.boxes-welcome-view-home-docs *')
          .styles(raw: {'animation': 'none !important'}),
    ]),
  ];
}
