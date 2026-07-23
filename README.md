# Kitsune Architecture

**English** · [Español](README.es.md)

**Kitsune** is a **structural architecture** for software projects. It defines precisely **where** each kind of code lives, **what** it may do, and **how** containers relate to each other, **independently of language, framework, or platform**.

Kitsune is **not** a framework (it does not dictate runtime execution), **not** a library (it does not ship technical utilities), and **not** a disposable template. It is a set of **mandatory** organizational rules meant to keep a codebase coherent from the first commit through years of growth.

For the full specification, glossary, and exhaustive rule numbering, see the official **Kitsune Architecture** base documentation (e.g. *Kitsune Architecture Documentation v1.0*). This README is a consolidated English overview aligned with that document.

## 1. Problem statement

Projects usually start tidy; as domains, people, and requirements grow, structure erodes without hard rules.

Typical symptoms:

- Business logic mixed with presentation.
- Cross-dependencies that should stay independent.
- Folders created for convenience instead of by rule.
- Inconsistent conventions inside one team.
- Expensive refactors whenever the system must scale.

Kitsune addresses this by fixing **container types**, **layering**, **barrel-based encapsulation**, and **one-way data flow** so onboarding and change stay predictable.

## 2. Mandatory structure

Kitsune is **not** an optional style guide. A project that claims Kitsune must comply with:

- The **container hierarchy** and placement rules.
- **Naming** conventions (folders, files, barrels, types, members).
- **Dependency** and **data-flow** rules between layers and core elements.

Flexibility exists only **inside** the boundaries Kitsune defines (e.g. more domains, splitting large containers, adapting `interface/` to the stack). No extension may break the hierarchy or fundamental rules.

## 3. The three layers (project root)

At the application source root (e.g. `lib/` in many stacks), **exactly three** layer folders exist with no extras, renames, or merges:

| Layer | Responsibility |
| ----- | ---------------- |
| **`configs/`** | Global **technical** configuration: constants, environments, loggers, etc. No business logic. Unlike `core/` and `interface/`, `configs/` has **no sub-layer**: it goes **Structure → Domain → …** directly. |
| **`core/`** | **Domain core**: contracts (`rules/`), concrete implementations (`uses/`), and **infrastructure** access (`infra/`). Same shape for **frontend and backend**; it must not depend on UI or transport details. |
| **`interface/`** | **Inward/outward boundary**: how users or external systems interact with the system. Structure **varies by technology**, but **`shared/`** (with **injections**) is invariant. **No business logic** here, only orchestration and presentation. |

Only these three folders plus the **main entry file** (and files a framework **requires** beside them) belong at that root. No loose logic or domain files outside the layers.

## 4. Principles

### 4.1 Responsibility and contract (SOLID as structure)

SOLID is applied **structurally** to containers, layers, services, and contracts, not only to classes.

| Principle | In Kitsune |
| --------- | ---------- |
| **SRP** | Each container, file, and primary type has **one** clear responsibility (e.g. one service capability, one adapter role, one consumer orchestration, barrels only re-export). |
| **OCP** | Extend with **new** containers, domains, and implementations; **contracts** in `rules/` stay stable while `uses/` grows. |
| **LSP** | Concrete **service uses** can be swapped if they honor the **service rule**. |
| **ISP** | **Service rules** stay small and specific, with no fat interfaces. |
| **DIP** | **`interface/` → `core/`** only. **`interface/`** depends on **`rules/`**, not on **`uses/`**. Consumers depend on **service rules**, not service uses. Inside **`core/`**: **`uses/` → `rules/`** and **`uses/` → `infra/`** (not the reverse). |

### 4.2 Structural principles specific to Kitsune

- **Everything is a container:** layers, sub-layers, structures, domains, and folders are the **same idea** with different **types** and **positions**.
- **Strict hierarchy:** order **Layer → Sub-layer → Structure → Domain → Name → Generic** (see §5).
- **Encapsulation via barrel files:** external code reaches a container only through its **authorized barrel** (except the generic container).
- **High cohesion, low coupling:** each container groups related material; cross-container links go through **barrels** and **contracts**.
- **Separation of concerns:** infrastructure, domain, and presentation are separated **by design**.

### 4.3 Operational and evolution principles

- **Predictable skeleton from day one:** same container **kinds** for a tiny app and a large system; only **instances** multiply.
- **Controlled growth:** growth happens **inside** containers (domains, uses, UI pieces), not by inventing ad hoc top-level shapes.
- **Technology independence:** the **pattern** is the same for Flutter, Node, Go, etc.; Kitsune defines **organization**, not implementation details.

