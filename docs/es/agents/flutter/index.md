---
title: "El agente de Kitsune para Flutter 1.0"
version: "1.0"
spec: "2.1"
---
# El agente de Kitsune para Flutter 1.0

**Un agente de código preparado para trabajar en un proyecto Kitsune para Flutter.** Se compone de tres partes: el [método](method.md) con el que trabaja, un setup que monta la carpeta de trabajo preguntando, y las herramientas y plantillas que hacen cumplir el método. Sirve para Claude Code, para OpenCode y para cualquier agente que lea un `AGENTS.md`.

**No es normativo**: lo que un proyecto tiene que cumplir lo dicen la [Base](../../spec/index.md) y [Kitsune para Flutter](../../implementations/flutter/kitsune-flutter.md). El agente es una forma de trabajar con ellos, y lo que dice [Kitsune con agentes](../index.md) vale también aquí.

**No sustituye al `AGENTS.md` del proyecto**, el de la [plantilla](../agents-template.md). Los índices que crea el setup están en tu carpeta de trabajo y son tuyos; el `AGENTS.md` va en el repositorio, con el código, y lo lee cualquiera que lo abra, tenga o no este agente. **Si el proyecto todavía no lo tiene, el setup lo crea** desde la plantilla (lo cuenta [Lo que monta](#lo-que-monta)).

## Su versión va en pareja con la de Kitsune para Flutter

**Este es el agente 1.0, la pareja de Kitsune para Flutter 1.0**, que implementa la Base 2.1. Cuando Kitsune para Flutter cambie de versión, el agente cambia con ella, al mismo número: el agente 1.x trabaja con Kitsune para Flutter 1.x. La comprobación del repositorio de Kitsune lo vigila, y falla si el archivo `agents/flutter/VERSION` no dice la versión de Kitsune para Flutter que dice `versions.yaml`.

Un proyecto declara las dos primeras en `notebook/project.md`; la del agente instalado está en `kitsune/VERSION`.

## Con el agente o a mano

**Las dos formas valen.** El [tutorial de Kitsune para Flutter](../../tutorials/flutter/index.md) se puede seguir a mano, escribiendo cada archivo, o con el agente: se instala primero y después se le pide cada etapa. Con el agente, el plan, las pruebas, los commits y el guion de cada rama siguen el [método](method.md), y la persona decide, pasa el guion y fusiona.

**Lo que el agente añade** a trabajar a mano con un agente cualquiera:

- **Memoria compartida en el disco**, no en la del agente: lo que se hizo y lo que sigue queda en el cuaderno, y cualquier sesión, cuenta o agente lo retoma.
- **Un ciclo de rama fijo**: nada de código sin un plan aprobado, ninguna rama cerrada sin un guion pasado, y el merge y el push siempre de la persona.
- **Comprobaciones que no dependen de acordarse**: en Claude Code, unos ganchos comparan el estado de git al abrir cada sesión y no dejan cerrarla sin dejar escrito qué se hizo.

## La carpeta de trabajo

**El agente no trabaja dentro del repositorio del código, sino en una carpeta que lo contiene**, junto con lo demás que necesita. La carpeta no es un repositorio:

```
<carpeta de trabajo>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← los índices de los agentes, generados
├── kitsune/            ← el agente: el método, sus herramientas y sus plantillas
├── notebook/           ← el cuaderno de la persona: git, sin remoto
├── <la app>/           ← el repositorio del proyecto
└── <la documentación>/ ← si va en un repositorio aparte
```

- **Los repositorios del proyecto** son los que se acuerdan al prepararla: la app, y la documentación si va aparte. Si la documentación va dentro de la app, se dice en qué carpeta. Puede haber más, como un sitio web o un paquete propio.
- **`notebook/`** es el cuaderno de quien trabaja. **Es un repositorio git local, sin remoto**: tiene historial, pero no se sube a ninguna parte y no ensucia los commits del proyecto.
- **`kitsune/`** es el agente instalado: el método en el idioma del perfil, sus herramientas en Dart y sus plantillas. No se edita a mano: lo pone y lo actualiza el setup.
- **Los índices** (`CLAUDE.md`, `AGENTS.md`, `opencode.json`, `.claude/settings.json`) son lo que cada agente lee al abrir una sesión en la carpeta. Salen de las plantillas de `kitsune/templates/` y tampoco se editan a mano.

**Por qué una carpeta y no el repositorio.** El cuaderno de una persona, sus planes a medio decidir y sus guiones no son parte del proyecto: dentro del repositorio acabarían en sus commits o en su `.gitignore`. Y un trabajo puede tocar a la vez la app y su documentación, que son dos repositorios: la carpeta los ve juntos.

## Antes de instalar

- **Git**, con tu nombre y tu correo configurados (`git config --global user.name` y `user.email`): el setup hace el primer commit del cuaderno.
- **Flutter**, que trae Dart. Si el proyecto fija su versión con `fvm`, también `fvm`.
- **Tu agente**: Claude Code, OpenCode u otro.
- **Si mantienes el proyecto y vas a revisar *pull requests* con el agente**, el CLI de GitHub (`gh`), con la sesión iniciada por ti.
- **Si colaboras**, tus copias (*forks*) de los repositorios del proyecto, ya creadas en GitHub.

## Cómo se instala

Se descarga el repositorio de Kitsune, en cualquier sitio, y se corre el setup del agente:

```
git clone https://github.com/Kitsune-Architecture/kitsune-architecture.git
```

```
dart run kitsune-architecture/agents/flutter/setup.dart
```

Se le pueden dar dos opciones:

| Opción | Para qué |
|---|---|
| `--carpeta <ruta>` (o `--folder`) | La carpeta de trabajo, sin preguntarla |
| `--proyecto <ruta>` (o `--project`) | Un `project.md` ya escrito, el del equipo: el setup no pregunta el proyecto y clona lo que dice |

## Lo que pregunta el setup

**Empieza en inglés**, y desde que eliges el idioma pregunta en él. **Pregunta solo lo que falta**, una cosa cada vez, con una sugerencia entre corchetes que se acepta con Intro. Lo que ya existe en la carpeta, como tu perfil o el proyecto, no lo vuelve a preguntar.

### La carpeta y tu perfil

| Pregunta | Sugerencia | Para qué |
|---|---|---|
| Carpeta de trabajo | La carpeta en la que estás | Donde trabajará el agente |
| Idioma | Inglés | En el que te habla el agente, el del método que instala y el de las plantillas del cuaderno. **Por defecto es el inglés**, porque Kitsune es internacional; aquí eliges otro |
| Tu nombre | El de tu configuración de git | Cómo te nombran los mensajes y la bitácora |
| Tu papel | `mantiene` | `mantiene` si fusionas en las ramas de integración; `colabora` si trabajas en tu copia y abres *pull requests* |
| Tus agentes | Los que encuentra instalados | Qué índices crea: los de Claude Code, los de OpenCode o el `AGENTS.md` genérico |
| Tus cuentas | Ninguna | Si usas varias cuentas de un agente, el prefijo con el que firma cada una en la bitácora |
| Tu terminal | PowerShell en Windows; tu *shell* en los demás | Para qué terminal te escribe el agente los comandos |
| Tu editor | VS Code, si lo encuentra | Para que el agente sepa dónde abres los archivos |
| Tu usuario de GitHub | Ninguno | Si colaboras, para sugerir la dirección de tus copias |

### El proyecto

Primero los repositorios, uno a uno, hasta que dejes la carpeta en blanco:

| Pregunta | Sugerencia | Para qué |
|---|---|---|
| Carpeta | `app`, el primero | El nombre de su carpeta dentro de la de trabajo |
| Dirección | Ninguna | De dónde se clona. **En blanco, se crea vacío**, con `git init`: así empieza un proyecto nuevo |
| Tipo | `app` el primero, `docs` los demás | `app`, `docs` u `otro`. La documentación, si es un repositorio aparte, es el de tipo `docs` |
| Rama de integración | `main` | La rama de la que salen las ramas de trabajo y a la que vuelven |

Con los repositorios ya en el disco, el resto, que se sugiere a partir de lo que hay en ellos:

| Pregunta | Sugerencia | Para qué |
|---|---|---|
| Carpeta de la documentación | `<app>/docs` | Solo si no hay un repositorio de tipo `docs`: dónde está dentro de la app |
| Documento de Kitsune | `<documentación>/kitsune.md` | El que explica cómo aplica Kitsune el proyecto: sus dominios, el reparto de su `interface/`, lo que declara y sus casos abiertos ([Adoptar Kitsune](../../guides/adopting-kitsune.md#una-sola-fuente-de-verdad)) |
| Ramas gemelas | `sí`, si la documentación va aparte | Si cada rama de la app tiene su gemela, con el mismo nombre, en la documentación |
| Comando de Flutter | `fvm flutter` si la app tiene `.fvmrc`; si no, `flutter` | Con qué corre el agente el formato, el análisis, las pruebas y la app |
| Plataforma | La de tu sistema | En cuál arranca el agente la app antes de entregarte el guion |
| Prefijos de rama | `feature/, fix/, refactor/, docs/` | Con qué empieza el nombre de cada rama |
| Idioma del código | Inglés | El del código y sus comentarios |
| Idioma del cuaderno y de los commits | El de tu perfil | El de lo que se escribe en `notebook/` y en los mensajes de commit |

**Si colaboras**, al clonar te pregunta además la dirección de tu copia de cada repositorio, y la sugiere con tu usuario de GitHub. Clona tu copia como `origin` y añade el repositorio del proyecto como `upstream`.

## Lo que monta

1. **Clona los repositorios**, cada uno en su rama de integración. Si uno ya está en la carpeta, lo deja como está; si no se puede clonar, lo dice y sigue con los demás.
2. **Crea el `AGENTS.md` del proyecto si la app no lo tiene**, solo en una app que acaba de clonar o de crear; una que ya estaba en la carpeta no la toca. Lo saca de la [plantilla](../agents-template.md) en el idioma del cuaderno y rellena lo que sabe: el proyecto, las versiones, los enlaces a la especificación y a Kitsune para Flutter, el documento del proyecto, quién mantiene la arquitectura si eres tú, y los comandos con tu comando de Flutter. Quita la sección para escribir una implementación, porque Flutter la tiene, y pone al lado un `CLAUDE.md` con `@AGENTS.md`. **No los commitea**: lo que no sabe queda como hueco entre `<` y `>`, y el «AHORA» del cuaderno dice cuántos quedan. **La primera rama los completa y los commitea**, como cualquier otro cambio.
3. **Crea `notebook/`** con sus carpetas y sus archivos, el sello leído de git real, y su primer commit.
4. **Instala el agente en `kitsune/`**: el método en el idioma de tu perfil, sus herramientas, sus plantillas, y los archivos `VERSION` y `LANGUAGE`.
5. **Crea los índices de tus agentes.**

Al terminar, abre tu agente en la carpeta de trabajo: lee solo el método, tu perfil, el proyecto y el estado, y te dice si el sello coincide con git.

## El cuaderno, archivo por archivo

| Archivo o carpeta | Qué es | Quién lo escribe |
|---|---|---|
| `CONTEXT.md` | **El «léeme primero»**: el «AHORA» (qué está pasando, la rama en curso), la bitácora con las diez últimas sesiones y lo que sigue | El agente, al avanzar y al cerrar cada sesión en la que tocó algo |
| `profile.md` | Lo tuyo: tu nombre, tu papel, tu idioma, tus agentes, tus cuentas, tu terminal | El setup, una vez; después tú, a mano |
| `project.md` | Lo acordado del proyecto: las versiones de Kitsune, los repositorios y sus ramas, la documentación, los comandos | El setup, una vez; después quien lo cambie, a mano |
| `seal.json` | **El sello**: cada repositorio con su rama, su último commit y si está limpio | El agente, **solo** después de que confirmes el merge y el push |
| `plans/` | Un plan por rama, antes de tocar código | El agente, desde `kitsune/templates/plan.md` |
| `scripts/` | El guion de cada rama: los pasos que haces tú para comprobarla | El agente, desde `kitsune/templates/script.md` |
| `records/` | El registro de cada rama al cerrarla, y la historia de `CONTEXT.md`: la bitácora vieja, un archivo por mes, y los «AHORA» anteriores | El agente, desde `kitsune/templates/record.md`, y las herramientas |
| `reviews/` | Las revisiones de los *pull requests* de otros | El agente, si mantienes el proyecto |
| `analysis/`, `fixes/`, `references/`, `misc/` | Razonamientos largos, defectos y su arreglo, material propio, lo demás | Quien lo necesite |

Los nombres de las carpetas y de los archivos son los mismos en cualquier idioma; lo que se escribe dentro va en el idioma del cuaderno.

## Una rama, de principio a fin

1. **Pides algo**, con tus palabras: una etapa de la guía, una pantalla, un arreglo.
2. **El agente escribe el plan** en `notebook/plans/` y te lo abre. Empieza por **las decisiones**, numeradas, cada una con sus opciones, la recomendada y su porqué. No toca código.
3. **Dices «aprobado»**, o eliges otras opciones. Si colaboras, el «aprobado» que vale es el de quien mantiene el proyecto.
4. **El agente crea la rama y trabaja por fases**: primero las decisiones escritas en la documentación, después la base con sus pruebas, después la interfaz. Cada fase termina con el formato, el análisis y las pruebas en verde (las de arquitectura entre ellas) y su commit.
5. **Arranca la app** en tu plataforma, mira su consola y arregla lo que encuentre.
6. **Escribe el guion** en `notebook/scripts/` y te lo abre: pasos concretos, cada uno con lo que tienes que ver. **Lo pasas tú.** Si algo falla, se sigue en la misma rama.
7. **Dices «cierra la rama».** El agente escribe el registro, revisa el README y el CHANGELOG de cada repositorio que tocó y te entrega **los comandos de merge y de push**, para tu terminal. Si colaboras, los de subir tu rama y abrir los *pull requests*.
8. **Los corres tú y se lo confirmas.** Solo entonces pone el sello.

Entre medias, el agente no se detiene a pedir turno: intervienes para **decidir**, **pasar el guion** y **cerrar la rama**. El detalle de cada paso está en el [método](method.md), §3 bis y §4.

## Si mantienes el proyecto o colaboras

| | Mantienes | Colaboras |
|---|---|---|
| Quién aprueba el plan | Tú | Quien mantiene el proyecto, por ejemplo en una *issue* |
| De dónde se clona | Del repositorio del proyecto | De tu copia, con el del proyecto como `upstream` |
| Al cerrar la rama | Los comandos de merge y de push | Los de subir tu rama y abrir un *pull request* por repositorio |
| El sello | Al confirmar el push | Al traer la rama de integración, cuando quien mantiene el proyecto fusiona |
| Revisar *pull requests* | El agente los revisa y deja la revisión en `notebook/reviews/`; aprobar y fusionar son tuyos | — |

## Lo que hace cada agente

| Agente | Qué lee al abrir una sesión | Ganchos | Git |
|---|---|---|---|
| **Claude Code** | `CLAUDE.md`, que importa el método, tu perfil, el proyecto y `CONTEXT.md` | **Sí**, los dos de abajo | Crea la rama y commitea cada fase; **`git push`, `git merge`, `gh pr merge` y `gh pr review` están bloqueados** en `.claude/settings.json` |
| **OpenCode** | `opencode.json`, que le inyecta los mismos archivos y el sello | No: el sello se comprueba a mano | Corre las pruebas; **todo git es tuyo** |
| **Otro** | `AGENTS.md`, que le dice qué leer | No | Como OpenCode |

**El gancho de arranque** (`kitsune/tools/start_hook.dart`) corre al abrir cada sesión de Claude Code y le pone delante al agente:

- si el sello coincide con git real: la rama y el commit de cada repositorio, y si hay cambios sin commitear;
- si `origin` va por delante, por ejemplo con un *pull request* fusionado que no se ha traído (lo comprueba con `git fetch`, con un límite de unos segundos; sin red, lo dice y sigue);
- si el cuaderno tiene cambios sin commitear de otra sesión;
- si falta tu perfil o el proyecto;
- y qué índices puso al día, si sus plantillas cambiaron.

**El gancho de cierre** (`kitsune/tools/stop_hook.dart`) corre cada vez que el agente termina de responder. Si en la sesión hubo commits o cambios en el cuaderno y falta la línea de bitácora de hoy, o el commit del cuaderno, no le deja terminar y le dice qué falta. Si no se tocó nada, no dice nada; si ya avisó una vez, deja pasar.

**Los commits no llevan la línea de coautoría del agente**: quién hizo qué queda en la bitácora, que distingue lo que hizo el agente de lo que hiciste tú.

## Las herramientas a mano

Dos herramientas mantienen `CONTEXT.md` corto, porque se lee al empezar cada sesión. Las corre el agente; se pueden correr también a mano, desde la carpeta de trabajo:

```
dart run kitsune/tools/keep_ten.dart
```

```
dart run kitsune/tools/move_now.dart
```

- **`keep_ten.dart`** deja en la bitácora las diez entradas más recientes y mueve las demás a `records/log-AAAA-MM.md`, la de su mes.
- **`move_now.dart`** saca los «AHORA» anteriores, rebautizados «Antes (fecha)», a `records/previous-nows.md`.

Las dos mueven el texto sin cambiar una letra, y recalculan sus enlaces para que sigan llevando al mismo archivo.

## En un equipo

**Lo acordado del proyecto es igual para todos**; el perfil y el cuaderno son de cada uno. Quien mantiene el proyecto puede guardar su `project.md` en la documentación, y cada persona lo usa al preparar su carpeta, sin volver a responder las preguntas del proyecto:

```
dart run kitsune-architecture/agents/flutter/setup.dart --proyecto <ruta a project.md>
```

## Actualizar el agente

**Se trae la versión nueva del repositorio de Kitsune y se corre su setup** sobre la misma carpeta:

```
git -C kitsune-architecture pull
```

```
dart run kitsune-architecture/agents/flutter/setup.dart --carpeta <carpeta de trabajo>
```

| Se reemplaza | No se toca nunca |
|---|---|
| `kitsune/`: el método, las herramientas y las plantillas | Tu perfil y `project.md` |
| Los índices de los agentes, si su plantilla cambió | `CONTEXT.md`, el sello y lo que haya en las carpetas del cuaderno |
| | Los repositorios del proyecto |

**El setup commitea en el cuaderno solo lo que crea él**: lo que tuvieras sin commitear ahí sigue como estaba. Y **si el proyecto pasa a otra versión de Kitsune para Flutter, se pasa a la versión del agente con el mismo número**, y se cambia en `project.md`.

## Si algo no cuadra

| Lo que ves | Qué es | Qué hacer |
|---|---|---|
| El gancho de arranque dice que el sello no coincide | Git se movió y el sello no: un merge sin confirmar, otra sesión, o una rama en curso | Si es la rama en curso que dice el «AHORA», no es nada. Si no, el agente reconcilia el sello y te avisa antes de empezar |
| «`origin` va por delante» | Hay fusiones en el remoto que no has traído | `git pull` en ese repositorio, y el sello después |
| «No se pudo comprobar `origin`» | Sin red, sin remoto, o un repositorio creado aquí | Nada: el sello se comprobó contra lo local |
| El setup no pudo hacer el commit del cuaderno | Git no sabe tu nombre o tu correo | `git config --global user.name` y `user.email`, y el commit que te muestra |
| El setup no pudo clonar un repositorio | La dirección o la rama no existen, o no tienes acceso | Clónalo a mano en su carpeta y vuelve a correr el setup |
| `flutter run` se cae con «Lost connection to device» | Espera teclas por la entrada estándar, y el agente no tiene consola interactiva | El método lo resuelve: compila y lanza el ejecutable de `build/` ([método](method.md), §4 quater) |

## Qué hay en el agente

En el repositorio de Kitsune, el agente está en `agents/flutter/`, y el setup copia lo que hace falta en `kitsune/`:

| Qué | Para qué |
|---|---|
| `setup.dart` | Monta y actualiza la carpeta de trabajo |
| `VERSION` | La versión del agente, la misma que la de Kitsune para Flutter |
| `tools/` | Los dos ganchos de Claude Code, `keep_ten.dart`, `move_now.dart` y lo que comparten |
| `templates/common/` | Lo que no depende del idioma: `.claude/settings.json`, `opencode.json` y los de git del cuaderno |
| `templates/es/`, `templates/en/` | Los índices, lo que el setup pone en el cuaderno, y las plantillas del plan, del guion y del registro |

El método está en este sitio, en [su página](method.md), en español y en inglés; el setup copia el del idioma de tu perfil.
