---
title: "Etapa 3 · Otra pantalla y la navegación"
version: "1.0"
spec: "3.0"
---
# Etapa 3 · Otra pantalla y la navegación

> **Pantallas**: [cómo navega cada una](../../../implementations/screens/kitsune-screens.md#6-cómo-navega-cada-una).

**Objetivo**: una segunda pantalla, el detalle de un proyecto, y la navegación para llegar a ella. Aparece otro fallo útil: pedir un proyecto que no existe.

## 3.1 El router

**Todo cambio de pantalla pasa por el router**, en `app/router/`. Con go_router, cada pantalla se declara como una ruta (una dirección como `/project/3`) y **se declara tipada**: el generador comprueba los parámetros. El detalle es una **página independiente**, a pantalla completa, fuera de cualquier layout:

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

El router de la app junta las rutas del layout `home` con las de las páginas independientes:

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

## 3.2 Navegar por nombre

> **Pantallas**: [entre pantallas: por nombre](../../../implementations/screens/kitsune-screens.md#61-entre-pantallas-una-pantalla-no-conoce-el-router).

Las rutas se declaran tipadas, pero **se navegan por nombre**. Una pantalla que llamara a `ProjectDetailRoute(...)` tendría que importar `app/router/`, y la dependencia quedaría al revés: `app/` compone la interfaz, no la interfaz a `app/`. Por eso cada página publica su `path` y su `name`, y la fila de la lista abre el detalle con `context.pushNamed(ProjectDetailPage.name, pathParameters: …)`: es su `onOpen`, en la vista de la [etapa 2](03-the-first-screen.md#23-la-página-y-su-vista). **`Navigator` solo se usa para cerrar el diálogo que uno abrió.**

## 3.3 La página del detalle

El detalle junta **dos dominios, cada uno con su lógica**: el proyecto (`ProjectDetailLogic`) y sus tareas (`TasksLogicProjectDetail`, en la [etapa 4](05-a-second-domain.md)). La página es **la única entrada a sus vistas**: la cabecera y la lista de tareas, que viven en `project_detail/views/` y llevan el dueño en el nombre.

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

El botón de la barra termina todas las tareas y guarda una copia. **Puede salir bien a medias**, y la página lo dice; el porqué está en la [etapa 5](06-real-time-and-atomic.md#54-varios-services-qué-pasa-cuando-falla-un-paso).

Fíjate en que `ProjectDetailPage` y `ProjectDetailLogic` no llevan dueño: **el dueño no se nombra a sí mismo**. Sus vistas sí: `HeaderViewProjectDetail`, `TaskListViewProjectDetail`.

![El detalle: dos vistas, dos lógicas](images/project_detail.png)

## 3.4 El fallo «no encontrado»

Al abrirse, la lógica del detalle pide el proyecto por su id. Si no existe, el service responde `NotFoundFailuresResponseRule.keyed(KeyProjectsDataRule.notFound)`, la lógica lo guarda en su estado de fallo y la página pinta su frase: *«El proyecto ya no existe.»* Es el mismo `.resolve()` de siempre: sirve igual para el éxito que para cualquier fallo.
