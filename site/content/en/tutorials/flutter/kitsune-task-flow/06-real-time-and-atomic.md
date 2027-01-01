---
source_hash: b2a86da66ac7bfcdfb3d80cae9fe14230b79f5f63d252b9d0bd495cda1d9714f
title: "Stage 5 · Real time and atomic delete"
version: "1.0"
spec: "3.0"
---
# Stage 5 · Real time and atomic delete

> **Base**: [real time](../../../spec/05-data-flow.md#56-real-time) and [atomicity and transactions](../../../spec/05-data-flow.md#59-atomicity-and-transactions).

**Goal**: that the list of tasks updates on its own when something changes, that deleting a project also deletes its tasks, all or nothing, and that a backup is left when needed, knowing what to do if it fails.

## 5.1 Listening to changes: a continuous operation

Until now, asking for the tasks was a single question: *give me the tasks of this project*. Now we want something continuous: *tell me every time they change*. Kitsune calls it a **continuous operation**, and in Dart it is a `Stream`. **Each notice is again a `ResponseRule`**: a success with the list, or a failure. **The error boundary stays the same**: if something breaks, the stream reports a failure, what was caught is logged and nothing escapes.

<!-- include kitsune_task_flow:lib/core/uses/services/tasks/tasks_service_use.dart#watch -->
```dart
/// Continuous operation (§5.6): each emission is a `ResponseRule<T>`, and an
/// error also arrives as an emission, never as an exception: it is logged,
/// the failure is emitted and the stream ends.
///
/// **It transforms the stream of `infra/`, and it is not an `async*`**:
/// cancelling an `async*` that is waiting inside an `await for` does not
/// finish until its next `yield`, and the query of the database would stay
/// open until the next change (R36). This way, cancelling reaches `infra/` at
/// once.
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

## 5.2 Turning off the listening in time

Listening costs: if a screen closes, its listening has to be turned off, or it would keep consuming forever. **The logic takes care of it**: it cancels the subscription in `ref.onDispose`. And since it listens, **there is no need to reload the list by hand** after creating, checking or deleting a task: the notice arrives on its own.

<!-- include kitsune_task_flow:lib/interface/pages/project_detail/logic/tasks/tasks_logic_project_detail.dart#logic -->
```dart
/// The tasks of a project, in real time (§5.6).
///
/// It subscribes to a **continuous operation** (`watchByProject`): each
/// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
/// logic is disposed. The mutations do not reload by hand: the continuous
/// operation emits again on every change.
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

  /// Creates a task. Returns the failure, or `null` if it went well.
  Future<FailuresResponseRule?> create(String title) async =>
      _failureOf(await _consumer.create(projectId, title));

  /// Marks or unmarks a task. Returns the failure, or `null`.
  Future<FailuresResponseRule?> toggle(TasksDataRule task) async =>
      _failureOf(await _consumer.setDone(task.id, done: !task.done));

  /// Finishes all the pending ones. Returns the whole response: they may have
  /// been finished without the backup being made, and the data says so.
  Future<ResponseRule<FinishedTasksDataRule>> finish() =>
      ref.read(finishingTasksInjectionProvider).finish(projectId);

  /// Deletes a task. Returns the failure, or `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _failureOf(await _consumer.delete(id));

  FailuresResponseRule? _failureOf<T>(ResponseRule<T> result) =>
      result.resolve<FailuresResponseRule?>(
        onSuccess: (_, _) => null,
        onFailure: (failure) => failure,
      );
}
```

## 5.3 All or nothing: an atomic case between domains

Deleting a project has to delete its tasks, and **both things have to happen together**: if the project were deleted and not its tasks, there would be tasks of nobody. It is **an atomic case between domains**, and the Base says who solves it: **the service that owns the operation**, the projects one, **invoking a transaction of `infra/` from its method**. The logic never opens a transaction.

**The rule (deleting a project takes its tasks with it) belongs to the business; the all-or-nothing guarantee is given by the database**:

<!-- include kitsune_task_flow:lib/core/infra/database/app/app_database_infra.dart#cascade -->
```dart
/// Deletes a project and its tasks atomically (a transaction). Returns the
/// number of projects deleted (0 or 1).
Future<int> deleteProjectCascade(int id) => _drift.transaction(() async {
  await (_drift.delete(
    _drift.tasks,
  )..where((t) => t.projectId.equals(id))).go();
  return (_drift.delete(_drift.projects)..where((t) => t.id.equals(id))).go();
});
```

**`_drift` is the database of the package, and it is private**: it inherits all its operations, so it does not leave `infra/` ([§5.2.4](../../../spec/05-data-flow.md#524-infra-coreinfra)). The service only sees the ones written in `AppDatabaseInfra`.

The service uses it like any other operation, inside its error boundary. Before that it checks the backup it receives, which is what the next section tells:

<!-- include kitsune_task_flow:lib/core/uses/services/projects/projects_service_use.dart#delete -->
```dart
/// Deletes the project **and its tasks** in a single transaction.
///
/// It is the atomic case between domains (§5.9): if the project were deleted
/// and not its tasks, there would be tasks of nobody. This service, which
/// owns the operation, solves it with the transaction of `infra/`, and it is
/// declared in the `atomic` list of `kitsune.json`.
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

