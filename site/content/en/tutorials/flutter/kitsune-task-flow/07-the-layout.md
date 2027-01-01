---
source_hash: 1b785398794304d2be980d9a6048df46f3d2f96ac587473ca650f70c2a763450
title: "Stage 6 · The layout"
version: "1.0"
spec: "3.0"
---
# Stage 6 · The layout

> **Screens**: [the containers of `interface/`](../../../implementations/screens/kitsune-screens.md#3-the-first-level-containers) and [the layout, with the router](../../../implementations/screens/kitsune-screens.md#62-the-layout-and-its-frame).

**Goal**: a frame with tabs. It is worth telling apart two things that sound alike: **a page is a single route**; **a layout is a screen navigated by pages that are routes**, and that share something (here, the navigation), which goes **once, in the frame**. The `home` layout has two pages: Projects and About.

```text
layouts/home/
├── home_layout.dart            The frame, and the entrance of its pages
├── views/navigation/           NavigationViewHome: the rail or the bar
└── pages/
    ├── projects/               ProjectsPageHome, with its logic and its view
    ├── about/                  AboutPageHome
    └── pages_home.dart
```

## 6.1 The frame

The layout receives the active page and puts it next to its navigation: **a rail when the screen is wide** and **a bar at the bottom when it is narrow**. **The active tab is derived from the route**: there is no hand-kept state that could get out of sync. And when another one is chosen, it navigates **by name**:

<!-- include kitsune_task_flow:lib/interface/layouts/home/home_layout.dart#layout -->
```dart
/// `home` layout: the frame its pages share, the navigation.
///
/// It is a `ShellRoute` (`app/router/home/`): it receives the active page
/// ([child]) and places it next to its navigation, a rail when wide and a bar
/// when narrow. **The active tab is derived from the route**: there is no
/// manual state.
class HomeLayout extends StatelessWidget {
  /// Constructor.
  const HomeLayout({required this.child, super.key});

  /// Active page (given by the `ShellRoute`).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final selected = location.startsWith(AboutPageHome.path) ? 1 : 0;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    // Between screens, by name: never `Navigator` to change route.
    void select(int index) => context.goNamed(
      index == 1 ? AboutPageHome.name : ProjectsPageHome.name,
    );

    final navigation = NavigationViewHome(
      selected: selected,
      onSelect: select,
      wide: wide,
    );

    return Scaffold(
      body: wide
          ? Row(
              children: [
                navigation,
                const VerticalDivider(width: 1),
                Expanded(child: child),
              ],
            )
          : child,
      bottomNavigationBar: wide ? null : navigation,
    );
  }
}
```

**The file of the layout is the entrance to its pages** (it exports `pages/pages_home.dart`): once again a composite barrel, the idea of [stage 0](01-the-ground.md).

The navigation is **a view of the layout**, `NavigationViewHome`: its pages use it through the frame and it does not leave it. It reads nothing: the layout tells it which tab is active and what to do when another is chosen.

![The list of projects, narrow: the bar at the bottom](images/projects_narrow.png)

## 6.2 The routes of the layout

**A layout is a `ShellRoute`**: the frame is declared once and wraps its pages, which are its child routes. Its routes live in `app/router/home/`, **apart from those of the standalone pages**, and the app's router joins the two ([stage 3](04-navigation.md#31-the-router)).

<!-- include kitsune_task_flow:lib/interface/app/router/home/home_router_app.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/layouts/layouts_interface.dart';

part 'home_router_app.g.dart';

/// Routes of the `home` layout: the shell and its child pages.
List<RouteBase> get homeRouter => $appRoutes;

/// Shell of the `home` layout: wraps its pages with the navigation of the
/// layout.
@TypedShellRoute<HomeShellRouteData>(
  routes: <TypedGoRoute<GoRouteData>>[
    TypedGoRoute<ProjectsRoute>(
      path: ProjectsPageHome.path,
      name: ProjectsPageHome.name,
    ),
    TypedGoRoute<AboutRoute>(
      path: AboutPageHome.path,
      name: AboutPageHome.name,
    ),
  ],
)
class HomeShellRouteData extends ShellRouteData {
  /// Constructor.
  const HomeShellRouteData();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      HomeLayout(child: navigator);
}

/// Projects tab.
class ProjectsRoute extends GoRouteData with $ProjectsRoute {
  /// Constructor.
  const ProjectsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProjectsPageHome();
}

/// "About" tab.
class AboutRoute extends GoRouteData with $AboutRoute {
  /// Constructor.
  const AboutRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AboutPageHome();
}
```

![The "About" page](images/about.png)

## 6.3 What is shared: `shared/`

> **Screens**: [the components](../../../implementations/screens/kitsune-screens.md#42-components).

`shared/` is **what is global to the whole interface**. In the example, five folders, each born when something started being shared:

| Folder | What it holds in the example |
|---|---|
| `injections/` | The only place that decides which service is used |
| `components/` | `MessageComponentShared`: an icon, a message and an optional action. `ButtonComponentShared`: a button that is animated when pressed |
| `dialogs/` | `TextDialogShared`: the dialog that asks for a name or a title |
| `helpers/` | `FailuresHelperShared`: the sentences of failures |
| `extensions/` | `DateExtensionShared` (a readable date) and `FailureExtensionShared` (telling about a failure) |

**A component is independent**: it receives everything by parameters, reads no logic and does not import `core/`. That is why `MessageComponentShared` receives the message **already written**: whoever uses it passes the helper's sentence. **If a component needed to read a logic, it would be a view** of its screen.

**`shared/` has no closed list**: no empty folders are created just in case, and when something new is shared, its own is born.

## 6.4 A component spread over several files

> **Screens**: [how a component is organized inside](../../../implementations/screens/kitsune-screens.md#422-how-it-is-organized-inside). **Base**: [the name of a piece](../../../spec/06-naming.md#624-when-a-container-holds-several-elements).

`MessageComponentShared` fits in one file: it is way 1. `ButtonComponentShared` has a theme, settings and four animations, and follows **way 2: a single unit of code in several files**, one per concept.

```text
shared/components/button/
├── button_component_shared.dart         The head: the button, and the only thing imported
└── container/                           No barrel: they are part of the head
    ├── animation_button_shared.dart     How it moves when pressed
    ├── settings_button_shared.dart      How it behaves
    └── theme_button_shared.dart         Which colors it wears
```

**The head** gathers its parts with `part`. What is shown and what happens when pressed are normal parameters; the theme, the settings and the animation arrive as classes, each one with its default value:

<!-- include kitsune_task_flow:lib/interface/shared/components/button/button_component_shared.dart -->
```dart
import 'dart:async';

import 'package:flutter/material.dart';

part 'container/animation_button_shared.dart';
part 'container/settings_button_shared.dart';
part 'container/theme_button_shared.dart';

// #region component
/// A button with its text, which animates when pressed.
///
/// **It is the head of its folder**: what groups options (the theme, the
/// settings and the animation) is in `container/`, as part of this file.
/// Whoever uses it imports only this one, and passes only what they want to
/// change.
class ButtonComponentShared extends StatefulWidget {
  /// Constructor.
  const ButtonComponentShared({
    required this.label,
    required this.onPressed,
    this.theme = const ThemeButtonShared.filled(),
    this.settings = const SettingsButtonShared(),
    this.animation = const AnimationButtonShared.standard(),
    super.key,
  });

  /// What it says, already written.
  final String label;

  /// What happens when it is pressed. If it takes time, it returns its
  /// `Future`.
  final FutureOr<void> Function() onPressed;

  /// Its colours.
  final ThemeButtonShared theme;

  /// How it behaves.
  final SettingsButtonShared settings;

  /// How it moves when pressed.
  final AnimationButtonShared animation;

  @override
  State<ButtonComponentShared> createState() => _ButtonComponentSharedState();
}

class _ButtonComponentSharedState extends State<ButtonComponentShared>
    with SingleTickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();

  /// How pressed it is: 0, released; 1, all the way down.
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: widget.settings.duration,
  );
  bool _pressed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(_follow);
    _press.addStatusListener(_release);
  }

  @override
  void didUpdateWidget(ButtonComponentShared oldWidget) {
    super.didUpdateWidget(oldWidget);
    _press.duration = widget.settings.duration;
  }

  @override
  void dispose() {
    _states.dispose();
    _press.dispose();
    super.dispose();
  }

  /// It follows the finger. A quick tap is seen too: the way in finishes before
  /// the way back starts.
  void _follow() {
    final pressed = _states.value.contains(WidgetState.pressed);
    if (pressed == _pressed) {
      return;
    }
    _pressed = pressed;
    if (pressed) {
      _press.forward();
    } else {
      _release(_press.status);
    }
  }

  void _release(AnimationStatus status) {
    if (!_pressed && status == AnimationStatus.completed) {
      _press.reverse();
    }
  }

  Future<void> _run() async {
    if (!widget.settings.waits) {
      await widget.onPressed();
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Whoever asks for less motion on their device does not see it, whatever
    // the user of the button chooses.
    final animation = MediaQuery.disableAnimationsOf(context)
        ? const AnimationButtonShared.none()
        : widget.animation;

    return animation._around(
      _press,
      FilledButton(
        style: widget.theme._styleOf(Theme.of(context).colorScheme),
        statesController: _states,
        onPressed: _busy ? null : _run,
        child: _busy ? _progress() : Text(widget.label),
      ),
    );
  }

  /// What it shows while it waits, with its text for whoever does not see it.
  Widget _progress() => SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      semanticsLabel: widget.label,
    ),
  );
}

