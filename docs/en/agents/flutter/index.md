---
title: "The Kitsune for Flutter agent 1.0"
version: "1.0"
spec: "2.1"
source_hash: 2890affc2e4c5c66580f7c5b6678e30d399d9f8efd79223585d9559485e55b76
---
# The Kitsune for Flutter agent 1.0

**A coding agent ready to work on a Kitsune for Flutter project.** It has three parts: the [method](method.md) it works by, a setup that sets up the working folder by asking, and the tools and templates that make the method hold. It works for Claude Code, for OpenCode and for any agent that reads an `AGENTS.md`.

**It is not normative**: what a project has to follow is said by the [Base](../../spec/index.md) and [Kitsune for Flutter](../../implementations/flutter/kitsune-flutter.md). The agent is one way of working with them, and what [Kitsune with agents](../index.md) says holds here too.

**It doesn't replace the project's `AGENTS.md`**, the one from the [template](../agents-template.md). The index files the setup creates are in your working folder and are yours; the `AGENTS.md` goes in the repository, with the code, and whoever opens it reads it, with this agent or without it. **If the project doesn't have one yet, the setup creates it** from the template ([What it sets up](#what-it-sets-up) tells how).

## Its version goes in pair with Kitsune for Flutter's

**This is agent 1.0, the pair of Kitsune for Flutter 1.0**, which implements the Base 2.1. When Kitsune for Flutter changes version, the agent changes with it, to the same number: agent 1.x works with Kitsune for Flutter 1.x. The check of the Kitsune repository watches it, and fails if the file `agents/flutter/VERSION` doesn't say the version of Kitsune for Flutter that `versions.yaml` says.

A project declares the first two in `notebook/project.md`; the installed agent's is in `kitsune/VERSION`.

## With the agent or by hand

**Both ways work.** The [Kitsune for Flutter tutorial](../../tutorials/flutter/index.md) can be followed by hand, writing each file, or with the agent: install it first and then ask it for each stage. With the agent, the plan, the tests, the commits and the script of each branch follow the [method](method.md), and the person decides, runs the script and merges.

**What the agent adds** to working by hand with any agent:

- **Memory shared on disk**, not in the agent's: what was done and what comes next stays in the notebook, and any session, account or agent picks it up.
- **A fixed branch cycle**: no code without an approved plan, no branch closed without a passed script, and the merge and the push always the person's.
- **Checks that don't depend on remembering**: in Claude Code, hooks compare the state of git when each session opens and don't let it close without writing down what was done.

## The working folder

**The agent doesn't work inside the code's repository, but in a folder that holds it**, together with what else it needs. The folder is not a repository:

```
<working folder>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← the agents' index files, generated
├── kitsune/            ← the agent: the method, its tools and its templates
├── notebook/           ← the person's notebook: git, no remote
├── <the app>/          ← the project's repository
└── <the documentation>/ ← if it is a separate repository
```

- **The project's repositories** are the ones agreed when setting it up: the app, and the documentation if it is separate. If the documentation goes inside the app, it says in which folder. There may be more, like a website or a package of its own.
- **`notebook/`** is the notebook of whoever works. **It is a local git repository, with no remote**: it has history, but it is not pushed anywhere and doesn't dirty the project's commits.
- **`kitsune/`** is the installed agent: the method in the profile's language, its tools in Dart and its templates. It is not edited by hand: the setup puts it there and updates it.
- **The index files** (`CLAUDE.md`, `AGENTS.md`, `opencode.json`, `.claude/settings.json`) are what each agent reads when a session opens in the folder. They come from the templates in `kitsune/templates/` and are not edited by hand either.

**Why a folder and not the repository.** A person's notebook, their half-decided plans and their scripts are not part of the project: inside the repository they would end up in its commits or in its `.gitignore`. And a piece of work may touch the app and its documentation at once, which are two repositories: the folder sees them together.

## Before installing

- **Git**, with your name and email configured (`git config --global user.name` and `user.email`): the setup makes the notebook's first commit.
- **Flutter**, which brings Dart. If the project pins its version with `fvm`, `fvm` too.
- **Your agent**: Claude Code, OpenCode or another.
- **If you maintain the project and will review pull requests with the agent**, the GitHub CLI (`gh`), with the session started by you.
- **If you contribute**, your forks of the project's repositories, already created on GitHub.

