---
source_hash: 0f41b0f8bae5f5ddf664f9d890a86cf01f7dc7e0441c4cfed6ef6967fe349da2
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
/// A task, clean (Data Rule).
///
/// **It names its project by its id** ([projectId]), it never carries it
/// inside: it is the rule of isolation between domains (§5.10).
final class TasksDataRule {
  TasksDataRule._({
    required this.id,
    required this.projectId,
    required this.title,
    required this.status,
  });

  /// Builds a task from its parts, already converted.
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

  /// Its number inside its project, from 1.
  final int id;

  /// The id of the project it belongs to.
  final String projectId;

  /// What has to be done.
  final String title;

  /// At what point it is.
  final StatusTasksDataRule status;
}
```

The status is an `enum`, and **why an operation of the domain can fail** is another one, a key for each reason. The key is not a sentence: the sentence is decided by the interface, in stage 2.

<!-- include kitsune_task_board:lib/core/rules/data/tasks/container/key_tasks_data_rule.dart -->
```dart
import 'package:kitsune_task_board/core/rules/responses/responses_rules.dart';

/// **Why an operation of the domain of tasks failed** (§5.3). It is not a
/// sentence: the sentence is decided by the interface.
enum KeyTasksDataRule implements KeyFailuresResponseRule {
  /// A task has no title.
  titleEmpty,

  /// The title of a task exceeds the maximum length.
  titleTooLong,

  /// A task has a status that is not `todo`, `doing` or `done`.
  statusUnknown,
}
```

## 1.2 The policy: the rule, with what the file says

**A file is written by a person, and it can be wrong**: a task without a title, or with a status that does not exist. Deciding what is right is a pure business rule, and it lives in a policy.

<!-- include kitsune_task_board:lib/core/rules/policies/tasks/tasks_policy_rule.dart#policy -->
```dart
/// The pure business rules of the domain of tasks (R41). Only the service use
/// calls them (R42).
abstract final class TasksPolicyRule {
  /// The maximum length of the title of a task.
  static const titleMaxLength = 120;

  /// **Why a task with this [title] and this [status] cannot be published**, or
  /// `null` if it can. The status arrives as text: deciding which texts are a
  /// status is a rule of the domain, not of the source.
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

  /// **How much is done** of a project with these [tasks].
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

// Of the generation: what only exists while generating is imported with
// @Import, and so the barrel that gathers it also compiles in the browser
// (Jaspr and Dart, *The two environments*).
@Import.onServer('dart:io', show: [#File, #Directory])
import 'board_files_infra.imports.dart';

import 'package:kitsune_task_board/configs/configs.dart';
import 'package:path/path.dart' as p;

// #region infra
/// The files of the board: one YAML per project, in `data/projects/`.
///
/// It belongs to the generation: it reads the disk with `dart:io`. It knows no
/// other element of `core/` (R16) and only hands over simple values: texts.
final class BoardFilesInfra {
  BoardFilesInfra._();

  /// Single instance.
  static final BoardFilesInfra instance = BoardFilesInfra._();

  /// The root of the package: the one configs/ gives. A test changes it for a
  /// folder of its own (§8.3).
  String root = BoardEnvironmentConfig.root;

  String get _folder => p.join(root, AppConstantConfig.projectsFolder);

  /// The text of each project, by its id (the name of its file without
  /// `.yaml`), in the order of its id. It throws if the folder cannot be read.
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

  /// The text of the project [id], or `null` if it has no file.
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

/// The tasks of a project **just as they are in its YAML file** (R23): each one
/// with its title and its status as text, empty if they are missing.
final class TasksOriginUse {
  const TasksOriginUse({required this.projectId, required this.entries});

  /// The tasks of the project [projectId], read from [text]. It throws if
  /// [text] is not YAML.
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

  /// Each task as it came, in the order of the file.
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

/// From the tasks as they were read to their data rules (R24).
///
/// It receives an origin the policy has already accepted: each status is the
/// name of one of [StatusTasksDataRule].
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
/// A validation that says **in which project** it failed.
///
/// **It is a validation, not a sixth type** (§4.3): whoever resolves by the
/// five types sees it as a validation, and whoever needs more tells it apart by
/// its type. **It carries the data, not the sentence**: the [projectId], so
/// that the interface says which file to check, and a key that says what is
/// wrong.
final class ProjectValidationFailuresResponseRule
    extends ValidationFailuresResponseRule {
  const ProjectValidationFailuresResponseRule({
    required this.projectId,
    required KeyFailuresResponseRule super.key,
  });

  /// The id of the project: the name of its file.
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

/// Reads the tasks of a project from its file, and works out its progress with
/// the policy (R42). It belongs to the generation, and it is the error boundary
/// (§5.3).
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
/// How `interface/` reaches the tasks (R13). It only passes each request to its
/// service rule: it decides nothing.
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
