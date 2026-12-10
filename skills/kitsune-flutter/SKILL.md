---
name: kitsune-flutter
description: Kitsune for Flutter, the implementation of Kitsune Architecture in Flutter (layouts, pages, views, sub-views, parts, components, logics, the owner in the name, navigation by name). Use it when writing or reviewing the interface/ of a Flutter project that follows Kitsune, together with the kitsune skill.
metadata:
  version: "1.0"
  spec: "2.1"
  flutter: "1.0"
---

# Kitsune for Flutter

It goes with the `kitsune` skill, which covers the Base. Like it, it does not
copy the norm: it says where to read it. It is part of Kitsune with agents
1.0, written for the spec 2.1 and Kitsune for Flutter 1.0; its `metadata`
says so.

## Read first

1. **The Base**, through the `kitsune` skill.
2. **Kitsune for Flutter**, the version the project follows (1.0 implements
   the spec 2.1), before writing a screen:
   `https://kitsune-architecture.github.io/kitsune-architecture/en/implementations/flutter/kitsune-flutter.md`.
   It says how `interface/` is laid out, what each piece may know and how it
   is named. The Base leaves that open; this norm closes it for Flutter.
3. **When a pattern is needed, the example project**: `kitsune_task_flow`
   (`https://github.com/Kitsune-Architecture/kitsune_task_flow`), and the
   tutorial that builds it step by step:
   `https://kitsune-architecture.github.io/kitsune-architecture/en/tutorials/flutter/`.

## A whole working folder

To prepare a whole working folder for an agent —the method, the notebook,
Claude Code's hooks— there is the Kitsune for Flutter agent, in pair with
Kitsune for Flutter (agent 1.0, Kitsune for Flutter 1.0):
`https://kitsune-architecture.github.io/kitsune-architecture/en/agents/flutter/`.
This skill doesn't need it; with it, the agent's method says how each branch
is planned, tested and closed.

## How to work

- **The owner goes in the name, at the end** (`ProjectsPageHome`,
  `TaskListViewProjectDetail`), and every piece says its level.
- **A component gets everything through its parameters**; a part does not
  read the logic; a logic does not know the pieces; a helper knows types, not
  state.
- **Navigate by name** (`context.pushNamed`), never with the typed routes,
  which would make a screen import `app/router/`. `Navigator` only closes the
  dialog one opened.
- **The interface does not build or transform data rules**: it sends a
  command, and the core decides.
- **Failures**: the core gives a type or a key; the sentence is written in the
  interface, in one helper.

## Before calling the work finished

`flutter analyze` and `flutter test`, with the architecture tests in
`test/architecture/` green. The same rules as in the `kitsune` skill apply to
the lists.
