---
title: "kitsune_task_board 1.0"
version: "1.0"
spec: "3.0"
---
# kitsune_task_board 1.0

**Un tutorial de Kitsune en Jaspr, versión 1.0. Paso a paso, construyendo un sitio real**: [`kitsune_task_board`](https://github.com/Kitsune-Architecture/kitsune_task_board), un tablero público de proyectos y tareas, generado como sitio estático. Cada etapa añade una parte del sitio y explica lo que Kitsune pide en Jaspr para entenderla.

![La página de un proyecto, en ancho](images/project_wide.png)

## 1. Qué es este tutorial

Te enseña a construir un sitio Jaspr con Kitsune Architecture. **Da por sabido lo básico de Dart y de Jaspr**: componentes, `async` y qué es generar un sitio estático. **Y conviene haber hecho antes el [tutorial de Flutter](../../flutter/kitsune-task-flow/index.md)**, o conocer la Base: este tutorial explica a fondo lo que es propio de Jaspr, y lo que es igual en cualquier tecnología lo enseña y lo enlaza, sin volver a contarlo.

**No es normativo.** Lo que un proyecto Kitsune tiene que cumplir lo dicen la [Documentación Base 3.0](../../../spec/index.md), igual para toda tecnología, y [Kitsune para pantallas 1.0](../../../implementations/screens/kitsune-screens.md), igual para toda interfaz con pantallas. Este tutorial los aplica a un sitio concreto en Jaspr y enlaza a ellos cada vez que usa una regla: cuando veas **«Base»** o **«Pantallas»**, el tema está explicado a fondo allí y aquí solo se usa. Lo que ponen Jaspr, Dart y los paquetes del sitio está reunido en [Jaspr y Dart](08-jaspr-and-dart.md). Es la versión 1.0 del tutorial, la de Jaspr en Kitsune; se llama como el proyecto que construye.

## 2. De dónde sale el código

**Todo el código de este tutorial es el del ejemplo, en su etiqueta `v1.0.0`**, que implementa Kitsune 3.0 y sigue Kitsune para pantallas 1.0. No se copia a mano: cada bloque lleva encima de qué archivo y de qué región sale, y una comprobación del repositorio falla si el bloque y el ejemplo dejan de coincidir. **Las capturas** las genera un script del ejemplo (`dart run tool/screenshots.dart`), en esa misma etiqueta.

Como el ejemplo ya está terminado, cada etapa enseña **la forma final** de lo que añade. Los comentarios del código explican por qué cada pieza vive donde vive: léelos, son parte del tutorial. **Aquí los lees en español; en el repositorio están en inglés**, el idioma que el ejemplo declara en su `kitsune.json` (`language`, [§8.5](../../../spec/08-testing.md)). Solo cambian los comentarios: el código es el mismo. Los textos que ve la persona están en español en los dos sitios, porque son del producto.

## 3. El sitio que vamos a construir

Los proyectos están en archivos YAML, uno por proyecto, en `data/projects/`. **Al compilar**, el sitio genera una portada con el avance de cada proyecto y una página por proyecto. **En el navegador**, las tareas de un proyecto se filtran por estado, y una búsqueda encuentra tareas de todos los proyectos.

**El dominio es el mismo que el del tutorial de Flutter**: proyectos y tareas. Es a propósito. Comparando los dos se ve qué no cambia de una tecnología a otra (`core/rules/`, casi entero) y qué sí (`infra/` e `interface/`).

**Lo que Jaspr añade**, y por eso ocupa casi todo el tutorial:

- **Dos entornos.** Una parte del código corre al generar, con el disco a mano, y otra en el navegador, sin él. Kitsune tiene que funcionar igual en los dos.
- **Cargar datos al generar.** Una página espera a sus datos antes de existir, y un fallo puede generar la página con un aviso o parar la compilación.
- **Qué se hidrata.** Solo responden en el navegador las piezas que lo necesitan, y lo que les llega son tipos simples, nunca un data rule.
- **Lo que se escribe al generar**: el índice de búsqueda, que no es una página.

**Lo que no aparece**, porque este sitio no lo necesita: el modo servidor de Jaspr, el contenido en Markdown (`jaspr_content`) y el control de acceso. El sitio de la propia documentación de Kitsune usa `jaspr_content`, y [Jaspr y Dart](08-jaspr-and-dart.md#77-el-contenido) explica cómo encaja.

## 4. Las herramientas

Son las del ejemplo, fijadas en su versión exacta. Se podría cambiar cualquiera por otra equivalente sin romper la arquitectura, siempre que cada pieza siga haciendo su papel.

| Herramienta | Para qué sirve | Versión |
|---|---|---|
| Dart | El lenguaje | 3.13 |
| Jaspr (y `jaspr_cli`) | El framework: genera el sitio e hidrata lo que responde | 0.23.4 |
| jaspr_router | Las rutas: una por página | 0.9.0 |
| jaspr_riverpod | El estado que cruza piezas, en el navegador | 0.4.6 |
| yaml | Leer los archivos de los proyectos | 3.1.4 |
| universal_web | El navegador, desde código que también compila al generar | 1.1.1+2 |

**Los archivos generados** (`*.options.dart`, `*.imports.dart` y la carpeta `lib/generated/`) los escribe Jaspr. Para Kitsune no existen: no cuentan en la estructura, no se editan a mano y no cambian dónde va cada cosa.

## 5. Las etapas

| Etapa | Qué añade |
|---|---|
| [0 · El terreno](01-the-ground.md) | El paquete, las tres capas, los dos archivos de arranque y los datos |
| [1 · El cerebro: `core/`](02-the-core.md) | Leer una fuente de archivos: origin, policy, adapter, el fallo que dice dónde, y la `infra/` de un solo entorno |
| [2 · Generar las páginas](03-generating-pages.md) | La lógica que decide al generar, la página que la espera y el router que sale de los datos |
| [3 · Lo que responde](04-what-responds.md) | `@client`, lo que cruza al navegador y el estado de una sola pieza |
| [4 · La búsqueda](05-the-search.md) | Escribir el índice al generar, leerlo en el navegador por `core/` y los barriles en los dos entornos |
| [5 · Las pruebas](06-the-tests.md) | Las pruebas de arquitectura de Jaspr, los dobles y las capturas |
| [Cierre](07-closing.md) | Publicar bajo una ruta, lo construido y una lista para revisar el tuyo |
| [Jaspr y Dart](08-jaspr-and-dart.md) | Para consultar: lo que ponen Jaspr, Dart y los paquetes del proyecto a Kitsune para pantallas |
