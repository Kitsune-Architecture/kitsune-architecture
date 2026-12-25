---
title: "Etapa 6 · El layout"
version: "1.0"
spec: "3.0"
---
# Etapa 6 · El layout

> **Pantallas**: [los contenedores de `interface/`](../../../implementations/screens/kitsune-screens.md#3-los-contenedores-del-primer-nivel) y [el layout, con el router](../../../implementations/screens/kitsune-screens.md#62-el-layout-y-su-marco).

**Objetivo**: un marco con pestañas. Conviene distinguir dos cosas que suenan parecido: **una página es una sola ruta**; **un layout es una pantalla que se navega por páginas que son rutas**, y que comparten algo (aquí, la navegación), que va **una vez, en el marco**. El layout `home` tiene dos páginas: Proyectos y Acerca de.

```text
layouts/home/
├── home_layout.dart            El marco, y la puerta de entrada de sus páginas
├── views/navigation/           NavigationViewHome: el raíl o la barra
└── pages/
    ├── projects/               ProjectsPageHome, con su lógica y su vista
    ├── about/                  AboutPageHome
    └── pages_home.dart
```

## 6.1 El marco

El layout recibe la página activa y la pone junto a su navegación: **un raíl cuando la pantalla es ancha** y **una barra abajo cuando es angosta**. **La pestaña activa se deriva de la ruta**: no hay estado a mano que pueda desincronizarse. Y al elegir otra, navega **por nombre**:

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

**El archivo del layout es la puerta de entrada de sus páginas** (exporta `pages/pages_home.dart`): otra vez un barril compuesto, la idea de la [etapa 0](01-the-ground.md).

La navegación es **una vista del layout**, `NavigationViewHome`: la usan sus páginas a través del marco y no sale de él. No lee nada: el layout le dice qué pestaña está activa y qué hacer al elegir otra.

![La lista de proyectos, en angosto: la barra abajo](images/projects_narrow.png)

## 6.2 Las rutas del layout

**Un layout es un `ShellRoute`**: el marco se declara una vez y envuelve a sus páginas, que son sus rutas hijas. Sus rutas viven en `app/router/home/`, **aparte de las de las páginas independientes**, y el router de la app junta las dos ([etapa 3](04-navigation.md#31-el-router)).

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

![La página «Acerca de»](images/about.png)

## 6.3 Lo que se comparte: `shared/`

> **Pantallas**: [los componentes](../../../implementations/screens/kitsune-screens.md#42-los-componentes).

`shared/` es **lo global de toda la interfaz**. En el ejemplo, cinco carpetas, cada una nacida cuando algo empezó a compartirse:

| Carpeta | Qué guarda en el ejemplo |
|---|---|
| `injections/` | El único sitio que decide qué service se usa |
| `components/` | `MessageComponentShared`: un ícono, un mensaje y una acción opcional. `ButtonComponentShared`: un botón que se anima al pulsarlo |
| `dialogs/` | `TextDialogShared`: el diálogo que pide un nombre o un título |
| `helpers/` | `FailuresHelperShared`: las frases de los fallos |
| `extensions/` | `DateExtensionShared` (una fecha legible) y `FailureExtensionShared` (avisar de un fallo) |

**Un componente es independiente**: recibe todo por parámetros, no lee ninguna lógica y no importa `core/`. Por eso `MessageComponentShared` recibe el mensaje **ya escrito**: quien lo usa le pasa la frase del ayudante. **Si un componente necesitara leer una lógica, sería una vista** de su pantalla.

**`shared/` no tiene una lista cerrada**: no se crean carpetas vacías por si acaso, y cuando algo nuevo se comparte, nace la suya.

## 6.4 Un componente repartido en varios archivos

> **Pantallas**: [cómo se organiza un componente por dentro](../../../implementations/screens/kitsune-screens.md#422-cómo-se-organiza-por-dentro). **Base**: [el nombre de una pieza](../../../spec/06-naming.md#624-cuando-un-contenedor-alberga-varios-elementos).

`MessageComponentShared` cabe en un archivo: es la manera 1. `ButtonComponentShared` tiene tema, ajustes y cuatro animaciones, y sigue **la manera 2: una sola unidad de código en varios archivos**, uno por concepto.

```text
shared/components/button/
├── button_component_shared.dart         La cabeza: el botón, y lo único que se importa
└── container/                           Sin barril: son parte de la cabeza
    ├── animation_button_shared.dart     Cómo se mueve al pulsarlo
    ├── settings_button_shared.dart      Cómo se comporta
    └── theme_button_shared.dart         Qué colores lleva
```

**La cabeza** reúne sus partes con `part`. Lo que se enseña y lo que pasa al pulsar son parámetros normales; el tema, los ajustes y la animación llegan como clases, cada una con su valor por defecto:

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

**Las animaciones** son una clase `sealed` con sus variantes en el mismo archivo. Las variantes son privadas: quien usa el botón elige una con su constructor, y nunca la nombra.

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

**El tema** dice qué colores del tema de la aplicación lleva, y **los ajustes**, cómo se comporta:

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

**Cada cambio tiene un solo sitio:**

| Qué se quiere | Dónde se cambia |
|---|---|
| Otra animación en todos los botones | `AnimationButtonShared.standard()`, una línea |
| Otra animación en un solo botón | Su parámetro: `animation: const AnimationButtonShared.sink()` |
| Una animación que no existe | Una variante más en `animation_button_shared.dart`; la cabeza no cambia |
| Que un botón espere a que termine lo que hace | Su parámetro: `settings: const SettingsButtonShared(waits: true)` |

El botón está en tres sitios: «Reintentar», que espera a la carga (etapa 2), y los dos del diálogo que pide un texto, donde «Cancelar» lleva el tema `quiet` porque acompaña a la acción principal.

![El diálogo, con los dos temas del botón](images/new_project.png)

**Lo que se gana al ser una sola unidad**: `_around` y `_styleOf` son privados, y la cabeza los usa. Fuera del componente no existen.

**Lo que comprueba la herramienta** es lo mismo que en cualquier otro contenedor:

- `container/` tiene dos archivos o más (R7), y nadie de fuera los importa (R8).
- **Los nombres** (R39): `theme_button_shared` no lleva `component`, porque el tema de un botón no es un componente.
- Hay un solo componente por archivo (§6.3.2).
