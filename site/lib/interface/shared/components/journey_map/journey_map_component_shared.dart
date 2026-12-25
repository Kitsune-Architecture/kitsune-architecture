import 'dart:async';
import 'dart:math';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/shared/components/autoplay/autoplay_component_shared.dart';
import 'package:kitsune_site/interface/shared/components/button/button_component_shared.dart';
import 'package:kitsune_site/interface/shared/components/rich/rich_component_shared.dart';
import 'package:kitsune_site/interface/shared/components/tab/tab_component_shared.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// The words of the map, in one language.
class TextsJourneyMapShared {
  const TextsJourneyMapShared({
    required this.title,
    required this.scenes,
    required this.zones,
    required this.chips,
    required this.view,
    required this.button,
    required this.coreLabel,
    required this.frameLabel,
    required this.legend,
    required this.nodes,
    required this.steps,
    required this.play,
    required this.prev,
    required this.next,
  });

  @decoder
  factory TextsJourneyMapShared.fromJson(Map<String, Object?> json) {
    List<String> list(String key) => [
      for (final s in json[key]! as List) s as String,
    ];
    (String, String) pair(Object? p) {
      final [a, b] = p! as List;
      return (a as String, b as String);
    }

    Map<String, (String, String)> pairs(String key) => {
      for (final MapEntry(:key, :value)
          in (json[key]! as Map<String, Object?>).entries)
        key: pair(value),
    };
    return TextsJourneyMapShared(
      title: json['title']! as String,
      scenes: list('scenes'),
      zones: pairs('zones'),
      chips: list('chips'),
      view: pair(json['view']),
      button: json['button']! as String,
      coreLabel: json['coreLabel']! as String,
      frameLabel: pair(json['frameLabel']),
      legend: list('legend'),
      nodes: pairs('nodes'),
      steps: list('steps'),
      play: json['play']! as String,
      prev: json['prev']! as String,
      next: json['next']! as String,
    );
  }

  /// The name of the map.
  final String title;

  /// The buttons above the map: the overview and each part.
  final List<String> scenes;

  /// The three parts, each with its name and its folder.
  final Map<String, (String, String)> zones;

  /// What the settings hold.
  final List<String> chips;

  /// The view inside the screen, and the button the person presses.
  final (String, String) view;
  final String button;

  /// The name of the heart, and of the frame of what the doer organizes.
  final String coreLabel;
  final (String, String) frameLabel;

  /// The way there, the way back and a consultation.
  final List<String> legend;

  /// Each box: its name and its folder.
  final Map<String, (String, String)> nodes;

  /// What each step says, with `*bold*` and `` `code` `` marks.
  final List<String> steps;

  /// The controls under the map.
  final String play;
  final String prev;
  final String next;

  @encoder
  Map<String, Object?> toJson() => {
    'title': title,
    'scenes': scenes,
    'zones': {
      for (final MapEntry(:key, :value) in zones.entries)
        key: [value.$1, value.$2],
    },
    'chips': chips,
    'view': [view.$1, view.$2],
    'button': button,
    'coreLabel': coreLabel,
    'frameLabel': [frameLabel.$1, frameLabel.$2],
    'legend': legend,
    'nodes': {
      for (final MapEntry(:key, :value) in nodes.entries)
        key: [value.$1, value.$2],
    },
    'steps': steps,
    'play': play,
    'prev': prev,
    'next': next,
  };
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

/// The map of the journey of a press of a button: from the screen to the
/// heart of the project and back, with a camera. From afar it shows the
/// three parts of a project and how they talk; closer, what is inside the
/// one in front, step by step, with a dot that runs along the wires. The
/// welcome page shows it, and so does §5.1 of the specification.
///
/// It plays by itself while it is on screen, stops as soon as the reader
/// takes over, and starts again when the reader has left it alone for a
/// while. Without the browser's code it is the whole map and its steps as a
/// numbered list.
@client
class JourneyMapComponentShared extends StatefulComponent {
  const JourneyMapComponentShared({required this.texts, super.key});

  final TextsJourneyMapShared texts;

  @override
  State<JourneyMapComponentShared> createState() =>
      _JourneyMapComponentSharedState();

  @css
  static List<StyleRule> get styles => _styles;
}

class _JourneyMapComponentSharedState extends State<JourneyMapComponentShared> {
  static const _root = 'journey-map-component-shared';

