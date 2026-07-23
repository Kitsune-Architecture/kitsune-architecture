# kitsune_hello_flow

[English README](README.md)

Ejemplo mínimo de aplicación **Flutter** que sigue la arquitectura **Kitsune**: una pantalla `PingPage` que envía mensajes de prueba a una base **SQLite local** (Drift) y los consulta (todos / último), usando la cadena completa _interface → consumer → service use → infra_ con _origin_ y _adapter_.

## Requisitos

- **Flutter** `3.41.2` (recomendado usar esta versión para coincidir con el ejemplo).
- **Dart SDK** `^3.11.0` (ver `pubspec.yaml`).

## Puesta en marcha

```bash
cd kitsune_hello_flow
flutter pub get
flutter run
```

Si modificas el esquema Drift (`lib/core/infra/database/`) o anotaciones Riverpod que generan código, regenera los archivos `*.g.dart`:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Qué hace la app

- **Enviar Ping:** inserta un mensaje en la tabla local.
- **Obtener Todos:** lista los pings guardados.
- **Obtener Último:** muestra el ping más reciente (por `id` descendente).

La lógica de pantalla resuelve `ApiResponseRule<T>` en el notifier; la UI solo reacciona al estado (carga, éxito, error).

## Stack de este ejemplo

| Área         | Elección                          |
| ------------ | --------------------------------- |
| Estado       | Riverpod (`hooks_riverpod`)       |
| Widgets      | `HookConsumerWidget` donde aplica |
| Persistencia | Drift + `sqlite3_flutter_libs`    |
| Análisis     | `very_good_analysis`              |

## Estructura (`lib/`)

```
configs/          # constantes del proyecto
core/
  rules/          # data, services, consumers, responses
  uses/           # service use, origins, adapters
  infra/          # base de datos Drift (tablas, AppDatabase)
interface/
  app/            # MaterialApp, arranque de la app
  pages/ping/     # PingPage + logic (Riverpod)
  shared/
    injections/   # consumer + service use concretos
```

## Referencia Kitsune

Las reglas de capas, nombres posicionales y flujo de datos unidireccional están definidas en la documentación del monorepo **Kitsune Architecture** (este directorio es `examples/flutter/kitsune_hello_flow`).

## Tests

```bash
flutter test
```