## How to install it

Download the Kitsune repository, anywhere, and run the agent's setup:

```
git clone https://github.com/Kitsune-Architecture/kitsune-architecture.git
```

```
dart run kitsune-architecture/agents/flutter/setup.dart
```

It takes two options:

| Option | What for |
|---|---|
| `--folder <path>` (or `--carpeta`) | The working folder, without asking it |
| `--project <path>` (or `--proyecto`) | A `project.md` already written, the team's: the setup doesn't ask about the project and clones what it says |

## What the setup asks

**It starts in English**, and once you choose the language it asks in it. **It asks only what is missing**, one thing at a time, with a suggestion in brackets accepted with Enter. What already exists in the folder, like your profile or the project, it doesn't ask again.

### The folder and your profile

| Question | Suggestion | What for |
|---|---|---|
| Working folder | The folder you are in | Where the agent will work |
| Language | English | The one the agent speaks to you in, that of the method it installs and of the notebook's templates. **English by default**, as Kitsune is international; here you choose another |
| Your name | Your git configuration's | How the messages and the log name you |
| Your role | `maintains` | `maintains` if you merge into the integration branches; `contributes` if you work on your fork and open pull requests |
| Your agents | The ones it finds installed | Which index files it creates: Claude Code's, OpenCode's or the generic `AGENTS.md` |
| Your accounts | None | If you use several accounts of an agent, the prefix each one signs the log with |
| Your terminal | PowerShell on Windows; your shell on the others | Which terminal the agent writes your commands for |
| Your editor | VS Code, if it finds it | So the agent knows where you open files |
| Your GitHub user | None | If you contribute, to suggest the address of your forks |

### The project

First the repositories, one by one, until you leave the folder blank:

| Question | Suggestion | What for |
|---|---|---|
| Folder | `app`, the first | The name of its folder inside the working folder |
| Address | None | Where it is cloned from. **Blank, it is created empty**, with `git init`: that is how a new project starts |
| Kind | `app` the first, `docs` the rest | `app`, `docs` or `other`. The documentation, if it is a separate repository, is the one of kind `docs` |
| Integration branch | `main` | The branch work branches come out of and return to |

With the repositories on disk, the rest, suggested from what is in them:

