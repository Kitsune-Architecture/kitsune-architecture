/// The welcome page of each language (`/es/`, `/en/`): what Kitsune is,
/// told without the technical words of the specification. The drawing of the
/// hero moves with its styles alone, and three pieces move by themselves in
/// the browser: the board, the forms of a project and the journey. Without
/// the browser's code everything is still there and readable: the board is
/// tidy, the forms are told in order and the journey is the whole map and a
/// numbered list.
///
/// The links are built from the routes of the site, so `check_links` sees
/// them like any other.
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/board_welcome_view_home_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/boxes_welcome_view_home_docs.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/forms_welcome_view_home_docs.dart';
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
      section(classes: 'welcome-view-home-docs__hero', [
        _heroSubView(t),
        div(
          classes: 'welcome-view-home-docs__art',
          attributes: {'aria-hidden': 'true'},
          [BoxesWelcomeViewHomeDocs(logo: site.url('logo-192.png'))],
        ),
      ]),
      section(id: 'w-problem', classes: 'welcome-view-home-docs__section', [
        _copySubView(t.messTitle, t.messText),
        BoardWelcomeViewHomeDocs(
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
                boxes: [
                  for (final b in c.boxes)
                    BoxBoardWelcomeHomeDocs(folder: b.folder, chips: b.chips),
                ],
              ),
          ],
        ),
      ]),
      section(id: 'w-how', classes: 'welcome-view-home-docs__section', [
        _copySubView(t.formsTitle, t.formsText),
        FormsWelcomeViewHomeDocs(
          title: t.formsToggle,
          forms: [
            for (final f in t.forms)
              FormWelcomeHomeDocs(
                name: f.name,
                folders: f.folders,
                text: f.text,
              ),
          ],
          fixedTitle: t.fixedTitle,
          fixedText: t.fixedText,
          teamTitle: t.teamTitle,
          teamText: t.teamText,
          rules: t.rules,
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

  Component _heroSubView(_Texts t) => div([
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
      css('.welcome-view-home-docs__art').styles(raw: {'max-width': '26rem'}),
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

typedef _Box = ({String folder, List<String> chips});
typedef _Column = ({String id, String name, List<_Box> boxes});
typedef _Form = ({String name, List<String> folders, String text});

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
    required this.formsTitle,
    required this.formsText,
    required this.formsToggle,
    required this.forms,
    required this.fixedTitle,
    required this.fixedText,
    required this.teamTitle,
    required this.teamText,
    required this.rules,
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
  final String formsTitle, formsText, formsToggle;
  final List<_Form> forms;
  final String fixedTitle, fixedText, teamTitle, teamText, rules;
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
    tidyCaption: 'Cada cosa en su caja: sabes dónde buscar y qué vas a tocar.',
    columns: [
      (
        id: 'configs',
        name: 'Los ajustes',
        boxes: [
          (folder: 'constants/', chips: ['nombre de la app', 'colores']),
          (folder: 'environments/', chips: ['dirección del servidor']),
        ],
      ),
      (
        id: 'core',
        name: 'El corazón',
        boxes: [
          (folder: 'rules/', chips: ['qué es una tarea', 'cuándo vence']),
          (folder: 'uses/', chips: ['guardar una tarea', 'cobrar un pago']),
          (folder: 'infra/', chips: ['base de datos', 'internet']),
        ],
      ),
      (
        id: 'interface',
        name: 'Entrada y salida',
        boxes: [
          (folder: 'injections/', chips: ['conexión con el corazón']),
          (folder: 'pages/', chips: ['pantalla de inicio', 'formulario']),
          (folder: 'components/', chips: ['botón de pagar']),
        ],
      ),
    ],
    formsTitle: 'Lo principal es igual en todos. Lo demás lo pones tú',
    formsText:
        'En Kitsune cada carpeta es una caja. Unas pocas son *fijas: las '
        'mismas en todos los proyectos*. Las demás *las pone el equipo*, según '
        'lo que necesite. Mira el mismo proyecto de tareas hecho de tres '
        'formas: solo cambia por dónde se entra.',
    formsToggle: 'El mismo proyecto, de tres formas',
    forms: [
      (
        name: 'Una app',
        folders: ['layouts/', 'pages/', 'components/'],
        text:
            'En *una app* se entra por sus pantallas: `layouts/`, `pages/` y '
            '`components/`.',
      ),
      (
        name: 'Un servidor',
        folders: ['routes/', 'middlewares/'],
        text:
            'En *un servidor* se entra por sus rutas: `routes/` y '
            '`middlewares/`. El corazón no cambia.',
      ),
      (
        name: 'Una terminal',
        folders: ['commands/'],
        text:
            'En *una terminal* se entra por sus comandos: `commands/`. El '
            'corazón no cambia.',
      ),
    ],
    fixedTitle: 'Cajas fijas',
    fixedText:
        'Las tres zonas, las tres partes del corazón, los grupos de `rules/` y '
        '`uses/`, y la conexión entre la entrada y el corazón, `injections/`. '
        'No se renombran ni se quitan.',
    teamTitle: 'Cajas del equipo',
    teamText:
        'Los temas del negocio, como `tasks/`, y las cajas de los ajustes, de '
        '`infra/` y de la entrada y salida. Estas se escriben en un mapa, '
        '`kitsune.json`, para que cualquiera sepa qué va en cada una.',
    rules:
        'Fijas o del equipo, todas siguen las mismas reglas: cada una tiene '
        '*una sola puerta*, su archivo barril. Y cuando una guarda dos '
        'archivos o más, van juntos en `container/`, donde se acaba el orden.',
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
        'Everything in its box: you know where to look and what you will '
        'touch.',
    columns: [
      (
        id: 'configs',
        name: 'The settings',
        boxes: [
          (folder: 'constants/', chips: ['app name', 'colours']),
          (folder: 'environments/', chips: ['server address']),
        ],
      ),
      (
        id: 'core',
        name: 'The heart',
        boxes: [
          (folder: 'rules/', chips: ['what a task is', 'when it is overdue']),
          (folder: 'uses/', chips: ['save a task', 'take a payment']),
          (folder: 'infra/', chips: ['database', 'internet']),
        ],
      ),
      (
        id: 'interface',
        name: 'In and out',
        boxes: [
          (folder: 'injections/', chips: ['wiring to the heart']),
          (folder: 'pages/', chips: ['home screen', 'form']),
          (folder: 'components/', chips: ['pay button']),
        ],
      ),
    ],
    formsTitle: 'The main part is the same in all. The rest is up to you',
    formsText:
        'In Kitsune every folder is a box. A few are *fixed: the same in every '
        'project*. *The team adds the rest*, according to what it needs. Look '
        'at the same tasks project made in three forms: only the way in '
        'changes.',
    formsToggle: 'The same project, in three forms',
    forms: [
      (
        name: 'An app',
        folders: ['layouts/', 'pages/', 'components/'],
        text:
            'In *an app* the way in is its screens: `layouts/`, `pages/` and '
            '`components/`.',
      ),
      (
        name: 'A server',
        folders: ['routes/', 'middlewares/'],
        text:
            'In *a server* the way in is its routes: `routes/` and '
            '`middlewares/`. The heart does not change.',
      ),
      (
        name: 'A terminal',
        folders: ['commands/'],
        text:
            'In *a terminal* the way in is its commands: `commands/`. The '
            'heart does not change.',
      ),
    ],
    fixedTitle: 'Fixed boxes',
    fixedText:
        'The three areas, the three parts of the heart, the groups of `rules/` '
        'and `uses/`, and the wiring between the way in and the heart, '
        '`injections/`. They are not renamed or removed.',
    teamTitle: 'Boxes the team adds',
    teamText:
        'The topics of the business, such as `tasks/`, and the boxes of the '
        'settings, of `infra/` and of the way in and out. These are written in '
        'a map, `kitsune.json`, so anyone knows what goes in each one.',
    rules:
        'Fixed or added by the team, they all follow the same rules: each one '
        'has *a single door*, its barrel file. And when one keeps two or more '
        'files, they go together in `container/`, where the order ends.',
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
