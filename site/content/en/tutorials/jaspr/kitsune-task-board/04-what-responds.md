---
source_hash: d580391272c6139362e8ec3f2da09a63aefb81d334635f3a2a8c89b387dfb910
title: "Stage 3 · What responds"
version: "1.0"
spec: "3.0"
---
# Stage 3 · What responds

> **Screens**: [what is hydrated](08-jaspr-and-dart.md#74-what-is-hydrated), [where the state lives](08-jaspr-and-dart.md#732-where-the-state-lives) and [the styles](08-jaspr-and-dart.md#76-the-styles).

**Goal**: the list of tasks of a project can be filtered by status, in the browser. At the end, the page still arrives generated, and only the list brings code behind it.

## 3.1 By default, nothing

**What is generated arrives as HTML, with no code behind it.** A whole page that responded in the browser would send all its compiled code, even if only one piece responds to anything. And it could not wait for its data while generating, because `AsyncStatelessComponent` only exists while generating.

So **`@client` goes only on the highest interactive piece** of each part that needs it: here, the list of tasks with its filter. Its children are hydrated with it and do not carry the annotation.

## 3.2 What crosses to the browser

The parameters of a `@client` piece **are written into the HTML while generating and read while hydrating**. So they can only be simple types (`String`, `int`, `bool`, `List`, `Map`) or **a type of `interface/` with its `@encoder` and its `@decoder`**.

**Never a data rule.** Putting `@encoder` on `TasksDataRule` would tie it to Jaspr, and data rules know no framework. **The way a piece of data is handed over belongs to the interface**, so the interface has its own type for the task that travels:

<!-- include kitsune_task_board:lib/interface/layouts/board/pages/project/views/tasks/tasks_view_project_board.dart#item -->
```dart
/// A task as what is hydrated receives it: **a type of `interface/`**, with its
/// `@encoder` and its `@decoder`, and never the data rule (Jaspr and Dart,
/// *What is hydrated*).
class ItemTasksProjectBoard {
  const ItemTasksProjectBoard({
    required this.title,
    required this.status,
    required this.label,
  });

  @decoder
  factory ItemTasksProjectBoard.fromJson(Map<String, Object?> json) =>
      ItemTasksProjectBoard(
        title: json['title']! as String,
        status: json['status']! as String,
        label: json['label']! as String,
      );

  final String title;

  /// The code of its status: `todo`, `doing` or `done`.
  final String status;

  /// How its status is named.
  final String label;

  @encoder
  Map<String, Object?> toJson() => {
    'title': title,
    'status': status,
    'label': label,
  };
}
```

It carries the code of the status, for the colour, and its name already decided. Whoever builds it is the page we saw in stage 2: it reads the fields of the data rule and passes only that to the list.

## 3.3 The state of a single piece

**Which status is being looked at** only matters to the list: nobody else reads it and it coordinates nothing. It is ephemeral state, like a Flutter widget's, and **it lives in the piece's `State`**, not in a logic.

<!-- include kitsune_task_board:lib/interface/layouts/board/pages/project/views/tasks/tasks_view_project_board.dart#view -->
```dart
/// The tasks of a project, with a filter by status.
///
/// **Which status is being looked at is state of this piece alone**: it
/// coordinates nothing and nobody else reads it, so it lives in its `State` and
/// not in a logic (Jaspr and Dart, *Where the state lives*). Without the
/// browser, all of them are seen.
@client
class TasksViewProjectBoard extends StatefulComponent {
  const TasksViewProjectBoard({
    required this.tasks,
    required this.statuses,
    required this.all,
    required this.filter,
    required this.empty,
    required this.showAll,
    super.key,
  });

  final List<ItemTasksProjectBoard> tasks;

  /// Each status by its code, with its name, in order.
  final Map<String, String> statuses;
  final String all;
  final String filter;
  final String empty;

  /// What the button that removes the filter says when none is left.
  final String showAll;

  @override
  State<TasksViewProjectBoard> createState() => _TasksViewProjectBoardState();

  @css
  static List<StyleRule> get styles => [
    css('.tasks-view-project-board__filter').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.5rem',
        'margin-bottom': '1rem',
      },
    ),
    css('.tasks-view-project-board__list')
        .styles(raw: {'margin': '0', 'padding': '0', 'list-style': 'none'}),
    css('.tasks-view-project-board__list li').styles(
      raw: {
        'display': 'flex',
        'align-items': 'center',
        'justify-content': 'space-between',
        'gap': '1rem',
        'padding': '0.8rem 0',
        'border-bottom': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.tasks-view-project-board__empty')
        .styles(raw: {'color': StylesConstantConfig.textSoft}),
  ];
}

class _TasksViewProjectBoardState extends State<TasksViewProjectBoard> {
  /// The status being looked at, or `null` for all.
  String? _status;

  void _show(String? code) => setState(() => _status = code);

  @override
  Component build(BuildContext context) {
    final shown = [
      for (final t in component.tasks)
        if (_status == null || t.status == _status) t,
    ];
    return section(classes: 'tasks-view-project-board', [
      div(
        classes: 'tasks-view-project-board__filter',
        attributes: {'role': 'group', 'aria-label': component.filter},
        [
          _button(null, component.all),
          for (final MapEntry(key: code, value: name)
              in component.statuses.entries)
            _button(code, name),
        ],
      ),
      if (shown.isEmpty)
        div(classes: 'tasks-view-project-board__empty', [
          p([.text(component.empty)]),
          ButtonComponentShared(
            label: component.showAll,
            onPressed: () => _show(null),
          ),
        ])
      else
        ul(classes: 'tasks-view-project-board__list', [
          for (final t in shown)
            li([
              span([.text(t.title)]),
              StatusComponentShared(status: t.status, label: t.label),
            ]),
        ]),
    ]);
  }

  Component _button(String? code, String name) {
    final count = code == null
        ? component.tasks.length
        : component.tasks.where((t) => t.status == code).length;
    return ButtonComponentShared(
      label: '$name · $count',
      pressed: _status == code,
      onPressed: () => _show(code),
      theme: const ThemeButtonShared.outlined(),
      settings: const SettingsButtonShared(compact: true),
    );
  }
}
```

The buttons of the filter, and the one that removes it when no task is left, are a component that is animated when pressed: it is built in [*A component spread over several files*](#35-a-component-spread-over-several-files).

**Without the browser, all are shown.** The generated HTML brings the whole list, and the filter only trims it: a page that does not hydrate still says the same.

The state that crosses pieces, or that coordinates consumers, does live in a logic. The search of stage 4 is of that kind.

## 3.4 A component: independent

The coloured label of each status appears in the list and in the header of the project. **What appears in more than one place is a component**, in `shared/components/`. And a component is independent: it knows no logics, no `core/` and no injections. It gets what it paints.

<!-- include kitsune_task_board:lib/interface/shared/components/status/status_component_shared.dart -->
```dart
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_task_board/configs/configs.dart';

/// The label of the status of a task, with its colour. It receives the status
/// as text (`todo`, `doing`, `done`), because what is hydrated paints it too,
/// and that receives no data rules.
class StatusComponentShared extends StatelessComponent {
  const StatusComponentShared({
    required this.status,
    required this.label,
    super.key,
  });

  /// The code of the status: it decides the colour.
  final String status;

  /// How it is named.
  final String label;

  @override
  Component build(BuildContext context) =>
      span(classes: 'status-component-shared is-$status', [.text(label)]);

  @css
  static List<StyleRule> get styles => [
    css('.status-component-shared').styles(
      raw: {
        'display': 'inline-block',
        'padding': '0.1rem 0.55rem',
        'border-radius': '999px',
        'font-size': '0.75rem',
        'font-weight': '600',
        'white-space': 'nowrap',
        'color': StylesConstantConfig.surface,
      },
    ),
    css('.status-component-shared.is-todo')
        .styles(raw: {'background': StylesConstantConfig.todo}),
    css('.status-component-shared.is-doing')
        .styles(raw: {'background': StylesConstantConfig.doing}),
    css('.status-component-shared.is-done')
        .styles(raw: {'background': StylesConstantConfig.done}),
  ];
}
```

**It gets the status as text**, not the `enum` of the data rule, because what is hydrated paints it too.

## 3.5 A component spread over several files

> **Screens**: [how a component is organized inside](../../../implementations/screens/kitsune-screens.md#422-how-it-is-organized-inside). **Base**: [the name of a piece](../../../spec/06-naming.md#624-when-a-container-holds-several-elements).

`StatusComponentShared` fits in one file: it is way 1. The button of the filter has a theme, settings and four animations, and follows **way 2: a single unit of code in several files**, one per concept. It is the same split as in the [Flutter tutorial](../../flutter/kitsune-task-flow/07-the-layout.md#64-a-component-spread-over-several-files).

```text
shared/components/button/
├── button_component_shared.dart         The head: the button, and the only thing imported
└── container/                           No barrel: they are part of the head
    ├── animation_button_shared.dart     How it moves when pressed
    ├── settings_button_shared.dart      Its size and its pace
    └── theme_button_shared.dart         Which colors it wears
```

**The head** gathers its parts with `part`, and its style rules in its `@css`:

<!-- include kitsune_task_board:lib/interface/shared/components/button/button_component_shared.dart -->
```dart
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_task_board/configs/configs.dart';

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
///
/// It carries no `@client`: it responds inside the piece that uses it, which is
/// the one that is hydrated.
class ButtonComponentShared extends StatefulComponent {
  const ButtonComponentShared({
    required this.label,
    required this.onPressed,
    this.pressed,
    this.theme = const ThemeButtonShared.filled(),
    this.settings = const SettingsButtonShared(),
    this.animation = const AnimationButtonShared.standard(),
    super.key,
  });

  /// What it says, already written.
  final String label;

  /// What happens when it is pressed.
  final void Function() onPressed;

  /// Whether it is chosen, when it is one of several to choose from; if not,
  /// `null`.
  final bool? pressed;

  /// Its colours.
  final ThemeButtonShared theme;

  /// Its size and its rhythm.
  final SettingsButtonShared settings;

  /// How it moves when pressed.
  final AnimationButtonShared animation;

  @override
  State<ButtonComponentShared> createState() => _ButtonComponentSharedState();

  /// The rules of the head and those of its parts, together: `@css` is only put
  /// on a public class, and here everything that ends up in the global sheet is
  /// seen.
  @css
  static List<StyleRule> get styles => [
    css('.button-component-shared').styles(
      raw: {
        'font': 'inherit',
        'border': '1px solid transparent',
        'border-radius': '999px',
        'cursor': 'pointer',
      },
    ),
    ...ThemeButtonShared._styles,
    ...SettingsButtonShared._styles,
    ...AnimationButtonShared._styles,
  ];
}

class _ButtonComponentSharedState extends State<ButtonComponentShared> {
  bool _playing = false;

  void _press() {
    if (component.animation._moves) {
      setState(() => _playing = true);
    }
    component.onPressed();
  }

  @override
  Component build(BuildContext context) => button(
    type: ButtonType.button,
    classes: [
      'button-component-shared',
      component.theme._state,
      component.settings._state,
      component.animation._state,
      if (_playing) 'is-playing',
    ].join(' '),
    // The values chosen by whoever uses it: the rules of its parts read them.
    styles: Styles(
      raw: {...component.settings._values, ...component.animation._values},
    ),
    attributes: {
      if (component.pressed case final pressed?) 'aria-pressed': '$pressed',
    },
    onClick: _press,
    events: {'animationend': (_) => setState(() => _playing = false)},
    [.text(component.label)],
  );
}

// #endregion component
```

**The animations** are a `sealed` class with its variants in the same file, and **each variant brings its rules and its `@keyframes`**. The variants are private: whoever uses the button chooses one with its constructor, and never names it.

<!-- include kitsune_task_board:lib/interface/shared/components/button/container/animation_button_shared.dart#animation -->
```dart
/// How a [ButtonComponentShared] moves when pressed.
///
/// It is a closed class: its variants are private, and outside the component
/// they are only chosen, with its constructors. **A new animation is one more
/// variant in this file**, with its rules, and the button does not change.
sealed class AnimationButtonShared {
  const AnimationButtonShared._();

  /// The one of every button that does not choose another. **Changing it here
  /// changes it in the whole site.**
  const factory AnimationButtonShared.standard() = _ScaleAnimationButtonShared;

  /// It shrinks to [scale] times its size, and comes back.
  const factory AnimationButtonShared.scale({double scale}) =
      _ScaleAnimationButtonShared;

  /// It sinks [depth] pixels, like a key, and comes back.
  const factory AnimationButtonShared.sink({double depth}) =
      _SinkAnimationButtonShared;

  /// It fades to [opacity], and comes back.
  const factory AnimationButtonShared.fade({double opacity}) =
      _FadeAnimationButtonShared;

  /// It does not move.
  const factory AnimationButtonShared.none() = _NoneAnimationButtonShared;

  /// The class the button carries: it decides its rules.
  String get _state;

  /// What whoever uses it chose, for those rules.
  Map<String, String> get _values;

  /// Whether there is something to wait for until it ends.
  bool get _moves => true;

  static const _amount = '--button-component-shared-amount';

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-playing').styles(
      raw: {
        'animation-duration': 'var(${SettingsButtonShared._duration})',
        'animation-timing-function': 'ease-in-out',
      },
    ),
    ..._ScaleAnimationButtonShared._styles,
    ..._SinkAnimationButtonShared._styles,
    ..._FadeAnimationButtonShared._styles,
    // Whoever asks for less motion on their device does not see it. It lasts
    // something, and not zero, so that the button finds out it has ended.
    css.media(MediaQuery.raw('(prefers-reduced-motion: reduce)'), [
      css('.button-component-shared.is-playing')
          .styles(raw: {'animation-duration': '1ms'}),
    ]),
  ];
}

final class _ScaleAnimationButtonShared extends AnimationButtonShared {
  const _ScaleAnimationButtonShared({this.scale = 0.92}) : super._();

  final double scale;

  @override
  String get _state => 'is-scale';

  @override
  Map<String, String> get _values => {AnimationButtonShared._amount: '$scale'};

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-scale.is-playing')
        .styles(raw: {'animation-name': 'button-component-shared-scale'}),
    css.keyframes('button-component-shared-scale', {
      '50%': Styles(
        raw: {'transform': 'scale(var(${AnimationButtonShared._amount}))'},
      ),
    }),
  ];
}

final class _SinkAnimationButtonShared extends AnimationButtonShared {
  const _SinkAnimationButtonShared({this.depth = 3}) : super._();

  final double depth;

  @override
  String get _state => 'is-sink';

  @override
  Map<String, String> get _values => {
    AnimationButtonShared._amount: '${depth}px',
  };

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-sink.is-playing')
        .styles(raw: {'animation-name': 'button-component-shared-sink'}),
    css.keyframes('button-component-shared-sink', {
      '50%': Styles(
        raw: {'transform': 'translateY(var(${AnimationButtonShared._amount}))'},
      ),
    }),
  ];
}

final class _FadeAnimationButtonShared extends AnimationButtonShared {
  const _FadeAnimationButtonShared({this.opacity = 0.5}) : super._();

  final double opacity;

  @override
  String get _state => 'is-fade';

  @override
  Map<String, String> get _values => {
    AnimationButtonShared._amount: '$opacity',
  };

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-fade.is-playing')
        .styles(raw: {'animation-name': 'button-component-shared-fade'}),
    css.keyframes('button-component-shared-fade', {
      '50%': Styles(raw: {'opacity': 'var(${AnimationButtonShared._amount})'}),
    }),
  ];
}

final class _NoneAnimationButtonShared extends AnimationButtonShared {
  const _NoneAnimationButtonShared() : super._();

  @override
  String get _state => 'is-still';

  @override
  Map<String, String> get _values => const {};

  @override
  bool get _moves => false;
}
```

**The theme** says which design values it wears, and **the settings**, its size and its pace:

<!-- include kitsune_task_board:lib/interface/shared/components/button/container/theme_button_shared.dart#theme -->
```dart
/// The colours of a [ButtonComponentShared], by its weight on its screen. They
/// come from the values of the design: here it is only said which ones.
final class ThemeButtonShared {
  /// The main action: the background, with the colour of the brand.
  const ThemeButtonShared.filled() : _state = 'is-filled';

  /// One of several to choose from: only the chosen one carries the colour of
  /// the brand.
  const ThemeButtonShared.outlined() : _state = 'is-outlined';

  final String _state;

  static List<StyleRule> get _styles => [
    css(
      '.button-component-shared.is-filled, '
      '.button-component-shared.is-outlined[aria-pressed="true"]',
    ).styles(
      raw: {
        'background': StylesConstantConfig.accent,
        'border-color': StylesConstantConfig.accent,
        'color': StylesConstantConfig.surface,
      },
    ),
    css('.button-component-shared.is-outlined').styles(
      raw: {
        'background': StylesConstantConfig.surface,
        'border-color': StylesConstantConfig.line,
        'color': StylesConstantConfig.textSoft,
      },
    ),
  ];
}
```

<!-- include kitsune_task_board:lib/interface/shared/components/button/container/settings_button_shared.dart#settings -->
```dart
/// The size and the rhythm of a [ButtonComponentShared].
final class SettingsButtonShared {
  const SettingsButtonShared({
    this.compact = false,
    this.duration = const Duration(milliseconds: 240),
  });

  /// Whether it is small, to put it next to others.
  final bool compact;

  /// How long the animation takes, with its way in and its way back.
  final Duration duration;

  String get _state => compact ? 'is-compact' : 'is-regular';

  Map<String, String> get _values => {
    _duration: '${duration.inMilliseconds}ms',
  };

  static const _duration = '--button-component-shared-duration';

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-regular')
        .styles(raw: {'padding': '0.55rem 1.2rem', 'font-weight': '600'}),
    css('.button-component-shared.is-compact')
        .styles(raw: {'padding': '0.35rem 0.85rem', 'font-size': '0.9rem'}),
  ];
}
```

**Each change has a single place:**

| What is wanted | Where it is changed |
|---|---|
| Another animation in all the buttons | `AnimationButtonShared.standard()`, one line |
| Another animation in a single button | Its parameter: `animation: const AnimationButtonShared.sink()` |
| An animation that does not exist | One more variant in `animation_button_shared.dart`, with its rules; the head does not change |

**What Jaspr adds:**

- **The button does not carry `@client`**: it responds inside the view that uses it, which is the one that is hydrated.
- **The stylesheet is a single one and is written while generating**, so what each button chooses (how much it shrinks, how long it takes) reaches it as a CSS variable on its own tag, and the rules read it.
- **The movement belongs to CSS**: the button adds the `is-playing` class when pressed and removes it when the browser says the animation has finished.

**What the tool checks** is the same as in any other container: `container/` has two files or more (R7), nobody from outside imports them (R8), there is a single component per file (§6.3.2) and **the names say what each one is** (R39): `theme_button_shared` does not carry `component`, because the theme of a button is not a component.

## 3.6 The styles

Each piece carries its styles with `@css`, and they go with it if it is deleted. Three rules keep them in order:

- **A selector of its own**: what is written with `@css` ends up in a global sheet, and a generic selector would step on another. **The root class is the name of the piece in kebab-case** (`StatusComponentShared` → `status-component-shared`), its parts carry `__` and its states, a separate class (`is-done`). A test watches it.
- **The shared values are constants of `configs/`**, **named by their role**: `StylesConstantConfig.accent`, not an orange.
- **The global rules** (the reset, `body`, the links) go in `app/`, with the application.

## 3.7 What there is at the end

![The page of a project, narrow](images/project_narrow.png)

The list filters in the browser, and the rest of the page is still generated HTML. In stage 4, the other piece that responds: the search, which needs data the page does not bring.
