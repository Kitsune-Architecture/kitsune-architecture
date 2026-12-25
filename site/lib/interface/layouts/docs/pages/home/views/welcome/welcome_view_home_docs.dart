/// The welcome page of each language (`/es/`, `/en/`): what Kitsune is,
/// told without the technical words of the specification, with three
/// pieces that move by themselves in the browser: the board, the levels and
/// the journey. Without the browser's code everything is still there and
/// readable: the board is tidy, the levels are a list and the journey is
/// the whole map and a numbered list.
///
/// The links are built from the routes of the site, so `check_links` sees
/// them like any other.
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/components/components_home.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/board_sub_view_welcome_home_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/levels_sub_view_welcome_home_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// What Kitsune is, told without the technical words of the spec.
class WelcomeViewHomeDocs extends StatelessComponent {
  const WelcomeViewHomeDocs({
    required this.site,
    required this.lang,
    super.key,
  });

  final SiteLogicShared site;
  final String lang;

  String _page(String path) => site.url(routeOf(lang, path));

  String get _spec => _page('${site.current.path}/index.md');

  @override
  Component build(BuildContext context) {
    final t = _texts[lang]!;
    final journey = journeyMapTexts[lang]!;
    return div(classes: 'welcome-view-home-docs', [
      _heroSubView(t),
      section(id: 'w-problem', classes: 'welcome-view-home-docs__section', [
        _copySubView(t.messTitle, t.messText),
        BoardSubViewWelcomeHomeDocs(
          toggle: t.messToggle,
          messy: t.messy,
          tidy: t.tidy,
          messyCaption: t.messyCaption,
          tidyCaption: t.tidyCaption,
          columns: [
            for (final c in t.columns)
              ColumnBoardWelcomeHomeDocs(
                id: c.id,
                name: c.name,
                chips: c.chips,
              ),
          ],
        ),
      ]),
      section(id: 'w-how', classes: 'welcome-view-home-docs__section', [
        _copySubView(t.levelsTitle, t.levelsText),
        LevelsSubViewWelcomeHomeDocs(
          title: t.levelsTitle,
          levels: [
            for (final l in t.levels)
              LevelWelcomeHomeDocs(
                name: l.name,
                text: l.text,
                example: l.example,
              ),
          ],
          door: t.door,
        ),
      ]),
      // One map with a camera. From afar it shows the three parts of a
      // project and how they talk; closer, what is inside the one in front.
      section(id: 'w-journey', classes: 'welcome-view-home-docs__section', [
        _copySubView(journey.title, t.flowText),
        JourneyMapComponentShared(texts: journey),
      ]),
      _whySubView(t),
      _startSubView(t),
    ]);
  }

  Component _copySubView(String title, String text) =>
      div(classes: 'welcome-view-home-docs__copy', [
        h2([.text(title)]),
        p([RichComponentShared(text)]),
      ]);

  Component _heroSubView(
    _Texts t,
  ) => section(classes: 'welcome-view-home-docs__hero', [
    div([
      p(classes: 'welcome-view-home-docs__eyebrow', [
        .text('Kitsune Architecture · ${t.version} ${site.current.version}'),
      ]),
      h1([
        .text(t.title1),
        span([.text(t.title2)]),
      ]),
      p(classes: 'welcome-view-home-docs__lead', [RichComponentShared(t.lead)]),
      div(classes: 'welcome-view-home-docs__actions', [
        ButtonComponentShared(
          href: '#w-how',
          main: true,
          children: [.text(t.ctaHow)],
        ),
        ButtonComponentShared(href: _spec, children: [.text(t.ctaSpec)]),
      ]),
    ]),
    div(
      classes: 'welcome-view-home-docs__art',
      attributes: {'aria-hidden': 'true'},
      [
        NestComponentHomeDocs(
          labels: [for (final l in t.levels) l.folder],
          logo: site.url('logo-192.png'),
        ),
      ],
    ),
  ]);

  Component _whySubView(_Texts t) =>
      section(classes: 'welcome-view-home-docs__section', [
        h2([.text(t.whyTitle)]),
        div(classes: 'welcome-view-home-docs__cards', [
          for (final (i, (title, text)) in t.why.indexed)
            div(classes: 'welcome-view-home-docs__card', [
              svg(
                classes: 'welcome-view-home-docs__icon',
                viewBox: '0 0 48 48',
                attributes: {'aria-hidden': 'true'},
                _icons[i],
              ),
              h3([.text(title)]),
              p([RichComponentShared(text)]),
            ]),
        ]),
      ]);

