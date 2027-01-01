---
source_hash: f9b5f71b4aa09b4c1883aaafc075af435a631bfcf1bf1db3cbf2b1068ad5278b
title: "The agent's setup"
version: "0.1"
spec: "3.0"
---
# The agent's setup

> **The steps an agent follows to prepare a working folder**, written for it: the `kitsune-setup` *skill* brings it here when the person asks "install Kitsune with agents", "update Kitsune with agents" or "add this repository". **There is no installation program**: the agent does each step with its own tools (git, reading and writing files), in any technology. It is part of the [Kitsune agent 0.1](index.md), **in alpha**.
>
> **Ask one thing at a time**, with a suggestion the person accepts or changes, in the language they choose from the first question on. **What already exists is not asked again or overwritten**: the setup can be repeated, and it can be resumed where it was left.

## 0. The two parts

| Part | What it does | Depends on the technology |
|---|---|---|
| **1 · Preparing the folder** | The structure, the profile, the notebook, the method, the *skills* and the indexes | No |
| *Between the two: the project* | Asks for the project and waits until it is in `repositories/` | No |
| **2 · Configuring the project** | Reads the project, proposes its settings and writes them when the person confirms them | Yes, and the agent resolves it |

**The session can be closed between the two.** The review at the start of each session sees that the settings are missing and resumes it ([method](method.md), §0).

## 1. Preparing the folder

**1.1 · The working folder.** The one open in the agent, unless the person says another. **It is not a repository**: if the folder is a git repository, tell the person and propose another one that contains it.

**1.2 · Kitsune with agents**, from a clone of its repository, in a temporary folder or wherever the person already has it:

```
git clone https://github.com/Kitsune-Architecture/kitsune-agents.git
```

Read its `VERSION`. **Without network**, use a clone the person already has, and if there is none, stop and say so.

**1.3 · The profile**, in `notebook/profile.md`, from the `profile.md` template, which is in English: it is written in the chosen language, its labels too. The same holds for each template of the notebook. If it already exists, read it and ask only for what it is missing.

| Question | Suggestion | What for |
|---|---|---|
| Language | English | The one the agent uses with the person, and that of everything they read: the conversation and the notebook. It does not change the project's language, which its `kitsune.json` says, or the agent's files, which are in English ([method](method.md), §1, *The languages*) |
| Name | The one in git's configuration | How the messages and the log name them |
| Role | `maintains` | `maintains` if they merge into the integration branches; `contributes` if they work in their fork and open *pull requests* |
| Agents | The one running the setup | Which indexes are created and where the *skills* go: Claude Code, OpenCode, another |
| Accounts | None | If they use several accounts of an agent, the prefix each one signs the log with |
| Terminal | PowerShell on Windows; their *shell* on the rest | Which terminal the agent writes the commands for |
| Editor | None | Where it opens the files |
| GitHub user | None | If they contribute, to suggest the address of their forks |

**1.4 · The structure:**

```
<working folder>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← the indexes, according to the profile's agents
├── kitsune/
├── notebook/
└── repositories/
```

- **`kitsune/`**: the method as `kitsune/method.md`, in English (`method/en.md`). The *skills*, in `kitsune/skills/`; the templates, those of `templates/`, in English, in `kitsune/templates/`; and `kitsune/VERSION`, with the installed version, and `kitsune/LANGUAGE`, with the code of the person's language, that of their profile (`es`). **It is not the project's language**, which the `language` key of its `kitsune.json` says. If it already existed, **it is replaced whole**: it is the only thing the setup overwrites.
- **The *skills*, also where each agent of the profile looks for them**: `.claude/skills/` for Claude Code, `.opencode/skills/` for OpenCode, `.agents/skills/` for the rest. All three are copied: `kitsune`, `kitsune-screens` and `kitsune-setup`.
- **The indexes**, from their templates in `kitsune/templates/`, one per agent of the profile. In Claude Code, `CLAUDE.md` and `.claude/settings.json`, with its permissions (`git push`, `git merge`, `gh pr merge`, `gh pr review` and signing off a commit, forbidden). In OpenCode, `opencode.json`. For the rest, `AGENTS.md`.
- **`repositories/`**, empty if it did not exist.

**1.5 · The notebook**, `notebook/`, if it does not exist:

- its folders: `plans/`, `records/`, `scripts/`, `reviews/`, `analysis/`, `fixes/`, `references/`, `misc/`, each one with a `.gitkeep`, because git does not store an empty folder;
- `CONTEXT.md` and `README.md`, from their templates, with the "NOW" saying that the project and part 2 are missing, and **the first line of the log**, that of part 1;
- `.gitignore` and `.gitattributes`, from their templates;
- `git init`, and its first commit. **If git does not know the person's name or email**, stop, give them the command for their terminal and go on once they have run it.

**1.6 · Say what has been done**, and ask for the project.

### 1.7 Between the two: the project

**One working folder, one project.** It can have several repositories (the app, its documentation if it goes apart, a backend tomorrow), all of the same project. Two different projects go in two working folders.

