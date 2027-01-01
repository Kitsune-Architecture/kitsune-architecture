---
title: "Etapa 5 · Tiempo real y borrado atómico"
version: "1.0"
spec: "3.0"
---
# Etapa 5 · Tiempo real y borrado atómico

> **Base**: [tiempo real](../../../spec/05-data-flow.md#56-tiempo-real) y [atomicidad y transacciones](../../../spec/05-data-flow.md#59-atomicidad-y-transacciones).

**Objetivo**: que la lista de tareas se actualice sola cuando algo cambia, que borrar un proyecto borre también sus tareas, todo o nada, y que quede una copia de seguridad cuando hace falta, sabiendo qué hacer si falla.

## 5.1 Escuchar los cambios: una operación continua

Hasta ahora, pedir las tareas era una pregunta única: *dame las tareas de este proyecto*. Ahora queremos algo continuo: *avísame cada vez que cambien*. Kitsune lo llama **operación continua**, y en Dart es un `Stream`. **Cada aviso es otra vez un `ResponseRule`**: un éxito con la lista, o un fallo. **La frontera de error sigue igual**: si algo se rompe, el flujo avisa con un fallo, lo capturado se registra y nada se escapa.

<!-- include kitsune_task_flow:lib/core/uses/services/tasks/tasks_service_use.dart#watch -->
```dart
/// Operación continua (§5.6): cada emisión es un `ResponseRule<T>`, y un
/// error también llega como una emisión, nunca como una excepción: se
/// registra, se emite el fallo y el stream termina.
///
/// **Transforma el stream de `infra/`, y no es un `async*`**: cancelar un
/// `async*` que espera dentro de un `await for` no termina hasta su siguiente
/// `yield`, y la consulta de la base seguiría abierta hasta el próximo
/// cambio (R36). Así, cancelar llega a `infra/` en el acto.
@override
Stream<ResponseRule<List<TasksDataRule>>> watchByProject(int projectId) =>
    _database
        .watchTasksByProject(projectId)
        .map<ResponseRule<List<TasksDataRule>>>(
          (rows) => SuccessResponseRule(data: rows.map(_toDataRule).toList()),
        )
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stack, sink) {
              _log.error('tasks', error, stack);
              sink
                ..add(
                  const FailureResponseRule(
                    failure: InfrastructureFailuresResponseRule(),
                  ),
                )
                ..close();
            },
          ),
        );
```

## 5.2 Apagar la escucha a tiempo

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

  /// Termina todas las pendientes. Devuelve la respuesta entera: se pueden
  /// haber terminado sin que quede la copia, y el dato lo dice.
  Future<ResponseRule<FinishedTasksDataRule>> finish() =>
      ref.read(finishingTasksInjectionProvider).finish(projectId);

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

## 5.3 Todo o nada: un caso atómico entre dominios

Borrar un proyecto tiene que borrar sus tareas, y **las dos cosas tienen que pasar juntas**: si se borrara el proyecto y no sus tareas, quedarían tareas de nadie. Es **un caso atómico entre dominios**, y la Base dice quién lo resuelve: **el service que posee la operación**, el de proyectos, **invocando una transacción de `infra/` desde su método**. La lógica nunca abre una transacción.

**La regla (borrar un proyecto arrastra sus tareas) es del negocio; la garantía de todo o nada la pone la base de datos**:

<!-- include kitsune_task_flow:lib/core/infra/database/app/app_database_infra.dart#cascade -->
```dart
/// Elimina un proyecto y sus tareas de forma atómica (transacción).
/// Devuelve el número de proyectos eliminados (0 o 1).
Future<int> deleteProjectCascade(int id) => _drift.transaction(() async {
  await (_drift.delete(
    _drift.tasks,
  )..where((t) => t.projectId.equals(id))).go();
  return (_drift.delete(_drift.projects)..where((t) => t.id.equals(id))).go();
});
```

**`_drift` es la base del paquete, y es privada**: hereda todas sus operaciones, así que no sale de `infra/` ([§5.2.4](../../../spec/05-data-flow.md#524-infra-coreinfra)). El service solo ve las que están escritas en `AppDatabaseInfra`.

El service la usa como cualquier otra operación, dentro de su frontera de error. Antes comprueba la copia que le llega, que es lo que cuenta la sección siguiente:

<!-- include kitsune_task_flow:lib/core/uses/services/projects/projects_service_use.dart#delete -->
```dart
/// Elimina el proyecto **y sus tareas** en una sola transacción.
///
/// Es el caso atómico entre dominios (§5.9): si se borrara el proyecto y no
/// sus tareas, quedarían tareas de nadie. Lo resuelve este service, que posee
/// la operación, con la transacción de `infra/`, y está declarado en la lista
/// `atomic` de `kitsune.json`.
@override
Future<ResponseRule<Unit>> delete(int id, GuardedBackupsDataRule backup) =>
    _boundary(() async {
      if (!ProjectsPolicyRule.isBackupOf(id, copied: backup.projectId)) {
        return const FailureResponseRule(
          failure: ConflictFailuresResponseRule.keyed(
            KeyProjectsDataRule.wrongBackup,
          ),
        );
      }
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

**Un caso atómico se declara.** Que el service de proyectos escriba en las tareas sería una dependencia prohibida si nadie lo dijera; por eso está en la lista `atomic` de `kitsune.json`, con su porqué, y las pruebas fallan si aparece otro sin declarar ([etapa 7](08-the-tests.md)):

```json
"atomic": {
  "lib/core/uses/services/projects/projects_service_use.dart": {
    "domains": ["tasks"],
    "why": "Deleting a project deletes its tasks in the same transaction: if the project were deleted and not its tasks, there would be tasks of nobody"
  }
}
```
## 5.4 Varios services: qué pasa cuando falla un paso

> **Base**: [cuando falla un paso de un coordinador](../../../spec/05-data-flow.md#582-cuando-falla-un-paso-de-un-coordinador), [el consumer coordinador](../../../spec/07-rules.md#r49) y [el comprobante](../../../spec/07-rules.md#r48).

La app guarda copias de seguridad de los proyectos, y son **otro dominio**, `backups`, con su service, su policy y sus archivos. Tres operaciones necesitan ese service además del suyo, y **un service nunca llama a otro**: los junta **un consumer coordinador**, un piso más arriba.

**¿Por qué no van en la transacción de arriba?** Por la pregunta que decide si algo es atómico: *si falla a medias, ¿tiene que deshacerse lo ya hecho?* Con las tareas de un proyecto borrado, sí. Con una copia, no: si el borrado falla después, la copia no estorba.

Cuando la respuesta es no, queda otra pregunta: **¿puede hacerse la operación principal sin este paso?** Hay tres casos, y la app tiene uno de cada.

### 5.4.1 No puede hacerse: se detiene

**Un proyecto no se borra sin su copia.** Si la copia falla, `andThen` no llama al siguiente, y sale ese fallo, tal cual:

<!-- include kitsune_task_flow:lib/core/rules/consumers/projects/container/removal_projects_consumer_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **El fallo detiene.** Borrar un proyecto exige su copia: sin ella no se
/// borra. Si lo que falla es el borrado, la copia **se queda hecha**.
class RemovalProjectsConsumerRule {
  /// Constructor.
  const RemovalProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Copia el proyecto y lo borra. **Antes comprueba que está**: lo que un paso
  /// ya hizo se queda, así que lo que puede fallar sin dejar nada va primero.
  Future<ResponseRule<Unit>> delete(int id) async =>
      (await _projects.fetchById(id)).andThen(
        (_) async => (await _backups.guard(
          id,
        )).andThen((backup) => _projects.delete(id, backup)),
      );
}
```

**Nadie puede saltárselo.** El `delete` del service pide un `GuardedBackupsDataRule`, **un comprobante**: solo lo construye el dominio de las copias, cuando la copia está hecha. Quien intente borrar sin él no compila.

Primero se busca el proyecto porque **lo que un paso ya hizo se queda hecho**: si no existe, es mejor saberlo antes de copiar nada.

### 5.4.2 Puede hacerse, y no hace falta decirlo: sigue

**Al abrir un proyecto se quitan las copias que sobran.** Si no se pueden quitar, el proyecto se abre igual. A la persona no le sirve saberlo, y el error ya quedó en el registro, en la frontera de su service:

<!-- include kitsune_task_flow:lib/core/rules/consumers/projects/container/opening_projects_consumer_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **El fallo no detiene, y no se dice.** Quitar las copias que sobran va antes
/// de abrir, y que falle no impide abrir: su service ya lo registró.
class OpeningProjectsConsumerRule {
  /// Constructor.
  const OpeningProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Abre el proyecto.
  Future<ResponseRule<ProjectsDataRule>> open(int id) async {
    await _backups.prune();
    return _projects.fetchById(id);
  }
}
```

### 5.4.3 Puede hacerse, y hay que decirlo: sigue, y el dato lo dice

**Terminar todas las tareas guarda después una copia.** Si la copia falla, las tareas están terminadas y no se deshacen por eso, pero la persona cuenta con ella. **La respuesta es un éxito**, con un dato que dice qué no se hizo:

<!-- include kitsune_task_flow:lib/core/rules/consumers/tasks/container/finishing_tasks_consumer_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Termina todas las tareas de un proyecto, y guarda después una copia.
///
/// **Si la copia falla, no detiene, y se dice** (§5.8.2): las tareas ya están
/// terminadas y no se deshacen por ella, pero la persona cuenta con la copia.
class FinishingTasksConsumerRule {
  /// Constructor: los services de los dos dominios, vía injection.
  const FinishingTasksConsumerRule({
    required TasksServiceRule tasks,
    required BackupsServiceRule backups,
  }) : _tasks = tasks,
       _backups = backups;

  final TasksServiceRule _tasks;
  final BackupsServiceRule _backups;

  /// Termina las tareas pendientes, y dice si quedó la copia.
  Future<ResponseRule<FinishedTasksDataRule>> finish(int projectId) async {
    final finished = await _tasks.finishAll(projectId);
    return finished.andThen((_) async {
      final backup = await _backups.guard(projectId);
      return finished.map(
        (count) => FinishedTasksDataRule.fromParts(
          count: count,
          hasBackup: backup.resolve(
            onSuccess: (_, _) => true,
            onFailure: (_) => false,
          ),
        ),
      );
    });
  }
}
```

Si contestara un fallo, la persona pensaría que sus tareas siguen pendientes. La página lee `hasBackup` y escribe la frase ([etapa 3](04-navigation.md#33-la-página-del-detalle)).

**El coordinador no crea ninguna respuesta**: la recibe de un service y la lleva con `andThen` y `map`. Así no puede inventar un éxito ni un fallo, y las decisiones siguen en los services y sus policies.

**También se declaran**, en las listas `coordinators` y `proofs` de `kitsune.json`: cada coordinador, con los otros dominios que usa, y cada comprobante, con el dominio que lo construye.

```json
"coordinators": {
  "RemovalProjectsConsumerRule": {
    "domains": ["backups"],
    "why": "A project is not deleted without its backup"
  }
},
"proofs": {
  "GuardedBackupsDataRule": {
    "domain": "backups",
    "why": "Only backups can say that the backup of a project is made"
  }
}
```
