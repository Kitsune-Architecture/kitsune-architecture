---
source_hash: 904f2010c84640fd273b49e5f45062c8459d4d1c0cc1ba5060286662e2bab5e7
title: "Flutter and Dart"
version: "1.0"
spec: "3.0"
---
# 10 · Flutter and Dart

**How [Kitsune for screens](../../../implementations/screens/kitsune-screens.md) is applied in Flutter**, gathered in one place: what the framework adds, what the language adds and the packages this project uses. The previous chapters have been using it while building; here it is whole, to look things up. `kitsune_task_flow` complies with it, and its tests in `test/architecture/` watch it.

**The Base rules, and after it Kitsune for screens, which the example follows in its map.** What this page says is how they are complied with in Flutter: if anything here contradicted one of the two, what is wrong is this page. What neither covers is an open case ([§1.4.1](../../../spec/01-introduction.md#141-a-case-the-base-does-not-cover)).

## 10.1 The pieces in Flutter

**A piece is a widget.** A view, a sub-view, a part, a dialog, a component or a page is a class that inherits from a widget, or a method or a function that returns one: a `Widget`, also if it can be null, a list of them or a `PreferredSizeWidget`. **What it paints is its `build`.**

- **A piece with its own state** (a controller, an animation, a scroll) **is a `StatefulWidget`**, and its state, **`_<Widget>State`, which inherits from `State<…>`, is the other half of its widget**, not another piece: it carries no level.
- **A piece that reads the logic on its own is a class**, in the form the state manager asks for (*The packages of this project*, below). A method or a function cannot.
- **The pieces of a package that inherit from a widget are widgets**, and count the same.
- **A fixed piece that never changes gains something by being a `const` class**: Flutter does not build it again. A method or a function cannot be one; a piece whose data comes from its owner is rebuilt with it all the same.

## 10.2 The context

Flutter gives things **through context**: what is above in the tree gives it to what is below, and what is below reads it from the `BuildContext`.

- **Reading through context** is an `of(context)` (that of the theme, that of the measurements, one of the project), a `dependOnInheritedWidgetOfExactType`, or **an extension of any type that calls one of them**. A component reads none of that from the project, **not through another one either, however many steps are in between** (*A component is independent*, in Kitsune for screens). **The `of(context)` of its own component is its own**: its inner pieces can read it.
- **What a component does read is the theme** (`Theme.of(context)` and the extensions of the theme): it is how the whole application looks, not a piece of data of the component.
- **Giving through context is an `InheritedWidget`** (case F4): a component can give something to its `child`, never read. What it gives is read by the views and the pages.
- **If a component searches upward, it says the type** (`dependOnInheritedWidgetOfExactType<FrameComponentShared>()`): without it, whose the thing it reads is cannot be seen.

## 10.3 Navigating in Flutter

- **Never `Navigator` to change screen**: the router does that (*How each one navigates*, in [Kitsune for screens](../../../implementations/screens/kitsune-screens.md)).
- **`Navigator` only to close the dialog one opened**: `Navigator.of(context).pop(result)` is the standard form of `showDialog`, not a change of screen.
- **Without a nested `Navigator`** to navigate inside a page: it would give the stack and the animation, but it is again a router, with its own separate state, for something that is not destinations.

## 10.4 The names Flutter gives

The Base respects what the technology names (§6.5), and Kitsune for screens says how (*The names the technology gives*). In Dart and in Flutter, the most common is this:

| Whose it is | What is respected | Example |
|---|---|---|
| Dart | An exception ends in `Exception` | `InfrastructureException` |
| Flutter | **The state of a widget is `_<Widget>State`**, and what is overridden is called as the framework asks | `_TextDialogSharedState`, `createState`, `build` |
| Flutter | **A class of these families ends as Flutter names its own**: `Intent`, `Action`, `CustomPainter` (`…Painter`), `CustomClipper` (`…Clipper`), `GestureRecognizer` (`…Recognizer`), `ScrollPhysics` (`…Physics`), `ScrollBehavior` (`…Behavior`) and `TextInputFormatter` (`…Formatter`) | `_SaveSummaryIntent`, `_RulerPainter` |

- **Only the part the convention fixes is respected.** In `_TextDialogSharedState`, Flutter gives the `_…State`, and `TextDialogShared` is Kitsune's name.
- **In a class of those families, the suffix goes at the end, and what comes before follows Kitsune's order, with its owner**: `SaveSummaryEditorIntent`, `_OverlayManuscriptPainter`. If it has its own file, the file carries Kitsune's name, without that suffix. **The list of families is closed**: a class that inherits from something else (a `ChangeNotifier`, a delegate, one of a package) is named by the project, because Flutter does not always name its own the same way or because nobody has written it down: `_ListenerWindowLogicShared`.
- **What a package names**, in *The packages of this project*, below.

## 10.5 Failures: the translation

Kitsune for screens says where the sentence of a failure is: in a helper of `shared/helpers/` (*Failures: the key and the sentence*). **With several languages, Flutter's form is `gen_l10n`**: the texts go to one `.arb` file per language, and the helper returns `l10n.addressMissing` instead of the sentence. It asks a `BuildContext` for the translations, so whoever turns the failure into text does it with one at hand.

## 10.6 The design values

**The values the whole interface shares live in the theme**, in `app/` (*The design values*, in Kitsune for screens): the palette, in its `ColorScheme`, and what the theme does not have, in its extensions (`ThemeExtension`). The pieces read them from the theme. A value only the configuration shares, and not the theme, is a constant of `configs/constants/`.

## 10.7 Measuring

**What is measured on the screen depends on Flutter**: `TextPainter` for the text, the size of what is painted. That is why a loop that measures and places lives in the interface, as a helper, and the decisions reach it from the core (case F19, in Kitsune for screens). If the project measures without Flutter, the loop goes to `core/`.

## 10.8 The code in Dart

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

- **`part`, only where Dart requires it or Kitsune for screens allows it**: the subtypes of a `sealed` class, which Dart asks for in a single library; the generated file of a piece (`.g.dart`); and way 2 of organizing a component inside, like [the button of stage 6](07-the-layout.md#64-a-component-spread-over-several-files). **A view split by scopes does not use `part`** (case F7): a `part` has no imports of its own, cannot have its own `part`s and is not imported.
- **A logic with a generated file cannot be a `part`**: it already has its own, its generated one.
- **A method does not move to another file**: Dart does not spread a class over several files. When splitting a view by scopes, a method that paints becomes a function (*Class, method or function*, in Kitsune for screens).
- **`message`, optional without breaking 2.0.** In Dart, optional positional parameters cannot be mixed with named ones, so `message` is **positional and optional**, and the key goes in through **a named constructor**:

```dart
const ValidationFailuresResponseRule();                       // only its type
const ValidationFailuresResponseRule.keyed(KeyOrdersDataRule.addressMissing);
const ValidationFailuresResponseRule('quantity <= 0');        // 2.0: still compiles
```

- **The tests measure `lib/`, not `test/`**, and **of a string, what it interpolates counts**, even if it carries another string inside: it is read by counting the braces, and the rest is text.

## 10.9 The packages of this project

**Kitsune for screens names no package** (§4.4.2 of the Base): this project uses [Riverpod](https://riverpod.dev) for the state and [go_router](https://pub.dev/packages/go_router) for the routes, and with others the same rules are complied with. How they fit in:

| Kitsune for screens says | With Riverpod and go_router |
|---|---|
| A logic, in the `logic/` of its scope | A *notifier* with its *provider*; `autoDispose` if it dies when nobody looks at it, and a parameter (`family`) if there is one per piece |
| An injection | A `Provider` in `shared/injections/` |
| Only a logic reads an injection (F11) | Only a *notifier* of `logic/` does `ref.watch` or `ref.read` of an injection |
| The piece that reads the logic | `ConsumerWidget`, `ConsumerStatefulWidget` or `HookConsumerWidget`; never a component or a part |
| A helper does not read state | It does not receive a `WidgetRef` or import a *provider*: what it needs reaches it as a function (F19) |
| A layout, with its pages as routes | A `ShellRoute`, not a `StatefulShellRoute`, when it opens on top of another screen: the latter destroys the one below |
| A screen does not know the router | The routes are declared typed in `app/router/`, but they are navigated by name: `context.pushNamed(ProjectDetailPage.name)` |

**The names they give**: the *provider* ends in `Provider` (`tasksLogicSharedProvider`), and a typed route in `Route` or `RouteData`. The state of a logic is named by the project: `StateTasksShared`.

**Of each package, the Base only knows its layer**, and the project declares it in the `packages` list of its `kitsune.json` (§4.5 of the Base). The tool checks that each one is imported only in its own:

```json
"packages": {
  "flutter": { "layer": "interface", "why": "The framework of the interface" },
  "hooks_riverpod": { "layer": "interface", "why": "The state of the screens, and the injections" },
  "riverpod_annotation": { "layer": "interface", "why": "The logics, generated" },
  "go_router": { "layer": "interface", "why": "The routes" }
}
```

**What each one is for a screen is known by the project's tests**, because Kitsune for screens knows no package (*What reading a logic looks like*, in Kitsune for screens). Those of the example know that **reading a logic** is being a `ConsumerWidget`, a `ConsumerStatefulWidget` or a `HookConsumerWidget`, or receiving a `WidgetRef`, and that **a component does not import** the state package or the navigation one.

## 10.10 What its tests watch

Besides those of the Base and those of Kitsune for screens, the project's tests watch what Flutter adds:

- **A piece is recognized as a widget**: by its superclass, in a class, and by what it returns, in a method or a function (*The pieces in Flutter*). **The state of a widget carries no level.**
- **A class of a Flutter family ends like it** (*The names Flutter gives*), by its superclass.
- **In a component, nothing reads what belongs to the project through context**: neither an `of(context)`, nor an extension that calls one, except those of its own component and the theme; and if it searches upward, it says the type (*The context*).
- **`interface/` shows a file from the disk only in a declared file** (`Image.file`, `FileImage`, `ImmutableBuffer.fromFilePath`), with the path `core/` gives (§4.5 of the Base).

## 10.11 Starting the app from an agent

**An agent starts the app before delivering its script**, to see that it compiles, that it opens and what its console says ([the agent's method](../../../agents/agent/method.md), §4.3). In Flutter there are two things to know, and the agent's setup notes them in the project's settings:

- **`flutter run` crashes from a session without an interactive console** ("Lost connection to device"), because it waits for its keys on standard input. It is not a failure of the app. What holds up is compiling (`flutter build <windows | macos | linux>`, or `flutter run` until it finishes compiling) and then launching the executable it leaves in `build/<platform>/`, with its output to a file, checking that the process stays up and reading that output, looking for `Exception`, `Error`, red screens, `setState() called after dispose` or a provider read after being disposed.
- **It is closed completely before building again**: a live instance locks the executable, and the next build fails without saying why.