  final _svg = GlobalNodeKey<web.Element>();
  final _dot = GlobalNodeKey<web.Element>();
  final _control = ControlAutoplayShared();
  StreamSubscription<web.Event>? _resize;

  int _index = 0;

  /// What the camera frames (x y width height), how many units of the map
  /// fit in a pixel of the screen, and where the dot is. They change every
  /// frame while the camera or the dot move, straight on the page; the
  /// next build writes them as they are.
  List<double> _view = [for (final n in _world) n.toDouble()];
  double _k = 1;
  (double, double) _at = (190, 250);
  int? _camera;
  int? _travel;

  _Step get _step => _steps[_index];

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    // A new size of window: the same view, with the new shape.
    _resize = web.EventStreamProviders.resizeEvent
        .forTarget(web.window)
        .listen((_) => _aim(_step, move: false));
    context.binding.addPostFrameCallback(() => _show(0, move: false));
  }

  @override
  void dispose() {
    unawaited(_resize?.cancel());
    if (_camera case final id?) web.window.cancelAnimationFrame(id);
    if (_travel case final id?) web.window.cancelAnimationFrame(id);
    super.dispose();
  }

  // ------------------------------------------------------------- the camera

  static List<double> _numbers(String s) => [
    for (final n in s.split(' ')) double.parse(n),
  ];

  /// Widens what the camera has to frame until it has the shape of the
  /// drawing, so nothing is cut and the middle stays in the middle.
  List<double> _fit(List<double> v) {
    final [x, y, w, h] = v;
    final box = _svg.currentNode?.getBoundingClientRect();
    final shape = box != null && box.width > 0 && box.height > 0
        ? box.width / box.height
        : w / h;
    if (w / h < shape) {
      final wider = h * shape;
      return [x - (wider - w) / 2, y, wider, h];
    }
    final taller = w / shape;
    return [x, y - (taller - h) / 2, w, taller];
  }

  /// Lines and the dot keep their size on screen, however near the camera.
  void _look(List<double> v) {
    _view = v;
    final svg = _svg.currentNode;
    if (svg == null) return;
    final width = svg.getBoundingClientRect().width;
    _k = v[2] / (width > 0 ? width : v[2]);
    svg
      ..setAttribute('viewBox', _viewBox)
      ..setAttribute('style', '--k: ${_k.toStringAsFixed(3)}');
    _dot.currentNode?.setAttribute('r', (7 * _k).toStringAsFixed(1));
  }

  String get _viewBox => _view.map((n) => n.toStringAsFixed(1)).join(' ');

  static double _ease(double t) =>
      t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2;

  void _aim(_Step step, {required bool move}) {
    if (_camera case final id?) web.window.cancelAnimationFrame(id);
    final phone = web.window.matchMedia(StylesConstantConfig.phone).matches;
    final to = _fit(_numbers(phone ? step.close : step.wide));
    if (AutoplayComponentShared.still || !move) return _look(to);
    final from = _view;
    final start = web.window.performance.now();
    void tick(double now) {
      final t = min(1.0, (now - start) / 1100);
      _look([
        for (var i = 0; i < 4; i++) from[i] + (to[i] - from[i]) * _ease(t),
      ]);
      if (t < 1) _camera = web.window.requestAnimationFrame(tick.toJS);
    }

    _camera = web.window.requestAnimationFrame(tick.toJS);
  }

  // ---------------------------------------------------------------- the dot

  void _place((double, double) at) {
    _at = at;
    final (x, y) = at;
    _dot.currentNode
      ?..setAttribute('cx', '$x')
      ..setAttribute('cy', '$y');
  }

  static List<(double, double)> _points(_Step step) => [
    for (final p in step.path.split(' '))
      switch (p.split(',')) {
        [final x, final y] => (double.parse(x), double.parse(y)),
        _ => throw FormatException('A point of a step: $p'),
      },
  ];

