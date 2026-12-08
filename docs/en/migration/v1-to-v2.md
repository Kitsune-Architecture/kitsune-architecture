---
source_hash: 73d9ed76c45333f4c015490b66da2436451f0dfd1a29990d3914ba9dd3987454
title: Migration guide v1 → v2
spec: none
---
# Migration guide v1 → v2

**English** · [Español](../../es/migration/v1-to-v2.md)

This guide explains what changes between Kitsune Architecture v1 and v2, why, and how to update an
existing project. Changes marked **BREAKING** break the structure or naming of a v1 project: they
must be applied for a project to claim v2 conformance.

> Source of truth: `docs/base/es/kitsune_architecture_documentation_es_v2.docx`. In case of any
> discrepancy, the document wins.

## Summary of changes

| # | Change | Breaking? |
|---|---|---|
| 1 | `core/rules/response/` (singular) → `core/rules/responses/` (plural) | **BREAKING** |
| 2 | Typed failures: new taxonomy in `responses/failures/` | **BREAKING** |
| 3 | Barrel **always**, except the Generic container (was: only with multiple children) | **BREAKING** |
| 4 | Infra barrels pluralized (`_infras.dart`) and full name chain | **BREAKING** |
| 5 | `Unit` for operations with no payload | Additive |
| 6 | `.resolve(onSuccess:, onFailure:)` as the only consumption form | **BREAKING** |
| 7 | Domain singular/plural unified (`note/` → `notes/`) | **BREAKING** |
| 8 | New concepts: error boundary, origin/adapter, presenters, `shared/logic/`, real time, atomicity, reference by ID | Additive |

## 1. `rules/response/` → `rules/responses/` (BREAKING)

The response structure is pluralized to align with the other `core/rules/` structures (`data/`,
`services/`, `consumers/`). It stops being a single file: `responses/` now holds the base algebraic
type **and** the failure taxonomy, organized with Kitsune's container mechanisms (a composite
barrel that exposes the base response and re-exports the sub-containers).

Migration: rename the folder and file (`response_rule.dart` → a `responses/` structure with its
composite barrel). On Windows with `core.ignorecase=true`, use `git mv` so the rename is recorded.

## 2. Typed failures (BREAKING)

A failure stops being a text message and becomes a **type**. The base taxonomy lives in
`responses/failures/` with five global cases:

- `not_found_` — not found
- `validation_` — validation
- `conflict_` — conflict
- `unauthorized_` — unauthorized
- `infrastructure_failures_response_rule.dart` — infrastructure error

`FailureResponseRule` wraps one of these types. This lets `interface/` decide presentation by the
failure **type**, exhaustively, instead of comparing fragile text strings. Base failures are global
and not split by domain; a domain may define its own specific failures when needed, and in that
case they live next to the domain.

## 3. Barrel always (BREAKING)

In v1 a barrel was emitted only if the container had multiple children. In v2 **every container has
a barrel file, always**, except the Generic container (`container/`), which never has one: its
files are re-exported from the parent's barrel.

Important nuance (composite barrel): the barrel always existing does not mean it is always a
separate file. When a Domain (or a Name) has **a single real file**, that same file **is** its
barrel, a *composite barrel*: it is at once the element and the public access point, and the parent
Structure's barrel exports it directly. The **separate** barrel (a normal barrel that only
re-exports) appears only when there are **several real files**, grouped in a `container/`. Generated
files (`*.g.dart`) are invisible: they do not count when deciding whether there is one real file or
several.

Migration: check that every container exposes a barrel, but without creating redundant separate
barrels. A single-file Domain such as `notes_data_rule.dart` does not need a separate
`notes_data_rules.dart`: the file itself is the composite barrel and the `data/` Structure exports
it. The separate barrel is created only when the Domain has a `container/` with two or more real
files. Applies to every `core` structure: `data/`, `services/`, `consumers/`, `origins/`,
`adapters/`.

## 4. Infra naming (BREAKING)

`infra/` barrels and files are pluralized and complete the positional chain:

| v1 | v2 |
|---|---|
| `database_infra.dart` | `database_infras.dart` |
| `app_database.dart` | `app_database_infra.dart` (+ barrel) |
| `tables_database.dart` | `tables_database_infras.dart` |

## 5. `Unit` for operations with no payload (additive)

`Unit` replaces `void` / `Future<void>` as the payload type when an operation returns nothing
(delete, update without return). Used as `ResponseRule<Unit>`.

## 6. `.resolve(onSuccess:, onFailure:)` (BREAKING)

This is the **only** authorized way to consume a `ResponseRule<T>`. Native language pattern
matching is replaced by `.resolve()` with the two named parameters, so consumption stays uniform
across the codebase.

## 7. Domain singular/plural unified (BREAKING)

Domains are unified to plural to remove inconsistencies like `core/**/note/` versus `logic/notes/`.
Unifying to `notes/` drags the type rename: `NoteDataRule` → `NotesDataRule`.

## 8. New v2 concepts (additive)

These don't break v1, but they are part of the v2 spec and are worth adopting:

- **Error boundary.** Error handling has a single, explicit boundary: `infra/` throws exceptions,
  `uses/` (mainly the service use) catches and translates them into a typed failure, and nothing
  crosses above. `interface/` never receives an exception from core, always the universal response.
- **Origin as boundary DTO, adapter as firewall.** The origin may know its source's format;
  agnosticism is guaranteed from the adapter upward. The service use builds the origin from
  `infra/`'s raw data and passes it to the adapter. The adapter is conditional: it only appears
  when the result is a business entity.
- **`presenters/` and output serialization.** Input and output are symmetric: the origin reads the
  source in `core/uses/`, the presenter delivers to the client in `interface/`, and the data rule
  is the agnostic pivot in the middle.
- **`shared/logic/`.** Coordinates consumers and, in frontend, holds presentation state. Exists at
  two scopes: global in `shared/` and local to a page or layout.
- **Real time / continuous operation.** An operation may deliver a stream of `ResponseRule<T>` over
  time, not just a single result.
- **Atomicity and transactions.** Atomicity is a method on a service use, never a coordination in
  `logic/`. The transaction lives in `infra/`; the service use controls the boundary. If the
  operation crosses resources with no common transaction, **compensation** is used.
- **Reference by identifier and shared kernel.** A data rule references entities of other domains by
  their identifier and never embeds their data rule. Truly cross-cutting value objects live in a
  bounded shared kernel inside `rules/data/`.

## Suggested procedure

1. Migrate `hello_flow` first (the smallest example); ideally regenerate the skeleton with the
   generator already updated to v2.
2. Apply the BREAKING changes in order: folder/file renames (1, 4, 7) with `git mv`, then missing
   barrels (3), then response and failures (2, 6).
3. Incorporate the additive concepts where they apply (8).
4. Verify: clean `flutter analyze` and generator-produced structure == migrated example structure.
</content>
