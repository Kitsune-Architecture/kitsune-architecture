---
title: "Kitsune for Flutter tutorial 1.0"
version: "1.0"
spec: "2.1"
source_hash: 857b4243d0f88952afc37a851c039e1191688cfd6f45600cff22fa90b31506a3
---
# Kitsune for Flutter tutorial 1.0

**Step by step, building a real app**: [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow), a manager of projects and tasks. Each stage adds a part of the app and explains the ideas of Kitsune you need to understand it.

![The list of projects, wide](images/projects_wide.png)

## What this tutorial is

It teaches you to build a Flutter app with Kitsune Architecture **without knowing it beforehand**: each idea is explained the first time it appears. Only the basics of Flutter and Dart are assumed: widgets, `async` and classes.

**It is not normative.** What a Kitsune project must comply with is said by the [Base documentation 2.1](../../spec/index.md), the same for every technology, and by [Kitsune for Flutter](../../implementations/flutter/kitsune-flutter.md), what is specific to Flutter. This tutorial applies them to a concrete app and links to them each time it uses a rule: when you see **"Base"** or **"Norm"**, the topic is explained in depth there and only used here. It is the tutorial of Kitsune for Flutter 1.0, which implements the Base 2.1, and goes in pair with it.

## With the agent or by hand

**You can follow it either way.** By hand, writing each file of each stage. Or with a coding agent: **install the [agent for Flutter](../../implementations/flutter/with-an-agent.md) first**, which sets up the working folder by asking you, and then ask it for each stage. The agent works by its [method](../../agents/flutter/method.md): it presents a plan, waits for your «approved», runs the tests and leaves you a script to check the result. Agent 1.0 goes in pair with this version of Kitsune for Flutter.

## Where the code comes from

**All the code in this tutorial is the example's, at its tag `v2.1.0`**, which implements Kitsune 2.1. It is not copied by hand: each block says above it which file and which region it comes from, and a check of the repository fails if the block and the example stop matching. **The screenshots** are made by a script of the example (`flutter test screenshots`), at that same tag.

Since the example is finished, each stage shows **the final form** of what it adds. The comments in the code explain why each piece lives where it lives: read them, they are part of the tutorial. The code and the app's texts are in Spanish, as in the example.

## The app we are going to build

`kitsune_task_flow` manages projects, and each project has tasks. Small as it is, it forces the use of almost everything Kitsune offers: two domains that relate to each other, a local database, business rules, failures the person understands, lists that update themselves, a delete that touches both domains at once and several screens with navigation.

**What does not appear, on purpose**, because this app does not need it: access control (there is no sign-in), a coordinating consumer, types shared between domains (*shared kernel*), and proofs. They exist in Kitsune; forcing them here would make the tutorial more confusing. We will say so when we pass near each one. **The presenter does not appear either, but for another reason**: it is a backend piece, and in a frontend the view reads the data rule directly.

## The tools

They are the example's, not Kitsune's: any of them could be swapped for an equivalent one without breaking the architecture, as long as each piece keeps doing its job.

| Tool | What it is for | Version |
|---|---|---|
| Flutter (pinned with FVM) | The framework of the app | 3.44.7 |
| Riverpod | Connects the pieces and keeps the state of the screens | 3.2 |
| go_router | Moving from one screen to another | 17.1 |
| Drift | The local database (the example's data source) | 2.31 |
| build_runner | Generates code for us (the `.g.dart` files) | 2.11 |

**The `.g.dart` files** are written by Riverpod, go_router and Drift. For Kitsune they do not exist: they do not count in the structure, they are not edited by hand and they do not change where anything goes. Whenever they appear, ignore them.

## The stages

| Stage | What it adds |
|---|---|
| [0 · Preparing the ground](01-the-ground.md) | The three layers, `configs/` and the barrels |
| [1 · The brain: `core/`](02-the-core.md) | The data rule, the response, failures with their key, the policy and the error boundary |
| [2 · The first screen](03-the-first-screen.md) | The injection, the logic, the page, the view and the sentences of failures |
| [3 · Another screen and navigation](04-navigation.md) | The router, navigating by name and the "not found" failure |
| [4 · A second domain: the tasks](05-a-second-domain.md) | Relating by id, and a logic that lives in its screen |
| [5 · Real time and atomic delete](06-real-time-and-atomic.md) | The continuous operation, turning off the listening and the transaction between domains |
| [6 · The layout](07-the-layout.md) | A frame with tabs, and what is shared in `shared/` |
| [7 · The tests](08-the-tests.md) | The doubles, the architecture tests and the screenshots |
| [Editing patterns](09-editing-patterns.md) | How an interactive edit enters the core |
| [Closing](10-closing.md) | What was built, the map of `interface/` and a list to review yours |
