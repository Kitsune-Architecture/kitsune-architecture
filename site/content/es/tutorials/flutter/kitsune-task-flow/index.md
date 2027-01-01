---
title: "kitsune_task_flow 1.0"
version: "1.0"
spec: "3.0"
---
# kitsune_task_flow 1.0

**Un tutorial de Kitsune en Flutter, versión 1.0. Paso a paso, construyendo una app real**: [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow), un gestor de proyectos y tareas. Cada etapa añade una parte de la app y explica las ideas de Kitsune que hacen falta para entenderla.

![La lista de proyectos, en ancho](images/projects_wide.png)

## 1. Qué es este tutorial

Te enseña a construir una app Flutter con Kitsune Architecture **sin que la conozcas de antes**: cada idea se explica la primera vez que aparece. Solo se da por sabido lo básico de Flutter y de Dart: widgets, `async` y clases.

**No es normativo.** Lo que un proyecto Kitsune tiene que cumplir lo dicen la [Documentación Base 3.0](../../../spec/index.md), igual para toda tecnología, y [Kitsune para pantallas 1.0](../../../implementations/screens/kitsune-screens.md), igual para toda interfaz con pantallas. Este tutorial los aplica a una app concreta en Flutter y enlaza a ellos cada vez que usa una regla: cuando veas **«Base»** o **«Pantallas»**, el tema está explicado a fondo allí y aquí solo se usa. Lo que ponen Flutter, Dart y los paquetes de la app está reunido en [Flutter y Dart](11-flutter-and-dart.md). Es la versión 1.0 del tutorial, la de Flutter en Kitsune; se llama como el proyecto que construye.

## 2. Con el agente o a mano

**Puedes seguirlo de las dos formas.** A mano, escribiendo cada archivo de cada etapa. O con un agente de código: **instala primero el [agente de Kitsune](../../../agents/agent/index.md)**, que prepara la carpeta de trabajo preguntándote y te propone los comandos del proyecto, y después pídele cada etapa. El agente trabaja con su [método](../../../agents/agent/method.md): te presenta un plan, espera tu «aprobado», corre las pruebas y te deja un guion para comprobar el resultado.

## 3. De dónde sale el código

**Todo el código de este tutorial es el del ejemplo, en su etiqueta `v3.0.0`**, que implementa Kitsune 3.0 y sigue Kitsune para pantallas 1.0. No se copia a mano: cada bloque lleva encima de qué archivo y de qué región sale, y una comprobación del repositorio falla si el bloque y el ejemplo dejan de coincidir. **Las capturas** las genera un script del ejemplo (`flutter test screenshots`), en esa misma etiqueta.

Como el ejemplo ya está terminado, cada etapa enseña **la forma final** de lo que añade. Los comentarios del código explican por qué cada pieza vive donde vive: léelos, son parte del tutorial. **Aquí los lees en español; en el repositorio están en inglés**, el idioma que el ejemplo declara en su `kitsune.json` (`language`, [§8.5](../../../spec/08-testing.md)). Solo cambian los comentarios: el código es el mismo. Los textos que ve la persona están en español en los dos sitios, porque son del producto.

## 4. La app que vamos a construir

`kitsune_task_flow` maneja proyectos, y cada proyecto tiene tareas. Siendo pequeña, obliga a usar casi todo lo que ofrece Kitsune: dos dominios que se relacionan, una base de datos local, reglas de negocio, fallos que la persona entiende, listas que se actualizan solas, un borrado que toca los dos dominios a la vez, copias de seguridad que pueden fallar sin que falle lo demás y varias pantallas con navegación.

**Lo que no aparece, a propósito**, porque esta app no lo necesita: el control de acceso (no hay inicio de sesión), los tipos compartidos entre dominios (*shared kernel*) y el efecto secundario no atómico. Existen en Kitsune; forzarlos aquí haría el tutorial más confuso. Lo diremos al pasar cerca de cada uno. **El presenter tampoco aparece, pero por otra razón**: es una pieza del backend, y en un frontend la vista lee el data rule directamente.

## 5. Las herramientas

Son las del ejemplo, no las de Kitsune: se podría cambiar cualquiera por otra equivalente sin romper la arquitectura, siempre que cada pieza siga haciendo su papel.

| Herramienta | Para qué sirve | Versión |
|---|---|---|
| Flutter (fijado con FVM) | El framework de la app | 3.44.7 |
| Riverpod | Conecta las piezas y guarda el estado de las pantallas | 3.2 |
| go_router | El paso de una pantalla a otra | 17.1 |
| Drift | La base de datos local (la fuente de datos del ejemplo) | 2.31 |
| build_runner | Genera código por nosotros (los archivos `.g.dart`) | 2.11 |

**Los archivos `.g.dart`** los escriben Riverpod, go_router y Drift. Para Kitsune no existen: no cuentan en la estructura, no se editan a mano y no cambian dónde va cada cosa. Cada vez que aparezcan, ignóralos.

## 6. Las etapas

| Etapa | Qué añade |
|---|---|
| [0 · Preparar el terreno](01-the-ground.md) | Las tres capas, `configs/` y los barriles |
| [1 · El cerebro: `core/`](02-the-core.md) | El data rule, la respuesta, los fallos con su clave, la policy y la frontera de error |
| [2 · La primera pantalla](03-the-first-screen.md) | El injection, la lógica, la página, la vista y las frases de los fallos |
| [3 · Otra pantalla y la navegación](04-navigation.md) | El router, navegar por nombre y el fallo «no encontrado» |
| [4 · Un segundo dominio: las tareas](05-a-second-domain.md) | Relacionar por id, y una lógica que vive en su pantalla |
| [5 · Tiempo real y borrado atómico](06-real-time-and-atomic.md) | La operación continua, apagar la escucha, la transacción entre dominios y qué hacer cuando falla un paso |
| [6 · El layout](07-the-layout.md) | Un marco con pestañas, y lo que se comparte en `shared/` |
| [7 · Las pruebas](08-the-tests.md) | Los dobles, las pruebas de arquitectura y las capturas |
| [Patrones de edición](09-editing-patterns.md) | Cómo entra en el núcleo una edición interactiva |
| [Cierre](10-closing.md) | Lo construido, el mapa de `interface/` y una lista para revisar la tuya |
| [Flutter y Dart](11-flutter-and-dart.md) | Para consultar: lo que ponen Flutter, Dart y los paquetes del proyecto a Kitsune para pantallas |
