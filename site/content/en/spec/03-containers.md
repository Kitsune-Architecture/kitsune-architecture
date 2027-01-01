---
source_hash: 9c218a6528e50ddb081a20c8133904f1736a1a1cb8721683a036fe43e8bbe654
title: "3. Containers: The central concept"
---
# 3. Containers: The central concept

In Kitsune, a container is any folder of the code folder (§4.1). Every element of the system, from a layer to the last file, lives inside a container.

**There are two types of container: the named container and the generic one, `container/`.** There are no more. What is fixed in every project (the layers, the three containers of **core/**, its structures, the **injections/** container of **interface/**) is said by **the fixed form of Kitsune** (§3.4), by the name and the place of each container, not by a type to be remembered.

## 3.1 Why everything is a container

The decision to treat everything as a container is not cosmetic: it has practical consequences.

First, it removes ambiguity. In traditional architectures there is a distinction between 'modules', 'layers', 'packages', 'domains' and 'utility folders', and each one has different implicit rules, hard to communicate and to maintain. In Kitsune all containers follow the same rules: they have their barrel, they are entered through it, and their name goes into the name of everything they contain. The only distinction is that of the generic one, which ends the organization.

Second, it makes the architecture conceptually scalable. It does not matter whether the system has 5 domains or 500, or how its interface is organized: the same rules apply to every container. There are no new categories to learn when the system grows.

Third, it lets tools and code reviews validate the architecture objectively and **without asking the project how it is organized**: that every named container has its barrel, that `container/` is the last level, that every import goes in by the barrel it should, that every name carries its full chain and that the fixed form is whole.

## 3.2 The two types of container

### 3.2.1 Named container

The level that organizes. The named container groups what lives inside it under a name that says what it is: a layer, a structure, a domain, a screen or a route. It exposes it through its barrel, and its name passes on to everything it contains. It is the piece the whole tree is built with: every level is a named container, except the last one, when it is needed, which is a `container/`.

It is every folder that is not `container/`.

- **The project chooses its name.** Only the containers of the fixed form (§3.4) come with the name Kitsune fixes.
- **It always has a barrel of its own** (§3.3), no matter how many children it has.
- **It can nest more named containers**, as many levels as needed. They are all alike: a folder with its barrel.
- **Its own files** (R4): **a single** real one goes directly in it, and is its composite barrel; **two or more** go in its `container/`, with the barrel next to it. Generated files are invisible and do not count.
- **The last level is `container/`**: it closes the organization, has no barrel of its own, and its files come out through the barrel of the container that holds it.
- **Its name goes into the name of everything that lives inside** (§6.2).

### 3.2.2 Generic container

The terminal level. The generic container indicates that the organization ends at that point: the files that live inside it are not subdivided further. It is an explicit structural decision, not a convenience folder.

It is always called `container/`.

- **It has no barrel of its own**: its elements are exposed through the barrel of the container that holds it.
- **It is only created when there are two or more real files to group.** With a single one there is no `container/` and no separate barrel: that file is the composite barrel of the named container (§3.3).
- **Generated files are invisible** (for example, in Dart, `.g.dart` or `.freezed.dart`): they do not count for this decision.
- **It is not subdivided** under any circumstance, and **it goes into no name** (§6.2).
- **It does not live in the fixed form** (R6): neither directly in **configs/**, **core/**, **interface/**, **rules/**, **uses/** or **infra/**, nor where domains are required (R2).

> [!WARNING]
>
> **Critical rule of the generic container**
>
> container/ has no barrel of its own.
>
> Its files are imported from the barrel of the container that holds it.
>
> It only exists when there is more than one real file. Generated files are invisible.

### 3.2.3 Three words for the role of a container

Three words are used to talk about the architecture: layer, structure and domain. **They are neither types nor steps**: there is no order to follow and no level that can be skipped. Each one says what a specific container does. They are all named containers and follow the same rules: the word changes none of them.

**Layer.** It is each of the containers at the root. It separates the project into its three parts, always these three and no other (R1):

- **configs/**: the global technical configuration (§4.2).
- **core/**: the business logic and the access to what the system depends on, such as the database, the disk or another service (§4.3). It is divided into three fixed containers, one per responsibility: **rules/**, the abstractions of the domain; **uses/**, their concrete implementations; **infra/**, the access to external resources.
- **interface/**: the communication with whoever uses the system, be it a person or another system that consumes it (§4.4). Inside, the project creates the containers it needs, depending on how it talks to whoever uses it: in a frontend, for example, `layouts/` or `screens/`; in a backend, `routes/` or `commands/`; and, if it needs one, a container for what is global, like `shared/`.

**The system has two borders with the outside, and each one belongs to a layer** (§4.5): through **core/** goes in and out what the system needs to do its work; through **interface/**, what is asked of it and what it delivers.

**The name of a file ends in the first-level container of core/ or interface/**: it carries every container that holds it, from the nearest up to that one, without skipping any. For example, a file of `core/rules/services/tasks/` is called `tasks_service_rule` (§6.2). **In interface/, a container that groups a type of element**, like `layouts/` or `pages/`, **goes in only as the type of the element the file is**: `interface/layouts/home/` gives `home_layout`, and a page of its own, `projects_page_home`. The rest reaches the first level, as in core/: `message_component_shared` (§6.2.1).

**Structure.** It is a container that groups elements of the same type: `services/` holds services; `adapters/`, adapters; `constants/`, constants.

- **In rules/ and uses/** they are fixed (§3.4).
- **In infra/** the project creates them, one per resource, like `database/`.
- **In configs/** the project creates them, one per type of configuration, like `environments/`.
- **In interface/** the Base fixes one, **injections/**, and the project decides the rest, if it needs them, like `views/` inside a screen or `presenters/` inside a route.

**In the name of its elements it goes in the singular**, because each file is one of them: `services/` gives `service` (§6.2).

**injections/** groups the injections, which are the connection of **interface/** with **core/** (§4.4).

- **There is only one, at the global level**, in one of these two places: directly in **interface/**, or directly in the container for what is global, like `interface/shared/injections/`.
- **The place does not change what it is.** Directly in **interface/** or inside the container for what is global, it is the same: the container that groups the injections.
- **In both places it goes in the singular in names**: `projects_injection_shared` (§6.2).

**Domain.** It is the word for a container that groups by what it names: in rules/ and in uses/, a concept of the business (`tasks/`, `auth/`); in infra/ and in configs/, what it groups (`tables/`, `log/`, `styles/`).

- **In core/ and in configs/**, domains hang from each structure (R2).
- **It can contain sub-domains**, as deep as the business asks for.
- **It is the word of the rules between domains** (§5.8, R38, R43–R49): they talk about the business concepts of **core/**, and the form fixes their place.

**In names it goes as it is**, because it names a concept and not a type of element: `tasks/` gives `tasks`, not `task` (§6.2).

**Which container plays each role is said by the fixed form** (§3.4), not by an order between the words. The words do not require one another: it is the fixed form that asks, in specific places, for a container that plays each role.

- **In core/** it asks for **rules/**, **uses/** and **infra/**, because **core/** is divided by responsibility. In **rules/** and **uses/** it also fixes their structures; in **infra/** the project creates the structures, one per resource.
- **In configs/** there is no such division, because **configs/** has a single responsibility. Its containers are directly structures, one per type of configuration: `constants/`, `environments/`, `loggers/`. That is why, in **configs/**, the name of a file reaches the layer (§6.2).
- **In core/ and in configs/**, domains hang from each structure, never loose files or a `container/` (R2). The structure says what type of element it is, and the domain, of which concept: both go into the name of each file, as in `[domain]_constant_config` (§6.2).
- **In interface/** it only asks for one **injections/**. The project decides everything else it nests: by screens, by routes or by commands, with structures or without them (R3). Kitsune does not fix that form; it fixes the rules it follows (the barrels, the names, which barrel to go in by) and the border with **core/** (§4.4).

**Domain or grouping?** Inside a domain there can be another container: if its name is a concept of the business (`oauth/` inside `auth/`), it is a sub-domain; if it groups elements by category (`reader/`, `writer/`, `buttons/`), it is a grouping. **Both are named containers and follow the same rules**: the difference only matters when reading the code, not to the architecture.

## 3.3 Barrel files: the exposure rule

A barrel is the only authorized access point to the content of a container. No file that lives inside a container can be imported directly from outside without going through its barrel.

**The rule holds at every level of nesting.** The barrel of a child container is also part of the inside of its parent. `rules_core.dart` is inside **core/**, so from **interface/** you do not go in by it, but by `core.dart`. From outside a container only its barrel is seen, however deep what you are looking for is. Which one applies in each case is said in "Which barrel to go in by", further down.

This rule is what makes real encapsulation possible in Kitsune. Without barrels, any part of the system could directly access any internal file of any container, destroying the structural boundaries Kitsune defines.

### 3.3.1 Naming of the barrel file

The name of the barrel follows the positional rule: specific → general, like the rest of the files of the system. It uses the name of its container as the first segment and, after it, **every container that holds it, up to the first-level one of core/ or interface/, without skipping any**, just as it is written (R11, §6.2). In **interface/**, the containers above it that group a type of element do not go in: the barrel of `interface/layouts/home/pages/` is `pages_home` (§6.2.1). The barrel of a first-level container ends in core or interface, that of one of configs/ ends in configs (`constants_configs`), and that of configs/, core/ or interface/ is just its name.

The name is not shortened when there is no ambiguity: a name that is short today because there is no other like it forces a rename the day a namesake appears, and with it everything that imports it. With the full chain from the start, the name is the same on the first day and the last.

```text
core/                                     →  core.dart
core/rules/                               →  rules_core.dart
rules/services/                           →  services_rules.dart
services/auth/                            →  auth_services_rules.dart
services/auth/oauth/                      →  oauth_auth_services_rules.dart
interface/layouts/                        →  layouts_interface.dart
layouts/home/pages/projects/views/        →  views_projects_home.dart
```

### 3.3.2 What a barrel file exposes

- It re-exports the barrels of the child containers that must be public.
- It directly re-exports the files of its `container/` that are public.
- It does not expose internal elements that must not be accessible from outside.

**Single-file composite barrel.** When a named container has a single real file, that file is both the element and the public access point of the container, that is, its composite barrel. No other barrel is created next to it.

**What a composite barrel does.** A composite barrel assembles its container: **it imports the parts it needs to do its job, and re-exports only what a higher level needs to reach**. It is not obliged to re-export everything it holds, nor to re-export anything.

An example, in an interface with screens: the file of a layout imports its views, its logic and its pages to put itself together, **and exports its pages**, because the router lives outside and has to be able to name them. **The page of a standalone screen exports nothing**, because nobody above needs its parts. Both are correct.

The difference from the normal barrel, then, is not that one exports and the other does not: it is that **the composite one also contains the main element of its container**, and that is why it decides what goes out and what stays inside.

**Why a container with a single visible file exists.** Generated files **do not count for Kitsune**: they do not create a `container/`, do not get a barrel, and are not edited. **But they exist on disk.** One container per element (`logic/auth/auth_logic.*`) is what keeps the order when its generated file lives next to it. It is not an exception: it is the reason the container is still a folder even though it has a single file of its own.

**What goes with an element that has a generated file.** An element with a generated file (a notifier, a database, a set of routes) is usually the end of its branch. What it needs, like the tables of a database, lives in a sibling container, and the element imports it through its barrel. So each container holds a single element and its generated file, and whoever opens it sees at a glance what it is. Nesting named containers under it also complies with R4: it is the same form as a layout with its pages.

```text
infra/database/
├── database_infra.dart                  ← barrel of database/
├── app/
│   ├── app_database_infra.dart          ← the database: imports tables/ through its barrel
│   └── app_database_infra.g.dart        ← generated
└── tables/
    ├── tables_database_infra.dart       ← barrel of tables/
    └── container/                       ← the tables
```

> [!NOTE]
>
> **Rule of the barrels**
>
> Named container → always has a barrel.
>
> Generic         → NEVER has a barrel. It uses that of the container that holds it.
>
> The rule is deterministic: it does not depend on how many children the container has.
>
> This way there is no churn as it grows and the imports remain stable.

### 3.3.3 Which barrel to go in by

**Each barrel re-exports what is public in its children, so the barrel of a container already gives everything public inside it, however deep it is.** That is why, to use something of another container, you do not go down to it: you go in by the first barrel that gives it.

An example. The tasks injection, in **interface/shared/injections/**, needs the tasks service use, which lives in **core/uses/services/tasks/**:

![From interface/ only core.dart is imported, and each barrel re-exports its child's until the tasks service use is reached](diagrams/barrel-entry.svg)

- `core.dart` re-exports `uses_core.dart`;
- `uses_core.dart` re-exports `services_uses.dart`;
- `services_uses.dart` re-exports `tasks_service_use.dart`.

So the injection imports only `core.dart`, and it already has `TasksServiceUse`.

**Which is "the first one that gives it"?** That of the highest container that holds what is imported and does not hold the importer. From **interface/**, `core.dart`. But a service use, which is inside **core/**, does not go in by `core.dart`, because **core/** holds it too. If it needs the tasks service rule, it goes in by `rules_core.dart`, the barrel of the child of **core/** that leads to what it is looking for.

What is in the same container as the importer, or in a container that holds it, is imported directly. What is in a `container/` is only reached from the container that holds it (§3.2).

**Why.** This way each container has **a single door to the outside**: its inside can be rearranged without touching whoever uses it, and whoever reads an import knows which container it depends on. Going in by a deeper barrel goes through a barrel, but depends on the inside of another container.

**If the barrel that applies does not give what is sought, it cannot be used from there.** You do not go in by a deeper barrel or by the file. What a barrel does not export is the inside of its container: it is not public, or it is not for whoever is looking for it. It can happen for three reasons:

- **It should be public and its export is missing**: it is added to its barrel.
- **The file is not in its place**: it is moved to where it belongs.
- **It is internal to its container**: it is not used from outside. Whoever needs it uses what the container does expose.

**A part does not import the barrel that contains it**: the barrel imports the part, and each one would depend on the other. That is why a type a part needs is not written in that barrel: it goes to its own file, in the `container/` if there already is one, or in a named container.

The rule holds in all the code of the project, in the three layers (§4.1), with no exception by technology or by environment. The tests are outside (§8.2), and an architecture test watches it (§8.4).

> [!NOTE]
>
> **Where to go in**
>
> By the barrel of the highest container that holds what is imported and does not hold the importer.
>
> What is in the container itself, or in one that holds it, is imported directly.

## 3.4 The fixed form

Every Kitsune project has the same fixed form (R1). It is the only thing Kitsune names for the project:

```text
lib/
├── configs/                  ← layer: its structures hang directly from it
├── core/                     ← layer
│   ├── rules/                ← the abstractions of the domain
│   │   ├── consumers/        ← fixed structures of rules/
│   │   ├── data/
│   │   ├── policies/
│   │   ├── responses/        ← with its two fixed files: responses_rules and failures/ (§4.3)
│   │   └── services/
│   ├── uses/                 ← their implementations
│   │   ├── adapters/         ← fixed structures of uses/
│   │   ├── origins/
│   │   └── services/
│   └── infra/                ← the access to resources: one structure per resource, the project's
└── interface/                ← layer
    ├── injections/           ← the connection with core/ (§4.4): here, or in the container for what is global
    └── …                     ← its containers, the project's
```

**What is fixed is not renamed and not removed.** The root has exactly the three layers; **core/**, **rules/**, **uses/** and **infra/**; **rules/** and **uses/**, their structures: nothing is added at their level. In **responses/** the Base also fixes the files of the universal response and of the failure taxonomy, with their classes: they are the same in every project, so it names them too (§4.3, R1).

**The barrels of what is fixed are fixed too.** Each container of the fixed form has its barrel (R8), and since the container is the same in every project, so is the name of the barrel: the Base fixes it. **The name is fixed, not the extension**, which is the language's (`core.dart` in Dart, `core.ts` in TypeScript):

| Fixed container | Its barrel |
|---|---|
| `configs/` | `configs` |
| `core/` | `core` |
| `core/rules/` | `rules_core` |
| `core/uses/` | `uses_core` |
| `core/infra/` | `infra_core` |
| `core/rules/consumers/`, `data/`, `policies/`, `responses/`, `services/` | `consumers_rules`, `data_rules`, `policies_rules`, `responses_rules`, `services_rules` |
| `core/rules/responses/failures/` | `failures_responses_rules` |
| `core/uses/adapters/`, `origins/`, `services/` | `adapters_uses`, `origins_uses`, `services_uses` |
| `interface/` | `interface` |
| `interface/injections/` or `interface/<global>/injections/` | `injections_interface` or `injections_<global>`, for example `injections_shared` |

The barrels of what the project creates (its domains, the structures of **infra/** and of **configs/**, and everything in **interface/** outside **injections/**) are named with the usual rule (R11, §6.2). **interface/** always has **a single injections/ container**, at the global level: directly in **interface/**, or directly in the container where the project gathers what is global, for example `interface/shared/injections/`. Never inside another container. What the project does choose: the structures of **infra/** and of **configs/**, the containers of **interface/** and everything in them, and which of the two global places **injections/** takes.

> [!NOTE]
>
> **The form of Kitsune, in short**
>
> Two types of container: named, and the generic one, container/.
>
> The fixed form: three layers; in core/, rules/, uses/ and infra/; in rules/ and uses/, their structures; in interface/, a single injections/, at the global level.
>
> In core/ and configs/, the domains hang from each structure.
>
> In interface/, the project nests as it needs, and follows the same rules.
>
> container/ is the last level and only exists with two or more real files.
