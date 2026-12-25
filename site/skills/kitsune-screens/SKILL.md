---
name: kitsune-screens
description: Kitsune for screens, the recommended form of interface/ for any interface with screens, in any technology (layouts, pages, views, sub-views, parts, components, logics, helpers; the owner in the name; failures translated in the interface). Use it when writing or reviewing the interface/ of a project whose kitsune.json says it follows Kitsune for screens, together with the kitsune skill; and in a project with screens whose kitsune.json does not yet say which form its interface follows, new or adopting Kitsune, to ask whether it follows this one.
metadata:
  version: "0.1"
  spec: "3.0"
  screens: "1.0"
---

# Kitsune for screens

It goes with the `kitsune` skill, which covers the Base. Like it, it does not
copy the norm: it says where to read it. It is part of Kitsune with agents
0.1, in alpha, written for the spec 3.0 and Kitsune for screens 1.0; its
`metadata` says so. It is the same for every technology.

**It is a recommendation, not the Base.** In the Base, `interface/` is the
project's: it fixes only its border with `core/` (§4.4.1), the consumers read
through an injection, and the injections global (R1, R14). A project with
screens may follow this form or write its own.

## Before the form is chosen

In a project with screens whose `kitsune.json` does not say which form its
interface follows, new or adopting Kitsune, **ask first, before writing
`interface/`**, whether it follows Kitsune for screens. Say in a few lines what
it is: the pieces of a screen, what each may know, how they are named, and the
tests that come with it. Say that it is the recommended form and not an
obligation.

- **Yes**: explain the structure it gives this project, with the pieces it will
  have; copy the map of Kitsune for screens into its `kitsune.json`; and write in
  the note of `interface` that it follows Kitsune for screens, and which
  version. From then on, work with it.
- **No**: the project writes its own form, as the `kitsune` skill says (*When
  the interface follows no recommended form*). Kitsune for screens is a
  reference to propose from, never a rule there.

## Read first

1. **The Base**, through the `kitsune` skill.
2. **Kitsune for screens**, in the version the project follows (the note of
   `interface` in its `kitsune.json` says it), before writing a screen or a
   page:
   `https://kitsune-architecture.github.io/kitsune-architecture/en/implementations/screens/kitsune-screens.md`.
   It says how `interface/` is laid out, what each piece may know and how it
   is named. The project that follows it copies its map in its `kitsune.json`.
3. **The project's map**, in its `kitsune.json`, before touching `interface/`.
4. **What the technology adds**, in the last chapter of its tutorial, if
   Kitsune has one: Flutter,
   `https://kitsune-architecture.github.io/kitsune-architecture/en/tutorials/flutter/kitsune-task-flow/11-flutter-and-dart/`;
   Jaspr,
   `https://kitsune-architecture.github.io/kitsune-architecture/en/tutorials/jaspr/kitsune-task-board/08-jaspr-and-dart/`.
   For another technology, its own documentation, without changing any rule.
   When a pattern is needed, the tutorial's example project.

## How to work

- **The name comes from the position** (R11, R39): each container up to the
  first level of `interface/`, so **the owner goes at the end**
  (`ProjectsPageHome`, `TaskListViewProjectDetail`). What the technology, its
  language or a package names is respected as it is (§6.5).
- **A component gets everything through its parameters**, the texts too; a
  part does not read the logic; a logic does not know the pieces; a helper
  knows types, not state.
- **The state of one piece lives in it; the state that crosses pieces, in a
  logic**, which only consumes consumers and coordinates.
- **The interface does not build or transform data rules**: it sends a
  command, and the core decides.
- **Failures**: the core gives a type or a key; the sentence is written in the
  interface, in one helper.
- **The interface comes from the shared pieces and the theme or the style
  constants, never from a copy.** Before writing a control, look for who
  already has it in the global container of `interface/` (the one its map
  calls `global`); shared style values are constants in `configs/`, named by
  their role.
- **Every import of `lib/` goes in by the barrel it must**, in every
  environment the technology has.
- **A framework's own skills or guides are read as a reference of its API.**
  In the structure, Kitsune rules.

## Before calling the work finished

The project's analysis and tests, with the architecture tests green: the
Base's and the ones Kitsune for screens recommends. The same rules as in the
`kitsune` skill apply to the lists and to the map.

**The tests of Kitsune for screens are written by you, in the project's
language**, from its section *The tests it recommends* (*Las pruebas que recomienda*), which says each one
as text, for any technology. Kitsune has no tool for them: a form has no
language. The architecture tests of the tutorials' example projects, in Dart,
are a reference for how one can be written, not a copy to take. **Write the
whole list**; **every delivery says which tests of the list the project has
and which it still lacks**, as it says when there are no architecture tests.
