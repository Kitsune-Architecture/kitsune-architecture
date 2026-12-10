---
source_hash: 0aebf9521fd409d17cb334e2c03baee7aecb551ea18bce56eb4872091f066873
title: "Kitsune for Flutter"
version: "1.0"
spec: "2.1"
---
# Kitsune for Flutter

**The implementation of Kitsune for [Flutter](https://flutter.dev), version 1.0**: what the [Base Documentation 2.1](../../spec/index.md) leaves to each technology, written for this one. It is normative: a Kitsune project in Flutter complies with it as it complies with the Base.

## What this document is

The Kitsune Base leaves a single thing to each technology: **the internal structure of `interface/`**, which *"is the only aspect of Kitsune that is not universal"* (§4.4). Everything else —the three layers, all of `core/`, the hierarchy, the barrels, the names except their format, the flow, the universal response— is the same in Flutter as in any other technology, and is not repeated here.

This document does two things:

1. **It fixes what the Base leaves open**: the format of names, the sub-layers of `interface/`, the pieces of the screen and their levels, how each one navigates, where each level lives, and what it is called.
2. **It translates the rules of the Base into what is seen in Flutter**: what a barrel is when there is `part`, what a piece is when it can be a class, a method, or a function.

**The Base prevails.** A rule in this document that contradicts the Base is badly written, not an exception. And what neither the Base nor this document covers **is not resolved by one's own judgment**: it is asked of whoever maintains the architecture and recorded as an open case.

**It has its own version.** Kitsune for Flutter changes version when what it fixes for Flutter changes, even if the Base does not, and each version says which version of the Base it implements: 1.0 implements 2.1. A project declares both, for example *Kitsune 2.1 and Kitsune for Flutter 1.0*. **Its [agent](with-an-agent.md) goes in pair with it**: agent 1.0 works with Kitsune for Flutter 1.0.

The examples use the names of the Kitsune example project: a `home` layout with the pages `projects` and `about`, and a standalone page `project_detail`.

**To learn it by building**, the [Kitsune for Flutter tutorial 1.0](../../tutorials/flutter/index.md) puts that project together step by step, with its real code.

## The sub-layers of `interface/`

The Base fixes two invariants of `interface/` (§4.4): **`shared/` exists and centralizes the injections**, and **`interface/` never has business logic**; everything it needs from `core/` it obtains **through the consumers** (R13). The rest is decided by the implementation, and in Flutter there are four:

| Sub-layer | What it contains |
|---|---|
| `app/` | The root widget, the router, and the theme. It is a composite barrel (R10) |
| `layouts/` | **Screens that navigate between pages** that share something, with their pages inside |
| `pages/` | Standalone pages, without a layout |
| `shared/` | **What is global to the whole interface**: the injections, and everything shared between screens —components, dialogs, logics, helpers, extensions— |

**The `shared/` table is not a closed list.** **Everything shared at the interface level** goes in `shared/`, a helper or an extension too: a new folder is born when something is shared. A distribution table is an inventory, not a rule (case F12).

## The pieces and their levels

| Piece | What it is | Navigates |
|---|---|---|
| **Layout** | A screen whose content **is navigated by pages that are routes** of the router, each with its route and its state. **It is a layout because they all share something** —the navigation, a title, a button—, and that goes **once, in the frame** | **By routes** |
| **Page** | Of a layout or standalone: **a single route**, made of **views**. **Without navigation**, its views are there at once, each in its space; **with internal navigation**, like a layout: something shared and one view per destination | Inside, without routes |
| **View** | A part of the page, made of **sub-views** | Inside, between its sub-views |
| **Sub-view** | The subdivision of a view, made of **view parts** | Inside, between its parts |
| **View part** | **The last level** | No |
| **Dialog** | **An overlaid view**: it opens over the page, on top of its views, instead of taking up a place. It lives in `dialogs/` | Like a view |
| **Component** | Interface that **is reused** | No |

**The levels, in one line: page → view → sub-view → view part**, in a standalone page and in a layout page alike. **Every level but the last can navigate between its own, inside; only the layout navigates by routes.**

**The page is the only entrance.** From outside a page you never reach a view, even less a sub-view, and even less a part. **They are divisions of the page's code**, to split responsibilities: they belong to it, and nobody else uses them (how that is ensured, in *Where each level lives*). **The only view shared by several pieces is that of its screen** —that of a layout, which its pages use, or the one two views of a page use—, and **it does not leave it either** (*Who reads the logic*).

### The criteria that split them, without judgment

> **Layout or page: does it change route?** A layout goes from one page to another through the router; a page is a single route, even if it navigates inside.

> **A layout always has pages.** If there are no routes to navigate, it is not a layout: it is a page, however large. Size is not a responsibility.

> **Two axes, and they do not mix.** View, sub-view, and part are defined by **where they are**: it is the composition of a page. **What is used in more than one place is defined by being reused**, and it is a component from the start, **if it reads nothing** (*A component is independent*). **If it reads the logic, it is a shared view of its screen**: the level is told by what the piece does, and the place, by its scope (case F2). What does not exist is a view reused outside its screen.

> **Reusing is not replicating.** A view painted several times in its place —one per panel of a split screen— is still a view: it appears in a single place, and it is that place that is split.

> **A view that places another: scope or destination** (case F8). **What a single view paints inside itself is a scope of its own**, in its folder: a figure that only appears inside a canvas belongs to the canvas. **What is the destination of a navigation is a view of the page, and the page places it**: the active panel of a rail, the document a frame shows. The view that shows it paints the shared part —the strip, the frame— and receives what goes inside through a `builder`, **without importing the view it shows**; the list of destinations, if there is one, is composition and lives in the page.

> **Dialogs are their own category: `dialogs/`**, at the same level as `views/` and `components/`. **A dialog is an overlaid view**: it opens **over the page**, on top of the views below it, and **it is still a view** —a part of the screen, split into sub-views and parts like any other—. **If it is a view, why is it not in `views/`?** Because `views/` holds the ones that take up a place in the page, and a dialog takes up none: it appears on top of all of them and goes away. Separating them tells, just by looking at the folder, which ones make up the page and which ones are overlaid on it. The type is `Dialog`, with the owner at the end (`NameDialogProjectsHome`). **Its scope is the usual one**: that of a screen, in `<screen>/dialogs/`; the one several screens open, in `shared/dialogs/` (`ConfirmDialogShared`).

**A sub-view** is **a destination of the internal navigation of its view**, **or a region of the view named after what the user sees**: a panel, a bar, a list, a section.

**A part** is a piece of a sub-view that **repeats inside it** (the row of a list), **or has its own state** (a controller, an animation, a scroll), **or is named as a piece of the sub-view** (its header, its footer).

**What meets none of these is not a piece**: it is how whoever contains it lays out its pieces —the column that stacks them, the padding between them, the separator—. It stays in its `build` and carries no level name. **A piece, on the other hand, is never written inside the `build`** of whoever contains it: it is a class, a method, or a function (below).

### Components

**Two scopes, and the scope decides where the file lives**, not whether something is a component:

| Scope | Where | When |
|---|---|---|
| **Global** | `shared/components/` | More than one screen uses it |
| **Of its screen** | `<screen>/components/` | Two sub-views, two views, or the screen and one of its views use it. **It is what is global to that screen** |

**A view has no components.** What two sub-views or two parts share **is not left in one of them**: it is a component of its screen. That way each thing has a single place and is found without thinking: a part is in its sub-view; if more than one uses it, it is a component. A third scope, that of the view, would cost without adding anything: the day a second view needed the same thing, the file would have to move and its imports be rewritten.

**The folders of a screen are not created empty.** `components/`, `dialogs/`, or `views/` appear when there is something to put in them. Only the fixed containers of `core/` exist from the first commit, because the Base fixes them.

**A component does not have the levels of a view.** They are different cases: a view is a division of its page, and a component, a piece that is reused. **Its main file does follow the naming**, with its owner at the end: `ButtonComponentShared`, `ButtonComponentProjectDetail`. **And it is also subdivided if it grows a lot** (*How it is organized inside*, below), but **its inner pieces are not sub-views or parts**: they are named after their role, like an auxiliary class (§6.3 of the Base), without a level name.

**One file, one component**: two components do not share a file, and one used outside its file goes in its own (case F6).

#### A component is independent

**A component receives everything through parameters**, and it can be taken to another project with its folder without touching its inside. What it shows and what it does comes from whoever uses it: the data, and what happens on tap, as functions.

- **It reads nothing.** Not a logic, nor a provider, nor an injection: it is not a `ConsumerWidget`, does not receive a `ref`, and calls no `of(context)` of the project. **Whoever uses it reads the logic**, the view or the sub-view, and passes it on (*Who reads the logic*).
- **It does not import the core.** **It is built to the measure of what it shows**: if it shows a title, it asks for a `String`, and does not care where it comes from. If a data rule has five pieces of data that are shown, the component asks for those five, each with its type, without knowing the data rule. A core value that only chooses —an `enum`— is replaced by one of the component's own or by what it shows. **What a product rule decides is called by whoever uses it**, who passes it the result.
- **It does not import helpers.** What a helper writes —a sentence with the core's numbers, a chosen color— reaches it ready-made. A pure function that **only it uses** moves inside, as a piece of its own.
- **It does not act outside: it notifies.** Navigating, opening a link, or picking a file are decisions of the screen —where to go, which folder, what to do if it fails—, and the same button on another screen would do something else: the component receives `onOpen`, `onPick`, or `onGo`, and whoever places it decides.

**What it does use:**

- **The theme** (the context extensions, `Theme.of`): it is how the whole application looks, not a piece of the component's data. When taken to another project it is replaced in a single place.
- **Other components**, from `shared/` or from its own screen: they are independent like it, so taking one means also taking the ones it uses, and nothing else. Forbidding it would force copying the controls inside each component.
- **The packages that paint** —a player, a viewer, an animation—, with their dependency: what it paints is what the component is.
- **And it can provide through context, never read** (`InheritedWidget`): giving something to its `child` is its output, as `Theme` does, and what it receives still reaches it through parameters. **What it provides is read by views and pages**, not by other components (case F4).

**Why.** What makes a component dependent is **what it reads without asking for it**. One that receives a core type has to be rewritten in another project; one that asks for a `String` does not: only whoever uses it changes. What it gives downward ties it to nothing.

#### How it is organized inside

**The component is the head, where everything starts**, and **everything of its own is in its folder**. Its data and its actions are normal parameters; **only a class that groups options goes apart** —its theme, its settings, its animations—, so that whoever uses it passes only the ones they decide to use instead of an endless list of parameters. It can receive the animations as classes, or have them inside and pick one with an `enum`.

**How it is split is decided by whoever writes it, according to how complex it is**, and no test watches it. Three ways:

1. **In a single file**, if it is not complex: the component and its classes, together.
2. **With `part`, if it has some complexity**: the head is **the only library**, and everything else goes in **a single generic `container/`**, as `part of` the head, **one file per concept** —the theme, the settings, the animation— **with its variants inside its file**. Without named containers or sub-Domains: they would have their barrel, would be another library, and the component would end up made of two.
3. **With `export`, if it has a lot**: it needs named containers or sub-Domains. **Each file is its own library**, each named container has its barrel, and **each barrel exports only what is used outside**: the head exports the base class of the animation, which is the type of one of its parameters, and not its variants, which whoever uses it reaches through their constructors and never names.

```text
shared/components/button/                   ← way 2
├── button_component_shared.dart            ← the head and the only library: the component and its `part`s
└── container/                              ← generic, no barrel
    ├── theme_button_shared.dart            ← ThemeButtonShared
    ├── settings_button_shared.dart         ← SettingsButtonShared
    └── animation_button_shared.dart        ← AnimationButtonShared, sealed, and its variants, private
```

|  | 2 · With `part` | 3 · With `export` |
|---|---|---|
| What is private | The component sees what is private in its classes, and nobody else | What the component uses has to be public |
| The variants of a concept | Private: they do not exist outside | Public for Dart, but their barrel does not export them |
| A base class with variants | It can be `sealed` | Only `abstract`: Dart requires the subtypes of a sealed class in its same library |
| The imports | All in the head | Each file, its own |

**In all three, whoever uses it imports only the head**, which is the composite barrel of the Base: the central element that gathers the rest, with `part` or by importing and exporting. **The classes a component receives are part of it**, not another primary class, even if whoever uses it builds them (case F5).

## The direction of dependencies

**The outer one knows the inner one, and the inner one does not know who uses it**: the dependency rule of clean architecture, which the Base already follows between layers, carried inside `interface/`.

- **`interface/` knows `core/`, and `core/` does not know `interface/`** (R12).
- **In a screen**, the page knows its views, the view its sub-views and its parts, and all of them use components. **The component is the innermost: it knows nobody** (*A component is independent*).
- **All pieces point to the logic, and the logic knows none of them**: it does not import a view, a component, or a dialog.
- **A helper is pure: it knows types, it does not read state.** It can use the types of a logic or of a component —they are further inside—, but it does not read a logic: it does not receive a `WidgetRef` nor import a provider. If something in a helper needs to read it, **whoever calls it reads it** and passes it on; and if it also opens a dialog, it is a dialog.
- **What belongs to a screen can use `shared/`, and `shared/` nothing of a screen.**

**And another rule, a different one, about where you enter**: from outside, what is inside something closed is reached only through its door. Nothing outside a screen uses its pieces, and what is in a `container/` is reached only through its barrel (R8).

## How each one navigates

### Between screens: by name

**All navigation between screens goes through the router; never `Navigator` to change route.** Routes are declared typed in `app/router/`, but **they are navigated by name**: `context.pushNamed(ProjectDetailPage.name)`. Calling them typed would force a screen to import `app/router/`, and that inverts the dependency: `app/` composes the interface, not the other way around.

**`Navigator` only to close the dialog you opened**: `Navigator.of(context).pop(result)` is the standard form of `showDialog`, not a change of screen.

### The layout, with the router

- **A layout is a `ShellRoute`**: the frame is declared **once** and wraps its pages, which are its child routes. The active page is derived from the route: there is no manual state.
- **`ShellRoute`, not `StatefulShellRoute`**, when the layout opens on top of another screen: the latter's `goBranch` destroys the screen below.
- **How you enter a layout is another matter, and the navigation decides it**:
  - **with `go`, it is a destination**: what was there before is destroyed;
  - **with `push`, it opens on top**: what was there stays alive below, and `pop` goes back to it as it was. **Inside, the page is changed with `pushReplacement`**, which replaces the one on top without touching what is below; going back is not stored by hand, because the `Navigator` stack is already the record of where you were. Opening it while already inside goes to its page, it does not stack another.

### The page, the view, and the sub-view, inside

**By state, in the owner's logic.** The piece that navigates —the page, the view, or the sub-view— keeps **which of its own is shown** in its logic. **The shared part —the navigation, the title— is painted by the owner once**, and below it, whatever is due. It is the same thing a layout does, without the router.

- **If what is shown has to outlast the screen** —coming back and finding the same section—, the logic stores it where the project already stores its session. **Never in the route**: it would be a second source of truth for the same thing.
- **Without a nested `Navigator`.** It would give the stack and the animation, but it is a router again, with its own separate state, for something that are not destinations.

## Where each level lives and what it is called

### Each view, its library

```text
pages/<page>/
├── <page>_page.dart                      ← the page (composite barrel)
├── components/                           ← what is global to the page
├── dialogs/                              ← its dialogs
├── logic/
└── views/
    ├── views_<page>.dart                 ← barrel of the views
    ├── <view>/
    │   └── <view>_view_<page>.dart       ← the view, with its sub-views and its parts
    └── <other>/                          ← when one of its scopes goes to its own file
        ├── <other>_view_<page>.dart      ← the view: it imports its scopes and does not export them
        ├── <grows>/                      ← a scope that will grow: sub-Domain
        │   └── <grows>_sub_view_<other>_<page>.dart ← its own barrel while it is alone
        └── container/                    ← the ones that will not grow; no barrel
            ├── <scope>_sub_view_<other>_<page>.dart ← its library: a scope, its sub-views and its parts
            └── <scope>_sub_view_<other>_<page>.dart
```

- **Each view is its own library**, in its file, **public and with its owner in the name**: `TaskListViewProjectDetail`. The page and the `views/` barrel import it.
- **Its sub-views, private, in the same file as the view**: `_ListSubViewTaskList`. If a scope of the view goes to its own file, its sub-views go with it (*When…* and *The view's file…*, below).
- **The parts of a sub-view, always in the file of their sub-view**, with no more levels: `_HeaderPartViewList`. **If a sub-view has so many parts that it calls for another file, what has to be split is the sub-view**: they are two sub-views, not one more level.

**Why the view and not the page.** With the whole page as a single library, all its views would share **a single private namespace** —two views could not each have their `_EmptyView`— and a single list of imports for all of them. Each view with its own library is small, is tested alone, and leaves Kitsune's barrels intact.

### When a view's file is split: by scopes, when needed

**A scope stays in its view's file**, ordered and with its pieces named after their level, **as long as the file stays simple and the scope is not going to grow**. **It goes to its own file when either stops being true**, and it leaves whole, with its sub-views and its parts: the split is **by separation of responsibilities**. **Not by a number of lines**, which is not a criterion: what is looked at is **how complex the file has become** and **whether the scope will grow**. It is a judgment, made by whoever works on the view, with the same question as always, and written down in the plan of that work (case F10).

**Why not always.** Splitting has a cost: each scope in another file, with its public name and its chain of owners, and the view importing them. **It pays off when separating what changes for different reasons helps working on it.** In a simple view with small scopes that are not going to grow, they are found better together, and separating them protects nothing.

**Where the one that leaves goes is told by the Base**, not by this document, and whoever takes it out chooses according to whether that scope is going to grow. **The Generic, `container/`, is the terminal level**: for a few simple elements that will not grow, and it only exists when there is more than one real file. **A scope that is going to grow is a sub-Domain**, with its folder: it starts with one file, which is its own barrel, and is subdivided when it calls for it. **So there are three exits, with a single question**: it stays, it goes to the view's `container/`, or it goes to its sub-Domain. **There is no written criterion for when it grows**, because there cannot be one: it is a judgment about each concept, made by asking *why would it grow?*, and from the start, not *"it will be changed later"*. If a scope turns out to grow, the Base allows changing its container without breaking anything.

**What a scope is**: a part of the view that **deals with a different thing** —its own data, its own selection, its own section— and that **changes for its own reasons**. It can have several sub-views.

- **An example of several that are split**: a format panel with a section for each thing that can be selected —image, table, chart—. Each one changes when its own thing changes, and each will grow with what can be done with it: **it is split, one per file**.
- **An example of several that stay**: a simple page with three small sections, each about its own thing, that will never grow. They are different scopes, **and they stay in their view's file**, each with its named sub-view.
- **An example of one**: an explorer with its tree, its create bar, and its empty and failed states. It is all the tree: **it stays in one file**, whatever it measures.

**The scope test: which request would make it change.** It is the single responsibility in the words of whoever formulated it: *gather together the things that change for the same reasons; separate those that change for different reasons*, and the reasons are the people who request the changes. **If the project has its requests written down** —one document per feature—, **two pieces governing different documents are different scopes**. It is the test and not the definition: one document can cover two scopes, and there the definition prevails.

**When it applies**: whenever you work on a view. If, when touching it, it has several scopes together, that same work judges whether any of them has to leave, and the judgment, scope by scope, is written down in its plan.

**What is split is the pieces, not the state** (case F9). When a view has state —a class with its variables and its methods— and its scopes leave to their files, **the state stays whole in its class**, in the view's file: its variables are the widget's —the focus, the scrolls, what a gesture lasts— and its methods are the ones that use them, whichever scope they serve. **What leaves from each scope is what it paints**: its sub-views and its parts, and the methods that paint, which become functions. **A method that uses its class's variables is a method** (*Class, method, or function*, below): taking it out only turns it into a function that receives those same variables. What changes for different reasons already has its place outside the state —what belongs to the product, in the logic; arithmetic, in pure pieces; the texts and counts of a concept, in its helpers—, and what remains is the glue between the gesture, the screen, and the logic, which shares the variables. **A large state is organized, not split**: its members, in blocks by what they serve, each with a comment that names it.

### The view's file is a composite barrel, without `part`

When splitting, **each scope is its own library**, with its imports, and **the view imports them without exporting them**: its file gathers its scopes and only exposes the view. One that is a sub-Domain is imported **through its barrel**, like any Domain, **and only from inside its view**: the view's file is the door to its scopes, as a layout is to its pages, and from outside you do not reach one even through its barrel. Level by level: a nested sub-Domain, only from inside the one that contains it (case F7).

**Private is a concept, not Dart's `_`.** A sub-view is private because nobody but its view uses it, wherever it is. **What protects it depends on where it is:**

- **In its view's file**, Dart's `_`: `_ListSubViewTaskList`.
- **In its own file**, it is public for Dart and still private in concept. It carries **its whole chain of owners**, because a public name is unique across the whole project: `BoardSubViewTaskListProjectDetail` is the *Board* sub-view of the *TaskList* view of *ProjectDetail*, and its file carries the same chain, `board_sub_view_task_list_project_detail.dart`. It is protected by **its name**, which says whose it is; **the barrel of its container**, which does not exist, and that of its screen, which does not export it; and **two tests**: **R8 access** (what lives in a `container/` is not imported from outside its Domain, also from another view of the same screen, and a sub-Domain, only from inside its view and through its barrel, level by level) and **the foreign piece** (nothing outside a screen imports a piece of it). **A sub-Domain scope carries the same chain**: the one for the table of a report canvas is `TableSubViewCanvasReport`, in `views/canvas/table/`.
- **What does not cross files keeps `_`**: a part that only its sub-view uses stays in that file, private.

**Why not `part`.** It repeated with Dart's privacy a protection the name and the tests already give, and in exchange imposed its limits: a `part` has no imports of its own, cannot have its own `part`s, and cannot be imported. **The Base itself uses `part` when the language requires it** —the subtypes of a sealed class, which Dart requires in a single library—, and that still holds: it is a case of the language, not of privacy. **A component's `part` is another case**, with another reason (*How it is organized inside*, way 2).

**The Base calls two things a "composite barrel", and they should not be confused:**

- **the composite with a container**: a central element —the app, the router, the layout, the page, **the split view**— that also gathers other real files of its container;
- **the single-file composite**: when a Domain has **a single real file**, that file is at once the element and its access point. **It is a final file that acts as an entrance because it is alone**, and it gathers nothing. A logic with its generated file is of this kind: its `part` of the `.g.dart` does not count, because **for Kitsune generated files are invisible**.

**That is why a logic cannot be a `part`**: it already has its own, its generated file.

### Class, method, or function: what the piece needs decides

A sub-view or a part can be **a class, a method, or a private function of the file**, and it is chosen by what it needs, not by how many there are:

- **A class**, if it has **its own state** —a controller, an animation, a scroll— **or reads the logic on its own**: `StatefulWidget`, `ConsumerWidget`. Neither a method nor a function can have its own state.
- **A method**, if it has no state of its own but **uses its owner's**: the fields of its class. `_listSubViewTaskList()`.
- **A private function of the file**, if it has no state of its own and **only needs what it receives**: `_headerPartViewList(context, title)`.
- **All three carry the name of their level**, as the Base names the methods of a view with the positional rule (`_headerView()`, `_formViewLogin()`). With it, a piece is as visible as a class, and none stays hidden.
- **When splitting by scopes**, classes and functions move as they are to their scope's file, and **what the view uses from it becomes public, with its chain of owners**; **a method cannot move**, because Dart does not split a class across several files: **it becomes a function**, receiving what it used to take from its owner. **The pieces that paint move**; the view's state, with its methods, stays (case F9, above).
- **What is separated from the `build` has to be a piece**: a sub-view, a part, or a piece with its role. **A method that only returns the whole `build` is not a piece**, and its content goes in the `build`. **If a change leaves a method like that which used to have a reason, it is merged back.**
- **Outside a view, what returns a `Widget` falls into something that already exists**, with no new category (case F1):
  - **in a component**, its inner pieces are named after their role (*Components*);
  - **in a page or a layout**: what is only the rest of the `build` is merged with it; a named region is a view or a sub-view; a dialog goes to `dialogs/`;
  - **and anywhere**: a pure mapping —which icon or which text belongs to something— is a **helper**; a piece of interface shared by two pieces, a **component** of its screen; one used by a single piece, a **part** of it.

**What is lost without a class**: a method or a function cannot be `const` and does not appear as a node of its own in the widget tree when debugging. A fixed piece that never changes gains something by being a `const` class; one whose data comes from its owner is rebuilt with it anyway.

### Who reads the logic

**The view and the sub-view read the logic; the part receives what it shows.** A part can have its own screen state, but **it does not read its screen's logic**. **If a part needs to read it on its own, it is a sub-view**: it has data of its own, and that is what sets it apart.

- **Why**: the level states the responsibility. The sub-view owns the data of its region, and the part, how it looks. A part that receives its data is tested by giving it the data.
- **Reading further down rebuilds less.** If a part needs its own rebuild, **it becomes a sub-view**: the rule is not skipped.

**A component does not read the logic** (*A component is independent*). **What reads it and is shared by two views, or two pages of a layout, is a shared view of its screen** (case F2): it lives in `<screen>/views/<concept>/`, reads the logic, and paints the component, which stays in `components/` reading nothing. It is the part's rule carried one level up: if a part needs to read the logic, it is a sub-view; **if a component needs to read it, it is a view**.

- **Its limit, just one: a view is used only inside its screen** —its page, or its layout and the pages inside—. The test that compares the name with the path of the file that uses it watches over it.
- **Watching something that changes outside** —a file on disk— **belongs to a logic**, and the view that paints reads it: the component receives the value that changes —the path and its version—, not the watcher (case F3).
- **What is provided through context is read by views and pages** (case F4). A component can provide it; if the one that needs it is another component, whoever places it passes it through a parameter.

### Names: the owner goes in the name

**The format is Dart's** (§6 of the Base): folders and files in snake_case (`task_list_view_project_detail.dart`), classes and types in UpperCamelCase (`TaskListViewProjectDetail`), and methods and functions in lowerCamelCase (`_formViewLogin()`). The order of the segments is the Base's, in private names and in fields and constants too; local variables and parameters are left out.

**Naming is what protects a piece from being used where it does not belong**, because it says whose it is. **The positional rule of the Base is carried up to where the owner is in `interface/`**: the chain of domains reaches **up to the sub-layer**, it is not cut at the structure.

**The order: concept, type, and owner** —`<Concept><Type><Owner>`—, the same one `shared/` already carries (`TasksLogicShared`, where the owner is the sub-layer) and the same one with which the Base names the methods of a view (`_formViewLogin()`). **The owner always goes at the end.**

| Piece | Name |
|---|---|
| View of a standalone page | `TaskListViewProjectDetail` · `task_list_view_project_detail.dart` |
| Page of a layout | `ProjectsPageHome` |
| View of a layout | `NavigationViewHome` |
| View of a page of a layout | `<View>View<Page><Layout>`: `GridViewProjectsHome` |
| Logic, component, or helper of a screen | `FilterLogicProjectDetail`, `EmptyComponentHome`, `DueHelperProjectDetail` |
| Dialog of a screen | `NameDialogProjectsHome` |
| What belongs to `shared/` | carries `Shared`: `TasksLogicShared`, `NumberFieldComponentShared`, `ConfirmDialogShared` |

- **The owner does not name itself**: `ProjectDetailPage`, `ProjectDetailLogic`, `HomeLayout`. Above them there is only the sub-layer, just as `TasksServiceRule` does not say `core`.
- **What is private carries only what makes it unique in its library**, with the same order and its view or sub-view as owner: `_ListSubViewTaskList`, `_HeaderPartViewList`. Outside it, it does not exist.
- **A private class that is not visual** —a bridge, an adapter, a listener— **follows the same positional order**: `_ListenerWindowLogicShared`, not `_WindowLogicSharedListener`. The Base does not distinguish between public and private.
- **The public members of an element** —its state, its enums, the theme or configuration a component receives— **are named by their role, then the concept of their element, and finally their owner**, `<Role><Concept><Owner>`, and **never with the suffix of a Kitsune element** (§6.3 of the Base): the theme of `ButtonRailComponentShared` is `ThemeButtonRailShared`; the state of `TasksLogicShared`, `StateTasksShared`. **The owner goes here too, and not only when it repeats**: two `ButtonRail` components of different owners would each have their `ThemeButtonRail…`, and the name is public.
- **Barrels do not change**: `{container}_{parent}.dart` —`views_project_detail.dart`, `components_home.dart`—, because they are not elements.
- **Why in all of them, and not only when a name repeats**: so that it is built correctly from the start. The Base asks for a name to be **unique across the whole project**, and for a nested domain to always carry its chain, *whether or not another one with the same name exists*, so that the appearance of a namesake does not force renaming.

**That the page is the only entrance to its views is upheld by the name and its test**: a `TaskListViewProjectDetail` used from another screen reads as what it is, and the test compares the name with the path of the file that uses it. **Below the view, the language upholds it too**, with what is private in its file, **and R8 access**, with what lives in its `container/`.

**A project that adopts this rule with existing code**: the test is born with **the list of names that do not yet carry their owner**, and **the list has its own work that empties it**, split into blocks; meanwhile, each work that touches a screen can take its own out, and **what is new is born with its owner**. The list can only shrink (§8.4 of the Base). **Why its own work and not "little by little"**: a list waiting for someone to touch each screen does not move.

## `shared/` and the injections

**The injections are global, live in `shared/injections/`, and are the only place that decides which service is used.** Nobody else creates a consumer or a service: the day a local service has to be replaced by an online one, the change is made in the injection and no screen notices.

**Who reads them inside the interface** (case F11):

- **The normal way is through a logic**, which is what coordinates and holds the state.
- **If there is already a logic that manages that screen** and what is needed fits what it does, **it goes inside it**.
- **If it is something different**, another logic is created or it is read directly.
- **Reading directly** in a view, a page, or a component is valid **only for the simple case**: **a single injection**, without combining it with anything, without state, and without coordinating.

**Why**: if a view keeps gathering injections, it ends up coordinating, which is the job of a logic. But always requiring a logic would leave hollow logics, which only pass a response along.

## Failures: the key and the sentence

The Base states the principle (§5.3): **`core/` decides why something failed, and the interface decides how to say it**. Here are the forms it takes in Flutter. Which one a project uses is up to it.

**The two forms of the key**, each for its own purpose:

- **The type**, when the failure **carries data** or the interface **does something different** with it: a failure of its own that refines one of the five (§4.3) and carries its data as typed fields. For example, a conflict that says how many elements use what is being deleted, or a failure that makes startup close the window because another instance already has the same thing open. **And also when the reason is the same in every domain**, even if it carries no data: a code belongs to a domain, and the same reason written in each one would be ten identical codes. For example, that nothing is open, or that the data was saved by a newer version of the application, when that comes from a database all services share.
- **A code of its own**, when **the only thing that changes is the sentence**: an `enum` of each domain, in its `rules/data/`, that implements the interface the taxonomy declares, `KeyFailuresResponseRule`. It is the form of most: a type would be a whole class to change a sentence.

Both are combined when needed: a failure of its own with data can also carry a code, which says in which operation it happened.

**`message`, optional without breaking v2.** Dart does not allow mixing optional positional parameters with named ones, so `message` becomes **positional and optional**, and the key comes in through **a named constructor**:

```dart
const ValidationFailuresResponseRule();                       // only its type
const ValidationFailuresResponseRule.keyed(KeyOrdersDataRule.addressMissing);
const ValidationFailuresResponseRule('quantity <= 0');        // v2: still compiles
```

The text of `message` is technical, in the language of the code, and **only when it adds something to the log**: the error boundary already keeps the exception.

**The sentence, in a single place of the interface**: a helper in `shared/helpers/` that **resolves by the type and then by the code**, with an exhaustive `switch`, and that gives **a general sentence for each of the five types** for the failure without a key. That way, a new code without its sentence **does not compile**, and what is said before tapping and what is said if the person insists come from the same place. **Nothing in the interface reads `message`.**

**Translation.** With a single language, the sentences are written in Dart, like the rest of the interface's text. With several, Flutter's way is **`gen_l10n`**: the texts go to an `.arb` file per language, and the helper returns `l10n.addressMissing` instead of the sentence; it gets the translations from a `BuildContext`, so whoever turns the failure into text does so with one at hand. **What is not done is mixing**: an interface with some texts in `.arb` and the rest in the code has two ways of holding its texts.

**The project's content is not a sentence for the person**, and it stays in `core/`: *"Untitled"*, the name a new element is born with, the text of a template. It carries the project's language, which the person edits, and not the interface's. **When the same word is used in both places, each has its own**: the content carries its word in `core/`, and the interface says the same thing with its own words, in a helper. Today they may say the same; the day the interface speaks another language, only its own change.

**The architecture test of failures** (`test/architecture/failures_architecture_test.dart`) watches **four rules**, the three of §8.4 of the Base and one of Flutter:

1. **the interface does not read a failure's `message`**, nor a text constant of the taxonomy;
2. **a failure from `core/` carries no written text**: not a literal, nor `toString()`, nor the `.message` of what was caught; its data goes in the fields of a refined type;
3. **`core/` has no literals in the language of whoever uses the system outside a declared list**, file by file and each entry with its reason: the project's content, with its exact words, and what is letters and not words, such as the tables that strip accents for sorting and searching. In a project in Spanish, for example, they are recognized by their letters: accents, ñ, «», ¿, ¡;
4. **each code `enum` of a domain has its path to the interface**: the failures helper resolves it, and leaves in the general sentence what it does not know. Inside each domain, Dart checks the `switch`; what it cannot check is that the whole `enum` is in the helper, because codes are recognized by the interface they implement, not by a sealed type.

**And the test is tested**: its last case passes each rule the code that breaks it —a `message` read in the interface, a sentence in a failure, a sentence returned by a policy, a code without its path— and it has to see it.

## Business logic in the interface

The Base says `interface/` **never contains business logic** (§4.4), but does not say what it looks like: **each implementation translates it, and each project writes the form it takes in its domain** (case F13). In Flutter, the most common form is this:

> **A file of the interface that builds a domain data rule, or transforms it with any of its methods that returns another —`copyWith`, `with…`—, is editing the data**, and that belongs to the core. **Reading it, comparing it, measuring it, or painting it, does not**, unless the reading chooses on behalf of the product: then it is a rule, and it goes to the core even if it only reads.

**A violation that does not fit the work in progress is declared, not hidden**: it goes into the list of exceptions of its test, file by file, **with the work that will resolve it written beside it**, and the list can only shrink.

## The architecture tests of the interface

**Architecture tests belong to the Base** (§8.4), in `test/architecture/`, and each rule **is translated into what is seen in Flutter**. The ones this implementation adds to those of any Dart project:

- **The owner in the name**: the name of each public piece of a layout or a page carries the chain of its path up to the sub-layer, and what belongs to `shared/`, `Shared`. With the list of what does not carry it yet, if the project comes from before.
- **A piece of a screen is used only by its screen**: comparing the name of what is imported with the path of the file that imports it.
- **Every private method or function of a view that returns a widget carries the name of its level** (`SubView`, `PartView`): a `Widget`, also if it can be null, a list of them, or a `PreferredSizeWidget`. Outside a view, *Class, method, or function*, above, says it.
- **A view only has sub-views, and a sub-view only parts**, by the name of each level. **Every private class that is a widget** counts, by its superclass and not by whether its name says "View".
- **No part reads the logic**: no class with `PartView` in its name is a `Consumer…`.
- **A file of the interface that is not a logic reads at most one injection.**
- **A component is independent**: in a `components/`, neither the core, a logic, an injection, a helper, a dialog, the whole `shared/` barrel, the state package, nor one that acts outside (navigating, opening a link, picking a file) is imported; there is no `ConsumerWidget` or `ref`, and no `of(context)` of the project is called.
- **A helper does not read state**: neither a `WidgetRef` nor a provider.
- **A logic does not know the pieces**: it does not import views, components, or dialogs.
- **Each one states the file and the line**, and the last three are born without a list.
- **They measure `lib/`, not `test/`**: what they protect is the code that runs. A test mounts a piece alone —a sub-view, a part of a scope— and has to reach it where it is, skipping the barrels that hide it from the rest of the screen; demanding the architecture from it would force testing each piece through its whole view, or opening the scopes to the whole screen so the tests can reach them.
- **The interface does not build or transform the data rules** the project declares (the form of its business logic).

## Open cases

> **What neither the Base nor this document covers**, found when applying them. It is asked of whoever maintains the architecture before continuing, and here remain the question, the answer, and what it becomes.

*None for now.*

## Resolved cases

The cases that shaped this implementation: the question, the answer, and where it was written down.

| # | Case | Question | Answer | What remained |
|---|---|---|---|---|
| **F1** | **Private pieces outside a view.** The levels —view, sub-view, part— say what a piece is **inside a view**. But there are also methods and functions that return a `Widget` **in the file of a page, a layout, or a component**, and no level names them | In a component, does it carry levels of its own? In a page or a layout, is it a view not yet taken out, the composition of its frame, or a small piece? | **A component does not have the levels of a view**: its main file follows the naming, it is subdivided with the usual containers if it grows a lot, and its inner pieces are named after their role. **In a page or a layout**, each case falls into something that already exists: the rest of a `build` is merged with it, a named region is a view or a sub-view, a dialog goes to `dialogs/`, and a pure mapping, such as the icon for each kind of something, is a **helper** | **No new category**: *Components*, *Dialogs*, *What is separated from the `build`*, and *Outside a view*, above |
| **F2** | **What reads the logic and is shared by two views, or two pages of a layout.** With an independent component, a piece used by two views that reads the logic —a card with its actions menu— cannot be a component; and a view was, until then, of a single place | **A**: a shared view of its screen, which reads and paints the component. **B**: each view reads on its own and passes its part, and the actions are written once per view. **C**: the components of a screen can read its logic | **A**: the level is told by what the piece does, and the place, by its scope. **The limit, just one: a view is used only inside its screen** | *Two axes* and *Who reads the logic*, above |
| **F3** | **The one that watches something that changes outside**, such as a file on disk, to repaint the image that shows it. Components that paint an image used it, and so they read logics without saying so | **A**: watching belongs to a logic, which provides per file its stamp with a provider per path; the view reads it and passes the component the path and its version. **B**: a new category of "readers" in `shared/`, which only read and give the value to a `builder` | **A**: the logic and the view already cover reading state; a widget that reads is a view, and a new category is not needed | *Who reads the logic*, above |
| **F4** | **What is provided through context to what is below** (`InheritedWidget`): a frame that gives its measurements to what is inside, a scope the layout gives its pages | **A**: a component can provide through context, never read; what it provides is read by views and pages. **B**: nothing through context, everything through parameters all the way down | **A**: what makes a component dependent is what it reads without asking for it, not what it gives downward. A scope that carries types of a logic is not a component: it is a view or a piece of the layout | *A component is independent* and *Who reads the logic*, above |
| **F5** | **The classes a component receives**: its theme, its settings, its animations. The Base says a class used outside its file is no longer auxiliary (§6.3), and asks for one primary class per file | Is each one another primary class, in its file, or is it part of the component? | **They are part of the component**, even if whoever uses it builds them: they can go in its file, and with `part` they belong to its same library. **Only what groups options goes apart**; the data and the actions are parameters | *How it is organized inside*, above |
| **F6** | **A file with two components inside**, and neither with the name of the file: a scrolling list and what is shown when there is nothing | Are they separated, or can a file hold a family of components? | **One file, one component**: it is not like a page, which is split into levels. A family of two or three goes in a generic `container/` of its folder; one that grows, in a named category with a barrel | *One file, one component*, in *Components*, above |
| **F7** | **The `part` of a view split by scopes**, which only served to keep its sub-views private in Dart | Does it stay, or is each file of the `container/` its own library? | **Each file, its own library**: `part` was not needed. Private is a concept, and the name, the barrel, and the tests of R8 access and the foreign piece protect it | *The view's file is a composite barrel, without `part`*, above |
| **F8** | **A view that places other views.** A canvas paints inside its sheet the image, the table, and the shape, which only it uses; a rail places the active panel among several; a frame places the document that is due. A view is made of sub-views, and the only view shared by several pieces is that of its screen (F2): the ones a single view uses fit in neither | **A**: what a single view paints inside itself is a scope of its own; what is the destination of a navigation is a view of the page, and the page places it. **B**: a view can place another view of its page. **C**: everything another view places is a sub-view of it | **A**: what only appears inside another view, with its data and its selection, is a scope; a panel with scopes of its own cannot be a sub-view, because a sub-view only has parts. With the page placing the destinations, *the page knows its views* and is again the only entrance | *A view that places another*, in *The criteria*, above |
| **F9** | **The state of a view with several scopes.** When a view is split by scopes, its sub-views and its parts go to their scope's file, and a method that moves becomes a function; but it was not said what happens to **the view's state** —its class, with its variables and its methods— when its methods serve several scopes. In a text editor, the state can have thousands of lines, with dozens of variables of the widget or of a gesture and over a hundred methods that use them | **A**: the state stays whole in its class; its pieces are split, not its behavior. **B**: split it, with a controller or a `mixin` per scope | **A**: the application's state already has its place in the logics, and a widget is a class with variables and methods. What changes for different reasons is already outside the state —the logic, the pure pieces, the helpers—, and what remains shares the variables: it is organized, not split | *What is split is the pieces, not the state*, in *When a view's file is split*, above |
| **F10** | **When a scope goes to its own file.** An earlier rule said *"each scope to its own file"*, always, so that it would apply without asking | **A**: a judgment, with the usual question: the scope stays in its view's file as long as the file stays simple and the scope is not going to grow, and it leaves to the `container/` or to its sub-Domain when either stops being true. **B**: always to its own file as soon as there is more than one | **A**: it depends on how complex the file has become; a simple page with three small scopes that are not going to grow gains nothing from separating them. The same holds for sub-views and parts. What was already split stays, because it was judged to be growing | *When a view's file is split: by scopes, when needed*, above |
| **F11** | **Who reads an injection inside the interface.** The Base says the interface obtains from `core/` everything it needs *"through the consumers exposed by the injections of shared/"*, and that `logic/` consumes consumers through their injections. **It does not say whether a view or a page can read them too** | **A**: only `logic/`, with a hollow logic where a response is just passed along. **B**: any element, and over time a view ends up coordinating. **C**: go through the logic, and reading directly is valid only for the simple case | **C**: going through the logic keeps a view from accumulating injections over time. What does not change: the injections are global and are the only place that decides which service is used | **Nothing in the Base**: §4.4 already leaves the structure of `interface/` out of what is universal. It is a rule of this implementation: *`shared/` and the injections*, above, with its test |
| **F12** | **What can go in `interface/shared/`.** It was taken for granted that it only admitted some folders, because a distribution table listed them that way, and a shared helper was discarded | — | **There is no such limit**: everything shared at the interface level goes in `shared/`, a helper too. The table says what there is, not what is allowed | **Nothing in the Base**: it already said so. **The lesson: a distribution table is an inventory, not a rule**; before saying something *"is not allowed"*, the rule is cited |
| **F13** | **How business logic is recognized in the interface, and what is done with a violation that does not fit the work in progress.** The Base says `interface/` *"never contains business logic"* but not what it looks like; an edit that builds the data by hand calls no rule, and no test saw it | Which criterion makes it visible? And is a large violation put into the work in progress, left for another, or declared a deviation? | **Building the data is editing it**: a file of the interface that creates or transforms a data rule has business logic; reading, measuring, or painting it does not. **And the violation goes to a work of its own, declared per file in the list of exceptions, with its work written down** | **The practice, in §8.4 of the Base**: each rule is translated into what the implementation can see, and a violation that does not fit is declared with the work that will resolve it. **The form, here**: *Business logic in the interface* |
