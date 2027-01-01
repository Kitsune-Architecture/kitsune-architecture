---
title: "Etapa 0 · El terreno"
version: "1.0"
spec: "3.0"
---
# Etapa 0 · El terreno

> **Base**: [la raíz del proyecto](../../../spec/04-structure.md#41-raíz-del-proyecto) y [los barriles](../../../spec/03-containers.md#33-barrel-files-la-regla-de-exposición). **Pantallas**: [la raíz](08-jaspr-and-dart.md#72-la-raíz) y [los dos entornos](08-jaspr-and-dart.md#71-los-dos-entornos).

**Objetivo**: un paquete Jaspr con las tres capas de Kitsune, sus dos archivos de arranque y los datos del tablero. Todavía no genera nada que se vea: es el suelo sobre el que va todo lo demás.

## 0.1 El paquete

Un sitio estático de Jaspr se declara con `mode: static`: al compilar, **cada ruta se genera como su propio HTML**. Las versiones van fijadas, y entre las de desarrollo está `kitsune_check_dart`, la herramienta que comprueba la Base ([etapa 5](06-the-tests.md#51-las-pruebas-de-arquitectura)). **Qué versión de Kitsune sigue no lo dice el paquete, sino su `kitsune.json`**, en la raíz: la de la Base, y en la nota de `interface`, la forma que sigue, Kitsune para pantallas 1.0 ([etapa 0 del tutorial de Flutter](../../flutter/kitsune-task-flow/01-the-ground.md#03-la-versión-de-kitsune-que-implementa-kitsunejson)).

<!-- include kitsune_task_board:pubspec.yaml -->
```yaml
name: kitsune_task_board
description: "Example of Kitsune Architecture 3.0 and Kitsune for screens 1.0 in Jaspr: a public board of projects and tasks, generated as a static site."
publish_to: none
version: 1.0.0

# Las versiones están fijadas: las mismas que el sitio de Kitsune.
environment:
  sdk: ">=3.13.0 <3.14.0"

dependencies:
  jaspr: 0.23.4
  jaspr_riverpod: 0.4.6
  jaspr_router: 0.9.0
  path: 1.9.1
  universal_web: 1.1.1+2
  yaml: 3.1.4

dev_dependencies:
  build_runner: 2.15.1
  build_web_compilers: 4.8.5
  jaspr_builder: 0.23.4
  # Comprueba la Base de Kitsune (§8.4): la corre una prueba de
  # test/architecture/. Viene de su repositorio, por su etiqueta: v3.0.x
  # comprueba Kitsune 3.0.
  kitsune_check_dart:
    git:
      url: https://github.com/Kitsune-Architecture/kitsune_check_dart
      path: packages/kitsune_check_dart
      ref: v3.0.0
  lints: 6.1.0
  test: 1.31.1

jaspr:
  mode: static
```

## 0.2 Las tres capas, y dos archivos de arranque

```text
lib/
├── configs/                    La configuración: constantes y entorno
├── core/                       El cerebro: reglas, casos de uso e infra
├── interface/                  Lo que se genera y lo que responde
├── main.server.dart            ← el archivo de arranque de la generación
├── main.server.options.dart    ← generado por Jaspr
├── main.client.dart            ← el archivo de arranque del navegador
├── main.client.options.dart    ← generado por Jaspr
└── generated/                  ← generado por Jaspr
```

**Las tres capas son las de cualquier proyecto Kitsune**, en cualquier tecnología. Lo que tiene Jaspr de distinto se ve en la raíz: **dos archivos de arranque**, porque el código corre en dos sitios.

| Entorno | Cuándo corre | Qué tiene a mano |
|---|---|---|
| **Generación** | Al compilar: `jaspr build` | El disco (`dart:io`) |
| **Navegador** | Al abrir la página, solo en las piezas que responden | La red y la página (`package:web`) |

La Base admite, junto al archivo de arranque, los archivos que el framework exija en ese nivel ([§4.1](../../../spec/04-structure.md#41-raíz-del-proyecto)), y lo que genera una herramienta no cuenta. Jaspr busca ahí sus dos archivos de arranque y escribe ahí lo que genera, así que **no es una excepción**. Lo que sigue prohibido se cumple igual: ninguna carpeta propia al lado de las capas.

**El de la generación** lee el tablero y genera una página por ruta. Arranca y nada más: el tablero lo lee una lógica, por `core/`, como se verá en la etapa 2.

<!-- include kitsune_task_board:lib/main.server.dart -->
```dart
/// El archivo de arranque de la generación: lee el tablero por `core/` y genera
/// una página por ruta. `tool/after_build.dart` añade lo que no es una
/// página: el índice de búsqueda.
library;

import 'package:jaspr/server.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_task_board/interface/interface.dart';

import 'main.server.options.dart';

Future<void> main() async {
  final options = defaultServerOptions;
  Jaspr.initializeApp(
    // Sin `clientId`: Jaspr añadiría el script del navegador desde la raíz
    // del dominio, y el sitio puede servirse bajo una base (GitHub Pages).
    // La aplicación lo declara con la base delante.
    options: ServerOptions(
      clients: options.clients,
      stylesId: options.stylesId,
      styles: options.styles,
    ),
  );
  runApp(ProviderScope(child: appInterface(await BoardLogicShared.load())));
}
```

**El del navegador** hidrata las piezas que responden, todas bajo un mismo `ProviderScope`.

<!-- include kitsune_task_board:lib/main.client.dart -->
```dart
/// El archivo de arranque del navegador: las piezas que responden (`@client`),
/// todas bajo un mismo `ProviderScope`, para que el estado que cruza piezas
/// se comparta aunque cada una se hidrate por separado.
library;

import 'package:jaspr/client.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';

import 'main.client.options.dart';

void main() {
  Jaspr.initializeApp(options: defaultClientOptions);
  runApp(const ProviderScope(child: ClientApp()));
}
```

## 0.3 Fuera de `lib/`

**Kitsune no controla lo que está fuera de `lib/`** ([§4.1](../../../spec/04-structure.md#41-raíz-del-proyecto)): ahí el proyecto pone lo que necesita, con las convenciones de Dart. Este ejemplo tiene tres carpetas más:

```text
kitsune_task_board/
├── data/projects/    Los proyectos, un YAML cada uno: la fuente de datos
├── lib/
├── test/             Las pruebas (etapa 5)
└── tool/             after_build, serve y screenshots: herramientas, no el sitio
```

**`data/` son archivos, no código**: los YAML de los proyectos, como lo serían las imágenes de `assets/` en Flutter. **El código que los lee vive dentro de `lib/`, en `core/infra/`**, y es la única pieza que los abre. Un proyecto es un archivo, y su id es el nombre del archivo:

<!-- include kitsune_task_board:data/projects/lanzamiento.yaml -->
```yaml
name: Lanzamiento
description: Todo lo que hace falta para anunciar el producto el día del estreno.
tasks:
  - title: Fijar la fecha
    status: done
  - title: Nota de prensa
    status: done
  - title: Vídeo de presentación
    status: done
  - title: Correo a la lista de espera
    status: doing
```

**`tool/` son herramientas**: se corren a mano o en CI y no se publican. Kitsune no las controla, pero **este ejemplo las escribe como un archivo de arranque**: solo arrancan, y lo que hacen pasa por las capas, así que el trabajo sigue en `core/`. Si el sitio sirviera imágenes o fuentes tal cual, irían en `web/`, que este ejemplo no necesita.

## 0.4 `configs/`: lo que no es lógica

`configs/` es la capa de la configuración técnica. Aquí tiene dos estructuras:

- **`constants/`**: los nombres del sitio y las carpetas (`AppConstantConfig`), y los valores de los estilos (`StylesConstantConfig`), que se ven en la etapa 3.
- **`environments/`**: lo que depende de dónde se compila: la carpeta del paquete y la ruta bajo la que se publica el sitio.

<!-- include kitsune_task_board:lib/configs/environments/board/board_environment_config.dart -->
```dart
/// Desde dónde se compila el tablero y bajo qué ruta se publica.
///
/// Lee el entorno de la generación (§4.2) con lo que da el lenguaje, sin
/// importar nada: la carpeta de trabajo, de `Uri.base`, y la ruta, de una
/// definición de compilación (`jaspr build --dart-define=BOARD_BASE=…`). El
/// navegador recibe la ruta como un parámetro de lo que se hidrata.
abstract final class BoardEnvironmentConfig {
  /// La raíz del paquete: `jaspr build` corre desde ella.
  static String get root => Uri.base.toFilePath();

  /// La ruta bajo la que se sirve el sitio, que empieza y termina en `/`:
  /// `/` en local, `/kitsune_task_board/` en GitHub Pages. La da la
  /// definición `BOARD_BASE`.
  static String get base =>
      normalizedBase(const String.fromEnvironment('BOARD_BASE'));

  /// [base] con una `/` al principio y otra al final.
  static String normalizedBase(String base) {
    var b = base;
    if (!b.startsWith('/')) b = '/$b';
    if (!b.endsWith('/')) b = '$b/';
    return b;
  }
}
```

**`configs/` no importa nada**: la carpeta sale de `Uri.base`, y la ruta, de una definición de compilación, que el lenguaje da en los dos entornos. Así sirve igual al generar y en el navegador. No pasa lo mismo en `core/`, y eso pone a prueba los barriles.

## 0.5 Los barriles, en los dos entornos

Cada contenedor de Kitsune tiene **un barril**, su única puerta: desde fuera se entra por él y por ningún otro sitio. **Se entra por el barril del contenedor más alto que contiene lo que se busca y no contiene a quien lo busca**:

- Una página de `interface/` que necesita algo de `core/` importa `core/core.dart`. Nunca `core/rules/rules_core.dart`, aunque lo que busca esté ahí.
- La misma página, si necesita una constante, importa `configs/configs.dart`.
- Dentro de `core/`, un service use que necesita un adapter importa `core/uses/adapters/adapters_uses.dart`: está fuera de `adapters/`, pero dentro de `uses/`.

**Jaspr pone a prueba esta regla**, porque el navegador compila todo lo que alcanza por sus imports, aunque no lo use. Y `core/core.dart` reúne lo que sirve en el navegador (las reglas, los consumers) con `infra/`, que lee el disco con `dart:io`, que el navegador no tiene. Sería fácil pensar que el navegador tiene que entrar por un barril de más abajo. **No**: saltarse un barril es saltarse la única puerta del contenedor de arriba.

**La solución es que todo compile en los dos entornos.** Lo que solo existe al generar se importa con `@Import.onServer`. Jaspr genera, para el navegador, un sustituto que falla si se llama. Así `core.dart` compila en los dos, y el navegador entra por la misma puerta que todos. Se ve en la etapa 1, en la primera pieza de `infra/`.

**Lo que impide que el navegador lea el disco no es el import, sino quién instancia.** En Kitsune solo instancian los injections, y el injection de una pieza del navegador solo instancia piezas que sirven en el navegador. Una prueba lo vigila, siguiendo los nombres desde cada pieza que responde (etapa 5).

## 0.6 Qué hay al terminar

Un paquete que compila, con sus tres capas, sus barriles, sus dos archivos de arranque y sus datos. En la etapa 1, el cerebro: leer esos YAML por `core/`.
