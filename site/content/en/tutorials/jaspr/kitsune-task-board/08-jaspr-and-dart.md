---
source_hash: 22c7a3fe0ae47cd75197125772ac61eb3a6c5cb5033a008051a2b83685612fe5
title: "Jaspr and Dart"
version: "1.0"
spec: "3.0"
---
# 7 · Jaspr and Dart

**How [Kitsune for screens](../../../implementations/screens/kitsune-screens.md) is applied in Jaspr**, gathered in one place: what the framework adds, what the language adds and the packages this project uses. The previous chapters have been using it while building; here it is whole, to look things up. `kitsune_task_board` complies with it, and its tests in `test/architecture/` watch it.

**The Base rules, and after it Kitsune for screens, which the example follows in its map.** What this page says is how they are complied with in Jaspr, and each point says which rule it respects: if anything here contradicted one of the two, what is wrong is this page. What neither covers is an open case ([§1.4.1](../../../spec/01-introduction.md#141-a-case-the-base-does-not-cover)).

**Scope.** It is written for Jaspr's **static mode**, in which each page is generated as HTML when compiling. The **server mode** shares everything except **when** the pages are generated, which is on each request. The **client mode**, which generates no HTML, is left out until a project uses it.

## 7.1 The two environments

A Jaspr project runs in **two environments**, and almost everything there is to know comes from there:

| Environment | When it runs | What it can use | What it cannot use |
|---|---|---|---|
| **Generation** (server) | When compiling in static mode; on each request in server mode | `package:jaspr/server.dart`, `dart:io` | `package:web`, `dart:js_interop` |
| **Browser** (client) | When loading the page, in the `@client` components | `package:web`, `dart:js_interop` | `package:jaspr/server.dart`, `dart:io`, `dart:ffi` |

**What is shared** between the two uses `package:universal_web` and **checks `kIsWeb`** before touching the browser: during the generation, those calls do not exist.

**How it fits in Kitsune:**

- **`core/rules/` and `core/uses/` do not know that two environments exist.** They import neither Jaspr nor any API of an environment (R31: *"Data rules, policies, contracts and consumers never know the framework"*).
- **`infra/` can belong to one environment**: reading a file with `dart:io` belongs to the generation; a request with `package:web`, to the browser. Each implementation of `infra/` belongs to one, or to both if it uses something that works in both, like `package:http`. **What belongs to a single environment is imported with `@Import`** (below).
- **Everything that comes from outside goes through `infra/`, in both environments**: the disk while generating and the network in the browser. A `@client` component that needs a file of the site (a search index, a JSON) **does not request it itself**: it asks its logic for it, and the logic asks a consumer, like any screen (R13, R17, R18).
- **The injections do not choose by environment.** R27 says that an injection *"contains no business logic or conditions"*, so there is no `if (kIsWeb)` in an injection. A consumer used while generating is read **from generation code**, and its `infra/` can belong to the generation; one used in the browser is read **from browser code**, and its `infra/` belongs to the browser. If one day the same consumer is needed in both environments, its `infra/` has to work in both.
- **What the browser loads goes in by the same barrels as everything else.** The environment does not change §3.3: **from outside a container you go in by its barrel**, the one of the highest container that holds what is imported and does not hold whoever imports. A `@client` piece reaches `core/` by `core.dart`, `configs/` by `configs.dart` and what is shared in the interface by `shared_interface.dart`, just like a page. **No environment justifies going in by a lower barrel**: it would be skipping the only authorized access of the container above.
- **That is why everything the browser reaches compiles in the browser.** A barrel gathers pieces of both environments, and the browser compiles everything it reaches through its imports, even if it does not use it. So **a piece that needs a library of a single environment imports it with Jaspr's `@Import` annotation**: `@Import.onServer('dart:io', show: [#File, #Directory])` in a generation piece, `@Import.onWeb(…)` in a browser one. Jaspr generates, for the other environment, a stand-in that fails if called; and to use one of those classes as a type, its `…OrStubbed` version (`FileOrStubbed`). What only exists while generating and cannot be replaced (`package:jaspr/server.dart` and what imports it) lives in pieces the browser does not reach: `app/`, the layouts, the pages.
- **`configs/` reads the environment of the generation** (§4.2 of the Base) with what the language gives, without importing anything: the folder it is compiled from, from `Uri.base`, and the path it is published under, from a compilation definition (`String.fromEnvironment`), which works in both. **It neither reads nor writes files**: that belongs to `infra/`, and `dart:io` belongs to `core/` (§4.5), so `configs/` does not import it. What the browser needs reaches it as a parameter of what is hydrated.
- **What separates the environments is who instantiates, not what is imported.** Only the injections instantiate (R14), and **the injection the browser uses only instantiates pieces that work in the browser**. A `@client` piece never reaches, through the names it uses, a piece that imports with `@Import.onServer`: a test watches it (see *The tests*).

## 7.2 The root

```text
lib/
├── configs/
├── core/
├── interface/
├── main.server.dart            ← the startup file of the generation
├── main.server.options.dart    ← generated by Jaspr
├── main.client.dart            ← the startup file of the browser
├── main.client.options.dart    ← generated by Jaspr
└── generated/                  ← generated by Jaspr, if @Import is used
```

**Two startup files, and their generated files, at the root of `lib/`.** It is not an exception: §4.1 of the Base admits the startup file *"together with the files the framework requires at that level"*, and Jaspr looks for them there; what a tool generates does not count. **What §4.1 still forbids is complied with all the same**: no folder of its own next to the layers, and no logic file outside them. `generated/` belongs to Jaspr, which writes the stand-ins of `@Import` there: it is not edited and does not enter the structure. The two startup files only start their environment: the generation one mounts the `Document` with the application of `interface/app/`, and the browser one, `ClientApp`.

**Outside `lib/` Kitsune controls nothing** (§4.1 of the Base): the tests, the tools, the data and the rest follow the conventions of Dart and Jaspr. Jaspr uses `web/` there (what is served as it is: images, fonts, the favicon) and, if the project has documentation in Markdown, `content/` (see *The content*).

## 7.3 The screens in Jaspr

**The containers of `interface/`, the pieces and their levels are those of [Kitsune for screens](../../../implementations/screens/kitsune-screens.md)**, which the example follows in its map, also as to how far one can go: a screen of a site usually stays at views and sub-views, and can reach parts if its criterion asks for it. What Jaspr adds is this:

- **A layout is generated with each page.** In static mode each route is generated as its own HTML, so the frame does not stay alive between pages: it is generated with each one. **It is still a layout**, because what defines it is that its pages take turns inside it.
- **A piece is a Jaspr component** (a class that inherits from `Component`, or a method or a function that returns one) **and what it paints is its `build`**. Its state, `_<Component>State`, is the other half of the piece, not another one.
- **A piece is public if another file uses it, or if it is `@client`**: Jaspr names it from what it generates. **Its `@css` styles belong to Jaspr**, which gathers them, and count neither as static members nor as something loose (*What two pieces need from each other*, in Kitsune for screens).
- **A component can use the browser for its own business** (unfolding, copying the text it shows, moving), with the values of `configs/` and with other components.

### 7.3.1 Who reads the logic, and what is hydrated

**The page, the layout, the view and the sub-view read it**, as on any screen. **In Jaspr there are two moments**: while generating, the page and the layout read it to load their data (*Loading data while generating*, below); **in the browser, the piece that reads the logic is the one that is hydrated**, because **no function crosses from what is generated to a `@client` piece** (*What is hydrated*, below). So the view or the sub-view that reads the logic in the browser carries the `@client`, or is inside one that carries it, and from there it does pass functions to the component it paints.

### 7.3.2 Where the state lives

**Where Kitsune for screens says**: that of a single component, in its `State`; the one that crosses components or coordinates consumers, in `logic/`. **What Jaspr adds**: the `@client` pieces are hydrated separately, so **the state they share has to live above `ClientApp`**, in `main.client.dart`, where they all see it. How it is done with this project's, in *The packages of this project*, below.

### 7.3.3 The names Jaspr gives

The Base respects what the technology names (§6.5), and Kitsune for screens says how. In Dart and in Jaspr, the most common is this:

| Whose it is | What is respected | Example |
|---|---|---|
| Dart | An exception ends in `Exception` | `InfrastructureException` |
| Jaspr | **The state of a component is `_<Component>State`**; what is overridden and the startup files are called as it asks | `_TasksViewProjectBoardState`, `createState`, `main.client.dart` |

Only the part the convention fixes is respected: the rest of the name is Kitsune's. **What a package names**, in *The packages of this project*, below.

## 7.4 What is hydrated

**By default, nothing.** A component is generated as HTML and reaches the browser like that, with no code behind it. **`@client` is put only on the highest interactive component** of each part that needs it (a menu that opens, a question that unfolds): its children are hydrated with it and do not carry the annotation.

**Why.** A whole `@client` page sends the browser **all** its compiled code, even if only three pieces respond to something. And a `@client` page **cannot contain components that only exist while generating** (see *Loading data while generating*), so it would force the data to be loaded in the browser.

**What crosses from the server to the browser.** The parameters of a `@client` component are serialized while generating and read when hydrating: **only simple types** (`int`, `String`, `double`, `bool`, `List`, `Map`) **or a type of `interface/` with its `@encoder` and its `@decoder`**. Never a function, another component or a consumer.

**And never a data rule.** Putting `@encoder` on a data rule would tie it to the framework, and R31 says that *"Data rules, policies, contracts and consumers never know the framework"*. The Base solves it with R37: **the form in which data is delivered lives in `interface/`, never in the data rule**. This is a frontend, so **there is no presenter** (§4.4, §5.7): the component that is generated **reads the fields of the data rule** and passes the `@client` one only what it needs, in simple types or in a type of `interface/` made for it. The data rule is still the agnostic pivot.

## 7.5 Loading data while generating

When a page needs data **before** being generated (a list that comes from an external source), Jaspr gives components that only exist in the generation: `AsyncStatelessComponent` and `AsyncBuilder`, from `package:jaspr/server.dart`.

**The asynchronous component waits for a logic, never for a source.** Calling the source from the component (the example in Jaspr's own documentation) breaks R13 (*"interface/ only accesses core/ through consumer rules"*), R17 and R18 (the flow skips no steps). The right flow is the usual one:

```text
asynchronous component → logic of the page → injection → consumer → service → infra
```

**While generating, the entry point is the page** (§5.11): what it receives is not an action of the person, it is its own generation. **It passes it to its logic**, which invokes the consumer (R28) and processes the response like any other:

- **`SuccessResponseRule`**: the component paints with the data, or passes it to a `@client` one in simple types (see *What is hydrated*).
- **`FailureResponseRule`**: the logic decides, **by the type of the failure and exhaustively** (R30), whether the page is generated with a declared notice or the compilation fails. **It is never swallowed in silence**: a page published without its data and without saying why is a false piece of data.

## 7.6 The styles

- **The fixed styles of a component go in the component**, with `@css` over a static getter that returns its rules. Delete the component and its styles go with it.
- **With a selector of the component's own**: what is written with `@css` ends up in a global stylesheet, and a generic selector would step on others. **The root class is the name of the component in *kebab-case*** (`HeroView` → `hero-view`), **its parts carry `__`** (`hero-view__title`) and **its states, a class apart** (`is-open`, `is-active`). The name comes from the component, which is already unique by the naming rules, so there is no need to invent another or to check that it does not clash: a test watches it.
- **The `@keyframes` also carry the name of their component** (`features-view__pulse`): they go to the same global stylesheet as the classes and step on each other just the same.
- **Inline text (text with an `em` or a `span` in the middle) goes inside a `p`, an `h1`–`h6`, a `label`, an `li` or a `span`, never loose in a `div`.** While generating, Jaspr formats the HTML and only respects the spaces inside those tags: in a `div` it puts line breaks between the text and its elements, and a break before a comma is seen as a space (`jaspr/lib/src/dom/validator.dart`). A `@client` component hides it, because the browser paints it again; what is generated does not.
- **What is repeated in several pieces is a component**, with its styles, not a class that is copied.
- **The shared values are constants of `configs/constants/`** (*The design values*, in Kitsune for screens): Jaspr has no theme, and `@css` uses them by their name.
- **The global rules** (the reset, `html` and `body`, the fonts) go in `app/`, with the application.
- **Inline style, only for values that change** with the state or with a parameter. Never for what can be written with `@css`, nor for `:hover`, *media queries* or animations.
- **Generated CSS is not published without its source.** A stylesheet compiled by another tool and copied into the repository cannot be regenerated, and a class that is not in it **does nothing, without warning**. If a project uses a CSS tool, its source and its configuration live in the repository and are compiled with it.

**Why `@css` and not the classes of a CSS utility.** The analyzer reviews `@css`, which is Dart with types, and does not see a string of classes. And a single tool is left in the project.

## 7.7 The content

**Long text that does not change while the site is running** (manuals, tutorials, documentation) **is written in Markdown, in `content/`**, at the root of the package and outside `lib/`. What paints it (the template of a documentation page, its index) belongs to `interface/`.

**It is read through `core/`, like any source.** That the text does not change while the site is running does not take it out of the flow: what decides whether something goes through `core/` **is not whether it changes, but where it comes from**, and it comes from the disk, which is an external resource (§4.3). The flow is the usual one (R13, R17, R18):

```text
app/ → logic → injection → consumer → service → infra (reads content/) → origin → adapter → data rule
```

- **`infra/` reads the files**: the Markdown of each page and what is not a page, like the images. The origin keeps what it read as it read it (R23), and the adapter takes it to its data rules (R24): **a page is a data rule with its text**, its title, its headings and whatever its *frontmatter* says.
- **A data rule carries no paths of the disk.** Where a file is belongs to the source, and the data rule is agnostic of it (§5.7, R31). A path in a data rule would give the interface the means to read the file on its own.
- **What turns the Markdown into HTML only converts**: it receives the pages from the logic, and **nothing in the interface reads the disk or the network** to get them (R13).
- **What is written while generating** (the files the site serves besides its pages: a search index, a download) **also goes through `core/`**. The interface puts together what is delivered, because the form of the output is its own (R37), and a consumer writes it, whose `infra/` writes to the disk. Only simple values travel toward the source (R32).

**Reloading while writing.** With `jaspr serve`, a page that changes in `content/` is seen when the browser is reloaded, without starting again. It is a **continuous operation** (§5.6, R36):

- **`infra/` watches `content/`**, and each change arrives as a `ResponseRule` with the documentation read again.
- **The logic subscribes and keeps the new state**, and what converts the pages asks for them again.
- **Only in development** (`kDebugMode`): when compiling there is nothing to watch.
- **Whoever subscribes cancels the subscription** (R36): the logic, when Jaspr reloads the code (`onReassemble`).
- **Canceling stops it at once.** The service is not an `async*` that waits inside an `await for`: in Dart, canceling that subscription waits for its next `yield`, and the disk watcher would stay open until the next change. **It transforms the stream of `infra/`** (`asyncMap`), and its error is logged and emitted as a failure in `handleError` (§5.3).

## 7.8 The rules of Jaspr's API

They are Jaspr's, not Kitsune's. They are here because breaking them breaks the project even if the architecture is right:

- **What each environment imports**, as in the table of *The two environments*, and `kIsWeb` before using the browser from shared code.
- **`build` returns a single `Component`.** The `build` with `sync*` that returns a list is the old form.
- **Fragments, text and what is empty, with the dot shorthand**: `.fragment([...])`, `.text('...')` and `.empty()`.
- **Attributes with their typed parameter** (`href`, `src`, `onClick`) rather than with the `attributes` or `events` maps. A tag Jaspr does not have is written with `.element`.
- **A global event** (of `window` or `document`), with `web.EventStreamProviders`, which gives a typed `Stream`.

**Where they come from.** Jaspr publishes these rules as *skills* for code agents (`jaspr install-skills`), and they come with the package, in `skills/` inside its folder of the pub cache. **They are not installed**: an agent with them would have two sources on how to write the code, and one of them knows nothing about Kitsune. Its own example of loading data breaks R13. **They are read as a reference of the API**, and what matters is written above, adapted.

**And the `kitsune-screens` *skill* refers to this page instead of copying it**, as it does to the Flutter chapter. A copy would end up saying something else.


## 7.9 The code in Dart

Kitsune for screens says **what is separated, what is protected and who sees what**, without a language. In Dart it is done like this:

| What Kitsune for screens asks for | In Dart |
|---|---|
| A unit of code | **A library**: a file, with its imports |
| What is private | **`_` in front of the name**: private in its library. `_ListSubViewTaskList`, `_headerPartViewList(context, title)` |
| A barrel that exposes what others have | **A file that does `export`**, and only of what is used outside |
| A unit spread over several files | **`part` and `part of`** |
| A closed base class | **`sealed`**, with its subtypes in the same library; if they cannot be in it, `abstract` |
| A behavior that is mixed into other classes | **A `mixin`**, which is mixed in with `with` |
| A group of named values | **A record with names**: `({String title, String route})` |
| Going case by case without leaving any out | **An exhaustive `switch`** over an `enum` or a `sealed` class: a missing case does not compile |
| The format of the names (§6 of the Base) | **Folders and files in snake_case** (`task_list_view_project_detail.dart`), **classes and types in UpperCamelCase** (`TaskListViewProjectDetail`), **methods and functions in lowerCamelCase** (`_formViewLogin()`) |

- **`part`, only where Dart requires it or Kitsune for screens allows it**: the subtypes of a `sealed` class, which Dart asks for in a single library; the generated file of a piece (`.g.dart`); and way 2 of organizing a component inside, like [the button of stage 3](04-what-responds.md#35-a-component-spread-over-several-files). **A view split by scopes does not use `part`** (case F7): a `part` has no imports of its own, cannot have its own `part`s and is not imported.
- **A logic with a generated file cannot be a `part`**: it already has its own, its generated one.
- **A method does not move to another file**: Dart does not spread a class over several files. When splitting a view by scopes, a method that paints becomes a function (*Class, method or function*, in Kitsune for screens).
- **`message`, optional without breaking 2.0.** In Dart, optional positional parameters cannot be mixed with named ones, so `message` is **positional and optional**, and the key goes in through **a named constructor**:

```dart
const ValidationFailuresResponseRule();                       // only its type
const ValidationFailuresResponseRule.keyed(KeyOrdersDataRule.addressMissing);
const ValidationFailuresResponseRule('quantity <= 0');        // 2.0: still compiles
```

- **The tests measure `lib/`, not `test/`**, and **of a string, what it interpolates counts**, even if it carries another string inside: it is read by counting the braces, and the rest is text.

## 7.10 The packages of this project

**Kitsune for screens names no package** (§4.4.2 of the Base): this project uses [jaspr_riverpod](https://pub.dev/packages/jaspr_riverpod) for the state and [jaspr_router](https://pub.dev/packages/jaspr_router) for the routes, and with others the same rules are complied with. How they fit in:

- **A logic is a *notifier* with its *provider***, with Riverpod 3, as in the Flutter tutorial. **A `ProviderScope` wraps `ClientApp`** in `main.client.dart`, so all the `@client` pieces share it even if they are hydrated separately: it is the state that crosses pieces, above `ClientApp` (*Where the state lives*, above).
- **It is read with the context**: `context.watch(searchLogicBoardProvider)` and `context.read(searchLogicBoardProvider.notifier)`. In the browser it is done by the `@client` view or sub-view that reads the logic; while generating, by the page or the layout. Never a component, a part or a helper.
- **The injections are functions** of `shared/injections/` (`buildInjectionShared()`), and only the logics call them (F11).
- **The *provider* is written by hand** (`NotifierProvider`): with Jaspr 0.23, Riverpod's generator leaves `build_runner` recompiling in a loop. When `jaspr_builder` accepts a newer version of `analyzer`, the *providers* move to `@riverpod` without touching whoever reads them.
- **A layout is a `ShellRoute`** that wraps its pages, in `app/`. **A screen does not import the router**: it navigates with a link, and the route is given by a helper of `shared/helpers/` (`projectRoute(project.id)`), which the router and the screens use without knowing each other.

**The names they give**: the *provider* ends in `Provider`, also when written by hand (`searchLogicBoardProvider`). The state of a logic is named by the project: `StateSearchBoard`.

**Of each package, the Base only knows its layer**, and the project declares it in the `packages` list of its `kitsune.json` (§4.5 of the Base). The tool checks that each one is imported only in its own:

```json
"packages": {
  "jaspr_riverpod": { "layer": "interface", "why": "The state of the page, and the injections" },
  "jaspr_router": { "layer": "interface", "why": "The routes" }
}
```

**What each one is for a screen is known by the project's tests**, because Kitsune for screens knows no package (*What reading a logic looks like*, in Kitsune for screens): those of the example know that **reading a logic** is a `context.watch`, a `context.read` or a `context.listen`.

## 7.11 What its tests watch

Besides those of the Base and those of Kitsune for screens, the project's tests watch what Jaspr adds:

- **`core/rules/` and `core/uses/` do not import `package:jaspr`, `package:web`, `package:universal_web`, `dart:js_interop` or `dart:io`.** `infra/` imports what belongs to its environment, and of Jaspr only its `@Import` annotation (R31, R16).
- **What the browser reaches through its imports does not directly import `package:jaspr/server.dart`, `dart:io` or `dart:ffi`**: if a piece needs it, it imports it with `@Import.onServer`. And what the generation reaches does not directly import `package:web` or `dart:js_interop`.
- **From a `@client` piece, following the names it uses, no piece that imports with `@Import.onServer` is reached**: the browser instantiates nothing of the generation (R14).
- **`interface/` does not read the source**: it imports neither `dart:io` nor what `infra/` uses to read, and makes no requests (`fetch`) (R13). What reads the disk or the network with a package is declared by the project as a package of `core/` in `kitsune.json` (§4.5), and the tool watches it.
- **A `@client` component does not receive a data rule** as a parameter (R31, R37).
- **An asynchronous generation component names nothing of `core/` except what its logic gives it**: neither consumers, nor injections, nor `infra/` (R13, R18).
- **A piece is recognized as a component**, by its superclass or by what it returns; **a `@client` piece is public even if only its file uses it**, because Jaspr names it from what it generates; and **its `@css` styles do not count** as static members or as something loose (*The screens in Jaspr*).
- **The root class of each component is its name in *kebab-case***, and its `@keyframes` carry it in front (*The styles*), also in the parts of a component spread over several files.

## 7.12 Starting the site from an agent

**An agent compiles and serves the site before delivering its script**, to see that it is generated and what the server says ([the agent's method](../../../agents/agent/method.md), §4.3). In Jaspr there are four things to know, and the agent's setup notes them in the project's settings:

- **`jaspr build` compiles what runs in the browser and, in static mode, generates every page.** A page that is not generated, or an import the browser cannot reach, shows up here and not in the tests. If the project has a step after building, like writing what is not a page, it is run too.
- **`jaspr serve` is started in the background**, with its output to a file, and the agent waits until it says it is serving. Then each page the branch touched is requested, by its address, and the output is read looking for `Exception`, `Error` or a page that is generated empty.
- **The `@client` pieces only run in the browser.** If the agent has a browser at hand, it opens the pages and reads their console; if not, the script covers it.
- **It is stopped completely before building again.** `jaspr serve` starts other processes, the `build_runner` one and the development web server, and a live one holds their ports: all of them are stopped, not just the first. **`jaspr build` uses that same port** to generate the pages, so with the server running it fails.
