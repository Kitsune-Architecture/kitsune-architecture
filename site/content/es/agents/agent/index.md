---
title: "El agente de Kitsune 0.1"
version: "0.1"
spec: "3.0"
---
# El agente de Kitsune 0.1

> **En alfa.** Esta versión todavía se está probando: puede cambiar de una versión a otra sin guía de paso. Lo que hace falta para darla por estable está en [Para salir de la alfa](#15-para-salir-de-la-alfa).

**Un agente de código preparado para trabajar en un proyecto Kitsune, en cualquier tecnología.** Es solo texto: el [método](method.md) con el que trabaja, tres *skills*, unas plantillas y [la instalación](setup.md), que el propio agente sigue paso a paso. **No tiene ningún programa**: ni instalador ni ganchos. Lo hace todo el agente, con sus propias herramientas. Sirve para Claude Code, para OpenCode y para cualquier agente que lea un `AGENTS.md` y cargue *skills*.

**No es normativo**: lo que un proyecto tiene que cumplir lo dice la [Base](../../spec/index.md), y la forma de su `interface/`, su mapa, que puede seguir una forma recomendada como [Kitsune para pantallas](../../implementations/screens/kitsune-screens.md). El agente es una forma de trabajar con ellos, y lo que dice [Kitsune con agentes](../index.md) vale también aquí.

**No sustituye al `AGENTS.md` del proyecto**, el de la [plantilla](../agents-template.md). Los índices que crea la instalación están en tu carpeta de trabajo y son tuyos; el `AGENTS.md` va en el repositorio, con el código, y lo lee cualquiera que lo abra, tenga o no este agente. **Si el proyecto todavía no lo tiene, la instalación lo crea** desde la plantilla.

## 1. Un agente para cualquier tecnología

**Kitsune no lleva un agente por tecnología**, porque no puede seguir a todas las que existen. El método trata de cómo se trabaja (decidir antes, probar, entregar, cerrar), y eso no depende de la tecnología. Lo que sí depende de ella son **los comandos** y **cómo se arranca la app para comprobarla**, y eso lo averigua el agente en tu proyecto, al instalarlo: lo lee, busca lo que falte en la documentación oficial de su tecnología, **te lo propone y tú lo confirmas**. Queda en los ajustes del proyecto, `notebook/settings.md`.

**Antes de cada versión se prueba con Flutter, con Jaspr y con un proyecto en otra tecnología.** Lo que Kitsune sabe de Flutter y de Jaspr está en sus tutoriales, en su último capítulo; el agente no depende de ellos.

## 2. Con el agente o a mano

**Las dos formas valen.** Los tutoriales de Kitsune se pueden seguir a mano, escribiendo cada archivo, o con el agente: se instala primero y después se le pide cada etapa. Con el agente, el plan, las pruebas, los commits y el guion de cada rama siguen el [método](method.md), y la persona decide, pasa el guion y fusiona.

**Lo que el agente añade** a trabajar a mano con un agente cualquiera:

- **Memoria compartida en el disco**, no en la del agente: lo que se hizo y lo que sigue queda en el cuaderno, y cualquier sesión, cuenta o agente lo retoma.
- **Un ciclo de rama fijo**: nada de código sin un plan aprobado, ninguna rama cerrada sin un guion pasado, y el merge y el push siempre de la persona.
- **Una revisión al empezar cada sesión**: el agente compara el estado de git con el sello y busca lo que la sesión anterior dejó sin cerrar, antes de hacer nada.

## 3. La carpeta de trabajo

**El agente no trabaja dentro del repositorio del código, sino en una carpeta que lo contiene**, junto con lo demás que necesita. La carpeta no es un repositorio. **Una carpeta de trabajo, un proyecto**, que puede tener varios repositorios:

```
<carpeta de trabajo>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← los índices de los agentes, generados
├── kitsune/            ← el agente: el método, sus skills y sus plantillas
├── notebook/           ← el cuaderno de la persona: git, sin remoto
└── repositories/       ← el código
    ├── <la app>/
    └── <la documentación>/   ← si va en un repositorio aparte
```

- **`repositories/`** tiene los repositorios del proyecto: la app, la documentación si va aparte, y los que se añadan, como un backend o un paquete propio. Todos del mismo proyecto: dos proyectos distintos van en dos carpetas de trabajo.
- **`notebook/`** es el cuaderno de quien trabaja. **Es un repositorio git local, sin remoto**: tiene historial, pero no se sube a ninguna parte y no ensucia los commits del proyecto.
- **`kitsune/`** es el agente instalado: el método, sus *skills* y sus plantillas, en inglés, porque solo los lee el agente. No se edita a mano: lo pone y lo actualiza la instalación.
- **Los índices** (`CLAUDE.md`, `AGENTS.md`, `opencode.json`, `.claude/settings.json`) son lo que cada agente lee al abrir una sesión en la carpeta. Salen de las plantillas de `kitsune/templates/` y tampoco se editan a mano.

**Por qué una carpeta y no el repositorio.** El cuaderno de una persona, sus planes a medio decidir y sus guiones no son parte del proyecto: dentro del repositorio acabarían en sus commits o en su `.gitignore`. Y un trabajo puede tocar a la vez la app y su documentación, que son dos repositorios: la carpeta los ve juntos.

## 4. Antes de instalar

- **Tu agente**: Claude Code, OpenCode u otro que lea un `AGENTS.md` y cargue *skills*.
- **Git**, con tu nombre y tu correo configurados (`git config --global user.name` y `user.email`): la instalación hace el primer commit del cuaderno.
- **Lo que necesite tu proyecto** para compilarse y probarse, como cuando trabajas sin agente.
- **Si mantienes el proyecto y vas a revisar *pull requests* con el agente**, el CLI de GitHub (`gh`), con la sesión iniciada por ti.
- **Si colaboras**, tus copias (*forks*) de los repositorios del proyecto, ya creadas en GitHub.

**No hace falta ningún lenguaje más**: el agente lo hace todo con git y sus propias herramientas.

## 5. Cómo se instala

Abre tu agente en una carpeta vacía, la que será tu carpeta de trabajo, y pídele:

```text
Instala Kitsune con agentes desde https://github.com/Kitsune-Architecture/kitsune-agents
```

**El agente clona ese repositorio y sigue [la instalación](setup.md)**, que está en él, en dos partes:

1. **Preparar la carpeta.** Crea la estructura, el cuaderno y los índices, copia el método y las *skills*, y te pregunta solo lo tuyo: tu idioma, tu nombre, tu papel, tus agentes, tus cuentas y tu terminal.
2. **Entre las dos, te pide el proyecto**: que lo pongas tú en `repositories/`, que le des una dirección para clonarlo o que le pidas crearlo. Puedes cerrar la sesión aquí: la siguiente lo retoma.
3. **Configurar el proyecto.** Lo lee, busca lo que no diga en la documentación de su tecnología y **te propone sus ajustes**: los repositorios y sus ramas, la documentación, los comandos y cómo se arranca para comprobarlo. Escribe solo lo que confirmes.

**Quien tenga un instalador de *skills*** (`npx skills`, `dart run skills@`) puede usarlo para las *skills*, porque van en el formato abierto *Agent Skills*. La carpeta de trabajo la prepara igual la *skill* `kitsune-setup`.

## 6. Las *skills*

| *Skill* | Para qué |
|---|---|
| `kitsune` | La Base: dónde leer sus reglas, el mapa del proyecto y lo que se pide al escribir código |
| `kitsune-screens` | La forma recomendada para las interfaces con pantallas: dónde leerla y lo que se pide al escribir una pantalla |
| `kitsune-setup` | La instalación: preparar la carpeta, configurar el proyecto, actualizar y añadir un repositorio |

**Solo dicen dónde leer** y qué pedir: no copian la especificación. La instalación las copia en `kitsune/skills/` y donde las busca cada agente (`.claude/skills/`, `.opencode/skills/`, `.agents/skills/`).

## 7. El cuaderno, archivo por archivo

| Archivo o carpeta | Qué es | Quién lo escribe |
|---|---|---|
| `CONTEXT.md` | **El «léeme primero»**: el «AHORA» (qué está pasando, la rama en curso), la bitácora con las diez últimas sesiones y lo que sigue | El agente, al avanzar y al cerrar cada sesión en la que tocó algo |
| `profile.md` | Lo tuyo: tu nombre, tu papel, tu idioma, tus agentes, tus cuentas, tu terminal | La instalación, una vez; después tú, a mano |
| `settings.md` | **Los ajustes del proyecto**: las versiones de Kitsune, los repositorios y sus ramas, la documentación, los comandos y cómo se arranca para comprobarlo, con lo que se haya descubierto al hacerlo | La instalación, con tu confirmación; después el agente, cuando descubre algo al arrancar, y quien lo cambie, a mano |
| `seal.json` | **El sello**: cada repositorio con su rama, su último commit y si está limpio | El agente, **solo** después de que confirmes el merge y el push |
| `plans/` | Un plan por rama, antes de tocar código | El agente, desde `kitsune/templates/plan.md` |
| `scripts/` | El guion de cada rama: los pasos que haces tú para comprobarla | El agente, desde `kitsune/templates/script.md` |
| `records/` | El registro de cada rama al cerrarla, y la historia de `CONTEXT.md`: la bitácora vieja, un archivo por mes, y los «AHORA» anteriores | El agente, desde `kitsune/templates/record.md` |
| `reviews/` | Las revisiones de los *pull requests* de otros | El agente, si mantienes el proyecto |
| `analysis/`, `fixes/`, `references/`, `misc/` | Razonamientos largos, defectos y su arreglo, material propio, lo demás | Quien lo necesite |

Los nombres de las carpetas y de los archivos son los mismos en cualquier idioma; lo que se escribe dentro va en tu idioma, el del perfil.

## 8. Una rama, de principio a fin

1. **Pides algo**, con tus palabras: una etapa de un tutorial, una pantalla, un arreglo.
2. **El agente escribe el plan** en `notebook/plans/` y te lo abre. Empieza por **las decisiones**, numeradas, cada una con sus opciones, la recomendada y su porqué. No toca código.
3. **Dices «aprobado»**, o eliges otras opciones. Si colaboras, el «aprobado» que vale es el de quien mantiene el proyecto.
4. **El agente crea la rama y trabaja por fases**: primero las decisiones escritas en la documentación, después la base con sus pruebas, después la interfaz. Cada fase termina con el formato, el análisis y las pruebas en verde (las de arquitectura entre ellas) y su commit.
5. **Arranca la app para comprobarla**, como dicen los ajustes, lee su salida y arregla lo que encuentre.
6. **Escribe el guion** en `notebook/scripts/` y te lo abre: pasos concretos, cada uno con lo que tienes que ver. **Lo pasas tú.** Si algo falla, se sigue en la misma rama.
7. **Dices «cierra la rama».** El agente escribe el registro, revisa el README y el CHANGELOG de cada repositorio que tocó y te entrega **los comandos de merge y de push**, para tu terminal. Si colaboras, los de subir tu rama y abrir los *pull requests*.
8. **Los corres tú y se lo confirmas.** Solo entonces pone el sello.

Entre medias, el agente no se detiene a pedir turno: intervienes para **decidir**, **pasar el guion** y **cerrar la rama**. El detalle de cada paso está en el [método](method.md), §3.2 y §4.

## 9. Si mantienes el proyecto o colaboras

| | Mantienes | Colaboras |
|---|---|---|
| Quién aprueba el plan | Tú | Quien mantiene el proyecto, por ejemplo en una *issue* |
| De dónde se clona | Del repositorio del proyecto | De tu copia, con el del proyecto como `upstream` |
| Al cerrar la rama | Los comandos de merge y de push | Los de subir tu rama y abrir un *pull request* por repositorio |
| El sello | Al confirmar el push | Al traer la rama de integración, cuando quien mantiene el proyecto fusiona |
| Revisar *pull requests* | El agente los revisa y deja la revisión en `notebook/reviews/`; aprobar y fusionar son tuyos | No te toca |

## 10. Lo que hace cada agente

| Agente | Qué lee al abrir una sesión | Git |
|---|---|---|
| **Claude Code** | `CLAUDE.md`, que importa el método, tu perfil, los ajustes y `CONTEXT.md` | Crea la rama y commitea cada fase; **`git push`, `git merge`, `gh pr merge`, `gh pr review` y firmar un commit están bloqueados** en `.claude/settings.json` |
| **OpenCode** | `opencode.json`, que le inyecta los mismos archivos y el sello | Corre las pruebas; **todo git es tuyo** |
| **Otro** | `AGENTS.md`, que le dice qué leer | Como OpenCode |

**En todos, lo primero de cada sesión es la revisión** ([método](method.md), §0): el sello contra git, si `origin` va por delante, si la sesión anterior dejó algo sin cerrar, los índices y si la instalación terminó. **No hay ganchos**: nada obliga al agente desde fuera. Lo que una sesión olvide, como la línea de bitácora, lo descubre la siguiente y te lo dice antes de empezar.

**Los commits no llevan la línea de coautoría del agente**: quién hizo qué queda en la bitácora, que distingue lo que hizo el agente de lo que hiciste tú.

## 11. En un equipo

**Los ajustes del proyecto son iguales para todos**; el perfil y el cuaderno son de cada uno. Quien mantiene el proyecto puede guardar su `settings.md` en la documentación, y cada persona se lo da al agente al instalar: el agente solo comprueba que cuadra con el proyecto, sin volver a proponerlo todo.

## 12. Actualizar el agente

Pídele a tu agente:

```text
Actualiza Kitsune con agentes
```

Trae la versión nueva del repositorio y repite la primera parte de la instalación ([la instalación](setup.md#3-actualizar)):

| Se reemplaza | No se toca nunca |
|---|---|
| `kitsune/`: el método, las *skills* y las plantillas | Tu perfil y los ajustes |
| Las *skills* en la carpeta de cada agente | `CONTEXT.md`, el sello y lo que haya en las carpetas del cuaderno |
| Los índices, si su plantilla cambió | Los repositorios del proyecto |

## 13. Si algo no cuadra

| Lo que ves | Qué es | Qué hacer |
|---|---|---|
| El agente dice que el sello no coincide | Git se movió y el sello no: un merge sin confirmar, otra sesión, o una rama en curso | Si es la rama en curso que dice el «AHORA», no es nada. Si no, el agente reconcilia el sello y te avisa antes de empezar |
| El agente dice que la sesión anterior no cerró | Hay commits o cambios en el cuaderno que la bitácora no cuenta | Se completa con él: la línea de bitácora y el commit del cuaderno |
| «`origin` va por delante» | Hay fusiones en el remoto que no has traído | `git pull` en ese repositorio, y el sello después |
| La instalación no pudo hacer el commit del cuaderno | Git no sabe tu nombre o tu correo | `git config --global user.name` y `user.email`, y se sigue |
| Un comando de los ajustes falla | El agente lo propuso y se confirmó, pero no es el del proyecto | Se corrige en `settings.md`, a mano o pidiéndoselo al agente |
| La app no arranca desde el agente, y a mano sí | La tecnología necesita algo que el agente no tiene, como una consola interactiva | El agente busca otra forma de arrancarla y la apunta en los ajustes ([método](method.md), §4.3) |

## 14. Qué hay en el agente

El agente está en [su propio repositorio](https://github.com/Kitsune-Architecture/kitsune-agents), solo en texto. Cada versión lleva su etiqueta; la de esta es `v0.1.0`.

| Qué | Para qué |
|---|---|
| `VERSION` | La versión del agente, la misma que la de Kitsune con agentes en `versions.yaml` |
| `method/` | El método, solo en inglés: el de la versión inglesa de [esta página](method.md) |
| `setup/` | La instalación, solo en inglés: la de la versión inglesa de [esta página](setup.md) |
| `skills/` | Las tres *skills*, cada una en su carpeta con su `SKILL.md` |
| `templates/` | `.claude/settings.json` (`claude-settings.json`), `opencode.json`, los de git del cuaderno, el sello (`seal.json`), los índices (`CLAUDE.md`, `AGENTS.md`), lo que la instalación pone en el cuaderno (el perfil, los ajustes, `CONTEXT.md`, su `README.md`) y las plantillas del plan, del guion y del registro; todas en inglés |

La comprobación del repositorio de Kitsune vigila que el método, la instalación y las *skills* de `kitsune-agents` sean iguales a los de este sitio.

## 15. Para salir de la alfa

**El agente pasa a la 1.0 cuando se haya usado de verdad**, no cuando parezca terminado:

- en **proyectos reales**, no solo en carpetas de prueba;
- con **Claude Code y con OpenCode**;
- en **más de una tecnología**, una de ellas que Kitsune no tenga en sus tutoriales;
- y **un tiempo sin cambiar el método**, que fija quien mantiene Kitsune.

Hasta entonces, cada versión 0.x puede cambiar el método, la instalación o el cuaderno, y el CHANGELOG dice qué cambió. **Salir de la alfa lo aprueba quien mantiene Kitsune.**
