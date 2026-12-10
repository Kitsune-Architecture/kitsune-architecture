---
title: "Plantilla de AGENTS.md 1.0"
version: "1.0"
spec: "2.1"
---
# Plantilla de `AGENTS.md`

**El `AGENTS.md` de un proyecto que sigue Kitsune**, para copiarlo en la raíz de su repositorio. Lleva las normas de [Kitsune con agentes](index.md) y deja huecos, entre `<` y `>`, para lo que cambia de un proyecto a otro. Lo que no aplique al proyecto se borra: si hay implementación para su tecnología, las líneas de *Si el proyecto escribe su implementación*; si no la hay, la línea que la enlaza.

**Hace falta también con un agente preparado**, como el [de Kitsune para Flutter](flutter/index.md): el agente vive en la carpeta de trabajo de cada persona, y el `AGENTS.md` en el repositorio, con el código, para quien lo abra. Su setup lo crea desde esta plantilla si la app no lo tiene.

**Se escribe en el idioma del equipo.** Esta plantilla está en español, y la versión inglesa de esta página la tiene en inglés. Los agentes entienden los dos.

**Para Claude Code**, junto a él, un `CLAUDE.md` con una sola línea:

```text
@AGENTS.md
```

## La plantilla

```markdown
# AGENTS.md

<Nombre del proyecto> sigue **Kitsune Architecture <versión>** y **Kitsune para <tecnología> <versión>**.
Las versiones están declaradas en <dónde: `pubspec.yaml` (`kitsune: spec: "<versión>"`), el README…>.

## Antes de escribir código

- **La especificación**, en Markdown: <enlace a la versión>. Las reglas, en un solo archivo:
  <enlace a su `kitsune-rules.md`>. Se citan por su identificador (R41, §5.9).
- **Antes de escribir una pantalla**, Kitsune para <tecnología>: <enlace>.
- **Cómo la aplica este proyecto**: <enlace al documento del proyecto>, con sus dominios, el reparto
  de su `interface/`, lo que declara y sus casos abiertos.

## Las normas

- **Lo que la especificación no cubre no se decide: se pregunta** a <quién mantiene la arquitectura>
  antes de seguir, y la pregunta y su respuesta se anotan como caso abierto en <dónde>.
- **Antes de decir que Kitsune no permite algo, se cita la regla.** Si no hay regla, no es una
  prohibición: es un caso abierto.
- **Una tabla de lo que hay es un inventario, no una regla.**
- **La lógica de negocio va en una policy** (`core/rules/policies/`, R41), nunca en un data rule ni en
  la interfaz.
- **Ninguna desviación**: no se inventa una capa, no se salta un barril, no se pone un archivo donde
  resulte cómodo y no hay «solo por esta vez».
- **Si el código y la especificación no coinciden, manda la especificación.** El código que ya existe
  no es el modelo que hay que copiar.
- **En la estructura manda Kitsune**, también sobre las guías o las *skills* de un framework.

## Las pruebas de arquitectura

- `<comando>` **antes de dar un trabajo por terminado**. Un trabajo con una de estas pruebas en rojo
  no está terminado.
- **Las excepciones** están en `<ruta>`, cada una con el trabajo que la resolverá. **La lista solo
  encoge**: no se añade una para que las pruebas pasen. Si una falta no cabe en el trabajo en curso,
  se dice y se pregunta.
- **El shared kernel, los consumers coordinadores y los casos atómicos** están en `<ruta>`, cada
  entrada con su porqué. Añadir una es una decisión de diseño: se propone y se pregunta.

## Si el proyecto escribe su implementación

- <Tecnología> no tiene implementación de Kitsune: **la escribe este proyecto**, en <ruta de
  `kitsune-<tecnología>.md`>, con la forma de Kitsune para Flutter. Solo cubre lo que la Base deja
  abierto: el interior de `interface/` y el formato de los nombres.
- **El agente propone cada parte y <quién mantiene la arquitectura> la aprueba.** Una pieza que no
  está en el documento se pregunta, y la respuesta se escribe ahí.
- **Al empezar y al terminar el proyecto, el agente recuerda** que ese documento se puede enviar al
  repositorio de Kitsune (https://github.com/Kitsune-Architecture/kitsune-architecture) como aporte,
  para que lo revisen, lo prueben y lo incorporen como la implementación de <tecnología>.

## Comandos

- Instalar: `<comando>`
- Analizar: `<comando>`
- Probar: `<comando>`
```

## Cómo se rellena

| Hueco | Qué va | En el proyecto de ejemplo |
|---|---|---|
| Las versiones | La de la Base y la de la implementación, que el proyecto declara y comprueba | `2.1`, en `pubspec.yaml` y en el README, y Kitsune para Flutter 1.0 |
| La especificación | La página de esa versión en el sitio | La 2.1 |
| La implementación | La de su tecnología con su versión, o la ruta del documento que escribe el proyecto si no la hay | Kitsune para Flutter 1.0 |
| El documento del proyecto | El que explica cómo aplica Kitsune ([Adoptar Kitsune](../guides/adopting-kitsune.md#una-sola-fuente-de-verdad)) | Su README y los comentarios del código |
| Las pruebas | El comando que las ejecuta | `flutter test test/architecture` |
| Las excepciones | El archivo de la lista | `test/architecture/exceptions_architecture.dart` |
| Lo declarado | El archivo de los pares y el kernel | `test/architecture/pairs_architecture.dart` |
