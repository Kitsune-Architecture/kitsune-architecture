---
source_hash: 6aea006009ace746ce7d54add8e395f26df0c06f814e7c9e5c730d003069b850
title: "Stage 4 · A second domain: the tasks"
version: "1.0"
spec: "3.0"
---
# Stage 4 · A second domain: the tasks

> **Base**: [the domain](../../../spec/03-containers.md#323-three-words-for-the-role-of-a-container) and [the table between domains](../../../spec/05-data-flow.md#581-the-table-between-domains).

**Goal**: the tasks. Each task belongs to a project, and **the two domains do not mix**: each one can change on its own without dragging the other along.

`tasks` repeats in each part of `core/` what `projects` already has: its data rule and its codes in `rules/data/tasks/`, its policy, its service contract, its consumer, its service use, its origin and its adapter. **A new domain does not invent structure**: it takes the same places.

## 4.1 Relating by id, not by copy

A task keeps `projectId`, **only the id of the project**, not the whole project. It is the isolation rule between domains ([R38](../../../spec/07-rules.md#r38)): they refer to each other by id, like someone who writes down a person's phone number in their address book instead of putting the person inside it.

<!-- include kitsune_task_flow:lib/core/rules/data/tasks/container/tasks_data_rule.dart -->
```dart
/// Modelo de dominio limpio de una tarea (Data Rule).
///
/// Referencia a su proyecto por identificador (`projectId`): nunca embebe el
/// `ProjectsDataRule`. Es la regla de aislamiento entre dominios (§5.10).
class TasksDataRule {
  /// Identificador de la tarea.
  final int id;

  /// Identificador del proyecto al que pertenece (referencia por id).
  final int projectId;

  /// Título de la tarea.
  final String title;

  /// Si está completada.
  final bool done;

  /// Fecha de creación.
  final DateTime createdAt;

  const TasksDataRule._({
    required this.id,
    required this.projectId,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  /// Construye un `TasksDataRule` a partir de sus partes.
  factory TasksDataRule.fromParts({
    required int id,
    required int projectId,
    required String title,
    required bool done,
    required DateTime createdAt,
  }) => TasksDataRule._(
    id: id,
    projectId: projectId,
    title: title,
    done: done,
    createdAt: createdAt,
  );

  /// Copia con cambios.
  TasksDataRule copyWith({bool? done}) => TasksDataRule._(
    id: id,
    projectId: projectId,
    title: title,
    done: done ?? this.done,
    createdAt: createdAt,
  );
}
```

If a task needed something more from the project than its id, it would not copy it: the tasks service would read it with a **read model** of its own, through `infra/` ([§5.10](../../../spec/05-data-flow.md#510-types-shared-between-domains), R44). This app does not need it.

## 4.2 The rules of the title

A task needs a title, and the title has a maximum length: it is **another policy**, `TasksPolicyRule`, with the same shape as the projects one. **Each domain has its rules in its policy**; the tasks one does not know the projects one.

## 4.3 A logic that lives in its screen

Tasks are only seen in the detail of their project, so **their logic lives in that page**: `TasksLogicProjectDetail`, in `project_detail/logic/tasks/`. It carries the owner in the name because it belongs to that screen. **If another screen needed it, it would move to `shared/`** and be called `TasksLogicShared`: the place and the name say its reach.

The logic is **one per project**: it receives the `projectId` and Riverpod keeps an instance for each id, so the tasks of one project do not mix with those of another. Its code, with the real-time listening, is in [stage 5](06-real-time-and-atomic.md).

## 4.4 The view of the tasks

The list of tasks is a view of the detail. **Its list sub-view is a method**, because it uses its view's `projectId`; the row is a part, which receives what it shows:

<!-- include kitsune_task_flow:lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart#view -->
```dart
/// Las tareas del proyecto. **Lee la lógica de las tareas** y pinta su estado.
class TaskListViewProjectDetail extends ConsumerWidget {
  /// Constructor.
  const TaskListViewProjectDetail({required this.projectId, super.key});

  /// Id del proyecto.
  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Text('Tareas', style: Theme.of(context).textTheme.titleMedium),
      ),
      Expanded(
        child: switch (ref.watch(tasksLogicProjectDetailProvider(projectId))) {
          LoadingTasksProjectDetail() => const Center(
            child: CircularProgressIndicator(),
          ),
          EmptyTasksProjectDetail() => const MessageComponentShared(
            icon: Icons.check_circle_outline,
            message: 'No hay tareas aún',
          ),
          FailureTasksProjectDetail(:final failure) => MessageComponentShared(
            icon: Icons.error_outline,
            message: FailuresHelperShared.sentence(failure),
          ),
          LoadedTasksProjectDetail(:final tasks) => _listSubViewTaskList(
            ref,
            tasks,
          ),
        },
      ),
    ],
  );

  /// La lista: una fila por tarea. Es un método porque usa el [projectId] de
  /// su vista.
  Widget _listSubViewTaskList(WidgetRef ref, List<TasksDataRule> tasks) {
    final logic = ref.read(tasksLogicProjectDetailProvider(projectId).notifier);
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];

        Future<void> notify(Future<FailuresResponseRule?> action) async {
          final failure = await action;
          if (context.mounted) {
            context.showFailure(failure);
          }
        }

        return _RowPartViewList(
          title: task.title,
          done: task.done,
          onToggle: () => notify(logic.toggle(task)),
          onDelete: () => notify(logic.delete(task.id)),
        );
      },
    );
  }
}

/// Una tarea de la lista: se repite, así que es una parte. Recibe lo que
/// enseña y avisa de lo que se pulsa.
class _RowPartViewList extends StatelessWidget {
  const _RowPartViewList({
    required this.title,
    required this.done,
    required this.onToggle,
    required this.onDelete,
  });

  final String title;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: done,
    controlAffinity: ListTileControlAffinity.leading,
    onChanged: (_) => onToggle(),
    title: Text(
      title,
      style: done
          ? const TextStyle(decoration: TextDecoration.lineThrough)
          : null,
    ),
    secondary: IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: 'Eliminar',
      onPressed: onDelete,
    ),
  );
}
```

> **Screens**: [who reads the logic](../../../implementations/screens/kitsune-screens.md#76-who-reads-the-logic). The view and the sub-view read the logic; the part, never.
