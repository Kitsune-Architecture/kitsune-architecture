---
title: "Stage 6 · The layout"
version: "1.0"
spec: "2.1"
source_hash: 0612545429baad78b81d0a3ab6ff734cb883e41671e4bb519f2e7f25216df3ae
---
# Stage 6 · The layout

> **Norm**: [the sub-layers of `interface/`](../../implementations/flutter/kitsune-flutter.md#the-sub-layers-of-interface) and [the layout, with the router](../../implementations/flutter/kitsune-flutter.md#the-layout-with-the-router).

**Goal**: a frame with tabs. It is worth telling apart two things that sound alike: **a page is a single route**; **a layout is a screen navigated through pages that are routes**, and that share something —here, the navigation—, which goes **once, in the frame**. The `home` layout has two pages: Projects and About.

```text
layouts/home/
├── home_layout.dart            The frame, and the entrance of its pages
├── views/navigation/           NavigationViewHome: the rail or the bar
└── pages/
    ├── projects/               ProjectsPageHome, with its logic and its view
    ├── about/                  AboutPageHome
    └── pages_home.dart
```

## The frame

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

**The layout's file is the entrance of its pages** —it exports `pages/pages_home.dart`—: a composite barrel again, the idea of [stage 0](01-the-ground.md).

The navigation is **a view of the layout**, `NavigationViewHome`: its pages use it through the frame and it does not leave it. It reads nothing: the layout tells it which tab is active and what to do when another is chosen.

![The list of projects, narrow: the bar at the bottom](images/projects_narrow.png)

## The routes of the layout

**A layout is a `ShellRoute`**: the frame is declared once and wraps its pages, which are its child routes. Its routes live in `app/router/home/`, **apart from those of the standalone pages**, and the app's router joins the two ([stage 3](04-navigation.md#the-router)).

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

![The "About" page](images/about.png)

## What is shared: `shared/`

> **Norm**: [components](../../implementations/flutter/kitsune-flutter.md#components).

`shared/` is **what is global to the whole interface**. In the example, five folders, each born when something started being shared:

| Folder | What it holds in the example |
|---|---|
| `injections/` | The only place that decides which service is used |
| `components/` | `MessageComponentShared`: an icon, a message and an optional action |
| `dialogs/` | `TextDialogShared`: the dialog that asks for a name or a title |
| `helpers/` | `FailuresHelperShared`: the sentences of failures |
| `extensions/` | `DateExtensionShared` (a readable date) and `FailureExtensionShared` (telling about a failure) |

**A component is independent**: it receives everything by parameters, reads no logic and does not import `core/`. That is why `MessageComponentShared` receives the message **already written**: whoever uses it passes the helper's sentence. **If a component needed to read a logic, it would be a view** of its screen.

**`shared/` has no closed list**: no empty folders are created just in case, and when something new is shared, its own is born.
