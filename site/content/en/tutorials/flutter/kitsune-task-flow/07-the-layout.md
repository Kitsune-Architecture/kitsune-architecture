---
source_hash: 1b785398794304d2be980d9a6048df46f3d2f96ac587473ca650f70c2a763450
title: "Stage 6 · The layout"
version: "1.0"
spec: "3.0"
---
# Stage 6 · The layout

> **Screens**: [the containers of `interface/`](../../../implementations/screens/kitsune-screens.md#3-the-first-level-containers) and [the layout, with the router](../../../implementations/screens/kitsune-screens.md#62-the-layout-and-its-frame).

**Goal**: a frame with tabs. It is worth telling apart two things that sound alike: **a page is a single route**; **a layout is a screen navigated by pages that are routes**, and that share something (here, the navigation), which goes **once, in the frame**. The `home` layout has two pages: Projects and About.

```text
layouts/home/
├── home_layout.dart            The frame, and the entrance of its pages
├── views/navigation/           NavigationViewHome: the rail or the bar
└── pages/
    ├── projects/               ProjectsPageHome, with its logic and its view
    ├── about/                  AboutPageHome
    └── pages_home.dart
```

## 6.1 The frame

The layout receives the active page and puts it next to its navigation: **a rail when the screen is wide** and **a bar at the bottom when it is narrow**. **The active tab is derived from the route**: there is no hand-kept state that could get out of sync. And when another one is chosen, it navigates **by name**:

<!-- include kitsune_task_flow:lib/interface/layouts/home/home_layout.dart#layout -->
```dart
/// Layout `home`: el marco que comparten sus páginas, la navegación.
///
/// Es un `ShellRoute` (`app/router/home/`): recibe la página activa ([child])
/// y la pone junto a su navegación, un raíl en ancho y una barra en angosto.
/// **La pestaña activa se deriva de la ruta**: no hay estado manual.
class HomeLayout extends StatelessWidget {
  /// Constructor.
  const HomeLayout({required this.child, super.key});

  /// Página activa (la da el `ShellRoute`).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final selected = location.startsWith(AboutPageHome.path) ? 1 : 0;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    // Entre pantallas, por nombre: nunca `Navigator` para cambiar de ruta.
    void select(int index) => context.goNamed(
      index == 1 ? AboutPageHome.name : ProjectsPageHome.name,
    );

    final navigation = NavigationViewHome(
      selected: selected,
      onSelect: select,
      wide: wide,
    );

    return Scaffold(
      body: wide
          ? Row(
              children: [
                navigation,
                const VerticalDivider(width: 1),
                Expanded(child: child),
              ],
            )
          : child,
      bottomNavigationBar: wide ? null : navigation,
    );
  }
}
```

**The file of the layout is the entrance to its pages** (it exports `pages/pages_home.dart`): once again a composite barrel, the idea of [stage 0](01-the-ground.md).

The navigation is **a view of the layout**, `NavigationViewHome`: its pages use it through the frame and it does not leave it. It reads nothing: the layout tells it which tab is active and what to do when another is chosen.

![The list of projects, narrow: the bar at the bottom](images/projects_narrow.png)

## 6.2 The routes of the layout

**A layout is a `ShellRoute`**: the frame is declared once and wraps its pages, which are its child routes. Its routes live in `app/router/home/`, **apart from those of the standalone pages**, and the app's router joins the two ([stage 3](04-navigation.md#31-the-router)).

<!-- include kitsune_task_flow:lib/interface/app/router/home/home_router_app.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/layouts/layouts_interface.dart';

part 'home_router_app.g.dart';

/// Rutas del layout `home`: el shell y sus páginas hijas.
List<RouteBase> get homeRouter => $appRoutes;

/// Shell del layout `home`: envuelve sus páginas con la navegación del layout.
@TypedShellRoute<HomeShellRouteData>(
  routes: <TypedGoRoute<GoRouteData>>[
    TypedGoRoute<ProjectsRoute>(
      path: ProjectsPageHome.path,
      name: ProjectsPageHome.name,
    ),
    TypedGoRoute<AboutRoute>(
      path: AboutPageHome.path,
      name: AboutPageHome.name,
    ),
  ],
)
class HomeShellRouteData extends ShellRouteData {
  /// Constructor.
  const HomeShellRouteData();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      HomeLayout(child: navigator);
}

/// Pestaña de proyectos.
class ProjectsRoute extends GoRouteData with $ProjectsRoute {
  /// Constructor.
  const ProjectsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProjectsPageHome();
}

/// Pestaña "Acerca de".
class AboutRoute extends GoRouteData with $AboutRoute {
  /// Constructor.
  const AboutRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AboutPageHome();
}
```

![The "About" page](images/about.png)

## 6.3 What is shared: `shared/`

> **Screens**: [the components](../../../implementations/screens/kitsune-screens.md#42-components).

`shared/` is **what is global to the whole interface**. In the example, five folders, each born when something started being shared:

| Folder | What it holds in the example |
|---|---|
| `injections/` | The only place that decides which service is used |
| `components/` | `MessageComponentShared`: an icon, a message and an optional action. `ButtonComponentShared`: a button that is animated when pressed |
| `dialogs/` | `TextDialogShared`: the dialog that asks for a name or a title |
| `helpers/` | `FailuresHelperShared`: the sentences of failures |
| `extensions/` | `DateExtensionShared` (a readable date) and `FailureExtensionShared` (telling about a failure) |

**A component is independent**: it receives everything by parameters, reads no logic and does not import `core/`. That is why `MessageComponentShared` receives the message **already written**: whoever uses it passes the helper's sentence. **If a component needed to read a logic, it would be a view** of its screen.

**`shared/` has no closed list**: no empty folders are created just in case, and when something new is shared, its own is born.

## 6.4 A component spread over several files

> **Screens**: [how a component is organized inside](../../../implementations/screens/kitsune-screens.md#422-how-it-is-organized-inside). **Base**: [the name of a piece](../../../spec/06-naming.md#624-when-a-container-holds-several-elements).

`MessageComponentShared` fits in one file: it is way 1. `ButtonComponentShared` has a theme, settings and four animations, and follows **way 2: a single unit of code in several files**, one per concept.

```text
shared/components/button/
├── button_component_shared.dart         The head: the button, and the only thing imported
└── container/                           No barrel: they are part of the head
    ├── animation_button_shared.dart     How it moves when pressed
    ├── settings_button_shared.dart      How it behaves
    └── theme_button_shared.dart         Which colors it wears
```

**The head** gathers its parts with `part`. What is shown and what happens when pressed are normal parameters; the theme, the settings and the animation arrive as classes, each one with its default value:

<!-- include kitsune_task_flow:lib/interface/shared/components/button/button_component_shared.dart -->
```dart
import 'dart:async';

import 'package:flutter/material.dart';

part 'container/animation_button_shared.dart';
part 'container/settings_button_shared.dart';
part 'container/theme_button_shared.dart';

// #region component
/// Un botón con su texto, que se anima al pulsarlo.
///
/// **Es la cabeza de su carpeta**: lo que agrupa opciones (el tema, los ajustes
/// y la animación) está en `container/`, como parte de este archivo. Quien lo
/// usa importa solo este, y pasa solo lo que quiere cambiar.
class ButtonComponentShared extends StatefulWidget {
  /// Constructor.
  const ButtonComponentShared({
    required this.label,
    required this.onPressed,
    this.theme = const ThemeButtonShared.filled(),
    this.settings = const SettingsButtonShared(),
    this.animation = const AnimationButtonShared.standard(),
    super.key,
  });

  /// Lo que dice, ya escrito.
  final String label;

  /// Lo que pasa al pulsarlo. Si tarda, devuelve su `Future`.
  final FutureOr<void> Function() onPressed;

  /// Sus colores.
  final ThemeButtonShared theme;

  /// Cómo se comporta.
  final SettingsButtonShared settings;

  /// Cómo se mueve al pulsarlo.
  final AnimationButtonShared animation;

  @override
  State<ButtonComponentShared> createState() => _ButtonComponentSharedState();
}

class _ButtonComponentSharedState extends State<ButtonComponentShared>
    with SingleTickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();

  /// Cuánto está pulsado: 0, suelto; 1, hasta el fondo.
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: widget.settings.duration,
  );
  bool _pressed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(_follow);
    _press.addStatusListener(_release);
  }

  @override
  void didUpdateWidget(ButtonComponentShared oldWidget) {
    super.didUpdateWidget(oldWidget);
    _press.duration = widget.settings.duration;
  }

  @override
  void dispose() {
    _states.dispose();
    _press.dispose();
    super.dispose();
  }

  /// Sigue al dedo. Un toque rápido también se ve: la ida se termina antes de
  /// empezar la vuelta.
  void _follow() {
    final pressed = _states.value.contains(WidgetState.pressed);
    if (pressed == _pressed) {
      return;
    }
    _pressed = pressed;
    if (pressed) {
      _press.forward();
    } else {
      _release(_press.status);
    }
  }

  void _release(AnimationStatus status) {
    if (!_pressed && status == AnimationStatus.completed) {
      _press.reverse();
    }
  }

  Future<void> _run() async {
    if (!widget.settings.waits) {
      await widget.onPressed();
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Quien pide menos movimiento en su dispositivo no lo ve, elija lo que
    // elija quien usa el botón.
    final animation = MediaQuery.disableAnimationsOf(context)
        ? const AnimationButtonShared.none()
        : widget.animation;

    return animation._around(
      _press,
      FilledButton(
        style: widget.theme._styleOf(Theme.of(context).colorScheme),
        statesController: _states,
        onPressed: _busy ? null : _run,
        child: _busy ? _progress() : Text(widget.label),
      ),
    );
  }

  /// Lo que enseña mientras espera, con su texto para quien no lo ve.
  Widget _progress() => SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      semanticsLabel: widget.label,
    ),
  );
}

