---
name: kitsune
description: Kitsune Architecture, the structure of a software project in containers (core/, interface/, configs/; rules, uses, infra; domains; barrels) with numbered rules. Use it when writing, moving, reviewing or naming code in a project that follows Kitsune, or when deciding where something belongs.
metadata:
  version: "1.0"
  spec: "2.1"
---

# Kitsune Architecture

This skill does not copy the specification: it says where to read it, so it
does not go stale when a new version comes out. It is part of Kitsune with
agents 1.0, written for the spec 2.1; its `metadata` says so.

## Read first

1. **The versions the project follows**: the spec's and its
   implementation's. Its `AGENTS.md` says them, or its `pubspec.yaml`
   (`kitsune: spec: "<version>"`), or its README.
2. **The rules of that version, in one file**, generated from the
   specification:
   `https://kitsune-architecture.github.io/kitsune-architecture/en/spec/kitsune-rules.md`
   for the current one. An archived version has its own, next to it
   (`/en/archive/<version>/kitsune-rules.md`).
3. **The chapter a rule comes from** when its context matters. Every page of
   the site has its Markdown at the same path ending in `.md`, and
   `https://kitsune-architecture.github.io/kitsune-architecture/llms.txt` lists
   them all. The whole current specification, in one file: `llms-full.txt`.
4. **The project's own document**: its domains, what it declares (shared
   kernel, coordinator consumers, atomic cases) and its open cases.

## How to work

- **What the specification does not cover is asked, not decided.** Stop, ask
  whoever maintains the architecture, and write the question and the answer
  down as an open case where the project keeps them.
- **Cite the rule** (R41, §5.9) before saying Kitsune does not allow
  something. No rule to cite means an open case, not a prohibition.
- **A table of what a folder holds today is an inventory, not a rule.**
- **Business logic goes in a policy** (`core/rules/policies/`, R41), never in
  a data rule or in the interface.
- **No deviations**: no invented layer, no skipped barrel, no "just this once".
- **If the code and the specification disagree, the specification wins.**
- **In the structure, Kitsune wins** over a framework's own guides or skills.
- Before any decision: *is this element doing exactly what it should, and only
  that, in the place where it should?*

## When the technology has no implementation

The spec holds whole; it leaves only the inside of `interface/` to each
technology (§4.4). Kitsune for Flutter is the only implementation today. For
another technology, the project writes its own: `kitsune-<technology>.md`,
shaped like Kitsune for Flutter (the format of names, the sub-layers of
`interface/`, its pieces, how they navigate, where they live and how they are
named).

- **Propose each part; whoever maintains the architecture approves it.** A
  piece that is not in the document is asked, and the answer written there.
- **Remind the person, at the start and at the end of the project**, that the
  document can be sent to the Kitsune repository
  (`https://github.com/Kitsune-Architecture/kitsune-architecture`, see its
  `CONTRIBUTING.md`) as a contribution: it is reviewed, tested and
  incorporated as the implementation for that technology.

## Before calling the work finished

Run the project's **architecture tests** (in a Dart project,
`test/architecture/`). Red means not finished. **The list of exceptions only
shrinks**: never add one to make the tests pass; say so and ask. Adding an
entry to the shared kernel, the coordinators or the atomic cases is a design
decision: propose it, with its reason, and ask.

More: `https://kitsune-architecture.github.io/kitsune-architecture/en/agents/`.
