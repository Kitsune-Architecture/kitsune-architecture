# Contribuir · Contributing

**Español** · [English](#english)

Gracias por querer mejorar Kitsune Architecture.

## Qué se puede proponer

- **Una errata, un enlace roto o una traducción que no dice lo mismo que el original**: un pull
  request directo.
- **Un cambio en lo que dice la especificación** (una regla nueva, una que cambia, un caso que no
  cubre): primero **un issue con la plantilla *Spec change***. Lo que Kitsune dice lo decide quien
  la mantiene, y la plantilla lista qué hay que actualizar después en cada repositorio: la
  traducción, `versions.yaml`, el ejemplo y su etiqueta.
- **La implementación para una tecnología que Kitsune aún no cubre**: el documento que escribió tu
  proyecto (`kitsune-<tecnología>.md`, ver
  [Kitsune con agentes](docs/es/agents/index.md#si-su-tecnología-no-tiene-implementación)), en un
  issue, adjunto o enlazado. Cuenta en qué proyecto lo usaste, con qué versión de Kitsune y qué casos
  quedaron abiertos. Quien mantiene Kitsune lo revisa, lo prueba y, si lo incorpora, lo publica como
  Kitsune para esa tecnología, en su versión 1.0, con su traducción y su entrada en `versions.yaml`.
- **Algo de la app de ejemplo**: en su repositorio,
  [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow).

## Cómo se cambian los documentos

Las normas están en [AGENTS.md](AGENTS.md), y valen igual para personas que para agentes. Las
principales:

- **El español primero, después el inglés**, que lleva el `source_hash` del español que traduce.
- **Una versión archivada no cambia**: un error en ella se corrige en la siguiente.
- **Los identificadores de las reglas no cambian de número.**
- **Lo que se genera no se edita a mano**, y los bloques de código del tutorial de Flutter vienen del
  ejemplo.

Antes de abrir el pull request, en `tool/docs_check` (y en `site/` si cambia el sitio):

```sh
dart test
```

El CI pasa las mismas comprobaciones en cada pull request.

---

## English

Thank you for wanting to improve Kitsune Architecture.

### What can be proposed

- **A typo, a broken link, or a translation that does not say the same as the original**: a pull
  request, directly.
- **A change to what the specification says** (a new rule, a rule that changes, a case it does not
  cover): first **an issue from the *Spec change* template**. What Kitsune says is decided by its
  maintainer, and the template lists what has to be updated afterwards in each repository: the
  translation, `versions.yaml`, the example, and its tag.
- **The implementation for a technology Kitsune does not cover yet**: the document your project
  wrote (`kitsune-<technology>.md`, see
  [Kitsune with agents](docs/en/agents/index.md#if-its-technology-has-no-implementation)), in an
  issue, attached or linked. Say which project you used it in, with which version of Kitsune, and
  which cases were left open. Whoever maintains Kitsune reviews it, tests it and, if it is
  incorporated, publishes it as Kitsune for that technology, in its version 1.0, with its
  translation and its entry in `versions.yaml`.
- **Something about the example app**: in its repository,
  [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow).

### How the documents are changed

The norms are in [AGENTS.md](AGENTS.md), and they hold for people as much as for agents. The main
ones:

- **Spanish first, then English**, which carries the `source_hash` of the Spanish it translates.
- **An archived version does not change**: a mistake in it is fixed in the next one.
- **Rule ids never change their number.**
- **What is generated is not edited by hand**, and the code blocks of the Flutter tutorial come from
  the example.

Before opening the pull request, in `tool/docs_check` (and in `site/` if the site changes):

```sh
dart test
```

CI runs the same checks on every pull request.
