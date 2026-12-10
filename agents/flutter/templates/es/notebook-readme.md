# `notebook/`

El cuaderno de trabajo de quien trabaja en el proyecto: sus planes, registros, guiones y más.
**Es un repositorio git local, sin remoto**: tiene historial y un cambio se deshace con git, pero no
se sube a ninguna parte. No forma parte de ninguno de los repositorios del proyecto, así que nada de
lo que se escriba aquí ensucia sus commits. Lo preparó el setup del agente de Kitsune para Flutter.

En la **raíz** viven cinco archivos:

| Archivo | Qué es |
|---|---|
| `CONTEXT.md` | El «léeme primero»: el «AHORA», la bitácora (las diez últimas) y qué sigue |
| `profile.md` | Lo de quien trabaja: su nombre, su papel, su idioma, sus cuentas, sus agentes, su terminal |
| `project.md` | Lo acordado del proyecto: sus repositorios y sus ramas, su documentación, sus comandos |
| `seal.json` | Rama y último commit de cada repositorio, que se comparan con git real al empezar |
| `README.md` | Este |

**El método no está aquí**: está en `kitsune/method.md`, y lo pone al día el setup.

Todo lo demás va en una carpeta:

| Carpeta | Qué guarda |
|---|---|
| `plans/` | Un plan por rama, antes de ejecutarse: `AAAA-MM-DD-<repo>-<nombre>.md`, desde `kitsune/templates/plan.md` |
| `records/` | Qué se hizo en cada rama: `record-<repo>-<nombre>.md`, desde `kitsune/templates/record.md`. Y la historia de `CONTEXT.md`: las bitácoras de cada mes (`log-AAAA-MM.md`) y los «AHORA» anteriores (`previous-nows.md`) |
| `scripts/` | El guion de cada rama: `script-<repo>-<nombre>.md`, desde `kitsune/templates/script.md` |
| `reviews/` | Las revisiones de los *pull requests* de otros, si mantienes el proyecto |
| `analysis/` | Los razonamientos largos y las auditorías |
| `fixes/` | Los defectos encontrados y cómo se corrigieron |
| `references/` | Material de referencia propio |
| `misc/` | Lo demás. Borrable |

**Regla:** nada suelto en la raíz salvo esos cinco; cada archivo nuevo entra en su carpeta.

**Qué no va aquí:** la documentación del proyecto, que vive donde dice `project.md`, y el método,
en `kitsune/`.