  /// Moves the dot along the wires of a step.
  void _run(List<(double, double)> path, {required bool move}) {
    if (_travel case final id?) web.window.cancelAnimationFrame(id);
    if (AutoplayComponentShared.still || !move || path.length < 2) {
      return _place(path.last);
    }
    final legs = <((double, double), (double, double), double)>[];
    var total = 0.0;
    for (var i = 1; i < path.length; i++) {
      final (ax, ay) = path[i - 1];
      final (bx, by) = path[i];
      final length = sqrt(pow(bx - ax, 2) + pow(by - ay, 2));
      legs.add((path[i - 1], path[i], length));
      total += length;
    }
    final duration = min(2600.0, max(600.0, total * 2));
    final start = web.window.performance.now();
    void tick(double now) {
      var left = min(1.0, (now - start) / duration) * total;
      for (final ((ax, ay), (bx, by), length) in legs) {
        if (left <= length) {
          final k = length == 0 ? 1.0 : left / length;
          _place((ax + (bx - ax) * k, ay + (by - ay) * k));
          break;
        }
        left -= length;
      }
      if (now - start < duration) {
        _travel = web.window.requestAnimationFrame(tick.toJS);
      } else {
        _place(path.last);
      }
    }

    _travel = web.window.requestAnimationFrame(tick.toJS);
  }

  // -------------------------------------------------------------- the steps

  void _show(int i, {required bool move}) {
    setState(() => _index = i);
    _aim(_steps[i], move: move);
    _run(_points(_steps[i]), move: move);
  }

  /// Step after step; at the end the camera goes back to the overview. The
  /// overview stays a while first, to be read.
  Duration _beat() {
    _show((_index + 1) % _steps.length, move: true);
    return Duration(
      milliseconds: _index == 0 || _index == _steps.length - 1 ? 5200 : 3800,
    );
  }

  // ------------------------------------------------------------- the pieces

  /// The parts whose inside is shown: the step's own, or its scene's.
  List<String> get _near => (_step.zone ?? _step.scene).split(' ');

  /// A state of a piece, only once the browser's code runs: without it the
  /// whole map is shown, and nothing is lit.
  String _state(String name, {required bool when}) =>
      kIsWeb && when ? ' $name' : '';

  Component _wire(String kind, String d) => path(
    classes: '${_root}__wire ${_root}__$kind',
    d: d,
    attributes: {
      'marker-end': 'url(#journey-map-$kind)',
      if (kind == 'ask') 'marker-start': 'url(#journey-map-ask)',
    },
    [],
  );

  Iterable<Component> _wires(String kind, List<String> paths) =>
      paths.map((d) => _wire(kind, d));

  Component _marker(String kind, String id) => _elementSvg(
    'marker',
    attributes: {
      'id': id,
      // The tip of the arrow at (0, 0), where the wire ends: Jaspr takes no
      // attribute that ends in a capital, like `refX`.
      'viewBox': '-9 -5 10 10',
      'markerWidth': '5',
      'markerHeight': '5',
      'orient': 'auto-start-reverse',
    },
    [path(classes: '${_root}__arrow-$kind', d: 'M-9 -5 L1 0 L-9 5 z', [])],
  );

  Component _node(String id, (int, int) at) {
    final (x, y) = at;
    final (title, sub) = component.texts.nodes[id]!;
    final on = _step.on.split(' ');
    return _elementSvg(
      'g',
      classes: '${_root}__node${_state('is-on', when: on.contains(id))}',
      attributes: {'transform': 'translate($x $y)'},
      [
        rect(width: '170', height: '72', rx: '14', []),
        _textSvg('${_root}__node-title', 85, 33, title),
        _textSvg('${_root}__node-sub', 85, 55, sub),
      ],
    );
  }

  Component _zone(String id) {
    final (x, y, w, h) = _zones[id]!;
    final (title, sub) = component.texts.zones[id]!;
    final (cx, cy) = _zoneNames[id]!;
    final on = _step.on.split(' ');
    return _elementSvg(
      'g',
      classes:
          '${_root}__zone'
          '${_state('is-on', when: on.contains(id))}'
          '${_state('is-near', when: _near.contains(id))}',
      events: {
        // From afar, a part of the drawing takes you to it.
        'click': (_) {
          if (_step.scene == id) return;
          for (final (scene, step) in _scenes) {
            if (scene == id) _show(step, move: true);
          }
        },
      },
      [
        rect(
          classes: id == 'core' ? '${_root}__core' : '${_root}__zone-box',
          x: '$x',
          y: '$y',
          width: '$w',
          height: '$h',
          rx: '18',
          [],
        ),
        _textSvg('${_root}__zone-title', cx, cy, title),
        _textSvg('${_root}__zone-sub', cx, cy + 44, sub),
      ],
    );
  }

