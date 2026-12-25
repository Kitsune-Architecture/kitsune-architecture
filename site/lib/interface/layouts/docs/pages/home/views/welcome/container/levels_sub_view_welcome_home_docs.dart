import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/components/components_home.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// One of the levels: its name, what it is and a path that shows it.
class LevelWelcomeHomeDocs {
  const LevelWelcomeHomeDocs({
    required this.name,
    required this.text,
    required this.example,
  });

  @decoder
  factory LevelWelcomeHomeDocs.fromJson(Map<String, Object?> json) =>
      LevelWelcomeHomeDocs(
        name: json['name']! as String,
        text: json['text']! as String,
        example: json['example']! as String,
      );

  final String name;

  /// With `*bold*` and `` `code` `` marks.
  final String text;
  final String example;

  @encoder
  Map<String, Object?> toJson() => {
    'name': name,
    'text': text,
    'example': example,
  };
}

/// The levels, one box inside another: a tab for each, one after
/// another by themselves while they are on screen. Without the browser's
/// code they are all shown, in order.
@client
class LevelsSubViewWelcomeHomeDocs extends StatefulComponent {
  const LevelsSubViewWelcomeHomeDocs({
    required this.title,
    required this.levels,
    required this.door,
    super.key,
  });

  /// The name of the tabs together, for a screen reader.
  final String title;
  final List<LevelWelcomeHomeDocs> levels;

  /// The line under the levels, with marks.
  final String door;

  @override
  State<LevelsSubViewWelcomeHomeDocs> createState() =>
      _LevelsSubViewWelcomeHomeDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.levels-sub-view-welcome-home-docs').styles(
      raw: {
        'display': 'grid',
        'grid-template-columns': 'minmax(0, 1fr) minmax(0, 1.1fr)',
        'gap': '2rem',
        'align-items': 'start',
      },
    ),
    css(
      '.levels-sub-view-welcome-home-docs__art .nest-component-home-docs__box',
    ).styles(raw: {'padding-top': '1.45rem'}),
    css(
      '.levels-sub-view-welcome-home-docs__art '
      '.nest-component-home-docs__box:not(:has(.nest-component-home-docs__box))',
    ).styles(raw: {'min-height': '3.5rem'}),
    css(
      '.levels-sub-view-welcome-home-docs.is-live '
      '.nest-component-home-docs__box',
    ).styles(raw: {'opacity': '0.45'}),
    css(
      '.levels-sub-view-welcome-home-docs.is-live '
      '.nest-component-home-docs__box.is-past',
    ).styles(raw: {'opacity': '0.8'}),
    css(
      '.levels-sub-view-welcome-home-docs.is-live '
      '.nest-component-home-docs__box.is-on',
    ).styles(
      raw: {
        'opacity': '1',
        'border-color': StylesConstantConfig.accent,
        'background':
            'color-mix(in srgb, ${StylesConstantConfig.accent} 12%, ${StylesConstantConfig.bg})',
        'box-shadow':
            '0 0 0 5px color-mix(in srgb, ${StylesConstantConfig.accent} 18%, transparent)',
      },
    ),
    css(
      '.levels-sub-view-welcome-home-docs.is-live '
      '.nest-component-home-docs__box.is-on > .nest-component-home-docs__label',
    ).styles(raw: {'color': StylesConstantConfig.accent}),
    css('.levels-sub-view-welcome-home-docs__card').styles(
      raw: {
        'padding': '1.25rem 1.4rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '20px',
        'background': StylesConstantConfig.bg,
        'box-shadow': '0 10px 30px rgb(0 0 0 / 0.06)',
      },
    ),
    css('.levels-sub-view-welcome-home-docs__tabs').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.4rem',
        'margin-bottom': '1.25rem',
      },
    ),
    css(
      '.levels-sub-view-welcome-home-docs__tabs span',
    ).styles(raw: {'font-weight': '700', 'color': StylesConstantConfig.accent}),
    css('.levels-sub-view-welcome-home-docs__tabs [aria-selected="true"] span')
        .styles(raw: {'color': 'inherit'}),
    css('.levels-sub-view-welcome-home-docs__level')
        .styles(raw: {'margin-bottom': '1rem'}),
    css(
      '.levels-sub-view-welcome-home-docs.is-live '
      '.levels-sub-view-welcome-home-docs__level',
    ).styles(
      raw: {
        'animation': 'levels-sub-view-welcome-home-docs__fade 0.35s ease both',
      },
    ),
    css('.levels-sub-view-welcome-home-docs__level p')
        .styles(raw: {'margin': '0 0 0.6rem'}),
    css('.levels-sub-view-welcome-home-docs__num').styles(
      raw: {
        'display': 'inline-grid',
        'place-items': 'center',
        'width': '1.8rem',
        'height': '1.8rem',
        'margin-right': '0.3rem',
        'border-radius': '50%',
        'background': StylesConstantConfig.accentSoft,
        'color': StylesConstantConfig.accent,
        'font-size': '0.95rem',
      },
    ),
    css(
      '.levels-sub-view-welcome-home-docs p.levels-sub-view-welcome-home-docs__path',
    ).styles(
      raw: {
        'color': StylesConstantConfig.fgFaint,
        'font-size': '0.9rem',
        'overflow-wrap': 'anywhere',
      },
    ),
    css('.levels-sub-view-welcome-home-docs__door').styles(
      raw: {
        'margin': '0',
        'padding-top': '1rem',
        'border-top': '1px solid ${StylesConstantConfig.line}',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css.keyframes('levels-sub-view-welcome-home-docs__fade', {
      'from': Styles(raw: {'opacity': '0', 'transform': 'translateY(6px)'}),
      'to': Styles(raw: {'opacity': '1', 'transform': 'none'}),
    }),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.levels-sub-view-welcome-home-docs')
          .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
    ]),
    css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
      css('.levels-sub-view-welcome-home-docs *').styles(
        raw: {'animation': 'none !important', 'transition': 'none !important'},
      ),
    ]),
  ];
}

