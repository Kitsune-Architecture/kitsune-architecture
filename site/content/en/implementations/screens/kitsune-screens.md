---
source_hash: ca1afce98aacb9c96a12cdd3bd2ebd8ab0f139d7d927e35e6c484085e0df7229
title: "Kitsune for screens"
version: "1.0"
spec: "3.0"
---
# Kitsune for screens

**The recommended form of Kitsune for an interface with screens, version 1.0**, written for the [Base Documentation 3.0](../../spec/index.md). The Base leaves the form of **interface/** to the project (R3); this is a proven form for one that has screens, in any technology. **It is not normative**: a project follows it by copying its map, and it is then checked against that map as against any other (§4.4.2, §8.5).

## 1. What this document is

The Base fixes the form of **core/** and of **configs/**, and of **interface/** only its border with **core/** (§4.4.1) and its **injections/** container (R1). **The project decides the rest and writes it in its map** (§4.4.2, §8.5). This document is one way of deciding it for an interface with screens: what they all share, whatever their framework and their language. It comes from experience with projects with screens, and from the cases that put it to the test (*Solved cases*, below).

It does two things:

1. **It proposes a form for what the Base leaves to the project**: the containers of **interface/**, the pieces of the screen and their levels, how each one navigates, where each level lives and what it is called. **Its map writes it down** (*The map of screens*, below).
2. **It applies the rules of the Base to a screen**: it defines what a piece is, which pieces read the state logic and which tests check that **interface/** holds no business logic.

**Business logic and state logic.** Business logic lives in **core/** (§4.4.1, R41). In an interface with screens, **interface/** only has state logic: what is shown, whether it is loading, what is selected. It lives in `logic/` and reaches **core/** through an injection, which gives it the consumer, the only door of **core/** (R13, §4.4.3). In this document, "logic" on its own means state logic.

**What it does not say**, because it is not its business:

- **What a framework or a language imposes**: how a piece is written, how something is given through context, which names it sets, what the code is separated into units with and what is private.
- **How it is done with a package**: how a logic is declared with a state manager, how to navigate with a router. **No norm names a third-party package** (§4.4.2 of the Base), and neither does this form.

**How it is followed.** A project copies the map of screens into its `kitsune.json`, adds its own and says so in the note of `interface`: *"based on the recommended form Kitsune for screens 1.0"*. From there, the tests check it against its map, like any project (§8.5). **The tests of the Base do not know whether a project follows this form**, and do not need to. What this form adds and the map cannot see is gathered in *The tests it recommends*, below, which the project adds to its own (§8.4).

**How it applies in a technology is taught by its tutorial and its example**, which are not normative: that of [Flutter](../../tutorials/flutter/kitsune-task-flow/index.md) and that of [Jaspr](../../tutorials/jaspr/kitsune-task-board/index.md), each with a chapter that gathers what its framework, its language and its packages bring. What they do there is a valid way of following it, not the only one.

**It does not depend on the language.** Each rule says **what is separated, what is protected and who sees what**. **What it is done with** (the units of code, what is private, how a file exposes what belongs to others, how a unit is spread over several files) **is set by the language, with the mechanisms it has**. The examples of names use a specific format, like those of the Base: **the order of the segments is Kitsune's, and the format, the language's** (§6 of the Base).

**The Base rules.** This form starts from the Base: **it cites its rules by their number, never repeats them in its own words, and does not change it** (§1.4). A rule of this document that contradicts the Base is badly written, not an exception. What neither the Base nor this document covers is an **open case**: the project solves it without contradicting any rule, declares it in its `kitsune.json` and can send it to Kitsune ([§1.4.1 of the Base](../../spec/01-introduction.md#141-a-case-the-base-does-not-cover)).

**It has its own version.** It changes when what it proposes for screens changes, even if the Base does not, and each version says which version of the Base it is written for: 1.0, for 3.0. The version goes in the note of `interface` of whoever follows it.

The examples use the names of the Kitsune example project: a `home` layout with the pages `projects` and `about`, and a standalone page `project_detail`.

## 2. The map of screens

**This is the form, written as the tool reads it**: the `interface` part of `kitsune.json` (§8.5). A project that follows screens copies it into its own. The sentences are in English, the default language of the map (`language`, §8.5).

```json
"interface": {
  "note": "Entry and exit: what talks to whoever uses the system, here through screens. The project decides its form (R3), based on the recommended form Kitsune for screens 1.0.",
  "global": "shared",
  "holds": ["app", "layouts", "pages", "shared"],
  "map": {
    "app": { "does": "Starts the application: its root, its router and, if the framework has one, its theme." },
    "layouts": {
      "element": "layout",
      "does": "A screen of several pages, each with its own route, that share a frame.",
      "holds": ["components", "dialogs", "helpers", "logic", "pages", "views"]
    },
    "pages": {
      "element": "page",
      "does": "A screen. Directly in interface/ it stands alone, with one route; inside a layout it is one of its routes.",
      "holds": ["components", "dialogs", "helpers", "logic", "views"]
    },
    "views": {
      "element": "view",
      "does": "A part of a page or of the frame of a layout. When one of its scopes grows, it goes to a folder of its own.",
      "ownFolders": true
    },
    "dialogs": {
      "element": "dialog",
      "does": "A view laid over the page, instead of taking a place in it.",
      "ownFolders": true
    },
    "logic": {
      "element": "logic",
      "does": "Coordinates the use cases of the screen that holds it, and keeps its state."
    },
    "components": {
      "element": "component",
      "does": "A piece of the interface that is reused, and receives everything it shows."
    },
    "helpers": {
      "element": "helper",
      "does": "A pure function the interface needs, such as the sentence for a failure."
    },
    "shared": {
      "does": "What the whole interface shares, across screens.",
      "holds": ["components", "dialogs", "helpers", "injections", "logic"]
    }
  }
}
```

**What the map says is what there can be, not what there has to be** (§8.5): a screen without dialogs has no `dialogs/`, and nothing is missing. And folders are not created empty (*Components*, below).

**What a project adds**, with its `does` sentence, while still following the form:

- **what its interface shares and is not above**: `extensions`, `texts`, `outputs`… in the `holds` of `shared` (case F12);
- **what it puts inside `app`**: a `router`, some `styles`, its theme;
- **a container of a screen that is not above**, in the `holds` of `layouts` or of `pages`.

**What does not change**: the containers above, their types and who holds whom. If a project calls the pages `screens/` or the logics `state/`, its map says so and the tool checks it all the same, but it no longer follows this form, but one of its own (R3).

## 3. The first-level containers

**The Base fixes two things about interface/** (§4.4.1): **it never has business logic**, and everything it needs from `core/` it gets **through the consumers** (R13), created by the injections of the single **injections/** container (R1, §4.4.3). In an interface with screens, the first level is four containers:

| Container | What it holds |
|---|---|
| `app/` | The root of the application, the router and, if the framework has one, the theme. Its file is a composite barrel (R10; *Barrels, at every level*, below) |
| `layouts/` | **Screens with several pages, each one with its own route**, that share a frame; with their pages inside |
| `pages/` | **Standalone pages**: each one is a screen on its own, with a single route and no layout |
| `shared/` | **What is global to the whole interface** (§4.4.4): the injections, in `shared/injections/` (§4.4.3), and everything shared between screens (components, dialogs, logics, helpers) |

**`shared/` is the container for what is global in the map** (`global`). The Base lets **injections/** live directly in **interface/** or directly in the container for what is global (§4.4.3); this form puts it in `shared/`, because the injections are the most global thing the interface has.

**No two files of interface/ have the same name** (R53): a standalone page can be named like a layout, but then its views cannot repeat the names of those of the layout, because they would give the same files.

**Which pieces have their own logic**: **the layout and the page**, each one in its `logic/`. Logics have three scopes, and each piece uses those of its own scope and those outside it:

| Logic | Where it lives | Who uses it |
|---|---|---|
| **Global** | `shared/logic/` | Any piece of the interface |
| **Of a layout** | `layouts/<layout>/logic/` | The layout and **everything inside it**: its views, its pages and their pieces |
| **Of a page** | `<page>/logic/` | The page and the pieces inside it |

- **A page of a layout** uses its own logics, those of its layout and the global ones.
- **A standalone page** uses its own logics and the global ones: it has no layout.
- **A view, a sub-view or a dialog** have no `logic/` of their own: they use those of their screen, those of the layout that holds it, if there is one, and the global ones. A component uses none.

**`shared/` does not have a closed list.** In `shared/` goes **everything shared at the level of the interface**, also a helper or an extension: a new container is born when something is shared, and goes into the map with its sentence (case F12).

## 4. The pieces and their levels

| Piece | What it is | Navigates |
|---|---|---|
| **Layout** | A screen with **several pages, and each page is a route of its own** in the router. **It is a layout because its pages share something** (the navigation, a title, a button), and that goes **once, in the frame**. The route says which page is seen | **By routes**: changing page is changing route |
| **Page of a layout** | **One of the routes of its layout**, seen inside its frame. It is made of **views** | Inside, without routes, if it needs to |
| **Standalone page** | **A screen on its own, with a single route and no layout.** It is made of **views**. **It can navigate inside just like a layout** (something shared, painted once, and a view for each destination), **but its destinations are not routes**: changing destination does not change the route | Inside, without routes, if it needs to |
| **View** | A part of the page, made of **sub-views**. It can also place the shared view of its screen (case F2) | Inside, between its sub-views |
| **Sub-view** | The subdivision of a view, made of **view parts** | Inside, between its parts |
| **View part** | **The last level** | No |
| **Dialog** | **A view laid over others**: it opens over the page, on top of its views, instead of taking up a place. It lives in `dialogs/` | Like a view |
| **Component** | Interface that **is reused** | No |

**A layout and a standalone page can look alike**: both paint what is shared once and change what is below. **What separates them is the route.** In a layout, each destination is a page with its own route: it is opened through it, and the route says which one is seen. In a standalone page there is a single route: the page is opened, and which of its destinations is seen is kept by its logic (*The page, the view and the sub-view, inside*). **A page of a layout can also navigate inside**, in the same way, and it is still a single route.

**A page that does not navigate inside** shows all its views at once, each one in its place.

**The levels, in one line: page → view → sub-view → view part**, in a standalone page and in one of a layout alike. **Each level except the last can navigate between its own, inside; only the layout navigates by routes.**

**The levels are how far you can go, not an obligation.** A screen that only reaches views is fine, and so is one that reaches parts: each level is born when its criterion (below) asks for it, and not before.

**The page is the only entrance.** From outside a page you never reach a view, even less a sub-view, and even less a part. **They are divisions of the code of the page**, to share out responsibilities: they belong to it, and nobody else uses them (how this is ensured, in *Where each level lives*). **The only view several pieces share is that of their screen** (that of a layout, used by its pages, or the one two views of a page use), and **it does not leave it either** (*Who reads the logic*).

### 4.1 The criteria that tell them apart, without judgment

> **Layout or standalone page: is each destination a route?** If each destination has its own route, it is a layout, and each destination, one of its pages. If there is a single route and what changes is what is seen inside, it is a standalone page, even if it navigates inside just like a layout.

> **A layout always has pages.** If there are no routes to navigate, it is not a layout: it is a page, however big. Size is not a responsibility.

> **Two axes, and they do not mix.** View, sub-view and part are defined by **where they are**: it is the composition of a page. **What is used in more than one place is defined by being reused**, and is a component from the start, **if it reads nothing** (*A component is independent*). **If it reads the logic, it is a view of its screen, shared**: the level is said by what the piece does, and the place, by its scope (case F2). What does not exist is a view reused outside its screen.

> **Reusing is not replicating.** A view painted several times in its place (one per panel of a split screen) is still a view: it appears in a single place, and it is that place that is split.

> **A view that places another: scope or destination** (case F8). **What a single view paints inside itself is a scope of its own**, in its folder: a figure that only appears inside a canvas belongs to the canvas. **What is the destination of a navigation is a view of the page, and the page places it**: the active panel of a rail, the document a frame shows. The view that shows it paints what is shared (the strip, the frame) and receives what goes inside through a function that builds it, **without importing the view it shows**; the list of the destinations, if there is one, is composition and lives in the page. **So a view that only another view builds is one of the two**, never a view of the screen: that of the screen (case F2) is placed by two or more, counting its page and its layout.

> **Dialogs are their own category: `dialogs/`**, at the same level as `views/` and `components/`. **A dialog is a view laid over others**: it opens **over the page**, on top of the views below it, and **it is still a view** (a part of the screen, divided into sub-views and parts like any other). **If it is a view, why is it not in `views/`?** Because `views/` holds those that take up a place in the page, and a dialog takes up none: it appears on top of all of them and goes away. Separating them says, just by looking at the folder, which ones make up the page and which ones are laid over it. The type is `Dialog`, with the owner at the end (`NameDialogProjectsHome`). **Its scope is the usual one**: that of one screen, in `<screen>/dialogs/`; one that several screens open, in `shared/dialogs/` (`ConfirmDialogShared`).

**A sub-view** is **a destination of the inner navigation of its view**, **or a region of the view named by what the user sees**: a panel, a bar, a list, a section.

**A part** is a piece of a sub-view that **is a destination of the inner navigation of its sub-view**, **or is repeated inside it** (the row of a list), **or has its own state** (a controller, an animation, a scroll), **or is named as a piece of the sub-view** (its header, its footer).

**What meets none of them is not a piece**: it is how whoever holds them places its pieces (the column that stacks them, the padding between them, the separator). It stays in what its holder paints and carries no level name. **A piece, on the other hand, is never written inside what its holder paints**: it is a class, a method or a function (below).

### 4.2 Components

**Two scopes, and the scope decides where the file lives**, not whether something is a component:

| Scope | Where | When |
|---|---|---|
| **Global** | `shared/components/` | More than one screen uses it |
| **Of its screen** | `<screen>/components/` | Two sub-views, two views or the screen and one of its views use it. **It is what is global to that screen** |

**A view has no components.** What two sub-views or two parts share **is not left in one of them**: it is a component of their screen. That way each thing has a single place and is found without thinking: a part is in its sub-view; if more than one uses it, it is a component. A third scope, that of the view, would cost and bring nothing: the day a second view needed the same, the file would have to be moved and its imports rewritten.

**The folders of a screen are not created empty.** `components/`, `dialogs/` or `views/` appear when there is something to put inside: the map says what there can be, not what there has to be (§8.5). Only the fixed form exists from the first commit, because the Base fixes it (§3.4).

**A component does not have the levels of a view.** They are different cases: a view is a division of its page, and a component, a piece that is reused. **Its main file does follow the naming**, with its owner at the end: `ButtonComponentShared`, `ButtonComponentProjectDetail`. **And it is also subdivided if it grows a lot** (*How it is organized inside*, below), but **its inner pieces are not sub-views or parts**: they are named by their role, like an auxiliary class (§6.3.2 of the Base), with no level name.

**One file, one component**: two components do not share a file, and one used outside its file goes in its own (case F6).

#### 4.2.1 A component is independent

**A component receives everything through parameters**, and can be taken to another project with its folder without touching it inside. What it shows and what it does come from whoever uses it: the data, and what happens on press, as functions.

- **It reads nothing.** Neither a logic, nor an injection, nor what the project gives through context: what reading through context looks like depends on the framework. **Not through another either**: neither an extension, **be it of the context or of any other type**, that reads any of that or that uses the core, a helper or a package that acts outside, like an extension that navigates to the settings or one that opens a link; nor does it create, inherit or mix in something of another piece that reads it on its behalf; **and it does not matter how many steps are in between**. It can use another component that reads its own. What its own component gives through context is its own: its inner pieces can read it. **The logic is read by whoever uses it** (the page, the layout, the view or the sub-view), which passes it on (*Who reads the logic*).
- **It does not import the core.** **It is built to fit what it shows**: if it shows a title, it asks for a text, and does not care where it comes from. If a data rule has five pieces of data that are seen, the component asks for those five, each with its type, without knowing the data rule. A value of the core that only chooses (an enumeration) is replaced by one of the component's or by what it shows. **What decides a rule of the product is called by whoever uses it**, which passes it the result.
- **It does not import helpers.** What a helper writes (a sentence with the numbers of the core, a chosen color) reaches it ready made. A pure function that **only it uses** moves inside, as a piece of its own.
- **It does not import the texts of the project**: the sentences it shows reach it through parameters. With the texts inside, it could not be taken to another project.
- **It does not act outside: it notifies.** Navigating, opening a link or picking a file are decisions of the screen (where to go, which folder, what to do if it fails), and the same button on another screen would do something else: the component receives `onOpen`, `onPick` or `onGo`, and whoever places it decides.

**What it does use:**

- **The theme and the design values** (*The design values*, below): they are what the whole application looks like, not a piece of data of the component. When it is taken to another project they are replaced in a single place.
- **Other components**, of `shared/` or of its same screen: they are independent like it, so taking one means also taking those it uses, and nothing else. Forbidding it would force the controls to be copied inside each component.
- **The packages that paint** (a player, a viewer, an animation), with their dependency: what it paints is what the component is.
- **And it can give through context, never read**: giving something to what is below it is its output, as the theme does, and what it receives still reaches it through parameters. **What it gives is read by the views and the pages**, not by other components (case F4).

**Why.** What makes a component dependent is **what it reads without asking for it**. One that receives a type of the core has to be rewritten in another project; one that asks for a text does not: only whoever uses it changes. What it gives downward ties it to nothing.

#### 4.2.2 How it is organized inside

**The component is the head, from which everything starts**, and **everything of its own is in its folder**. Its data and its actions are normal parameters; **only a class that groups options goes apart** (its theme, its settings, its animations), so that whoever uses it passes only the ones they decide to use instead of an endless list of parameters. It can receive the animations as classes, or have them inside and choose one with an enumeration.

**Which of the three ways is used is decided by whoever writes it, according to how complex the component is.** All three comply with the Base, and its tests check them the same (§8.4): the containers, the barrels, the names and one main class per file.

1. **In a single file**, if it is not complex: the component and its classes, together.
2. **A single unit of code in several files, if it has some complexity**: the head is **the only unit**, and everything else goes in **its `container/`**, as part of the head, **one file per concept** (the theme, the settings, the animation) **with its variants inside its file**. No named containers: they would have their barrel, they would be another unit, and the component would end up made of two. **It only exists if the language lets a unit be spread over several files**; if not, you go from way 1 to way 3.
3. **Each file, its own unit, if it has a lot**: it needs named containers (§3.2.1). Each one has its barrel, and **each barrel exposes only what is used outside**: the head exposes the base class of the animation, which is the type of one of its parameters, and not its variants, which whoever uses it reaches through its constructors and never names.

```text
shared/components/button/                ← way 2
├── button_component_shared              ← the head and the only unit: the component, and the rest as part of it
└── container/                           ← sin barril (R9)
    ├── theme_button_shared              ← ThemeButtonShared
    ├── settings_button_shared           ← SettingsButtonShared
    └── animation_button_shared          ← AnimationButtonShared, cerrada, y sus variantes, privadas
```

**Its pieces do not carry `component` in the name**: the theme of a button is not a component (§6.2.4 of the Base). This same button, with its code and its animations, is built in both tutorials: [in Flutter](../../tutorials/flutter/kitsune-task-flow/07-the-layout.md#64-a-component-spread-over-several-files) and [in Jaspr](../../tutorials/jaspr/kitsune-task-board/04-what-responds.md#35-a-component-spread-over-several-files).

|  | 2 · One unit in several files | 3 · Each file, its own unit |
|---|---|---|
| What is private | The component sees what is private in its classes, and nobody else does | What the component uses has to be public |
| The variants of a concept | Private: outside they do not exist | Public, but their barrel does not expose them |
| A base class with variants | It can be closed, if the language asks for its variants in the same unit | Open, if the language asks for it |
| The imports | All in the head | Each file, its own |

**In all three, whoever uses it imports only the head**, which is its composite barrel (R10; *Barrels, at every level*, below): the central element that gathers the rest, as part of it or by importing and exposing. **Which mechanisms of the language each way is done with** depends on the language. **The classes a component receives are part of it**, not another main class, even if whoever uses it builds them (case F5).

### 4.3 What two pieces need from each other

**The chain is not broken**: a part belongs to its sub-view, a sub-view belongs to its view, and a view belongs to its page. The views are the page spread over files; the sub-views and the parts, the organization of a single view. **So nothing goes sideways** (case F14): when two pieces need something from each other, what they share goes out to its place, and neither knows the other.

- **State and data, in the logic.** One piece changes them and the other reads them. **What lives and dies with the piece** (a controller, a focus, a half-done gesture) **stays in it**; the data that has to outlive it, like the position to go back to when returning to the screen, goes to the logic.
- **What is painted in several places, in a component**, which receives through parameters what it shows and, as functions, what happens on press. Whoever places it reads the logic and passes it on. **If the shared piece reads the logic, it is split**: what it paints goes to the component, and what it reads stays with whoever places it.
- **A name, a list, a constant or a calculation, in a helper** (case F1), never in a static member of a piece (case F15) **nor loose in the file of a view** (case F17). **A piece has no public statics, except its entrance**: what builds it, like the `open` of a dialog. **And what a view declares loose, outside a class, if public, is a piece or an entrance**: a function that returns a piece, or a group of values with pieces inside, or the one that opens its dialog. What only it uses is private, even if a test reads it.
- **The type a view uses to pass data to its sub-views, in its own file**, in the `container/` of the view or in a folder of its own: a sub-view does not import the file of the view that contains it (§3.3.3 of the Base).
- **Only the owner composes**: the view places its sub-views, the sub-view its parts, and the page, its views; the shared view of a screen is placed by those who share it (case F2); the destination of a navigation is placed by the page (case F8). **A sub-view does not place another, not even its main one**, nor from the file of the view, where both live: there the view composes. **And the view places sub-views, not parts**: a part belongs to its sub-view. **Nor is it composed some other way**: a function of one scope that puts its pieces in the list of another also places them there (case F17), and that is done by whoever composes.
- **Nothing is mixed in** (case F16): what the states of two views repeat does not go to a behavior both inherit or mix in, because that way they know each other without naming each other, and what it paints and reads has neither level nor owner. **It is shared out like the rest**: the actions and what follows a gesture, to the logic, also what has to outlive the row where it started; what is painted in both, to a component; and what lives with each piece (its focus, what it shows), in each one. **It is not a helper either**: a helper does not read state.

**A piece is public only if another file uses it** (case F15): that of a scope with its own file is, because its view uses it. **Being named by a test does not make it public**: if a test needs to see a piece on its own, that piece is a scope, and it deserves its file.

## 5. The direction of the dependencies

**What is outside knows what is inside, and what is inside does not know who uses it**: the dependency rule of clean architecture, which the Base already follows between layers, taken inside `interface/`.

- **`interface/` knows `core/`, and `core/` does not know `interface/`** (R12).
- **On a screen**, the page knows its views, the view its sub-views, the sub-view its parts, and all of them use components. **The component is the innermost: it knows nobody** (*A component is independent*).
- **All the pieces point to the logic, and the logic knows none of them**: it does not import a view, a component or a dialog.
- **A helper is pure: it knows types, it does not read state.** It can use the types of a logic or of a component (they are further inside), but it does not read a logic, **nor receive a consumer or an injection**. If something in a helper needs to read it, **whoever calls it reads it** and passes it on; and if it also opens a dialog, it is a dialog. **If it needs a decision of the core in the middle of its work, it receives a function that gives it**, from data to data; whoever calls it builds it with the consumer its logic reads (cases F11 and F19).
- **What belongs to a screen can use `shared/`, and `shared/` nothing of a screen.**

**And another, different rule, where you go in by**: from outside, what is inside something closed is only reached through its door. Nothing outside a screen uses its pieces, and what is in a `container/`, which has no barrel, is only reached through the barrel of the container that has it (R8, R9, §3.3).

## 6. How each one navigates

### 6.1 Between screens: a screen does not know the router

**All navigation between screens goes through the router**, which lives in `app/`. **A screen does not import it**: it asks to go to another without knowing how its routes are declared, and breaking that inverts the dependency, because `app/` composes the interface, not the other way around. How a destination is named without importing the router depends on the router.

**Closing the dialog you opened is not navigating**: it goes back to what is below with its result. The framework says how it is closed.

### 6.2 The layout and its frame

- **The frame of a layout is declared once** and wraps its pages, which are its child routes. **The active page is derived from the route**: there is no manual state.
- **How a layout is entered is another matter, and the navigation decides it**:
  - **as a destination**: what was there before is destroyed;
  - **on top**: what was there before stays alive below, and going back finds it as it was. **Inside, you change page by replacing the top one**, without touching what is below; going back is not stored by hand, because the navigation stack is already the record of where you were. Opening it when already inside goes to its page, it does not stack another.
- **A layout opened on top of another screen does not destroy it** when changing page. How that is achieved depends on the router.

### 6.3 The page, the view and the sub-view, inside

**By state, in a logic.** The piece that navigates (the page, the view or the sub-view) keeps **which of its own is seen** in the logic of its screen, or in a logic local to the piece if it only matters to it (*`shared/` and the injections*). **What is shared (the navigation, the title) is painted by the owner once**, and below it, whatever applies. It is the same thing a layout does, without the router.

- **If what is seen has to last longer than the screen** (going back and finding the same section), the logic stores it where the project already stores its session. **Never in the route**: it would be a second source of truth for the same thing.
- **Without a nested router.** It would give the stack and the animation, but it is again a router, with its own separate state, for something that is not a destination.

## 7. Where each level lives and what it is called

### 7.1 Barrels, at every level

**Every named container has its barrel, and you go in by it** (R8, §3.3): it is **its only door to the outside**. **A normal barrel** only exposes what its container lets out; **a composite one** also contains its main element, and decides what goes out and what stays inside (R10, §3.3.2). Both appear at any level. **What decides which one it is is what is inside, not the level**: a folder that only groups has a normal one; the folder of an element, a composite one. A generated file does not count (§3.2.2): a logic with its generated file is still single-file.

**On a screen, each piece exposes this:**

| File | Barrel | What it exposes |
|---|---|---|
| `app` | Composite | The application |
| The layout, `<layout>_layout` | Composite, with a container | **Its pages**, because the router lives outside and has to be able to name them |
| The page, `<page>_page` | Composite, with a container | **Nothing**: nobody above needs its parts |
| `views_<page>`, with its layout after it if it has one; `components_<screen>`, `pages_<layout>`, `layouts_interface`… | Normal | What is used outside its folder |
| A view in a single file | Composite, single-file | The view |
| A view split by scopes | Composite, with a container | **Only the view**: its scopes do not leave it |
| A scope in its own container, while it is alone | Composite, single-file | What its view uses |
| The head of a component | Composite, single-file or with a container | The component, and the types of its parameters |
| A logic, with or without its generated file | Composite, single-file | The logic |

**A view is not a case apart**: it is one more element.

### 7.2 Each view, its own unit of code

```text
pages/<page>/
├── <page>_page                           ← the page (composite barrel)
├── components/                           ← what is global to the page
├── dialogs/                              ← its dialogs
├── logic/
└── views/
    ├── views_<page>                      ← barrel of the views
    ├── <view>/
    │   └── <view>_view_<page>            ← the view, with its sub-views and its parts
    └── <other>/                          ← when one of its scopes goes to its own file
        ├── <other>_view_<page>           ← the view: imports its scopes and does not expose them
        ├── <grows>/                      ← a scope that will grow: its own container
        │   └── <grows>_<other>_<page>    ← its own barrel while it is alone
        └── container/                    ← those that will not grow, if there are two or more; no barrel
            ├── <scope>_<other>_view_<page> ← its unit: a scope, its sub-views and its parts
            └── <scope>_<other>_view_<page>
```

- **Each view is its own unit of code**, in its file, **public and with its owner in the name**: `TaskListViewProjectDetail`. The page and the barrel of `views/` import it.
- **A view does not share a `container/` with its scopes**: its folder is that of an element, and its barrel is the file of the view (*Barrels, at every level*, above). **A `container/` behind a normal barrel groups several views**, and each one is a view.
- **Its sub-views, private, in the same file as the view**: `ListSubViewTaskList`. If a scope of the view goes to its own file, its sub-views go with it (*When the file of a view is split…* and *The split view…*, below).
- **The parts of a sub-view, always in the file of their sub-view**, with no more levels: `HeaderPartViewList`. **If a sub-view has so many parts that it asks for another file, what has to be split is the sub-view**: they are two sub-views, not one more level.
- **The folders of the scopes are folders of the view's own** (`ownFolders` in the map, §8.5): the map does not name them, and the Base checks them like any container.

**Why the view and not the page.** With the whole page as a single unit, all its views would share **a single space of private names** (two views could not each have their private `EmptyView`) and a single list of imports for all of them. Each view with its own unit is small, is tested on its own, and leaves the barrels of Kitsune intact.

### 7.3 When the file of a view is split: by scopes, when needed

**A scope stays in the file of its view**, tidy and with its pieces named by their level, **as long as the file is still simple and the scope is not going to grow**. **It goes to its own file when one of the two stops being true**, and it leaves whole, with its sub-views and its parts: the split is **by separation of responsibilities**. **Not by a number of lines**, which is not a criterion: what is looked at is **how complex the file has become** and **whether the scope will grow**. It is a judgment, made by whoever works on the view, with the usual question, and they leave it written in the plan of that work (case F10).

**Why not always.** Splitting has a cost: each scope in another file, with its public name and its chain of owners, and the view importing them. **It pays off when separating what changes for different reasons helps to work on it.** In a simple view with small scopes that are not going to grow, they are easier to find together, and separating them protects nothing.

**Where the one that leaves goes is said by the Base**, not by this document, and whoever takes it out chooses it according to whether that scope is going to grow. **`container/` is the last level** (§3.2.2): for what is a few simple elements that will not grow, and it only exists when there is more than one real file (R4, R7). **A scope that is going to grow goes to its own container**, with its folder: it starts with one file, which is its own barrel, and is subdivided when it asks for it (R5). **So there are three ways out, with a single question**: it stays, it goes to the `container/` of the view or it goes to its own container. **There is no written criterion of when it grows**, because there cannot be one: it is a judgment about each concept, made by asking *why would it grow?*, and from the start, not *"we will change it later"*. If a scope turns out to grow, the Base lets its container be changed without breaking anything.

**What a scope is**: a part of the view that **deals with a different thing** (its own data, its own selection, its own section) and that **changes for its own reasons**. It can have several sub-views.

- **An example of several that are split**: a format panel with a section for each thing that can be selected (image, table, chart). Each one changes when its own thing changes, and each one will grow with what can be done with it: **it is split, one per file**.
- **An example of several that stay**: a plain page with three small sections, each about its own thing, that are never going to grow. They are different scopes, **and they stay in the file of their view**, each one with its named sub-view.
- **An example of one**: an explorer with its tree, its create bar and its empty and failed states. It is all the tree: **it stays in one file**, whatever its size.

**The test of the scope: which request would make it change.** It is single responsibility in the words of whoever formulated it: *gather what changes for the same reasons; separate what changes for different reasons*, and the reasons are the people who ask for the changes. **If the project has its requests written down** (a document per feature), **two pieces governed by different documents are different scopes**. It is the test and not the definition: a single document can cover two scopes, and there the definition rules.

**When it is applied**: whenever a view is worked on. If, when touching it, it has several scopes together, that same work judges whether any of them has to leave, and the judgment, scope by scope, is written in its plan.

**What is split is the pieces, not the state** (case F9). When a view has state (a class with its variables and its methods) and its scopes go out to their files, **the state stays whole in its class**, in the file of the view: its variables are those of the piece (the focus, the scrolls, what lasts for a gesture) and its methods are the ones that use them, whichever scope they serve. **What leaves with each scope is what it paints**: its sub-views and its parts, and the methods that paint, which become functions. **A method that uses the variables of its class is a method** (*Class, method or function*, below): taking it out only turns it into a function that receives those same variables. What changes for different reasons already has its place outside the state (what belongs to the product, in the logic; the arithmetic, in pure pieces; the texts and the counts of a concept, in its helpers), and what remains is the glue between the gesture, the screen and the logic, which shares the variables. **A big state is organized, not split**: its members, in blocks by what they serve, each one with a comment that names it.

### 7.4 The split view: its file gathers its scopes

When it is split, **each scope is its own unit of code**, with its imports, and **the view imports them without exposing them**: the file of the view goes from being a single-file composite barrel to one **with a container** (*Barrels, at every level*, above), which gathers its scopes and only exposes the view. One that goes in its own container is imported **through its barrel**, like any named container, **and only from inside its view**: the file of the view is the door of its scopes, as a layout is of its pages, and from outside none is reached, not even through its barrel. Level by level: a nested container, only from inside the one that holds it (case F7).

**What is private is a concept, not a mechanism of the language.** A sub-view is private because nobody but its view uses it, wherever it is. **What protects it depends on where it is:**

- **In the file of its view**, what is private in the language: `ListSubViewTaskList`, private.
- **In its own file**, it is public to the language and still private as a concept. **Its name is that of its position** (R39, §6.2.1): a public name is unique in the whole project, and the position already says whose it is. The `board` scope of the `task_list` view of `project_detail` is called `board_task_list_project_detail` in its own container, and `board_task_list_view_project_detail` in the `container/` of the view; the class, the same as its file (§6.3): `BoardTaskListProjectDetail`, `BoardTaskListViewProjectDetail`. **The level does not go in the name of the file**: the position says it, because a file inside the folder of a view is part of that view. It is protected by **its name**, which says whose it is; **the barrel of its container**, which does not exist in a `container/` (R9), and that of its screen, which does not export it; and **two tests**: **going in by the barrel** (R8, §3.3: a scope, only from inside its view and through its barrel, level by level) and **the foreign piece** (nothing outside a screen imports a piece of it).
- **What does not cross files stays private to the language**: a part only its sub-view uses stays in its file, private, and carries its level (*Names*, below).

**Why each scope is its own unit, and not a part of its view's**, even if the language lets a unit be spread over several files: it would repeat with what is private in the language a protection the name and the tests already give, and in exchange each scope would lose its own imports. **A unit is spread over several files only when the language requires it**, like the subtypes of a closed class, which some languages ask for in a single unit: it is a case of the language, not of privacy. **Way 2 of a component is another case**, with another reason (*How it is organized inside*).

### 7.5 Class, method or function: what the piece needs decides

A sub-view or a part can be **a class, a method or a function private to the file**, and it is chosen by what it needs, not by how many there are:

- **A class**, if it has **its own state** (a controller, an animation, a scroll) **or reads the logic on its own**. Neither a method nor a function can have its own state.
- **A method**, if it has no state of its own but **uses what belongs to its owner**: the fields of its class. `listSubViewTaskList()`.
- **A function private to the file**, if it has no state of its own and **only needs what it receives**: `headerPartViewList(title)`.
- **All three carry the name of their level**, as the Base names the methods of a view with the positional rule (§6.4.1: `headerView()`, `formViewLogin()`). With it, a piece is as visible as a class, and none is hidden.
- **When splitting by scopes**, the classes and the functions move as they are to the file of their scope, and **what the view uses of it becomes public, with the name of its position**; **a method moves by becoming a function**, receiving what it used to take from its owner: a method belongs to its class, and the class stays. If the language lets a class be spread over several files, that is not used for this either: what is split is pieces, not a class. **The pieces that paint move**; the state of the view, with its methods, stays (case F9, above).
- **What is separated from what a piece paints has to be a piece**: a sub-view, a part or a piece with its role. **A method that only returns everything its class paints is not a piece**, and its content goes back to it. **If a change leaves a method like that when it used to have a reason, it is joined again.**
- **Outside a view, what returns a piece falls into something that already exists**, without a new category (case F1):
  - **in a component**, its inner pieces are named by their role (*Components*);
  - **in a page or a layout**: what is only the rest of what it paints is joined with it; a region with a name is a view or a sub-view; a dialog goes to `dialogs/`;
  - **and anywhere**: a pure mapping (which icon or which text something gets) is a **helper**; a piece of interface two pieces share, a **component** of their screen; one that only one uses, a **part** of it.

**What is lost without a class**: a method or a function does not show up as its own node in the tree of pieces when debugging, and the framework cannot reuse them without building them again. What else a piece gains by being a class depends on the framework.

### 7.6 Who reads the logic

**The page, the layout, the view and the sub-view read the logic; the part and the component receive what they show.** The page and the layout read it for their own business (what is seen, what they paint in their frame), and what a region paints is read by its view or its sub-view. A part can have its own screen state, but **it does not read the logic of its screen**. **If a part needs to read it on its own, it is a sub-view**: it has its own data, and that is what sets it apart.

- **Why**: the level says the responsibility. The sub-view is the owner of the data of its region, and the part, of how it looks. A part that receives its data is tested by giving it to it.
- **Reading further down rebuilds less.** If a part needs its own rebuild, **it becomes a sub-view**: the rule is not skipped.

**A component does not read the logic** (*A component is independent*). **What reads it and is shared by two views, or by two pages of a layout, is a view of their screen, shared** (case F2): it lives in `<screen>/views/<concept>/`, reads the logic and paints the component, which stays in `components/` reading nothing. It is the rule of the part taken one level up: if a part needs to read the logic, it is a sub-view; **if a component needs to read it, it is a view**.

- **Its limit, a single one: a view is only used inside its screen** (its page, or its layout and the pages inside). It is watched by the test that compares the name with the path of the file that uses it.
- **Watching something that changes outside** (a file on disk) **belongs to a logic**, and the view that paints reads it: what reaches the component is the value that changes (the path and its version), not the watcher (case F3).
- **What is given through context is read by the views and the pages** (case F4). A component can give it; if the one that needs it is another component, whoever places it passes it as a parameter.

**What a screen receives from outside**, from whoever opens it or places it, **is a type that already exists, whenever there is one**: a simple one, like the `id` of its route, or a data rule, which the screen reads directly, without a copy made for it (§4.4.1, §5.7). **If they are a few loose values, a group of named values**, if the language has it: a title and a path, each one with its own. Two texts without a name can be swapped without anything failing. **A type of its own, only if that is not enough**: the door declares it in its own file, with the name of a public member (*Names*, below). **That a door exports nothing of its own is about what it exports, not about what it declares**, and what an inner piece asks for is built by the screen, not by whoever opens it.

### 7.7 Names: the owner goes in the name

**Public names are given by the Base, by position** (R11, R39, §6.2.1, §6.3), and this form uses them as they are: each file carries every container that holds it up to the first-level one of `interface/`, and **the containers the map says group a type** (`layouts`, `pages`, `views`, `dialogs`, `logic`, `components`, `helpers`) **go in only as the type of the element the file is**. That is why **the owner always goes at the end**: the naming is what keeps a piece from being used where it does not belong, because it says whose it is. **The format is the language's** (§6 of the Base).

| Piece | Name |
|---|---|
| View of a standalone page | `TaskListViewProjectDetail` · `task_list_view_project_detail` |
| Page of a layout | `ProjectsPageHome` |
| View of a layout | `NavigationViewHome` |
| View of a page of a layout | `<View>View<Page><Layout>`: `ProjectListViewProjectsHome` |
| Logic, component or helper of a screen | `FilterLogicProjectDetail`, `EmptyComponentHome`, `DueHelperProjectDetail` |
| Dialog of a screen | `NameDialogProjectsHome` |
| What is in `shared/` | carries `Shared`: `TasksLogicShared`, `NumberFieldComponentShared`, `ConfirmDialogShared` |
| A scope in its own file | `BoardTaskListProjectDetail` in its container; `BoardTaskListViewProjectDetail` in the `container/` of the view (*The split view*, above) |
| A barrel | `views_project_detail`, `views_projects_home`, `pages_home`, `layouts_interface` (R11) |

- **The owner does not name itself**: a container named like the element that holds it is not repeated (§6.2.1). `ProjectDetailPage`, `ProjectDetailLogic` (in `logic/project_detail/`), `HomeLayout`.
- **The private levels, which the Base does not name**: **what is private carries only what makes it unique in its unit of code**, in the same order (concept, type, owner) and with its view or its sub-view as owner: `ListSubViewTaskList`, `HeaderPartViewList`. Outside it, it does not exist. This is how **the sub-view and the part** are named, the two levels that only exist in this form.
- **A private class that is not visual** (a bridge, an adapter, a listener) **follows the same positional order**: `ListenerWindowLogicShared`, not `WindowLogicSharedListener`.
- **The public members of an element** (its state, its enums, the theme or the configuration a component receives) **are named by their role, then the concept of their element and at the end its owner**, `<Role><Concept><Owner>`, and **never with the suffix of a Kitsune element** (§6.3.2): the theme of `ButtonRailComponentShared` is `ThemeButtonRailShared`; the state of `TasksLogicShared`, `StateTasksShared`. **The owner goes here too, and not only when it is repeated**: two `ButtonRail` components of different owners would each have their `ThemeButtonRail…`, and the name is public.

**That the page is the only entrance to its views is upheld by the name and its test**: a `TaskListViewProjectDetail` used from another screen reads as what it is, and the test compares the name with the path of the file that uses it. **Below the view it is also upheld by what is private in the language**, in its file, **and by going in by the barrel** (R8, §3.3), with what lives in its `container/`.

**A project that follows this form with existing code** declares what does not comply with it yet in the list of exceptions of its tests, which can only be emptied (§8.4), **with the work that empties it written next to it**, divided into blocks; in the meantime, each piece of work that touches a screen can take its own out, and **what is new is born with its owner**. **Why a piece of work of its own and not "little by little"**: a list that waits for someone to touch each screen does not move.

### 7.8 The names the technology gives

The Base respects what the technology names (§6.5). **What the framework and its packages name** is respected the same, even if this form does not list it.

- **Only the part the convention fixes is respected**, and the rest of the name is Kitsune's, with its owner. **The file is Kitsune's too**: it carries its folder, like any file (§6.2 of the Base).
- **The state of a logic is named by the project**, if the state manager does not fix what it is called: it carries its role in front, `StateTasksShared`.
- **What is stored to be passed to a piece is named by the project**: a padding stored as `cardPadding` does not have to be called `padding` because the parameter is.
- **The lists are an inventory, not a limit.** A package that is in none is respected the same if its documentation, its linter or its generator fixes a name, and the project notes it down in its own.

## 8. The design values

**The values the whole interface shares (the palette, the spacings, the radii, the typography) live in a single place, named by their role and not by their value** (`surface`, not `blue600`): the constants of `configs/constants/`, which is the layer of *"all the global technical configuration of the system"* (§4.2 of the Base), or the theme of `app/`, if the framework has one. Which of the two depends on whether the framework has a theme. **A value a single piece uses stays in it.**

## 9. `shared/` and the injections

**The injections are global, live in `shared/injections/` and are the only place that decides which service is used** (R14, §4.4.3). Nobody else creates a consumer or a service: the day a local service has to be replaced by an online one, the change is made in the injection and no screen notices.

**Only a logic reads them** (case F11): an element of `logic/`, however long it lives. It can be global, of a screen, or **local to a piece**: a logic that dies when no piece looks at it, or one for each piece that asks for it. **A view, a page, a layout, a component or a helper do not read an injection, and neither does the own state of a piece**: what they need from the core they read from a logic.

- **If there is already a logic that manages that screen** and what is needed fits with what it does, **it goes inside it**.
- **If it is something different**, another logic is created, even if it is small.
- **The own state of a piece** is for what belongs only to the screen: an animation, a text controller, the scroll.

**Why**: that way there is **a single door to `core/` in the interface**, without having to judge what is "simple". If a view reads injections, it ends up coordinating, which is the work of a logic. A small logic, which only passes a response on, is little code, and that it lives as long as its piece is already given by the state manager.

## 10. Failures: the key and the sentence

The Base states the principle (§5.3.1): **`core/` decides why it failed, and the interface decides how to say it**. Here are its forms in an interface with screens. Which one each project uses is up to it.

**The two forms of the key**, each one for its own purpose:

- **The type**, when the failure **carries data** or the interface **does something different** with it: a failure of its own that refines one of the five (§4.3) and carries its data as typed fields. For example, a conflict that says how many elements use what is to be deleted, or a failure that makes the startup close the window because another instance already has the same thing open. **And also when the reason is the same in every domain**, even if it carries no data: a code belongs to a domain, and the same reason written in each one would be ten identical codes. For example, that nothing is open, or that the data was stored by a newer version of the application, when that comes from a database all the services share.
- **A code of its own**, when **the only thing that changes is the sentence**: an enumeration of each domain, in its `rules/data/`, that implements the interface the taxonomy declares, `KeyFailuresResponseRule`. It is the form of the majority: a type would be a whole class to change one sentence.

The two are combined when needed: a failure of its own with data can also carry a code, which says in which operation it happened.

**`message` is optional** (§5.3.1): a failure is created with just its type, with its key or with its `message`. How that is written depends on the language.

The text of `message` is technical, in the language of the project (`language`, §8.5 of the Base), and **only when it adds something to the log**: the exception is already stored by the error boundary.

**The sentence, in a single place of the interface**: a helper in `shared/helpers/` that **resolves by the type and then by the code**, case by case and leaving none out, and that gives **a general sentence for each of the five types** for the failure without a key. That way, a new code without its sentence **does not compile**, if the language checks that no case is missing, or is seen by the test of the failures, and what is said before pressing and what is said if you insist come from the same place. **Nothing in the interface reads `message`.**

**Translation.** With a single language, the sentences are written in the code, like the rest of the text of the interface. With several, the texts go to the translation files of the framework, one per language, and the helper returns the sentence translated by its key. **What is not done is mixing**: an interface with some texts in its translation files and the rest in the code has two ways of having its texts.

**The content of the project is not a sentence for the person**, and stays in `core/`: *"Untitled"*, the name a new element is born with, the text of a template. It is in the language of the project the person edits, and not in that of the interface. **When the same word is used in both places, each one has its own**: the content carries its word in `core/`, and the interface says the same with its own, in a helper. Today they may say the same; the day the interface speaks another language, only its own change.

**What is checked about the failures**: two checks of the Base and one of this form.

1. **the interface does not read the `message` of a failure**, or a text constant of the taxonomy (§8.4);
2. **a failure of `core/` carries no written text**: neither a literal, nor the conversion of something to text, nor the message of what was caught; its data goes in the fields of a refined type (§8.4);
3. **each enumeration of codes of a domain has its path to the interface**: the helper of the failures resolves it, and leaves what it does not know in the general sentence. Inside each domain, the language can check that no code is missing; what it cannot check is that the whole enumeration is in the helper, because the codes are recognized by the interface they implement, not by a closed type.

**That `core/` does not write sentences for people some other way**, like a policy that returns why something is not valid as text, cannot be recognized by the shape of the code: it is looked at in review (§8.4).

**And the test is tested**: its last case gives each rule the code that breaks it (a `message` read in the interface, a sentence in a failure, a code without its path) and it has to see it.

## 11. Business logic does not go in the interface

**All business logic lives in core/.** This section defines how it is identified in the code of the interface and what the interface can do with a data rule.

The Base says that `interface/` **never implements business logic** (§4.4.1), and that the project writes how that logic is recognized in its technology (§8.4) (case F13). In an interface with screens, the most common form is this:

> **A file of the interface that builds a data rule of the domain, or transforms it with any of its methods that return another one (`copyWith`, `with…`), is editing the data**, and that belongs to the core. **Reading it, comparing it, measuring it or painting it is not**, unless the reading chooses on behalf of the product: then it is a rule, and goes to the core even if it only reads.

**Naming the type is not building it.** A pattern that destructures a data rule, in a language that has them, can be written the same as a construction, and only reads. Since the unnamed constructor of a data rule is private (R22), the interface could only build it with a named factory (`TasksDataRule.fromParts(…)`), and that is what is searched for, together with `copyWith` and `with…`.

**The inventory of the data rules.** Of what a data rule has with a body (its `static` members, its factories and its methods with parameters, except `copyWith`), the project declares what each one is, in the `inventory` list of its `kitsune.json` (§8.4, §8.5): **a factory, its stored form, a query, an auxiliary or a request**. R22 says what a data rule can have; the inventory says, of what it has, what the interface can call. A factory that only redirects to its constructor has no body, and it is not classified. **If the interface builds it to ask the core for something, it is declared as a request** (case F18), the only kind it admits.

**Calling a query of the data rule is not editing it.** R22 lets a data rule derive a value from its own fields, and one that points at another be resolved against it: which block a position names, which end of a selection comes first. **As long as it only reads, and the answer would not change if the product changed its mind.** The interface calls it as it reads a getter, if **the inventory** classifies it as a **query**. Two things are not:

- **Reading the stored form of a value**: what is stored is converted by the adapter (R24), and the interface reads it already converted, in a getter.
- **A function over outside data**, which does not read the fields of the data. That is why it is not a query, but it does not have to be a policy either: where a letter ends is said by Unicode, not by the product. **The question is whether it would change with the product**: if not, the interface uses the package that gives it (§4.5 of the Base) or a method of the data over its own fields; if so, it is a policy, even if it only reads.

**Building a data rule to ask the core for something is not editing it** (case F18), if both conditions are met:

- **The data rule exists in `core/`, and the core says it is built for that.** The interface does not invent data the core does not have: a type with the suffix of an element of `core/` **is** that element (§6.3 of the Base), and is only declared in `core/`. If `UsersDataRule` exists, the interface does not declare an `AdminDataRule` for itself. And of those that exist, it only builds the ones **the inventory** classifies as a **request**, through the factory that gives them.
- **What it carries is what the interface read or measured**: the position the person touched on the screen, what they selected, the measurements of what is painted. Only the interface knows that, and it passes it to the core through a consumer.

**What changes the content still belongs to the core**: a new block, a different text, a piece of data with another value. The interface asks for it through a consumer, and the core builds it.

**A loop that measures does not decide: it applies what the core gives it, and asks again when what was measured changes** (case F19). In some work measuring and deciding go together: distributing a text over sheets, placing the labels of a chart without overlaps, fitting the columns of a report. What is measured depends on the framework of the interface, and what is decided, on the product. **The place of the loop is decided by the measurement** (§4.5 of the Base): if measuring depends on the framework, the loop that measures and places lives in the interface, as a helper; if the project measures without it, in `core/infra/` behind its origin and its adapter, the loop goes to `core/`, and an app and a server share a single one. What the loop applies is given by the core:

- **Decisions arrive as decisions, not as parameters.** The loop does not receive "widows: 2" to apply the rule itself. It passes the core, through an immediate consumer (§5.6), what it measured (the type of the block, its lines, where each paragraph starts), and the core answers which lines go with the next one. That way the form of the rule also belongs to the core.
- **They are asked for again when what was measured changes**: a paragraph recomposed to the width of a gap has other lines. They are stored with what was measured, and the key is everything the policy reads.
- **They arrive as a function**: the loop is a helper, and a helper does not receive a consumer. Whoever calls it passes it a function that gives the decision, built with the consumer its logic reads (F11).
- **The policy always answers**: a loop has nobody to tell about a failure halfway, so the policy is total and the service answers with success.
- **Only the mechanics stay in the loop**: filling the sheet with what fits, opening another, that each sheet carries at least one box so that the loop ends. What would change if the product changed its mind (how many lines at least, what goes together, on which page a section starts, the narrowest gap where text is placed) is not written in the loop.

**`core/` never calls the interface** (R17): it does not declare contracts for it to fulfill, or receive functions. **If a decision cannot be given as a value**, because it asks to measure again, the core runs the loop by steps: the interface passes it the state and what was measured, and the core answers the next state and what has to be measured. It is more complex, and only needed when the above is not enough. **No test tells the mechanics from a decision**: it is looked at in review, with the question of R22.

**A fault that does not fit in the work in progress is declared, not hidden** (§8.4): it goes into the list of exceptions, with the work that will solve it written next to it.

## 12. The tests it recommends

**The Base is checked with its tests, and the map with its own** (§8.4, §8.5): the containers, the barrels, going in by the barrel, the names by position, one main class per file, the place of each container of `interface/`. **This form repeats none of them.** What it adds and the map cannot see are the tests below, and **a project that follows it adds them to its own** (§8.4): they are the ones that watch that a screen has the form this document says, and each one translates a case that put it to the test. **The examples come with them written.** What the framework brings is added by the project.

**Of a text, what counts is the code it carries inside**, and the rest is text. **They are a net, not a proof**: they read the text, and there will always be some far-fetched form they do not see. It is forbidden all the same, and is added to the test when it appears in real code.

- **A piece of a screen is only used by its screen**: comparing the name of what is imported with the path of the file that imports it, **or that exports it**, as the barrel above, `pages`, would. **And its door does not export it either**: a layout only exports its pages, and a page, nothing of its own.
- **Every private method or function of a view that returns a piece carries the name of its level** (`SubView`, `PartView`): the piece, also if it may be missing, or a list of them. What a piece is depends on the framework. Outside a view, *Class, method or function*, above, says it.
- **A view only has sub-views, and a sub-view only parts**, by the name of each level. **Every private class that is a piece** counts, by its superclass and not by whether its name says "View". **The state of a piece is not another piece**, but its other half, and carries no level.
- **The inner pieces of a component carry no level**: no private class or function of a `components/` carries `View`, `SubView` or `PartView`.
- **A name with the type of a piece is the main one of its file**: in `interface/`, a public name that says it is a logic, a component, a view… is that of the file, and there is one per file (§6.3.2). The state of `TasksLogicShared` is `StateTasksShared`, not `StateTasksLogicShared`; and two logics are two files. **If the concept of the file is named like a type, that word is the concept**: in `logic/layout/layout_logic_editor`, `EdgeLayoutEditor` does not say it is a layout.
- **Nothing goes sideways** (case F14): a public piece of a scope of a view (the folder of a scope, or its file in the `container/` of the view) is only used by that scope and by the file of its view, and in it, by the view, not by one of its sub-views; a part, not even by the view. **A scope is recognized by its place**, inside the folder of its view, not by its name. **Who uses it inside that file** is the last piece declared before: a class that is a piece, or a function or a method that returns one, and the state counts as its piece. A method with no level, like the one that paints, belongs to its class; what is declared without being a piece (a data class, an alias of a type, a group of values), to the view. **The view is recognized by its file**, `…_view_…` or `…_dialog_…`, not by its folder: a folder of `views/` can have several. **What is in the `container/` of the folder of a view is a scope**, even if its name carries `_view_`, and a normal barrel is not a view. **The type a view uses to pass data to its sub-views is not a piece**: if it is alone in its scope and the file of the view uses it, all of them use it.
- **A view that only another view builds is a scope of that other one, or a destination the page places** (case F8): who builds it is counted in all the code, pages and layouts included, by its name or a named constructor, not by a static member, a type or what it mixes in. If it is a single file and it belongs to another view, it fails, and the message gives the two ways out: a scope of whoever places it, or for the page to place it.
- **In `views/` and `dialogs/` nothing is declared to be mixed into other classes** (case F16).
- **A public piece of a view is used by another file of the code** (case F15): a type or a function that paints and that only its file uses is private.
- **A piece of a view has no public static members** (case F15), except what builds it, also with a named constructor. What it declares is looked at, not who uses it: what another file uses, only it uses or only a test uses fails all the same.
- **What is declared loose in `views/` and `dialogs/` and is public is a piece or an entrance** (case F17): a function that returns a piece, or a group of values with pieces inside, like those of a layer, which also counts in *Nothing goes sideways*; or, in a dialog, the one that opens it by building a piece of its file. **A function that calculates, that paints on a canvas, that reads the logic or that fills the list of another, and a public variable or constant, fail**: the calculation and the constant, to a helper; what reads state, to the logic; what places pieces, to whoever composes; what only its file uses, private. As with the statics, what is declared is looked at, not who uses it. **That it is a piece is said by what it returns, not by its name**: that of a scope in its own file is the one of its position, without the level (case F20).
- **No part reads the logic**: nothing with `PartView` in its name reads a logic (*What reading a logic looks like*, below).
- **Only a logic reads an injection** (case F11): outside `logic/` and `shared/injections/`, no file of the interface names what is declared in `shared/injections/`, whatever it is called.
- **A component is independent**: in a `components/` nothing of the core, of a `logic/`, of `shared/injections/`, of a helper, of a dialog or of the texts of the project is named, and no package is imported that the project declares as belonging to state, to navigation or as acting outside (navigating, opening a link, picking a file). The project declares the role in these tests; the layer of each package is already said by its `kitsune.json` (§8.4 of the Base, and *What reading a logic looks like*); **nor is an extension called, whatever its type, that uses any of that, nor is something of another piece that reads it created or inherited, however many steps are in between**, except what belongs to its own component. What the framework gives through context is added by the project. **The names it uses are looked at, not the barrel it goes in by**: a component goes into `shared/` by its own, like everyone (§3.3).
- **A helper does not read state**: it does not name what is declared in `shared/injections/` or a consumer (`…ConsumerRule`), and does not read a logic (*What reading a logic looks like*, below).
- **A logic does not know the pieces**: it does not import views, components or dialogs.
- **The interface does not build or transform the data rules** the project declares in `core/rules/data/` (the form of its business logic), **except through what the inventory of the data rules classifies as a query or as a request** (case F18). The data rules are read from `core/rules/data/`, without the enumerations, which are only compared.
- **Each enumeration of codes of a domain has its path to the interface** (*Failures*, above).
- **Each one says the file and the line**, and those of the components, the helpers and the logics are born without a list of exceptions. **The message carries the whole list, with how many there are**: when showing a long list, the test only writes the first 24.
- **They measure the code of the system, not its tests**: what they protect is the code that runs. A test mounts a piece on its own (a sub-view, a part of a scope) and has to reach it where it is, skipping the barrels that hide it from the rest of the screen; demanding the architecture of it would force it to test each piece through its whole view, or to open the scopes to the whole screen so that the tests can reach them.

**What reading a logic looks like.** The tests know no package: they look at the folders, the names Kitsune sets and what each file imports or names. But **reading a logic is not the same as naming one of its types**: a helper can use the type of the state of a logic, and not read it. **How it is read with a state manager is declared by the project** in these tests, like the role of its packages, and **the examples come with theirs written**, explained in their tutorial. What is not seen even that way is looked at in review.

## 13. Open cases

> **The cases sent to Kitsune that neither the Base nor this document covers yet.** Each project declares its own in its `kitsune.json` and sends them in an *issue* ([§1.4.1 of the Base](../../spec/01-introduction.md#141-a-case-the-base-does-not-cover)). Each one is here while it is being solved; with its answer, it moves to *Solved cases*.

*None for now.*

## 14. Solved cases

The cases that shaped this recommended form: the question, the answer and where it was written down.

| # | Case | Question | Answer | What remained |
|---|---|---|---|---|
| **F1** | **The private pieces outside a view.** The levels (view, sub-view, part) say what a piece is **inside a view**. But there are also methods and functions that return a piece **in the file of a page, of a layout or of a component**, and no level names them | In a component, does it have levels of its own? In a page or a layout, is it a view not taken out, the composition of its frame or a small piece? | **A component does not have the levels of a view**: its main file follows the naming, it is subdivided with the usual containers if it grows a lot, and its inner pieces are named by their role. **In a page or a layout**, each case falls into something that already exists: the rest of what it paints is joined with it, a region with a name is a view or a sub-view, a dialog goes to `dialogs/`, and a pure mapping, like the icon of each kind of something, is a **helper** | **No new category**: *Components*, *Dialogs*, *What is separated from what a piece paints* and *Outside a view*, above |
| **F2** | **What reads the logic and is shared by two views, or by two pages of a layout.** With an independent component, a piece that two views use and that reads the logic (a card with its actions menu) cannot be a component; and a view belonged, until here, to a single place | **A**: a view of their screen, shared, that reads and paints the component. **B**: each view reads on its own and passes it what it needs, and the actions are written once per view. **C**: the components of a screen can read its logic | **A**: the level is said by what the piece does, and the place, by its scope. **The limit, a single one: a view is only used inside its screen** | *Two axes* and *Who reads the logic*, above |
| **F3** | **The one that watches something that changes outside**, like a file on disk, to repaint the image that shows it. It was used by components that paint an image, which that way read logics without saying so | **A**: watching belongs to a logic, which gives the stamp of each file, one per path; the view reads it and passes the component the path and its version. **B**: a new category of "readers" in `shared/`, which only read and give the value to a function that builds what goes inside | **A**: the logic and the view already cover reading state; a piece that reads is a view, and no new category is needed | *Who reads the logic*, above |
| **F4** | **What is given through context to what is below**: a frame that gives its measurements to what is inside, a scope the layout puts around its pages | **A**: a component can give through context, never read; what it gives is read by the views and the pages. **B**: nothing through context, everything through parameters down to the bottom | **A**: what makes a component dependent is what it reads without asking for it, not what it gives downward. A scope that carries types of a logic is not a component: it is a view or a piece of the layout | *A component is independent* and *Who reads the logic*, above |
| **F5** | **The classes a component receives**: its theme, its settings, its animations. The Base says that a class used outside its file is no longer auxiliary (§6.3.2), and asks for one main class per file | Is each one another main class, in its own file, or is it part of the component? | **They are part of the component**, even if whoever uses it builds them: they can go in its file, or in others as part of its same unit of code. **Only what groups options goes apart**; the data and the actions are parameters | *How it is organized inside*, above |
| **F6** | **A file with two components inside**, neither with the name of the file: a list that scrolls and what is shown when there is nothing | Are they separated, or can a file have a family of components? | **One file, one component**: it is not like a page, which is split into levels. A family of two or three goes in the `container/` of its folder; one that grows, in a named container with its barrel | *One file, one component*, in *Components*, above |
| **F7** | **A view split by scopes as a single unit of code in several files**, which only served to keep its sub-views private to the language | Does it stay, or is each file of the `container/` its own unit? | **Each file, its own unit**: spreading the unit was not needed. What is private is a concept, and it is protected by the name, the barrel and the tests of going in by the barrel and of the foreign piece | *The split view: its file gathers its scopes*, above |
| **F8** | **A view that places other views.** A canvas paints inside its sheet the image, the table and the shape, which only it uses; a rail places the active panel of several; a frame places the document that applies. A view is made of sub-views, and the only view several pieces share is that of their screen (F2): those a single view uses fit in neither | **A**: what a single view paints inside itself is a scope of its own; what is the destination of a navigation is a view of the page, and the page places it. **B**: a view can place another view of its page. **C**: everything another view places is a sub-view of it | **A**: what only appears inside another view, with its data and its selection, is a scope; a panel with scopes of its own cannot be a sub-view, because a sub-view only has parts. With the page placing the destinations, *the page knows its views* and is again the only entrance | *A view that places another*, in *The criteria*, above |
| **F9** | **The state of a view with several scopes.** When a view is split by scopes, its sub-views and its parts go to the file of their scope, and a method that moves becomes a function; but it was not said what happens to **the state of the view** (its class, with its variables and its methods) when its methods serve several scopes. In a text editor, the state can have thousands of lines, with dozens of variables of the piece or of a gesture and more than a hundred methods that use them | **A**: the state stays whole in its class; its pieces are split, not its behavior. **B**: split it, with a controller or a behavior mixed in per scope | **A**: the state of the application already has its place in the logics, and a piece is a class with variables and methods. What changes for different reasons is already outside the state (the logic, the pure pieces, the helpers), and what remains shares the variables: it is organized, not split | *What is split is the pieces, not the state*, in *When the file of a view is split*, above |
| **F10** | **When a scope goes to its own file.** An earlier rule said *"each scope to its file"*, always, so that it was applied without asking | **A**: a judgment, with the usual question: the scope stays in the file of its view as long as the file is still simple and it is not going to grow, and leaves for the `container/` or its own container when one of the two stops being true. **B**: always to its file as soon as there is more than one | **A**: it depends on how complex the file has become; a simple page with three small scopes that are not going to grow gains nothing from separating them. It holds the same for the sub-views and the parts. What was already split stays, because it was judged that it would grow | *When the file of a view is split: by scopes, when needed*, above |
| **F11** | **Who reads an injection inside the interface.** The Base says that everything in the interface that needs `core/` receives the consumer from an injection (§4.4.1), but **does not say which piece receives it** | **A**: only `logic/`, with a hollow logic where only a response is passed on. **B**: any element, and in time a view ends up coordinating. **C**: you go through the logic, and reading directly is only valid for what is simple | **A**, with the logic as an element of `logic/`, however long it lives. **C was chosen first**, so as not to leave hollow logics; but C leaves a judgment (what is "simple") no test can watch, and a small logic that lives as long as its piece covers what is local without opening another door. **The own state of a piece is not a logic**: if it could read an injection, any view could. What does not change: the injections are global and are the only place that decides which service is used | **Nothing in the Base**: R3 leaves the form of `interface/` to the project. It is a rule of this form: *`shared/` and the injections*, above, with its test |
| **F12** | **What can go in `interface/shared/`.** It was taken for granted that it only admitted some folders, because that is how a distribution table listed it, and a shared helper was ruled out | Is there a limit? | **There is no such limit**: in `shared/` goes everything shared at the level of the interface, also a helper. The table says what there is, not what is allowed | **Nothing in the Base**: it already said so. **The lesson: a distribution table is an inventory, not a rule**; before saying that something *"is not allowed"*, the rule is cited. What a project adds to `shared/` goes into its map (*The map of screens*) |
| **F13** | **How business logic is recognized in the interface, and what is done with a fault that does not fit in the work in progress.** The Base says that `interface/` *"never implements business logic"* but not what that looks like; an edit that builds the data by hand calls no rule, and no test saw it | Which criterion makes it visible? And does a big fault go into the work in progress, get left for another, or get declared as a deviation? | **Building the data is editing it**: a file of the interface that creates or transforms a data rule has business logic; reading it, measuring it or painting it is not. **And the fault goes to a piece of work of its own, declared per file in the list of exceptions, with its work written down** | **The practice, in §8.4 of the Base**: each rule is translated into what the test can see, and a fault that does not fit is declared with the work that will solve it. **The form, here**: *Business logic does not go in the interface* |
| **F14** | **A sub-view that places another.** A format panel places in the section of a shape and in that of a table the marks of the text section; a canvas places inside its sheet pieces of other scopes of its view. F8 says what each one is, but not who places it | **A**: only the owner composes; what two pieces paint is a component, and what they share belongs to the logic. **B**: a scope can place the main piece of another one of its same view. **C**: what several scopes use goes up to a new common owner | **A**: the chain is fixed (a part belongs to its sub-view, a sub-view to its view, a view to its page), and the sub-views and the parts are the organization of a single view: if they cross, it is no longer known whose each one is. With B the scopes depend on each other; with C owners appear that do not exist | *What two pieces need from each other*, above |
| **F15** | **What is public in a view and does not cross files.** A sub-view that is public only so that the tests can find it, and names, lists or calculations that are static members of a piece and others use | **A**: public only what another file of the code uses; what is shared without being a piece, to a helper or to the logic. **B**: what the tests use also counts | **A**: a test that needs to see a piece on its own says that piece is a scope, with its file. A shared static member ties whoever uses it to the whole piece, and a helper is already the place of what is calculated. **So a piece has no public statics, except its entrance** | *What two pieces need from each other*, above |
| **F16** | **What the states of two views repeat.** The menu of a node, the same in a row of a tree and in a card of a board, with what each entry does: rename, delete in several steps, open a dialog, warn about a failure. What follows a gesture outlives the row where it started, so it lived in a behavior mixed into the states of both surfaces | **A**: it is not a place; the actions go to the logic, what the menu paints to a component, and what lives with each piece stays in it. **B**: yes, as a helper of its screen, with no level in the name | **A**: a mixed-in behavior that paints and reads the logic is a piece hidden inside two views, which that way know each other without naming each other (F14); a helper does not read state; and F9 already ruled out splitting a state that way. What has to outlive the piece is a piece of data, and its place is the logic | *What two pieces need from each other*, above |
| **F17** | **What a view declares loose without being a piece.** A function with no result of one scope that puts its pieces in the list of another, and the calculations of one scope (where the cursor falls under a point, the letters of a stretch) that another calls. *Nothing goes sideways* only looked at what paints or is a piece, so it did not see them | **A**: *Nothing goes sideways* counts any public name of a scope. **B**: as with the statics (F15), what a view declares loose and public is a piece or an entrance, and the rest goes to its place, whoever uses it. **C**: they are looked at by hand | **B**: this form already sent a calculation to a helper, whoever uses it; A lets through the calculation of a scope the file of its view uses, and C contradicts that the tests are a net to which what appears in real code is added. What returns pieces is a piece, even if they come in a group of values: what it returns says it, not its name (F20) | *What two pieces need from each other*, above |
| **F18** | **A data rule the interface builds to ask the core for something.** An editor converts the point the person touches into a position of the document, or measures what it paints so that the core decides what goes together. Only the interface knows that, but the form of F13 said that building a data rule is editing it | **A**: it is not built; the interface passes loose values and the core puts the data rule together. **B**: it is built, if the data rule exists in `core/`, the core declares it as a request, and it carries what the interface read or measured | **B**: what F13 protects is the content, and a touched position changes nothing; with A, each request asks for a consumer that only copies its values into a data rule. But **the interface does not invent data**: a type with the suffix of an element of `core/` only lives in `core/`, and what can be built outside is said by the inventory of the data rules, not by whoever uses it. **What only reads is a query**, if it reads its own fields or resolves its coordinates | *Business logic does not go in the interface*, above |
| **F19** | **A loop that measures and decides at once.** Distributing a text over sheets asks to measure halfway (how much of a table row fits in what is left, a paragraph recomposed to the width of the gap a figure leaves), and in rounds until nothing moves. Measuring depends on the framework; what goes together or on which page a section starts, on the product | **A**: the core declares contracts the interface fulfills, and the loop goes to the core. **B**: the decisions, to the core; the loop that measures and places, in the interface. **C**: everything in the interface | **B**: with A, the core invokes the interface, which is further up (R17); with C, the rules of the product stay in the interface (R41, §4.4.1). **The place of the loop is decided by what the measurement depends on** (§4.5), and the decisions reach it as decisions, asked for again when what was measured changes. If one cannot be given as a value, the core runs the loop by steps | *Business logic does not go in the interface*, above |
| **F20** | **The level in the name of a scope that goes to its own file.** Base 3.0 names each file by its position (R39, §6.2.1), and `sub_view` is the position of nothing: the search of a bar, `search_sub_view_top_bar_board`, did not comply | **A**: a `sub_views/` container inside the view, declared as the container of a type, so that the level comes from the position. **B**: the scope is named only by its position, and the level stays in the private names | **B**: the level is said by the position (a file inside the folder of a view is part of that view), and splitting a view does not require registering any special folder. The tests recognize a scope by its place, not by `SubView` in its name | *The split view* and *Names*, above; *Nothing goes sideways*, in *The tests it recommends* |
