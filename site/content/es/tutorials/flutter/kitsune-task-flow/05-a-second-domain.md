---
title: "Etapa 4 · Un segundo dominio: las tareas"
version: "1.0"
spec: "3.0"
---
# Etapa 4 · Un segundo dominio: las tareas

> **Base**: [el dominio](../../../spec/03-containers.md#323-tres-palabras-para-el-papel-de-un-contenedor) y [la tabla entre dominios](../../../spec/05-data-flow.md#581-la-tabla-entre-dominios).

**Objetivo**: las tareas. Cada tarea pertenece a un proyecto, y **los dos dominios no se mezclan**: cada uno puede cambiar por su lado sin arrastrar al otro.

`tasks` repite en cada parte de `core/` lo que `projects` ya tiene: su data rule y sus códigos en `rules/data/tasks/`, su policy, su contrato de service, su consumer, su service use, su origin y su adapter. **Un dominio nuevo no inventa estructura**: ocupa los mismos sitios.

## 4.1 Relacionar por id, no por copia

Una tarea guarda `projectId`, **solo el id del proyecto**, no el proyecto entero. Es la regla de aislamiento entre dominios ([R38](../../../spec/07-rules.md#r38)): se refieren entre sí por id, como quien anota el número de teléfono de alguien en su agenda en vez de meter a la persona dentro.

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

Si una tarea necesitara algo más del proyecto que su id, no lo copiaría: lo leería el service de las tareas con un **modelo de lectura** propio, a través de `infra/` ([§5.10](../../../spec/05-data-flow.md#510-tipos-compartidos-entre-dominios), R44). Esta app no lo necesita.

## 4.2 Las reglas del título

Una tarea necesita un título, y el título tiene un largo máximo: es **otra policy**, `TasksPolicyRule`, con la misma forma que la de proyectos. **Cada dominio tiene sus reglas en su policy**; la de tareas no conoce la de proyectos.

## 4.3 Una lógica que vive en su pantalla

Las tareas solo se ven en el detalle de su proyecto, así que **su lógica vive en esa página**: `TasksLogicProjectDetail`, en `project_detail/logic/tasks/`. Lleva el dueño en el nombre porque es de esa pantalla. **Si otra pantalla la necesitara, pasaría a `shared/`** y se llamaría `TasksLogicShared`: el sitio y el nombre dicen su alcance.

La lógica es **una por proyecto**: recibe el `projectId` y Riverpod guarda una instancia por cada id, de modo que las tareas de un proyecto no se mezclan con las de otro. Su código, con la escucha en tiempo real, está en la [etapa 5](06-real-time-and-atomic.md).

## 4.4 La vista de las tareas

La lista de tareas es una vista del detalle. **Su sub-vista de la lista es un método**, porque usa el `projectId` de su vista; la fila es una parte, que recibe lo que enseña:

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

> **Pantallas**: [quién lee la lógica](../../../implementations/screens/kitsune-screens.md#76-quién-lee-la-lógica). La vista y la sub-vista leen la lógica; la parte, nunca.
