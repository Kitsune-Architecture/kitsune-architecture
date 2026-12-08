---
source_hash: 33c1a224cbf42070d4a7bf746d7ab187778ca4673bf205c835b9e82621b4f6da
title: "6. Naming Conventions"
---
# 6. Naming Conventions

Kitsune defines precise naming rules for each type of element in the system. These rules are not style suggestions, they are part of the architecture. An incorrect name breaks the predictability of the system and can produce conflicts in the barrel files.

The conventions are agnostic to technology and language. They apply the same regardless of the framework, platform, or programming language used. They are divided into three areas: folders, files, and classes. Barrel files are files and follow exactly the same rules as any other file in the system.

## 6.1 Folders

All folders in the system are containers. Their name always uses lowercase snake_case with no uppercase, no hyphens, no spaces.

- lowercase snake_case for all folders without exception.
- The name reflects the purpose of the container, not its technical implementation.
- The names are always nouns or compound nouns, never verbs.
- The generic container is always named container/ with no variations.

| ✓ Correct | ✗  Incorrect |
|---|---|
| `tasks/` | `Tasks/  or  TASKS/` |
| `taskde_tails/` | `taskDetails/  or  task-details/` |
| `secret_questions/` | `secretQuestions/  or  SecretQuestions/` |
| `container/` | `containers/  or  cont/  or  generic/` |

Layer, Sub-layer, and Structure containers are predefined by Kitsune; their names are fixed and are not modified. Only Domain and Name containers are freely defined by the project team, with functional names, never technical ones.

## 6.2 Files

All the system's code files and barrel files use the same naming convention: snake_case built by hierarchical position, ordered from specific to general.

### The positional rule: from specific to general

The name of a file is built by reading the hierarchy from where the file is outward. The first segment of the name is the most immediate container, the most specific, and the following segments are the parent containers, in ascending order.

Each segment takes the exact name of its corresponding folder, respecting singular and plural as defined. The number of levels is not decided case by case: the name always includes the complete chain of domains up to the structure.

> [!NOTE]
>
> Construction pattern
>
> \[immediate_container]\_\[parent]\_\[grandparent].dart
>
> It is built from the file outward. Each segment is the exact name of the containing folder.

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
> Folders: snake_case, nouns, no uppercase or hyphens.
>
> Files: snake_case, specific → general, exact name of each folder, as many levels as needed to be unique in the project.
>
> Classes: language format, same specific → general order.
>
> Methods/functions:  language format, same specific → general order.
>
> Variables: outside the scope of CMI, defined by the language and the team.
