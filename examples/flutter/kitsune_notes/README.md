# kitsune_notes

**Other languages:** [README en español](README_es.md)

Example **notes** application built with **Flutter**, demonstrating the [Kitsune Architecture](../../README.md) layered structure (`configs/`, `core/`, `interface/`).

## Requirements

- **Flutter** `3.41.2` (use this version for a setup aligned with this example).
- **Dart SDK** `^3.11.0` (see `pubspec.yaml`).

## Stack (high level)

- **State:** Riverpod (`hooks_riverpod`, code generation via `riverpod_generator`).
- **Navigation:** `go_router` with `go_router_builder`.
- **Local persistence:** Drift (SQLite) with `sqlite3_flutter_libs` and `path_provider`.
- **UI helpers:** `flutter_hooks`.
- **Linting:** `very_good_analysis`.

## Getting started

From the project root:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Regenerate Riverpod/Drift/GoRouter code when you change annotated providers, tables, or routes.

## Project layout (Kitsune)

- `lib/configs/` — constants and configuration.
- `lib/core/` — rules, uses, and infra (services, data, consumers, adapters, origins).
- `lib/interface/` — app entry, router, shared widgets/logic/injections, pages, and layouts.

## Resources

- [Flutter documentation](https://docs.flutter.dev/)
- Monorepo overview: [Kitsune Architecture README](../../README.md) · [Español](../../README.es.md).

