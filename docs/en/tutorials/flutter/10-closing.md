---
title: "Closing"
version: "1.0"
spec: "2.1"
source_hash: 927c33135389fd4fde046228d84c6b914bbf133298d525288292517ca1481fc2
---
# Closing

## What we built

At the end of the stages, `kitsune_task_flow` uses the whole of Kitsune, except what it does not need:

| Stage | Which idea of Kitsune it adds |
|---|---|
| 0 | The three layers, `configs/` and the barrels |
| 1 | `core/`: the data rule, the single response, failures with their key, the policy and the error boundary |
| 2 | The first screen: the injection, the logic, the page and its view, and the sentences of failures |
| 3 | The router, navigating by name and the "not found" failure |
| 4 | A second domain, the relation by id and a logic that lives in its screen |
| 5 | The continuous operation, turning off the listening and the atomic case between domains |
| 6 | The layout with its navigation, and what is shared in `shared/` |
| 7 | The doubles, the architecture tests and the screenshots by script |

**What does not appear**, because the app does not need it: access control, the coordinating consumer, the *shared kernel*, proofs and the non-atomic side effect. They are in the [Base](../../spec/index.md). The presenter does not appear because it is a backend piece.

## Annex A · The map of `interface/`

```text
interface/
├── app/
│   ├── router/
│   │   ├── home/home_router.dart        The routes of the home layout (ShellRoute)
│   │   ├── pages/pages_router.dart      The standalone pages
│   │   └── router_app.dart              Joins the two
│   └── app.dart
├── layouts/
│   ├── home/
│   │   ├── home_layout.dart             The frame, and the entrance of its pages
│   │   ├── views/navigation/            NavigationViewHome
│   │   └── pages/
│   │       ├── projects/
│   │       │   ├── logic/projects/      ProjectsLogicHome
│   │       │   ├── views/project_list/  ProjectListViewProjectsHome
│   │       │   └── projects_page_home.dart
│   │       ├── about/about_page_home.dart
│   │       └── pages_home.dart
│   └── layouts.dart
├── pages/
│   ├── project_detail/
│   │   ├── logic/                       ProjectDetailLogic · TasksLogicProjectDetail
│   │   ├── views/                       HeaderViewProjectDetail · TaskListViewProjectDetail
│   │   └── project_detail_page.dart
│   └── pages.dart
├── shared/
│   ├── components/                      MessageComponentShared
│   ├── dialogs/                         TextDialogShared
│   ├── extensions/                      DateExtensionShared · FailureExtensionShared
│   ├── helpers/                         FailuresHelperShared
│   ├── injections/                      projectsInjectionProvider · tasksInjectionProvider
│   └── shared_interface.dart
└── interface.dart
```

## Annex B · To review your `interface/`

A short list. What rules are the [Base](../../spec/index.md) and [Kitsune for Flutter](../../implementations/flutter/kitsune-flutter.md); this only helps to look.

- **The injection is the only place that decides which service is used**, one per domain, in `shared/injections/`.
- **The logic coordinates and keeps the screen state; it does not decide business.** It reads responses with `.resolve()`.
- **A failure reaches the person through the failures helper**, which resolves by the refined type, the key and the type. **Nobody reads `message`.**
- **The interface does not build or modify data rules**: what changes a data enters through the consumer.
- **A logic used by a single screen lives in it**; one shared by several, in `shared/`.
- **A page is a route; a layout is navigated through pages that are routes.** The layout is a `ShellRoute` and its routes live in their folder of `app/router/`.
- **Navigation is by name**; `Navigator` only closes the dialog one opened.
- **Page → view → sub-view → part.** The page is the only entrance to its views; the part does not read the logic.
- **The owner goes in the name**, at the end: `TaskListViewProjectDetail`, `ProjectsLogicHome`, `MessageComponentShared`.
- **A component is independent**: it reads no logic and does not import `core/`.
- **A group with a single real file needs no other entrance**: that file already is one.
- **The `.g.dart` files do not count** for the structure.
- **The architecture tests are green** and their list of exceptions does not grow.