class _LevelsSubViewWelcomeHomeDocsState
    extends State<LevelsSubViewWelcomeHomeDocs> {
  /// The level shown, from 1.
  int _current = 1;

  void _show(int level, {bool focus = false}) {
    setState(() => _current = level);
    if (!focus) return;
    context.binding.addPostFrameCallback(() {
      (web.document.getElementById('levels-tab-$level') as web.HTMLElement?)
          ?.focus();
    });
  }

  /// The arrows move from tab to tab, and from the last one to the first.
  void _onKey(web.Event event) {
    final step = switch ((event as web.KeyboardEvent).key) {
      'ArrowRight' || 'ArrowDown' => 1,
      'ArrowLeft' || 'ArrowUp' => -1,
      _ => 0,
    };
    if (step == 0) return;
    event.preventDefault();
    final count = component.levels.length;
    _show((_current - 1 + step + count) % count + 1, focus: true);
  }

  Duration _beat() {
    final count = component.levels.length;
    _show(_current % count + 1);
    return Duration(milliseconds: _current == count ? 5000 : 3200);
  }

  @override
  Component build(BuildContext context) {
    // Without the browser's code every level is shown, and none is lit.
    const live = kIsWeb;
    final levels = component.levels;
    return AutoplayComponentShared(
      tag: 'div',
      classes: 'levels-sub-view-welcome-home-docs${live ? ' is-live' : ''}',
      beat: _beat,
      first: const Duration(milliseconds: 1800),
      children: [
        div(
          classes: 'levels-sub-view-welcome-home-docs__art',
          attributes: {'aria-hidden': 'true'},
          [
            NestComponentHomeDocs(
              labels: [for (final l in levels) l.name],
              on: live ? _current : null,
            ),
          ],
        ),
        div(classes: 'levels-sub-view-welcome-home-docs__card', [
          div(
            classes: 'levels-sub-view-welcome-home-docs__tabs',
            attributes: {'role': 'tablist', 'aria-label': component.title},
            events: {'keydown': _onKey},
            [
              for (final (i, l) in levels.indexed)
                TabComponentShared(
                  id: 'levels-tab-${i + 1}',
                  controls: 'levels-panel-${i + 1}',
                  on: i + 1 == _current,
                  onPressed: () => _show(i + 1),
                  children: [
                    span([.text('${i + 1}')]),
                    .text(' ${l.name}'),
                  ],
                ),
            ],
          ),
          for (final (i, l) in levels.indexed)
            div(
              classes: 'levels-sub-view-welcome-home-docs__level',
              id: 'levels-panel-${i + 1}',
              attributes: {
                'role': 'tabpanel',
                'aria-labelledby': 'levels-tab-${i + 1}',
                if (live && i + 1 != _current) 'hidden': '',
              },
              [
                h3([
                  span(classes: 'levels-sub-view-welcome-home-docs__num', [
                    .text('${i + 1}'),
                  ]),
                  .text(' ${l.name}'),
                ]),
                p([RichComponentShared(l.text)]),
                p(classes: 'levels-sub-view-welcome-home-docs__path', [
                  code([.text(l.example)]),
                ]),
              ],
            ),
          p(classes: 'levels-sub-view-welcome-home-docs__door', [
            RichComponentShared(component.door),
          ]),
        ]),
      ],
    );
  }
}