The person is asked for the project, in one of three ways:

- **They put it** in `repositories/`, by copying or cloning it, and say so.
- **They give an address**, and the agent clones it into `repositories/<name>`. **If they contribute**, their fork is cloned as `origin` and the project's repository is added as `upstream`.
- **They ask to create it.** They are asked for the technology and it is created with the command of that technology they confirm, inside `repositories/<name>`, with `git init` if the command does not do it. **What the command leaves is the first commit**, on the integration branch, before any other branch: it belongs to the technology, not to Kitsune, and the branches need a base.

**If the person has the settings of a team** (a `settings.md` whoever maintains the project keeps in the documentation), they give them here: part 2 takes them and only checks that they fit the project.

**If the session is closed here**, the "NOW" says so, and the next one resumes it.

## 2. Configuring the project

**2.1 · Read the project**, each repository of `repositories/`: its configuration and dependency files, its README, its scripts, its CI and whatever fixes its versions. From there come the technology, the commands and what the project already declares.

**2.2 · What the project does not say is looked up in the official documentation of its technology.** Without network, ask without proposing.

**2.3 · Propose each setting and the person confirms it.** Nothing is written without their yes: **a command the agent assumes and nobody confirms is a command that fails on the first branch.**

| Setting | What it is |
|---|---|
| The repositories | Each folder of `repositories/`, with its type (`app`, `docs` or `other`), its integration branch and where it is cloned from |
| The documentation | A repository of type `docs`, or a folder inside the app |
| The Kitsune document | The one that explains how the project applies Kitsune: its domains |
| The twin branches | `yes` if the documentation goes apart and each branch has its twin, with the same name |
| The versions of Kitsune | Those its `kitsune.json` declares: the Base in `base`, the recommended form in the note of `interface` |
| The commands | Install, format, check the format, analyze, test, the architecture tests and, if it generates code, regenerate it ([method](method.md), §4, step 5) |
| Start to check | How it is compiled, how it is started in the background, where it is seen (a platform, a port) and how it is stopped completely ([method](method.md), §4.3) |
| The branch prefixes | What each branch name starts with |
| The project's language | **It is not a setting**: it is the `language` key of its `kitsune.json`, and it holds for the comments of the code, its documentation and git ([method](method.md), §1, *The languages*). It is read from there. If the project does not have a `kitsune.json` yet, the person is asked, and the "NOW" notes it down to write it there (2.6) |

**2.4 · They are written in `notebook/settings.md`**, from its template, and the notebook is committed.

**2.5 · The project's `AGENTS.md`, if the app does not have it**, from the [template](../agents-template.md) in the project's language (the one in the row above), because it lives in the repository, with what is already known; what is not, as a gap between `<` and `>`. Next to it, a `CLAUDE.md` with `@AGENTS.md` if the person uses Claude Code. **It is not committed**: the first branch completes them and commits them, like any other change.

**2.6 · If the project has no `kitsune.json`**, it does not apply Kitsune yet. It is not written in the setup: the "NOW" says it is the first thing. **A new project starts** with the [Base](../../spec/index.md) and its `kitsune.json` ([§8.5](../../spec/08-testing.md#85-the-map-of-interface)). **A project that already has code adopts it**, with [Adopting Kitsune](../../guides/adopting-kitsune.md). In both, if the project is in Dart, with Kitsune's tool, `kitsune_check_dart`. **If the project has screens**, the very first thing is to ask it whether its interface follows the recommended form, [Kitsune for screens](../../implementations/screens/kitsune-screens.md), or one of its own: the `kitsune-screens` *skill* does it.

**2.7 · The architecture tests.** If the project does not have them, say so. In Dart, Kitsune's tool is proposed; in another language, writing them in a branch ([§8.4](../../spec/08-testing.md#84-architecture-tests)).

**2.8 · The seal**, in `notebook/seal.json`, from its template, read from real git: each repository with its branch, its last commit and whether it is clean. **The indexes of 2.5 have no commit yet**, so their repository is not clean: the seal says so, and its note says it is them, until the first branch commits them.

**2.9 · Finish**: say what was done, which gaps are left and what comes first; write the "NOW" and **the log line of part 2**, and commit the notebook.

**Each part leaves its log line**, like any session that touches something ([method](method.md), §7): one line tells all the commits of its part. Without it, the review of the next session ([method](method.md), §0, step 3) takes those commits for a session that did not close.

## 3. Updating

"Update Kitsune with agents": bring the new version (`git pull` in the clone, or a new one) and repeat part 1.

| Replaced | Never touched |
|---|---|
| `kitsune/`: the method, the *skills* and the templates | The profile and the settings |
| The *skills* in each agent's folder | `CONTEXT.md`, the seal and what is in the notebook's folders |
| The indexes, if their template changed | The project's repositories |

Only what the update changed is committed in the notebook, with its log line. If the new version changes something in the settings, say so and propose it, as in part 2.

## 4. Adding a repository

"Add this repository": it is put in `repositories/` as before part 2, and part 2 is repeated only for it.
