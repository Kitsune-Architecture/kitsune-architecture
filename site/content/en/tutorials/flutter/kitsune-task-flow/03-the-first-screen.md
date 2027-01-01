---
source_hash: c2d454d9d6969a798e69394fe7a5f0ef7d5b980dbc1a0c694a9ca25182e4a5b8
title: "Stage 2 · The first screen"
version: "1.0"
spec: "3.0"
---
# Stage 2 · The first screen

> **Base**: [`interface/`](../../../spec/04-structure.md#44-interface). **Screens**: [the pieces and their levels](../../../implementations/screens/kitsune-screens.md#4-the-pieces-and-their-levels) and [the names](../../../implementations/screens/kitsune-screens.md#77-names-the-owner-goes-in-the-name).

**Goal**: connecting the brain to a screen that really works. At the end, the app shows the list of projects, lets you create and delete, and says with a clear sentence why something could not be done. `interface/` begins, the only layer that depends on Flutter.

```text
interface/
├── app/                       The root widget and the router
├── layouts/home/pages/projects/
│   ├── logic/projects/        ProjectsLogicHome: the state of the screen
│   ├── views/project_list/    ProjectListViewProjectsHome: the list
│   └── projects_page_home.dart
└── shared/
    ├── injections/            The only place that decides which service is used
    ├── helpers/failures/      The sentences of failures
    └── extensions/failure/    Telling about a failure
```

The projects screen already lives inside a layout, `home`, which arrives in [stage 6](07-the-layout.md). For now, it is enough to know it is a **page**.

## 2.1 Connecting the pieces: the injection

> **Screens**: [`shared/` and the injections](../../../implementations/screens/kitsune-screens.md#9-shared-and-the-injections).

`interface/` never creates a service. **There is a single place that decides which implementation is used: the injection**, in `shared/injections/`. The rest of the interface asks for the consumer there, without knowing how it is made inside. That way the implementation can be changed, or a double used in the tests ([stage 7](08-the-tests.md)), without touching any screen.

<!-- include kitsune_task_flow:lib/interface/shared/injections/projects/projects_injection_shared.dart -->
```dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';

/// Injection of the domain of projects (composition root).
///
/// The only place of `interface/` where the concrete implementation of the
/// service is decided: it creates the `ProjectsConsumerRule` with its
/// `ProjectsServiceUse` (R14). The day the local service is swapped for an
/// online one, this file changes and no screen notices.
final projectsInjectionProvider = Provider<ProjectsConsumerRule>((ref) {
  return ProjectsConsumerRule(service: ProjectsServiceUse());
});

/// Opening a project, first removing the backups that are left over.
final openingProjectsInjectionProvider = Provider<OpeningProjectsConsumerRule>((
  ref,
) {
  return OpeningProjectsConsumerRule(
    projects: ProjectsServiceUse(),
    backups: BackupsServiceUse(),
  );
});

/// Deleting a project, with its backup.
final removalProjectsInjectionProvider = Provider<RemovalProjectsConsumerRule>((
  ref,
) {
  return RemovalProjectsConsumerRule(
    projects: ProjectsServiceUse(),
    backups: BackupsServiceUse(),
  );
});
```

**There is one injection per consumer, not per domain.** The first is the usual one, that of a single service. The other two join two services, the projects one and the backups one, and arrive in [stage 5](06-real-time-and-atomic.md#54-several-services-what-happens-when-a-step-fails): for whoever asks for them, they are consumers like any other.

## 2.2 The state of the screen: the logic

A screen needs to know **what situation it is in**: loading, without projects, with projects or with a failure. That part is **the logic**. It does not decide business rules (that belongs to `core/`): it asks for the operations through the injection, reads the response with `.resolve()` and keeps the state.

**The states are a sealed class** with the owner in the name: `StateProjectsHome`, and under it `LoadingProjectsHome`, `EmptyProjectsHome`, `LoadedProjectsHome` and `FailureProjectsHome`. **The failure state carries the failure, not a sentence**: the sentence is written by whoever paints.

<!-- include kitsune_task_flow:lib/interface/layouts/home/pages/projects/logic/projects/projects_logic_home.dart#logic -->
```dart
/// Coordination and state of the list of projects.
///
/// It consumes the `ProjectsConsumerRule` through its injection and translates
/// the universal response into states with `.resolve()`. It decides no
/// business: that lives in `core/`.
@riverpod
class ProjectsLogicHome extends _$ProjectsLogicHome {
  ProjectsConsumerRule get _consumer => ref.read(projectsInjectionProvider);

  @override
  StateProjectsHome build() {
    unawaited(fetchAll());
    return const LoadingProjectsHome();
  }

  /// Loads every project.
  Future<void> fetchAll() async {
    final result = await _consumer.fetchAll();
    if (!ref.mounted) {
      return;
    }
    state = result.resolve<StateProjectsHome>(
      onSuccess: (data, _) => data.isEmpty
          ? const EmptyProjectsHome()
          : LoadedProjectsHome(projects: data),
      onFailure: (failure) => FailureProjectsHome(failure: failure),
    );
  }

  /// Creates a project. Returns the failure, or `null` if it went well.
  Future<FailuresResponseRule?> create(String name) async =>
      _refreshing(await _consumer.create(name));

  /// Deletes a project and its tasks, with its backup made. Returns the
  /// failure, or `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _refreshing(await ref.read(removalProjectsInjectionProvider).delete(id));

  /// If it went well, loads the list again.
  Future<FailuresResponseRule?> _refreshing<T>(ResponseRule<T> result) =>
      result.resolve<Future<FailuresResponseRule?>>(
        onSuccess: (_, _) async {
          await fetchAll();
          return null;
        },
        onFailure: (failure) async => failure,
      );
}
```

**The logic lives in its screen**, in `projects/logic/projects/`, because only that screen uses it. If several used it, it would go to `shared/`.

## 2.3 The page and its view

The **page** is a single route, made of **views**. Here, the page puts the bar, the create button and one view: the list.

![The list of projects, narrow](images/projects_narrow.png)

**The view reads the logic** and paints each state. What is not a piece (the column, the padding) stays in its `build`; what is one has the name of a level: **a sub-view** for each region the person recognizes (the failure, the list) and **a part** for what repeats (the row). **The part does not read the logic**: it receives what it shows and reports what is tapped.

<!-- include kitsune_task_flow:lib/interface/layouts/home/pages/projects/views/project_list/project_list_view_projects_home.dart#view -->
```dart
/// The list of projects. **It reads the logic** and paints its state; its rows
/// receive what they show.
class ProjectListViewProjectsHome extends ConsumerWidget {
  /// Constructor.
  const ProjectListViewProjectsHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    projectsLogicHomeProvider,
  )) {
    LoadingProjectsHome() => const Center(child: CircularProgressIndicator()),
    EmptyProjectsHome() => const MessageComponentShared(
      icon: Icons.folder_open_outlined,
      message: 'No hay proyectos aún',
    ),
    FailureProjectsHome(:final failure) => _failureSubViewProjectList(
      ref,
      failure,
    ),
    LoadedProjectsHome(:final projects) => _listSubViewProjectList(
      ref,
      projects,
    ),
  };
}

