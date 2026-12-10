---
title: "Stage 0 · Preparing the ground"
version: "1.0"
spec: "2.1"
source_hash: 3bc77726d8c2a9a670a56f9e2d2fa1126f3cf0b328eba754ad1c35b287fd4090
---
# Stage 0 · Preparing the ground

> **Base**: [the three layers](../../spec/04-structure.md#41-project-root), [`configs/`](../../spec/04-structure.md#42-configs) and [the barrels](../../spec/03-containers.md#33-barrel-files-the-exposure-rule).

**Goal**: a Flutter project with the shape of Kitsune, before there is any logic. It is marking the foundations before raising walls.

## The three layers

Every Kitsune project, in Flutter or in any other technology, is organized in the same three layers. The Base defines them and they are the same everywhere; **the only thing that changes from one technology to another is the inside of `interface/`**, and that is what [Kitsune for Flutter](../../implementations/flutter/kitsune-flutter.md) is about.

- **`configs/`**: what is global to the app and does not depend on how it looks: its name, its version, the paths of its images.
- **`core/`**: the brain. What a project is, what rules it follows, how it is created and how it is stored. **It knows nothing about Flutter or screens.**
- **`interface/`**: what the person sees and touches. It is the only layer whose shape depends on the technology.

**Each layer does its own job without getting into the others'**: `core/` does not know a screen exists, and `interface/` does not know how the data is stored. In Flutter, the three are folders inside `lib/`, and `main.dart`, outside them, only turns the app on:

<!-- include kitsune_task_flow:lib/main.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

/// Punto de entrada del proceso.
///
/// Fuera de las tres capas. Su única responsabilidad es arrancar la app:
/// envolver el árbol en un `ProviderScope` (necesario para Riverpod) y montar
/// el widget raíz `App` expuesto por `interface/`.
void main() => runApp(const ProviderScope(child: App()));
```

```text
lib/
├── main.dart          Entry point (outside the three layers)
├── configs/           What is global: name, version, assets
├── core/              rules/ · uses/ · infra/
└── interface/         app/ · layouts/ · pages/ · shared/
```

## `configs/` and the barrels

A piece you will see all over Kitsune is **the barrel**: a file with no logic of its own that only re-exports others, so that the rest of the app imports one thing instead of ten. It is **the entrance of its folder**, and what does not go through it is not seen from outside.

In `configs/constants/app/` there is a single real file, so **that file is its own entrance**: no separate barrel is created next to it. This is called a **composite barrel**. Only when a folder has several real files is a barrel created to re-export them.

<!-- include kitsune_task_flow:lib/configs/constants/app/app_constant_config.dart -->
```dart
/// Constantes globales de la aplicación.
///
/// Dominio `app` dentro de la Estructura `constants/` de la capa `configs/`.
/// Es el único archivo real del Dominio, así que actúa como su **barrel
/// compuesto**: contiene el elemento principal y es el punto de acceso público
/// del Dominio. No se crea un barrel de Dominio aparte ni un `container/`.
class AppConstantConfig {
  const AppConstantConfig._();

  /// Nombre visible de la aplicación.
  static const String applicationName = 'Kitsune Task Flow';

  /// Versión de la aplicación.
  static const String applicationVersion = '2.1.0';
}
```

Images, like the logo, live outside `lib/`, in `assets/`, as is customary in Flutter. `configs/` keeps **the path** of each one, not the file.

## The version of Kitsune it implements

The example says in its `pubspec.yaml` which version of Kitsune it implements, and a test checks that its README says the same:

```yaml
kitsune:
  spec: "2.1"
```

A project of yours can do the same: whoever opens it knows which documentation to follow.

## Checking the stage

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
```

If the analysis answers *No issues found*, the ground is ready.