// #endregion component
```

**The animations** are a `sealed` class with its variants in the same file. The variants are private: whoever uses the button chooses one with its constructor, and never names it.

<!-- include kitsune_task_flow:lib/interface/shared/components/button/container/animation_button_shared.dart#animation -->
```dart
/// How a [ButtonComponentShared] moves when pressed.
///
/// It is a closed class: its variants are private, and outside the component
/// they are only chosen, with its constructors. **A new animation is one more
/// variant in this file**, and the button does not change.
sealed class AnimationButtonShared {
  const AnimationButtonShared._();

  /// The one of every button that does not choose another. **Changing it here
  /// changes it in the whole application.**
  const factory AnimationButtonShared.standard() = _ScaleAnimationButtonShared;

  /// It shrinks to [scale] times its size.
  const factory AnimationButtonShared.scale({double scale}) =
      _ScaleAnimationButtonShared;

  /// It sinks [depth] pixels, like a key.
  const factory AnimationButtonShared.sink({double depth}) =
      _SinkAnimationButtonShared;

  /// It fades to [opacity].
  const factory AnimationButtonShared.fade({double opacity}) =
      _FadeAnimationButtonShared;

  /// It does not move.
  const factory AnimationButtonShared.none() = _NoneAnimationButtonShared;

  /// [child] with this animation, according to how pressed it is: [press] goes
  /// from 0 to 1.
  Widget _around(Animation<double> press, Widget child);
}

