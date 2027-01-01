---
source_hash: 6a747242c4e71d8467c9413d76de913dc129ce7cfcb9ab959be2ff5226b882c8
title: "Adopting Kitsune in an existing project"
spec: "3.0"
---
# Adopting Kitsune in an existing project

**For a project that already has code and does not follow Kitsune**: how it is brought into the architecture without stopping it. **It is not normative**: it adds no rules, and where it cites one, the rule is in the [Base](../spec/index.md). It is what worked in real projects, written so the next one does not have to find it out.

**A new project does not need this guide**: it is born with the [Base](../spec/index.md), its `kitsune.json` and, if its interface has screens, the recommended form [Kitsune for screens](../implementations/screens/index.md), with the tutorial of its technology, if there is one, and [the Kitsune agent](../agents/agent/index.md), which is one for any technology. **A project that already follows Kitsune and changes version** has its migration guide: [from 2.0 to 3.0](../migration/v2.0-to-v3.0.md) or [from 1.0 to 3.0](../migration/v1.0-to-v3.0.md).

**The idea in one line**: not everything is moved at once, but **not "little by little", without more, either**, because a list that waits for someone to touch each file does not move. **The architecture tests say what is missing, the list of exceptions of `kitsune.json` declares it and a piece of work of its own empties it.** The steps, in order:

