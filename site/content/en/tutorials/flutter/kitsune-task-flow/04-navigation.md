---
source_hash: 1af40cbeb58ed60696e1ceb30cd52f55129a36254e3927a5a6844e5925ce19af
title: "Stage 3 · Another screen and navigation"
version: "1.0"
spec: "3.0"
---
# Stage 3 · Another screen and navigation

> **Screens**: [how each one navigates](../../../implementations/screens/kitsune-screens.md#6-how-each-one-navigates).

**Goal**: a second screen, the detail of a project, and the navigation to reach it. Another useful failure appears: asking for a project that does not exist.

## 3.1 The router

**Every change of screen goes through the router**, in `app/router/`. With go_router, each screen is declared as a route (an address like `/project/3`) and **it is declared typed**: the generator checks the parameters. The detail is a **standalone page**, full screen, outside any layout:

<!-- include kitsune_task_flow:lib/interface/app/router/pages/pages_router_app.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/pages/pages_interface.dart';

part 'pages_router_app.g.dart';

/// Rutas de las páginas independientes (fuera de cualquier layout).
List<RouteBase> get pagesRouter => $appRoutes;

/// Detalle de un proyecto: página independiente, pantalla completa.
@TypedGoRoute<ProjectDetailRoute>(
  path: ProjectDetailPage.path,
  name: ProjectDetailPage.name,
)
class ProjectDetailRoute extends GoRouteData with $ProjectDetailRoute {
  /// Constructor.
  const ProjectDetailRoute({required this.projectId});

  /// Id del proyecto a mostrar.
  final int projectId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProjectDetailPage(projectId: projectId);
}
```

The app's router joins the routes of the `home` layout with those of the standalone pages:

<!-- include kitsune_task_flow:lib/interface/app/router/router_app.dart -->
```dart
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/app/router/home/home_router_app.dart'
    show homeRouter;
import 'package:kitsune_task_flow/interface/app/router/pages/pages_router_app.dart'
    show pagesRouter;
import 'package:kitsune_task_flow/interface/layouts/layouts_interface.dart';

/// Router de la aplicación: combina las rutas del layout `home` con las de las
/// páginas independientes. Las rutas se declaran tipadas, pero las pantallas
/// las navegan **por nombre**, para no importar `app/router/`.
final GoRouter appRouter = GoRouter(
  initialLocation: ProjectsPageHome.path,
  routes: [...homeRouter, ...pagesRouter],
);
```

## 3.2 Navigating by name

> **Screens**: [between screens: by name](../../../implementations/screens/kitsune-screens.md#61-between-screens-a-screen-does-not-know-the-router).

Routes are declared typed, but **they are navigated by name**. A screen that called `ProjectDetailRoute(...)` would have to import `app/router/`, and the dependency would be reversed: `app/` composes the interface, not the interface `app/`. That is why each page publishes its `path` and its `name`, and the row of the list opens the detail with `context.pushNamed(ProjectDetailPage.name, pathParameters: …)`: it is its `onOpen`, in the view of [stage 2](03-the-first-screen.md#23-the-page-and-its-view). **`Navigator` is only used to close the dialog one opened.**

## 3.3 The detail page

The detail joins **two domains, each with its logic**: the project (`ProjectDetailLogic`) and its tasks (`TasksLogicProjectDetail`, in [stage 4](05-a-second-domain.md)). The page is **the only entrance to its views**: the header and the list of tasks, which live in `project_detail/views/` and carry the owner in the name.

<!-- include kitsune_task_flow:lib/interface/pages/project_detail/project_detail_page.dart#page -->
```dart
/// Detalle de un proyecto: página independiente, a pantalla completa.
///
/// Junta dos dominios, cada uno con su lógica: el proyecto
/// (`ProjectDetailLogic`) y sus tareas (`TasksLogicProjectDetail`). La página
/// es la única entrada a sus vistas.
class ProjectDetailPage extends ConsumerWidget {
  /// Constructor.
  const ProjectDetailPage({required this.projectId, super.key});

  /// Id del proyecto.
  final int projectId;

  /// Plantilla de ruta (con el parámetro del id).
  static const String path = '/project/:projectId';

  /// Nombre de la ruta.
  static const String name = 'project_detail';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del proyecto'),
        actions: [
          IconButton(
            tooltip: 'Terminar todas las tareas',
            onPressed: () => _finish(context, ref),
            icon: const Icon(Icons.done_all),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nueva tarea',
        onPressed: () => _create(context, ref),
        child: const Icon(Icons.add_task),
      ),
      body: switch (ref.watch(projectDetailLogicProvider(projectId))) {
        LoadingProjectDetail() => const Center(
          child: CircularProgressIndicator(),
        ),
        FailureProjectDetail(:final failure) => MessageComponentShared(
          icon: Icons.error_outline,
          message: FailuresHelperShared.sentence(failure),
        ),
        LoadedProjectDetail(:final project) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeaderViewProjectDetail(
              name: project.name,
              created: project.createdAt.label,
            ),
            const Divider(),
            Expanded(child: TaskListViewProjectDetail(projectId: projectId)),
          ],
        ),
      },
    );
  }

  /// Termina todas las tareas. Si solo falló la copia, dice las dos cosas: lo
  /// que se hizo y lo que no.
  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(tasksLogicProjectDetailProvider(projectId).notifier)
        .finish();
    if (!context.mounted) {
      return;
    }
    result.resolve(
      onSuccess: (finished, _) {
        if (!finished.hasBackup) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Las tareas están terminadas, pero no se pudo guardar la copia.',
              ),
            ),
          );
        }
      },
      onFailure: context.showFailure,
    );
  }

  /// Pide el título y crea la tarea.
  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final title = await TextDialogShared.open(
      context,
      title: 'Nueva tarea',
      label: 'Título',
      confirm: 'Crear',
    );
    if (title == null) {
      return;
    }
    final failure = await ref
        .read(tasksLogicProjectDetailProvider(projectId).notifier)
        .create(title);
    if (context.mounted) {
      context.showFailure(failure);
    }
  }
}
```

The button on the bar finishes all the tasks and stores a backup. **It can go halfway well**, and the page says so; the reason is in [stage 5](06-real-time-and-atomic.md#54-several-services-what-happens-when-a-step-fails).

Notice that `ProjectDetailPage` and `ProjectDetailLogic` carry no owner: **the owner does not name itself**. Its views do: `HeaderViewProjectDetail`, `TaskListViewProjectDetail`.

![The detail: two views, two logics](images/project_detail.png)

## 3.4 The "not found" failure

When it opens, the detail's logic asks for the project by its id. If it does not exist, the service answers `NotFoundFailuresResponseRule.keyed(KeyProjectsDataRule.notFound)`, the logic keeps it in its failure state and the page paints its sentence: *«El proyecto ya no existe.»* (*the project no longer exists*). It is the same `.resolve()` as always: it serves the success as well as any failure.
