---
source_hash: 2c1a21b49a14393fa5ce075c91801c1c07a55cd3f4c62e20c28f22f2120e741a
title: "6. Naming Conventions"
---
# 6. Naming Conventions

Kitsune defines precise naming rules for each type of element in the system. These rules are not style suggestions, they are part of the architecture. A wrong name breaks the predictability of the system and can produce conflicts in the barrels.

The conventions separate three things:

- **What Kitsune fixes, the same in every language**: which segments make up a name, the exact name of each container and **the order, from specific to general**.
- **The format, which the language sets**: lowercase or uppercase, and underscore, hyphen, or nothing between the segments. Each language has its own, and that of the project's language is used. The examples in this chapter are in snake_case, Dart's format.
- **What already comes with a name, which is respected**: the names that the technology (the language, the framework, a package) gives or fixes, and those of the data source. The project does not name them, and Kitsune does not change them ([§6.5](#65-what-kitsune-does-not-name)).

The same file, in three languages. These are the usual formats of each language, not Kitsune norms:

| Language | Container | File | Class |
|---|---|---|---|
| Dart | `secret_questions/` | `reader_tasks_service_use.dart` | `ReaderTasksServiceUse` |
| TypeScript | `secret-questions/` | `reader-tasks-service-use.ts` | `ReaderTasksServiceUse` |
| Java | `secretquestions/` | `ReaderTasksServiceUse.java` | `ReaderTasksServiceUse` |

The form changes, never the segments or their order: always `reader → tasks → service → use`. **Inside a project there is a single format** for containers and a single one for files.

The conventions are divided into four areas: containers, files, classes, and methods and functions. Barrels are files and follow exactly the same rules as any other file of the system.

## 6.1 Containers

All folders in the system are containers. Their name uses the language's folder format, the same for all of them, and never has spaces.

- A single format for all containers, without exception: the language's.
- The name reflects the purpose of the container, not its technical implementation.
- The names are always nouns or compound nouns, never verbs.
- The generic container is always named container/ with no variations.

The fixed names (those of the fixed form, §3.4, and container/) are also written in that format: what is fixed is the name, not its shape.

In Dart, for example:

| ✓ Correct | ✗  Incorrect |
|---|---|
| `tasks/` | `Tasks/  or  TASKS/` |
| `task_details/` | `taskDetails/  or  task-details/` |
| `secret_questions/` | `secretQuestions/  or  SecretQuestions/` |
| `container/` | `containers/  or  cont/  or  generic/` |

The containers of the fixed form (§3.4) have their name, and it is not modified. The project's team names the others, by what they group: in rules/ and in uses/, a concept of the business.

## 6.2 Files

All the code files and barrels of the system use the same naming convention: a name built from its position, ordered from specific to general, in the file format of the language.

### 6.2.1 The position rule: from specific to general

The name of a file is built by reading its path from the file outward:

1. **What sets it apart**, if it shares its container with other files and is not the element the chain alone already names (*When a container holds several elements*, below). **If the barrel of the container already has that name, as in infra/, it always carries it** (§4.3.4).
2. **Every container that holds it, from the nearest to the first-level one of core/ or interface/, without skipping any.** In **configs/**, up to configs/. In **interface/**, a container that groups a type of element goes in only as the type of the element the file is, and in its own barrel (below).

`container/` never goes in: it names nothing, it only ends the organization. The layer only goes in in **configs/** and in the barrel of a first-level container.

**The containers of a type in interface/.** In **interface/**, a container that groups a type of element (those its map says group one, §8.5, and injections/) goes into the name **only as the type of the element the file is**, and into its own barrel. In what lives deeper it does not go in, because the element already says it: `interface/layouts/home/` gives `home_layout`; its projects page, `projects_page_home`, not `projects_page_home_layout`; and a view of that page, `project_list_view_projects_home`. **The rest reaches the first level, as in core/**: `interface/shared/components/message/` gives `message_component_shared`, and `interface/app/router/home/`, `home_router_app`; that way the name says where it comes from. **A container named like the element that holds it is not repeated**: the logic of the project_detail page, in `logic/project_detail/`, is `project_detail_logic`. **What hangs directly from a container that groups a type is always an element of that type**, even if it is named like another container of the map: `interface/app/router/pages/` is the router of `pages/`, and it is called `pages_router_app`. It is a fixed point, seen in the path and in the map: it is not shortened case by case and does not depend on which other files exist. That is why two files from different places can arrive at the same name, and **in interface/ no two files have the same name** (R53): whoever creates the second one gives it another name. In **core/** the chain always carries every container, also those that group a type, because they are the type of the element: `TasksServiceRule` and `TasksServiceUse` are only told apart by it.

**Singular or as it is.** A container that groups a type of element (like `services/`, `rules/` or `views/`) goes **in the singular** in the name of an element, because the file is one of them: `tasks_service_rule`. A domain, or any container that names a concept, goes **as it is**: `tasks/` gives `tasks`, not `task`. **A barrel writes all its containers as they are**, because it names the container and not an element: `tasks_services_rules`. In **configs/** and **core/** the fixed form says it; in **interface/**, **injections/** always goes in the singular, because the Base fixes it (`projects_injection_shared`), and the other containers that group a type of element are said by the project's map, with their type in the singular (`element`, §8.5).

> [!NOTE]
>
> Construction pattern
>
> \[what_sets_it_apart]\_\[container]\_\[parent]\_\[grandparent]\_…\_\[first_level].dart
>
> It is built from the file outward, up to the first-level container of core/ or interface/, without skipping any container; in interface/, a container that groups a type of element goes in only as the type of the element the file is. The pattern is in Dart; the separator and the capitals are the language's.

### 6.2.2 Examples of construction by position

The following tree shows how the name of each file is derived from its position:

```text
core/
└── rules/                                             ← first level of core/
    ├── services/                                      ← structure
    │   ├── tasks/                                     ← domain
    │   │   ├── reader/                                ← grouping, with a single file
    │   │   │   └── reader_tasks_service_rule.dart     ← reader → tasks → service → rule: composite barrel of reader/
    │   │   ├── writer/                                ← grouping, with a single file
    │   │   │   └── writer_tasks_service_rule.dart     ← writer → tasks → service → rule: composite barrel of writer/
    │   │   └── tasks_services_rules.dart              ← barrel of tasks/
    │   └── services_rules.dart                        ← barrel of services/
    └── rules_core.dart                                ← barrel of rules/
```

```text
core/
└── uses/                                              ← first level of core/
    ├── services/                                      ← structure
    │   ├── tasks/                                     ← domain
    │   │   ├── reader/                                ← grouping, with a single file
    │   │   │   └── reader_tasks_service_use.dart      ← reader → tasks → service → use: composite barrel of reader/
    │   │   ├── writer/                                ← grouping, with a single file
    │   │   │   └── writer_tasks_service_use.dart      ← writer → tasks → service → use: composite barrel of writer/
    │   │   └── tasks_services_uses.dart               ← barrel of tasks/
    │   └── services_uses.dart                         ← barrel of services/
    └── uses_core.dart                                 ← barrel of uses/
```

Note that reader_tasks_service_use.dart and writer_tasks_service_use.dart are both uniquely identifiable by their name alone, without needing to know their full path.

**In interface/ the rule is the same, however it is organized.** Two projects with screens, arranged in two different ways. Both comply with the Base; neither is "the Kitsune form":

```text
interface/
└── layouts/                                                  ← first level of interface/
    ├── home/                                                 ← a layout
    │   ├── home_layout.dart                                  ← home → layout: composite barrel of home/
    │   └── pages/
    │       ├── pages_home.dart                               ← barrel of pages/: pages → home
    │       └── projects/
    │           ├── projects_page_home.dart                   ← projects → page → home: composite barrel of projects/
    │           └── views/
    │               ├── views_projects_home.dart              ← barrel of views/: pages is left out
    │               └── project_list/
    │                   └── project_list_view_projects_home.dart   ← project_list → view → projects → home
    └── layouts_interface.dart                                ← barrel of layouts/
```

```text
interface/
└── screens/                                    ← first level of interface/
    ├── home/                                   ← a screen
    │   ├── home_screen.dart                    ← home → screen: composite barrel of home/
    │   └── state/
    │       ├── state_home.dart                 ← barrel of state/: state → home
    │       └── session/
    │           └── session_state_home.dart     ← session → state → home: composite barrel of session/
    └── screens_interface.dart                  ← barrel of screens/
```

The map of the first says that `layouts`, `pages` and `views` group a type, and that of the second, `screens` and `state` (§8.5). **In a container that does not group a type, like `shared/`, the chain reaches it**: `interface/shared/components/message/` gives `message_component_shared`.

**A long name says that the path is deep.** If it is a nuisance, what is shortened is the path, not the name.

### 6.2.3 How many levels to include

The name of a file is a pure function of its position: it always includes every container up to the first-level one of core/ or interface/ (in interface/, those that group a type, only as the type of the element: §6.2.1), whether or not another container with the same name exists elsewhere in the project. Levels are not counted until uniqueness is reached, and no container is skipped: which ones go in, and how, is said by its position.

- You start from the immediate container (the one that holds `container/`, if there is one) and add every container outward, up to the first-level one (in interface/, in the form of §6.2.1).
- The name does not depend on what other files exist: it is identical on the first day of the project and on the last.
- Adding a domain with the same name elsewhere does not force renaming any existing file.

A non-nested domain produces the shortest natural name: services/tasks/ gives tasks_service_rule. A nested domain always includes its chain: services/projects/tasks/ gives tasks_projects_service_rule, whether or not another tasks exists in the project. Since each file already carries its complete chain from day one, the appearance of a homonym in another branch does not cause renames.

> [!NOTE]
>
> **Deterministic naming rule**
>
> The name of a file is a pure function of its position.
>
> It is built from specific to general with every container
>
> up to the first level (in interface/, those of a type only as the type of the element),
>
> without skipping any and without depending on the global state of the project.
>
> Advantages: it is predictable from the first commit, it does not generate renames as it grows,
>
> it stays unique across the whole system, and a linter can validate it by looking
>
> only at the file path, without scanning the whole repository.
> In interface/ the project's map is needed too, which says which
> containers group a type (§8.5), and that no two files have the same
> name is checked by looking at the others (R53).

### 6.2.4 When a container holds several elements

The chain of containers identifies the container where the file lives, not the file itself. While a container has a single element, both things coincide, and the name of the file is simply its chain.

When a container holds several elements the chain is no longer enough, because all the files would share the same name. In that case each file prepends its own element name to the chain, always keeping the order from specific to general. **Only the file that is the element of that chain keeps the chain alone**, like the one-to-one consumer of a service or the read origin. **If two files are two implementations of the same thing, neither keeps it** (§6.3.2).

This mechanism is not an exception to the positional rule: it is the same one already applied to any file that lives with others inside a `container/`.

```text
core/rules/data/installation/
├── container/                                    ← generic
│   ├── history_installation_data_rule.dart
│   ├── queue_item_installation_data_rule.dart
│   └── stats_installation_data_rule.dart
└── installation_data_rules.dart                  ← barrel of installation/
```

The classes follow the same construction: HistoryInstallationDataRule, QueueItemInstallationDataRule and StatsInstallationDataRule. The barrel of the domain does not change, because it still names the container and not a specific element.

**In interface/, a piece of an element does not carry its type.** An element spread over several files has in its container files that are not another element of that type, but pieces of it, like the theme of a button. **The type goes in only if the file is an element of that type** (§6.2.1), so the piece puts its name before the chain without it: `theme_button_shared`, not `theme_button_component_shared`. If there is another component in the same container, that one does carry it.

```text
interface/shared/components/button/
├── button_component_shared.dart                  ← the component
└── container/                                    ← generic
    ├── round_button_component_shared.dart        ← another component: it carries the type
    └── theme_button_shared.dart                  ← a piece of the component: it does not
```

It holds the same if the piece has its own named container: `button/theme/` gives `theme_button_shared`.

**The one-to-one consumer carries the name of its service.** If the domain has a single service, it is that of the domain, with nothing in front: `ProjectsConsumerRule`. If the domain is split, it is that of its service: `FetchDocumentsConsumerRule`, of `FetchDocumentsServiceRule`. When a domain has its one-to-one consumer and also a coordinating consumer (§2.3), both go in the `container/` of its container. **The coordinator puts its use case in front, like any element that shares a container, and that use case is not named like any service of its domain**: that way, the name says which is which (R49).

```text
core/rules/consumers/projects/
├── container/                                    ← generic
│   ├── projects_consumer_rule.dart               ← one-to-one: the name of its domain, with nothing in front
│   └── removal_projects_consumer_rule.dart       ← coordinator: its use case in front
└── projects_consumers_rules.dart                 ← barrel of projects/
```

The classes are ProjectsConsumerRule and RemovalProjectsConsumerRule. **If the domain has no coordinator**, the one-to-one is its only file and goes directly in the container, as a composite barrel: `projects/projects_consumer_rule.dart`. When the first coordinator arrives, the one-to-one moves to the `container/` **without changing its name or its class**, and the normal barrel of the container appears. Whoever goes in by the barrels further up (`consumers_rules`, `rules_core`, `core`) notices nothing.

### 6.2.5 Barrel files

Barrels follow exactly the same positional rule as any other file: their container and all those that hold it, up to the first-level one of core/ or interface/, written as they are; in interface/, without the containers above it that group a type (§6.2.1). That of a first-level container ends in core or interface.

**The barrels of the fixed containers do not have to be built**: the Base fixes them, and they are in the table of §3.4. They come from this same rule, so there are not two ways of naming. This table shows the ones the project names, which are built with it:

| Container | Barrel | Logic |
|---|---|---|
| `core/rules/services/tasks/`, with `container/` | `tasks_services_rules.dart` | `tasks → services → rules` |
| `core/rules/consumers/tasks/`, with a single file | `tasks_consumer_rule.dart` | a single file: it is its composite barrel |
| `core/uses/services/tasks/`, with `container/` | `tasks_services_uses.dart` | `tasks → services → uses` |
| `core/uses/origins/tasks/`, with a single file | `tasks_origin_use.dart` | a single file: it is its composite barrel |
| `interface/layouts/` | `layouts_interface.dart` | `layouts → interface` |
| `interface/layouts/home/pages/` | `pages_home.dart` | `pages → home`: layouts does not go in |
| `interface/layouts/home/pages/projects/views/` | `views_projects_home.dart` | `views → projects → home`: pages does not go in |
| `interface/screens/home/state/` | `state_home.dart` | `state → home`: screens does not go in |
| `interface/shared/components/` | `components_shared.dart` | `components → shared` |

## 6.3 Classes

Classes use the capitalization format of the language used. The class name is always the capitalized version of the name of the file that contains it, without the extension. The correspondence between file and class is direct and predictable: same order, same segments, different format.

### 6.3.1 Pattern

```text
tasks_service_rule.dart    →   class:  TasksServiceRule   (abstract)
tasks_service_use.dart     →   class:  TasksServiceUse
tasks_consumer_rule.dart   →   class:  TasksConsumerRule
tasks_data_rule.dart       →   class:  TasksDataRule
trash_policy_rule.dart     →   class:  TrashPolicyRule
tasks_origin_use.dart      →   class:  TasksOriginUse
tasks_adapter_use.dart     →   class:  TasksAdapterUse
```

### 6.3.2 One main class per file

- Each file contains exactly one primary class.
- The name of that class is always the capitalized version of the file name. This holds for everything the project names; the two files of `responses/` and their classes are named by the Base, like the containers of the fixed form (R1, below).
- Small auxiliary classes (exceptions, support types) may coexist in the same file, but they are not the primary class.

**An auxiliary class is named after its role, which goes first** (`Step…`, `Result…`), in the order of §6.4, **and never with the suffix of a Kitsune element** (`…ServiceUse`, `…DataRule`, `…PolicyRule`…). That suffix claims the class **is** that element, and an auxiliary one is not. An exception ends in `…Exception` where that is the convention of the language (§6.5).

**A split service** (§2.3.1) is one more service, and its name carries the whole chain with what it does in front, like any file (R39): `fetch_documents_service_use.dart` has `FetchDocumentsServiceUse`; its contract, `FetchDocumentsServiceRule`; and its one-to-one consumer, if it has one, `FetchDocumentsConsumerRule`.

**Several service uses of the same rule** (§2.3.1) carry in front what sets each one apart, like the variants of a closed type: `PrimaryTasksServiceUse` and `BackupTasksServiceUse` both implement `TasksServiceRule`. **Neither keeps the name with nothing in front**, `TasksServiceUse`, which belongs to a service with a single implementation. What goes in front of a split service is what it does, and it has its own rule; what goes in front of an implementation is what it does it with, and it shares the rule.

**A closed type counts as a single main class.** Its base and its variants (the cases it admits) are a single type, so **they can live in the same file even if they all carry the suffix**; they can also be spread over the `container/` of their container. **The variants of a closed type carry in front what sets them apart**, which is the most specific part: `NotFoundFailuresResponseRule` is one of the `FailuresResponseRule`, and `_WriteJob`, one of the `_Job`. The name of the base can be left out if the rest already says which one it is: `EmptyProjectsHome`, a variant of `StateProjectsHome`. **A variant carries the suffix if its base does**, in the same file or in another: it is that element too. What can be left out is the name of the base, not the suffix.

**"Small" refers to its role, not its size.** An auxiliary class **serves the primary class of its file and is not used outside it**; as long as that holds, it stays in that file, even if it is long. If it is used outside, it is no longer auxiliary: it is **a member** of its element, or it is **another element**.

**A member only makes sense with its element**: it is the type of one of its fields, its state, or something only it receives or gives. **It stays in the file of its element, even if it is used outside**, and it is named after its role, **without the suffix**: `StepTasks`, each of the steps a `TasksDataRule` holds.

**If it is used on its own, it is another element**: an operation of a service or of a policy receives it or returns it, or an element that is not its own holds it, receives it or gives it. Then **it carries the suffix and goes in its own file**: `StatusTasksDataRule`, in `status_tasks_data_rule.dart`, or the keys of the failures of a domain, `KeyTasksDataRule`. It holds for any type, not only for classes: for an `enum` or an alias too. **What a policy only reads through its element is a member**, and what inherits from its element is not another one: what it inherits is its own too.

**So the suffix says it**: what carries it is the primary one of its file. **Taking it away from an element to avoid giving it its file does not comply**: what decides is whether it is used on its own, not what it is called.

| ✓ Correct | ✗  Incorrect |
|---|---|
| `tasks_service_rule.dart  →  class TasksServiceRule` | `tasks_service_rule.dart  →  class ServiceTasks` |
| `tasks_consumer_rule.dart  →  class TasksConsumerRule` | `tasks_consumer_rule.dart  →  class ConsumerTasks` |
| `tasks_data_rule.dart  →  class TasksDataRule` | `tasks_data_rule.dart  →  class Tasks` |

### 6.3.3 The response file: a closed type

**The file of the universal response follows the rules above; it has no rule of its own.** It holds the complete algebraic type, and each class is there because of one of them:

- **The response is a closed type**: a response is always a success or a failure. Its base, `ResponseRule`, and its two variants, `SuccessResponseRule` and `FailureResponseRule`, count as a single main class and live together. The variants carry in front what sets them apart.
- **`Unit` is a member of the response**: the sentinel type of an operation with no payload (R20). It only makes sense as what a response carries, so it stays in its file and does not carry the suffix.

Spreading the type over files would break it into pieces that make no sense on their own.

**Their names are fixed by the Base** (R1). The universal response is the same in every project, so the project does not name it: the Base fixes its files and its classes, as it fixes the containers of the fixed form.

| Fixed file | What it is | Its classes |
|---|---|---|
| `core/rules/responses/responses_rules` | The composite barrel of **responses/**, with the universal response | `ResponseRule`, `SuccessResponseRule`, `FailureResponseRule` and `Unit` |
| `core/rules/responses/failures/failures_responses_rules` | The composite barrel of the **failures/** domain, with the base of the taxonomy | `FailuresResponseRule` |

Like the other fixed barrels (§3.4), the name is fixed and not the extension, which is the language's.

**The files are named like barrels, and the classes like elements**: the file names the container it gathers (`responses/`), and each class, one of its elements (a response). The five base failures, in the `container/` of **failures/**, and the failures of its own the project adds are named with the usual rule: `not_found_failures_response_rule.dart` has `NotFoundFailuresResponseRule`.

## 6.4 Methods and functions

Methods and functions **that return a piece** follow the same positional rule as files and classes: the name is built from specific to general, describing first the most immediate element and adding context outward as needed to be unique.

**The order from specific to general is mandatory in the pieces the project names, public or private**: files, classes (the primary one and the auxiliary ones), and the methods and functions that return a piece. There is no exception for what is private or for what never leaves its file: today's private may be tomorrow's public.

**A piece is recognized with one question: *could it live in its own file?*** A header that is a method today, `_headerViewModal()`, may be a class in its own file tomorrow, and that is why its name already says what it is and whose it is. The identifier of a project cannot.

**Data and actions do not carry the order: they are named the way the language of the code says them.** They are the fields, the constants, and the getters (`ownerId`, `createdAt`, `nameMaxLength`, `isDeleted`), and the methods and functions that do something or compute a value (`_openSummary`, `fetchByProject`). Each one names a single thing: turning it around (`idOwner`) does not say whose any piece is, and only makes it harder to read. All that is asked of them is to be clear and unique where they are used.

**Local variables and parameters** are born and die in the body of a method or a function and nobody else names them (`row`, `result`, `i`): the language and the team decide them. **Containers do not need the rule**: each one is a single segment, and their path already orders them.

**The order is between the segments, not inside one.** The concept is a single segment even if it has several words, as its container already is (`language_menu/`, `task_list/`), and inside it is said as in the language of the code: `LanguageMenu`, `TaskList`. It is recognized because **it says which piece it is**. A word that says **where it is or whose it is** is not part of the concept: it is another segment, and goes after it. In `_modalHeader`, `modal` is where the header is, and that is why it is `_headerViewModal`.

**Where no type says what the piece is, its role goes first**, and then what tells it apart: `_textSvg()`, not `_svgText()`.

**It is better for the concept not to repeat its owner**: in the `Plan` view, the row is `_RowPartViewPlan` rather than `_PlanRowPartViewPlan`. It is advice, not an obligation: the name of a container is always copied whole (R39).

The limit is a single one, so nothing is decided case by case: **if what is named is a piece, it carries the order**.

Kitsune does not dictate the capitalization format for methods and functions; that is the responsibility of the language or the team. What Kitsune defines is the order of construction of the name and the amount of context needed.

### 6.4.1 The positional rule applied to methods

The name starts with the most specific part, the piece the method returns, and adds context outward if needed to distinguish it from other similar methods in the same class or in the system.

> [!NOTE]
>
> Pattern
>
> \[specific_element]\_\[context]\_\[more_context_if_needed]
>
> The first segment describes the most immediate part. The following segments add context until the name is unique.

### 6.4.2 Examples

A login screen that has a form section and a header section:

```text
_formView()          ← only one form in this class, needs no more context
_headerView()        ← only one header, needs no more context
```

If the same screen grows and has two sections, login and register, each one with its form, and also opens a modal, the name says **where** each piece is:

```text
_formViewLogin()     ← form of the login section
_formViewRegister()  ← form of the register section
_headerViewMain()    ← header of the main area
_headerViewModal()   ← modal header
```

The same applies to auxiliary classes within a file:

```text
FormViewLogin        ← class of the form of the login section (same order)
FormViewRegister     ← class of the form of the register section
HeaderViewMain       ← class of the header of the main area
```

### 6.4.3 How much context to add

The same uniqueness rule that applies to files applies to methods: segments are added until the name unambiguously identifies its purpose within the class. If the method is the only one of its kind in the class, one segment is enough. If there are several of the same kind, the context that differentiates them is added.

| ✓ Correct | ✗  Incorrect |
|---|---|
| `_formView()  (only form in the class)` | `_viewForm()  (inverted order)` |
| `_formViewLogin()  (there is more than one form)` | `_loginForm()  (the context goes first)` |
| `_headerViewModal()  (header of a modal)` | `_modalHeader()  (inverted order)` |
| `_languageMenuView()  (the concept has two words)` | `_menuViewLanguage()  (splits the concept in two)` |

## 6.5 What Kitsune does not name

**Kitsune orders what the developer names by themselves. What comes from the technology is respected as it is.** A project leans on a language, a framework, some packages, and some data sources that already have their names, and their conventions are known to whoever works with them anywhere. Changing them protects nothing and confuses whoever arrives.

Left out of the order:

- **What a tool generates**: the generated files and everything they declare.
- **What a tool requires, or uses to create other names**: a method the framework asks to override, or the class from which a database package creates the table and the type of its rows.
- **What the data source names**: the columns of a table or the keys of an API's response.
- **The form the technology fixes by convention**, even if the compiler accepts another, such as `…Exception` in the exceptions of many languages.

**The names of the source reach the origin at most**, which stores the data as it came (R23). The adapter translates them (R24), and from the data rule on the names are the project's: if an API answers `usr_nm`, that name can be in infra/ and in the origin, and the data rule says `name`.

**Four limits**, so that this is not an excuse for any name:

- **The convention belongs to the technology, not to a team.** It is in its official documentation, in its linter, or in what its tools generate. **If it belongs to the language or the framework, the way they always name the classes of one of their families also counts**; the habit of a package that nobody has written down does not. The ones Kitsune knows are gathered in the last chapter of each technology's tutorial, like [Flutter and Dart](../tutorials/flutter/kitsune-task-flow/11-flutter-and-dart.md) and [Jaspr and Dart](../tutorials/jaspr/kitsune-task-board/08-jaspr-and-dart.md), and those of a package a project adds are noted down by the project.
- **The convention fixes the form of a concrete family**, such as exceptions or the state of a piece. **General style advice** about the order of the words of a name is not one, even if it is in the official documentation: that order is exactly what §6.4 decides.
- **Using something from a technology does not give its name to what is yours.** A value you keep to pass to a piece of the framework is named by you: it does not have to be called like the parameter that receives it. The convention is only respected when **what you create belongs to one of its families**.
- **Only the part the convention fixes is respected.** The rest is named by the project, and carries the order. If a framework asks for the state of a piece to be named after it and end in `State`, that of `SearchViewHome` is `SearchViewHomeState`: `State` is the framework's, and `SearchViewHome`, Kitsune's.

> [!NOTE]
>
> **Kitsune's unifying rule**
>
> Containers: format of the language, a single one for all, nouns.
>
> Files: format of the language, specific → general, every container up to the first level of core/ or interface/ (in interface/, those that group a type, only as the type of the element), without skipping any; in the singular the one that groups a type of element.
>
> Classes: language format, same specific → general order.
>
> Methods/functions that return a piece: language format, same specific → general order, private ones too.
>
> Data and actions (fields, constants, and the other methods and functions): the way the language of the code says them.
>
> Local variables and parameters: outside the scope of Kitsune, named by the language and the team.
>
> What the technology or the data source names: respected as it is.
