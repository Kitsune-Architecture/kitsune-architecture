---
source_hash: f75de020bcccc49bec4e8d0205abeb93ff5e918f80aacb47a752d6295fb23780
title: "Stage 2 · Generating the pages"
version: "1.0"
spec: "3.0"
---
# Stage 2 · Generating the pages

> **Base**: [`interface/`](../../../spec/04-structure.md#44-interface) and [the entry point](../../../spec/05-data-flow.md#511-entry-point-frontend-vs-backend). **Screens**: [the containers of `interface/`](../../../implementations/screens/kitsune-screens.md#3-the-first-level-containers) and [loading data while generating](08-jaspr-and-dart.md#75-loading-data-while-generating).

**Goal**: the home page and one page per project, generated while building with the data `core/` reads. At the end, `jaspr build` leaves one HTML per project, and a badly written file is published with a notice instead of breaking the site.

## 2.1 The interface

```text
interface/
├── app/              The document, the router and the global styles
├── layouts/board/    The frame of every page, with its pages inside
│   ├── pages/        home · project
│   ├── views/        top_bar (the bar at the top)
│   └── logic/        search (stage 4)
└── shared/           What several pieces share
    ├── injections/   Who is behind each consumer
    ├── logic/        board · tasks · build
    ├── helpers/      The sentences of the failures, the routes
    ├── components/   button (stage 3) · progress · status
    ├── texts/        The texts of the site
    └── outputs/      The shape of the search index (stage 4)
```

`injections/` is the only thing the Base fixes, and here it lives in `shared/`, the container for what is global. The rest is recommended by Kitsune for screens: `shared/` itself, `app/` with the router, and `layouts/` with the frames and their pages. This site has a single frame, and all its pages go inside.

## 2.2 The injection: who is behind

An injection **instantiates and composes, nothing more**: not one condition. It is the only place that knows which service is behind a consumer, and where it reads from.

<!-- include kitsune_task_board:lib/interface/shared/injections/tasks/tasks_injection_shared.dart#injection -->
```dart
/// The tasks, read from the files of their projects. It instantiates and
/// composes, nothing else (R27): not a single condition. Of the generation.
TasksConsumerRule tasksInjectionShared() =>
    TasksConsumerRule(service: TasksServiceUse());
```

## 2.3 The logic: what to do with each response

**The logic is the one that talks to `core/`** (R28). In an app, an action of the person reaches it. **While generating, what reaches it is the generation of a page**, which is the entry point here, and it processes the response the same way: by its type, without forgetting any.

<!-- include kitsune_task_board:lib/interface/shared/logic/tasks/tasks_logic_shared.dart -->
```dart
import 'package:kitsune_task_board/core/core.dart';
import 'package:kitsune_task_board/interface/shared/helpers/helpers_shared.dart';
import 'package:kitsune_task_board/interface/shared/injections/injections_shared.dart';

/// What a page shows of the tasks of a project: the tasks and their progress,
/// or why they cannot be shown.
typedef StateTasksShared = ({
  List<TasksDataRule> tasks,
  ProgressTasksDataRule? progress,
  FailuresResponseRule? problem,
});

// #region logic
/// The tasks of a project, while generating. The home page and the page of the
/// project use it: that is why it is global (§4.4, the scope decides).
///
/// The page, when it is generated, is the entry point (§5.11) and asks this
/// logic for it, which invokes the consumer and processes the response like any
/// other (R28).
final class TasksLogicShared {
  TasksLogicShared({TasksConsumerRule? consumer})
    : _tasks = consumer ?? tasksInjectionShared();

  final TasksConsumerRule _tasks;

  /// The tasks of [projectId] and their progress.
  ///
  /// **By the type of the failure, exhaustively** (R30): a file with a badly
  /// written task generates the page with a notice ([problem]), so that the
  /// rest of the board is published; any other failure stops the build. It is
  /// never swallowed in silence.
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
        'Cannot generate the project $projectId: ${failureText(failure)}',
      );
}
// #endregion logic
```

What matters is **the decision on a failure**. There are two ways out, and never a third that swallows it:

- **A validation generates the page with a notice.** A project with a badly written task does not break the whole board: its page says which file to check, and the rest is published.
- **Any other failure stops the build.** A disk that cannot be read is not something the site can tell: publishing it halfway would say something false.

**It is global**, in `shared/logic/`, because the home page and the project page use it. A logic used by a single page will live next to it. The one that reads the whole board, `BoardLogicShared`, also stops the build on any failure: without projects there is no site.

## 2.4 The sentences of the failures

`core/` says **why** something failed. **How to say it belongs to the interface**, and it lives in a single place, by the type and the key, forgetting none: a new type or key without its sentence does not compile.

<!-- include kitsune_task_board:lib/interface/shared/helpers/failures/failures_helper_shared.dart#failures -->
```dart
/// **The sentence of each failure, in a single place** (§5.3): `core/` says
/// why, and the interface decides how to say it. By the type and the key,
/// exhaustively (R30): a new type or key without its sentence does not compile.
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

/// The sentence of the key of a domain, or a general one if the failure brings
/// none.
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

Here you see what the refined failure of stage 1 is for: **`ProjectValidationFailuresResponseRule` carries the id, and the sentence turns it into the file to open.**

## 2.5 The page that waits

A page that needs data before it exists is an **`AsyncStatelessComponent`**, which only exists while generating. **It waits for its logic, never for the source**: calling a consumer from the page, as the example in Jaspr's documentation teaches, would be the page skipping its logic.

<!-- include kitsune_task_board:lib/interface/layouts/board/pages/project/project_page_board.dart -->
```dart
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:kitsune_task_board/configs/configs.dart';
import 'package:kitsune_task_board/core/core.dart';
import 'package:kitsune_task_board/interface/layouts/board/pages/project/views/views_project_board.dart';
import 'package:kitsune_task_board/interface/shared/shared_interface.dart';

/// The page of a project: its header and its tasks.
///
/// It waits for its logic before being generated. If the logic brings a notice,
/// the page is generated with it, **declared**: never an empty page that does
/// not say why.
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
        // What is hydrated receives simple types, not data rules: the page
        // reads the fields and passes it only what it needs (R31, R37).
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

**The notice is declared**: if the logic brings a problem, the page says it with its sentence. An empty page is never generated without saying why.

**What is hydrated gets simple types.** `TasksViewProjectBoard` is the only piece of this page that responds in the browser, and it does not get the data rules: the page reads their fields and passes it only what it needs. That is stage 3.

## 2.6 The router: the routes come from the data

The application lives in `app/`: the document and the router. **There is one route per project**, and they come from the projects the logic already read: in static mode, each one is generated as its own HTML.

<!-- include kitsune_task_board:lib/interface/app/app_interface.dart#router -->
```dart
/// The board, with the projects its logic [board] has already read through
/// `core/`.
///
/// **The routes come out of the data**: one per project. In static mode, each
/// one is generated as its own HTML. **The frame is declared only once**, in
/// the `ShellRoute`: a page cannot forget it.
Component appInterface(BoardLogicShared board) => Document(
  title: AppConstantConfig.name,
  lang: 'es',
  // No <base>: it would send the links to #anchors to the root.
  base: null,
  meta: {'description': BoardTextShared.description},
  head: [
    // The browser script, with the base in front: Jaspr would write it from the
    // root of the domain.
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

**The frame is declared once**, in the `ShellRoute`: the bar at the top, the content and the footer. A page cannot forget it, and a second frame would be a second layout, not a rearrangement.

**The browser's script goes with the base in front.** If the site is published under a path (`/kitsune_task_board/` on GitHub Pages), Jaspr would write it from the root of the domain. That is why the startup file does not pass `clientId` to Jaspr, and the application declares it itself. The closing comes back to this.

## 2.7 What there is at the end

```text
build/jaspr/
├── index.html                       The home page
└── projects/
    ├── app-movil/index.html
    ├── lanzamiento/index.html
    └── sitio-web/index.html
```

![The home page, wide](images/home_wide.png)

Try breaking a file: change the `status` of a task to `hecho` and build again. The page of that project says which file to check, and the others stay the same. In stage 3, what responds in the browser.
