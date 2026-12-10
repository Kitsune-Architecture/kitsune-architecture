---
title: "Kitsune for Flutter 1.0"
version: "1.0"
spec: "2.1"
source_hash: b96617a1a4e7a363097abac7e47768ee93ef8a7fa4b43c8149603e2fc312bd54
---
# Kitsune for Flutter 1.0

**Kitsune Architecture in [Flutter](https://flutter.dev)**: what the [Base documentation 2.1](../../spec/index.md) leaves to each technology, written for this one, and what it takes to apply it. **This is version 1.0, which implements the Base 2.1.** It has its own version: it changes when what it fixes for Flutter changes, even if the Base does not.

## What it holds

| | What it is | Normative? |
|---|---|---|
| [**Kitsune for Flutter**](kitsune-flutter.md) | **The norm**: the structure of `interface/`, its pieces and their levels, how each one navigates, where it lives and how it is named | **Yes**: a Kitsune project in Flutter follows it as it follows the Base |
| [**With an agent**](with-an-agent.md) | How to install and use the agent that goes in pair with this version | No |
**And it goes in pair with two more things**, which are in their own sections because they are not the implementation, but ways of learning it and of working with it:

| | What it is | Where it is |
|---|---|---|
| [**The Kitsune for Flutter tutorial 1.0**](../../tutorials/flutter/index.md) | Builds a real app, [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow), stage by stage, explaining each idea the first time it appears | Under «Tutorials» |
| [**The Kitsune for Flutter agent 1.0**](../../agents/flutter/index.md) | A coding agent prepared for a Kitsune for Flutter project, with its method and its setup | Under «Agents by implementation» |

## Where to start

- **If you don't know Kitsune**, with [the tutorial](../../tutorials/flutter/index.md): it teaches the Base and the norm at once, on code that compiles.
- **If you already know it**, with [the norm](kitsune-flutter.md), and the tutorial when an example is needed.
- **If you will work with a coding agent**, install [the agent](with-an-agent.md) first: it prepares the working folder and follows a fixed method with every branch. All its detail is in [the Kitsune for Flutter agent 1.0](../../agents/flutter/index.md), under «Agents by implementation».

## The versions, in pair

| Kitsune for Flutter | Implements the Base | Its tutorial | Its agent |
|---|---|---|---|
| **1.0** | 2.1 | [Kitsune for Flutter tutorial 1.0](../../tutorials/flutter/index.md) | [The Kitsune for Flutter agent 1.0](../../agents/flutter/index.md) |

A project declares both versions, for example *Kitsune 2.1 and Kitsune for Flutter 1.0*, and if it uses the agent, the one with the same number.