  Component _startSubView(_Texts t) {
    final paths = [
      _spec,
      // The first tutorial of Flutter.
      _page(
        '${site.docs.implementations.firstWhere((e) => e.name == 'flutter').tutorials.first.path}/index.md',
      ),
      // The first tutorial of Jaspr.
      _page(
        '${site.docs.implementations.firstWhere((e) => e.name == 'jaspr').tutorials.first.path}/index.md',
      ),
      _page('guides/adopting-kitsune.md'),
      _page('agents/index.md'),
    ];
    return section(classes: 'welcome-view-home-docs__section', [
      h2([.text(t.startTitle)]),
      div(classes: 'welcome-view-home-docs__paths', [
        for (final (i, (who, what)) in t.paths.indexed)
          a(href: paths[i], classes: 'welcome-view-home-docs__path', [
            span(classes: 'welcome-view-home-docs__who', [.text(who)]),
            span(classes: 'welcome-view-home-docs__what', [.text(what)]),
          ]),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.welcome-view-home-docs').styles(raw: {'margin-bottom': '3rem'}),
    css('.welcome-view-home-docs h2').styles(
      raw: {
        'font-size': 'clamp(1.6rem, 3.2vw, 2.2rem)',
        'line-height': '1.2',
        'letter-spacing': '-0.015em',
        'margin': '0 0 0.75rem',
      },
    ),
    css('.welcome-view-home-docs h3')
        .styles(raw: {'margin': '0 0 0.4rem', 'font-size': '1.1rem'}),
    css('.welcome-view-home-docs code').styles(
      raw: {
        'font-family': StylesConstantConfig.mono,
        'font-size': '0.88em',
        'background': StylesConstantConfig.bgSoft,
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '6px',
        'padding': '0.05em 0.35em',
      },
    ),
    css('.welcome-view-home-docs__section')
        .styles(raw: {'padding': '4.5rem 0 1rem'}),
    css('.welcome-view-home-docs__copy')
        .styles(raw: {'max-width': '44rem', 'margin-bottom': '2rem'}),
    css('.welcome-view-home-docs__copy p').styles(
      raw: {
        'color': StylesConstantConfig.fgSoft,
        'font-size': '1.08rem',
        'margin': '0',
      },
    ),
    css('.welcome-view-home-docs__hero').styles(
      raw: {
        'display': 'grid',
        'grid-template-columns': 'minmax(0, 1.15fr) minmax(0, 1fr)',
        'gap': '3rem',
        'align-items': 'center',
        'padding': '2.5rem 0 1.5rem',
      },
    ),
    css('.welcome-view-home-docs__eyebrow').styles(
      raw: {
        'margin': '0 0 1rem',
        'font-size': '0.85rem',
        'font-weight': '600',
        'letter-spacing': '0.06em',
        'text-transform': 'uppercase',
        'color': StylesConstantConfig.accent,
      },
    ),
    css('.welcome-view-home-docs__hero h1').styles(
      raw: {
        'font-size': 'clamp(2.3rem, 5.2vw, 3.7rem)',
        'line-height': '1.05',
        'letter-spacing': '-0.03em',
        'margin': '0 0 1.25rem',
      },
    ),
    css('.welcome-view-home-docs__hero h1 span').styles(
      raw: {
        'display': 'block',
        // The gradient is painted only inside the box: without this room, the
        // tight line cuts the tails of the letters (g, y).
        'padding-bottom': '0.15em',
        'margin-bottom': '-0.15em',
        'background':
            'linear-gradient(90deg, ${StylesConstantConfig.accent}, color-mix(in srgb, ${StylesConstantConfig.accent} 45%, ${StylesConstantConfig.important}))',
        '-webkit-background-clip': 'text',
        'background-clip': 'text',
        'color': 'transparent',
      },
    ),
    css('.welcome-view-home-docs__lead').styles(
      raw: {
        'font-size': '1.2rem',
        'color': StylesConstantConfig.fgSoft,
        'max-width': '34rem',
        'margin': '0 0 2rem',
      },
    ),
    css(
      '.welcome-view-home-docs__actions',
    ).styles(raw: {'display': 'flex', 'flex-wrap': 'wrap', 'gap': '0.75rem'}),
    // The hero builds its boxes one inside another, keeps them a while, and
    // starts again; a pointer over it holds it still.
    css('.welcome-view-home-docs__art .nest-component-home-docs__box').styles(
      raw: {
        'animation': 'welcome-view-home-docs__build 10s cubic-bezier(0.2, 0.8, 0.2, 1.2) infinite both',
      },
    ),
    css(
      '.welcome-view-home-docs__art:hover .nest-component-home-docs__box, .welcome-view-home-docs__art:hover .nest-component-home-docs__logo',
    ).styles(raw: {'animation-play-state': 'paused'}),
    css.keyframes('welcome-view-home-docs__build', {
      '0%': Styles(raw: {'opacity': '0', 'transform': 'scale(0.85)'}),
      '7%, 80%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '88%, 100%': Styles(raw: {'opacity': '0', 'transform': 'scale(0.94)'}),
    }),
    css.keyframes('welcome-view-home-docs__fox', {
      '0%': Styles(raw: {'opacity': '0', 'transform': 'scale(0.85)'}),
      '7%, 41%, 75%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '24%, 58%': Styles(
        raw: {'opacity': '1', 'transform': 'translateY(-6px)'},
      ),
      '80%': Styles(raw: {'opacity': '1', 'transform': 'none'}),
      '86%, 100%': Styles(raw: {'opacity': '0', 'transform': 'none'}),
    }),
    css('.welcome-view-home-docs__cards, .welcome-view-home-docs__paths')
        .styles(
          raw: {
            'display': 'grid',
            'grid-template-columns': 'repeat(auto-fit, minmax(14rem, 1fr))',
            'gap': '1rem',
          },
        ),
    css('.welcome-view-home-docs__card').styles(
      raw: {
        'padding': '1.3rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '18px',
        'background': StylesConstantConfig.bg,
        'transition': 'transform 0.2s, box-shadow 0.2s',
      },
    ),
    css('.welcome-view-home-docs__card:hover').styles(
      raw: {
        'transform': 'translateY(-3px)',
        'box-shadow': '0 12px 28px rgb(0 0 0 / 0.08)',
      },
    ),
    css('.welcome-view-home-docs__card p')
        .styles(raw: {'margin': '0', 'color': StylesConstantConfig.fgSoft}),
    css('.welcome-view-home-docs__icon').styles(
      raw: {
        'width': '2.6rem',
        'height': '2.6rem',
        'margin-bottom': '0.6rem',
        'fill': 'none',
        'stroke': StylesConstantConfig.accent,
        'stroke-width': '2.5',
        'stroke-linecap': 'round',
        'stroke-linejoin': 'round',
      },
    ),
    css('.welcome-view-home-docs__path').styles(
      raw: {
        'display': 'grid',
        'gap': '0.3rem',
        'padding': '1.2rem 1.3rem',
        'border-radius': '18px',
        'border': '1px solid ${StylesConstantConfig.line}',
        'background':
            'linear-gradient(135deg, ${StylesConstantConfig.accentSoft}, ${StylesConstantConfig.bg} 70%)',
        'color': StylesConstantConfig.fg,
        'text-decoration': 'none',
        'transition': 'transform 0.2s, border-color 0.2s',
      },
    ),
    css('.welcome-view-home-docs__path:hover').styles(
      raw: {
        'transform': 'translateY(-3px)',
        'border-color': StylesConstantConfig.accent,
      },
    ),
    css('.welcome-view-home-docs__who')
        .styles(raw: {'font-weight': '700', 'font-size': '1.1rem'}),
    css('.welcome-view-home-docs__who::after')
        .styles(raw: {'content': '" →"', 'color': StylesConstantConfig.accent}),
    css('.welcome-view-home-docs__what')
        .styles(raw: {'color': StylesConstantConfig.fgSoft}),
    css('.welcome-view-home-docs__art .nest-component-home-docs__box')
        .styles(raw: {'animation-delay': 'calc(0.05s + var(--i) * 0.15s)'}),
    css('.welcome-view-home-docs__art .nest-component-home-docs__logo').styles(
      raw: {
        'animation':
            'welcome-view-home-docs__fox 10s 1s ease-in-out infinite both',
      },
    ),
    css('.welcome-view-home-docs__path:focus-visible').styles(
      raw: {
        'outline':
            '3px solid color-mix(in srgb, ${StylesConstantConfig.accent} 55%, transparent)',
        'outline-offset': '2px',
      },
    ),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.welcome-view-home-docs__hero')
          .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
      css('.welcome-view-home-docs__art').styles(raw: {'max-width': '22rem'}),
      css('.welcome-view-home-docs__section')
          .styles(raw: {'padding-top': '3rem'}),
    ]),
    css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
      css('.welcome-view-home-docs *').styles(
        raw: {'animation': 'none !important', 'transition': 'none !important'},
      ),
    ]),
  ];
}

