---
source_hash: 1ac98fa8240a683ceda0e8e9f2ee0c08ed403ec147739b1db1fdfac0803f8fbe
title: "AGENTS.md template"
spec: "2.1"
---
# `AGENTS.md` template

**The `AGENTS.md` of a project that follows Kitsune**, to copy to the root of its repository. It carries the norms of [Kitsune with agents](index.md) and leaves gaps, between `<` and `>`, for what changes from one project to another. Whatever does not apply to the project, for example the implementation line if there is none for its technology, is deleted.

**It is written in the team's language.** This template is in English, and the Spanish version of this page has it in Spanish. Agents understand both.

**For Claude Code**, next to it, a `CLAUDE.md` with a single line:

```text
@AGENTS.md
```

## The template

```markdown
# AGENTS.md

<Project name> follows **Kitsune Architecture <version>** and **Kitsune for <technology>**.
The version is declared in <where: `pubspec.yaml` (`kitsune: spec: "<version>"`), the README…>.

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

## Commands

- Install: `<command>`
- Analyse: `<command>`
- Test: `<command>`
```

## How to fill it in

| Gap | What goes there | In the example project |
|---|---|---|
| The version | The one the project declares and checks | `2.1`, in `pubspec.yaml` and in the README |
| The specification | The page of that version on the site | 2.1 |
| The implementation | The one for its technology, if there is one | Kitsune for Flutter |
| The project's document | The one that explains how it applies Kitsune ([Adopting Kitsune](../guides/adopting-kitsune.md#a-single-source-of-truth)) | Its README and the comments in the code |
| The tests | The command that runs them | `flutter test test/architecture` |
| The exceptions | The file of the list | `test/architecture/exceptions_architecture.dart` |
| What is declared | The file of the pairs and the kernel | `test/architecture/pairs_architecture.dart` |