// #endregion component
```

**The animations** are a `sealed` class with its variants in the same file. The variants are private: whoever uses the button chooses one with its constructor, and never names it.

<!-- include kitsune_task_flow:lib/interface/shared/components/button/container/animation_button_shared.dart#animation -->
```dart
/// Cómo se mueve un [ButtonComponentShared] al pulsarlo.
///
/// Es una clase cerrada: sus variantes son privadas, y fuera del componente
/// solo se eligen, con sus constructores. **Una animación nueva es una variante
/// más en este archivo**, y el botón no cambia.
sealed class AnimationButtonShared {
  const AnimationButtonShared._();

  /// La de todos los botones que no eligen otra. **Cambiarla aquí la cambia en
  /// toda la aplicación.**
  const factory AnimationButtonShared.standard() = _ScaleAnimationButtonShared;

  /// Se encoge hasta [scale] veces su tamaño.
  const factory AnimationButtonShared.scale({double scale}) =
      _ScaleAnimationButtonShared;

  /// Se hunde [depth] píxeles, como una tecla.
  const factory AnimationButtonShared.sink({double depth}) =
      _SinkAnimationButtonShared;

  /// Se atenúa hasta [opacity].
  const factory AnimationButtonShared.fade({double opacity}) =
      _FadeAnimationButtonShared;

