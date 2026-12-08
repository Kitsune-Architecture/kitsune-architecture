---
source_hash: d204db909c4d215a628e04a68e74f3de5640a3122b2dcb7e9595a7c1584430ce
title: "3. Containers: The central concept"
---
# 3. Containers: The central concept

In Kitsune, a container is any project folder that has a defined type, a fixed position in the hierarchy, and its own rules that govern its content. Every element of the system, from the root layer to the terminal file, lives inside a container.

This conceptual uniformity is what makes Kitsune predictable: there is no special category for 'layers' nor a different one for 'modules'. There is a single concept, the container, which is instantiated in six distinct types.

## 3.1 Why everything is a container

The decision to treat everything as a container is not cosmetic; it has fundamental practical consequences.

First, it removes ambiguity. In traditional architectures, there is a distinction between 'modules', 'layers', 'packages', 'domains', and 'utility folders'. Each has different implicit rules, and those rules are hard to communicate and maintain. In Kitsune, there is a single question: what type of container is this? The answer determines everything else.

Second, it makes the architecture conceptually scalable. It does not matter whether the system has 5 domains or 500: the same six container types apply. There are no new categories to learn when the system grows.

Third, it lets tools and code reviews validate the architecture objectively. A linter that understands Kitsune can verify that no Domain lives directly inside a Layer, that every container/ is named exactly that, that no barrel imports from outside its parent container.

## 3.2 The six container types

Kitsune defines exactly six container types. Each has a name, a fixed position in the hierarchy, its own rules, and a clear purpose.

### Layer

The highest level of the hierarchy. Layers divide the system into global responsibilities: configuration, central logic, and interface. They are fixed, predefined by Kitsune, and new ones cannot be created, modified, removed, or merged.

Predefined layers: configs/, core/, and interface/

- They can only exist at the project root.
- Each Kitsune project has exactly these three layers, no more, no less.
- They always have their own barrel file.
- core/ and interface/ contain Sub-layers; configs/ contains Structures directly (R2).

### Sub-layer

The second level of the hierarchy. Sub-layers divide a layer into well-differentiated zones of responsibility. They exist in two layers: in core/ they separate the domain contracts, the concrete implementations, and infrastructure access; in interface/ they separate the different forms of interaction with the outside according to the type of project.

**configs/ has no sub-layers.** A sub-layer exists to separate distinct zones of responsibility within a layer, and configs/ has only one: the global technical configuration that the rest of the system reads. There are no contracts versus implementations in it, nor different forms of interaction with the outside, so a sub-layer would be a level with nothing to separate. That is why its containers are directly of the Structure type: constants/, environments/, loggers/ (R2, §4.2).

