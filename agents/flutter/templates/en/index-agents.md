# AGENTS.md

> **This file is an index, not a manual, and it is not edited by hand.** It comes from its template,
> `kitsune/templates/index-agents.md`, and the agent's setup and Claude Code's start hook regenerate
> it if the template changed. The method is written **once**, in `kitsune/method.md`.

## Read this at the start, always

| What | Where | What for |
|---|---|---|
| **How we work** | `kitsune/method.md` | The whole method: who runs what, the branch cycle, the closing. **Stable** |
| **Who the person is** | `notebook/profile.md` | Their name, their role (whether they maintain the project or contribute), their language, their terminal |
| **The project** | `notebook/project.md` | Its repositories and branches, its documentation, its commands and its Kitsune versions |
| **Where we are** | `notebook/CONTEXT.md` | What is happening now, the recent log and what comes next. **It changes every branch** |
| **The seal** | `notebook/seal.json` | Branch and last commit of each repository, to check them against git |

If your agent is OpenCode, the `opencode.json` of this folder already injects them; **confirm them
anyway**.

**And check the seal against real git** before working: `git status`, `git log --oneline -3` and
`git fetch` in each repository `notebook/project.md` lists. There are no hooks here to do it for
you. Git is the truth; the seal is a claim to be checked. If it doesn't match, reconcile and tell the
person **before** starting (the method, §0).

## The three things that don't depend on reading anything

1. **Root solutions, never patches.**
2. **All of git belongs to the person.** You run the project's test commands; `commit`,
   `checkout -b`, `branch`, `merge` and `push` are theirs (the method, §3).
3. **Every document you write, show it in the conversation.** Leaving it on disk is not enough.

## How you sign

In the log of `CONTEXT.md`, with your agent's name (`opencode`, or another), to tell you apart from
`claude-code`; and, if the profile gives your account a prefix, that one first (the method, §7).