1. [What is decided before moving anything](#1-what-is-decided-before-moving-anything): the version, the `kitsune.json` and the project's document.
2. [The domains of the code that already exists](#2-the-domains-of-the-code-that-already-exists).
3. [The three layers and the map of interface/](#3-the-three-layers-and-the-map-of-interface), next to the old code.
4. [The tests, with the list full](#4-the-tests-with-the-list-full).
5. [Emptying the list by blocks](#5-emptying-the-list-by-blocks).

## 1. What is decided before moving anything

### 1.1 The version, in kitsune.json

**Every Kitsune project has its `kitsune.json`**, at the root of the project, outside the code folder ([§8.5](../spec/08-testing.md#85-the-map-of-interface)). It is the first thing created, because it is where the project says it follows Kitsune and **which version of the Base** (`base`). **If it follows a recommended form**, like Kitsune for screens, the note of `interface` says so, with its version. The tests of another version say it and check nothing, so nobody has to guess it. **In Dart**, Kitsune's tool learns the map of a project that already complies with the Base (`learn`) and lists what is left to declare; while it does not comply, the map is written by hand. **The current version is adopted**, whole: one does not start with an earlier one to migrate later.

### 1.2 A single source of truth

**The specification is not copied into the project.** A summary of an external specification grows old as soon as a new version comes out, and the team ends up reading as true something that stopped being so. If someone needs to know what a container is or how a barrel works, they go to the Base.

**What the project declares so that the tests know it goes in its `kitsune.json`**, each declaration with its reason ([§8.5](../spec/08-testing.md#85-the-map-of-interface)):

- **the map of interface/**: what each container is, what it holds and what it is for;
- **the lists of [§8.4](../spec/08-testing.md#84-architecture-tests)**: the layer of each outside package, the *shared kernel*, the coordinating consumers and the atomic cases, the receipts, the inventory of the data rules and the exceptions;
- **the open cases** ([§1.4.1](../spec/01-introduction.md#141-a-case-the-base-does-not-cover)): what no rule covers and how the project solved it.

**What does not fit there is written by the project in a short document of its own**:

- **its domains**, with what each one groups and why it is separate, which is what the Base leaves to the team;
- and, while the adoption lasts, **the blocks still to do**, in order.

## 2. The domains of the code that already exists

> **Base**: [the domain](../spec/03-containers.md#323-three-words-for-the-role-of-a-container) and [the types shared between domains](../spec/05-data-flow.md#510-types-shared-between-domains).

**The domains are the first work**, because everything else is split by them: a `tasks` domain appears in `core/rules/data/tasks/`, in `core/rules/services/tasks/`, in `core/uses/adapters/tasks/`, and so on with the rest. They are **the level of core/ the team defines freely**, and the only one with business meaning.

**Something is a domain if it has a life cycle of its own** (it is created, changes and disappears on its own) **and contracts of its own**. In a project that already exists, the clues are in the product's specification, in what is already described apart with its own rules, and in what the source already keeps separately: a table, a collection, a resource of the API. **The split the old code has is not a clue**: it may be split by screens or by technical layers.

**Not everything that has a name in the product is a domain.** Creating one with no state of its own is inventing structure where there is none:

- **A derived service without data of its own** (an index calculated on opening, some statistics that come from another record, the links inside a text) **lives in the domain of what it queries**.
- **A frame of the interface** (a sidebar, a panel) is not a domain: it is interface. **What that frame remembers** (which groups are folded) is state of the session, and lives in the domain that stores it.
- **The presentation of other domains' events**, like notifications that show what happened in other domains, is not one either.

**For granularity, two criteria**:

- **What is too coupled to be separated goes whole**, even if it is large. If it grows, it is subdivided **inside**, with sub-domains or groupings ([R5](../spec/07-rules.md#r5)), not by splitting it into sibling domains. **A service that grows is divided into other services of the same domain**, each one with its contract ([§2.3.1](../spec/02-principles.md#231-fixed-structure-of-the-service-use)).
- **What is really distinct goes separately**, even if the domains come out small. Reference by id makes that cheap.

**What several domains use equally** (the stored form of a date, how an identifier is minted) does not stay inside one of them: it is its own domain, declared as a *shared kernel* with the criteria of [§5.10](../spec/05-data-flow.md#510-types-shared-between-domains). **It only has data rules and policies** ([R50](../spec/07-rules.md#r50)): if it needs an operation, it is a normal domain. In old code it is often in a folder of utilities.

**The result is a table in the project's document**, with each domain, what it groups and why it is separate. **The decisions that were hard are written down, with their reason**, so that nobody redoes them from scratch:

| Domain | What it groups | Notes |
|---|---|---|
| `projects` | Creating, opening and deleting a project | |
| `tasks` | A project's to-dos | References the project by id |

## 3. The three layers and the map of interface/

**The three layers are created in the code folder** ([§4.1](../spec/04-structure.md#41-project-root)), with the fixed form ([§3.4](../spec/03-containers.md#34-the-fixed-form)): in **core/**, **rules/**, **uses/** and **infra/**, with the structures of the first two; in **interface/**, a single **injections/** container, at the global level. **Everything else is born with its first file**: a domain, a resource of **infra/**, a container of **interface/**.

**The form of interface/ is decided and written in the map** ([R3](../spec/07-rules.md#r3), [§8.5](../spec/08-testing.md#85-the-map-of-interface)). If the interface has screens, the shortest way is to follow Kitsune for screens and copy its map. **What is written is the form the project is heading to, not the one the old code has**: the map says where each thing goes, and it is what whoever adds something reads, person or agent. What the map allows and the project does not use yet is not a fault.

**The old code stays where it is**, without moving it yet. Moving it at once into the layer that looks like its own only changes its path: it still does not comply, and now it looks as if it did. **The tests will mark it, and it goes into the list** with the rest.

## 4. The tests, with the list full

1. **Add the architecture tests** of the Base ([§8.4](../spec/08-testing.md#84-architecture-tests)) and those recommended by the form it follows, if it follows one, and **run them over the code as it is**. In Dart they are not written: Kitsune's tool, [`kitsune_check_dart`](https://github.com/Kitsune-Architecture/kitsune_check_dart), brings them, and reads the code, the map and the lists of `kitsune.json`.
2. **What fails goes into the list of exceptions**, `exceptions` in `kitsune.json`, by rule and file, each group **with the block that will solve it** (`resolvedBy`). The tests pass green **with the list full**.
3. **From that moment the list cannot grow** (§8.4): a new fault turns the tests red. **What is new is born complying**, even if it lives next to the old.

**What is declared is not an exception.** A package with its layer, a domain of the kernel, a coordinating consumer with the domains it uses or an atomic case go in their own lists, because the Base allows them if they are declared. Declaring is deciding: each one carries its reason, and is reviewed like any other design decision.

## 5. Emptying the list by blocks

**The list has its own work that empties it, split into blocks**, and the project's document says which are left.

**What is mechanical goes first, and by type**: what is fixed the same way in the whole project without thinking about each case, like the names, the barrels or the form of a constructor. Also **what does not admit exceptions**, which the tool points out. The rest goes by domains.

**After that, a block is a whole domain, from the bottom up**: its data rules, its policies and its contracts in `core/rules/`, what it reads in `infra/`, its origin, its adapter and its service in `core/uses/`, its injection in **injections/**, and then the part of `interface/` that uses it. **Why this way**: the interface cannot move to Kitsune before the core it consumes, and at the end of each block **the application works** and one domain is whole. Start with the domain that depends least on the others; the *shared kernel*, first.

**In between**, each work that touches a part can take its own out of the list. But **one does not wait for that**: the blocks move on their own.

**Inside a block, first the faults that cover up others** ([§8.4](../spec/08-testing.md#84-architecture-tests)): a field that keeps the clock, or a method that receives the resource.

**An exception that no longer occurs also makes the tests fail**, so it is deleted as soon as it is solved: the list always says what is really missing. **When a rule runs out of exceptions, it watches the whole project**: any fault turns it red. **When the list is empty, the adoption is over**, and the project is a Kitsune project like any other.

**The same holds for a new rule** that comes with a version of Kitsune: it is born with the list of what does not comply with it yet, and with the work that empties it.

## 6. Deviations: none

**The list is not a deviation**: each entry has a destination and a test that stops it from growing. **What is not a way out**: inventing a layer, skipping a barrel, putting a file where it is convenient, changing the map to make the tests pass, or putting an entry in the list "just this once".

**If something of the old code does not fit, the order is this:**

1. **Check that the specification does not already cover it.** It almost always does, and what looked like a gap was not knowing the Base. For a library that clashes, [§4.5.1](../spec/04-structure.md#451-what-does-not-fit-with-kitsune) says what it breaks and what is done with it.
2. **Rethink the design** so that it fits. Most likely the problem is in how the piece was conceived, and the adoption is the moment to conceive it again.
3. **Declare it as an open case**, if it really is a gap in the specification: the project solves it without contradicting any rule, declares it in `openCases` of its `kitsune.json` and, if it wants to, sends it to Kitsune with the *Open case* template. The steps, in [§1.4.1](../spec/01-introduction.md#141-a-case-the-base-does-not-cover).

**And before saying "Kitsune does not allow this", the rule is cited.** If there is no rule to cite, it is not a prohibition: it is an open case.
