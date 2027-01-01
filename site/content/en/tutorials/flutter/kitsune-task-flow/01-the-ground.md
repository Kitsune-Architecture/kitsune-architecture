---
source_hash: d6654e010decce150d2fc8d23a11ae5a9dd6cf745cbea89c16b48384639a299c
title: "Stage 0 · Preparing the ground"
version: "1.0"
spec: "3.0"
---
# Stage 0 · Preparing the ground

> **Base**: [the three layers](../../../spec/04-structure.md#41-project-root), [`configs/`](../../../spec/04-structure.md#42-configs) and [the barrels](../../../spec/03-containers.md#33-barrel-files-the-exposure-rule).

**Goal**: a Flutter project with the shape of Kitsune, before there is any logic. It is marking the foundations before raising walls.

## 0.1 The three layers

Every Kitsune project, in Flutter or in any other technology, is organized in the same three layers. The Base defines them and they are the same everywhere; **the only thing that changes from one technology to another is the inside of `interface/`**, and that is what [Kitsune for screens](../../../implementations/screens/kitsune-screens.md) is about. What Flutter adds is in [Flutter and Dart](11-flutter-and-dart.md).

- **`configs/`**: what is global to the app and does not depend on how it looks: its name, its version, the paths of its images.
- **`core/`**: the brain. What a project is, what rules it follows, how it is created and how it is stored. **It knows nothing about Flutter or screens.**
- **`interface/`**: what the person sees and touches. It is the only layer whose shape depends on the technology.

**Each layer does its own job without getting into the others'**: `core/` does not know a screen exists, and `interface/` does not know how the data is stored. In Flutter, the three are folders inside `lib/`, and `main.dart`, outside them, only turns the app on:

<!-- include kitsune_task_flow:lib/main.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

/// The startup file of the process.
///
/// Outside the three layers. Its only responsibility is to start the app: wrap
/// the tree in a `ProviderScope` (required by Riverpod) and mount the root
/// widget `AppInterface` exposed by `interface/`.
void main() => runApp(const ProviderScope(child: AppInterface()));
```

```text
lib/
├── main.dart          The startup file (outside the three layers)
├── configs/           What is global: name, version, assets
├── core/              rules/ · uses/ · infra/
└── interface/         app/ · layouts/ · pages/ · shared/
```

## 0.2 `configs/` and the barrels

A piece you will see all over Kitsune is **the barrel**: a file with no logic of its own that only re-exports others, so that the rest of the app imports one thing instead of ten. It is **the entrance of its folder**, and what does not go through it is not seen from outside.

In `configs/constants/app/` there is a single real file, so **that file is its own entrance**: no separate barrel is created next to it. This is called a **composite barrel**. Only when a folder has several real files is a barrel created to re-export them.

<!-- include kitsune_task_flow:lib/configs/constants/app/app_constant_config.dart -->
```dart
/// Global constants of the application.
///
/// Domain `app` of the structure `constants/`, in the `configs/` layer. It is
/// the only real file of the domain, so it acts as its **composite barrel**: it
/// holds the main element and is the public access point of the domain. Neither
/// a separate domain barrel nor a `container/` is created.
class AppConstantConfig {
  const AppConstantConfig._();

  /// Visible name of the application.
  static const String applicationName = 'Kitsune Task Flow';

  /// Version of the application.
  static const String applicationVersion = '3.0.0';
}
```

Images, like the logo, live outside `lib/`, in `assets/`, as is customary in Flutter. `configs/` keeps **the path** of each one, not the file.

## 0.3 The version of Kitsune it implements: `kitsune.json`

**Every Kitsune project has its `kitsune.json`**, at the root ([§8.5](../../../spec/08-testing.md#85-the-map-of-interface)). It says which version of the Base it follows, and has one part per layer, each one with a note that says who fixes its form. The one for `interface/` also says which form it follows: here, Kitsune for screens 1.0, which is adopted by copying its map. The example starts like this:

```json
{
  "base": "3.0",
  "language": "en",
  "interface": {
    "note": "Entry and exit: what talks to whoever uses the system, here through screens. The project decides its form (R3), based on the recommended form Kitsune for screens 1.0. On top of it, this project adds what is its own.",
    "global": "shared",
    "holds": ["app", "layouts", "pages", "shared"],
    "map": { … }
  }
}
```

**The map of `interface/`** says what each container is, what it holds and what it is for, and the tests check the code against it ([stage 7](08-the-tests.md)). It fills up with the stages: each one that adds a container also adds it to the map. A test of the example also checks that its READMEs say the same versions as `kitsune.json`.

## 0.4 Checking the stage

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
```

If the analysis answers *No issues found*, the ground is ready.
