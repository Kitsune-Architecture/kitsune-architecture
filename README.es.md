<p align="center">
  <img src="assets/logo.png" alt="Kitsune Architecture" width="320">
</p>

# Kitsune Architecture

**Español** · [English](README.md)

> La especificación de **Kitsune Architecture**. Versión actual: **Kitsune 2.1**.
> Se lee en el sitio: **<https://kitsune-architecture.github.io/kitsune-architecture/>**

Kitsune es una arquitectura de organización estructural para proyectos de software. Define con
precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con
los demás, independientemente del lenguaje, el framework o la tecnología. No es un framework, ni
una librería, ni una plantilla: es una estructura obligatoria, la misma en backend y en frontend,
donde solo la capa de interfaz cambia según el tipo de proyecto. Su idea central es que **todo es
un contenedor**, de seis tipos en una jerarquía estricta.

## Dónde leerla

- **[El sitio](https://kitsune-architecture.github.io/kitsune-architecture/es/)**: la
  especificación, Kitsune para Flutter, las guías y las versiones anteriores, con buscador. Tiene
  también la especificación en un solo HTML para leerla sin conexión, y `llms.txt` para agentes.
- **En este repositorio**, la fuente en Markdown:
  [la especificación](docs/es/spec/index.md), [la 2.0, archivada](docs/es/archive/2.0/index.md) y
  [la 1.0, archivada y solo en español](docs/es/archive/1.0/index.md).

Qué versiones hay y cuál es la actual lo dice [`versions.yaml`](versions.yaml); qué cambió en cada
una, el [CHANGELOG](CHANGELOG.md).

## Para llevarla a un proyecto

- [Adoptar Kitsune](docs/es/guides/adopting-kitsune.md): cómo se lleva a un proyecto, nuevo o con
  código previo, y cómo se mantiene ahí.
- [Kitsune para Flutter 1.0](docs/es/implementations/flutter/kitsune-flutter.md), sobre la Base 2.1, y
  [su tutorial, el tutorial de Kitsune para Flutter 1.0](docs/es/tutorials/flutter/index.md), que
  construye la app de ejemplo [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow).
- [Kitsune con agentes 1.0](docs/es/agents/index.md): qué leer y qué pedirle a un agente, con una
  plantilla de `AGENTS.md`.
  - [El agente de Kitsune para Flutter 1.0](docs/es/agents/flutter/index.md): un agente de
    código preparado para un proyecto Flutter, con su método y un setup que prepara la carpeta de
    trabajo. Va en pareja con Kitsune para Flutter: el agente 1.0, Kitsune para Flutter 1.0.
- Migración: [de la 1.0 a la 2.1](docs/es/migration/v1.0-to-v2.1.md) y
  [de la 2.0 a la 2.1](docs/es/migration/v2.0-to-v2.1.md).

## Este repositorio

| Ruta | Qué es |
|---|---|
| `docs/es/`, `docs/en/` | **La fuente.** El español es el original y el inglés su traducción |
| `versions.yaml` | Las versiones, cuál es la actual y el ejemplo del que las guías toman el código |
| `site/` | El sitio (Jaspr), hecho a partir de `docs/` |
| `tool/docs_check/` | Las comprobaciones de la documentación; el CI las pasa en cada pull request |
| `skills/` | *Skills* para agentes, una por tecnología, que apuntan a la documentación |
| `assets/` | El logo |

## Contribuir

Un cambio en la especificación empieza por un issue con la plantilla **Spec change**, que lista qué
hay que actualizar en cada repositorio. Cómo se cambian los documentos (el español primero, las
versiones congeladas, las comprobaciones) está en [CONTRIBUTING.md](CONTRIBUTING.md).

## Licencia

[AGPL-3.0](LICENSE).