| Question | Suggestion | What for |
|---|---|---|
| Documentation folder | `<app>/docs` | Only if there is no repository of kind `docs`: where it is inside the app |
| Kitsune document | `<documentation>/kitsune.md` | The one that explains how the project applies Kitsune: its domains, how its `interface/` is split, what it declares and its open cases ([Adopting Kitsune](../../guides/adopting-kitsune.md#a-single-source-of-truth)) |
| Twin branches | `yes`, if the documentation is separate | Whether each branch of the app has its twin, with the same name, in the documentation |
| Flutter command | `fvm flutter` if the app has `.fvmrc`; otherwise `flutter` | What the agent runs formatting, analysis, tests and the app with |
| Platform | Your system's | Which one the agent runs the app on before handing you the script |
| Branch prefixes | `feature/, fix/, refactor/, docs/` | What each branch name starts with |
| Code language | English | That of the code and its comments |
| Notebook and commit language | Your profile's | That of what is written in `notebook/` and in commit messages |

**If you contribute**, when cloning it also asks the address of your fork of each repository, and suggests it with your GitHub user. It clones your fork as `origin` and adds the project's repository as `upstream`.

## What it sets up

1. **It clones the repositories**, each on its integration branch. If one is already in the folder, it leaves it as it is; if one can't be cloned, it says so and goes on with the rest.
2. **It creates the project's `AGENTS.md` if the app has none**, only in an app it has just cloned or created; one that was already in the folder it leaves alone. It takes it from the [template](../agents-template.md) in the notebook's language and fills in what it knows: the project, the versions, the links to the specification and to Kitsune for Flutter, the project's document, who maintains the architecture if it is you, and the commands with your Flutter command. It removes the section for writing an implementation, because Flutter has one, and puts next to it a `CLAUDE.md` with `@AGENTS.md`. **It doesn't commit them**: what it doesn't know stays as a gap between `<` and `>`, and the notebook's «NOW» says how many are left. **The first branch completes and commits them**, like any other change.
3. **It creates `notebook/`** with its folders and its files, the seal read from real git, and its first commit.
4. **It installs the agent in `kitsune/`**: the method in your profile's language, its tools, its templates, and the files `VERSION` and `LANGUAGE`.
5. **It creates your agents' index files.**

When it finishes, open your agent in the working folder: it reads on its own the method, your profile, the project and the state, and tells you whether the seal matches git.

## The notebook, file by file

| File or folder | What it is | Who writes it |
|---|---|---|
| `CONTEXT.md` | **The «read me first»**: the «NOW» (what is happening, the branch in progress), the log with the last ten sessions and what comes next | The agent, as it advances and when it closes each session in which it touched something |
| `profile.md` | What is yours: your name, your role, your language, your agents, your accounts, your terminal | The setup, once; then you, by hand |
| `project.md` | What was agreed about the project: the Kitsune versions, the repositories and their branches, the documentation, the commands | The setup, once; then whoever changes it, by hand |
| `seal.json` | **The seal**: each repository with its branch, its last commit and whether it is clean | The agent, **only** after you confirm the merge and the push |
| `plans/` | One plan per branch, before touching code | The agent, from `kitsune/templates/plan.md` |
| `scripts/` | The script of each branch: the steps you take to check it | The agent, from `kitsune/templates/script.md` |
| `records/` | The record of each branch when it closes, and the history of `CONTEXT.md`: the old log, one file per month, and the previous «NOW»s | The agent, from `kitsune/templates/record.md`, and the tools |
| `reviews/` | Reviews of other people's pull requests | The agent, if you maintain the project |
| `analysis/`, `fixes/`, `references/`, `misc/` | Long reasoning, defects and their fix, material of your own, everything else | Whoever needs it |

The names of the folders and files are the same in any language; what is written inside goes in the notebook's language.

## A branch, from start to end

1. **You ask for something**, in your words: a stage of the guide, a screen, a fix.
2. **The agent writes the plan** in `notebook/plans/` and opens it for you. It starts with **the decisions**, numbered, each with its options, the recommended one and its why. It doesn't touch code.
3. **You say «approved»**, or choose other options. If you contribute, the «approved» that counts is that of whoever maintains the project.
4. **The agent creates the branch and works by phases**: first the decisions written in the documentation, then the base with its tests, then the interface. Each phase ends with formatting, analysis and tests green (the architecture ones among them) and its commit.
5. **It runs the app** on your platform, looks at its console and fixes what it finds.
6. **It writes the script** in `notebook/scripts/` and opens it for you: concrete steps, each with what you have to see. **You run it.** If something fails, work goes on in the same branch.
7. **You say «close the branch».** The agent writes the record, reviews the README and the CHANGELOG of each repository it touched and gives you **the merge and push commands**, for your terminal. If you contribute, those to push your branch and open the pull requests.
8. **You run them and confirm it.** Only then does it set the seal.

In between, the agent doesn't stop to ask for its turn: you step in to **decide**, **run the script** and **close the branch**. The detail of each step is in the [method](method.md), §3 bis and §4.

## If you maintain the project or contribute

| | You maintain | You contribute |
|---|---|---|
| Who approves the plan | You | Whoever maintains the project, for example in an issue |
| Where it is cloned from | The project's repository | Your fork, with the project's as `upstream` |
| When the branch closes | The merge and push commands | Those to push your branch and open one pull request per repository |
| The seal | When you confirm the push | When you pull the integration branch, after whoever maintains the project merges |
| Reviewing pull requests | The agent reviews them and leaves the review in `notebook/reviews/`; approving and merging are yours | — |

## What each agent does

| Agent | What it reads when a session opens | Hooks | Git |
|---|---|---|---|
| **Claude Code** | `CLAUDE.md`, which imports the method, your profile, the project and `CONTEXT.md` | **Yes**, the two below | It creates the branch and commits each phase; **`git push`, `git merge`, `gh pr merge` and `gh pr review` are blocked** in `.claude/settings.json` |
| **OpenCode** | `opencode.json`, which injects the same files and the seal | No: the seal is checked by hand | It runs the tests; **all of git is yours** |
| **Other** | `AGENTS.md`, which tells it what to read | No | Like OpenCode |

**The start hook** (`kitsune/tools/start_hook.dart`) runs when each Claude Code session opens and puts in front of the agent:

- whether the seal matches real git: the branch and commit of each repository, and whether there are uncommitted changes;
- whether `origin` is ahead, for example with a merged pull request not pulled yet (it checks with `git fetch`, with a limit of a few seconds; without a network, it says so and goes on);
- whether the notebook has uncommitted changes from another session;
- whether your profile or the project is missing;
- and which index files it brought up to date, if their templates changed.

**The stop hook** (`kitsune/tools/stop_hook.dart`) runs every time the agent finishes answering. If the session had commits or changes in the notebook and today's log line, or the notebook's commit, is missing, it doesn't let it finish and says what is missing. If nothing was touched, it says nothing; if it already warned once, it lets it through.

**Commits don't carry the agent's co-author line**: who did what stays in the log, which tells apart what the agent did from what you did.

## The tools by hand

Two tools keep `CONTEXT.md` short, because it is read at the start of every session. The agent runs them; they can also be run by hand, from the working folder:

```
dart run kitsune/tools/keep_ten.dart
```

```
dart run kitsune/tools/move_now.dart
```

- **`keep_ten.dart`** keeps the ten most recent entries in the log and moves the rest to `records/log-YYYY-MM.md`, that of their month.
- **`move_now.dart`** takes the previous «NOW»s, renamed «Before (date)», out to `records/previous-nows.md`.

Both move the text without changing a letter, and recompute its links so they keep leading to the same file.

## In a team

**What was agreed about the project is the same for everyone**; the profile and the notebook are each person's. Whoever maintains the project can keep their `project.md` in the documentation, and each person uses it when setting up their folder, without answering the project's questions again:

```
dart run kitsune-architecture/agents/flutter/setup.dart --project <path to project.md>
```

## Updating the agent

**Pull the new version of the Kitsune repository and run its setup** on the same folder:

```
git -C kitsune-architecture pull
```

```
dart run kitsune-architecture/agents/flutter/setup.dart --folder <working folder>
```

| Replaced | Never touched |
|---|---|
| `kitsune/`: the method, the tools and the templates | Your profile and `project.md` |
| The agents' index files, if their template changed | `CONTEXT.md`, the seal and what is in the notebook's folders |
| | The project's repositories |

**The setup commits in the notebook only what it creates**: whatever you had uncommitted there stays as it was. And **if the project moves to another version of Kitsune for Flutter, it moves to the agent's version with the same number**, and it is changed in `project.md`.

## If something doesn't add up

| What you see | What it is | What to do |
|---|---|---|
| The start hook says the seal doesn't match | Git moved and the seal didn't: an unconfirmed merge, another session, or a branch in progress | If it is the branch in progress the «NOW» names, it is nothing. If not, the agent reconciles the seal and tells you before starting |
| «`origin` is ahead» | There are merges on the remote you haven't pulled | `git pull` in that repository, and the seal after |
| «`origin` could not be checked» | No network, no remote, or a repository created here | Nothing: the seal was checked against what is local |
| The setup couldn't make the notebook's commit | Git doesn't know your name or email | `git config --global user.name` and `user.email`, and the commit it shows you |
| The setup couldn't clone a repository | The address or the branch doesn't exist, or you have no access | Clone it by hand into its folder and run the setup again |
| `flutter run` drops with «Lost connection to device» | It waits for keys on standard input, and the agent has no interactive console | The method solves it: it builds and launches the executable in `build/` ([method](method.md), §4 quater) |

## What is in the agent

In the Kitsune repository, the agent is in `agents/flutter/`, and the setup copies what it needs into `kitsune/`:

| What | What for |
|---|---|
| `setup.dart` | Sets up and updates the working folder |
| `VERSION` | The agent's version, the same as Kitsune for Flutter's |
| `tools/` | Claude Code's two hooks, `keep_ten.dart`, `move_now.dart` and what they share |
| `templates/common/` | What doesn't depend on the language: `.claude/settings.json`, `opencode.json` and the notebook's git files |
| `templates/es/`, `templates/en/` | The index files, what the setup puts in the notebook, and the templates of the plan, the script and the record |

The method is on this site, on [its page](method.md), in Spanish and in English; the setup copies the one in your profile's language.
