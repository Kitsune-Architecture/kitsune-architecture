---
source_hash: a5c9c5ae70a8a2e214f368f8a874aa12909e257e9b356cd1154ac02e3bc0b275
title: "AGENTS.md template 1.0"
version: "1.0"
spec: "2.1"
---
# `AGENTS.md` template

**The `AGENTS.md` of a project that follows Kitsune**, to copy to the root of its repository. It carries the norms of [Kitsune with agents](index.md) and leaves gaps, between `<` and `>`, for what changes from one project to another. Whatever does not apply to the project is deleted: if there is an implementation for its technology, the lines of *If the project writes its implementation*; if there is none, the line that links it.

**It is needed with a ready agent too**, like the [Kitsune for Flutter one](flutter/index.md): the agent lives in each person's working folder, and the `AGENTS.md` in the repository, with the code, for whoever opens it. Its setup creates it from this template if the app has none.

**It is written in the team's language.** This template is in English, and the Spanish version of this page has it in Spanish. Agents understand both.

**For Claude Code**, next to it, a `CLAUDE.md` with a single line:

```text
@AGENTS.md
```

## The template

```markdown
# AGENTS.md

<Project name> follows **Kitsune Architecture <version>** and **Kitsune for <technology> <version>**.
The versions are declared in <where: `pubspec.yaml` (`kitsune: spec: "<version>"`), the README…>.

## Before writing code

- **The specification**, in Markdown: <link to the version>. The rules, in a single file:
  <link to its `kitsune-rules.md`>. They are cited by their id (R41, §5.9).
- **Before writing a screen**, Kitsune for <technology>: <link>.
- **How this project applies it**: <link to the project's document>, with its domains, the layout of
  its `interface/`, what it declares and its open cases.

## The norms

- **What the specification does not cover is not decided: it is asked** of <who maintains the
  architecture> before going on, and the question and its answer are written down as an open case in
  <where>.
- **Before saying that Kitsune does not allow something, the rule is cited.** If there is no rule, it
  is not a prohibition: it is an open case.
- **A table of what there is, is an inventory, not a rule.**
- **Business logic goes in a policy** (`core/rules/policies/`, R41), never in a data rule or in the
  interface.
- **No deviations**: no layer is invented, no barrel is skipped, no file is put where it is
  convenient and there is no "just this once".
- **If the code and the specification do not match, the specification wins.** The code that already
  exists is not the model to copy.
- **In the structure, Kitsune wins**, also over a framework's guides or *skills*.

## The architecture tests

- `<command>` **before calling a piece of work finished**. A piece of work with one of these tests in
  red is not finished.
- **The exceptions** are in `<path>`, each one with the work that will resolve it. **The list only
  shrinks**: none is added to make the tests pass. If a fault does not fit in the work in progress,
  say so and ask.
- **The shared kernel, the coordinator consumers and the atomic cases** are in `<path>`, each entry
  with its reason. Adding one is a design decision: propose it and ask.

## If the project writes its implementation

- <Technology> has no Kitsune implementation: **this project writes it**, in <path of
  `kitsune-<technology>.md`>, shaped like Kitsune for Flutter. It only covers what the Base leaves
  open: the inside of `interface/` and the format of names.
- **The agent proposes each part and <who maintains the architecture> approves it.** A piece that is
  not in the document is asked, and the answer is written there.
- **At the start and at the end of the project, the agent reminds** that this document can be sent to
  the Kitsune repository (https://github.com/Kitsune-Architecture/kitsune-architecture) as a
  contribution, so it is reviewed, tested and incorporated as the implementation for <technology>.

## Commands

- Install: `<command>`
- Analyse: `<command>`
- Test: `<command>`
```

## How to fill it in

| Gap | What goes there | In the example project |
|---|---|---|
| The versions | The one of the Base and the one of the implementation, which the project declares and checks | `2.1`, in `pubspec.yaml` and in the README, and Kitsune for Flutter 1.0 |
| The specification | The page of that version on the site | 2.1 |
| The implementation | The one for its technology with its version, or the path of the document the project writes if there is none | Kitsune for Flutter 1.0 |
| The project's document | The one that explains how it applies Kitsune ([Adopting Kitsune](../guides/adopting-kitsune.md#a-single-source-of-truth)) | Its README and the comments in the code |
| The tests | The command that runs them | `flutter test test/architecture` |
| The exceptions | The file of the list | `test/architecture/exceptions_architecture.dart` |
| What is declared | The file of the pairs and the kernel | `test/architecture/pairs_architecture.dart` |
