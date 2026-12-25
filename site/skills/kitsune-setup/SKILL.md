---
name: kitsune-setup
description: Sets up a working folder for the Kitsune agent, in any technology, in two parts (the folder, the profile and the notebook; then, with the project in repositories/, its settings, proposed by reading the project and confirmed by the person); also updates it and adds a repository. Use it when the person asks to install or update Kitsune with agents, to add a repository to the working folder, or when the start-of-session review finds the installation unfinished.
metadata:
  version: "0.1"
  spec: "3.0"
---

# Setting up Kitsune with agents

There is no installation program: you do every step yourself, with git and
your own tools, in any technology. It is part of Kitsune with agents 0.1, in
alpha, written for the spec 3.0; its `metadata` says so.

## Read first

**The installation, step by step**, from a clone of
`https://github.com/Kitsune-Architecture/kitsune-agents`: `setup/en.md`.
Read it from the clone, not from a web page: a copy has to be exact. The same text is on the site:
`https://kitsune-architecture.github.io/kitsune-architecture/en/agents/agent/setup.md`.

## How to work

- **Two parts, with the project in between.** First the folder: the
  structure, the profile, the notebook, the method, the skills and the
  indexes. Then ask for the project, in `repositories/`. Then its settings.
  The session may close in between: the next one resumes.
- **One question at a time**, with a suggestion the person accepts or
  changes. **Nothing that exists is asked again or overwritten**, except
  `kitsune/`, which the installation replaces whole.
- **Every setting is proposed and confirmed.** Read the project; what it does
  not say, look up in the official documentation of its technology; without
  a network, ask without proposing. Nothing is written without the person's
  yes.
- **One working folder, one project**, which may have several repositories.
- **Nothing of the project is committed** by the installation, except the
  first commit of a project it creates (what the technology's command left):
  the `AGENTS.md` it may create is completed and committed by the first branch.
- **Each part leaves its line in the log** of `notebook/CONTEXT.md`, like any
  session that touches something: one line tells all the commits of its part.
  Without it, the next session's start check takes them for a session that
  did not close.
- **The person's language is not yours.** You talk to the person, and write
  the notebook, in the language of the profile. The project's language
  (the comments and documentation of its code, its git history, its
  `kitsune.json`) is the `language` of its `kitsune.json` (§8.5; the method,
  §1, *The languages*): read it there, it is not a setting. Your
  own files (the method, this installation, the skills, the templates) are in
  English.
