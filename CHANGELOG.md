# Changelog

## English

All notable changes to this project are documented in this file.

### [0.2.0] - 2026-05-08

#### Added

- **`examples/flutter/kitsune_notes/`** — Complete Flutter reference implementation using Drift, Riverpod, and go_router, following Kitsune Architecture rules end-to-end.
- **`kitsune_generator` v0.1.0** — First stable generator release:
  - `UniversalGen` (default): scaffolds `configs/`, `core/` (with full `rules/` and `uses/` chains and the algebraic `ResponseRule` type), an empty `interface/` barrel, a framework-agnostic `main.dart`, and a smoke test.
  - `FlutterGen` (`flutter` subcommand): all of the above plus a complete `interface/` tree (`app/` composite barrel with `App` widget, `router/` composite barrel, `shared/`, `pages/`, `layouts/`), Flutter `main.dart`, and `widget_test.dart`.
  - `--dry-run` and `--force` flags.
  - 11 automated tests covering file existence, barrel contents, DIP boundary, and naming rules.

#### Changed

- **`kitsune_generator`**: removed `--with-examples` flag. Real-world examples live in `examples/` and require project-specific dependencies (Drift, Riverpod, go_router) that the generator must not assume. The generator is now fully dependency-agnostic.
- **`kitsune_generator`**: `core.dart` intentionally does **not** export `infra_core.dart` — the DIP boundary is enforced at the barrel level (only service uses access infra directly).
- **Generator README**: reflects the new command surface, generated layout trees, DIP boundary note, and link to `kitsune_notes` example.

#### Fixed

- `kitsune_notes`: `infra_core.dart` now correctly exports `database/database_infra.dart` instead of bypassing the barrel chain.
- `kitsune_notes`: `database_infra.dart` now re-exports all database sub-barrels.
- `kitsune_notes`: renamed `logic_note_detail.dart` → `note_detail_logic.dart` (positional naming rule: specific → general).

---

## Español

Todos los cambios notables de este proyecto se documentan en este archivo.

### [0.2.0] - 2026-05-08

#### Añadido

- **`examples/flutter/kitsune_notes/`** — Implementación de referencia completa en Flutter usando Drift, Riverpod y go_router, siguiendo las reglas de Kitsune Architecture de extremo a extremo.
- **`kitsune_generator` v0.1.0** — Primera versión estable del generador:
  - `UniversalGen` (por defecto): genera `configs/`, `core/` (con cadenas completas de `rules/` y `uses/` y el tipo algebraico `ResponseRule`), un barrel vacío de `interface/`, un `main.dart` agnóstico al framework y una prueba de humo.
  - `FlutterGen` (subcomando `flutter`): todo lo anterior más un árbol completo de `interface/` (`app/` barrel compuesto con widget `App`, `router/` barrel compuesto, `shared/`, `pages/`, `layouts/`), `main.dart` Flutter y `widget_test.dart`.
  - Flags `--dry-run` y `--force`.
  - 11 tests automáticos que cubren existencia de archivos, contenido de barrels, frontera DIP y reglas de nomenclatura.

#### Cambiado

- **`kitsune_generator`**: eliminado el flag `--with-examples`. Los ejemplos reales viven en `examples/` y requieren dependencias específicas del proyecto (Drift, Riverpod, go_router) que el generador no debe asumir. El generador ahora es completamente agnóstico a dependencias externas.
- **`kitsune_generator`**: `core.dart` intencionalmente **no** exporta `infra_core.dart` — la frontera DIP se aplica a nivel de barrel (solo los service uses acceden a infra directamente).
- **README del generador**: refleja la nueva superficie de comandos, los árboles de estructura generada, la nota sobre la frontera DIP y el enlace al ejemplo `kitsune_notes`.

#### Corregido

- `kitsune_notes`: `infra_core.dart` ahora exporta correctamente `database/database_infra.dart` en lugar de saltar la cadena de barrels.
- `kitsune_notes`: `database_infra.dart` ahora re-exporta todos los sub-barrels de base de datos.
- `kitsune_notes`: renombrado `logic_note_detail.dart` → `note_detail_logic.dart` (regla de nomenclatura posicional: específico → general).

---

### [0.1.0] - 2026-03-23

#### Added / Añadido

- Initial repository: **Kitsune Architecture** documentation (`README.md`, `README.es.md`), `LICENSE.md`, `CONTRIBUTING.md`, and the **kitsune_generator** CLI under `tools/dart/kitsune_generator/`.
- Repositorio inicial: documentación de **Kitsune Architecture** (`README.md`, `README.es.md`), `LICENSE.md`, `CONTRIBUTING.md` y el CLI **kitsune_generator** en `tools/dart/kitsune_generator/`.