## 5. Containers: central concept

A **container** is any folder with a **defined type**, a **fixed place** in the hierarchy, and **rules** for its contents. **Everything** in the tree lives inside a container.

### 5.1 The six container types

| Type | Role |
| ---- | ---- |
| **Layer** | Top level: only **`configs/`**, **`core/`**, **`interface/`**. Fixed names; always have a **layer barrel**. May hold **Sub-layer** and **Structure** (with **`configs/`** skipping Sub-layer). |
| **Sub-layer** | Splits a layer into zones. **`core/`**: fixed **`rules/`**, **`uses/`**, **`infra/`**. **`interface/`**: depends on stack (e.g. `app/`, `shared/`, `pages/`, `layouts/` for UI; `http/`, `cli/`, `events/`, `shared/` for backend examples). Always has a **sub-layer barrel**. |
| **Structure** | Groups by **technical role** (services, adapters, routes, etc.). Names are **fixed** under `core/rules` and `core/uses`; under `infra/`, `configs/`, and `interface/` they follow **project need**. Barrel **only if** multiple **real** direct children (generated files do not count; see **invisibility rule** below). |
| **Domain** | **Functional** area (`auth/`, `tasks/`, …), **team-defined**, functional names, never technical. May nest **sub-domains** when the business justifies it. Barrel only if multiple real direct children. |
| **Name** | Subdivision inside a domain when many items of **different categories** exist (e.g. `buttons/`, `fields/`). Barrel only if multiple real direct children. Holds **Generic** containers. |
| **Generic** | Terminal folder: always named **`container/`**. **No** barrel; the parent barrel re-exports. Created only when **more than one real source file** must be grouped; a single real file sits directly in the parent. **Never** subdivided further. |

**Invisibility rule:** generated artifacts (e.g. `*.g.dart`, `*.freezed.dart`, mocks) are **ignored** for “how many children?” and for whether **`container/`** or a parent barrel is needed.

### 5.2 Barrel files

A **barrel** is the **only** authorized public entry to a container’s contents. **Nothing** inside a container may be imported from outside **except** through its barrel (then through the parent chain).

| Container kind | Barrel |
| -------------- | ------ |
| Layer, Sub-layer | **Always** |
| Structure, Domain, Name | **If** multiple real direct children |
| **Generic (`container/`)** | **Never**; the parent barrel exports its files |

Barrel **names** follow the same **positional** rule as files: **specific → general**, using **exact** folder names until the name is **unique** in the project (e.g. `core.dart`, `rules_core.dart`, `tasks_services_rules.dart`).

**Composite barrels:** some barrels also hold **primary** code (e.g. root app widget, main router). Positional naming still applies.

### 5.3 Hierarchy and recursion

Default chain:

**Layer → Sub-layer → Structure → Domain → Name → Generic**

**Exceptions:**

- **`configs/`**: **Layer → Structure** (no sub-layer).
- **Domain recursion:** a **Domain** may contain another **Domain** for real sub-areas (e.g. `auth/oauth/google/`).

You **must not** skip levels (e.g. no Domain directly under Layer except via the allowed paths above).

## 6. `core/` in detail

### 6.1 `core/rules/`: abstractions

Pure contracts and domain shapes; **no** framework or implementation imports.

Fixed **structures** under `rules/`:

| Structure | Responsibility |
| --------- | ---------------- |
| **`responses/`** | Single **algebraic result** type for the whole system (success, failure, optional **Unit** for no payload). **One** logical module, not split per domain. |
| **`data/`** | **Data rules**: clean domain models (private constructors, factories, `copyWith`-style APIs as appropriate). |
| **`services/`** | **Service rules**: abstract service contracts. |
| **`consumers/`** | **Consumer rules**: public façade toward **`interface/`**; depend on **service rules**, receive implementations via **injection**. |

### 6.2 `core/uses/`: implementations

Everything here **depends on** `rules/`, never the opposite.

| Structure | Responsibility |
| --------- | ---------------- |
| **`services/`** | **Service uses**: orchestrate **infra → origin → adapter → response**; return the universal **`ApiResponseRule<T>`** (or your stack’s equivalent name); **do not** leak raw exceptions outward; map failures into the failure branch. |
| **`origins/`** | **Origin uses**: hold **raw** data as returned from **`infra/`**, untransformed. |
| **`adapters/`** | **Adapter uses**: **only** transform **origin ↔ data rule** (both directions when needed). No infra access, no business decisions. |

### 6.3 `core/infra/`: infrastructure

