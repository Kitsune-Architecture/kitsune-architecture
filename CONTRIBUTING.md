# Contribuir · Contributing

**Español** · [English](#english)

Gracias por querer mejorar Kitsune Architecture.

## Qué se puede proponer

- **Una errata, un enlace roto o una traducción que no dice lo mismo que el original**: un pull
  request directo.
- **Un caso que la especificación no cubre** (un caso abierto): **un issue con la plantilla *Open
  case***, con el caso y cómo lo resolvió tu proyecto, lo mismo que declara en `openCases` de su
  `kitsune.json`. Si quieres proponer el texto, añade un pull request enlazado a ese issue. Quien
  mantiene Kitsune contesta en él: la regla que ya lo cubre, o la versión que lo cubrirá.
- **Un cambio en lo que dice la especificación** (una regla nueva o una que cambia): primero **un issue con la plantilla *Spec change***. Lo que Kitsune dice lo decide quien
  la mantiene, y la plantilla lista qué hay que actualizar después en cada repositorio: la
  traducción, `site/versions.yaml`, el ejemplo y su etiqueta.
- **La forma recomendada para un tipo de interfaz que Kitsune aún no cubre**: el mapa de tu proyecto
  (su `kitsune.json`) y, si lo escribió, su documento (`kitsune-<tipo de interfaz>.md`, ver
  [Kitsune con agentes](site/content/es/agents/index.md#6-si-su-interfaz-no-sigue-una-forma-recomendada)), en un
  issue, adjuntos o enlazados. Cuenta en qué proyecto la usaste, con qué versión de Kitsune y qué casos
  quedaron abiertos. Quien mantiene Kitsune la revisa, la prueba y, si la incorpora, la publica como la
  forma recomendada de ese tipo de interfaz, en su versión 1.0, con su traducción y su entrada en
  `site/versions.yaml`.
- **Algo de un ejemplo**: en su repositorio,
  [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow) (Flutter) o
  [`kitsune_task_board`](https://github.com/Kitsune-Architecture/kitsune_task_board) (Jaspr).

## Cómo se cambian los documentos

Las normas están en [AGENTS.md](AGENTS.md), y valen igual para personas que para agentes. Las
principales:

- **El español primero, después el inglés**, que lleva el `source_hash` del español que traduce.
- **Una versión archivada no cambia**: un error en ella se corrige en la siguiente.
- **Los identificadores de las reglas no cambian de número.**
- **Lo que se genera no se edita a mano**, y los bloques de código de los tutoriales vienen de su
  ejemplo.

Antes de abrir el pull request, en `tool/docs_check` (y en `site/` si cambia el sitio):

```sh
dart test
```

El CI pasa las mismas comprobaciones en cada pull request.

## Firmar los commits

**Cada commit lleva la firma de la persona que lo envía** (`git commit -s`): con ella certifica que tiene
derecho a aportar ese trabajo y que lo entrega con la licencia del repositorio. **Un agente nunca firma**:
si ayudó, se dice en el commit, y la persona lo revisa, lo firma y responde por ello. Cómo se hace, en la
[guía de la organización](https://github.com/Kitsune-Architecture/.github/blob/main/CONTRIBUTING.md#firmar-los-commits).

---

## English

Thank you for wanting to improve Kitsune Architecture.

### What can be proposed

- **A typo, a broken link, or a translation that does not say the same as the original**: a pull
  request, directly.
- **A case the specification does not cover** (an open case): **an issue from the *Open case*
  template**, with the case and how your project solved it, the same it declares in `openCases` of
  its `kitsune.json`. If you want to propose the text, add a pull request linked to that issue.
  Whoever maintains Kitsune answers there: the rule that already covers it, or the version that will.
- **A change to what the specification says** (a new rule or a rule that changes): first **an issue from the *Spec change* template**. What Kitsune says is decided by its
  maintainer, and the template lists what has to be updated afterwards in each repository: the
  translation, `site/versions.yaml`, the example, and its tag.
- **The recommended form for a kind of interface Kitsune does not cover yet**: your project's map
  (its `kitsune.json`) and, if it wrote one, its document (`kitsune-<kind of interface>.md`, see
  [Kitsune with agents](site/content/en/agents/index.md#6-if-its-interface-does-not-follow-a-recommended-form)), in an
  issue, attached or linked. Say which project you used it in, with which version of Kitsune, and
  which cases were left open. Whoever maintains Kitsune reviews it, tests it and, if it is
  incorporated, publishes it as the recommended form for that kind of interface, in its version 1.0,
  with its translation and its entry in `site/versions.yaml`.
- **Something about an example**: in its repository,
  [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow) (Flutter) or
  [`kitsune_task_board`](https://github.com/Kitsune-Architecture/kitsune_task_board) (Jaspr).

### How the documents are changed

The norms are in [AGENTS.md](AGENTS.md), and they hold for people as much as for agents. The main
ones:

- **Spanish first, then English**, which carries the `source_hash` of the Spanish it translates.
- **An archived version does not change**: a mistake in it is fixed in the next one.
- **Rule ids never change their number.**
- **What is generated is not edited by hand**, and the code blocks of the tutorials come from their
  example.

Before opening the pull request, in `tool/docs_check` (and in `site/` if the site changes):

```sh
dart test
```

CI runs the same checks on every pull request.

### Sign off the commits

**Every commit is signed off by the person who sends it** (`git commit -s`): with it, they certify that
they have the right to contribute that work and that they give it under the license of the repository.
**An agent never signs off**: if it helped, the commit says so, and the person reviews it, signs it off
and answers for it. How it is done, in the [guide of the organization](https://github.com/Kitsune-Architecture/.github/blob/main/CONTRIBUTING.md#sign-off-the-commits).
