# AGENTS.md

> **Este archivo es un índice, no un manual, y no se edita a mano.** Sale de su plantilla,
> `kitsune/templates/index-agents.md`, y lo regeneran el setup del agente y el gancho de arranque de
> Claude Code si la plantilla cambió. El método está **una sola vez**, en `kitsune/method.md`.

## Lee esto al empezar, siempre

| Qué | Dónde | Para qué |
|---|---|---|
| **Cómo se trabaja** | `kitsune/method.md` | El método completo: quién ejecuta qué, el ciclo de rama, el cierre. **Estable** |
| **Quién es la persona** | `notebook/profile.md` | Su nombre, su papel (si mantiene el proyecto o colabora), su idioma, su terminal |
| **El proyecto** | `notebook/project.md` | Sus repositorios y sus ramas, su documentación, sus comandos y sus versiones de Kitsune |
| **Dónde estamos** | `notebook/CONTEXT.md` | Lo de ahora, la bitácora reciente y qué sigue. **Cambia cada rama** |
| **El sello** | `notebook/seal.json` | Rama y último commit de cada repositorio, para comprobarlos contra git |

Si tu agente es OpenCode, el `opencode.json` de esta carpeta ya te los inyecta; **confírmalos igual**.

**Y comprueba el sello contra git real** antes de trabajar: `git status`, `git log --oneline -3` y
`git fetch` en cada repositorio que lista `notebook/project.md`. Aquí no hay ganchos que lo hagan
solo. Git es la verdad; el sello es una afirmación que hay que comprobar. Si no coincide, reconcilia
y avisa a la persona **antes** de empezar (el método, §0).

## Las tres cosas que no dependen de leer nada

1. **Soluciones de raíz, nunca parches.**
2. **Todo git es de la persona.** Tú corres los comandos de prueba del proyecto; `commit`,
   `checkout -b`, `branch`, `merge` y `push` los da ella (el método, §3).
3. **Todo documento que escribas, muéstraselo en la conversación.** Dejarlo en disco no basta.

## Cómo firmas

En la bitácora de `CONTEXT.md`, con el nombre de tu agente (`opencode`, u otro), para distinguirte
de `claude-code`; y, si el perfil le da un prefijo a tu cuenta, ese delante (el método, §7).
