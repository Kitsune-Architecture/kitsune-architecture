<p align="center">
  <img src="assets/logo kitsune-architecture.png" alt="Kitsune Architecture" width="380">
</p>

# Kitsune Architecture

**English** · [Español](README.es.md)

> Canonical repository of the **Kitsune Architecture** specification. Current version: **Spec 2.0**.

Kitsune is a structural organizational architecture for software projects. It defines precisely
where each element of the system lives, what responsibility it has, and how it relates to the
others, independently of language, framework, or technology. It is not a framework (it does not
dictate how to execute code), not a library (it does not provide utilities), and not a template
(not a starting point to be freely modified): it is a mandatory structure, the same for backend
and frontend, where only the interface layer varies depending on the type of project.

## The problem it solves

Every project starts organized. As it grows (more domains, more developers, more requirements)
that order erodes: business logic mixed with presentation, cross-dependencies between parts that
should be independent, folders created wherever convenient instead of where they belong, different
conventions among members of the same team. Kitsune sets organizational rules from the first
commit so the system can grow without losing coherence.

## The core concept: everything is a container

Layers, sub-layers, structures, and domains in the system are, all of them, containers. What
changes between them isn't their nature but their type, their position in the hierarchy, and the
rules that govern them; once you understand what a container is, you understand the whole
architecture. Kitsune defines exactly **six types**, in strict hierarchy:

| Type | Level | Examples | Who creates it |
|---|---|---|---|
| **Layer** | 1 | `configs/`, `core/`, `interface/` | Fixed, predefined by Kitsune |
| **Sub-layer** | 2 | `rules/`, `uses/`, `infra/` (in `core/`) | Fixed in `core/`; variable in `interface/` depending on the project |
| **Structure** | 3 | `services/`, `origins/`, `adapters/`, `consumers/`, `responses/` | Predefined by Kitsune according to sub-layer |
| **Domain** | 4 | `auth/`, `tasks/`, `payments/` | Freely, by the team (the only functional level) |
| **Name** | 5 | `buttons/`, `fields/`, `overlays/` | When a Domain groups many elements by category |
| **Generic** | 6 (terminal) | `container/` | When there's more than one real file to group |

Every container (except the Generic one) exposes its contents through its own **barrel file**: it
is the only authorized access point, and no internal file is ever imported directly from outside.

## Structure of a Kitsune project

```
project/
├── configs/     Global configuration (constants, environments, root DI)
├── core/        Business logic (identical in backend and frontend)
│   ├── rules/       Contracts: services, data, consumers, responses
│   ├── uses/        Concrete implementations: services, origins, adapters
│   └── infra/       Infrastructure access (DB, storage, network)
└── interface/   Presentation layer (varies by project type)
```

## Data flow

<p align="center">
  <img src="assets/flow-kitsune-architecture.png" alt="Kitsune data flow diagram" width="700">
</p>

## Full specification

This README is a consolidated overview. The complete, authoritative specification (glossary,
exhaustive rule numbering, code examples, and appendices) lives in the base documents, which are
the source of truth:

- [English — Base Documentation v2.0](docs/base/en/kitsune_architecture_documentation_en_v2.docx)
- [Español — Documentación Base v2.0](docs/base/es/kitsune_architecture_documentation_es_v2.docx)

Upgrading a project from v1? See the migration guide:
[v1 → v2](docs/en/migration/v1-to-v2.md) ([Español](docs/es/migration/v1-to-v2.md)).

## What's in this repository

| Path | What it holds |
|---|---|
| `docs/base/` | The full base specification (English and Spanish Word documents). |
| `docs/migration/` | Version-to-version upgrade guides (v1 → v2), bilingual. |
| `assets/` | Logo and data-flow diagram. |
| [`CHANGELOG.md`](CHANGELOG.md) | Release history of the specification. |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to propose changes to the spec. |

## Compatibility matrix

This repository is the source of truth for which specification version each downstream repo
implements.

| Kitsune Spec | Generator (`kitsune-tools`) | Examples (`kitsune-examples`) |
|---|---|---|
| **2.0** (current) | ≥ 0.2.0 *(migration in progress)* | v2.x *(migration in progress)* |
| 1.0 | 0.1.x | v1.x |

## Related repositories

| Repo | Content |
|---|---|
| **kitsune-architecture** (this repo) | Full specification: base documentation, migration guides, assets, CHANGELOG. The flagship project. |
| [kitsune-tools](https://github.com/Kitsune-Architecture/kitsune-tools) | Code generator (`dart/kitsune_generator/`) and future linter. |
| [kitsune-examples](https://github.com/Kitsune-Architecture/kitsune-examples) | Complete Flutter examples (`hello_flow`, `notes`) implementing the spec. |

## Contributing

Changes that affect the spec and its downstream repos? Open an issue using the **Spec change**
template in any of the organization's repos: it comes with a checklist of what to update in each
one. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for details.
</content>