/// Predictable, grows without mess, the same everywhere, checks itself.
const List<List<Component>> _icons = [
  [
    circle(cx: '21', cy: '21', r: '12', []),
    path(d: 'M30 30 L41 41', []),
    path(d: 'M15 21 h12 M21 15 v12', []),
  ],
  [
    rect(x: '6', y: '30', width: '10', height: '12', rx: '2', []),
    rect(x: '19', y: '20', width: '10', height: '22', rx: '2', []),
    rect(x: '32', y: '8', width: '10', height: '34', rx: '2', []),
  ],
  [
    rect(x: '6', y: '8', width: '22', height: '16', rx: '3', []),
    rect(x: '30', y: '14', width: '12', height: '22', rx: '3', []),
    rect(x: '10', y: '28', width: '16', height: '12', rx: '3', []),
    circle(cx: '24', cy: '24', r: '4', []),
  ],
  [
    path(d: 'M24 5 L40 11 V23 C40 33 33 40 24 43 C15 40 8 33 8 23 V11 Z', []),
    path(d: 'M17 24 L22 29 L32 18', []),
  ],
];

// ---------------------------------------------------------------- the texts

typedef _Column = ({String id, String name, List<String> chips});
typedef _Level = ({String name, String folder, String text, String example});

final class _Texts {
  const _Texts({
    required this.version,
    required this.title1,
    required this.title2,
    required this.lead,
    required this.ctaHow,
    required this.ctaSpec,
    required this.messTitle,
    required this.messText,
    required this.messToggle,
    required this.messy,
    required this.tidy,
    required this.messyCaption,
    required this.tidyCaption,
    required this.columns,
    required this.levelsTitle,
    required this.levelsText,
    required this.levels,
    required this.door,
    required this.flowText,
    required this.whyTitle,
    required this.why,
    required this.startTitle,
    required this.paths,
  });