**An atomic case is declared.** The projects service writing in the tasks would be a forbidden dependency if nobody said so; that is why it is in the `atomic` list of `kitsune.json`, with its reason, and the tests fail if another one appears without being declared ([stage 7](08-the-tests.md)):

```json
"atomic": {
  "lib/core/uses/services/projects/projects_service_use.dart": {
    "domains": ["tasks"],
    "why": "Deleting a project deletes its tasks in the same transaction: if the project were deleted and not its tasks, there would be tasks of nobody"
  }
}
```
## 5.4 Several services: what happens when a step fails

> **Base**: [when a step of a coordinator fails](../../../spec/05-data-flow.md#582-when-a-step-of-a-coordinator-fails), [the coordinating consumer](../../../spec/07-rules.md#r49) and [the receipt](../../../spec/07-rules.md#r48).

The app stores backups of the projects, and they are **another domain**, `backups`, with its service, its policy and its files. Three operations need that service besides their own, and **a service never calls another**: they are joined by **a coordinating consumer**, one floor up.

**Why do they not go in the transaction above?** Because of the question that decides whether something is atomic: *if it fails halfway, does what was already done have to be undone?* With the tasks of a deleted project, yes. With a backup, no: if the delete fails afterwards, the backup is not in the way.

When the answer is no, another question remains: **can the main operation be done without this step?** There are three cases, and the app has one of each.

### 5.4.1 It cannot be done: it stops

**A project is not deleted without its backup.** If the backup fails, `andThen` does not call the next one, and that failure comes out as it is:

<!-- include kitsune_task_flow:lib/core/rules/consumers/projects/container/removal_projects_consumer_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **The failure stops it.** Deleting a project requires its backup: without
/// it, it is not deleted. If what fails is the deletion, the backup **stays
/// made**.
class RemovalProjectsConsumerRule {
  /// Constructor.
  const RemovalProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Backs up the project and deletes it. **It first checks that it is there**:
  /// what a step has already done stays done, so what can fail without leaving
  /// anything behind goes first.
  Future<ResponseRule<Unit>> delete(int id) async =>
      (await _projects.fetchById(id)).andThen(
        (_) async => (await _backups.guard(
          id,
        )).andThen((backup) => _projects.delete(id, backup)),
      );
}
```

**Nobody can skip it.** The service's `delete` asks for a `GuardedBackupsDataRule`, **a receipt**: only the backups domain builds it, when the backup is made. Whoever tries to delete without it does not compile.

The project is looked up first because **what a step already did stays done**: if it does not exist, it is better to know before backing anything up.

### 5.4.2 It can be done, and there is no need to say so: it goes on

**When a project is opened, the backups that are no longer needed are removed.** If they cannot be removed, the project opens all the same. Knowing it is of no use to the person, and the error was already logged, at the boundary of its service:

<!-- include kitsune_task_flow:lib/core/rules/consumers/projects/container/opening_projects_consumer_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **The failure does not stop it, and is not told.** Removing the backups that
/// are left over goes before opening, and its failing does not prevent opening:
/// its service already logged it.
class OpeningProjectsConsumerRule {
  /// Constructor.
  const OpeningProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Opens the project.
  Future<ResponseRule<ProjectsDataRule>> open(int id) async {
    await _backups.prune();
    return _projects.fetchById(id);
  }
}
```

### 5.4.3 It can be done, and it has to be said: it goes on, and the data says so

**Finishing all the tasks stores a backup afterwards.** If the backup fails, the tasks are finished and are not undone because of it, but the person counts on it. **The response is a success**, with a piece of data that says what was not done:

<!-- include kitsune_task_flow:lib/core/rules/consumers/tasks/container/finishing_tasks_consumer_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Finishes every task of a project, and keeps a backup afterwards.
///
/// **If the backup fails, it does not stop, and it is told** (§5.8.2): the
/// tasks are already finished and are not undone because of it, but the person
/// counts on the backup.
class FinishingTasksConsumerRule {
  /// Constructor: the services of the two domains, through an injection.
  const FinishingTasksConsumerRule({
    required TasksServiceRule tasks,
    required BackupsServiceRule backups,
  }) : _tasks = tasks,
       _backups = backups;

  final TasksServiceRule _tasks;
  final BackupsServiceRule _backups;

  /// Finishes the pending tasks, and says whether the backup was made.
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

If it answered with a failure, the person would think their tasks are still pending. The page reads `hasBackup` and writes the sentence ([stage 3](04-navigation.md#33-the-detail-page)).

**The coordinator creates no response**: it receives it from a service and carries it with `andThen` and `map`. That way it cannot invent a success or a failure, and the decisions stay in the services and their policies.

**They are declared too**, in the `coordinators` and `proofs` lists of `kitsune.json`: each coordinator, with the other domains it uses, and each receipt, with the domain that builds it.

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
