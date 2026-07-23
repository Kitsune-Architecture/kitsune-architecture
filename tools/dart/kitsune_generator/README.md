# kitsune_generator

CLI tool that scaffolds **Kitsune Architecture** layouts: layered folders under `lib/`, barrel files, entrypoint, and tests. Dependency-agnostic — no Riverpod, Drift, go_router, or any other package is assumed. Works from a **path** checkout or, when published, as a **pub.dev** dev dependency.

## Requirements

- Dart SDK `>=3.10.0 <4.0.0` (see `pubspec.yaml`).
- Target must be a **Dart or Flutter package** with `pubspec.yaml` at its root. Use `--path` to point at that root, or run the CLI from that directory.

## Installation

### Use from GitHub (path dependency)

Clone [Kitsune-Architecture](https://github.com/UTOQINGAPP/Kitsune-Architecture) and reference this folder from your app or package:

```yaml
dev_dependencies:
  kitsune_generator:
    path: ../Kitsune-Architecture/tools/dart/kitsune_generator # adjust to your layout
```

Then in your project root:

```bash
dart pub get
```

### Use from pub.dev

When `kitsune_generator` is published, add a normal version constraint under `dev_dependencies`, run `dart pub get`, and use the commands in [Usage](#usage) with `dart run kitsune_generator:kitsune_generator`.

### Develop this package

```bash
cd tools/dart/kitsune_generator
dart pub get
dart test
dart analyze
```

## Usage

From inside `tools/dart/kitsune_generator` (after `dart pub get`):

```bash
dart run kitsune_generator --path /path/to/your_package
dart run kitsune_generator flutter --path /path/to/your_package
```

Equivalent:

```bash
dart run bin/kitsune_generator.dart --path /path/to/your_package
dart run bin/kitsune_generator.dart flutter --path /path/to/your_package
```

When `kitsune_generator` is a dependency of the host project:

```bash
dart run kitsune_generator:kitsune_generator [options]
dart run kitsune_generator:kitsune_generator flutter [options]
```

### Options

| Flag | Description |
|------|-------------|
| `-h`, `--help` | Print usage. |
| `-f`, `--force` | Overwrite files the generator would create. |
| `-d`, `--dry-run` | Simulate; do not write files. |
| `-p`, `--path` | Target directory (default: current working directory). |

## What you get

**Default command** (no `flutter` keyword) — `UniversalGen`:

```
lib/
  configs/
    configs.dart
  core/
    core.dart
    rules/
      rules_core.dart
      response/response_rule.dart   ← algebraic type (ResponseRule, Success, Failure, Unit)
      data/data_rules.dart
      services/services_rules.dart
      consumers/consumers_rules.dart
    uses/
      uses_core.dart
      services/services_uses.dart
      origins/origins_uses.dart
      adapters/adapters_uses.dart
    infra/
      infra_core.dart               ← intentionally empty barrel (DIP boundary)
  interface/
    interface.dart                  ← empty barrel; add exports as you scaffold UI
  main.dart                         ← framework-agnostic void main()
test/
  kitsune_architecture_smoke_test.dart
```

> **DIP boundary:** `core.dart` exports only `rules/` and `uses/`. `infra/` is intentionally **not** re-exported from `core.dart` — only service uses access infrastructure directly, enforcing the Dependency Inversion Principle at the barrel level.

**`flutter` subcommand** — `FlutterGen`:

Same `configs/` and `core/`, plus a complete `interface/` tree:

```
lib/
  interface/
    interface.dart
    app/
      app.dart            ← composite barrel: App widget + export router/
      router/
        router_app.dart   ← composite barrel: router placeholder + export pages/
        pages/
          pages_router.dart
    shared/
      shared_interface.dart
      injections/injections_shared.dart
      components/components_shared.dart
      extensions/extensions_shared.dart
      logic/logic_shared.dart
    pages/
      pages.dart
    layouts/
      layouts.dart
  main.dart               ← runApp(const App())
test/
  widget_test.dart
```

All barrels are empty placeholders ready to grow. No external package dependencies are assumed — wire your preferred router, state manager, and ORM yourself inside the generated slots.

## Architecture notes

### Barrel naming

Barrel file names follow the **specific → general** positional rule: segments use the **exact** folder names in order, shortened until the name is unique in the project (e.g. `rules_core.dart`, `services_uses.dart`).

### Composite barrels

`app.dart` and `router_app.dart` are **composite barrels**: they both re-export a sub-tree *and* contain primary code (the root `App` widget and the router declaration slot, respectively). This is an intentional Kitsune pattern (spec R10).

### infra/ and DIP

`infra_core.dart` is an empty barrel by design. The generator does not add any database or HTTP structure because that depends on your chosen packages. Populate `infra/` with your own structures once you've decided on an ORM, HTTP client, etc. `core.dart` will never export `infra_core.dart` — code outside `core/uses/services/` must not reach infrastructure directly.

## Real-world examples

See [`examples/flutter/kitsune_notes/`](../../examples/flutter/kitsune_notes/) for a complete Flutter + Drift + Riverpod + go_router implementation following Kitsune Architecture.

Monorepo overview: [README.md](../../README.md).

## License

See `LICENSE.md` in the repository root (Apache License 2.0).