final class _ScaleAnimationButtonShared extends AnimationButtonShared {
  const _ScaleAnimationButtonShared({this.scale = 0.94}) : super._();

  final double scale;

  @override
  Widget _around(Animation<double> press, Widget child) => ScaleTransition(
    scale: press.drive(Tween(begin: 1, end: scale)),
    child: child,
  );
}

final class _SinkAnimationButtonShared extends AnimationButtonShared {
  const _SinkAnimationButtonShared({this.depth = 3}) : super._();

  final double depth;

  @override
  Widget _around(Animation<double> press, Widget child) => AnimatedBuilder(
    animation: press,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, depth * press.value),
      child: child,
    ),
    child: child,
  );
}

final class _FadeAnimationButtonShared extends AnimationButtonShared {
  const _FadeAnimationButtonShared({this.opacity = 0.6}) : super._();

  final double opacity;

  @override
  Widget _around(Animation<double> press, Widget child) => FadeTransition(
    opacity: press.drive(Tween(begin: 1, end: opacity)),
    child: child,
  );
}

final class _NoneAnimationButtonShared extends AnimationButtonShared {
  const _NoneAnimationButtonShared() : super._();

  @override
  Widget _around(Animation<double> press, Widget child) => child;
}
```

**The theme** says which colors of the application's theme it wears, and **the settings**, how it behaves:

<!-- include kitsune_task_flow:lib/interface/shared/components/button/container/theme_button_shared.dart#theme -->
```dart
/// The colours of a [ButtonComponentShared], by its weight on its screen. They
/// come from the theme of the application: here it is only said which ones.
final class ThemeButtonShared {
  /// The main action: the background, with the colour of the application.
  const ThemeButtonShared.filled() : _quiet = false;

  /// The action that goes with another: no background.
  const ThemeButtonShared.quiet() : _quiet = true;

  final bool _quiet;

  ButtonStyle _styleOf(ColorScheme scheme) => FilledButton.styleFrom(
    backgroundColor: _quiet ? Colors.transparent : scheme.primary,
    foregroundColor: _quiet ? scheme.primary : scheme.onPrimary,
  );
}
```

<!-- include kitsune_task_flow:lib/interface/shared/components/button/container/settings_button_shared.dart#settings -->
```dart
/// How a [ButtonComponentShared] behaves.
final class SettingsButtonShared {
  /// Constructor.
  const SettingsButtonShared({
    this.waits = false,
    this.duration = const Duration(milliseconds: 120),
  });

  /// Whether it waits for what it does to finish: meanwhile it shows the
  /// progress and cannot be pressed again.
  final bool waits;

  /// How long the animation takes on the way in, and as long again on the way
  /// back.
  final Duration duration;
}
```

**Each change has a single place:**

| What is wanted | Where it is changed |
|---|---|
| Another animation in all the buttons | `AnimationButtonShared.standard()`, one line |
| Another animation in a single button | Its parameter: `animation: const AnimationButtonShared.sink()` |
| An animation that does not exist | One more variant in `animation_button_shared.dart`; the head does not change |
| That a button waits until what it does is finished | Its parameter: `settings: const SettingsButtonShared(waits: true)` |

The button is in three places: "Retry", which waits for the load (stage 2), and the two of the dialog that asks for a text, where "Cancel" wears the `quiet` theme because it goes along with the main action.

![The dialog, with the button's two themes](images/new_project.png)

**What is gained by being a single unit**: `_around` and `_styleOf` are private, and the head uses them. Outside the component they do not exist.

**What the tool checks** is the same as in any other container:

- `container/` has two files or more (R7), and nobody from outside imports them (R8).
- **The names** (R39): `theme_button_shared` does not carry `component`, because the theme of a button is not a component.
- There is a single component per file (§6.3.2).