  Component _detail(String zone, List<Component> children) => _elementSvg(
    'g',
    classes:
        '${_root}__detail${_state('is-shown', when: _near.contains(zone))}',
    children,
  );

  /// The legend has its own arrows: markers are looked up by id.
  Component _sample(String kind) => svg(
    viewBox: '0 0 44 12',
    attributes: {'aria-hidden': 'true'},
    [
      _elementSvg('defs', [_marker(kind, 'journey-map-$kind-legend')]),
      path(
        classes: '${_root}__wire ${_root}__$kind',
        d: '${kind == 'ask' ? 'M6' : 'M2'} 6 H38',
        attributes: {
          'marker-end': 'url(#journey-map-$kind-legend)',
          if (kind == 'ask') 'marker-start': 'url(#journey-map-ask-legend)',
        },
        [],
      ),
    ],
  );

  @override
  Component build(BuildContext context) {
    final t = component.texts;
    assert(t.steps.length == _steps.length, 'A text for each step');
    const live = kIsWeb;
    final on = _step.on.split(' ');
    final (dx, dy) = _at;
    return AutoplayComponentShared(
      tag: 'figure',
      classes:
          '$_root${live ? ' is-live' : ''}'
          '${_state('is-overview', when: _step.scene == 'all')}',
      beat: _beat,
      first: const Duration(milliseconds: 4500),
      control: _control,
      children: [
        div(
          classes: '${_root}__scenes',
          attributes: {'role': 'group', 'aria-label': t.title},
          [
            for (final (i, (scene, step)) in _scenes.indexed)
              TabComponentShared(
                on: live ? _step.scene == scene : i == 0,
                onPressed: () => _show(step, move: true),
                children: [.text(t.scenes[i])],
              ),
          ],
        ),
        svg(
          key: _svg,
          classes: '${_root}__map',
          viewBox: live ? _viewBox : _world.join(' '),
          styles: live ? Styles(raw: {'--k': _k.toStringAsFixed(3)}) : null,
          attributes: {'role': 'img', 'aria-labelledby': 'journey-map-title'},
          [
            _elementSvg(
              'title',
              attributes: {'id': 'journey-map-title'},
              [.text(t.title)],
            ),
            _elementSvg('defs', [
              _marker('go', 'journey-map-go'),
              _marker('back', 'journey-map-back'),
              _marker('ask', 'journey-map-ask'),
            ]),
            // The three parts, each with its name in big letters for the
            // far view.
            for (final id in _zones.keys) _zone(id),
            // Inside the heart, behind the dot: its name, the frame of what
            // the doer organizes and the wires between its pieces.
            _detail('core', [
              _textSvg('${_root}__core-label', 440, 290, t.coreLabel),
              path(
                classes: '${_root}__frame',
                d: 'M860 310 H1280 V702 H650 V590 H860 Z',
                [],
              ),
              _elementSvg(
                'text',
                classes: '${_root}__frame-label',
                attributes: {'x': '1175', 'y': '640'},
                [
                  _elementSvg(
                    'tspan',
                    attributes: {'x': '1175'},
                    [.text(t.frameLabel.$1)],
                  ),
                  _elementSvg(
                    'tspan',
                    attributes: {'x': '1175', 'dy': '1.25em'},
                    [.text(t.frameLabel.$2)],
                  ),
                ],
              ),
              ..._wires('go', _coreGo),
              ..._wires('back', _coreBack),
              ..._wires('ask', _coreAsk),
            ]),
            _detail('configs', [
              _textSvg('${_root}__core-label', 970, 54, 'configs/'),
              for (final (i, (x, y)) in _chips.indexed) ...[
                rect(
                  classes: '${_root}__chip',
                  x: '$x',
                  y: '$y',
                  width: '150',
                  height: '40',
                  rx: '10',
                  [],
                ),
                _textSvg('${_root}__chip-title', x + 75, y + 26, t.chips[i]),
              ],
            ]),
            // Inside the screen: the view asks its logic/, logic/ takes the
            // door from the injection, and the answer comes back the same
            // way.
            _detail('ui', [
              _textSvg('${_root}__core-label', 60, 280, 'interface/'),
              rect(
                classes: '${_root}__phone',
                x: '85',
                y: '292',
                width: '210',
                height: '118',
                rx: '20',
                [],
              ),
              _textSvg('${_root}__phone-title', 190, 320, t.view.$1),
              _textSvg('${_root}__node-sub', 190, 342, t.view.$2, middle: true),
              ..._wires('go', _uiGo),
              ..._wires('back', _uiBack),
            ]),
            // Between the parts: always there.
            ..._wires('go', _outerGo),
            ..._wires('back', _outerBack),
            ..._wires('ask', _outerAsk),
            // Behind the boxes: the dot runs on the wires and goes into
            // each box.
            circle(
              key: _dot,
              classes:
                  '${_root}__dot'
                  '${_state('is-back', when: _step.dot == 'back')}'
                  '${_state('is-ask', when: _step.dot == 'ask')}',
              r: live ? (7 * _k).toStringAsFixed(1) : '9',
              cx: '$dx',
              cy: '$dy',
              [],
            ),
            _detail('ui', [
              _elementSvg(
                'g',
                classes:
                    '${_root}__node ${_root}__press'
                    '${_state('is-on', when: on.contains('button'))}',
                attributes: {'transform': 'translate(110 352)'},
                [
                  rect(width: '160', height: '44', rx: '12', []),
                  _textSvg('${_root}__press-title', 80, 28, t.button),
                ],
              ),
              for (final MapEntry(key: id, value: at) in _uiNodes.entries)
                _node(id, at),
            ]),
            _node('door', _nodes['door']!),
            _detail('core', [
              for (final MapEntry(key: id, value: at) in _nodes.entries)
                if (id != 'door') _node(id, at),
            ]),
          ],
        ),
        ul(classes: '${_root}__legend', [
          for (final (i, kind) in ['go', 'back', 'ask'].indexed)
            li([_sample(kind), .text(' ${t.legend[i]}')]),
        ]),
        figcaption([
          ol(
            classes: '${_root}__steps',
            attributes: {'aria-live': 'polite'},
            [
              for (final (i, text) in t.steps.indexed)
                li(classes: kIsWeb && i == _index ? 'is-on' : null, [
                  RichComponentShared(text),
                ]),
            ],
          ),
          div(classes: '${_root}__controls', [
            ButtonComponentShared(
              main: true,
              onPressed: () {
                _show(0, move: false);
                _control.resume(const Duration(milliseconds: 1200));
              },
              children: [.text(t.play)],
            ),
            ButtonComponentShared(
              label: t.prev,
              onPressed: () {
                if (_index > 0) _show(_index - 1, move: true);
              },
              children: [.text('‹')],
            ),
            ButtonComponentShared(
              label: t.next,
              onPressed: () {
                if (_index < _steps.length - 1) _show(_index + 1, move: true);
              },
              children: [.text('›')],
            ),
          ]),
        ]),
      ],
    );
  }
}