  final String version, title1, title2, lead, ctaHow, ctaSpec;
  final String messTitle, messText, messToggle, messy, tidy;
  final String messyCaption, tidyCaption;
  final List<_Column> columns;
  final String levelsTitle, levelsText, door;
  final List<_Level> levels;
  final String flowText;
  final String whyTitle;
  final List<(String, String)> why;
  final String startTitle;
  final List<(String, String)> paths;
}

const _texts = <String, _Texts>{
  'es': _Texts(
    version: 'versión',
    title1: 'Un lugar para cada cosa. ',
    title2: 'Y cada cosa en su lugar.',
    lead:
        'Kitsune es una forma de ordenar un proyecto de software para que siga '
        'siendo fácil de entender cuando crece: con *más personas, más '
        'funciones y más años encima*. Sirve igual en una app, una web o un '
        'servidor, y en cualquier lenguaje.',
    ctaHow: 'Descubre cómo funciona',
    ctaSpec: 'Leer la especificación',
    messTitle: 'Todo proyecto empieza ordenado',
    messText:
        'Al principio, todo el mundo sabe dónde está cada cosa. Luego llegan '
        'más funciones, más reglas y más personas, y cada una guarda las cosas '
        'donde le resulta cómodo. Un día, cambiar algo pequeño da miedo. '
        'Kitsune *decide de antemano dónde va cada cosa*, para que nadie '
        'tenga que decidirlo cada vez.',
    messToggle: 'Ver el proyecto sin reglas o con Kitsune',
    messy: 'Sin reglas',
    tidy: 'Con Kitsune',
    messyCaption:
        'Cada cosa donde cayó: para cambiar una, hay que tocar muchas.',
    tidyCaption: 'Cada cosa en su zona: sabes dónde buscar y qué vas a tocar.',
    columns: [
      (
        id: 'configs',
        name: 'Los ajustes',
        chips: ['nombre de la app', 'colores', 'dirección del servidor'],
      ),
      (
        id: 'core',
        name: 'El corazón',
        chips: [
          'reglas del negocio',
          'tareas',
          'pagos',
          'validar un correo',
          'guardar en la base de datos',
          'pedir datos a internet',
        ],
      ),
      (
        id: 'interface',
        name: 'Entrada y salida',
        chips: [
          'pantalla de inicio',
          'botón de pagar',
          'ruta de la API',
          'comando de terminal',
          'formulario',
        ],
      ),
    ],
    levelsTitle: 'Todo es una caja dentro de otra',
    levelsText:
        'En Kitsune hay una sola idea que aprender: cada carpeta es una caja, '
        'y solo hay *dos tipos de caja*. La que tiene nombre, que organiza, y '
        '`container/`, que guarda los archivos y siempre es la última. Las '
        'cajas principales *son las mismas en todos los proyectos*; las demás '
        'las pone el equipo.',
    levels: [
      (
        name: 'Capa',
        folder: 'core/',
        text:
            'Las tres grandes zonas del proyecto: *los ajustes, el corazón y '
            'la entrada y salida*. Son tres en todos los proyectos, ni una '
            'más.',
        example: 'configs/  ·  core/  ·  interface/',
      ),
      (
        name: 'Parte',
        folder: 'uses/',
        text:
            'El corazón se divide siempre en las mismas tres partes: *lo que '
            'se promete, cómo se cumple y lo que habla con el exterior*.',
        example: 'core/rules/  ·  core/uses/  ·  core/infra/',
      ),
      (
        name: 'Estructura',
        folder: 'services/',
        text:
            'Agrupa las piezas *por lo que son*: servicios, datos, '
            'adaptadores… Cada tipo de pieza tiene su sitio.',
        example: 'core/uses/services/',
      ),
      (
        name: 'Dominio',
        folder: 'tasks/',
        text:
            'El tema del negocio: tareas, pagos, usuarios. *Lo pone el '
            'equipo*, según lo que haga su proyecto, y puede tener otros '
            'dentro.',
        example: 'core/uses/services/tasks/',
      ),
      (
        name: 'container/',
        folder: 'container/',
        text:
            'La última caja, siempre con el mismo nombre: guarda dos archivos '
            'o más, y *ahí se acaba el orden*. No se subdivide.',
        example: 'core/uses/services/tasks/container/',
      ),
    ],
    door:
        'Y cada caja con nombre tiene *una sola puerta*, su archivo barril: lo '
        'de dentro solo se alcanza por ella. En la entrada y salida, el equipo '
        'pone las cajas que necesite y *las escribe en un mapa*, '
        '`kitsune.json`, para que cualquiera sepa qué va en cada una.',
    flowText:
        'Así viaja una petición, de lejos a cerca: primero las tres partes de '
        'un proyecto y cómo se hablan; luego, qué pasa dentro de cada una. El '
        'recorrido es *siempre el mismo*, sin atajos, así que cuando algo '
        'falla se sabe dónde mirar. Pulsa una parte del dibujo para verla de '
        'cerca.',
    whyTitle: 'Por qué ayuda',
    why: [
      (
        'Se sabe dónde está todo',
        'Si sabes qué es una cosa, sabes dónde vive. Y al revés: viendo dónde '
            'vive, sabes qué es.',
      ),
      (
        'Crece sin desordenarse',
        'El archivo número mil se coloca igual que el primero. Lo que crece '
            'es el contenido, no el desorden.',
      ),
      (
        'Igual en todas partes',
        'El corazón es el mismo en una app, una web o un servidor. Solo '
            'cambia por dónde se entra y se sale.',
      ),
      (
        'Se vigila sola',
        'Las reglas tienen pruebas: si algo se sale de su sitio, *la prueba '
            'avisa*, lo haya escrito una persona o un agente de IA.',
      ),
    ],
    startTitle: 'Empieza por aquí',
    paths: [
      ('Quiero entenderla', 'La especificación, capítulo a capítulo.'),
      (
        'Uso Flutter',
        'Un tutorial paso a paso que construye una app de verdad.',
      ),
      (
        'Uso Jaspr',
        'Un tutorial paso a paso que construye un sitio de verdad.',
      ),
      (
        'Tengo un proyecto empezado',
        'Cómo llevar Kitsune a un código que ya existe.',
      ),
      (
        'Trabajo con agentes de IA',
        'Qué leen, qué se les pide y cómo se '
            'comprueba.',
      ),
    ],
  ),
  'en': _Texts(
    version: 'version',
    title1: 'A place for everything. ',
    title2: 'And everything in its place.',
    lead:
        'Kitsune is a way of organizing a software project so that it stays '
        'easy to understand as it grows: with *more people, more features and '
        'more years behind it*. It works the same in an app, a website or a '
        'server, and in any language.',
    ctaHow: 'See how it works',
    ctaSpec: 'Read the specification',
    messTitle: 'Every project starts tidy',
    messText:
        'At first, everyone knows where everything is. Then come more features, '
        'more rules and more people, and each one puts things wherever is '
        'convenient. One day, changing something small is scary. Kitsune '
        '*decides beforehand where each thing goes*, so nobody has to decide '
        'it every time.',
    messToggle: 'See the project without rules or with Kitsune',
    messy: 'No rules',
    tidy: 'With Kitsune',
    messyCaption:
        'Everything where it fell: to change one thing, you touch many.',
    tidyCaption:
        'Everything in its area: you know where to look and what you will '
        'touch.',
    columns: [
      (
        id: 'configs',
        name: 'The settings',
        chips: ['app name', 'colours', 'server address'],
      ),
      (
        id: 'core',
        name: 'The heart',
        chips: [
          'business rules',
          'tasks',
          'payments',
          'check an email',
          'save to the database',
          'fetch from the internet',
        ],
      ),
      (
        id: 'interface',
        name: 'In and out',
        chips: [
          'home screen',
          'pay button',
          'API route',
          'terminal command',
          'form',
        ],
      ),
    ],
    levelsTitle: 'Everything is a box inside another',
    levelsText:
        'Kitsune has a single idea to learn: every folder is a box, and there '
        'are only *two kinds of box*. The one with a name, which organizes, '
        'and `container/`, which holds the files and is always the last. The '
        'main boxes *are the same in every project*; the team adds the rest.',
    levels: [
      (
        name: 'Layer',
        folder: 'core/',
        text:
            'The three big areas of the project: *the settings, the heart and '
            'the way in and out*. There are three in every project, not one more.',
        example: 'configs/  ·  core/  ·  interface/',
      ),
      (
        name: 'Part',
        folder: 'uses/',
        text:
            'The heart is always split into the same three parts: *what is '
            'promised, how it is done, and what talks to the outside*.',
        example: 'core/rules/  ·  core/uses/  ·  core/infra/',
      ),
      (
        name: 'Structure',
        folder: 'services/',
        text:
            'Groups the pieces *by what they are*: services, data, '
            'adapters… Each kind of piece has its place.',
        example: 'core/uses/services/',
      ),
      (
        name: 'Domain',
        folder: 'tasks/',
        text:
            'The business topic: tasks, payments, users. *The team adds it*, '
            'according to what its project does, and it can hold others inside.',
        example: 'core/uses/services/tasks/',
      ),
      (
        name: 'container/',
        folder: 'container/',
        text:
            'The last box, always with the same name: it holds two or more '
            'files, and *that is where the order ends*. It is not split any '
            'further.',
        example: 'core/uses/services/tasks/container/',
      ),
    ],
    door:
        'And every box with a name has *a single door*, its barrel file: what '
        'is inside is reached only through it. In the way in and out, the team '
        'adds the boxes it needs and *writes them in a map*, `kitsune.json`, '
        'so anyone knows what goes in each one.',
    flowText:
        'This is how a request travels, from far to near: first the three '
        'parts of a project and how they talk; then what happens inside each '
        'one. The route is *always the same*, with no shortcuts, so when '
        'something fails you know where to look. Press a part of the drawing '
        'to see it up close.',
    whyTitle: 'Why it helps',
    why: [
      (
        'You know where everything is',
        'If you know what something is, you know where it lives. And the '
            'other way round: seeing where it lives, you know what it is.',
      ),
      (
        'It grows without a mess',
        'File number one thousand is placed like the first one. What grows is '
            'the content, not the mess.',
      ),
      (
        'The same everywhere',
        'The heart is the same in an app, a website or a server. Only the '
            'way in and out changes.',
      ),
      (
        'It watches itself',
        'The rules have tests: if something leaves its place, *the test '
            'says so*, whether a person or an AI agent wrote it.',
      ),
    ],
    startTitle: 'Start here',
    paths: [
      ('I want to understand it', 'The specification, chapter by chapter.'),
      ('I use Flutter', 'A step-by-step tutorial that builds a real app.'),
      ('I use Jaspr', 'A step-by-step tutorial that builds a real site.'),
      (
        'I have a project already',
        'How to bring Kitsune into code that already exists.',
      ),
      (
        'I work with AI agents',
        'What they read, what is asked of them and '
            'how it is checked.',
      ),
    ],
  ),
};
