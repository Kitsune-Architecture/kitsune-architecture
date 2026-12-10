/// The welcome page of each language (`/es/`, `/en/`): what Kitsune is,
/// told without the technical words of the specification, with animations
/// that `web/welcome.js` drives. Without the script everything is still
/// there and readable: the board is tidy, the six levels are a list and the
/// journey is the whole map and a numbered list.
///
/// The links are built from the routes of the site, so `check_links` sees
/// them like any other.
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'site.dart';

Component welcome(Site site, String lang) =>
    RawText(_html(site, lang, _texts[lang]!));

/// The landing page at `/`, which has no language: the fox above the
/// choice of language.
Component landingArt(Site site) => RawText(
  '<img class="w-landing-fox" src="${site.url('logo-192.png')}" alt="" '
  'width="128" height="128">',
);

String _e(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Text with `*bold*` and `` `code` `` marks, escaped.
String _rich(String s) =>
    _e(s)
        .replaceAllMapped(RegExp(r'\*([^*]+)\*'), (m) => '<b>${m[1]}</b>')
        .replaceAllMapped(RegExp('`([^`]+)`'), (m) => '<code>${m[1]}</code>');

String _html(Site site, String lang, _Texts t) {
  String page(String path) => site.url(routeOf(lang, path));
  final current = site.current;
  final spec = page('${current.path}/index.md');
  final b = StringBuffer();

  // ------------------------------------------------------------------ hero
  b.write('''
<div class="welcome">
<section class="w-hero">
  <div class="w-hero-text">
    <p class="w-eyebrow">Kitsune Architecture · ${_e(t.version)} ${_e(current.version)}</p>
    <h1>${_e(t.title1)}<span>${_e(t.title2)}</span></h1>
    <p class="w-lead">${_rich(t.lead)}</p>
    <div class="w-actions">
      <a class="w-btn w-btn-main" href="#w-how">${_e(t.ctaHow)}</a>
      <a class="w-btn" href="$spec">${_e(t.ctaSpec)}</a>
    </div>
  </div>
  <div class="w-hero-art" aria-hidden="true">
    ${_nest(t.levels.map((l) => l.folder).toList(), site.url('logo-192.png'))}
  </div>
</section>
''');

  // --------------------------------------------------------------- the mess
  b.write('''
<section class="w-section w-mess" id="w-problem">
  <div class="w-copy">
    <h2>${_e(t.messTitle)}</h2>
    <p>${_rich(t.messText)}</p>
  </div>
  <div class="w-stage">
    <div class="w-toggle" role="group" aria-label="${_e(t.messToggle)}">
      <button type="button" data-mode="messy" aria-pressed="false">${_e(t.messy)}</button>
      <button type="button" data-mode="tidy" aria-pressed="true">${_e(t.tidy)}</button>
    </div>
    <div class="w-board" data-board>
      <svg class="w-tangle" aria-hidden="true"></svg>
''');
  for (final col in t.columns) {
    b.write('''
      <div class="w-col w-col-${col.id}">
        <p class="w-col-name">${_e(col.name)} <code>${col.id}/</code></p>
''');
    for (final chip in col.chips) {
      b.write('        <span class="w-chip">${_e(chip)}</span>\n');
    }
    b.write('      </div>\n');
  }
  b.write('''
    </div>
    <p class="w-caption" aria-live="polite" data-caption-messy="${_e(t.messyCaption)}" data-caption-tidy="${_e(t.tidyCaption)}">${_e(t.tidyCaption)}</p>
  </div>
</section>
''');

  // ------------------------------------------------------------ the levels
  b.write('''
<section class="w-section w-levels" id="w-how">
  <div class="w-copy">
    <h2>${_e(t.levelsTitle)}</h2>
    <p>${_rich(t.levelsText)}</p>
  </div>
  <div class="w-levels-ui">
    <div class="w-levels-art" aria-hidden="true">
      ${_nest(t.levels.map((l) => l.name).toList(), null)}
    </div>
    <div class="w-levels-card">
      <div class="w-tabs" role="tablist" aria-label="${_e(t.levelsTitle)}">
''');
  for (var i = 0; i < t.levels.length; i++) {
    final l = t.levels[i];
    b.write(
      '        <button type="button" role="tab" id="w-tab-${i + 1}" '
      'aria-controls="w-level-${i + 1}" aria-selected="${i == 0}" '
      'data-level="${i + 1}"><span>${i + 1}</span> ${_e(l.name)}</button>\n',
    );
  }
  b.write('      </div>\n');
  for (var i = 0; i < t.levels.length; i++) {
    final l = t.levels[i];
    b.write('''
      <div class="w-level" role="tabpanel" id="w-level-${i + 1}" aria-labelledby="w-tab-${i + 1}" data-level="${i + 1}">
        <h3><span class="w-num">${i + 1}</span> ${_e(l.name)}</h3>
        <p>${_rich(l.text)}</p>
        <p class="w-path"><code>${_e(l.example)}</code></p>
      </div>
''');
  }
  b.write('''
      <p class="w-door">${_rich(t.door)}</p>
    </div>
  </div>
</section>
''');

  // ----------------------------------------------------------- the journey
  // One map with a camera. From afar it shows the three parts of a project
  // and how they talk; closer, what is inside the one in front. The script
  // moves the camera and the dot; without it, the whole map is shown.
  b.write('''
<section class="w-section w-flow" id="w-journey">
  <div class="w-copy">
    <h2>${_e(t.flowTitle)}</h2>
    <p>${_rich(t.flowText)}</p>
  </div>
''');
  b.write(journeyMap(lang));
  b.write('</section>\n');

  // ------------------------------------------------------------ why it helps
  b.write('''
<section class="w-section w-why">
  <h2>${_e(t.whyTitle)}</h2>
  <div class="w-cards">
''');
  for (var i = 0; i < t.why.length; i++) {
    final (title, text) = t.why[i];
    b.write('''
    <div class="w-card">
      ${_icons[i]}
      <h3>${_e(title)}</h3>
      <p>${_rich(text)}</p>
    </div>
''');
  }
  b.write('''
  </div>
</section>
''');

  // ----------------------------------------------------------- where to go
  final paths = [
    (t.paths[0], spec),
    (t.paths[1], page('tutorials/flutter/index.md')),
    (t.paths[2], page('guides/adopting-kitsune.md')),
    (t.paths[3], page('agents/index.md')),
  ];
  b.write('''
<section class="w-section w-start">
  <h2>${_e(t.startTitle)}</h2>
  <div class="w-paths">
''');
  for (final ((who, what), href) in paths) {
    b.write('''
    <a class="w-path-card" href="$href">
      <span class="w-path-who">${_e(who)}</span>
      <span class="w-path-what">${_e(what)}</span>
    </a>
''');
  }
  b.write('''
  </div>
</section>
</div>
''');
  return b.toString();
}

/// Boxes inside boxes, one per label, the outermost first. With [logo], the
/// fox sits in the innermost one.
String _nest(List<String> labels, String? logo) {
  final b = StringBuffer();
  for (var i = 0; i < labels.length; i++) {
    b.write(
      '<div class="w-box w-box-${i + 1}" data-level="${i + 1}">'
      '<span class="w-box-label">${_e(labels[i])}</span>',
    );
  }
  if (logo != null) {
    b.write('<img class="w-fox" src="$logo" alt="" width="96" height="96">');
  }
  b.write('</div>' * labels.length);
  return b.toString();
}

// The journey, as a map 1330 × 760. Three parts: the screen on the left,
// the heart in the middle and the settings above. Every box inside the
// heart is 170 × 72, in four columns (x 460, 670, 880, 1090) and three rows
// (y 330, 470, 610); the end of a step is the centre of its box, and the
// points in between keep the dot on the wires. The wires: `go` on the way
// there, `back` on the way back, `ask` a consultation (the settings, the
// rules), which goes and comes back.

const _world = [0, 0, 1330, 760];

const _zones = <String, (int, int, int, int)>{
  'configs': (950, 20, 340, 170),
  'ui': (40, 250, 300, 470),
  'core': (420, 250, 870, 470),
};

/// Where the big name of each part goes, for the far view.
const _zoneNames = <String, (int, int)>{
  'configs': (1120, 105),
  'ui': (190, 410),
  'core': (900, 500),
};

const _nodes = <String, (int, int)>{
  'door': (460, 330),
  'service': (670, 330),
  'outside': (880, 330),
  'origin': (1090, 330),
  'policy': (880, 470),
  'adapter': (1090, 470),
  'response': (670, 610),
  'data': (880, 610),
};

/// What the settings hold, two by two.
const _chips = [(965, 74), (1125, 74), (965, 126), (1125, 126)];

const _outerAsk = ['M190 250 V105 H950', 'M965 330 V190'];
const _coreGo = [
  'M630 366 H670',
  'M840 366 H880',
  'M1050 366 H1090',
  'M1175 402 V470',
  'M1175 542 V646 H1050',
];
const _coreBack = ['M880 646 H840', 'M670 646 H545 V402'];
const _coreAsk = ['M965 542 V610'];

// Inside the screen, top to bottom: the view (y 292–410, its button at 352),
// logic/ (450) and the injection (600), all centred on x 190. Down to logic/
// at x 210 and back at x 170. The injection reaches the door from below
// (x 500), and the answer comes back from the door to logic/ (y 486).
const _uiNodes = <String, (int, int)>{
  'logic': (105, 450),
  'injection': (105, 600),
};
const _uiGo = ['M210 410 V450', 'M190 522 V600'];
const _uiBack = ['M170 450 V410'];
const _outerGo = ['M275 636 H500 V402'];
const _outerBack = ['M460 386 H380 V486 H275'];

/// The buttons above the map: each part, and the step where it starts.
const _scenes = [('all', 0), ('ui', 1), ('core', 5), ('configs', 12)];

/// A step: the part the camera looks at, the parts whose inside is shown if
/// they are not just that one, the boxes that light up, the colour of the
/// dot, its way along the wires, and what the camera frames (x y width
/// height) on a wide screen and on a phone.
typedef _Step = ({
  String scene,
  String? zone,
  String on,
  String dot,
  String path,
  String wide,
  String close,
});

const List<_Step> _steps = [
  (
    scene: 'all',
    zone: null,
    on: 'ui core configs',
    dot: 'go',
    path: '960,105 190,105 190,250',
    wide: '0 0 1330 760',
    close: '0 0 1330 760',
  ),
  (
    scene: 'ui',
    zone: null,
    on: 'button',
    dot: 'go',
    path: '190,374',
    wide: '20 230 630 500',
    close: '30 240 320 490',
  ),
  (
    scene: 'ui',
    zone: null,
    on: 'logic',
    dot: 'go',
    path: '190,374 210,374 210,486 190,486',
    wide: '20 230 630 500',
    close: '30 240 320 490',
  ),
  (
    scene: 'ui',
    zone: null,
    on: 'injection',
    dot: 'go',
    path: '190,486 190,636',
    wide: '20 230 630 500',
    close: '30 240 320 490',
  ),
  (
    scene: 'all',
    zone: 'ui',
    on: 'door',
    dot: 'go',
    path: '190,636 500,636 500,366 545,366',
    wide: '20 230 650 500',
    close: '30 240 640 490',
  ),
  (
    scene: 'core',
    zone: null,
    on: 'service',
    dot: 'go',
    path: '545,356 545,366 755,366',
    wide: '400 230 910 510',
    close: '440 290 420 150',
  ),
  (
    scene: 'core',
    zone: null,
    on: 'outside',
    dot: 'go',
    path: '755,366 965,366 965,190 965,366',
    wide: '400 10 910 730',
    close: '800 10 480 420',
  ),
  (
    scene: 'core',
    zone: null,
    on: 'origin adapter data',
    dot: 'go',
    path: '965,366 1175,366 1175,646 965,646',
    wide: '400 230 910 510',
    close: '860 310 420 400',
  ),
  (
    scene: 'core',
    zone: null,
    on: 'policy data',
    dot: 'go',
    path: '965,646 965,506',
    wide: '400 230 910 510',
    close: '860 450 420 260',
  ),
  (
    scene: 'core',
    zone: null,
    on: 'response',
    dot: 'back',
    path: '965,506 965,646 755,646',
    wide: '400 230 910 510',
    close: '650 450 420 260',
  ),
  (
    scene: 'all',
    zone: 'ui core',
    on: 'door logic',
    dot: 'back',
    path: '755,646 545,646 545,386 380,386 380,486 190,486',
    wide: '0 0 1330 760',
    close: '30 240 640 490',
  ),
  (
    scene: 'ui',
    zone: null,
    on: 'button',
    dot: 'back',
    path: '190,486 170,486 170,374 190,374',
    wide: '20 230 630 500',
    close: '30 240 320 490',
  ),
  (
    scene: 'configs',
    zone: null,
    on: 'configs',
    dot: 'ask',
    path: '190,374 190,105 960,105',
    wide: '300 0 1030 590',
    close: '940 10 360 190',
  ),
];

/// Predictable, grows without mess, the same everywhere, checks itself.
const List<String> _icons = [
  '<svg class="w-icon" viewBox="0 0 48 48" aria-hidden="true"><circle cx="21" cy="21" r="12"/><path d="M30 30 L41 41"/><path d="M15 21 h12 M21 15 v12"/></svg>',
  '<svg class="w-icon" viewBox="0 0 48 48" aria-hidden="true"><rect x="6" y="30" width="10" height="12" rx="2"/><rect x="19" y="20" width="10" height="22" rx="2"/><rect x="32" y="8" width="10" height="34" rx="2"/></svg>',
  '<svg class="w-icon" viewBox="0 0 48 48" aria-hidden="true"><rect x="6" y="8" width="22" height="16" rx="3"/><rect x="30" y="14" width="12" height="22" rx="3"/><rect x="10" y="28" width="16" height="12" rx="3"/><circle cx="24" cy="24" r="4"/></svg>',
  '<svg class="w-icon" viewBox="0 0 48 48" aria-hidden="true"><path d="M24 5 L40 11 V23 C40 33 33 40 24 43 C15 40 8 33 8 23 V11 Z"/><path d="M17 24 L22 29 L32 18"/></svg>',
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
    required this.flowTitle,
    required this.flowText,
    required this.nodes,
    required this.steps,
    required this.play,
    required this.prev,
    required this.next,
    required this.whyTitle,
    required this.why,
    required this.startTitle,
    required this.paths,
    required this.coreLabel,
    required this.frameLabel,
    required this.legend,
    required this.scenes,
    required this.zones,
    required this.chips,
    required this.view,
    required this.button,
  });

  final String version, title1, title2, lead, ctaHow, ctaSpec;
  final String messTitle, messText, messToggle, messy, tidy;
  final String messyCaption, tidyCaption;
  final List<_Column> columns;
  final String levelsTitle, levelsText, door;
  final List<_Level> levels;
  final String flowTitle, flowText, coreLabel, play, prev, next;
  final String button;
  final (String, String) view;
  final (String, String) frameLabel;
  final Map<String, (String, String)> zones;
  final List<String> scenes, chips;
  final Map<String, (String, String)> nodes;
  final List<String> legend;
  final List<String> steps;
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
        'más pantallas, más reglas y más personas, y cada una guarda las cosas '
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
        name: 'Lo que se ve',
        chips: [
          'pantalla de inicio',
          'botón de pagar',
          'formulario',
          'menú',
          'lista de tareas',
        ],
      ),
    ],
    levelsTitle: 'Todo es una caja dentro de otra',
    levelsText:
        'En Kitsune hay una sola idea que aprender: cada carpeta es una caja, '
        'y hay *seis tipos de caja*, siempre en el mismo orden. Sabiendo qué '
        'tipo de caja tienes delante, sabes qué puede ir dentro.',
    levels: [
      (
        name: 'Capa',
        folder: 'capa',
        text:
            'Las tres grandes zonas del proyecto: *los ajustes, el corazón y '
            'lo que se ve*. Son tres en todos los proyectos, ni una más.',
        example: 'configs/  ·  core/  ·  interface/',
      ),
      (
        name: 'Sub-capa',
        folder: 'sub-capa',
        text:
            'Divide una zona en partes con un trabajo distinto. En el corazón: '
            '*lo que se promete, cómo se cumple y lo que habla con el '
            'exterior*.',
        example: 'core/rules/  ·  core/uses/  ·  core/infra/',
      ),
      (
        name: 'Estructura',
        folder: 'estructura',
        text:
            'Agrupa las piezas *por lo que son*: servicios, datos, '
            'adaptadores… Cada tipo de pieza tiene su sitio fijo.',
        example: 'core/uses/services/',
      ),
      (
        name: 'Dominio',
        folder: 'dominio',
        text:
            'El tema del negocio: tareas, pagos, usuarios. *Es la única caja '
            'que el equipo crea libremente*, según lo que haga su proyecto.',
        example: 'core/uses/services/tasks/',
      ),
      (
        name: 'Nombre',
        folder: 'nombre',
        text:
            'Cuando un tema reúne muchas piezas, se agrupan *por categoría*: '
            'las que leen, las que escriben, los botones, los campos…',
        example: 'core/uses/services/tasks/reader/',
      ),
      (
        name: 'Genérico',
        folder: 'container/',
        text:
            'La última caja, siempre llamada `container/`: guarda varios '
            'archivos juntos, y *ahí se acaba el orden*. No se subdivide más.',
        example: 'core/uses/services/tasks/reader/container/',
      ),
    ],
    door:
        'Y cada caja tiene *una sola puerta*, su archivo barril: lo de dentro '
        'solo se alcanza por ella. Nadie entra por la ventana.',
    flowTitle: 'Un viaje de ida y vuelta',
    flowText:
        'Así viaja una petición, de lejos a cerca: primero las tres partes de '
        'un proyecto y cómo se hablan; luego, qué pasa dentro de cada una. El '
        'recorrido es *siempre el mismo*, sin atajos, así que cuando algo '
        'falla se sabe dónde mirar. Pulsa una parte del dibujo para verla de '
        'cerca.',
    scenes: ['Panorama', 'La pantalla', 'El corazón', 'Los ajustes'],
    zones: {
      'ui': ('La pantalla', 'interface/'),
      'core': ('El corazón', 'core/'),
      'configs': ('Los ajustes', 'configs/'),
    },
    chips: ['Nombre de la app', 'Versión', 'Servidor', 'Entorno'],
    view: ('La vista', 'page o view'),
    button: 'Guardar tarea',
    coreLabel: 'core/ · el corazón del proyecto',
    frameLabel: ('Lo que organiza', 'quien lo hace'),
    legend: ['Ida', 'Vuelta', 'Consulta: va y vuelve'],
    nodes: {
      'logic': ('La coordinación', 'logic/'),
      'injection': ('La conexión', 'shared/injections/'),
      'door': ('La puerta', 'Consumer Rule'),
      'service': ('Quien lo hace', 'Service Use'),
      'outside': ('La salida', 'core/infra/'),
      'origin': ('El dato crudo', 'Origin Use'),
      'adapter': ('El traductor', 'Adapter Use'),
      'data': ('El dato limpio', 'Data Rule'),
      'policy': ('Las reglas', 'Policy Rule'),
      'response': ('La respuesta', 'ResponseRule<T>'),
    },
    steps: [
      'Desde lejos, un proyecto Kitsune tiene *tres partes*: *la pantalla* '
          '(`interface/`), lo que la persona ve y toca; *el corazón* '
          '(`core/`), donde se hace el trabajo; y *los ajustes* '
          '(`configs/`), lo global de la app. La pantalla pide, el corazón '
          'responde, y los ajustes los leen los dos.',
      'De cerca, en *la pantalla*, *la vista* (una page, o una view dentro '
          'de una page) muestra la app y recibe lo que hace la persona. '
          'Cuando alguien pulsa «Guardar tarea», la vista no guarda nada ella '
          'misma: *se lo pide a su logic/*.',
      '*logic/* coordina lo que pide la vista. Puede ser *el logic/ local* '
          'de esa page o *el global*, en `shared/logic/`: lo decide el '
          'alcance. En una app, además, guarda el estado de la pantalla.',
      'logic/ no construye la puerta del corazón: *la toma de la conexión* '
          '(`shared/injections/`), el único sitio que decide qué pieza '
          'concreta hay detrás de cada puerta.',
      'A través de la conexión, la petición entra en el corazón por *su '
          'única puerta*. La pantalla no sabe qué hay detrás.',
      'Dentro del corazón, la puerta se la pasa a *quien lo hace*, que '
          'organiza el trabajo paso a paso: es el único que coordina a los '
          'demás.',
      'Para guardar o leer, usa *la salida*: la única pieza que habla con el '
          'exterior. Para saber adónde ir, mira *los ajustes*, como la '
          'dirección del servidor.',
      'Llega *el dato crudo*, tal como lo da la fuente. *El traductor* lo '
          'convierte en *el dato limpio*, el que entiende todo el proyecto.',
      'Si hay que decidir algo del negocio («¿esta tarea ya venció?»), se lo '
          'pregunta a *las reglas*, con el dato limpio. Las reglas solo '
          'deciden.',
      'Al final hay *una respuesta, siempre con la misma forma*: salió bien, '
          'con el dato; o salió mal, con el motivo.',
      'La respuesta sale del corazón *por la misma puerta* y vuelve a '
          '*logic/*, que la recibe y decide qué hacer con ella.',
      'Y *la vista* muestra el resultado que le da logic/, sin saber nada '
          'del corazón.',
      'Y *los ajustes*: el nombre de la app, su versión, la dirección del '
          'servidor, el entorno. *No dependen de nadie*: la pantalla y el '
          'corazón solo los leen.',
    ],
    play: 'Desde el principio',
    prev: 'Paso anterior',
    next: 'Paso siguiente',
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
            'cambia lo que se ve.',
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
      ('Uso Flutter', 'Una guía paso a paso que construye una app de verdad.'),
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
        'At first, everyone knows where everything is. Then come more screens, '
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
        name: 'What you see',
        chips: ['home screen', 'pay button', 'form', 'menu', 'task list'],
      ),
    ],
    levelsTitle: 'Everything is a box inside another',
    levelsText:
        'Kitsune has a single idea to learn: every folder is a box, and there '
        'are *six kinds of box*, always in the same order. Knowing which kind '
        'of box you are looking at, you know what can go inside.',
    levels: [
      (
        name: 'Layer',
        folder: 'layer',
        text:
            'The three big areas of the project: *the settings, the heart and '
            'what you see*. There are three in every project, not one more.',
        example: 'configs/  ·  core/  ·  interface/',
      ),
      (
        name: 'Sub-layer',
        folder: 'sub-layer',
        text:
            'Splits an area into parts with different jobs. In the heart: '
            '*what is promised, how it is done, and what talks to the '
            'outside*.',
        example: 'core/rules/  ·  core/uses/  ·  core/infra/',
      ),
      (
        name: 'Structure',
        folder: 'structure',
        text:
            'Groups the pieces *by what they are*: services, data, '
            'adapters… Each kind of piece has its fixed place.',
        example: 'core/uses/services/',
      ),
      (
        name: 'Domain',
        folder: 'domain',
        text:
            'The business topic: tasks, payments, users. *It is the only box '
            'the team creates freely*, according to what its project does.',
        example: 'core/uses/services/tasks/',
      ),
      (
        name: 'Name',
        folder: 'name',
        text:
            'When a topic gathers many pieces, they are grouped *by '
            'category*: the ones that read, the ones that write, buttons, '
            'fields…',
        example: 'core/uses/services/tasks/reader/',
      ),
      (
        name: 'Generic',
        folder: 'container/',
        text:
            'The last box, always called `container/`: it keeps several files '
            'together, and *that is where the order ends*. It is not split '
            'any further.',
        example: 'core/uses/services/tasks/reader/container/',
      ),
    ],
    door:
        'And every box has *a single door*, its barrel file: what is inside '
        'is reached only through it. Nobody climbs in through the window.',
    flowTitle: 'A round trip',
    flowText:
        'This is how a request travels, from far to near: first the three '
        'parts of a project and how they talk; then what happens inside each '
        'one. The route is *always the same*, with no shortcuts, so when '
        'something fails you know where to look. Press a part of the drawing '
        'to see it up close.',
    scenes: ['Overview', 'The screen', 'The heart', 'The settings'],
    zones: {
      'ui': ('The screen', 'interface/'),
      'core': ('The heart', 'core/'),
      'configs': ('The settings', 'configs/'),
    },
    chips: ['App name', 'Version', 'Server', 'Environment'],
    view: ('The view', 'page or view'),
    button: 'Save task',
    coreLabel: 'core/ · the heart of the project',
    frameLabel: ('What the doer', 'organizes'),
    legend: ['There', 'Back', 'Consultation: there and back'],
    nodes: {
      'logic': ('Coordination', 'logic/'),
      'injection': ('The wiring', 'shared/injections/'),
      'door': ('The door', 'Consumer Rule'),
      'service': ('The doer', 'Service Use'),
      'outside': ('The way out', 'core/infra/'),
      'origin': ('The raw data', 'Origin Use'),
      'adapter': ('The translator', 'Adapter Use'),
      'data': ('The clean data', 'Data Rule'),
      'policy': ('The rules', 'Policy Rule'),
      'response': ('The answer', 'ResponseRule<T>'),
    },
    steps: [
      'From afar, a Kitsune project has *three parts*: *the screen* '
          '(`interface/`), what people see and touch; *the heart* '
          '(`core/`), where the work is done; and *the settings* '
          '(`configs/`), what is global to the app. The screen asks, the '
          'heart answers, and both read the settings.',
      'Up close, in *the screen*, *the view* (a page, or a view inside a '
          'page) shows the app and takes what people do. When someone '
          'presses "Save task", the view saves nothing itself: *it asks its '
          'logic/*.',
      '*logic/* coordinates what the view asks for. It can be *the local '
          'logic/* of that page or *the global one*, in `shared/logic/`: the '
          'scope decides. In an app, it also keeps the state of the screen.',
      'logic/ does not build the door of the heart: *it takes it from the '
          'wiring* (`shared/injections/`), the only place that decides which '
          'concrete piece sits behind each door.',
      'Through the wiring, the request enters the heart through *its only '
          'door*. The screen does not know what is behind it.',
      'Inside the heart, the door hands it to *the doer*, who organizes the '
          'work step by step: the only one that coordinates the others.',
      'To save or read, it uses *the way out*: the only piece that talks to '
          'the outside. To know where to go, it looks at *the settings*, such '
          'as the address of the server.',
      'In comes *the raw data*, just as the source gives it. *The '
          'translator* turns it into *the clean data*, the kind the whole '
          'project understands.',
      'If something about the business has to be decided ("is this task '
          'overdue?"), it asks *the rules*, with the clean data. The rules '
          'only decide.',
      'In the end there is *an answer, always in the same shape*: it went '
          'well, with the data; or it went wrong, with the reason.',
      'The answer leaves the heart *through the same door* and goes back to '
          '*logic/*, which receives it and decides what to do with it.',
      'And *the view* shows the result logic/ gives it, knowing nothing '
          'about the heart.',
      'And *the settings*: the name of the app, its version, the address of '
          'the server, the environment. *They depend on nobody*: the screen '
          'and the heart only read them.',
    ],
    play: 'From the start',
    prev: 'Previous step',
    next: 'Next step',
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
        'The heart is the same in an app, a website or a server. Only what '
            'you see changes.',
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
      ('I use Flutter', 'A step-by-step guide that builds a real app.'),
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

