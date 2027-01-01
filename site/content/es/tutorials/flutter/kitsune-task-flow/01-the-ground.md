---
title: "Etapa 0 · Preparar el terreno"
version: "1.0"
spec: "3.0"
---
# Etapa 0 · Preparar el terreno

> **Base**: [las tres capas](../../../spec/04-structure.md#41-raíz-del-proyecto), [`configs/`](../../../spec/04-structure.md#42-configs) y [los barriles](../../../spec/03-containers.md#33-barrel-files-la-regla-de-exposición).

**Objetivo**: un proyecto Flutter con la forma de Kitsune, antes de que haya lógica. Es marcar los cimientos antes de levantar paredes.

## 0.1 Las tres capas

Todo proyecto Kitsune, sea en Flutter o en cualquier otra tecnología, se organiza en las mismas tres capas. Las define la Base y son iguales en todas partes; **lo único que cambia de una tecnología a otra es el interior de `interface/`**, y de eso trata [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md). Lo que pone Flutter está en [Flutter y Dart](11-flutter-and-dart.md).

- **`configs/`**: lo global de la app que no depende de cómo se ve: su nombre, su versión, las rutas de sus imágenes.
- **`core/`**: el cerebro. Qué es un proyecto, qué reglas cumple, cómo se crea y cómo se guarda. **No sabe nada de Flutter ni de pantallas.**
- **`interface/`**: lo que la persona ve y toca. Es la única capa cuya forma depende de la tecnología.

**Cada capa hace lo suyo sin meterse en lo de las otras**: `core/` no sabe que existe una pantalla, e `interface/` no sabe cómo se guardan los datos. En Flutter, las tres son carpetas dentro de `lib/`, y `main.dart`, fuera de ellas, solo enciende la app:

<!-- include kitsune_task_flow:lib/main.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

/// El archivo de arranque del proceso.
///
/// Fuera de las tres capas. Su única responsabilidad es arrancar la app:
/// envolver el árbol en un `ProviderScope` (necesario para Riverpod) y montar
/// el widget raíz `AppInterface` expuesto por `interface/`.
void main() => runApp(const ProviderScope(child: AppInterface()));
```

```text
lib/
├── main.dart          El archivo de arranque (fuera de las tres capas)
├── configs/           Lo global: nombre, versión, assets
├── core/              rules/ · uses/ · infra/
└── interface/         app/ · layouts/ · pages/ · shared/
```

## 0.2 `configs/` y los barriles

Una pieza que verás en todo Kitsune es **el barril**: un archivo sin lógica propia que solo reexporta otros, para que el resto de la app importe una sola cosa en vez de diez. Es **la puerta de entrada de su carpeta**, y lo que no pasa por ella no se ve desde fuera.

En `configs/constants/app/` hay un solo archivo real, así que **ese archivo es su propia puerta**: no se crea un barril aparte a su lado. A eso se le llama **barril compuesto**. Solo cuando una carpeta tiene varios archivos reales se crea un barril que los reexporta.

<!-- include kitsune_task_flow:lib/configs/constants/app/app_constant_config.dart -->
```dart
/// Constantes globales de la aplicación.
///
/// Dominio `app` de la estructura `constants/`, en la capa `configs/`. Es el
/// único archivo real del dominio, así que actúa como su **barril compuesto**:
/// contiene el elemento principal y es el punto de acceso público del dominio.
/// No se crea un barril de dominio aparte ni un `container/`.
class AppConstantConfig {
  const AppConstantConfig._();

  /// Nombre visible de la aplicación.
  static const String applicationName = 'Kitsune Task Flow';

  /// Versión de la aplicación.
  static const String applicationVersion = '3.0.0';
}
```

Las imágenes, como el logo, viven fuera de `lib/`, en `assets/`, como es costumbre en Flutter. `configs/` guarda **la ruta** de cada una, no el archivo.

## 0.3 La versión de Kitsune que implementa: `kitsune.json`

**Todo proyecto Kitsune tiene su `kitsune.json`**, en la raíz ([§8.5](../../../spec/08-testing.md#85-el-mapa-de-interface)). Dice qué versión de la Base sigue, y tiene una parte por capa, cada una con una nota que dice quién fija su forma. La de `interface/` dice además qué forma sigue: aquí, Kitsune para pantallas 1.0, que se adopta copiando su mapa. El ejemplo empieza así:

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

**El mapa de `interface/`** dice qué es cada contenedor, qué contiene y para qué sirve, y las pruebas comprueban el código contra él ([etapa 7](08-the-tests.md)). Se va llenando con las etapas: cada una que añade un contenedor lo añade también al mapa. Una prueba del ejemplo comprueba además que sus README dicen las mismas versiones que `kitsune.json`.

## 0.4 Comprobar la etapa

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
```

Si el análisis responde *No issues found*, el terreno está listo.
