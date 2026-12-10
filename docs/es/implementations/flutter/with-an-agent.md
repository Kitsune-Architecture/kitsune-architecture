---
title: "Con un agente"
version: "1.0"
spec: "2.1"
---
# Con un agente

**Kitsune para Flutter 1.0 tiene su agente: el [agente de Kitsune para Flutter 1.0](../../agents/flutter/index.md)**, que va en pareja con ella. Es un agente de código preparado para un proyecto Kitsune para Flutter, para Claude Code, OpenCode o cualquier agente que lea un `AGENTS.md`. **Usarlo es opcional**: el [tutorial](../../tutorials/flutter/index.md) se puede seguir igual a mano.

Esta página explica lo que monta, dónde va tu proyecto y cómo se trabaja con él. Todo el detalle está en [su página](../../agents/flutter/index.md).

## La carpeta de trabajo

**El agente no trabaja dentro de tu app, sino en una carpeta de trabajo**: una carpeta normal de tu disco, que no es un repositorio, con todo lo que hace falta dentro. Ahí están los repositorios de tu proyecto, tu cuaderno y el propio agente. **Abres tu agente en ella**, y desde ahí ve a la vez la app y su documentación.

Así queda después del setup, con una app y su documentación en repositorios aparte:

```text
mi-proyecto/           ← la carpeta de trabajo
│
├── mi_app/            ← TU PROYECTO: la app
│   ├── lib/  test/  pubspec.yaml
│   ├── AGENTS.md      ← lo crea el setup si falta
│   └── CLAUDE.md      ← una sola línea: @AGENTS.md
│
├── mi_app_docs/       ← la documentación, si va aparte
│
├── notebook/          ← TU CUADERNO: git local, sin remoto
│   ├── CONTEXT.md     ← dónde estás: el «AHORA» y la bitácora
│   ├── profile.md     ← quién eres
│   ├── project.md     ← cómo es el proyecto
│   ├── seal.json      ← el sello: ramas y commits
│   └── plans/  records/  scripts/  …
│
├── kitsune/           ← EL AGENTE: método y herramientas
│
└── CLAUDE.md  AGENTS.md  opencode.json  .claude/
                       ← lo que lee tu agente al empezar
```

**Cada cosa es de alguien distinto**, y por eso no se mezclan:

| Qué | De quién es | ¿Va a GitHub? |
|---|---|---|
| La app y su documentación | Del proyecto | **Sí**, cada una en su repositorio, como siempre |
| `notebook/` | Tuyo: tus planes, tus guiones y por dónde vas | **No**: es un repositorio git local, sin remoto |
| `kitsune/` y lo que lee tu agente | Del agente: los pone y los actualiza el setup | No, y no se editan a mano |

**Por qué una carpeta y no dentro de la app.** Tu cuaderno y tus planes a medio decidir no son parte del proyecto: dentro de la app acabarían en sus commits o en su `.gitignore`. Y un trabajo puede tocar a la vez la app y su documentación, que son dos repositorios: la carpeta los ve juntos.

## Dónde va tu proyecto

**Tu proyecto no se copia a mano dentro de la carpeta: se lo dices al setup**, repositorio a repositorio, y él lo pone. Para cada uno pregunta la carpeta, la dirección, si es la app o la documentación, y su rama de integración.

| Tu caso | Qué le dices al setup | Qué hace |
|---|---|---|
| **El proyecto ya está en GitHub** | Su dirección y su rama, por ejemplo `main` | Lo clona en la carpeta, en esa rama |
| **Colaboras** en un proyecto de otra persona | Lo mismo, y después la dirección de tu copia (*fork*) | Clona tu copia y añade la del proyecto como `upstream` |
| **Ya lo tienes en tu disco** | Mueve antes su carpeta dentro de la carpeta de trabajo, y da ese nombre | Ve que ya está y la deja como está |
| **Empiezas de cero** | Deja la dirección vacía | Crea el repositorio con `git init`, en la rama que digas |
| **La documentación va dentro de la app** | No la añadas como repositorio | Te pregunta en qué carpeta de la app está |

**Al empezar de cero**, el repositorio está vacío: el proyecto Flutter lo crea la primera rama. Por ejemplo, pídele al agente la etapa 0 del [tutorial](../../tutorials/flutter/01-the-ground.md).

**Un proyecto, una carpeta de trabajo.** Si trabajas en dos proyectos, cada uno tiene la suya, con su cuaderno.

## Instalarlo

Con Git y Flutter instalados, se descarga el repositorio de Kitsune y se corre el setup del agente:

```
git clone https://github.com/Kitsune-Architecture/kitsune-architecture.git
```

```
dart run kitsune-architecture/agents/flutter/setup.dart
```

El setup **empieza en inglés** y lo primero que pregunta es la carpeta de trabajo y el idioma: si eliges español, sigue en español. Después **pregunta** tu perfil y los repositorios del proyecto, con una sugerencia en cada pregunta. **Y monta la carpeta** como en el diagrama: clona los repositorios, crea el `AGENTS.md` de la app si no lo tiene, crea el cuaderno en `notebook/`, instala el agente en `kitsune/` y crea lo que lee cada agente al abrir una sesión.

## Cómo se trabaja

```text
tú                                       agente
 │ ── pides algo ──────────────────────▶│
 │ ◀─────── un plan, sin tocar código ──│
 │ ── «aprobado» ──────────────────────▶│
 │                                      │ rama, fases,
 │                                      │ pruebas, commits
 │ ◀─────────────── la app y un guion ──│
 │ ── pasas el guion: «cierra la rama» ▶│
 │ ◀──── los comandos de merge y push ──│
 │                                      │
 └ corres tú el merge y el push
```

1. **Abre tu agente en la carpeta de trabajo**, no dentro de la app: lee solo el método, tu perfil, el proyecto y por dónde vas, y te dice si el sello coincide con git.
2. **Pídele lo que quieras hacer**, por ejemplo la siguiente etapa del [tutorial](../../tutorials/flutter/index.md). Te presenta un plan con sus decisiones, y no toca código hasta que digas **«aprobado»**.
3. **Trabaja solo**: crea la rama, hace cada fase con sus pruebas y su commit, arranca la app y te deja un guion.
4. **Pasas el guion**, y cuando esté bien dices **«cierra la rama»**: te entrega los comandos de merge y de push, que corres tú. **El agente nunca sube nada.**

Lo que pregunta el setup, el cuaderno archivo por archivo, lo que hace cada agente, cómo se actualiza y qué hacer si algo no cuadra: en [el agente de Kitsune para Flutter 1.0](../../agents/flutter/index.md), en «Agentes por implementación». Cómo trabaja, en [su método](../../agents/flutter/method.md).
