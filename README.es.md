<p align="center">
  <img src="site/web/logo.png" alt="Kitsune Architecture" width="320">
</p>

# Kitsune Architecture

**Español** · [English](README.md)

> La especificación de **Kitsune Architecture**. Versión actual: **Kitsune 3.0**.
> Se lee en el sitio: **<https://kitsune-architecture.github.io/kitsune-architecture/>**

Kitsune es una arquitectura de organización estructural para proyectos de software. Define con
precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con
los demás, independientemente del lenguaje, el framework o la tecnología. No es un framework, ni
una librería, ni una plantilla: es una estructura obligatoria, la misma en backend y en frontend,
donde solo la capa de interfaz cambia según el tipo de proyecto. Su idea central es que **todo es
un contenedor**: hay dos tipos, el contenedor con nombre y `container/`, y una forma fija que
comparte todo proyecto.

## Dónde leerla

- **[El sitio](https://kitsune-architecture.github.io/kitsune-architecture/es/)**: la
  especificación, Kitsune para pantallas, los tutoriales, las guías y las versiones anteriores, con buscador. Tiene
  también la especificación en un solo HTML para leerla sin conexión, y `llms.txt` para agentes.
- **En este repositorio**, la fuente en Markdown:
  [la especificación](site/content/es/spec/index.md), [la 2.0, archivada](site/content/es/archive/2.0/index.md) y
  [la 1.0, archivada y solo en español](site/content/es/archive/1.0/index.md).

Qué versiones hay y cuál es la actual lo dice [`versions.yaml`](site/versions.yaml); qué cambió en cada
una, el [CHANGELOG](CHANGELOG.md).

## Para llevarla a un proyecto

- [Adoptar Kitsune en un proyecto existente](site/content/es/guides/adopting-kitsune.md): cómo se lleva
  a un proyecto que ya tiene código, sin pararlo.
- [Kitsune para pantallas 1.0](site/content/es/implementations/screens/index.md), sobre la Base 3.0: la
  forma recomendada para una interfaz con pantallas, sin framework, lenguaje ni paquetes.
- Sus tutoriales, que la aplican paso a paso: [`kitsune_task_flow` 1.0](site/content/es/tutorials/flutter/kitsune-task-flow/index.md),
  en Flutter, que construye la app de ejemplo [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow),
  y [`kitsune_task_board` 1.0](site/content/es/tutorials/jaspr/kitsune-task-board/index.md), en
  [Jaspr](https://jaspr.site), que construye el sitio de ejemplo [`kitsune_task_board`](https://github.com/Kitsune-Architecture/kitsune_task_board).
- [Kitsune con agentes 0.1](site/content/es/agents/index.md), en alfa: qué leer y qué pedirle a un agente,
  con una plantilla de `AGENTS.md`, y [el agente de Kitsune](site/content/es/agents/agent/index.md), uno para
  cualquier tecnología y solo en texto, que prepara la carpeta de trabajo. Se instala desde
  [`kitsune-agents`](https://github.com/Kitsune-Architecture/kitsune-agents).
- [`kitsune_check_dart`](https://github.com/Kitsune-Architecture/kitsune_check_dart): la herramienta que comprueba la Base en un
  proyecto de Dart, con cualquier tecnología.
- Migración: [de la 2.0 a la 3.0](site/content/es/migration/v2.0-to-v3.0.md) y
  [de la 1.0 a la 3.0](site/content/es/migration/v1.0-to-v3.0.md).

## Este repositorio

| Ruta | Qué es |
|---|---|
| `site/content/es/`, `site/content/en/` | **La fuente**, dentro del sitio. El español es el original y el inglés su traducción |
| `site/` | El sitio (Jaspr): Kitsune Architecture leída desde un solo lugar, con los documentos como su contenido |
| `site/versions.yaml` | Las versiones, cuál es la actual, los ejemplos de los que los tutoriales toman el código y dónde está el agente |
| `site/skills/` | *Skills* para agentes, ninguna por tecnología, que apuntan a la documentación; el sitio las publica |
| `tool/docs_check/` | Las comprobaciones de la documentación; el CI las pasa en cada pull request |

## Contribuir

Un cambio en la especificación empieza por un issue con la plantilla **Spec change**, que lista qué
hay que actualizar en cada repositorio. Cómo se cambian los documentos (el español primero, las
versiones congeladas, las comprobaciones) está en [CONTRIBUTING.md](CONTRIBUTING.md).

## Licencia

[AGPL-3.0](LICENSE).
