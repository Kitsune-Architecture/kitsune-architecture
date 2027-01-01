---
title: "La instalación del agente"
version: "0.1"
spec: "3.0"
---
# La instalación del agente

> **Los pasos que sigue un agente para preparar una carpeta de trabajo**, escritos para él: la *skill* `kitsune-setup` lo trae aquí cuando la persona le pide «instala Kitsune con agentes», «actualiza Kitsune con agentes» o «añade este repositorio». **No hay programa de instalación**: el agente hace cada paso con sus propias herramientas (git, leer y escribir archivos), en cualquier tecnología. Es parte del [agente de Kitsune 0.1](index.md), **en alfa**.
>
> **Se pregunta una cosa cada vez**, con una sugerencia que la persona acepta o cambia, en el idioma que elija desde la primera pregunta. **Lo que ya existe no se vuelve a preguntar ni se pisa**: la instalación se puede repetir, y se puede retomar donde quedó.

## 0. Las dos partes

| Parte | Qué hace | Depende de la tecnología |
|---|---|---|
| **1 · Preparar la carpeta** | La estructura, el perfil, el cuaderno, el método, las *skills* y los índices | No |
| *Entre las dos: el proyecto* | Pide el proyecto y espera a que esté en `repositories/` | No |
| **2 · Configurar el proyecto** | Lee el proyecto, propone sus ajustes y los escribe cuando la persona los confirma | Sí, y la resuelve el agente |

**Entre las dos se puede cerrar la sesión.** La revisión del principio de cada sesión ve que faltan los ajustes y la retoma ([método](method.md), §0).

## 1. Preparar la carpeta

**1.1 · La carpeta de trabajo.** La que está abierta en el agente, salvo que la persona diga otra. **No es un repositorio**: si la carpeta es un repositorio de git, se le dice a la persona y se le propone otra, que lo contenga.

**1.2 · Kitsune con agentes**, de un clon de su repositorio, en una carpeta temporal o donde la persona ya lo tenga:

```
git clone https://github.com/Kitsune-Architecture/kitsune-agents.git
```

Se lee su `VERSION`. **Sin red**, se usa un clon que la persona ya tenga, y si no hay ninguno, se para y se dice.

**1.3 · El perfil**, en `notebook/profile.md`, desde la plantilla `profile.md`, que está en inglés: se escribe en el idioma elegido, también sus etiquetas. Lo mismo vale para cada plantilla del cuaderno. Si ya existe, se lee y solo se pregunta lo que le falte.

| Pregunta | Sugerencia | Para qué |
|---|---|---|
| Idioma | Inglés | El que usa el agente con la persona, y el de todo lo que ella lee: la conversación y el cuaderno. No cambia el idioma del proyecto, que dice su `kitsune.json`, ni los archivos del agente, que van en inglés ([método](method.md), §1, *Los idiomas*) |
| Nombre | El de la configuración de git | Cómo la nombran los mensajes y la bitácora |
| Papel | `mantiene` | `mantiene` si fusiona en las ramas de integración; `colabora` si trabaja en su copia y abre *pull requests* |
| Agentes | El que está corriendo la instalación | Qué índices se crean y dónde van las *skills*: Claude Code, OpenCode, otro |
| Cuentas | Ninguna | Si usa varias cuentas de un agente, el prefijo con el que firma cada una en la bitácora |
| Terminal | PowerShell en Windows; su *shell* en los demás | Para qué terminal le escribe el agente los comandos |
| Editor | Ninguno | Dónde abre los archivos |
| Usuario de GitHub | Ninguno | Si colabora, para sugerir la dirección de sus copias |

**1.4 · La estructura:**

```
<carpeta de trabajo>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← los índices, según los agentes del perfil
├── kitsune/
├── notebook/
└── repositories/
```

