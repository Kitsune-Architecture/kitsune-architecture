<p align="center">
  <img src="assets/logo.png" alt="Kitsune Architecture" width="320">
</p>

# Kitsune Architecture

[Español](README.es.md) · **English**

> The specification of **Kitsune Architecture**. Current version: **Kitsune 2.1**.
> Read it on the site: **<https://kitsune-architecture.github.io/kitsune-architecture/>**

Kitsune is a structural organization architecture for software projects. It defines precisely
where each element of the system lives, what responsibility it has, and how it relates to the
others, independently of the language, the framework, or the technology. It is not a framework, a
library, or a template: it is a mandatory structure, the same in backend and frontend, where only
the interface layer changes with the type of project. Its central idea is that **everything is a
container**, of six types in a strict hierarchy.

## Where to read it

- **[The site](https://kitsune-architecture.github.io/kitsune-architecture/en/)**: the
  specification, Kitsune for Flutter, the guides, and the earlier versions, with search. It also
  has the specification in a single HTML file to read it offline, and `llms.txt` for agents.
- **In this repository**, the Markdown source:
  [the specification](docs/en/spec/index.md), [2.0, archived](docs/en/archive/2.0/index.md), and
  [1.0, archived and in Spanish only](docs/es/archive/1.0/index.md).

Which versions exist and which one is current is in [`versions.yaml`](versions.yaml); what changed
in each one, in the [CHANGELOG](CHANGELOG.md).

## To bring it into a project

- [Adopting Kitsune](docs/en/guides/adopting-kitsune.md): how it is brought into a project, new or
  with existing code, and how it is kept there.
- [Kitsune for Flutter 1.0](docs/en/implementations/flutter/kitsune-flutter.md), on the Base 2.1, and
  [its tutorial, the Kitsune for Flutter tutorial 1.0](docs/en/tutorials/flutter/index.md), which
  builds the example app [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow).
- [Kitsune with agents 1.0](docs/en/agents/index.md): what to read and what to ask of an agent, with an
  `AGENTS.md` template.
  - [The Kitsune for Flutter agent 1.0](docs/en/agents/flutter/index.md): a coding agent
    ready for a Flutter project, with its method and a setup that prepares the working folder. It
    goes in pair with Kitsune for Flutter: agent 1.0, Kitsune for Flutter 1.0.
- Migration: [from 1.0 to 2.1](docs/en/migration/v1.0-to-v2.1.md) and
  [from 2.0 to 2.1](docs/en/migration/v2.0-to-v2.1.md).

## This repository

| Path | What it is |
|---|---|
| `docs/es/`, `docs/en/` | **The source.** Spanish is the original and English its translation |
| `versions.yaml` | The versions, which one is current, and the example the guides take their code from |
| `site/` | The site (Jaspr), made from `docs/` |
| `tool/docs_check/` | The checks of the documentation; CI runs them on every pull request |
| `skills/` | Agent skills, one per technology, that point to the documentation |
| `assets/` | The logo |

## Contributing

A change to the specification starts with an issue from the **Spec change** template, which lists
what has to be updated in each repository. How the documents are changed (Spanish first, frozen
versions, the checks) is in [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[AGPL-3.0](LICENSE).
