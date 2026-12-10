---
title: "Etapa 6 · El layout"
version: "1.0"
spec: "2.1"
---
# Etapa 6 · El layout

> **Norma**: [las sub-capas de `interface/`](../../implementations/flutter/kitsune-flutter.md#las-sub-capas-de-interface) y [el layout, con el router](../../implementations/flutter/kitsune-flutter.md#el-layout-con-el-router).

**Objetivo**: un marco con pestañas. Conviene distinguir dos cosas que suenan parecido: **una página es una sola ruta**; **un layout es una pantalla que se navega por páginas que son rutas**, y que comparten algo —aquí, la navegación—, que va **una vez, en el marco**. El layout `home` tiene dos páginas: Proyectos y Acerca de.

```text
layouts/home/
├── home_layout.dart            El marco, y la puerta de entrada de sus páginas
├── views/navigation/           NavigationViewHome: el raíl o la barra
└── pages/
    ├── projects/               ProjectsPageHome, con su lógica y su vista
    ├── about/                  AboutPageHome
    └── pages_home.dart
```

## El marco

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

**El archivo del layout es la puerta de entrada de sus páginas** —exporta `pages/pages_home.dart`—: otra vez un barril compuesto, la idea de la [etapa 0](01-the-ground.md).

La navegación es **una vista del layout**, `NavigationViewHome`: la usan sus páginas a través del marco y no sale de él. No lee nada: el layout le dice qué pestaña está activa y qué hacer al elegir otra.

![La lista de proyectos, en angosto: la barra abajo](images/projects_narrow.png)

## Las rutas del layout

**Un layout es un `ShellRoute`**: el marco se declara una vez y envuelve a sus páginas, que son sus rutas hijas. Sus rutas viven en `app/router/home/`, **aparte de las de las páginas independientes**, y el router de la app junta las dos ([etapa 3](04-navigation.md#el-router)).

<!-- include kitsune_task_flow:lib/interface/app/router/home/home_router.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/layouts/layouts.dart';

part 'home_router.g.dart';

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

## Lo que se comparte: `shared/`

> **Norma**: [los componentes](../../implementations/flutter/kitsune-flutter.md#los-componentes).

`shared/` es **lo global de toda la interfaz**. En el ejemplo, cinco carpetas, cada una nacida cuando algo empezó a compartirse:

| Carpeta | Qué guarda en el ejemplo |
|---|---|
| `injections/` | El único sitio que decide qué service se usa |
| `components/` | `MessageComponentShared`: un ícono, un mensaje y una acción opcional |
| `dialogs/` | `TextDialogShared`: el diálogo que pide un nombre o un título |
| `helpers/` | `FailuresHelperShared`: las frases de los fallos |
| `extensions/` | `DateExtensionShared` (una fecha legible) y `FailureExtensionShared` (avisar de un fallo) |

**Un componente es independiente**: recibe todo por parámetros, no lee ninguna lógica y no importa `core/`. Por eso `MessageComponentShared` recibe el mensaje **ya escrito**: quien lo usa le pasa la frase del ayudante. **Si un componente necesitara leer una lógica, sería una vista** de su pantalla.

**`shared/` no tiene una lista cerrada**: no se crean carpetas vacías por si acaso, y cuando algo nuevo se comparte, nace la suya.
