---
name: kitsune
description: Kitsune Architecture, the structure of a software project in containers (core/, interface/, configs/; rules, uses, infra; domains; barrels) with numbered rules. Use it when writing, moving, reviewing or naming code in a project that follows Kitsune, or when deciding where something belongs.
metadata:
  version: "0.1"
  spec: "3.0"
---

# Kitsune Architecture

This skill does not copy the specification: it says where to read it, so it
does not go stale when a new version comes out. It is part of Kitsune with
agents 0.1, in alpha, written for the spec 3.0; its `metadata` says so.

## Read first

1. **The versions the project follows**: the spec's and, if it follows one,
   its recommended form's. Its `kitsune.json` says them: the spec in `base`,
   the form in the note of `interface`. Its `AGENTS.md` says them too.
2. **The rules of that version, in one file**, generated from the
   specification:
   `https://kitsune-architecture.github.io/kitsune-architecture/en/spec/kitsune-rules.md`
   for the current one. An archived version has its own, next to it
   (`/en/archive/<version>/kitsune-rules.md`).
3. **The chapter a rule comes from** when its context matters. Every page of
   the site has its Markdown at the same path ending in `.md`, and
   `https://kitsune-architecture.github.io/kitsune-architecture/llms.txt` lists
   them all. The whole current specification, in one file: `llms-full.txt`.
4. **The project's `kitsune.json`**: the map of `interface/` (what each
   container is, holds and does, §8.5) and what the project declares (shared
   kernel, coordinator consumers, atomic cases, exceptions, open cases). Read
   the map before touching `interface/`.
5. **The project's own document**: its domains.

## How to work

- **Write in the project's language**, the `language` of its `kitsune.json`
  (§8.5, `en` if it is missing): the comments, the project's documentation,
  the commits, the branches, the pull requests. Talk to the person in theirs.
- **What the specification does not cover is an open case** (§1.4.1). Stop,
  propose a solution that breaks no rule and ask whoever maintains the
  project. Declare the approved one in `openCases` of `kitsune.json` (the
  case, the solution, why), and offer to draft its issue for the Kitsune
  repository; the person sends it. When Kitsune answers or publishes a
  solution, explain what would change in the code, and only with the person's
  yes apply it and delete the entry.
- **Cite the rule** (R41, §5.9) before saying Kitsune does not allow
  something. No rule to cite means an open case, not a prohibition.
- **A table of what a container holds today is an inventory, not a rule.**
- **Business logic goes in a policy** (`core/rules/policies/`, R41), never in
  a data rule or in the interface.
- **The order of a name, from specific to general, is for the pieces the
  project names** (files, classes, what returns a piece). Data and actions are
  named the way the language says them, and what the technology or the data
  source names is respected (§6.4, §6.5). A concept of several words is one
  segment (`LanguageMenu`); where the piece is goes after it.
- **No deviations**: no invented layer, no skipped barrel, no "just this once".
- **If the code and the specification disagree, the specification wins.**
- **In the structure, Kitsune wins** over a framework's own guides or skills.
- Before any decision: *is this element doing exactly what it should, and only
  that, in the place where it should?*

## When the interface follows no recommended form

The spec holds whole. Inside `interface/` it fixes only the border with
`core/` (§4.4.1); the rest is the project's, which writes its form in its map
(§4.4.2, §8.5). Today Kitsune recommends one form, Kitsune for screens, for
any interface with screens in any technology, with its own skill,
`kitsune-screens`. For another kind of interface (a
server, a command line), or when it does not follow it, the project writes
its own: in its map, and, if the form needs explaining, in a document like
Kitsune for screens, `kitsune-<kind of interface>.md`, that cites the rules of
the Base by their number and never changes them.

- **Propose each part; whoever maintains the architecture approves it.** A
  container or a piece that is not in the form is asked, and the answer
  written in the map and in the document.
- **Remind the person, at the start and at the end of the project**, that the
  form can be sent to the Kitsune repository
  (`https://github.com/Kitsune-Architecture/kitsune-architecture`, see its
  `CONTRIBUTING.md`) as a contribution: it is reviewed, tested and
  incorporated as the recommended form for that kind of interface.

## Before calling the work finished

Run the project's **architecture tests** (in a Dart project,
`test/architecture/`, where a test runs the Kitsune tool, `kitsune_check_dart`;
in another language, the ones the project writes, §8.4). Red means not
finished. **With no architecture tests, say in every delivery that no test
checked the structure.** **The exceptions in `kitsune.json` only shrink**: never
add one to make the tests pass; say so and ask. Adding an entry to the shared
kernel, the coordinators or the atomic cases is a design decision: propose
it, with its reason, and ask. **Nor is the map of `interface/` changed to make
them pass**: that changes the form of the project, so propose it and ask.

More: `https://kitsune-architecture.github.io/kitsune-architecture/en/agents/`.
