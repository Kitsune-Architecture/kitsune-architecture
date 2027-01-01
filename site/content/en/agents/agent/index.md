---
source_hash: 3614211e935a1ae5ec559abe839998939b122432efb62184dd2c3dae255918ee
title: "The Kitsune agent 0.1"
version: "0.1"
spec: "3.0"
---
# The Kitsune agent 0.1

> **In alpha.** This version is still being tried out: it may change from one version to the next without a migration guide. What it takes to call it stable is in [To leave alpha](#15-to-leave-alpha).

**A code agent prepared to work in a Kitsune project, in any technology.** It is only text: the [method](method.md) it works with, three *skills*, some templates and [the setup](setup.md), which the agent itself follows step by step. **It has no program**: neither an installer nor hooks. The agent does it all, with its own tools. It works with Claude Code, with OpenCode and with any agent that reads an `AGENTS.md` and loads *skills*.

**It is not normative**: what a project has to comply with is said by the [Base](../../spec/index.md), and the form of its `interface/`, by its map, which can follow a recommended form like [Kitsune for screens](../../implementations/screens/kitsune-screens.md). The agent is one way of working with them, and what [Kitsune with agents](../index.md) says holds here too.

**It doesn't replace the project's `AGENTS.md`**, the one from the [template](../agents-template.md). The indexes the setup creates are in your working folder and are yours; the `AGENTS.md` goes in the repository, with the code, and is read by anyone who opens it, whether or not they have this agent. **If the project does not have it yet, the setup creates it** from the template.

## 1. One agent for any technology

**Kitsune does not carry an agent per technology**, because it cannot keep up with all the ones that exist. The method is about how you work (deciding first, testing, delivering, closing), and that does not depend on the technology. What does depend on it is **the commands** and **how the app is started to check it**, and the agent finds that out in your project, when it is installed: it reads the project, looks up what is missing in the official documentation of its technology, **proposes it to you and you confirm it**. It stays in the project's settings, `notebook/settings.md`.

**Before each version it is tried with Flutter, with Jaspr and with a project in another technology.** What Kitsune knows about Flutter and Jaspr is in their tutorials, in their last chapter; the agent does not depend on them.

## 2. With the agent or by hand

**Both ways work.** The Kitsune tutorials can be followed by hand, writing each file, or with the agent: you install it first and then ask it for each stage. With the agent, the plan, the tests, the commits and the script of each branch follow the [method](method.md), and the person decides, runs the script and merges.

**What the agent adds** to working by hand with any agent:

- **Memory shared on disk**, not in the agent's: what was done and what comes next stays in the notebook, and any session, account or agent picks it up.
- **A fixed branch cycle**: no code without an approved plan, no branch closed without a passed script, and the merge and the push always the person's.
- **A review at the start of each session**: the agent compares the state of git with the seal and looks for what the previous session left unclosed, before doing anything.

## 3. The working folder

**The agent doesn't work inside the code's repository, but in a folder that holds it**, together with what else it needs. The folder is not a repository. **One working folder, one project**, which can have several repositories:

```
<working folder>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← the agents' index files, generated
├── kitsune/            ← the agent: the method, its skills and its templates
├── notebook/           ← the person's notebook: git, no remote
└── repositories/       ← the code
    ├── <la app>/
    └── <the documentation>/  ← if it goes in a separate repository
```

- **`repositories/`** holds the project's repositories: the app, the documentation if it goes apart, and those added later, like a backend or a package of your own. All of the same project: two different projects go in two working folders.
- **`notebook/`** is the notebook of whoever works. **It is a local git repository, with no remote**: it has history, but it is not pushed anywhere and doesn't dirty the project's commits.
- **`kitsune/`** is the installed agent: the method, its *skills* and its templates, in English, because only the agent reads them. It is not edited by hand: the setup puts it there and updates it.
- **The index files** (`CLAUDE.md`, `AGENTS.md`, `opencode.json`, `.claude/settings.json`) are what each agent reads when a session opens in the folder. They come from the templates in `kitsune/templates/` and are not edited by hand either.

**Why a folder and not the repository.** A person's notebook, their half-decided plans and their scripts are not part of the project: inside the repository they would end up in its commits or in its `.gitignore`. And a piece of work may touch the app and its documentation at once, which are two repositories: the folder sees them together.

## 4. Before installing

- **Your agent**: Claude Code, OpenCode or another that reads an `AGENTS.md` and loads *skills*.
- **Git**, with your name and your email configured (`git config --global user.name` and `user.email`): the setup makes the first commit of the notebook.
- **Whatever your project needs** to be compiled and tested, as when you work without an agent.
- **If you maintain the project and will review pull requests with the agent**, the GitHub CLI (`gh`), with the session started by you.
- **If you contribute**, your forks of the project's repositories, already created on GitHub.

**No other language is needed**: the agent does everything with git and its own tools.

## 5. How it is installed

Open your agent in an empty folder, the one that will be your working folder, and ask it:

```text
Install Kitsune with agents from https://github.com/Kitsune-Architecture/kitsune-agents
```

**The agent clones that repository and follows [the setup](setup.md)**, which is in it, in two parts:

1. **Preparing the folder.** It creates the structure, the notebook and the indexes, copies the method and the *skills*, and asks you only for what is yours: your language, your name, your role, your agents, your accounts and your terminal.
2. **In between, it asks you for the project**: to put it yourself in `repositories/`, to give it an address to clone it from or to ask it to create it. You can close the session here: the next one resumes it.
3. **Configuring the project.** It reads it, looks up what it does not say in the documentation of its technology and **proposes its settings to you**: the repositories and their branches, the documentation, the commands and how it is started to check it. It writes only what you confirm.

**Whoever has a *skills* installer** (`npx skills`, `dart run skills@`) can use it for the *skills*, because they come in the open format *Agent Skills*. The working folder is prepared all the same by the `kitsune-setup` *skill*.

## 6. The *skills*

| *Skill* | What it is for |
|---|---|
| `kitsune` | The Base: where to read its rules, the project's map and what is asked when writing code |
| `kitsune-screens` | The recommended form for interfaces with screens: where to read it and what is asked when writing a screen |
| `kitsune-setup` | The setup: preparing the folder, configuring the project, updating and adding a repository |

**They only say where to read** and what to ask for: they do not copy the specification. The setup copies them to `kitsune/skills/` and to where each agent looks for them (`.claude/skills/`, `.opencode/skills/`, `.agents/skills/`).

## 7. The notebook, file by file

| File or folder | What it is | Who writes it |
|---|---|---|
| `CONTEXT.md` | **The «read me first»**: the «NOW» (what is happening, the branch in progress), the log with the last ten sessions and what comes next | The agent, as it advances and when it closes each session in which it touched something |
| `profile.md` | What is yours: your name, your role, your language, your agents, your accounts, your terminal | The setup, once; after that you, by hand |
| `settings.md` | **The project's settings**: the versions of Kitsune, the repositories and their branches, the documentation, the commands and how it is started to check it, with whatever has been discovered by doing it | The setup, with your confirmation; after that the agent, when it discovers something at startup, and whoever changes it, by hand |
| `seal.json` | **The seal**: each repository with its branch, its last commit and whether it is clean | The agent, **only** after you confirm the merge and the push |
| `plans/` | One plan per branch, before touching code | The agent, from `kitsune/templates/plan.md` |
| `scripts/` | The script of each branch: the steps you take to check it | The agent, from `kitsune/templates/script.md` |
| `records/` | The record of each branch when it closes, and the history of `CONTEXT.md`: the old log, one file per month, and the previous «NOW»s | The agent, from `kitsune/templates/record.md` |
| `reviews/` | Reviews of other people's pull requests | The agent, if you maintain the project |
| `analysis/`, `fixes/`, `references/`, `misc/` | Long reasoning, defects and their fix, material of your own, everything else | Whoever needs it |

The names of the folders and the files are the same in any language; what is written inside is in your language, that of the profile.

## 8. A branch, from start to end

1. **You ask for something**, in your words: a stage of a tutorial, a screen, a fix.
2. **The agent writes the plan** in `notebook/plans/` and opens it for you. It starts with **the decisions**, numbered, each with its options, the recommended one and its why. It doesn't touch code.
3. **You say «approved»**, or choose other options. If you contribute, the «approved» that counts is that of whoever maintains the project.
4. **The agent creates the branch and works by phases**: first the decisions written in the documentation, then the base with its tests, then the interface. Each phase ends with formatting, analysis and tests green (the architecture ones among them) and its commit.
5. **It starts the app to check it**, as the settings say, reads its output and fixes what it finds.
6. **It writes the script** in `notebook/scripts/` and opens it for you: concrete steps, each with what you have to see. **You run it.** If something fails, work goes on in the same branch.
7. **You say «close the branch».** The agent writes the record, reviews the README and the CHANGELOG of each repository it touched and gives you **the merge and push commands**, for your terminal. If you contribute, those to push your branch and open the pull requests.
8. **You run them and confirm it.** Only then does it set the seal.

In between, the agent doesn't stop to ask for its turn: you step in to **decide**, **run the script** and **close the branch**. The detail of each step is in the [method](method.md), §3.2 and §4.

## 9. If you maintain the project or contribute

| | You maintain | You contribute |
|---|---|---|
| Who approves the plan | You | Whoever maintains the project, for example in an issue |
| Where it is cloned from | The project's repository | Your fork, with the project's as `upstream` |
| When the branch closes | The merge and push commands | Those to push your branch and open one pull request per repository |
| The seal | When you confirm the push | When you pull the integration branch, after whoever maintains the project merges |
| Reviewing *pull requests* | The agent reviews them and leaves the review in `notebook/reviews/`; approving and merging are yours | Not your job |

## 10. What each agent does

| Agent | What it reads when a session opens | Git |
|---|---|---|
| **Claude Code** | `CLAUDE.md`, which imports the method, your profile, the settings and `CONTEXT.md` | It creates the branch and commits each phase; **`git push`, `git merge`, `gh pr merge`, `gh pr review` and signing off a commit are blocked** in `.claude/settings.json` |
| **OpenCode** | `opencode.json`, which injects the same files and the seal | It runs the tests; **all of git is yours** |
| **Another** | `AGENTS.md`, which tells it what to read | Like OpenCode |

**In all of them, the first thing in each session is the review** ([method](method.md), §0): the seal against git, whether `origin` is ahead, whether the previous session left something unclosed, the indexes and whether the setup finished. **There are no hooks**: nothing forces the agent from outside. What a session forgets, like the log line, is discovered by the next one, which tells you before starting.

**Commits don't carry the agent's co-author line**: who did what stays in the log, which tells apart what the agent did from what you did.

## 11. In a team

**The project's settings are the same for everyone**; the profile and the notebook belong to each person. Whoever maintains the project can keep its `settings.md` in the documentation, and each person gives it to the agent when installing: the agent only checks that it fits the project, without proposing everything again.

## 12. Updating the agent

Ask your agent:

```text
Update Kitsune with agents
```

It brings the new version of the repository and repeats the first part of the setup ([the setup](setup.md#3-updating)):

| Replaced | Never touched |
|---|---|
| `kitsune/`: the method, the *skills* and the templates | Your profile and the settings |
| The *skills* in each agent's folder | `CONTEXT.md`, the seal and what is in the notebook's folders |
| The indexes, if their template changed | The project's repositories |

## 13. If something doesn't add up

| What you see | What it is | What to do |
|---|---|---|
| The agent says the seal does not match | Git moved and the seal didn't: an unconfirmed merge, another session, or a branch in progress | If it is the branch in progress the «NOW» names, it is nothing. If not, the agent reconciles the seal and tells you before starting |
| The agent says the previous session did not close | There are commits or changes in the notebook the log does not tell | It is completed with it: the log line and the commit of the notebook |
| «`origin` is ahead» | There are merges on the remote you haven't pulled | `git pull` in that repository, and the seal after |
| The setup could not make the commit of the notebook | Git doesn't know your name or email | `git config --global user.name` and `user.email`, and go on |
| A command of the settings fails | The agent proposed it and it was confirmed, but it is not the project's | It is corrected in `settings.md`, by hand or by asking the agent |
| The app does not start from the agent, and by hand it does | The technology needs something the agent does not have, like an interactive console | The agent looks for another way of starting it and notes it in the settings ([method](method.md), §4.3) |

## 14. What is in the agent

The agent is in [its own repository](https://github.com/Kitsune-Architecture/kitsune-agents), only as text. Each version carries its tag; that of this one is `v0.1.0`.

| What | What for |
|---|---|
| `VERSION` | The version of the agent, the same as that of Kitsune with agents in `versions.yaml` |
| `method/` | The method, only in English: the one on [this page](method.md) |
| `setup/` | The setup, only in English: the one on [this page](setup.md) |
| `skills/` | The three *skills*, each one in its folder with its `SKILL.md` |
| `templates/` | `.claude/settings.json` (`claude-settings.json`), `opencode.json`, the notebook's git files, the seal (`seal.json`), the indexes (`CLAUDE.md`, `AGENTS.md`), what the setup puts in the notebook (the profile, the settings, `CONTEXT.md`, its `README.md`) and the templates of the plan, the script and the record; all in English |

The check of the Kitsune repository watches that the method, the setup and the *skills* of `kitsune-agents` are the same as those of this site.

## 15. To leave alpha

**The agent moves to 1.0 when it has been used for real**, not when it looks finished:

- in **real projects**, not only in test folders;
- with **Claude Code and with OpenCode**;
- in **more than one technology**, one of them not among Kitsune's tutorials;
- and **for a while without changing the method**, a period set by whoever maintains Kitsune.

Until then, each 0.x version can change the method, the setup or the notebook, and the CHANGELOG says what changed. **Leaving alpha is approved by whoever maintains Kitsune.**
