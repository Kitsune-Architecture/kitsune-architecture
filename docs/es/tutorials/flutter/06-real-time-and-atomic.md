---
title: "Etapa 5 · Tiempo real y borrado atómico"
version: "1.0"
spec: "2.1"
---
# Etapa 5 · Tiempo real y borrado atómico

> **Base**: [tiempo real](../../spec/05-data-flow.md#56-tiempo-real) y [atomicidad y transacciones](../../spec/05-data-flow.md#59-atomicidad-y-transacciones).

**Objetivo**: que la lista de tareas se actualice sola cuando algo cambia, y que borrar un proyecto borre también sus tareas, todo o nada.

## Escuchar los cambios: una operación continua

Hasta ahora, pedir las tareas era una pregunta única: *dame las tareas de este proyecto*. Ahora queremos algo continuo: *avísame cada vez que cambien*. Kitsune lo llama **operación continua**, y en Dart es un `Stream`. **Cada aviso es otra vez un `ResponseRule`**: un éxito con la lista, o un fallo. **La frontera de error sigue igual**: si algo se rompe, el flujo avisa con un fallo, lo capturado se registra y nada se escapa.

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

## Apagar la escucha a tiempo

Escuchar cuesta: si una pantalla se cierra, su escucha tiene que apagarse, o seguiría consumiendo para siempre. **La lógica se encarga**: cancela la suscripción en `ref.onDispose`. Y como escucha, **no hace falta recargar la lista a mano** después de crear, marcar o borrar una tarea: el aviso llega solo.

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

## Todo o nada: un caso atómico entre dominios

Borrar un proyecto tiene que borrar sus tareas, y **las dos cosas tienen que pasar juntas**: si se borrara el proyecto y no sus tareas, quedarían tareas de nadie. Es **un caso atómico entre dominios**, y la Base dice quién lo resuelve: **el service que posee la operación**, el de proyectos, **invocando una transacción de `infra/` desde su método**. La lógica nunca abre una transacción.

**La regla —borrar un proyecto arrastra sus tareas— es del negocio; la garantía de todo o nada la pone la base de datos**:

<!-- include kitsune_task_flow:lib/core/infra/database/app/app_database_infra.dart#cascade -->
```dart
/// Elimina un proyecto y sus tareas de forma atómica (transacción).
/// Devuelve el número de proyectos eliminados (0 o 1).
Future<int> deleteProjectCascade(int id) => transaction(() async {
  await (delete(tasks)..where((t) => t.projectId.equals(id))).go();
  return (delete(projects)..where((t) => t.id.equals(id))).go();
});
```

El service la usa como cualquier otra operación, dentro de su frontera de error:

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

**Un caso atómico se declara.** Que el service de proyectos escriba en las tareas sería una dependencia prohibida si nadie lo dijera; por eso está en la lista de pares de las pruebas de arquitectura, con su porqué, y la prueba falla si aparece otro sin declarar ([etapa 7](08-the-tests.md)):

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
