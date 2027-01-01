---
title: "Plantilla de AGENTS.md"
version: "0.1"
spec: "3.0"
---
# Plantilla de `AGENTS.md`

**El `AGENTS.md` de un proyecto que sigue Kitsune**, para copiarlo en la raíz de su repositorio. Lleva las normas de [Kitsune con agentes](index.md) y deja huecos, entre `<` y `>`, para lo que cambia de un proyecto a otro. Lo que no aplique al proyecto se borra: si sigue una forma recomendada, las líneas de *Si el proyecto escribe su forma*; si no sigue ninguna, la línea que la enlaza.

**Hace falta también con el [agente de Kitsune](agent/index.md) instalado**: el agente vive en la carpeta de trabajo de cada persona, y el `AGENTS.md` en el repositorio, con el código, para quien lo abra. Su instalación lo crea desde esta plantilla si la app no lo tiene.

**Se escribe en el idioma del equipo.** Esta plantilla está en español, y la versión inglesa de esta página la tiene en inglés. Los agentes entienden los dos.

**Para Claude Code**, junto a él, un `CLAUDE.md` con una sola línea:

```text
@AGENTS.md
```

## 1. La plantilla

```markdown
# AGENTS.md

<Nombre del proyecto> sigue **Kitsune Architecture <versión>** y **<la forma recomendada> <versión>**.
Las dos están declaradas en `kitsune.json`: la Base en `base`, y la forma en la nota de `interface`.

## Antes de escribir código

- **La especificación**, en Markdown: <enlace a la versión>. Las reglas, en un solo archivo:
  <enlace a su `kitsune-rules.md`>. Se citan por su identificador (R41, §5.9).
- **Antes de tocar `interface/`**, su mapa, en `kitsune.json`: qué es cada contenedor, qué contiene y
  para qué sirve. La forma que sigue, <la forma recomendada>: <enlace>.
- **Cómo la aplica este proyecto**: <enlace al documento del proyecto>, con sus dominios y lo que
  declara.

## Las normas

- **Lo que la especificación no cubre es un caso abierto** (§1.4.1). El agente propone una solución que
  no contradiga ninguna regla y pregunta a <quién mantiene el proyecto> antes de seguir; la aprobada se
  declara en `openCases` de `kitsune.json`, y se recomienda enviarla a Kitsune en un *issue*.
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
- **Las excepciones** están en `kitsune.json` (`exceptions`), cada una con el trabajo que la
  resolverá. **Solo encogen**: no se añade una para que las pruebas pasen. Si una falta no cabe en el
  trabajo en curso, se dice y se pregunta.
- **El shared kernel, los consumers coordinadores y los casos atómicos** están en `kitsune.json`,
  cada entrada con su porqué. Añadir una es una decisión de diseño: se propone y se pregunta.
- **El mapa de `interface/`** no se cambia para que las pruebas pasen: cambiarlo es cambiar la forma
  del proyecto, y se propone y se pregunta.

## Si el proyecto escribe su forma

- <Tipo de interfaz> no sigue una forma recomendada de Kitsune: **la escribe este proyecto**, en su
  mapa de `kitsune.json` y, si merece explicarse, en <ruta de `kitsune-<tipo de interfaz>.md`>, como
  Kitsune para pantallas. Solo cubre lo que la Base deja abierto: `interface/` fuera de su frontera
  con `core/`.
- **El agente propone cada parte y <quién mantiene el proyecto> la aprueba.** Un contenedor o una
  pieza que no está en la forma se pregunta, y la respuesta se escribe ahí.
- **Al empezar y al terminar el proyecto, el agente recuerda** que esa forma se puede enviar al
  repositorio de Kitsune (https://github.com/Kitsune-Architecture/kitsune-architecture) como aporte,
  para que la revisen, la prueben y la incorporen como la forma recomendada de <tipo de interfaz>.

## Comandos

- Instalar: `<comando>`
- Analizar: `<comando>`
- Probar: `<comando>`
```

## 2. Cómo se rellena

| Hueco | Qué va | En el proyecto de ejemplo |
|---|---|---|
| Las versiones | La de la Base y la de la forma recomendada, que el proyecto declara y comprueba | La 3.0 en `kitsune.json` (`base`), y Kitsune para pantallas 1.0 en la nota de su `interface` |
| La especificación | La página de esa versión en el sitio | La 3.0 |
| La forma | La forma recomendada que sigue, con su versión, o la ruta del documento que escribe el proyecto si no sigue ninguna | Kitsune para pantallas 1.0 |
| El documento del proyecto | El que explica cómo aplica Kitsune ([Adoptar Kitsune](../guides/adopting-kitsune.md#12-una-sola-fuente-de-verdad)) | Su README y los comentarios del código |
| Las pruebas | El comando que las ejecuta, con la herramienta de Kitsune entre ellas | `flutter test test/architecture` |
