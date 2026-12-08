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
- **Algo de la app de ejemplo**: en su repositorio,
  [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow).

## Cómo se cambian los documentos

Las normas están en [AGENTS.md](AGENTS.md), y valen igual para personas que para agentes. Las
principales:

- **El español primero, después el inglés**, que lleva el `source_hash` del español que traduce.
- **Una versión archivada no cambia**: un error en ella se corrige en la siguiente.
- **Los identificadores de las reglas no cambian de número.**
- **Lo que se genera no se edita a mano**, y los bloques de código de la guía de Flutter vienen del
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
- **Something about the example app**: in its repository,
  [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow).

### How the documents are changed

The norms are in [AGENTS.md](AGENTS.md), and they hold for people as much as for agents. The main
ones:

- **Spanish first, then English**, which carries the `source_hash` of the Spanish it translates.
- **An archived version does not change**: a mistake in it is fixed in the next one.
- **Rule ids never change their number.**
- **What is generated is not edited by hand**, and the code blocks of the Flutter guide come from
  the example.

Before opening the pull request, in `tool/docs_check` (and in `site/` if the site changes):

```sh
dart test
```

CI runs the same checks on every pull request.