- **`kitsune/`**: el método como `kitsune/method.md`, en inglés (`method/en.md`). Las *skills*, en `kitsune/skills/`; las plantillas, las de `templates/`, en inglés, en `kitsune/templates/`; y `kitsune/VERSION`, con la versión instalada, y `kitsune/LANGUAGE`, con el código del idioma de la persona, el de su perfil (`es`). **No es el idioma del proyecto**, que dice la clave `language` de su `kitsune.json`. Si ya existía, **se reemplaza entero**: es lo único de la instalación que se pisa.
- **Las *skills*, también donde las busca cada agente del perfil**: `.claude/skills/` para Claude Code, `.opencode/skills/` para OpenCode, `.agents/skills/` para los demás. Se copian las tres: `kitsune`, `kitsune-screens` y `kitsune-setup`.
- **Los índices**, desde sus plantillas de `kitsune/templates/`, uno por agente del perfil. En Claude Code, `CLAUDE.md` y `.claude/settings.json`, con sus permisos (`git push`, `git merge`, `gh pr merge`, `gh pr review` y firmar un commit, prohibidos). En OpenCode, `opencode.json`. Para los demás, `AGENTS.md`.
- **`repositories/`**, vacía si no existía.

**1.5 · El cuaderno**, `notebook/`, si no existe:

- sus carpetas: `plans/`, `records/`, `scripts/`, `reviews/`, `analysis/`, `fixes/`, `references/`, `misc/`, cada una con un `.gitkeep`, porque git no guarda una carpeta vacía;
- `CONTEXT.md` y `README.md`, desde sus plantillas, con el «AHORA» que dice que falta el proyecto y la parte 2, y **la primera línea de la bitácora**, la de la parte 1;
- `.gitignore` y `.gitattributes`, desde sus plantillas;
- `git init`, y su primer commit. **Si git no sabe el nombre o el correo de la persona**, se para, se le da el comando para su terminal y se sigue cuando lo haya corrido.

**1.6 · Se dice qué quedó hecho**, y se pide el proyecto.

### 1.7 Entre las dos: el proyecto

**Una carpeta de trabajo, un proyecto.** Puede tener varios repositorios (la app, su documentación si va aparte, mañana un backend), todos del mismo proyecto. Dos proyectos distintos van en dos carpetas de trabajo.

Se le pide el proyecto a la persona, de una de tres formas:

- **Lo pone ella** en `repositories/`, copiándolo o clonándolo, y avisa.
- **Da una dirección**, y el agente lo clona en `repositories/<nombre>`. **Si colabora**, se clona su copia como `origin` y se añade el repositorio del proyecto como `upstream`.
- **Pide crearlo.** Se le pregunta la tecnología y se crea con el comando de esa tecnología que ella confirme, dentro de `repositories/<nombre>`, con `git init` si no lo hace el comando. **Lo que deja el comando es el primer commit**, en la rama de integración, antes de cualquier rama: es de la tecnología, no de Kitsune, y las ramas necesitan una base.

**Si la persona tiene unos ajustes del equipo** (un `settings.md` que quien mantiene el proyecto guarda en la documentación), los da aquí: la parte 2 los toma y solo comprueba que cuadran con el proyecto.

**Si la sesión se cierra aquí**, el «AHORA» lo dice, y la siguiente lo retoma.

## 2. Configurar el proyecto

**2.1 · Se lee el proyecto**, cada repositorio de `repositories/`: sus archivos de configuración y de dependencias, su README, sus scripts, su CI y lo que fije sus versiones. De ahí salen la tecnología, los comandos y lo que el proyecto ya declara.

**2.2 · Lo que el proyecto no diga, se busca en la documentación oficial de su tecnología.** Sin red, se pregunta sin proponer.

**2.3 · Se propone cada ajuste y la persona lo confirma.** Nada se escribe sin su sí: **un comando que el agente supone y nadie confirma es un comando que falla en la primera rama.**

