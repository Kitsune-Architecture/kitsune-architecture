---
source_hash: 1e64aa3e8fd16092d514f3ee75d2cb16d5affd3e7404303e72acff87cf987b8d
title: "Kitsune for screens 1.0"
version: "1.0"
spec: "3.0"
---
# Kitsune for screens 1.0

**The recommended form of Kitsune for an interface with screens**, whatever its technology. The [Base Documentation 3.0](../../spec/index.md) leaves the form of **interface/** to the project (R3); this is a proven form for one that has screens. **This is version 1.0, written for Base 3.0.** It has its own version: it changes when what it proposes for screens changes, even if the Base does not.

## 1. What it contains

| | What it is | Normative? |
|---|---|---|
| [**Kitsune for screens**](kitsune-screens.md) | **The form**: its map, the containers of `interface/`, the pieces and their levels, how each one navigates, the barrels, where each piece lives and what it is called, the failures, how business logic is identified, the tests it recommends and the cases that shaped it | **No**: a project follows it by copying its map into its `kitsune.json` and saying so in the note of `interface`. From there it is checked against its map, like any project (§4.4.2, §8.5) |

## 2. How it applies in each technology

**The form does not depend on the framework, the language or the packages** (§4.4.2 of the Base). How it applies in a technology is taught by its tutorial and its example, which are not normative: they build a real project that follows it, and gather in one chapter what its framework, its language and its packages bring.

| Technology | Tutorial | What the technology brings |
|---|---|---|
| Flutter | [`kitsune_task_flow`](../../tutorials/flutter/kitsune-task-flow/index.md) | [Flutter and Dart](../../tutorials/flutter/kitsune-task-flow/11-flutter-and-dart.md) |
| Jaspr | [`kitsune_task_board`](../../tutorials/jaspr/kitsune-task-board/index.md) | [Jaspr and Dart](../../tutorials/jaspr/kitsune-task-board/08-jaspr-and-dart.md) |

**With a code agent**, in these technologies or in any other, there is [the Kitsune agent](../../agents/agent/index.md): one for all of them.

## 3. The versions

| Kitsune for screens | Written for Base |
|---|---|
| **1.0** | 3.0 |

A project that follows it says so in the note of `interface` in its `kitsune.json`, with its version: *"based on the recommended form Kitsune for screens 1.0"*.
