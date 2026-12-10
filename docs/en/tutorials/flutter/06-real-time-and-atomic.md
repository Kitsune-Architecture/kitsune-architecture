---
title: "Stage 5 · Real time and atomic delete"
version: "1.0"
spec: "2.1"
source_hash: fd827b3c75c115fe9726a8b8c47b75e616c44785a968e2bbe934ff0f78545602
---
# Stage 5 · Real time and atomic delete

> **Base**: [real time](../../spec/05-data-flow.md#56-real-time) and [atomicity and transactions](../../spec/05-data-flow.md#59-atomicity-and-transactions).

**Goal**: that the list of tasks updates itself when something changes, and that deleting a project also deletes its tasks, all or nothing.

## Listening to changes: a continuous operation

Until now, asking for the tasks was a single question: *give me the tasks of this project*. Now we want something continuous: *tell me every time they change*. Kitsune calls it a **continuous operation**, and in Dart it is a `Stream`. **Each notice is again a `ResponseRule`**: a success with the list, or a failure. **The error boundary stays the same**: if something breaks, the stream reports a failure, what was caught is logged and nothing escapes.

<!-- include kitsune_task_flow:lib/core/uses/services/tasks/tasks_service_use.dart#watch -->
```dart
/// Operación continua (§5.6): cada emisión es un `ResponseRule<T>`, y un
/// error también llega como una emisión, nunca como una excepción.
@override
Stream<ResponseRule<List<TasksDataRule>>> watchByProject(
  int projectId,
) async* {
  try {
    await for (final rows in _database.watchTasksByProject(projectId)) {
      yield SuccessResponseRule(data: rows.map(_toDataRule).toList());
    }
  } on Object catch (error, stack) {
    _log.error('tasks', error, stack);
    yield const FailureResponseRule(
      failure: InfrastructureFailuresResponseRule(),
    );
  }
}
```

## Turning off the listening in time

Listening costs: if a screen closes, its listening has to be turned off, or it would keep consuming forever. **The logic takes care of it**: it cancels the subscription in `ref.onDispose`. And since it listens, **there is no need to reload the list by hand** after creating, checking or deleting a task: the notice arrives on its own.

<!-- include kitsune_task_flow:lib/interface/pages/project_detail/logic/tasks/tasks_logic_project_detail.dart#logic -->
```dart
/// Las tareas de un proyecto, en tiempo real (§5.6).
///
/// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
/// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
/// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
/// ante cada cambio.
@riverpod
class TasksLogicProjectDetail extends _$TasksLogicProjectDetail {
  TasksConsumerRule get _consumer => ref.read(tasksInjectionProvider);

  @override
  StateTasksProjectDetail build(int projectId) {
    final subscription = _consumer.watchByProject(projectId).listen((result) {
      state = result.resolve<StateTasksProjectDetail>(
        onSuccess: (data, _) => data.isEmpty
            ? const EmptyTasksProjectDetail()
            : LoadedTasksProjectDetail(tasks: data),
        onFailure: (failure) => FailureTasksProjectDetail(failure: failure),
      );
    });
    ref.onDispose(subscription.cancel);
    return const LoadingTasksProjectDetail();
  }

  /// Crea una tarea. Devuelve el fallo, o `null` si salió bien.
  Future<FailuresResponseRule?> create(String title) async =>
      _failureOf(await _consumer.create(projectId, title));

  /// Marca o desmarca una tarea. Devuelve el fallo, o `null`.
  Future<FailuresResponseRule?> toggle(TasksDataRule task) async =>
      _failureOf(await _consumer.setDone(task.id, done: !task.done));

  /// Elimina una tarea. Devuelve el fallo, o `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _failureOf(await _consumer.delete(id));

  FailuresResponseRule? _failureOf<T>(ResponseRule<T> result) =>
      result.resolve<FailuresResponseRule?>(
        onSuccess: (_, _) => null,
        onFailure: (failure) => failure,
      );
}
```

## All or nothing: an atomic case between domains

Deleting a project has to delete its tasks, and **both things have to happen together**: if the project were deleted and not its tasks, there would be tasks of nobody. It is **an atomic case between domains**, and the Base says who solves it: **the service that owns the operation**, the projects one, **invoking a transaction of `infra/` from its method**. The logic never opens a transaction.

**The rule —deleting a project drags its tasks along— belongs to the business; the all-or-nothing guarantee is given by the database**:

<!-- include kitsune_task_flow:lib/core/infra/database/app/app_database_infra.dart#cascade -->
```dart
/// Elimina un proyecto y sus tareas de forma atómica (transacción).
/// Devuelve el número de proyectos eliminados (0 o 1).
Future<int> deleteProjectCascade(int id) => transaction(() async {
  await (delete(tasks)..where((t) => t.projectId.equals(id))).go();
  return (delete(projects)..where((t) => t.id.equals(id))).go();
});
```

The service uses it like any other operation, inside its error boundary:

<!-- include kitsune_task_flow:lib/core/uses/services/projects/projects_service_use.dart#delete -->
```dart
/// Elimina el proyecto **y sus tareas** en una sola transacción.
///
/// Es el caso atómico entre dominios (§5.9): si se borrara el proyecto y no
/// sus tareas, quedarían tareas de nadie. Lo resuelve este service, que posee
/// la operación, con la transacción de `infra/`, y está declarado en la lista
/// de pares de las pruebas de arquitectura.
@override
Future<ResponseRule<Unit>> delete(int id) => _boundary(() async {
  final affected = await _database.deleteProjectCascade(id);
  if (affected == 0) {
    return const FailureResponseRule(
      failure: NotFoundFailuresResponseRule.keyed(
        KeyProjectsDataRule.notFound,
      ),
    );
  }
  return const SuccessResponseRule(data: unit);
});
```

**An atomic case is declared.** That the projects service writes in the tasks would be a forbidden dependency if nobody said so; that is why it is in the list of pairs of the architecture tests, with its reason, and the test fails if another one appears undeclared ([stage 7](08-the-tests.md)):

<!-- include kitsune_task_flow:test/architecture/pairs_architecture.dart#atomic -->
```dart
/// **Los casos atómicos entre dominios** (§5.9): el archivo del service que
/// posee la operación y los dominios en que escribe dentro de su transacción.
const Map<String, Set<String>> atomicArchitecture = {
  // Eliminar un proyecto elimina sus tareas en la misma transacción: si se
  // borrara el proyecto y no sus tareas, quedarían tareas de nadie.
  'lib/core/uses/services/projects/projects_service_use.dart': {'tasks'},
};
```
