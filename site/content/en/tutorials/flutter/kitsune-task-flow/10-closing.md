---
source_hash: 03ce499f75b388cc103b5524478c6cf611cb82d93b8b05ea007c27832a7127f7
title: "Closing"
version: "1.0"
spec: "3.0"
---
# 9 · Closing

## 9.1 What we built

At the end of the stages, `kitsune_task_flow` uses the whole of Kitsune, except what it does not need:

| Stage | Which idea of Kitsune it adds |
|---|---|
| 0 | The three layers, `configs/` and the barrels |
| 1 | `core/`: the data rule, the single response, failures with their key, the policy and the error boundary |
| 2 | The first screen: the injection, the logic, the page and its view, and the sentences of failures |
| 3 | The router, navigating by name and the "not found" failure |
| 4 | A second domain, the relation by id and a logic that lives in its screen |
| 5 | The continuous operation, turning off the listening, the atomic case between domains, the coordinating consumers and the receipt |
| 6 | The layout with its navigation, and what is shared in `shared/` |
| 7 | The doubles, the architecture tests and the screenshots by script |

**What does not appear**, because the app does not need it: access control, the *shared kernel* and the non-atomic side effect. They are in the [Base](../../../spec/index.md). The presenter does not appear because it is a backend piece.

## 9.2 Annex A · The map of `interface/`

```text
interface/
├── app/
│   ├── router/
│   │   ├── home/home_router_app.dart    The routes of the home layout (ShellRoute)
│   │   ├── pages/pages_router_app.dart  The standalone pages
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
│   ├── components/                      ButtonComponentShared · MessageComponentShared
│   ├── dialogs/                         TextDialogShared
│   ├── extensions/                      DateExtensionShared · FailureExtensionShared
│   ├── helpers/                         FailuresHelperShared
│   ├── injections/                      One per consumer: projectsInjectionProvider, removalProjectsInjectionProvider…
│   └── shared_interface.dart
└── interface.dart
```

## 9.3 Annex B · To review your `interface/`

A short list. What rules are the [Base](../../../spec/index.md) and [Kitsune for screens](../../../implementations/screens/kitsune-screens.md); this only helps to look.

- **The injection is the only place that decides which service is used**, one per consumer, in `shared/injections/`.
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
- **The architecture tests are green**: the tool and those of the project. Their exceptions do not grow, and the map is not changed to make them pass.
