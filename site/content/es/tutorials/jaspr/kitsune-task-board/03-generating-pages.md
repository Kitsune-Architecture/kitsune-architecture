---
title: "Etapa 2 · Generar las páginas"
version: "1.0"
spec: "3.0"
---
# Etapa 2 · Generar las páginas

> **Base**: [`interface/`](../../../spec/04-structure.md#44-interface) y [el punto de entrada](../../../spec/05-data-flow.md#511-punto-de-entrada-frontend-vs-backend). **Pantallas**: [los contenedores de `interface/`](../../../implementations/screens/kitsune-screens.md#3-los-contenedores-del-primer-nivel) y [cargar datos al generar](08-jaspr-and-dart.md#75-cargar-datos-al-generar).

**Objetivo**: la portada y una página por proyecto, generadas al compilar con los datos que lee `core/`. Al terminar, `jaspr build` deja un HTML por proyecto, y un archivo mal escrito se publica con un aviso en vez de romper el sitio.

## 2.1 La interfaz

```text
interface/
├── app/              El documento, el router y los estilos globales
├── layouts/board/    El marco de todas las páginas, con sus páginas dentro
│   ├── pages/        home · project
│   ├── views/        top_bar (la barra de arriba)
│   └── logic/        search (etapa 4)
└── shared/           Lo que comparten varias piezas
    ├── injections/   Quién hay detrás de cada consumer
    ├── logic/        board · tasks · build
    ├── helpers/      Las frases de los fallos, las rutas
    ├── components/   button (etapa 3) · progress · status
    ├── texts/        Los textos del sitio
    └── outputs/      La forma del índice de búsqueda (etapa 4)
```

`injections/` es lo único que fija la Base, y aquí vive en `shared/`, el contenedor de lo global. Lo demás lo recomienda Kitsune para pantallas: el propio `shared/`, `app/` con el router, y `layouts/` con los marcos y sus páginas. Este sitio tiene un solo marco, y todas sus páginas van dentro.

## 2.2 El injection: quién hay detrás

Un injection **instancia y compone, nada más**: ni una condición. Es el único sitio que sabe qué service hay detrás de un consumer, y de dónde lee.

<!-- include kitsune_task_board:lib/interface/shared/injections/tasks/tasks_injection_shared.dart#injection -->
```dart
/// Las tareas, leídas de los archivos de sus proyectos. Instancia y compone,
/// nada más (R27): ni una condición. De la generación.
TasksConsumerRule tasksInjectionShared() =>
    TasksConsumerRule(service: TasksServiceUse());
```

## 2.3 La lógica: qué hacer con cada respuesta

**La lógica es la que habla con `core/`** (R28). En una app, le llega una acción de la persona. **Al generar, le llega la generación de una página**, que es aquí el punto de entrada, y procesa la respuesta igual: por su tipo, sin olvidar ninguno.

<!-- include kitsune_task_board:lib/interface/shared/logic/tasks/tasks_logic_shared.dart -->
```dart
import 'package:kitsune_task_board/core/core.dart';
import 'package:kitsune_task_board/interface/shared/helpers/helpers_shared.dart';
import 'package:kitsune_task_board/interface/shared/injections/injections_shared.dart';

/// Lo que una página muestra de las tareas de un proyecto: las tareas y su
/// avance, o por qué no se pueden mostrar.
typedef StateTasksShared = ({
  List<TasksDataRule> tasks,
  ProgressTasksDataRule? progress,
  FailuresResponseRule? problem,
});

// #region logic
/// Las tareas de un proyecto, al generar. La usan la portada y la página del
/// proyecto: por eso es global (§4.4, el alcance decide).
///
/// La página, al generarse, es el punto de entrada (§5.11) y se lo pide a
/// esta lógica, que invoca el consumer y procesa la respuesta como cualquier
/// otra (R28).
final class TasksLogicShared {
  TasksLogicShared({TasksConsumerRule? consumer})
    : _tasks = consumer ?? tasksInjectionShared();

  final TasksConsumerRule _tasks;

  /// Las tareas de [projectId] y su avance.
  ///
  /// **Por el tipo del fallo, de forma exhaustiva** (R30): un archivo con
  /// una tarea mal escrita genera la página con un aviso ([problem]), para
  /// que el resto del tablero se publique; cualquier otro fallo para la
  /// compilación. Nunca se traga en silencio.
  Future<StateTasksShared> load(String projectId) async {
    final response = await _tasks.byProject(projectId);
    return response.resolve<StateTasksShared>(
      onSuccess: (tasks, _) => _tasks
          .progress(tasks)
          .resolve<StateTasksShared>(
            onSuccess: (progress, _) =>
                (tasks: tasks, progress: progress, problem: null),
            onFailure: (failure) => _stop(projectId, failure),
          ),
      onFailure: (failure) => switch (failure) {
        ValidationFailuresResponseRule() => (
          tasks: const <TasksDataRule>[],
          progress: null,
          problem: failure,
        ),
        NotFoundFailuresResponseRule() ||
        InfrastructureFailuresResponseRule() ||
        ConflictFailuresResponseRule() ||
        UnauthorizedFailuresResponseRule() => _stop(projectId, failure),
      },
    );
  }

  static Never _stop(String projectId, FailuresResponseRule failure) =>
      throw StateError(
        'No se puede generar el proyecto $projectId: ${failureText(failure)}',
      );
}
// #endregion logic
```

Lo importante es **la decisión ante un fallo**. Hay dos salidas, y nunca una tercera que se lo trague:

- **Una validación genera la página con un aviso.** Un proyecto con una tarea mal escrita no rompe el tablero entero: su página dice qué archivo revisar, y el resto se publica.
- **Cualquier otro fallo para la compilación.** Un disco que no se puede leer no es algo que el sitio pueda contar: publicarlo a medias diría algo falso.

**Es global**, en `shared/logic/`, porque la usan la portada y la página del proyecto. Una lógica que use una sola página vivirá junto a ella. La que lee el tablero entero, `BoardLogicShared`, también para la compilación ante cualquier fallo: sin proyectos no hay sitio.

## 2.4 Las frases de los fallos

`core/` dice **por qué** falló algo. **Cómo decirlo es de la interfaz**, y vive en un solo sitio, por el tipo y la clave, sin olvidar ninguno: un tipo o una clave nueva sin su frase no compila.

<!-- include kitsune_task_board:lib/interface/shared/helpers/failures/failures_helper_shared.dart#failures -->
```dart
/// **La frase de cada fallo, en un solo sitio** (§5.3): `core/` dice por
/// qué, y la interfaz decide cómo decirlo. Por el tipo y la clave, de forma
/// exhaustiva (R30): un tipo o una clave nueva sin su frase no compila.
String failureText(FailuresResponseRule failure) => switch (failure) {
  ProjectValidationFailuresResponseRule(:final projectId, :final key) =>
    '${AppConstantConfig.projectsFolder}/$projectId.yaml: ${_keyText(key)}',
  ValidationFailuresResponseRule(:final key) => _keyText(key),
  NotFoundFailuresResponseRule() => 'no existe',
  InfrastructureFailuresResponseRule() =>
    'no se pudo leer o escribir el disco (el registro dice por qué)',
  ConflictFailuresResponseRule() => 'choca con lo que ya hay',
  UnauthorizedFailuresResponseRule() => 'no se pudo abrir',
};

/// La frase de la clave de un dominio, o una general si el fallo no trae.
String _keyText(KeyFailuresResponseRule? key) => switch (key) {
  final KeyProjectsDataRule key => _projectsText(key),
  final KeyTasksDataRule key => _tasksText(key),
  _ => 'los datos no son válidos',
};

String _projectsText(KeyProjectsDataRule key) => switch (key) {
  KeyProjectsDataRule.idInvalid =>
    'el nombre del archivo solo puede tener minúsculas, números y guiones',
  KeyProjectsDataRule.nameEmpty => 'el proyecto no tiene nombre',
  KeyProjectsDataRule.nameTooLong =>
    'el nombre del proyecto es demasiado largo',
};

String _tasksText(KeyTasksDataRule key) => switch (key) {
  KeyTasksDataRule.titleEmpty => 'hay una tarea sin título',
  KeyTasksDataRule.titleTooLong =>
    'hay una tarea con un título demasiado largo',
  KeyTasksDataRule.statusUnknown =>
    'hay una tarea con un estado que no es todo, doing ni done',
};
```

Aquí se ve para qué sirve el fallo refinado de la etapa 1: **`ProjectValidationFailuresResponseRule` lleva el id, y la frase lo convierte en el archivo que hay que abrir.**

## 2.5 La página que espera

Una página que necesita datos antes de existir es un **`AsyncStatelessComponent`**, que solo existe al generar. **Espera a su lógica, nunca a la fuente**: llamar a un consumer desde la página, como enseña el ejemplo de la documentación de Jaspr, sería la página saltándose su lógica.

<!-- include kitsune_task_board:lib/interface/layouts/board/pages/project/project_page_board.dart -->
```dart
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:kitsune_task_board/configs/configs.dart';
import 'package:kitsune_task_board/core/core.dart';
import 'package:kitsune_task_board/interface/layouts/board/pages/project/views/views_project_board.dart';
import 'package:kitsune_task_board/interface/shared/shared_interface.dart';

/// La página de un proyecto: su cabecera y sus tareas.
///
/// Espera a su lógica antes de generarse. Si la lógica trae un aviso, la
/// página se genera con él, **declarado**: nunca una página vacía sin decir
/// por qué.
class ProjectPageBoard extends AsyncStatelessComponent {
  const ProjectPageBoard({
    required this.board,
    required this.project,
    super.key,
  });

  final BoardLogicShared board;
  final ProjectsDataRule project;

  @override
  Future<Component> build(BuildContext context) async {
    final state = await TasksLogicShared().load(project.id);
    return div(classes: 'project-page-board', [
      a(href: board.url(homeRoute), classes: 'project-page-board__back', [
        .text('← ${BoardTextShared.back}'),
      ]),
      HeaderViewProjectBoard(project: project, progress: state.progress),
      if (state.problem case final problem?)
        div(classes: 'project-page-board__notice', [
          p([.text(BoardTextShared.notice)]),
          p([.text(failureText(problem))]),
        ])
      else
        // Lo que se hidrata recibe tipos simples, no data rules: la página
        // lee los campos y le pasa solo lo que necesita (R31, R37).
        TasksViewProjectBoard(
          tasks: [
            for (final t in state.tasks)
              ItemTasksProjectBoard(
                title: t.title,
                status: t.status.name,
                label: statusText(t.status),
              ),
          ],
          statuses: {
            for (final s in StatusTasksDataRule.values) s.name: statusText(s),
          },
          all: BoardTextShared.all,
          filter: BoardTextShared.filter,
          empty: BoardTextShared.noTasks,
          showAll: BoardTextShared.showAll,
        ),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.project-page-board__back').styles(
      raw: {
        'display': 'inline-block',
        'margin-bottom': '1.5rem',
        'color': StylesConstantConfig.textSoft,
        'text-decoration': 'none',
      },
    ),
    css('.project-page-board__back:hover')
        .styles(raw: {'color': StylesConstantConfig.accent}),
    css('.project-page-board__notice').styles(
      raw: {
        'padding': '1rem 1.2rem',
        'border-radius': StylesConstantConfig.radius,
        'background': StylesConstantConfig.accentSoft,
        'color': StylesConstantConfig.text,
      },
    ),
    css('.project-page-board__notice p').styles(raw: {'margin': '0'}),
    css('.project-page-board__notice p:first-child')
        .styles(raw: {'font-weight': '700'}),
  ];
}
```

**El aviso es declarado**: si la lógica trae un problema, la página lo dice con su frase. Nunca se genera una página vacía sin decir por qué.

**Lo que se hidrata recibe tipos simples.** `TasksViewProjectBoard` es la única pieza de esta página que responde en el navegador, y no recibe los data rules: la página lee sus campos y le pasa solo lo que necesita. Es la etapa 3.

## 2.6 El router: las rutas salen de los datos

La aplicación vive en `app/`: el documento y el router. **Hay una ruta por proyecto**, y salen de los proyectos que la lógica ya leyó: en modo estático, cada una se genera como su propio HTML.

<!-- include kitsune_task_board:lib/interface/app/app_interface.dart#router -->
```dart
/// El tablero, con los proyectos que su lógica [board] ya leyó por `core/`.
///
/// **Las rutas salen de los datos**: una por proyecto. En modo estático,
/// cada una se genera como su propio HTML. **El marco se declara una sola
/// vez**, en la `ShellRoute`: una página no puede olvidarse de él.
Component appInterface(BoardLogicShared board) => Document(
  title: AppConstantConfig.name,
  lang: 'es',
  // Sin <base>: mandaría los enlaces a #anclas a la raíz.
  base: null,
  meta: {'description': BoardTextShared.description},
  head: [
    // El script del navegador, con la base delante: Jaspr lo escribiría
    // desde la raíz del dominio.
    script(src: '${board.base}main.client.dart.js', defer: true),
  ],
  body: Router(
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            BoardLayout(base: board.base, child: child),
        routes: [
          Route(
            path: homeRoute,
            title: AppConstantConfig.name,
            builder: (context, state) => HomePageBoard(board: board),
          ),
          for (final project in board.projects)
            Route(
              path: projectRoute(project.id),
              title: '${project.name} · ${AppConstantConfig.name}',
              builder: (context, state) =>
                  ProjectPageBoard(board: board, project: project),
            ),
        ],
      ),
    ],
  ),
);
```

**El marco se declara una sola vez**, en la `ShellRoute`: la barra de arriba, el contenido y el pie. Una página no puede olvidarse de él, y un segundo marco sería un segundo layout, no una reorganización.

**El script del navegador va con la base delante.** Si el sitio se publica bajo una ruta (`/kitsune_task_board/` en GitHub Pages), Jaspr lo escribiría desde la raíz del dominio. Por eso el archivo de arranque no le pasa `clientId` a Jaspr, y la aplicación lo declara ella misma. El cierre vuelve sobre esto.

## 2.7 Qué hay al terminar

```text
build/jaspr/
├── index.html                       La portada
└── projects/
    ├── app-movil/index.html
    ├── lanzamiento/index.html
    └── sitio-web/index.html
```

![La portada, en ancho](images/home_wide.png)

Prueba a romper un archivo: cambia el `status` de una tarea a `hecho` y vuelve a compilar. La página de ese proyecto dice qué archivo revisar, y las demás siguen iguales. En la etapa 3, lo que responde en el navegador.
