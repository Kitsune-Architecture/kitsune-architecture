---
source_hash: efc7574f8a16b921a6bf3f31ef02b945f6efdc92ea4e2fc1466cbbd11ba9795e
title: "Stage 1 · The brain: core/"
version: "1.0"
spec: "3.0"
---
# Stage 1 · The brain: `core/`

> **Base**: [`core/`](../../../spec/04-structure.md#43-core), [the data flow](../../../spec/05-data-flow.md#52-flow-elements) and [the error boundary](../../../spec/05-data-flow.md#53-error-boundary). **Screens**: [the two environments](08-jaspr-and-dart.md#71-the-two-environments).

**Goal**: the brain of the board, without a single page. At the end, `core/` knows how to read the projects and their tasks from their files, validate them, work out the progress of each project and say what is wrong and in which file.

**`core/` does not know this is Jaspr.** The data rules, the policies, the contracts and the universal response are the same as in any technology: if you come from the [Flutter tutorial](../../flutter/kitsune-task-flow/02-the-core.md), you will recognise them. This stage stops at what changes: **the source is files**, and **the `infra/` that reads them belongs to a single environment**.

```text
core/
├── rules/
│   ├── data/          projects · tasks · search
│   ├── policies/      projects · tasks · search
│   ├── responses/     The universal response and the failures
│   ├── services/      projects · tasks · search · build
│   └── consumers/     projects · tasks · search · build
├── uses/
│   ├── services/      projects · tasks (generation) · search (browser) · build (generation)
│   ├── origins/       The data as it is in the file
│   └── adapters/      From the origin to the data rule
└── infra/
    ├── files/         The YAML files and the built site (generation)
    ├── http/          What the site serves (browser)
    └── console/       The record of the failures (both)
```

This stage follows the `tasks` domain from end to end. The others are alike: `projects` reads the name and the description, `search` shows in stage 4 and `build` writes what is not a page.

## 1.1 The data rule

A task is its number, its project, its title and its status. **It names its project by its id**, it never carries it inside: that way one domain does not depend on another.

<!-- include kitsune_task_board:lib/core/rules/data/tasks/container/tasks_data_rule.dart#data -->
```dart
/// Una tarea, limpia (Data Rule).
///
/// **Nombra a su proyecto por su id** ([projectId]), nunca lo lleva dentro:
/// es la regla de aislamiento entre dominios (§5.10).
final class TasksDataRule {
  TasksDataRule._({
    required this.id,
    required this.projectId,
    required this.title,
    required this.status,
  });

  /// Construye una tarea a partir de sus partes ya convertidas.
  factory TasksDataRule.fromParts({
    required int id,
    required String projectId,
    required String title,
    required StatusTasksDataRule status,
  }) => TasksDataRule._(
    id: id,
    projectId: projectId,
    title: title,
    status: status,
  );

  /// Su número dentro de su proyecto, desde 1.
  final int id;

  /// El id del proyecto al que pertenece.
  final String projectId;

  /// Qué hay que hacer.
  final String title;

  /// En qué punto está.
  final StatusTasksDataRule status;
}
```

The status is an `enum`, and **why an operation of the domain can fail** is another one, a key for each reason. The key is not a sentence: the sentence is decided by the interface, in stage 2.

<!-- include kitsune_task_board:lib/core/rules/data/tasks/container/key_tasks_data_rule.dart -->
```dart
import 'package:kitsune_task_board/core/rules/responses/responses_rules.dart';

/// **Por qué falló una operación del dominio de tareas** (§5.3). No es una
/// frase: la frase la decide la interfaz.
enum KeyTasksDataRule implements KeyFailuresResponseRule {
  /// Una tarea no tiene título.
  titleEmpty,

  /// El título de una tarea supera el largo máximo.
  titleTooLong,

  /// Una tarea tiene un estado que no es `todo`, `doing` ni `done`.
  statusUnknown,
}
```

## 1.2 The policy: the rule, with what the file says

**A file is written by a person, and it can be wrong**: a task without a title, or with a status that does not exist. Deciding what is right is a pure business rule, and it lives in a policy.

<!-- include kitsune_task_board:lib/core/rules/policies/tasks/tasks_policy_rule.dart#policy -->
```dart
/// Las reglas de negocio puras del dominio de tareas (R41). Solo las llama
/// el service use (R42).
abstract final class TasksPolicyRule {
  /// El largo máximo del título de una tarea.
  static const titleMaxLength = 120;

  /// **Por qué una tarea con este [title] y este [status] no se puede
  /// publicar**, o `null` si se puede. El estado llega como texto: decidir
  /// qué textos son un estado es una regla del dominio, no de la fuente.
  static KeyTasksDataRule? problem({
    required String title,
    required String status,
  }) {
    if (title.trim().isEmpty) return KeyTasksDataRule.titleEmpty;
    if (title.length > titleMaxLength) return KeyTasksDataRule.titleTooLong;
    if (!StatusTasksDataRule.values.asNameMap().containsKey(status)) {
      return KeyTasksDataRule.statusUnknown;
    }
    return null;
  }

  /// **Cuánto lleva hecho** un proyecto con estas [tasks].
  static ProgressTasksDataRule progress(List<TasksDataRule> tasks) {
    int count(StatusTasksDataRule status) =>
        tasks.where((t) => t.status == status).length;
    return ProgressTasksDataRule.fromParts(
      todo: count(StatusTasksDataRule.todo),
      doing: count(StatusTasksDataRule.doing),
      done: count(StatusTasksDataRule.done),
    );
  }
}
```

**The status arrives as text, and the policy validates it before converting it.** Which texts are a status is not decided by the file, but by the domain: if the policy got the `enum` already converted, the conversion would have decided for it.

## 1.3 Reading the source: infra, origin and adapter

The way from the file to the data rule has three steps, each with a single job:

```text
infra (reads the text) → origin (keeps it as it came) → policy (is it right?) → adapter (converts it)
```

**`infra/` reads the disk and hands over text.** It does not know what a task is: it only knows where the files are. It belongs to generation, because it reads `dart:io`, so it imports it with `@Import.onServer`, as in stage 0. **To use a type of `dart:io` as a type**, Jaspr gives its `FileOrStubbed` version: in the browser, `File` is a stand-in and cannot be used as a type.

<!-- include kitsune_task_board:lib/core/infra/files/board/board_files_infra.dart -->
```dart
import 'package:jaspr/jaspr.dart' show Import;

// De la generación: lo que solo existe al generar se importa con @Import, y
// así el barril que la reúne compila también en el navegador (Kitsune para
// Jaspr, *Los dos entornos*).
@Import.onServer('dart:io', show: [#File, #Directory])
import 'board_files_infra.imports.dart';

import 'package:kitsune_task_board/configs/configs.dart';
import 'package:path/path.dart' as p;

// #region infra
/// Los archivos del tablero: un YAML por proyecto, en `data/projects/`.
///
/// Es de la generación: lee el disco con `dart:io`. No conoce a ningún otro
/// elemento de `core/` (R16) y solo entrega valores simples: textos.
final class BoardFilesInfra {
  BoardFilesInfra._();

  /// Instancia única.
  static final BoardFilesInfra instance = BoardFilesInfra._();

  /// La raíz del paquete: la que da configs/. Una prueba la cambia por una
  /// carpeta suya (§8.3).
  String root = BoardEnvironmentConfig.root;

  String get _folder => p.join(root, AppConstantConfig.projectsFolder);

  /// El texto de cada proyecto, por su id (el nombre de su archivo sin
  /// `.yaml`), en el orden de su id. Lanza si la carpeta no se puede leer.
  Map<String, String> projects() {
    final files =
        Directory(_folder)
            .listSync()
            .whereType<FileOrStubbed>()
            .where((f) => f.path.endsWith('.yaml'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    return {
      for (final f in files)
        p.basenameWithoutExtension(f.path): f.readAsStringSync(),
    };
  }

  /// El texto del proyecto [id], o `null` si no tiene archivo.
  String? project(String id) {
    final file = File(p.join(_folder, '$id.yaml'));
    return file.existsSync() ? file.readAsStringSync() : null;
  }
}
// #endregion infra
```

**The origin keeps what was read as it was read**: each task with its title and its status as text, empty if they are missing. It neither validates nor converts. If the text is not YAML, it throws, and the service use catches it.

<!-- include kitsune_task_board:lib/core/uses/origins/tasks/tasks_origin_use.dart -->
```dart
import 'package:yaml/yaml.dart';

/// Las tareas de un proyecto **tal como están en su archivo YAML** (R23):
/// cada una con su título y su estado como texto, vacíos si faltan.
final class TasksOriginUse {
  const TasksOriginUse({required this.projectId, required this.entries});

  /// Las tareas del proyecto [projectId], leídas de [text]. Lanza si [text]
  /// no es YAML.
  factory TasksOriginUse.fromYaml(String projectId, String text) {
    final yaml = loadYaml(text);
    final tasks = yaml is YamlMap ? yaml['tasks'] : null;
    return TasksOriginUse(
      projectId: projectId,
      entries: [
        if (tasks is YamlList)
          for (final t in tasks)
            (
              title: _text(t is YamlMap ? t['title'] : null),
              status: _text(t is YamlMap ? t['status'] : null),
            ),
      ],
    );
  }

  final String projectId;

  /// Cada tarea como vino, en el orden del archivo.
  final List<({String title, String status})> entries;

  static String _text(Object? value) =>
      value == null || value is YamlNode ? '' : '$value';
}
```

**The adapter converts**, and it does so without doubts, because it gets an origin the policy already found right.

<!-- include kitsune_task_board:lib/core/uses/adapters/tasks/tasks_adapter_use.dart -->
```dart
import 'package:kitsune_task_board/core/rules/rules_core.dart';
import 'package:kitsune_task_board/core/uses/origins/origins_uses.dart';

/// De las tareas tal como se leyeron a sus data rules (R24).
///
/// Recibe un origin que la policy ya dio por bueno: cada estado es el
/// nombre de uno de [StatusTasksDataRule].
class TasksAdapterUse {
  const TasksAdapterUse._();

  static List<TasksDataRule> toDataRules(TasksOriginUse origin) => [
    for (final (i, e) in origin.entries.indexed)
      TasksDataRule.fromParts(
        id: i + 1,
        projectId: origin.projectId,
        title: e.title.trim(),
        status: StatusTasksDataRule.values.byName(e.status),
      ),
  ];
}
```

## 1.4 The failure that says where

A badly written task is a **validation**, one of the five types of failure of the Base. But on a board with many files, "there is a task without a title" is not enough: it has to say **in which one**. The Base solves it by **refining** the type, not by adding a sixth one:

<!-- include kitsune_task_board:lib/core/rules/responses/failures/container/project_validation_failures_response_rule.dart#refined -->
```dart
/// Una validación que dice **en qué proyecto** falló.
///
/// **Es una validación, no un sexto tipo** (§4.3): quien resuelve por los
/// cinco tipos la ve como una validación, y quien necesita más la distingue
/// por su tipo. **Lleva el dato, no la frase**: el [projectId], para que la
/// interfaz diga qué archivo revisar, y una clave que dice qué está mal.
final class ProjectValidationFailuresResponseRule
    extends ValidationFailuresResponseRule {
  const ProjectValidationFailuresResponseRule({
    required this.projectId,
    required KeyFailuresResponseRule super.key,
  });

  /// El id del proyecto: el nombre de su archivo.
  final String projectId;
}
```

Whoever resolves by the five types sees it as a validation, and whoever needs more (the sentence that says which file to review) tells it apart by its type. **It carries the data, not the sentence.**

## 1.5 The service use: the error boundary

The service use puts the steps together, and it is **the error boundary**: what throws inside is recorded and comes out as an infrastructure failure. Nothing escapes `core/` as an exception.

<!-- include kitsune_task_board:lib/core/uses/services/tasks/tasks_service_use.dart -->
```dart
import 'package:kitsune_task_board/core/infra/infra_core.dart';
import 'package:kitsune_task_board/core/rules/rules_core.dart';
import 'package:kitsune_task_board/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_board/core/uses/origins/origins_uses.dart';

/// Lee las tareas de un proyecto de su archivo, y calcula su avance con la
/// policy (R42). Es de la generación, y es la frontera de error (§5.3).
class TasksServiceUse implements TasksServiceRule {
  final BoardFilesInfra _files = BoardFilesInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<List<TasksDataRule>>> byProject(String projectId) async {
    try {
      final text = _files.project(projectId);
      if (text == null) {
        return const FailureResponseRule(
          failure: NotFoundFailuresResponseRule(),
        );
      }
      final origin = TasksOriginUse.fromYaml(projectId, text);
      for (final e in origin.entries) {
        final problem = TasksPolicyRule.problem(
          title: e.title,
          status: e.status,
        );
        if (problem != null) {
          return FailureResponseRule(
            failure: ProjectValidationFailuresResponseRule(
              projectId: projectId,
              key: problem,
            ),
          );
        }
      }
      return SuccessResponseRule(data: TasksAdapterUse.toDataRules(origin));
    } on Object catch (error, stack) {
      _log.error('tasks', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }

  @override
  ResponseRule<ProgressTasksDataRule> progress(List<TasksDataRule> tasks) {
    try {
      return SuccessResponseRule(data: TasksPolicyRule.progress(tasks));
    } on Object catch (error, stack) {
      _log.error('tasks', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
```

Three ways out, each with its type:

- **No file**: not found.
- **A badly written task**: a validation that says the project and the key.
- **A file that cannot be read** or is not YAML: infrastructure, and the record says why.

**It belongs to generation**, because its `infra/` does, and it says so. There is nothing in it that stops it in the browser: what stops it is that **no injection of the browser instantiates it**.

## 1.6 The consumer: the door of the interface

The interface knows no services, origins or `infra/`: only **consumers**. A consumer passes each request to its service rule, deciding nothing.

<!-- include kitsune_task_board:lib/core/rules/consumers/tasks/tasks_consumer_rule.dart#consumer -->
```dart
/// Cómo llega `interface/` a las tareas (R13). Solo pasa cada pedido a su
/// service rule: no decide nada.
class TasksConsumerRule {
  const TasksConsumerRule({required TasksServiceRule service})
    // ignore: prefer_initializing_formals
    : _service = service;

  final TasksServiceRule _service;

  Future<ResponseRule<List<TasksDataRule>>> byProject(String projectId) =>
      _service.byProject(projectId);

  ResponseRule<ProgressTasksDataRule> progress(List<TasksDataRule> tasks) =>
      _service.progress(tasks);
}
```

## 1.7 What there is at the end

A `core/` that reads the board, validates it and says what is wrong and where, **without a line of Jaspr outside `infra/`**. In stage 2, the interface uses it to generate the pages.