/// The failure of the loading, with its sentence and the option to retry.
Widget _failureSubViewProjectList(
  WidgetRef ref,
  FailuresResponseRule failure,
) => MessageComponentShared(
  icon: Icons.error_outline,
  message: FailuresHelperShared.sentence(failure),
  action: ButtonComponentShared(
    label: 'Reintentar',
    onPressed: () => ref.read(projectsLogicHomeProvider.notifier).fetchAll(),
    settings: const SettingsButtonShared(waits: true),
  ),
);

/// The list: one row per project.
Widget _listSubViewProjectList(
  WidgetRef ref,
  List<ProjectsDataRule> projects,
) => ListView.builder(
  itemCount: projects.length,
  itemBuilder: (context, index) {
    final project = projects[index];
    return _RowPartViewList(
      name: project.name,
      created: project.createdAt.label,
      onOpen: () => context.pushNamed(
        ProjectDetailPage.name,
        pathParameters: {'projectId': '${project.id}'},
      ),
      onDelete: () async {
        final failure = await ref
            .read(projectsLogicHomeProvider.notifier)
            .delete(project.id);
        if (context.mounted) {
          context.showFailure(failure);
        }
      },
    );
  },
);

/// A row of the list: it repeats, so it is a part. It does not read the logic:
/// it receives what it shows and reports what is pressed.
class _RowPartViewList extends StatelessWidget {
  const _RowPartViewList({
    required this.name,
    required this.created,
    required this.onOpen,
    required this.onDelete,
  });

