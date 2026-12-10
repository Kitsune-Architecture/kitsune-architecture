# CLAUDE.md

> **Este archivo es un índice, no un manual, y no se edita a mano.** Sale de su plantilla,
> `kitsune/templates/index-claude.md`, y **el gancho de arranque lo regenera** si la plantilla
> cambió. El método está **una sola vez**, en `kitsune/method.md`; lo de la persona, en su perfil;
> lo del proyecto, en `notebook/project.md`. Si algo sobre *cómo se trabaja* acaba escrito aquí,
> está en el sitio equivocado.

## Lo que se carga al abrir la sesión

Claude Code importa estos cuatro archivos, así que ya están en el contexto. **Léelos igual con
atención**: son el método, la persona, el proyecto y el estado.

- **Cómo se trabaja**, el método entero (quién ejecuta qué, el ciclo de rama, el cierre). Estable:
  @kitsune/method.md
- **Quién es la persona**: su nombre, su papel (si mantiene el proyecto o colabora), su idioma, sus
  cuentas, su terminal:
  @notebook/profile.md
- **El proyecto**: sus repositorios y sus ramas, dónde está su documentación, sus comandos y qué
  versiones de Kitsune sigue:
  @notebook/project.md
- **Dónde estamos**: el «AHORA», la bitácora reciente y qué sigue. Cambia cada rama:
  @notebook/CONTEXT.md

**El sello**, `notebook/seal.json`, **lo comprueba solo el gancho de arranque**
(`kitsune/tools/start_hook.dart`) contra git real y contra `origin`, y te pone el resultado delante:
léelo. Si no coincide, reconcilia y avisa a la persona **antes** de empezar (el método, §0).

## La carpeta de trabajo

No es un repositorio: contiene los del proyecto, que lista `notebook/project.md`.

```
<carpeta de trabajo>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   (los índices, generados)
├── kitsune/       ← el agente: el método, sus herramientas y sus plantillas
├── notebook/      ← el cuaderno local de la persona: git, sin remoto
└── <repositorios> ← los del proyecto
```

## Las tres cosas que no dependen de leer nada

1. **Soluciones de raíz, nunca parches.**
2. **`git merge`, `git push`, `gh pr merge` y `gh pr review` son de la persona.** No los corres en
   ningún caso, y están bloqueados en `.claude/settings.json`. Ninguna rama se cierra sin su guion.
3. **Todo documento que escribas, ábreselo a la persona en el panel de archivos** con la ruta
   absoluta, **y en la conversación pon solo lo que tiene que decidir o comprobar** (el método, §3).