/// The map of the journey, with its camera, its scenes and its steps:
/// `web/map.js` drives it. It is also the map of the data flow in the
/// specification (§5.1, through `flowmap.dart`).
String journeyMap(String lang) {
  final t = _texts[lang]!;
  assert(t.steps.length == _steps.length);
  final b = StringBuffer();
  b.write('''
  <figure class="w-flow-fig" data-scene="all">
    <div class="w-tabs w-scenes" role="group" aria-label="${_e(t.flowTitle)}">
''');
  for (final (i, (scene, step)) in _scenes.indexed) {
    b.write(
      '      <button type="button" data-scene="$scene" data-step="$step" '
      'aria-pressed="${i == 0}">${_e(t.scenes[i])}</button>\n',
    );
  }
  String marker(String kind, String id) =>
      '<marker id="$id" viewBox="0 0 10 10" refX="9" refY="5" '
      'markerWidth="5" markerHeight="5" orient="auto-start-reverse">'
      '<path class="w-arrow-$kind" d="M0 0 L10 5 L0 10 z"/></marker>';
  String wire(String kind, String d) =>
      '<path class="w-wire w-$kind" d="$d" marker-end="url(#w-$kind)"'
      '${kind == 'ask' ? ' marker-start="url(#w-ask)"' : ''}/>';
  String wires(String kind, List<String> paths) =>
      paths.map((d) => '      ${wire(kind, d)}\n').join();
  String node(String id, (int, int) at) {
    final (x, y) = at;
    final (title, sub) = t.nodes[id]!;
    return '''
        <g class="w-node" data-node="$id" transform="translate($x $y)">
          <rect width="170" height="72" rx="14"/>
          <text class="w-node-t" x="85" y="33">${_e(title)}</text>
          <text class="w-node-s" x="85" y="55">${_e(sub)}</text>
        </g>
''';
  }

  b.write('''
    </div>
    <svg class="w-map" viewBox="${_world.join(' ')}" role="img" aria-labelledby="w-map-title">
      <title id="w-map-title">${_e(t.flowTitle)}</title>
      <defs>${marker('go', 'w-go')}${marker('back', 'w-back')}${marker('ask', 'w-ask')}</defs>
''');
  // The three parts, each with its name in big letters for the far view.
  for (final MapEntry(key: id, value: (x, y, w, h)) in _zones.entries) {
    final (title, sub) = t.zones[id]!;
    final (cx, cy) = _zoneNames[id]!;
    b.write('''
      <g class="w-zone" data-zone="$id">
        <rect class="${id == 'core' ? 'w-core' : 'w-zone-box'}" x="$x" y="$y" width="$w" height="$h" rx="18"/>
        <text class="w-zone-t" x="$cx" y="$cy">${_e(title)}</text>
        <text class="w-zone-s" x="$cx" y="${cy + 44}">${_e(sub)}</text>
      </g>
''');
  }
  // Inside the heart, behind the dot: its name, the frame of what the doer
  // organizes and the wires between its pieces.
  b.write('''
      <g class="w-detail" data-zone="core">
        <text class="w-core-label" x="440" y="290">${_e(t.coreLabel)}</text>
        <path class="w-frame" d="M860 310 H1280 V702 H650 V590 H860 Z"/>
        <text class="w-frame-label" x="1175" y="640"><tspan x="1175">${_e(t.frameLabel.$1)}</tspan><tspan x="1175" dy="1.25em">${_e(t.frameLabel.$2)}</tspan></text>
  ${wires('go', _coreGo)}  ${wires('back', _coreBack)}  ${wires('ask', _coreAsk)}      </g>
      <g class="w-detail" data-zone="configs">
        <text class="w-core-label" x="970" y="54">configs/</text>
''');
  for (final (i, (x, y)) in _chips.indexed) {
    b.write(
      '        <rect class="w-chip" x="$x" y="$y" width="150" height="40" rx="10"/>'
      '<text class="w-chip-t" x="${x + 75}" y="${y + 26}">${_e(t.chips[i])}</text>\n',
    );
  }
  // Inside the screen: the view asks its logic/, logic/ takes the door from
  // the injection, and the answer comes back the same way.
  b.write('''
      </g>
      <g class="w-detail" data-zone="ui">
        <text class="w-core-label" x="60" y="280">interface/</text>
        <rect class="w-phone" x="85" y="292" width="210" height="118" rx="20"/>
        <text class="w-phone-t" x="190" y="320">${_e(t.view.$1)}</text>
        <text class="w-node-s" x="190" y="342" text-anchor="middle">${_e(t.view.$2)}</text>
${wires('go', _uiGo)}${wires('back', _uiBack)}      </g>
      <!-- Between the parts: always there. -->
${wires('go', _outerGo)}${wires('back', _outerBack)}${wires('ask', _outerAsk)}      <!-- Behind the boxes: the dot runs on the wires and goes into each box. -->
      <circle class="w-dot" r="9" cx="190" cy="250"/>
      <g class="w-detail" data-zone="ui">
        <g class="w-node w-press" data-node="button" transform="translate(110 352)">
          <rect width="160" height="44" rx="12"/>
          <text class="w-press-t" x="80" y="28">${_e(t.button)}</text>
        </g>
''');
  for (final MapEntry(key: id, value: at) in _uiNodes.entries) {
    b.write(node(id, at));
  }
  b.write('''
      </g>
${node('door', _nodes['door']!)}      <g class="w-detail" data-zone="core">
''');
  for (final MapEntry(key: id, value: at) in _nodes.entries) {
    if (id != 'door') b.write(node(id, at));
  }
  // The legend has its own arrows: markers are looked up by id.
  String sample(String kind) =>
      '<svg viewBox="0 0 44 12" aria-hidden="true"><defs>'
      '${marker(kind, 'w-$kind-legend')}</defs>'
      '<path class="w-wire w-$kind" d="${kind == 'ask' ? 'M6' : 'M2'} 6 H38" '
      'marker-end="url(#w-$kind-legend)"'
      '${kind == 'ask' ? ' marker-start="url(#w-ask-legend)"' : ''}/></svg>';
  b.write('''
      </g>
    </svg>
    <ul class="w-legend">
      <li>${sample('go')} ${_e(t.legend[0])}</li>
      <li>${sample('back')} ${_e(t.legend[1])}</li>
      <li>${sample('ask')} ${_e(t.legend[2])}</li>
    </ul>
    <figcaption>
      <ol class="w-steps">
''');
  for (final (i, step) in _steps.indexed) {
    b.write(
      '        <li data-scene="${step.scene}"'
      '${step.zone == null ? '' : ' data-zone="${step.zone}"'} data-on="${step.on}" '
      'data-dot="${step.dot}" data-path="${step.path}" data-wide="${step.wide}" '
      'data-close="${step.close}">${_rich(t.steps[i])}</li>\n',
    );
  }
  b.write('''
      </ol>
      <div class="w-flow-controls">
        <button type="button" class="w-btn w-btn-main" data-flow="play">${_e(t.play)}</button>
        <button type="button" class="w-btn" data-flow="prev" aria-label="${_e(t.prev)}">‹</button>
        <button type="button" class="w-btn" data-flow="next" aria-label="${_e(t.next)}">›</button>
      </div>
    </figcaption>
  </figure>
''');
  return b.toString();
}