/// An element of the drawing that Jaspr has no component for.
Component _elementSvg(
  String tag,
  List<Component> children, {
  String? classes,
  Map<String, String>? attributes,
  Map<String, void Function(web.Event)>? events,
}) => Component.element(
  tag: tag,
  classes: classes,
  attributes: attributes,
  events: events,
  children: children,
);

/// A line of text of the drawing at [x], [y]; centred on [x] with [middle],
/// where no style centres it.
Component _textSvg(
  String classes,
  int x,
  int y,
  String text, {
  bool middle = false,
}) => _elementSvg(
  'text',
  classes: classes,
  attributes: {'x': '$x', 'y': '$y', if (middle) 'text-anchor': 'middle'},
  [.text(text)],
);

List<StyleRule> get _styles => [
  css('.journey-map-component-shared').styles(
    raw: {
      'margin': '0',
      'padding': '1.25rem',
      'border': '1px solid ${StylesConstantConfig.line}',
      'border-radius': '20px',
      'background': StylesConstantConfig.bgSoft,
    },
  ),
  // The map. --k is how many units of the map fit in a pixel of the screen:
  // the script sets it as the camera moves, so lines keep their width.
  css('.journey-map-component-shared__map').styles(
    raw: {
      'display': 'block',
      'width': '100%',
      'height': 'auto',
      'aspect-ratio': '1330 / 760',
      '--k': '1',
    },
  ),
  css('.journey-map-component-shared__scenes')
      .styles(raw: {'margin': '0 0 1rem'}),
  css(
    '.journey-map-component-shared:not(.is-live) .journey-map-component-shared__scenes',
  ).styles(raw: {'display': 'none'}),
  css('.journey-map-component-shared__wire').styles(
    raw: {
      'fill': 'none',
      'stroke':
          'color-mix(in srgb, ${StylesConstantConfig.fgFaint} 55%, transparent)',
      'stroke-width': 'calc(2.5px * var(--k))',
      'stroke-linejoin': 'round',
    },
  ),
  // The way there in the accent, the way back in green (the colours of the
  // dot), and a consultation dashed and grey.
  css('.journey-map-component-shared__go').styles(
    raw: {
      'stroke':
          'color-mix(in srgb, ${StylesConstantConfig.accent} 75%, transparent)',
    },
  ),
  css('.journey-map-component-shared__back').styles(
    raw: {
      'stroke':
          'color-mix(in srgb, ${StylesConstantConfig.tip} 80%, transparent)',
    },
  ),
  css('.journey-map-component-shared__ask').styles(
    raw: {'stroke-dasharray': 'calc(6px * var(--k)) calc(5px * var(--k))'},
  ),
  css('.journey-map-component-shared__arrow-go')
      .styles(raw: {'fill': StylesConstantConfig.accent}),
  css('.journey-map-component-shared__arrow-back')
      .styles(raw: {'fill': StylesConstantConfig.tip}),
  css('.journey-map-component-shared__arrow-ask').styles(
    raw: {
      'fill':
          'color-mix(in srgb, ${StylesConstantConfig.fgFaint} 80%, transparent)',
    },
  ),
  // The wiring: dotted, in its own colour, because nothing travels on it.
  // Inside the figure of chapter 5, the code of the steps reads as in the text.
  css('.journey-map-component-shared .journey-map-component-shared__steps code')
      .styles(raw: {'font-size': '0.88em'}),
  css('.journey-map-component-shared__node rect').styles(
    raw: {
      'fill': StylesConstantConfig.bg,
      'stroke': StylesConstantConfig.line,
      'stroke-width': '2',
      'transition': 'fill 0.3s, stroke 0.3s',
    },
  ),
  css('.journey-map-component-shared__node text').styles(
    raw: {
      'text-anchor': 'middle',
      'fill': StylesConstantConfig.fg,
      'font-family': StylesConstantConfig.sans,
    },
  ),
  css('.journey-map-component-shared__node-title')
      .styles(raw: {'font-size': '20px', 'font-weight': '700'}),
  css('.journey-map-component-shared__node-sub').styles(
    raw: {
      'font-size': '14px',
      'fill': '${StylesConstantConfig.fgFaint} !important',
      'font-family': '${StylesConstantConfig.mono} !important',
    },
  ),
  css('.journey-map-component-shared__node.is-on rect').styles(
    raw: {
      'fill':
          'color-mix(in srgb, ${StylesConstantConfig.accent} 14%, ${StylesConstantConfig.bg})',
      'stroke': StylesConstantConfig.accent,
    },
  ),
  css('.journey-map-component-shared__dot').styles(
    raw: {
      'fill': StylesConstantConfig.accent,
      'stroke': StylesConstantConfig.bg,
      'stroke-width': 'calc(2.5px * var(--k))',
      'transition': 'fill 0.3s',
    },
  ),
  css('.journey-map-component-shared__dot.is-back')
      .styles(raw: {'fill': StylesConstantConfig.tip}),
  css('.journey-map-component-shared__dot.is-ask')
      .styles(raw: {'fill': StylesConstantConfig.fgFaint}),
  css(
    '.journey-map-component-shared__zone-box, .journey-map-component-shared__core',
  ).styles(
    raw: {
      'fill':
          'color-mix(in srgb, ${StylesConstantConfig.accent} 5%, ${StylesConstantConfig.bg})',
      'stroke':
          'color-mix(in srgb, ${StylesConstantConfig.fgFaint} 45%, transparent)',
      'stroke-width': '2.5',
      'transition': 'stroke 0.4s, fill 0.4s',
    },
  ),
  css('.journey-map-component-shared__core').styles(
    raw: {
      'stroke':
          'color-mix(in srgb, ${StylesConstantConfig.accent} 45%, transparent)',
    },
  ),
  css(
    '.journey-map-component-shared__zone.is-on .journey-map-component-shared__zone-box, .journey-map-component-shared__zone.is-on .journey-map-component-shared__core',
  ).styles(raw: {'stroke': StylesConstantConfig.accent}),
  css(
    '.journey-map-component-shared.is-live .journey-map-component-shared__zone',
  ).styles(raw: {'cursor': 'pointer'}),
  css(
    '.journey-map-component-shared.is-live:not(.is-overview) .journey-map-component-shared__zone',
  ).styles(raw: {'cursor': 'default'}),
  css(
    '.journey-map-component-shared__zone-title, .journey-map-component-shared__zone-sub',
  ).styles(raw: {'text-anchor': 'middle', 'transition': 'opacity 0.5s'}),
  css('.journey-map-component-shared__zone-title').styles(
    raw: {
      'font': '700 40px ${StylesConstantConfig.sans}',
      'fill': StylesConstantConfig.fg,
    },
  ),
  css('.journey-map-component-shared__zone-sub').styles(
    raw: {
      'font': '600 26px ${StylesConstantConfig.mono}',
      'fill': StylesConstantConfig.accent,
    },
  ),
  css('.journey-map-component-shared__core-label').styles(
    raw: {
      'font': '700 16px ${StylesConstantConfig.mono}',
      'fill': StylesConstantConfig.accent,
    },
  ),
  css('.journey-map-component-shared__frame').styles(
    raw: {
      'fill':
          'color-mix(in srgb, ${StylesConstantConfig.accent} 5%, transparent)',
      'stroke':
          'color-mix(in srgb, ${StylesConstantConfig.fgFaint} 45%, transparent)',
      'stroke-width': '2',
      'stroke-dasharray': '9 7',
    },
  ),
  css('.journey-map-component-shared__frame-label').styles(
    raw: {
      'font': '600 15px ${StylesConstantConfig.sans}',
      'fill': StylesConstantConfig.fgFaint,
      'text-anchor': 'middle',
    },
  ),
  // Inside the screen, a phone; inside the settings, what they hold.
  css('.journey-map-component-shared__phone').styles(
    raw: {
      'fill': StylesConstantConfig.bg,
      'stroke': StylesConstantConfig.line,
      'stroke-width': '3',
    },
  ),
  css('.journey-map-component-shared__phone-title').styles(
    raw: {
      'font': '700 18px ${StylesConstantConfig.sans}',
      'fill': StylesConstantConfig.fg,
      'text-anchor': 'middle',
    },
  ),
  css('.journey-map-component-shared__press rect').styles(
    raw: {
      'fill': StylesConstantConfig.accent,
      'stroke': StylesConstantConfig.accent,
    },
  ),
  css('.journey-map-component-shared__press.is-on rect').styles(
    raw: {
      'fill': 'color-mix(in srgb, ${StylesConstantConfig.accent} 80%, #000)',
      'stroke': StylesConstantConfig.accent,
    },
  ),
  css('.journey-map-component-shared__press-title').styles(
    raw: {
      'font': '700 16px ${StylesConstantConfig.sans}',
      'fill': '#fff !important',
    },
  ),
  css.media(MediaQuery.raw(StylesConstantConfig.darkScheme), [
    css('.journey-map-component-shared__press-title')
        .styles(raw: {'fill': '#1a1206 !important'}),
  ]),
  css('.journey-map-component-shared__chip').styles(
    raw: {
      'fill': StylesConstantConfig.bg,
      'stroke': StylesConstantConfig.line,
      'stroke-width': '2',
    },
  ),
  css('.journey-map-component-shared__chip-title').styles(
    raw: {
      'font': '600 15px ${StylesConstantConfig.sans}',
      'fill': StylesConstantConfig.fg,
      'text-anchor': 'middle',
    },
  ),
  css(
    '.journey-map-component-shared.is-live .journey-map-component-shared__detail',
  ).styles(
    raw: {
      'opacity': '0',
      'transition': 'opacity 0.6s',
      'pointer-events': 'none',
    },
  ),
  css(
    '.journey-map-component-shared.is-live .journey-map-component-shared__detail.is-shown',
  ).styles(raw: {'opacity': '1', 'transition-delay': '0.35s'}),
  css(
    '.journey-map-component-shared.is-live .journey-map-component-shared__zone.is-near :is(.journey-map-component-shared__zone-title, .journey-map-component-shared__zone-sub)',
  ).styles(raw: {'opacity': '0'}),
  css(
    '.journey-map-component-shared:not(.is-live) :is(.journey-map-component-shared__zone-title, .journey-map-component-shared__zone-sub)',
  ).styles(raw: {'display': 'none'}),
  css('.journey-map-component-shared__legend').styles(
    raw: {
      '--k': '1',
      'display': 'flex',
      'flex-wrap': 'wrap',
      'gap': '0.4rem 1.5rem',
      'margin': '0.9rem 0 0',
      'padding': '0',
      'list-style': 'none',
      'color': StylesConstantConfig.fgSoft,
      'font-size': '0.92rem',
    },
  ),
  css(
    '.journey-map-component-shared__legend li',
  ).styles(raw: {'display': 'flex', 'align-items': 'center', 'gap': '0.5rem'}),
  css('.journey-map-component-shared__legend svg').styles(
    raw: {'width': '2.75rem', 'height': '0.75rem', 'overflow': 'visible'},
  ),
  css(
    '.journey-map-component-shared:not(.is-live) .journey-map-component-shared__dot',
  ).styles(raw: {'display': 'none'}),
  css('.journey-map-component-shared figcaption').styles(
    raw: {
      'display': 'grid',
      'grid-template-columns': 'minmax(0, 1fr) auto',
      'gap': '1rem',
      'align-items': 'center',
      'margin-top': '1rem',
    },
  ),
  css('.journey-map-component-shared__steps')
      .styles(raw: {'margin': '0', 'padding-left': '1.4rem'}),
  css('.journey-map-component-shared__steps li')
      .styles(raw: {'margin': '0.2rem 0'}),
  css(
    '.journey-map-component-shared.is-live .journey-map-component-shared__steps',
  ).styles(
    raw: {'list-style': 'none', 'padding': '0', 'counter-reset': 'none'},
  ),
  css(
    '.journey-map-component-shared.is-live .journey-map-component-shared__steps li',
  ).styles(
    raw: {
      'display': 'none',
      'font-size': '1.1rem',
      'min-height': '4.8em',
      'margin': '0',
    },
  ),
  css(
    '.journey-map-component-shared.is-live .journey-map-component-shared__steps li.is-on',
  ).styles(
    raw: {
      'display': 'block',
      'animation': 'journey-map-component-shared__fade 0.35s ease both',
    },
  ),
  css('.journey-map-component-shared__controls')
      .styles(raw: {'display': 'flex', 'gap': '0.5rem'}),
  css(
    '.journey-map-component-shared:not(.is-live) .journey-map-component-shared__controls',
  ).styles(raw: {'display': 'none'}),
  css('.journey-map-component-shared__controls .button-component-shared')
      .styles(raw: {'min-width': '2.75rem', 'padding-inline': '0.9rem'}),
  css.media(MediaQuery.raw(StylesConstantConfig.phone), [
    css('.journey-map-component-shared__map')
        .styles(raw: {'aspect-ratio': '4 / 3'}),
    css('.journey-map-component-shared__zone-title')
        .styles(raw: {'font-size': '48px'}),
    css('.journey-map-component-shared__zone-sub')
        .styles(raw: {'font-size': '32px'}),
  ]),
  css.keyframes('journey-map-component-shared__fade', {
    'from': Styles(raw: {'opacity': '0', 'transform': 'translateY(6px)'}),
    'to': Styles(raw: {'opacity': '1', 'transform': 'none'}),
  }),
  css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
    css('.journey-map-component-shared figcaption')
        .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
    css('.journey-map-component-shared')
        .styles(raw: {'padding': '1rem 0.75rem'}),
  ]),
  css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
    css('.journey-map-component-shared *').styles(
      raw: {'animation': 'none !important', 'transition': 'none !important'},
    ),
  ]),
];
