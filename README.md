<p align="center">
  <img src="site/web/logo.png" alt="Kitsune Architecture" width="320">
</p>

# Kitsune Architecture

[Español](README.es.md) · **English**

> The specification of **Kitsune Architecture**. Current version: **Kitsune 3.0**.
> Read it on the site: **<https://kitsune-architecture.github.io/kitsune-architecture/>**

Kitsune is a structural organization architecture for software projects. It defines precisely
where each element of the system lives, what responsibility it has, and how it relates to the
others, independently of the language, the framework, or the technology. It is not a framework, a
library, or a template: it is a mandatory structure, the same in backend and frontend, where only
the interface layer changes with the type of project. Its central idea is that **everything is a
container**: there are two types, the named container and `container/`, and a fixed form that every
project shares.

## The problem it solves

Every project starts organized. As it grows, with more domains, more developers, and artificial
intelligence agents that also write code, that order erodes: business logic gets mixed with presentation,
parts that should be independent depend on each other, and each file ends up where it is convenient.
Kitsune fixes, from the first commit, where each thing goes and what it is called, with
[rules that can be checked](site/content/en/spec/07-rules.md).

## Everything is a container

| Type | What it is |
|---|---|
| **Named container** | Every folder that organizes: a layer, a structure, a domain, or a screen. It exposes what it contains through its **barrel**, the only point it is imported by, and its name goes into the name of everything that lives inside |
| **`container/`** | The last level: it groups two or more files, is not subdivided, and has no barrel of its own |

The rules are the same for all of them, with 5 domains or with 500
([the containers](site/content/en/spec/03-containers.md)).

## The structure of a project

```text
lib/                 The code folder: lib/, src/…
├── main.lang        The startup file
├── configs/         The global configuration
├── core/            The business logic, identical in backend and frontend
│   ├── rules/       What is protected: responses · data · policies · services · consumers
│   ├── uses/        The implementations: services · origins · adapters
│   └── infra/       The access to outside resources: database, files, network…
└── interface/       The entry and the exit: screens, commands, an API…
```

The three layers and the form of `core/` are fixed. Each project decides the form of `interface/`, and
writes it in its `kitsune.json` ([the structure](site/content/en/spec/04-structure.md)).

## The data flow

<p align="center">
  <img src="site/content/en/spec/diagrams/data-flow.svg" alt="The data flow of Kitsune 3.0: interface/ invokes a consumer rule, which delegates to the service use, and receives a ResponseRule with the success or the failure" width="820">
</p>

`interface/` only enters `core/` through a *consumer rule*, and always receives a `ResponseRule`: a success
or a typed failure ([the flow, step by step](site/content/en/spec/05-data-flow.md)).

## Where to read it

- **[The site](https://kitsune-architecture.github.io/kitsune-architecture/en/)**: the
  specification, Kitsune for screens, the tutorials, the guides, and the earlier versions, with search. It also
  has the specification in a single HTML file to read it offline, and `llms.txt` for agents.
- **In this repository**, the Markdown source:
  [the specification](site/content/en/spec/index.md), [2.0, archived](site/content/en/archive/2.0/index.md), and
  [1.0, archived and in Spanish only](site/content/es/archive/1.0/index.md).

Which versions exist and which one is current is in [`versions.yaml`](site/versions.yaml); what changed
in each one, in the [CHANGELOG](CHANGELOG.md).

## To bring it into a project

- [Adopting Kitsune in an existing project](site/content/en/guides/adopting-kitsune.md): how it is
  brought into a project that already has code, without stopping it.
- [Kitsune for screens 1.0](site/content/en/implementations/screens/index.md), on the Base 3.0: the
  recommended form for an interface with screens, with no framework, language or package.
- Its tutorials, which apply it step by step: [`kitsune_task_flow` 1.0](site/content/en/tutorials/flutter/kitsune-task-flow/index.md),
  in Flutter, which builds the example app [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow),
  and [`kitsune_task_board` 1.0](site/content/en/tutorials/jaspr/kitsune-task-board/index.md), in
  [Jaspr](https://jaspr.site), which builds the example site [`kitsune_task_board`](https://github.com/Kitsune-Architecture/kitsune_task_board).
- [Kitsune with agents 0.1](site/content/en/agents/index.md), in alpha: what to read and what to ask of an
  agent, with an `AGENTS.md` template, and [the Kitsune agent](site/content/en/agents/agent/index.md), one for
  any technology and only text, which prepares the working folder. It is installed from
  [`kitsune-agents`](https://github.com/Kitsune-Architecture/kitsune-agents).
- [`kitsune_check_dart`](https://github.com/Kitsune-Architecture/kitsune_check_dart): the tool that checks the Base in a Dart
  project, with any technology.
- Migration: [from 2.0 to 3.0](site/content/en/migration/v2.0-to-v3.0.md) and
  [from 1.0 to 3.0](site/content/en/migration/v1.0-to-v3.0.md).

## This repository

| Path | What it is |
|---|---|
| `site/content/es/`, `site/content/en/` | **The source**, inside the site. Spanish is the original and English its translation |
| `site/` | The site (Jaspr): Kitsune Architecture read from one place, with the docs as its content |
| `site/versions.yaml` | The versions, which one is current, the examples the tutorials take their code from, and where the agent is |
| `site/skills/` | Agent skills, none by technology, that point to the documentation; the site publishes them |
| `tool/docs_check/` | The checks of the documentation; CI runs them on every pull request |

## Contributing

A change to the specification starts with an issue from the **Spec change** template, which lists
what has to be updated in each repository. How the documents are changed (Spanish first, frozen
versions, the checks) is in [CONTRIBUTING.md](CONTRIBUTING.md). Each commit is
[signed off by a person](https://github.com/Kitsune-Architecture/.github/blob/main/CONTRIBUTING.md#sign-off-the-commits) (DCO), also when an agent helped.

## License

[AGPL-3.0](LICENSE).
