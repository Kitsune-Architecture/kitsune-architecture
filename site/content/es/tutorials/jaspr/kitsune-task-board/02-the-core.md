---
title: "Etapa 1 · El cerebro: core/"
version: "1.0"
spec: "3.0"
---
# Etapa 1 · El cerebro: `core/`

> **Base**: [`core/`](../../../spec/04-structure.md#43-core), [el flujo de datos](../../../spec/05-data-flow.md#52-elementos-del-flujo) y [la frontera de error](../../../spec/05-data-flow.md#53-frontera-de-error). **Pantallas**: [los dos entornos](08-jaspr-and-dart.md#71-los-dos-entornos).

**Objetivo**: el cerebro del tablero, sin una sola página. Al terminar, `core/` sabe leer los proyectos y sus tareas de sus archivos, validarlos, calcular el avance de cada proyecto y decir qué está mal y en qué archivo.

**`core/` no sabe que esto es Jaspr.** Los data rules, las policies, los contratos y la respuesta universal son los mismos que en cualquier tecnología: si vienes del [tutorial de Flutter](../../flutter/kitsune-task-flow/02-the-core.md), los reconocerás. Esta etapa se para en lo que cambia: **la fuente son archivos**, y **la `infra/` que los lee es de un solo entorno**.

```text
core/
├── rules/
│   ├── data/          projects · tasks · search
│   ├── policies/      projects · tasks · search
│   ├── responses/     La respuesta universal y los fallos
│   ├── services/      projects · tasks · search · build
│   └── consumers/     projects · tasks · search · build
├── uses/
│   ├── services/      projects · tasks (generación) · search (navegador) · build (generación)
│   ├── origins/       Los datos tal como están en el archivo
│   └── adapters/      Del origin al data rule
└── infra/
    ├── files/         Los YAML y el sitio compilado (generación)
    ├── http/          Lo que sirve el sitio (navegador)
    └── console/       El registro de los fallos (los dos)
```

Esta etapa sigue el dominio `tasks` de punta a punta. Los demás son iguales: `projects` lee el nombre y la descripción, `search` se ve en la etapa 4 y `build` escribe lo que no es una página.

## 1.1 El data rule

Una tarea es su número, su proyecto, su título y su estado. **Nombra a su proyecto por su id**, nunca lo lleva dentro: así un dominio no depende de otro.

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

El estado es un `enum`, y **por qué puede fallar una operación del dominio** es otro, una clave por cada motivo. La clave no es una frase: la frase la decide la interfaz, en la etapa 2.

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

## 1.2 La policy: la regla, con lo que dice el archivo

**Un archivo lo escribe una persona, y puede estar mal**: una tarea sin título, o con un estado que no existe. Decidir qué está bien es una regla de negocio pura, y vive en una policy.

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

**El estado llega como texto, y la policy lo valida antes de convertirlo.** Qué textos son un estado no lo decide el archivo, sino el dominio: si la policy recibiera el `enum` ya convertido, la conversión habría decidido por ella.

## 1.3 Leer la fuente: infra, origin y adapter

El camino del archivo al data rule tiene tres pasos, cada uno con un solo trabajo:

```text
infra (lee el texto) → origin (lo guarda como vino) → policy (¿está bien?) → adapter (lo convierte)
```

**`infra/` lee el disco y entrega texto.** No sabe qué es una tarea: solo sabe dónde están los archivos. Es de la generación, porque lee `dart:io`, así que lo importa con `@Import.onServer`, como en la etapa 0. **Para usar un tipo de `dart:io` como tipo**, Jaspr da su versión `FileOrStubbed`: en el navegador, `File` es un sustituto y no se puede usar como tipo.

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

**El origin guarda lo que se leyó tal como se leyó**: cada tarea con su título y su estado como texto, vacíos si faltan. No valida ni convierte. Si el texto no es YAML, lanza, y el service use lo atrapa.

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

**El adapter convierte**, y lo hace sin dudas, porque recibe un origin que la policy ya dio por bueno.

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

## 1.4 El fallo que dice dónde

Una tarea mal escrita es una **validación**, uno de los cinco tipos de fallo de la Base. Pero en un tablero con muchos archivos, «hay una tarea sin título» no basta: hay que decir **en cuál**. La Base lo resuelve **refinando** el tipo, no añadiendo un sexto:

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

Quien resuelve por los cinco tipos lo ve como una validación, y quien necesita más (la frase que dice qué archivo revisar) lo distingue por su tipo. **Lleva el dato, no la frase.**

## 1.5 El service use: la frontera de error

El service use junta los pasos, y es **la frontera de error**: lo que lanza dentro se registra y sale como un fallo de infraestructura. Nada escapa de `core/` como una excepción.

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

Tres salidas, cada una con su tipo:

- **Sin archivo**: no encontrado.
- **Con una tarea mal escrita**: una validación que dice el proyecto y la clave.
- **Con un archivo que no se puede leer** o que no es YAML: infraestructura, y el registro dice por qué.

**Es de la generación**, porque su `infra/` lo es, y lo dice. No hay nada en él que lo impida en el navegador: lo que lo impide es que **ningún injection del navegador lo instancia**.

## 1.6 El consumer: la puerta de la interfaz

La interfaz no conoce services, origins ni `infra/`: solo **consumers**. Un consumer pasa cada pedido a su service rule, sin decidir nada.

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

## 1.7 Qué hay al terminar

Un `core/` que lee el tablero, lo valida y dice qué está mal y dónde, **sin una línea de Jaspr fuera de `infra/`**. En la etapa 2, la interfaz lo usa para generar las páginas.
