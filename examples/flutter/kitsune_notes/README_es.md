# kitsune_notes

**Otros idiomas:** [README in English](README.md)

Ejemplo de aplicación de **notas** con **Flutter** que ilustra la arquitectura en capas [Kitsune](../../README.md): `configs/`, `core/` e `interface/`.

## Requisitos

- **Flutter** `3.41.2` (recomendado usar esta versión para coincidir con el ejemplo).
- **Dart SDK** `^3.11.0` (ver `pubspec.yaml`).

## Stack (resumen)

- **Estado:** Riverpod (`hooks_riverpod`, generación con `riverpod_generator`).
- **Navegación:** `go_router` con `go_router_builder`.
- **Persistencia local:** Drift (SQLite) con `sqlite3_flutter_libs` y `path_provider`.
- **UI:** `flutter_hooks`.
- **Análisis estático:** `very_good_analysis`.

## Puesta en marcha

Desde la raíz del proyecto:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Vuelve a ejecutar el generador cuando modifiques providers anotados, tablas Drift o rutas.

## Estructura del proyecto (Kitsune)

- `lib/configs/` — constantes y configuración.
- `lib/core/` — reglas, uses e infra (servicios, datos, consumidores, adaptadores, origins).
- `lib/interface/` — entrada de la app, router, componentes/lógica/inyecciones compartidas, páginas y layouts.

## Recursos

- [Documentación de Flutter](https://docs.flutter.dev/)
- Las reglas Kitsune del monorepo están en [README principal](../../README.md) / [Español](../../README.es.md) y en la documentación oficial del proyecto.

