# CLAUDE.md

> **This file is an index, not a manual, and it is not edited by hand.** It comes from its template,
> `kitsune/templates/index-claude.md`, and **the start hook regenerates it** if the template
> changed. The method is written **once**, in `kitsune/method.md`; what is the person's, in their
> profile; what is the project's, in `notebook/project.md`. If something about *how we work* ends up
> written here, it is in the wrong place.

## What is loaded when the session opens

Claude Code imports these four files, so they are already in context. **Read them carefully
anyway**: they are the method, the person, the project and the state.

- **How we work**, the whole method (who runs what, the branch cycle, the closing). Stable:
  @kitsune/method.md
- **Who the person is**: their name, their role (whether they maintain the project or contribute),
  their language, their accounts, their terminal:
  @notebook/profile.md
- **The project**: its repositories and branches, where its documentation is, its commands and which
  versions of Kitsune it follows:
  @notebook/project.md
- **Where we are**: the «NOW», the recent log and what comes next. It changes every branch:
  @notebook/CONTEXT.md

**The seal**, `notebook/seal.json`, **is checked by the start hook on its own**
(`kitsune/tools/start_hook.dart`) against real git and against `origin`, and it puts the result in
front of you: read it. If it doesn't match, reconcile and tell the person **before** starting (the
method, §0).

## The working folder

It is not a repository: it holds the project's, which `notebook/project.md` lists.

```
<working folder>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   (the index files, generated)
├── kitsune/        ← the agent: the method, its tools and its templates
├── notebook/       ← the person's local notebook: git, no remote
└── <repositories>  ← the project's
```

## The three things that don't depend on reading anything

1. **Root solutions, never patches.**
2. **`git merge`, `git push`, `gh pr merge` and `gh pr review` belong to the person.** You never
   run them, and they are blocked in `.claude/settings.json`. No branch closes without its script.
3. **Every document you write, open it for the person in the file pane** with its absolute path,
   **and in the conversation put only what they have to decide or check** (the method, §3).
