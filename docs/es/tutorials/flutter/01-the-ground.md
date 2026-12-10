---
title: "Etapa 0 · Preparar el terreno"
version: "1.0"
spec: "2.1"
---
# Etapa 0 · Preparar el terreno

> **Base**: [las tres capas](../../spec/04-structure.md#41-raíz-del-proyecto), [`configs/`](../../spec/04-structure.md#42-configs) y [los barriles](../../spec/03-containers.md#33-barrel-files-la-regla-de-exposición).

**Objetivo**: un proyecto Flutter con la forma de Kitsune, antes de que haya lógica. Es marcar los cimientos antes de levantar paredes.

## Las tres capas

Todo proyecto Kitsune, sea en Flutter o en cualquier otra tecnología, se organiza en las mismas tres capas. Las define la Base y son iguales en todas partes; **lo único que cambia de una tecnología a otra es el interior de `interface/`**, y de eso trata [Kitsune para Flutter](../../implementations/flutter/kitsune-flutter.md).

- **`configs/`**: lo global de la app que no depende de cómo se ve: su nombre, su versión, las rutas de sus imágenes.
- **`core/`**: el cerebro. Qué es un proyecto, qué reglas cumple, cómo se crea y cómo se guarda. **No sabe nada de Flutter ni de pantallas.**
- **`interface/`**: lo que la persona ve y toca. Es la única capa cuya forma depende de la tecnología.

**Cada capa hace lo suyo sin meterse en lo de las otras**: `core/` no sabe que existe una pantalla, e `interface/` no sabe cómo se guardan los datos. En Flutter, las tres son carpetas dentro de `lib/`, y `main.dart`, fuera de ellas, solo enciende la app:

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
├── main.dart          Punto de entrada (fuera de las tres capas)
├── configs/           Lo global: nombre, versión, assets
├── core/              rules/ · uses/ · infra/
└── interface/         app/ · layouts/ · pages/ · shared/
```

## `configs/` y los barriles

Una pieza que verás en todo Kitsune es **el barril**: un archivo sin lógica propia que solo reexporta otros, para que el resto de la app importe una sola cosa en vez de diez. Es **la puerta de entrada de su carpeta**, y lo que no pasa por ella no se ve desde fuera.

En `configs/constants/app/` hay un solo archivo real, así que **ese archivo es su propia puerta**: no se crea un barril aparte a su lado. A eso se le llama **barril compuesto**. Solo cuando una carpeta tiene varios archivos reales se crea un barril que los reexporta.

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

Las imágenes, como el logo, viven fuera de `lib/`, en `assets/`, como es costumbre en Flutter. `configs/` guarda **la ruta** de cada una, no el archivo.

## La versión de Kitsune que implementa

El ejemplo dice en su `pubspec.yaml` qué versión de Kitsune implementa, y una prueba comprueba que su README dice lo mismo:

```yaml
kitsune:
  spec: "2.1"
```

Un proyecto tuyo puede hacer lo mismo: quien lo abra sabe qué documentación seguir.

## Comprobar la etapa

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
```

Si el análisis responde *No issues found*, el terreno está listo.