  final String name;
  final String created;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.folder_outlined),
    title: Text(name),
    subtitle: Text('Creado: $created'),
    onTap: onOpen,
    trailing: IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: 'Eliminar',
      onPressed: onDelete,
    ),
  );
}
```

> **Screens**: [each view, its own unit of code](../../../implementations/screens/kitsune-screens.md#72-each-view-its-own-unit-of-code) and [class, method or function](../../../implementations/screens/kitsune-screens.md#75-class-method-or-function-what-the-piece-needs-decides). The sub-views of this view are **functions** because they need nothing from their view; the row is **a private class** of its library, so nobody outside can use it.

When there are no projects, the view paints a **component**: `MessageComponentShared`, which reads nothing and is reused on several screens. The "Retry" button is another one, `ButtonComponentShared`: it shows the progress while it loads again, and it is animated when pressed. It is spread over several files, and is built in [stage 6](07-the-layout.md#64-a-component-spread-over-several-files).

![No projects: a component](images/projects_empty.png)

## 2.4 Creating, and saying why it could not be done

The page asks for the name with a shared **dialog** and passes the result to the logic. **The logic returns the failure, or `null` if it went well**, and the page tells about it:

<!-- include kitsune_task_flow:lib/interface/layouts/home/pages/projects/projects_page_home.dart#create -->
```dart
/// Asks for the name and creates the project. **What failed is told by the
/// helper of the failures**, from the type and the key `core/` gives.
Future<void> _create(BuildContext context, WidgetRef ref) async {
  final name = await TextDialogShared.open(
    context,
    title: 'Nuevo proyecto',
    label: 'Nombre',
    confirm: 'Crear',
  );
  if (name == null) {
    return;
  }
  final failure = await ref
      .read(projectsLogicHomeProvider.notifier)
      .create(name);
  if (context.mounted) {
    context.showFailure(failure);
  }
}
```

![The dialog from shared/ that asks for the name](images/new_project.png)

## 2.5 The sentence of a failure: the helper

> **Screens**: [failures: the key and the sentence](../../../implementations/screens/kitsune-screens.md#10-failures-the-key-and-the-sentence).

**The sentence is written by the interface, in one place**: `FailuresHelperShared`. It resolves **first by the refined type**, which carries its data; **then by the key**, with an exhaustive `switch` per domain, and **finally by the general sentence of each type**, which is the one of a failure without a key. If a domain adds a code and nobody writes its sentence, **it does not compile**.

<!-- include kitsune_task_flow:lib/interface/shared/helpers/failures/failures_helper_shared.dart#helper -->
```dart
/// **The sentence of a failure**, written by the interface (§5.3).
///
/// `core/` says **why** it failed: with the type of the failure (a refined one
/// carries its data in its fields) or with **the code of its domain**. Here it
/// is resolved **first by the refined type, then by the code and last by the
/// general sentence of each of the five types**, which is what a failure
/// without a key says. The `switch`es are exhaustive: a new code without its
/// sentence does not compile.
///
/// **`message` is never read**: it is technical, for the log.
abstract final class FailuresHelperShared {
  /// What the person is told about [failure].
  static String sentence(FailuresResponseRule failure) {
    if (_withData(failure) case final said?) {
      return said;
    }
    if (failure.key case final key?) {
      if (ofKey(key) case final said?) {
        return said;
      }
    }
    return general(failure);
  }

  /// The sentence of [key], or `null` if no domain declares it.
  static String? ofKey(KeyFailuresResponseRule key) => switch (key) {
    KeyProjectsDataRule() => _projects(key),
    KeyTasksDataRule() => _tasks(key),
    _ => null,
  };

  /// The general sentence of each type: what a failure without a key says.
  static String general(FailuresResponseRule failure) => switch (failure) {
    NotFoundFailuresResponseRule() => 'Lo que se busca ya no está.',
    ValidationFailuresResponseRule() => 'Hay un dato que no es válido.',
    ConflictFailuresResponseRule() => 'Ahora mismo no se puede hacer.',
    UnauthorizedFailuresResponseRule() => 'No hay permiso para hacerlo.',
    InfrastructureFailuresResponseRule() =>
      'No se pudieron leer o guardar los datos.',
  };

  /// The sentences of the refined types, which carry data.
  static String? _withData(FailuresResponseRule failure) => switch (failure) {
    TooLongValidationFailuresResponseRule(:final key, :final limit) =>
      switch (key) {
        KeyProjectsDataRule.nameTooLong =>
          'Un nombre no pasa de $limit caracteres.',
        KeyTasksDataRule.titleTooLong =>
          'Un título no pasa de $limit caracteres.',
        _ => 'Es demasiado largo: no pasa de $limit caracteres.',
      },
    _ => null,
  };

  static String _projects(KeyProjectsDataRule key) => switch (key) {
    KeyProjectsDataRule.notFound => 'El proyecto ya no existe.',
    KeyProjectsDataRule.nameEmpty => 'Un proyecto necesita un nombre.',
    KeyProjectsDataRule.nameTooLong => 'El nombre es demasiado largo.',
    KeyProjectsDataRule.nameTaken => 'Ya hay un proyecto con ese nombre.',
    KeyProjectsDataRule.wrongBackup => 'La copia es de otro proyecto.',
  };

  static String _tasks(KeyTasksDataRule key) => switch (key) {
    KeyTasksDataRule.notFound => 'La tarea ya no existe.',
    KeyTasksDataRule.titleEmpty => 'Una tarea necesita un título.',
    KeyTasksDataRule.titleTooLong => 'El título es demasiado largo.',
  };
}
```

And an extension of `shared/` shows it in a `SnackBar`, so that no screen repeats it:

<!-- include kitsune_task_flow:lib/interface/shared/extensions/failure/failure_extension_shared.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/helpers/helpers_shared.dart';

/// Reports a failure with a `SnackBar`, with the sentence of the helper of the
/// failures.
extension FailureExtensionShared on BuildContext {
  /// Shows the sentence of [failure], if there is a failure and the screen is
  /// still mounted.
  void showFailure(FailuresResponseRule? failure) {
    if (failure == null || !mounted) {
      return;
    }
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(content: Text(FailuresHelperShared.sentence(failure))),
    );
  }
}
```

So a repeated name, born in `core/` as `ConflictFailuresResponseRule.keyed(KeyProjectsDataRule.nameTaken)`, reaches the person as a sentence they understand:

![The failure with a key, said by the interface](images/name_taken.png)