**Predefined sub-layers in core/: rules/, uses/, and infra/**

Examples in interface/ frontend: app/, shared/, pages/, layouts/

Examples in interface/ backend: http/, cli/, events/, shared/

- They can only exist inside the core/ and interface/ layers.
- In core/ the sub-layers are fixed and predefined by Kitsune: rules/, uses/, and infra/ never change regardless of the technology. In interface/ Kitsune defines base sub-layers according to the type of project, but these may vary depending on the framework or platform used.
- They always have their own barrel file.
- They can contain Structure and Domain containers.

### Structure

The third level of the hierarchy. Structure containers group elements according to their technical responsibility within the system. They are the containers that define what kind of thing lives in each place: services, adapters, origins, components, routes, etc.

**Predefined structures in core/rules/: services/, data/, consumers/, responses/**

**Predefined structures in core/uses/: services/, origins/, adapters/**

Examples in core/infra/: database/, secure_storage/ (in infra/ these structures are created according to project need)

Examples in interface/shared/: injections/, components/, extensions/, logic/

Examples in interface/http/: routes/, handlers/, middlewares/

- In core/ the structures are fixed and predefined by Kitsune for each sub-layer.
- In core/infra/, configs/, and interface/ the structures vary according to the needs of the project and the technology used.
- Arbitrary structures are not created; each one has a defined purpose.
- They always have their own barrel file, regardless of how many children they have.
- They can contain Domain, Name, or Generic containers.

### Domain

The fourth level of the hierarchy. Domain containers represent functional concepts of the system: business areas, entities, or features. They are the only containers that the development team creates freely according to the needs of the project.

Examples: auth/, tasks/, payments/, users/, products/, notifications/

- Its name is always a functional concept, not a technical one.
- They can only exist inside Structure containers or other Domains.
- They represent a single functional concept; they do not mix distinct domains.
- They always have their own barrel file, regardless of how many children they have.
- They can contain Name or Generic containers, and other Domains if the domain has sub-domains.

### Name

The fifth level of the hierarchy. Name containers group elements of the same type or category within a Domain container, when the number of elements justifies the subdivision.

Examples: buttons/, fields/, overlays/, cards/

Both are folders that live inside a Domain, so an explicit criterion is helpful. Look at what kind of word the name is: if it is a business concept, a noun of the domain language, it is a sub-Domain; if it describes a category or a type of elements, it is a Name container. Thus, oauth/ inside auth/ is a sub-Domain, whereas buttons/, fields/, or providers/ are Name containers.

The distinction is not cosmetic: it determines what can live inside. A Name container can only contain a Generic, whereas a Domain can contain Name, Generic, or sub-Domains.

- They are created when a container has too many elements of different nature and it makes sense to group them by category.
- Its name describes the type or category of elements it contains.
- They always have their own barrel file, regardless of how many children they have.
- They can contain Generic containers.

> [!TIP]
>
> **When to use Name instead of going directly to Generic?**
>
> If the elements can grow and it makes sense to separate them by category → use Name.
>
> If the elements are few, simple, and will not grow by categories → use Generic directly.
>
> Example: components/ with 3 buttons → container/ (Generic).
>
> Example: components/ with 15 elements among buttons, fields, and overlays → buttons/, fields/, overlays/ (Name).

> [!TIP]
>
> **Name or sub-Domain? How to tell them apart**
>
> If the name is a business concept → sub-Domain.
>
> If the name describes a category or type of elements → Name.
>
> Example: oauth/ inside auth/ → sub-Domain (business concept).
>
> Example: buttons/, fields/, providers/ → Name (category of elements).
>
> It matters because it determines what it can contain: a Name only admits a Generic,
>
> whereas a Domain admits Name, Generic, or sub-Domains.

### Generic

The terminal level of the hierarchy. The generic container indicates that the organization ends at that point: the files that live inside it are not subdivided further. It is an explicit structural decision, not a convenience folder.

By convention, the generic container is always named container/

- It does not have its own barrel file; its elements are exposed through the parent container's barrel.
- It is created only when there is more than one real file to group. If there is a single real file, it goes directly in the parent container.
- Generated files (.g.dart, .freezed.dart, etc.) are invisible: they do not count for this decision.
- It is not subdivided internally under any circumstances.

> [!WARNING]
>
> **Critical rule of the Generic container**
>
> container/ has no barrel of its own.
>
> Its files are imported from the parent container's barrel.
>
> It only exists when there is more than one real file. Generated files are invisible.

## 3.3 Barrel files: the exposure rule

A barrel file is the only authorized access point to a container's content. No file living inside a container may be imported directly from outside without going through its barrel file.

This rule is what makes real encapsulation possible in Kitsune. Without barrel files, any part of the system could directly access any internal file of any container, destroying the structural boundaries that Kitsune defines.

### Naming of the barrel file

The name of the barrel file follows the positional rule: specific → general, like the rest of the system's files. It uses the container name as the first segment and, after it, **always the full chain of the domains that contain it**, skipping none, closed by the structure and the sub-layer (R11, §6.2). Context is not added only when there is ambiguity: a name that is short today because there is no other like it forces a rename the day a homonym appears, and with it everything that imports it. With the full chain from the start, the name is the same on the first day and the last.

```text
core/                    →  core.dart
core/rules/              →  rules_core.dart
rules/services/          →  services_rules.dart
services/auth/           →  auth_services_rules.dart
services/auth/oauth/     →  oauth_auth_services_rules.dart   (the full chain, always)
```

### What a barrel file exposes

- It re-exports the barrel files of the child containers that must be public.
- It directly re-exports the files of the Generic container (container/) that are public.
- It does not expose internal elements that must not be accessible from outside.

Composite barrel of a single file: when a Domain or a Name has a single real file, that file is at once the element and the public access point of the container, that is, its composite barrel. No separate barrel is created beside it. The separate barrel, a normal barrel with its container/, appears only when there are two or more real files.

**What a composite barrel does.** A composite barrel assembles its container: **it imports the parts it needs to do its job, and re-exports only what a higher level needs to reach**. It is not obliged to re-export everything it holds, nor to re-export anything.

An example with a layout: its file imports its views, its logic, and its pages to assemble itself, **and exports its pages**, because the router lives outside and has to be able to name them. **The page of a standalone screen exports nothing**, because nobody above needs its parts. Both are correct.

The difference from the normal barrel, then, is not that one exports and the other does not: it is that **the composite one also contains the main element of its container**, and that is why it decides what goes out and what stays inside.

**Why a folder exists with a single visible file.** Generated files **do not count for Kitsune**: they do not create a `container/`, do not get a barrel, and are not edited. **But they exist on disk.** One folder per element (`logic/auth/auth_logic.*`) is what keeps things in order when its generated file lives beside it. It is not an exception: it is the reason the Domain is still a folder even if it has only one file of its own.

> [!NOTE]
>
> **Rule of the barrel files**
>
> Layer            → always has a barrel file.
>
> Sub-layer        → always has a barrel file.
>
> Structure        → always has a barrel file.
>
> Domain           → always has a barrel file.
>
> Name             → always has a barrel file.
>
> Generic          → NEVER has a barrel. It uses the parent container's.
>
> The rule is deterministic: it does not depend on how many children the container has.
>
> This way there is no churn as it grows and the imports remain stable.

## 3.4 Hierarchy and recursion

Containers in Kitsune follow a strict hierarchy. Each container type can only exist inside the types that correspond to its position:

```text
Layer → Sub-layer → Structure → Domain → Name → Generic
```

Levels cannot be skipped. A Domain cannot live directly inside a Layer. A Generic cannot live directly inside a Sub-layer. The only exception is that configs/ goes directly to Structure, with no intermediate Sub-layer.

The only recursion allowed is that of the Domain: a Domain may contain sub-Domains when the business justifies it. This makes it possible to model complex domains with functional sub-areas without breaking the hierarchy.

> [!NOTE]
>
> **Container hierarchy, position rules**
>
> Layer       → only at the project root.
>
> Sub-layer   → only inside core/ and interface/.
>
> Structure   → only inside Sub-layers or configs/ (directly).
>
> Domain      → only inside Structures or other Domains.
>
> Name        → only inside Domains.
>
> Generic     → only inside Domains or Names.
