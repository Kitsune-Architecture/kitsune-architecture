# kitsune_hello_flow

[README en español](README_es.md)

Minimal **Flutter** sample built with **Kitsune Architecture**: a single `PingPage` that sends test messages to a local **SQLite** database (Drift) and reads them back (all / latest), following the full chain _interface → consumer → service use → infra_ with _origin_ and _adapter_ types.

## Requirements

- **Flutter** `3.41.2` (use this version for a setup aligned with this example).
- **Dart SDK** `^3.11.0` (see `pubspec.yaml`).

## Getting started

```bash
cd kitsune_hello_flow
flutter pub get
flutter run
```

If you change the Drift schema (`lib/core/infra/database/`) or Riverpod code generation annotations, regenerate `*.g.dart` files:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## What the app does

- **Send Ping:** inserts a message into the local table.
- **Fetch All:** lists stored pings.
- **Fetch Latest:** shows the most recent ping (ordered by descending `id`).

Screen logic resolves `ApiResponseRule<T>` in the notifier; the UI only reacts to state (loading, success, failure).

## Stack

| Concern     | Choice                          |
| ----------- | ------------------------------- |
| State       | Riverpod (`hooks_riverpod`)     |
| Widgets     | `HookConsumerWidget` where used |
| Persistence | Drift + `sqlite3_flutter_libs`  |
| Linting     | `very_good_analysis`            |

## Layout (`lib/`)

```
configs/          # project constants
core/
  rules/          # data, services, consumers, responses
  uses/           # service use, origins, adapters
  infra/          # Drift database (tables, AppDatabase)
interface/
  app/            # MaterialApp, app bootstrap
  pages/ping/     # PingPage + Riverpod logic
  shared/
    injections/   # concrete consumer + service use wiring
```

## Kitsune reference

Layer rules, positional naming, and unidirectional data flow are documented in the **Kitsune Architecture** monorepo (this folder is `examples/flutter/kitsune_hello_flow`).

## Tests

```bash
flutter test
```
