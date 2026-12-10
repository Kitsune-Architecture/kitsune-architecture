---
source_hash: a1d99d60fce34debc4bfba4970a51c92b073a8a2c0428dd65f9c3d56466ba3e7
title: "6. Naming Conventions"
---
# 6. Naming Conventions

Kitsune defines precise naming rules for each type of element in the system. These rules are not style suggestions, they are part of the architecture. An incorrect name breaks the predictability of the system and can produce conflicts in the barrel files.

The conventions separate two things:

- **What Kitsune sets, the same in every language**: which segments make up a name, the exact name of each folder, and **the order, from specific to general**.
- **The format, which the language sets**: lowercase or uppercase, and underscore, hyphen, or nothing between the segments. Each language has its own, and the [Kitsune implementation](index.md#to-bring-it-into-a-project) of each technology says which one is used. The examples in this chapter are in snake_case, Dart's format.

The same file, in three languages. These are the usual formats of each language, not Kitsune norms:

| Language | Folder | File | Class |
|---|---|---|---|
| Dart | `secret_questions/` | `reader_tasks_service_use.dart` | `ReaderTasksServiceUse` |
| TypeScript | `secret-questions/` | `reader-tasks-service-use.ts` | `ReaderTasksServiceUse` |
| Java | `secretquestions/` | `ReaderTasksServiceUse.java` | `ReaderTasksServiceUse` |

The form changes, never the segments or their order: always `reader → tasks → service → use`. **Within a project there is a single format** for folders and a single one for files.

The conventions are divided into four areas: folders, files, classes, and methods and functions. Barrel files are files and follow exactly the same rules as any other file in the system.

## 6.1 Folders

All folders in the system are containers. Their name uses the language's folder format, the same for all of them, and never has spaces.

- A single format for all folders, without exception: the language's.
- The name reflects the purpose of the container, not its technical implementation.
- The names are always nouns or compound nouns, never verbs.
- The generic container is always named container/ with no variations.

The fixed names (the layers, the sub-layers, the structures, and container/) are also written in that format: what is fixed is the name, not its form.

In Dart, for example:

| ✓ Correct | ✗  Incorrect |
|---|---|
| `tasks/` | `Tasks/  or  TASKS/` |
| `task_details/` | `taskDetails/  or  task-details/` |
| `secret_questions/` | `secretQuestions/  or  SecretQuestions/` |
| `container/` | `containers/  or  cont/  or  generic/` |

Layer, Sub-layer, and Structure containers are predefined by Kitsune; their names are fixed and are not modified. Only Domain and Name containers are freely defined by the project team, with functional names, never technical ones.

## 6.2 Files

All the system's code files and barrel files use the same naming convention: a name built by hierarchical position, ordered from specific to general, in the language's file format.

### The positional rule: from specific to general

The name of a file is built by reading the hierarchy from where the file is outward. The first segment of the name is the most immediate container, the most specific, and the following segments are the parent containers, in ascending order.

Each segment takes the exact name of its corresponding folder, respecting singular and plural as defined. The number of levels is not decided case by case: the name always includes the complete chain of domains up to the structure.

> [!NOTE]
>
> Construction pattern
>
> \[immediate_container]\_\[parent]\_\[grandparent].dart
>
> It is built from the file outward. Each segment is the exact name of the containing folder. The pattern is in Dart; the separator and the capitals are the language's.

### Examples of construction by position

The following tree shows how the name of each file is derived from its position in the hierarchy:

```text
core/
└── rules/                                    ← Sub-layer
    ├── services/                             ← Structure
    │   ├── tasks/                            ← Domain
    │   │   ├── tasks_service_rule.dart       ← tasks → service → rule
    │   │   └── tasks_services_rules.dart     ← barrel of the Domain
    │   └── services_rules.dart               ← barrel of the Structure
    └── rules_core.dart                       ← barrel of the Sub-layer
```

```text
core/
└── uses/                                              ← Sub-layer
    ├── services/                                      ← Structure
    │   ├── tasks/                                     ← Domain
    │   │   ├── reader/                                ← Name
    │   │   │   ├── reader_tasks_service_use.dart      ← reader → tasks → service → use
    │   │   │   └── reader_tasks_services_uses.dart    ← barrel of the Name
    │   │   ├── writer/                                ← Name
    │   │   │   ├── writer_tasks_service_use.dart      ← writer → tasks → service → use
    │   │   │   └── writer_tasks_services_uses.dart    ← barrel of the Name
    │   │   └── tasks_services_uses.dart               ← barrel of the Domain
    │   └── services_uses.dart                         ← barrel of the Structure
    └── uses_core.dart                                 ← barrel of the Sub-layer
```

Note that reader_tasks_service_use.dart and writer_tasks_service_use.dart are both uniquely identifiable by their name alone, without needing to know their full path.

### How many levels to include

The name of a file is a pure function of its position: it always includes all domain ancestors up to the structure, whether or not another container with the same name exists elsewhere in the project. Levels are not counted until uniqueness is achieved.

- You start from the immediate container (the parent of container/) and add all the Domain containers outward, until reaching the Structure.
- The Structure and Sub-layer segments close the name and determine the element type.
- The name does not depend on what other files exist: it is identical on the first day of the project and on the last.
- Adding a domain with the same name elsewhere does not force renaming any existing file.

A non-nested domain produces the shortest natural name: services/tasks/ gives tasks_service_rule. A nested domain always includes its chain: services/projects/tasks/ gives projects_tasks_service_rule, whether or not another tasks exists in the project. Since each file already carries its complete chain from day one, the appearance of a homonym in another branch does not cause renames.

> [!NOTE]
>
> **Deterministic naming rule**
>
> The name of a file is a pure function of its position in the hierarchy.
>
> It is built from specific to general with the complete chain of domains
>
> up to the structure, without depending on the global state of the project.
>
> Advantages: it is predictable from the first commit, it does not generate renames as it grows,
>
> it stays unique across the whole system, and a linter can validate it by looking
>
> only at the file path, without scanning the whole repository.

### When a Domain holds several elements

The chain of domains identifies the container where the file lives, not the file itself. As long as a Domain contains a single element, both coincide, and the file name is simply the chain of domains followed by the Structure and Sub-layer segments.

When a Domain holds several elements the chain is no longer enough, because all the files would share the same name. In that case each file prepends its own element name to the chain, always keeping the order from specific to general.

This mechanism is not an exception to the positional rule: it is the same one already applied to any file that coexists with others inside a Generic.

```text
core/rules/data/installation/
├── container/                                    ← Generic
│   ├── history_installation_data_rule.dart
│   ├── queue_item_installation_data_rule.dart
│   └── stats_installation_data_rule.dart
└── installation_data_rules.dart                  ← barrel of the Domain
```

The classes follow the same construction: HistoryInstallationDataRule, QueueItemInstallationDataRule, and StatsInstallationDataRule. The Domain barrel does not change, because it still names the container and not a concrete element.

### Barrel files

Barrel files follow exactly the same positional rule as any other file. A container's barrel is named the same as the files that live inside it because it describes the same position in the hierarchy.

| Container | Barrel file | Logic |
|---|---|---|
| `core/` | `core.dart` | `1 level, unique by definition` |
| `core/rules/` | `rules_core.dart` | `1 level, unique by definition` |
| `core/uses/` | `uses_core.dart` | `1 level, unique by definition` |
| `core/infra/` | `infra_core.dart` | `infra → core` |
| `core/rules/services/` | `services_rules.dart` | `services → rules` |
| `core/rules/consumers/` | `consumers_rules.dart` | `consumers → rules` |
| `core/rules/data/` | `data_rules.dart` | `data → rules` |
| `core/rules/policies/` | `policies_rules.dart` | `policies → rules` |
| `core/rules/responses/` | `responses_rules.dart` | `responses → rules` |
| `core/uses/services/` | `services_uses.dart` | `services → uses` |
| `core/uses/origins/` | `origins_uses.dart` | `origins → uses` |
| `core/uses/adapters/` | `adapters_uses.dart` | `adapters → uses` |
| `core/rules/services/tasks/` | `tasks_services_rules.dart` | `tasks → services → rules` |
| `core/rules/consumers/tasks/` | `tasks_consumer_rule.dart` | `a single file: it is its composite barrel` |
| `core/uses/services/tasks/` | `tasks_services_uses.dart` | `tasks → services → uses` |
| `core/uses/origins/tasks/` | `tasks_origin_use.dart` | `a single file: it is its composite barrel` |
| `interface/` | `interface.dart` | `1 level, unique by definition` |
| `interface/shared/` | `shared_interface.dart` | `1 level, unique by definition` |
| `interface/shared/injections/` | `injections_shared.dart` | `injections → shared` |

## 6.3 Classes

Classes use the capitalization format of the language used. The class name is always the capitalized version of the name of the file that contains it, without the extension. The correspondence between file and class is direct and predictable: same order, same segments, different format.

### Pattern

```text
tasks_service_rule.dart    →   class:  TasksServiceRule   (abstract)
tasks_service_use.dart     →   class:  TasksServiceUse
tasks_consumer_rule.dart   →   class:  TasksConsumerRule
tasks_data_rule.dart       →   class:  TasksDataRule
trash_policy_rule.dart     →   class:  TrashPolicyRule
tasks_origin_use.dart      →   class:  TasksOriginUse
tasks_adapter_use.dart     →   class:  TasksAdapterUse
```

### One primary class per file

- Each file contains exactly one primary class.
- The name of that class is always the capitalized version of the file name.
- Small auxiliary classes (exceptions, support types) may coexist in the same file, but they are not the primary class.

**An auxiliary class is named after its role** (`…Exception`, `…Step`, `…Result`), **never with the suffix of a Kitsune element** (`…ServiceUse`, `…DataRule`, `…PolicyRule`…). That suffix claims the class **is** that element, and an auxiliary one is not.

**"Small" refers to its role, not its size.** An auxiliary class **serves the primary class of its file and is not used outside it**; as long as that holds, it stays in that file, even if it is long. If it is used outside, it is no longer auxiliary.

| ✓ Correct | ✗  Incorrect |
|---|---|
| `tasks_service_rule.dart  →  class TasksServiceRule` | `tasks_service_rule.dart  →  class ServiceTasks` |
| `tasks_consumer_rule.dart  →  class TasksConsumerRule` | `tasks_consumer_rule.dart  →  class ConsumerTasks` |
| `tasks_data_rule.dart  →  class TasksDataRule` | `tasks_data_rule.dart  →  class Tasks` |

### Exception: algebraic response type

The only case where a file contains multiple primary classes is the system's response file, which by design holds the complete algebraic type: the abstract base class, the success class, the failure class, and the sentinel type with no payload. This is a unique structural exception, not a pattern to replicate.

## 6.4 Methods and functions

Methods and functions follow the same positional rule as files and classes: the name is built from specific to general, describing first the most immediate action or element and adding context outward as needed to be unique.

**The order from specific to general is mandatory in every name that is seen outside the body where it is declared**: files, classes (the primary one and the auxiliary ones), methods and functions, and the fields and constants of a class or a file, **public or private**. There is no exception for what is private or for what never leaves its file: today's private may be tomorrow's public, and a private field is read by several methods. A single-segment name, such as `_service`, already complies: it has no order to apply.

**Local variables and parameters are left out** of a method or a function: they are born and die in its body and nobody else names them (`row`, `result`, `i`). Their names are decided by the language and the team. **Folders do not need the rule either**: each one is a single segment, and its path already orders them.

The limit is a single one, so nothing is decided case by case: **if the name is seen outside the body where it is declared, it carries the order**.

Kitsune does not dictate the capitalization format for methods and functions; that is the responsibility of the language or the team. What Kitsune defines is the order of construction of the name and the amount of context needed.

### The positional rule applied to methods

The name starts with the most specific part, what the method does, and adds context outward if needed to distinguish it from other similar methods in the same class or in the system.

> [!NOTE]
>
> Pattern
>
> \[specific_action_or_element]\_\[context]\_\[more_context_if_needed]
>
> The first segment describes the most immediate part. The following segments add context until the name is unique.

### Examples

A login screen that has a form section and a header section:

```text
_formView()          ← only one form in this class, needs no more context
_headerView()        ← only one header, needs no more context
```

If the same screen grows and has multiple forms or sections that need to be distinguished:

```text
_formViewLogin()     ← login-specific form
_formViewRegister()  ← register-specific form
_headerViewMain()    ← main header
_headerViewModal()   ← modal header
```

The same applies to auxiliary classes within a file:

```text
FormViewLogin        ← login form class (same order)
FormViewRegister     ← register form class
HeaderViewMain       ← main header class
```

### How much context to add

The same uniqueness rule that applies to files applies to methods: segments are added until the name unambiguously identifies its purpose within the class. If the method is the only one of its kind in the class, one segment is enough. If there are several of the same kind, the context that differentiates them is added.

| ✓ Correct | ✗  Incorrect |
|---|---|
| `_formView()  (only form in the class)` | `_viewForm()  (inverted order)` |
| `_formViewLogin()  (there is more than one form)` | `_loginForm()  (the context goes first)` |
| `_headerViewModal()  (header of a modal)` | `_modalHeader()  (inverted order)` |

> [!NOTE]
>
> **Kitsune's unifying rule**
>
> Folders: language format, a single one for all, nouns.
>
> Files: language format, specific → general, exact name of each folder, always the full chain of domains up to the structure.
>
> Classes: language format, same specific → general order.
>
> Methods/functions: language format, same specific → general order, private ones too.
>
> Fields and constants: language format, same specific → general order, private ones too.
>
> Local variables and parameters: outside the scope of Kitsune, named by the language and the team.
