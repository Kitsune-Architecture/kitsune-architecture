/// The welcome page of each language (`/es/`, `/en/`): what Kitsune is,
/// told without the technical words of the specification, with animations
/// that `web/welcome.js` drives. Without the script everything is still
/// there and readable: the board is tidy, the six levels are a list and the
/// journey is a numbered list.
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
  b.write('''
<section class="w-section w-flow" id="w-journey">
  <div class="w-copy">
    <h2>${_e(t.flowTitle)}</h2>
    <p>${_rich(t.flowText)}</p>
  </div>
  <figure class="w-flow-fig">
''');
  // Two drawings of the same trip: wide for wide screens, tall for phones.
  // CSS shows one of them; the script moves both.
  for (final layout in _layouts) {
    b.write('''
    <svg class="w-flow-svg w-flow-${layout.name}" viewBox="${layout.viewBox}" role="img" aria-labelledby="w-flow-title-${layout.name}">
      <title id="w-flow-title-${layout.name}">${_e(t.flowTitle)}</title>
      <path class="w-core" d="${layout.core}"/>
      ${_svgLabel(layout.coreLabel, t.coreLabel, 'w-core-label')}
      <path class="w-frame" d="${layout.frame}"/>
      ${_svgLabel(layout.label, t.frameLabel, 'w-frame-label')}
      <path class="w-wire" d="${layout.wires}"/>
      <path class="w-wire w-ask" d="${layout.ask}"/>
      <!-- Behind the boxes: the dot runs on the wires and goes into each box. -->
      <circle class="w-dot" r="9" cx="${layout.start.$1}" cy="${layout.start.$2}"/>
''');
    for (final MapEntry(key: id, value: (x, y)) in layout.nodes.entries) {
      final label = t.nodes[id]!;
      b.write('''
      <g class="w-node" data-node="$id" transform="translate($x $y)">
        <rect width="170" height="72" rx="14"/>
        <text class="w-node-t" x="85" y="33">${_e(label.$1)}</text>
        <text class="w-node-s" x="85" y="55">${_e(label.$2)}</text>
      </g>
''');
    }
    b.write('    </svg>\n');
  }
  b.write('''
    <figcaption>
      <ol class="w-steps">
''');
  for (var i = 0; i < t.steps.length; i++) {
    final s = _steps[i];
    b.write(
      '        <li data-node="${s.node}" data-path-wide="${s.wide}" '
      'data-path-tall="${s.tall}"${s.answer ? ' data-answer' : ''}>'
      '${_rich(t.steps[i])}</li>\n',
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
</section>
''');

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
    (t.paths[1], page('implementations/flutter/guide/index.md')),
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

String _svgLabel(_Label l, String text, String cls) =>
    '<text class="$cls" x="${l.$1}" y="${l.$2}" text-anchor="${l.$3}">${_e(text)}</text>';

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

// The journey: where each box of the drawing is, and what each step does.
// Every box is 170 × 72; the end of a step is the centre of its box, and the
// points in between keep the dot on the wires. Two frames: `core` holds
// everything but the screen, and inside it `frame` holds what the service
// organizes. `ask` is the wire to the rules, which the service consults and
// which are not in the chain.

typedef _Label = (int x, int y, String anchor);

typedef _Layout = ({
  String name,
  String viewBox,
  String wires,
  String ask,
  String core,
  _Label coreLabel,
  String frame,
  _Label label,
  (int, int) start,
  Map<String, (int, int)> nodes,
});

const List<_Layout> _layouts = [
  (
    name: 'wide',
    viewBox: '0 0 960 452',
    wires:
        'M190 96 H270 M440 96 H520 M605 132 V200 M690 236 H770 M855 272 V340 '
        'M770 376 H690 M605 340 V306 H355 V272 M355 200 V132',
    ask: 'M520 376 H440',
    core: 'M245 12 H952 V444 H245 Z',
    coreLabel: (264, 42, 'start'),
    frame: 'M256 164 H940 V432 H256 Z',
    label: (928, 190, 'end'),
    start: (105, 96),
    nodes: {
      'ui': (20, 60),
      'door': (270, 60),
      'service': (520, 60),
      'outside': (520, 200),
      'origin': (770, 200),
      'adapter': (770, 340),
      'data': (520, 340),
      'policy': (270, 340),
      'response': (270, 200),
    },
  ),
  (
    name: 'tall',
    viewBox: '0 0 420 822',
    wires:
        'M105 92 V160 M190 196 H230 M315 232 V300 M315 372 V440 M315 512 V580 '
        'M230 616 H190 M105 580 V372 M105 300 V232',
    ask: 'M105 652 V720',
    core: 'M4 122 H416 V816 H4 Z',
    coreLabel: (20, 148, 'start'),
    frame: 'M12 270 H408 V808 H12 Z',
    label: (400, 762, 'end'),
    start: (105, 56),
    nodes: {
      'ui': (20, 20),
      'door': (20, 160),
      'service': (230, 160),
      'outside': (230, 300),
      'origin': (230, 440),
      'adapter': (230, 580),
      'data': (20, 580),
      'policy': (20, 720),
      'response': (20, 300),
    },
  ),
];

typedef _Step = ({String node, String wide, String tall, bool answer});

const List<_Step> _steps = [
  (node: 'ui', wide: '105,96', tall: '105,56', answer: false),
  (node: 'door', wide: '105,96 355,96', tall: '105,56 105,196', answer: false),
  (
    node: 'service',
    wide: '355,96 605,96',
    tall: '105,196 315,196',
    answer: false,
  ),
  (
    node: 'outside',
    wide: '605,96 605,236',
    tall: '315,196 315,336',
    answer: false,
  ),
  (
    node: 'origin',
    wide: '605,236 855,236',
    tall: '315,336 315,476',
    answer: false,
  ),
  (
    node: 'adapter',
    wide: '855,236 855,376',
    tall: '315,476 315,616',
    answer: false,
  ),
  (
    node: 'data',
    wide: '855,376 605,376',
    tall: '315,616 105,616',
    answer: false,
  ),
  (
    node: 'policy',
    wide: '605,376 355,376',
    tall: '105,616 105,756',
    answer: false,
  ),
  (
    node: 'response',
    wide: '355,376 605,376 605,306 355,306 355,236',
    tall: '105,756 105,616 105,336',
    answer: true,
  ),
  (
    node: 'ui',
    wide: '355,236 355,96 105,96',
    tall: '105,336 105,196 105,56',
    answer: true,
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
  });

  final String version, title1, title2, lead, ctaHow, ctaSpec;
  final String messTitle, messText, messToggle, messy, tidy;
  final String messyCaption, tidyCaption;
  final List<_Column> columns;
  final String levelsTitle, levelsText, door;
  final List<_Level> levels;
  final String flowTitle, flowText, coreLabel, frameLabel, play, prev, next;
  final Map<String, (String, String)> nodes;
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
        'Cuando alguien pulsa un botón, la petición hace *siempre el mismo '
        'recorrido*, sin atajos: cada pieza hace una sola cosa y le pasa el '
        'testigo a la siguiente. La pantalla se queda fuera; todo lo demás '
        'ocurre *dentro del corazón del proyecto*, `core/`. Así, cuando algo '
        'falla, se sabe dónde mirar.',
    coreLabel: 'core/ · el corazón del proyecto',
    frameLabel: 'Lo que organiza quien lo hace',
    nodes: {
      'ui': ('La pantalla', 'interface/'),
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
      'Alguien pulsa «Guardar tarea», y *la pantalla lo pide*.',
      'Lo pide por *la única puerta* del corazón del proyecto. La pantalla '
          'no sabe qué hay detrás: desde aquí, todo ocurre dentro de `core/`.',
      'Detrás, *quien sabe hacerlo* organiza el trabajo, paso a paso. Todo '
          'lo que viene ahora lo hace por encargo suyo: es el único que '
          'coordina a los demás.',
      'Para guardar o leer, usa *la salida*: la única pieza que habla con el '
          'exterior, sea la base de datos, internet o el disco. Vuelve con el '
          'dato tal como lo da la fuente, o con un error.',
      '*El dato crudo* se guarda tal cual llegó, sin cambiar nada: es la '
          'copia fiel de lo que dijo la fuente.',
      '*El traductor* lo convierte. Es el único sitio donde se traduce: de '
          'aquí hacia dentro, nadie sabe de dónde vino el dato.',
      'Sale *el dato limpio*, el que entiende todo el proyecto: una tarea es '
          'una tarea, venga de una base de datos o de internet.',
      'Si hay que decidir algo del negocio («¿esta tarea ya venció?»), quien '
          'lo hace se lo pregunta a *las reglas*, con el dato limpio. Las '
          'reglas solo deciden: no guardan nada ni salen fuera.',
      'Y responde *siempre de la misma forma*: salió bien, con el dato '
          'limpio; o salió mal, con el motivo. Si el exterior falló, su error '
          'se convierte aquí en un motivo y no sigue subiendo.',
      'La respuesta vuelve *por la misma puerta*, y *la pantalla* decide qué '
          'mostrar. Fin del viaje.',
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
        'When someone presses a button, the request *always takes the same '
        'route*, with no shortcuts: each piece does one thing and hands over '
        'to the next. The screen stays outside; everything else happens '
        '*inside the heart of the project*, `core/`. So when something fails, '
        'you know where to look.',
    coreLabel: 'core/ · the heart of the project',
    frameLabel: 'What the doer organizes',
    nodes: {
      'ui': ('The screen', 'interface/'),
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
      'Someone presses "Save task", and *the screen asks for it*.',
      'It asks through *the only door* of the heart of the project. The '
          'screen does not know what is behind it: from here on, everything '
          'happens inside `core/`.',
      'Behind it, *the one who knows how* organizes the work, step by step. '
          'Everything that comes next is done on its behalf: it is the only '
          'one that coordinates the others.',
      'To save or read, it uses *the way out*: the only piece that talks to '
          'the outside, be it the database, the internet or the disk. It '
          'comes back with the data as the source gives it, or with an error.',
      '*The raw data* is kept just as it came, without changing anything: a '
          'faithful copy of what the source said.',
      '*The translator* converts it. It is the only place where translating '
          'happens: from here inwards, nobody knows where the data came from.',
      'Out comes *the clean data*, the kind the whole project understands: a '
          'task is a task, whether it came from a database or from the '
          'internet.',
      'If something about the business has to be decided ("is this task '
          'overdue?"), the doer asks *the rules*, with the clean data. The '
          'rules only decide: they keep nothing and never go outside.',
      'And it *always answers the same way*: it went well, with the clean '
          'data; or it went wrong, with the reason. If the outside failed, its '
          'error becomes a reason here and goes no further up.',
      'The answer comes back *through the same door*, and *the screen* '
          'decides what to show. End of the trip.',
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
