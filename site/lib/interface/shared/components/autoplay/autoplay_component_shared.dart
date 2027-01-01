import 'dart:async';

import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// What the owner of an [AutoplayComponentShared] can ask of it.
class ControlAutoplayShared {
  void Function()? _pause;
  void Function(Duration wait)? _resume;

  /// Stops it, as a press of the reader does.
  void pause() => _pause?.call();

  /// Plays again after [wait], from wherever it is, and forgets the pause.
  void resume([Duration wait = Duration.zero]) => _resume?.call(wait);
}

/// An element, [tag] with its [children], that plays an animation over and
/// over while it is on screen and the tab is in front: [beat] does one step
/// and says how long to wait for the next; the first waits [first].
///
/// A press or a key inside it pauses it, and it plays again once the reader
/// has left it alone for a while. With "reduce motion" nothing moves by
/// itself.
class AutoplayComponentShared extends StatefulComponent {
  const AutoplayComponentShared({
    required this.tag,
    required this.beat,
    required this.first,
    required this.children,
    this.classes,
    this.attributes,
    this.control,
    super.key,
  });

  final String tag;
  final Duration Function() beat;
  final Duration first;
  final List<Component> children;
  final String? classes;
  final Map<String, String>? attributes;
  final ControlAutoplayShared? control;

  /// Whether the reader asked for less motion.
  static bool get still =>
      kIsWeb && web.window.matchMedia(StylesConstantConfig.stillMotion).matches;

  @override
  State<AutoplayComponentShared> createState() =>
      _AutoplayComponentSharedState();
}

class _AutoplayComponentSharedState extends State<AutoplayComponentShared> {
  /// How long the reader has to leave it alone before it plays again.
  static const _idle = Duration(seconds: 8);

  final _key = GlobalNodeKey<web.Element>();
  Timer? _timer;
  Timer? _rest;
  bool _seen = false;
  late bool _paused = AutoplayComponentShared.still;
  final _subscriptions = <StreamSubscription<web.Event>>[];
  web.IntersectionObserver? _observer;

  bool get _go => !_paused && _seen && !web.document.hidden;

  @override
  void initState() {
    super.initState();
    component.control
      ?.._pause = _pause
      .._resume = _resume;
    if (!kIsWeb) return;
    _subscriptions.add(
      const web.EventStreamProvider<web.Event>('visibilitychange')
          .forTarget(web.document)
          .listen((_) => _go ? _start(component.first) : _halt()),
    );
    context.binding.addPostFrameCallback(_observe);
  }

  void _observe() {
    final node = _key.currentNode;
    if (node == null) return;
    _observer = web.IntersectionObserver(
      ((
            JSArray<web.IntersectionObserverEntry> entries,
            web.IntersectionObserver _,
          ) {
            _seen = entries.toDart.last.isIntersecting;
            _go ? _start(component.first) : _halt();
          })
          .toJS,
      web.IntersectionObserverInit(threshold: 0.25.toJS),
    )..observe(node);
  }

  void _run() {
    _timer = null;
    if (_go) _timer = Timer(component.beat(), _run);
  }

  void _start(Duration wait) {
    if (_timer == null && _go) _timer = Timer(wait, _run);
  }

  void _halt() {
    _timer?.cancel();
    _timer = null;
  }

  void _pause() {
    if (AutoplayComponentShared.still) return;
    _paused = true;
    _halt();
    _rest?.cancel();
    _rest = Timer(_idle, () {
      _paused = false;
      _start(Duration.zero);
    });
  }

  void _resume(Duration wait) {
    if (AutoplayComponentShared.still) return;
    _rest?.cancel();
    _paused = false;
    _halt();
    _start(wait);
  }

  @override
  void dispose() {
    _halt();
    _rest?.cancel();
    _observer?.disconnect();
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    super.dispose();
  }

  @override
  Component build(BuildContext context) => Component.element(
    key: _key,
    tag: component.tag,
    classes: component.classes,
    attributes: component.attributes,
    events: {'pointerdown': (_) => _pause(), 'keydown': (_) => _pause()},
    children: component.children,
  );
}