  /// No se mueve.
  const factory AnimationButtonShared.none() = _NoneAnimationButtonShared;

  /// [child] con esta animación, según lo pulsado que esté: [press] va de 0 a 1.
  Widget _around(Animation<double> press, Widget child);
}

final class _ScaleAnimationButtonShared extends AnimationButtonShared {
  const _ScaleAnimationButtonShared({this.scale = 0.94}) : super._();

  final double scale;

  @override
  Widget _around(Animation<double> press, Widget child) => ScaleTransition(
    scale: press.drive(Tween(begin: 1, end: scale)),
    child: child,
  );
}

final class _SinkAnimationButtonShared extends AnimationButtonShared {
  const _SinkAnimationButtonShared({this.depth = 3}) : super._();

  final double depth;

  @override
  Widget _around(Animation<double> press, Widget child) => AnimatedBuilder(
    animation: press,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, depth * press.value),
      child: child,
    ),
    child: child,
  );
}

final class _FadeAnimationButtonShared extends AnimationButtonShared {
  const _FadeAnimationButtonShared({this.opacity = 0.6}) : super._();

  final double opacity;

  @override
  Widget _around(Animation<double> press, Widget child) => FadeTransition(
    opacity: press.drive(Tween(begin: 1, end: opacity)),
    child: child,
  );
}

final class _NoneAnimationButtonShared extends AnimationButtonShared {
  const _NoneAnimationButtonShared() : super._();

  @override
  Widget _around(Animation<double> press, Widget child) => child;
}
```

**The theme** says which colors of the application's theme it wears, and **the settings**, how it behaves:

<!-- include kitsune_task_flow:lib/interface/shared/components/button/container/theme_button_shared.dart#theme -->
```dart
/// Los colores de un [ButtonComponentShared], por lo que pesa en su pantalla.
/// Salen del tema de la aplicación: aquí solo se dice cuáles.
final class ThemeButtonShared {
  /// La acción principal: el fondo, con el color de la aplicación.
  const ThemeButtonShared.filled() : _quiet = false;

  /// La acción que acompaña a otra: sin fondo.
  const ThemeButtonShared.quiet() : _quiet = true;

  final bool _quiet;

  ButtonStyle _styleOf(ColorScheme scheme) => FilledButton.styleFrom(
    backgroundColor: _quiet ? Colors.transparent : scheme.primary,
    foregroundColor: _quiet ? scheme.primary : scheme.onPrimary,
  );
}
```

<!-- include kitsune_task_flow:lib/interface/shared/components/button/container/settings_button_shared.dart#settings -->
```dart
/// Cómo se comporta un [ButtonComponentShared].
final class SettingsButtonShared {
  /// Constructor.
  const SettingsButtonShared({
    this.waits = false,
    this.duration = const Duration(milliseconds: 120),
  });

  /// Si espera a que termine lo que hace: mientras tanto enseña el progreso y no
  /// se puede volver a pulsar.
  final bool waits;

  /// Cuánto tarda la animación en la ida, y otro tanto en la vuelta.
  final Duration duration;
}
```

**Each change has a single place:**

| What is wanted | Where it is changed |
|---|---|
| Another animation in all the buttons | `AnimationButtonShared.standard()`, one line |
| Another animation in a single button | Its parameter: `animation: const AnimationButtonShared.sink()` |
| An animation that does not exist | One more variant in `animation_button_shared.dart`; the head does not change |
| That a button waits until what it does is finished | Its parameter: `settings: const SettingsButtonShared(waits: true)` |

The button is in three places: "Retry", which waits for the load (stage 2), and the two of the dialog that asks for a text, where "Cancel" wears the `quiet` theme because it goes along with the main action.

![The dialog, with the button's two themes](images/new_project.png)

**What is gained by being a single unit**: `_around` and `_styleOf` are private, and the head uses them. Outside the component they do not exist.

**What the tool checks** is the same as in any other container:

- `container/` has two files or more (R7), and nobody from outside imports them (R8).
- **The names** (R39): `theme_button_shared` does not carry `component`, because the theme of a button is not a component.
- There is a single component per file (§6.3.2).
