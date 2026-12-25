---
source_hash: c801a1dd8eaf0fe9e44cf78e000ba66d4448acbd931a0ced42de623a28ce696a
title: "Kitsune Architecture 3.0 · Base Documentation"
---
![Kitsune Architecture](images/cover.png)

# Kitsune Architecture

**Base Documentation** · Guide to structure, principles, and fundamental rules

Version 3.0. The previous one is [2.0](../archive/2.0/index.md).

## Table of contents

- [1. Introduction](01-introduction.md)
- [2. Architecture Principles](02-principles.md)
- [3. Containers: The central concept](03-containers.md)
- [4. Project Structure](04-structure.md)
- [5. Data Flow](05-data-flow.md)
- [6. Naming Conventions](06-naming.md)
- [7. Fundamental Rules](07-rules.md)
- [8. Testing](08-testing.md)
- [Glossary](09-glossary.md)
- [Kitsune compared to other architectures](10-other-architectures.md)

## What changes in 3.0

**The idea**: the Base fixes what has to be the same in every project and what can be checked without knowing the technology. The form of **interface/** is the project's.

- **Two types of container instead of six**: the named container and the generic one, `container/` ([§3.2](03-containers.md#32-the-two-types-of-container)). Layer, structure and domain stay as words for the role of a container, not as types, and **sub-layer goes away**: **rules/**, **uses/** and **infra/** are called by their name.
- **The fixed form** takes the place of the hierarchy: the three layers, the three containers of **core/**, the structures of **rules/** and **uses/**, and the **injections/** container of **interface/** ([§3.4](03-containers.md#34-the-fixed-form), R1). In **core/** and **configs/**, the domains hang from each structure (R2). The exception of **configs/** goes away.
- **interface/ is organized as the project needs** (R3, [§4.4](04-structure.md#44-interface)). The Base only fixes its border with **core/**: the consumers are the door, the injections create the communication, and what **interface/** never does.
- **The injections live in a single `injections/` container, at the global level**, because they are global to the whole layer: directly in **interface/** or directly in its container for what is global, like `interface/shared/injections/` ([§4.4](04-structure.md#443-injections-the-connection-point-between-interface-and-core), R1, R14). **shared/ is no longer mandatory**: the project decides where what is global to **interface/** lives.
- **The map of interface/** ([§8.5](08-testing.md#85-the-map-of-interface)): every project has a `kitsune.json`, with its published schema, which says which version of the Base it follows and writes the form of **interface/**: what each container is, what it holds and what it is for. The tests check **interface/** against it, and whoever arrives at the project, a person or an agent, knows where each thing goes. About **configs/** and **core/**, whose form the Base fixes, it only says what each container of **configs/** holds and which resource each structure of **infra/** is, the only things the project creates in them.
- **The logic** is no longer the `logic/` container: it is the piece that coordinates, and the project decides its container and its place (R34, R35).
- **Names carry every container up to the first-level one of core/ or interface/, without skipping any** (R11, R39, [§6.2](06-naming.md#62-files)), whatever its type. Nothing changes in **core/**. In **interface/**, a container that groups a type of element goes in only as the type of the element the file is (`projects_page_home`, of `home_layout`; `project_list_view_projects_home`), the rest reaches the first level (`message_component_shared`), and **no two files of interface/ have the same name** (R53, new).
- **Recommended forms are followed, not imposed** ([§4.4](04-structure.md#442-the-rest-is-the-projects)): a project that follows one copies its map and says so; the Base imposes none. Kitsune for screens is no longer a norm and becomes the recommended form for an interface with screens. A recommended form cites the rules of the Base and does not repeat them.
- **How the Base changes** ([§1.4](01-introduction.md#14-how-the-base-changes)): a published version is frozen, and an implementation never changes it.
- **The architecture tests check every rule of the containers**, R1 to R11 and R53, without asking how **interface/** is organized ([§8.4](08-testing.md#84-architecture-tests)).
- **The rules of the containers change their content** (R1 to R6) and are adjusted (R7 to R11), without changing their number.
- **The shared kernel only shares data and pure rules** ([§5.10](05-data-flow.md#510-types-shared-between-domains), R50, new): a domain of the kernel only has data rules and policies, never a service, and the list only counts in R38 and R43.
- **A service does one task or several of its domain**, and the project decides whether to split it ([§2.3](02-principles.md#231-fixed-structure-of-the-service-use)). **Splitting it is creating another service, with its contract**: the part of a service, which had no contract, goes away. Every service use implements a service rule, and only one, and a service rule can have several service uses (R33); this is checked (§8.4).
- **The one-to-one consumer belongs to one service, and exists if interface/ uses it.** The coordinating consumer joins several services, of its domain or of others (R49). **What it does when a step fails is said in [§5.8.2](05-data-flow.md#582-when-a-step-of-a-coordinator-fails)**, and the universal response gains `andThen` and `map` so that it can be carried without being built (R29).
- **Only infra/ touches an external resource** (R51, new), with its test: the list of packages marks which ones touch a resource.
- **configs/ depends on no layer** (R55, new, what [§4.2](04-structure.md#42-configs) already said), and **rules/ does not read configs/** (R31): if a rule needs a configuration value, the service passes it.
- **The atomic case between domains** uses the policies and the adapter of the other domain, never its service, and is declared (R35, [§5.9](05-data-flow.md#59-atomicity-and-transactions)); outside it, a service does not use the pieces of another domain (R43, R44, R47).
- **A service use receives nothing when it is created** (R52, new): it takes its infra/ itself, and what another service gives reaches it as a parameter of a method, through a coordinating consumer.
- **An element of infra/ can use another one of infra/ for its own resource**, through its barrel and without cycles (R16): a database that asks the files where it lives. What combines several resources for a use case still belongs to the service (R25).
- **Nothing imports the startup file** (R54, new), and that is what `main.lang` is called ([§4.1](04-structure.md#41-project-root)): "entry point" is left only for the element of interface/ that starts the flow.
- **A data rule does not carry where it was read from**, but a place that is the data itself is a field like any other (R22): they are told apart by asking whether it would still mean the same with another source.
- **What knows no technology is rules/** ([§4.3](04-structure.md#43-core)): uses/ and infra/ implement it with the project's.
- **Fixed**: a nested domain is named from the inside out, `tasks_projects_service_rule` (2.0 said `projects_tasks_service_rule`).

## To bring it into a project

[Kitsune for screens 1.0](../implementations/screens/index.md), the recommended form for an interface with screens, has its tutorials in [Flutter](../tutorials/flutter/kitsune-task-flow/index.md) and in [Jaspr](../tutorials/jaspr/kitsune-task-board/index.md).

A project that already follows Kitsune has its migration guide: [from 2.0 to 3.0](../migration/v2.0-to-v3.0.md) or [from 1.0 to 3.0](../migration/v1.0-to-v3.0.md). One that has code and does not follow it yet, the guide to [adopt Kitsune in an existing project](../guides/adopting-kitsune.md).