| Ajuste | Qué es |
|---|---|
| Los repositorios | Cada carpeta de `repositories/`, con su tipo (`app`, `docs` u `otro`), su rama de integración y de dónde se clona |
| La documentación | Un repositorio de tipo `docs`, o una carpeta dentro de la app |
| El documento de Kitsune | El que explica cómo aplica Kitsune el proyecto: sus dominios |
| Las ramas gemelas | `sí` si la documentación va aparte y cada rama tiene su gemela, con el mismo nombre |
| Las versiones de Kitsune | Las que declara su `kitsune.json`: la Base en `base`, la forma recomendada en la nota de `interface` |
| Los comandos | Instalar, formatear, comprobar el formato, analizar, probar, las pruebas de arquitectura y, si genera código, regenerarlo ([método](method.md), §4, paso 5) |
| Arrancar para comprobar | Cómo se compila, cómo se arranca en segundo plano, dónde se ve (una plataforma, un puerto) y cómo se para del todo ([método](method.md), §4.3) |
| Los prefijos de rama | Con qué empieza el nombre de cada rama |
| El idioma del proyecto | **No es un ajuste**: es la clave `language` de su `kitsune.json`, y vale para los comentarios del código, su documentación y git ([método](method.md), §1, *Los idiomas*). Se lee de ahí. Si el proyecto todavía no tiene `kitsune.json`, se le pregunta a la persona, y el «AHORA» lo apunta para escribirlo en él (2.6) |

**2.4 · Se escriben en `notebook/settings.md`**, desde su plantilla, y se commitea el cuaderno.

**2.5 · El `AGENTS.md` del proyecto, si la app no lo tiene**, desde la [plantilla](../agents-template.md) en el idioma del proyecto (el de la fila de arriba), porque vive en el repositorio, con lo que ya se sabe; lo que no, como hueco entre `<` y `>`. Al lado, un `CLAUDE.md` con `@AGENTS.md` si la persona usa Claude Code. **No se commitea**: la primera rama los completa y los commitea, como cualquier otro cambio.

**2.6 · Si el proyecto no tiene `kitsune.json`**, todavía no aplica Kitsune. No se escribe en la instalación: el «AHORA» dice que es lo primero. **Un proyecto nuevo empieza** con la [Base](../../spec/index.md) y su `kitsune.json` ([§8.5](../../spec/08-testing.md#85-el-mapa-de-interface)). **Un proyecto que ya tiene código la adopta**, con [Adoptar Kitsune](../../guides/adopting-kitsune.md). En los dos, si el proyecto es de Dart, con la herramienta de Kitsune, `kitsune_check_dart`. **Si el proyecto tiene pantallas**, lo primero de todo es preguntarle si su interfaz sigue la forma recomendada, [Kitsune para pantallas](../../implementations/screens/kitsune-screens.md), o una suya: lo hace la *skill* `kitsune-screens`.

**2.7 · Las pruebas de arquitectura.** Si el proyecto no las tiene, se dice. En Dart, se propone la herramienta de Kitsune; en otro lenguaje, escribirlas en una rama ([§8.4](../../spec/08-testing.md#84-pruebas-de-arquitectura)).

**2.8 · El sello**, en `notebook/seal.json`, desde su plantilla, leído de git real: cada repositorio con su rama, su último commit y si está limpio. **Los índices del 2.5 todavía no tienen commit**, así que su repositorio no está limpio: el sello lo dice, y su nota dice que son ellos, hasta que la primera rama los commitee.

**2.9 · Se termina**: se dice qué quedó, qué huecos quedan y qué es lo primero; se pone el «AHORA» y **la línea de la bitácora de la parte 2**, y se commitea el cuaderno.

**Cada parte deja su línea de bitácora**, como cualquier sesión que toca algo ([método](method.md), §7): una línea cuenta todos los commits de su parte. Sin ella, la revisión de la sesión siguiente ([método](method.md), §0, paso 3) toma esos commits por una sesión que no cerró.

## 3. Actualizar

«Actualiza Kitsune con agentes»: se trae la versión nueva (`git pull` en el clon, o uno nuevo) y se repite la parte 1.

| Se reemplaza | No se toca nunca |
|---|---|
| `kitsune/`: el método, las *skills* y las plantillas | El perfil y los ajustes |
| Las *skills* en la carpeta de cada agente | `CONTEXT.md`, el sello y lo que haya en las carpetas del cuaderno |
| Los índices, si su plantilla cambió | Los repositorios del proyecto |

Se commitea en el cuaderno solo lo que cambió la actualización, con su línea de bitácora. Si la versión nueva cambia algo de los ajustes, se dice y se propone, como en la parte 2.

## 4. Añadir un repositorio

«Añade este repositorio»: se pone en `repositories/` como antes de la parte 2, y se repite la parte 2 solo para él.