Direct access to external systems (DB, HTTP, secure storage, …). **Structures** are created **per external resource**. **Service uses** are the **only** core elements that talk to **infra/**. **infra/** does **not** import domain rules, services, or consumers.

## 7. `interface/` and `shared/injections/`

- **`interface/`** always includes **`shared/`**, and **`shared/`** includes **`injections/`**.
- **Injections** are the **only** place that **wires** concrete **service uses** into **consumer rules** and exposes them to the rest of **`interface/`**.
- Entry points (pages, handlers, listeners, …) **consume consumers** via that wiring; they **do not** instantiate service uses, touch origins/adapters, or call **infra/** directly.
- The **concrete** DI mechanism (constructors, service locators, framework providers, …) is **technology-specific**; **position and responsibility** are not.

## 8. Data flow (canonical chain)

End-to-end flow is **one-way** and **ordered**:

**`interface/` entry → consumer rule → service use → infra → origin use → adapter use → `ApiResponseRule<T>` (or equivalent) → back to entry**

Rules of thumb:

- No **shortcuts** (e.g. **`interface/`** must not call **service uses** or **`infra/`** directly).
- **Service uses** return the **algebraic response** type; avoid throwing through the **`core`** boundary; **catch** and map to **failure** variants.
- **`Unit`** (or equivalent) replaces “void success” for operations with **no payload**.
- Prefer **`.resolve(onSuccess: …, onFailure: …)`** (or the documented equivalent) to branch on success/failure, rather than ad hoc language pattern matching, so consumption stays consistent across the codebase.

**Frontend vs backend:** the **`core/`** chain is the same; only the **entry shape** differs (e.g. UI state vs HTTP handler).

## 9. Naming (summary)

- **Folders:** `snake_case`, **nouns**, reflect **purpose** not technology; generic folder is always **`container/`**.
- **Files and barrels:** `snake_case`, segments **specific → general**, using **exact** folder names; add segments until the name is **globally unique** without reading the full path.
- **Types:** follow the host language’s type naming; mirror the file stem (e.g. `task_service_rule` → `TaskServiceRule`).
- **One primary type per file**, except the **single** shared **response algebra** file, which intentionally groups the full algebraic type family.
- **Methods/functions:** same **positional** idea: most specific concept first, then extra context until unambiguous within scope.

## 10. Fundamental rules (checklist)

**Hierarchy**

- Fixed order: **Layer → Sub-layer → Structure → Domain → Name → Generic**; no inversions.
- **`configs/`** is the **only** layer that skips **Sub-layer**.
- **Sub-layer** never holds **Domain** directly; **Structure** sits between.
- **Structure** holds **Domains**, not loose implementation files.
- **Domain** may nest **Domain**; **Name** holds only **Generic** (`container/`).
- **`container/`** is terminal: files only, **no** subfolders.

**Barrels & visibility**

- Layers and sub-layers **always** have barrels.
- **Generic** never has its own barrel.
- Generated files are **invisible** for barrel and `container/` decisions.

**Dependencies**

- **`core/`** never imports **`interface/`**.
- **`interface/`** reaches **`core/`** through **consumer rules** only.
- **Injections** alone choose concrete **service uses**.
- Consumers depend on **service rules**, not **service uses**.
- **`infra/`** does not depend on other **`core`** concepts.

**Flow & responsibilities**

- Follow the **canonical chain**; no cycles or upward calls.
- **Data rules:** domain shape only, no infra, no business orchestration.
- **Origin uses:** raw external shape only.
- **Adapter uses:** mapping only.
- **Service uses:** orchestration and **infra** access only.
- **Consumers:** thin delegation to **service rules**.
- **Injections:** wire only, no business rules.
- **Entry points:** react to results, no domain implementation.

**Validation question (from the spec):** *Is this element doing **exactly** what belongs to it and **only** that in the **correct** place?*

## 11. Repository layout

| Path | Purpose |
| ---- | ------- |
| `tools/dart/kitsune_generator/` | **Dart** reference scaffold: folders, barrels, and slots for a Dart/Flutter-style package tree. |
| `CONTRIBUTING.md` | How to contribute. |
| `CHANGELOG.md` | Release notes. |
| `LICENSE.md` | Apache 2.0. |

## 12. Scaffolding by language

Use the **official Kitsune generator for your stack** so names and layout stay aligned with this architecture.

**This repository currently ships a generator for Dart** under `tools/dart/kitsune_generator/`. Other languages may add `tools/<language>/…` over time. Install steps, CLI flags, and examples live in **that tool’s README**, not here.

## License

See `LICENSE.md`. AGPL-3.0
