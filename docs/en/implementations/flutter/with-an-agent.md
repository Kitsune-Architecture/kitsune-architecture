---
title: "With an agent"
version: "1.0"
spec: "2.1"
source_hash: dd6da808b0ec2e62d8c13277790d9f67e59c21c5aced3152bf78a64b3b84accb
---
# With an agent

**Kitsune for Flutter 1.0 has its agent: the [Kitsune for Flutter agent 1.0](../../agents/flutter/index.md)**, which goes in pair with it. It is a coding agent prepared for a Kitsune for Flutter project, for Claude Code, OpenCode or any agent that reads an `AGENTS.md`. **Using it is optional**: the [tutorial](../../tutorials/flutter/index.md) can be followed by hand all the same.

This page explains what it sets up, where your project goes and how you work with it. All the detail is in [its page](../../agents/flutter/index.md).

## The working folder

**The agent doesn't work inside your app, but in a working folder**: an ordinary folder on your disk, which is not a repository, with everything needed inside. Your project's repositories are there, your notebook, and the agent itself. **You open your agent in it**, and from there it sees the app and its documentation at once.

This is how it looks after the setup, with an app and its documentation in separate repositories:

```text
my-project/            ← the working folder
│
├── my_app/            ← YOUR PROJECT: the app
│   ├── lib/  test/  pubspec.yaml
│   ├── AGENTS.md      ← the setup creates it if missing
│   └── CLAUDE.md      ← a single line: @AGENTS.md
│
├── my_app_docs/       ← the documentation, if it is separate
│
├── notebook/          ← YOUR NOTEBOOK: local git, no remote
│   ├── CONTEXT.md     ← where you are: the «NOW» and the log
│   ├── profile.md     ← who you are
│   ├── project.md     ← what the project is like
│   ├── seal.json      ← the seal: branches and commits
│   └── plans/  records/  scripts/  …
│
├── kitsune/           ← THE AGENT: method and tools
│
└── CLAUDE.md  AGENTS.md  opencode.json  .claude/
                       ← what your agent reads first
```

**Each thing belongs to someone different**, and that is why they don't mix:

| What | Whose it is | Does it go to GitHub? |
|---|---|---|
| The app and its documentation | The project's | **Yes**, each in its repository, as always |
| `notebook/` | Yours: your plans, your scripts and where you are | **No**: it is a local git repository, with no remote |
| `kitsune/` and what your agent reads | The agent's: the setup puts them there and updates them | No, and they are not edited by hand |

**Why a folder and not inside the app.** Your notebook and your half-decided plans are not part of the project: inside the app they would end up in its commits or in its `.gitignore`. And a piece of work can touch the app and its documentation at once, which are two repositories: the folder sees them together.

## Where your project goes

**Your project isn't copied into the folder by hand: you tell the setup**, repository by repository, and it puts it there. For each one it asks the folder, the address, whether it is the app or the documentation, and its integration branch.

| Your case | What you tell the setup | What it does |
|---|---|---|
| **The project is already on GitHub** | Its address and its branch, for example `main` | It clones it into the folder, on that branch |
| **You contribute** to someone else's project | The same, and then the address of your fork | It clones your fork and adds the project's as `upstream` |
| **You already have it on your disk** | Move its folder into the working folder first, and give that name | It sees it is there and leaves it as it is |
| **You start from scratch** | Leave the address empty | It creates the repository with `git init`, on the branch you say |
| **The documentation goes inside the app** | Don't add it as a repository | It asks you in which folder of the app it is |

**When you start from scratch**, the repository is empty: the first branch creates the Flutter project. For example, ask the agent for stage 0 of the [tutorial](../../tutorials/flutter/01-the-ground.md).

**One project, one working folder.** If you work on two projects, each has its own, with its notebook.

## Installing it

With Git and Flutter installed, download the Kitsune repository and run the agent's setup:

```
git clone https://github.com/Kitsune-Architecture/kitsune-architecture.git
```

```
dart run kitsune-architecture/agents/flutter/setup.dart
```

The setup **starts in English**, and the first thing it asks is the working folder and the language: if you choose another, it goes on in it. Then it **asks** for your profile and the project's repositories, with a suggestion in each question. **And it sets up the folder** as in the diagram: it clones the repositories, creates the app's `AGENTS.md` if it has none, creates the notebook in `notebook/`, installs the agent in `kitsune/` and creates what each agent reads when a session opens.

## How you work

```text
you                                      agent
 │ ── ask for something ───────────────▶│
 │ ◀───────── a plan, no code touched ──│
 │ ── «approved» ──────────────────────▶│
 │                                      │ branch, phases,
 │                                      │ tests, commits
 │ ◀──────────── the app and a script ──│
 │ ── run the script: «close the branch» ▶│
 │ ◀───── the merge and push commands ──│
 │                                      │
 └ you run the merge and the push
```

1. **Open your agent in the working folder**, not inside the app: it reads on its own the method, your profile, the project and where you are, and tells you whether the seal matches git.
2. **Ask it for what you want to do**, for example the next stage of the [tutorial](../../tutorials/flutter/index.md). It presents a plan with its decisions, and touches no code until you say **«approved»**.
3. **It works on its own**: it creates the branch, does each phase with its tests and its commit, runs the app and leaves you a script.
4. **You run the script**, and when it is fine you say **«close the branch»**: it gives you the merge and push commands, which you run. **The agent never pushes anything.**

What the setup asks, the notebook file by file, what each agent does, how it is updated and what to do if something doesn't add up: in [the Kitsune for Flutter agent 1.0](../../agents/flutter/index.md), under «Agents by implementation». How it works, in [its method](../../agents/flutter/method.md).
