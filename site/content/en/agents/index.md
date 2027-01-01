---
source_hash: 723a40542b46fe6e612cb8b9e9bbdf7e4f244705ba123f57279916ed59a5436a
title: "Kitsune with agents 0.1"
version: "0.1"
spec: "3.0"
---
# Kitsune with agents 0.1

> **In alpha.** Kitsune with agents is still being tried out: it may change from one version to the next without a migration guide. What it takes to call it stable is said by [the agent](agent/index.md#15-to-leave-alpha).

**How to work on a Kitsune project with AI agents**: what they read, what is asked of them and how what they do is checked. **It is not normative**: it adds no rules to the [Base](../spec/index.md). What it says for an agent holds just as well for a person new to the team. The difference is that an agent does not ask unless it is told to ask, and it writes a lot of code very fast.

It complements [Adopting Kitsune in an existing project](../guides/adopting-kitsune.md), which explains how Kitsune is brought into a project that already has code. To hand it to an agent, the [`AGENTS.md` template](agents-template.md).

**This is Kitsune with agents 0.1**, written for [Base 3.0](../spec/index.md) and [Kitsune for screens 1.0](../implementations/screens/kitsune-screens.md). It has its own version, a single one for its pages, its method and its *skills*: it changes when what is asked of an agent changes, and each version says which versions it is written for. The *skills* say it too, in their header.

## 1. What is general and the agent

With agents there are three things, on two levels. **None replaces another**: they are used together.

| | What it is | Where it goes | For whom |
|---|---|---|---|
| **This page** | What holds for any agent and any technology: what it reads, what is asked of it, how it is checked | Nowhere: it is read | Everyone |
| [**The `AGENTS.md` template**](agents-template.md) | A project's `AGENTS.md`: where its documentation is and how it applies Kitsune | **In the project's repository**, with the code | Any agent or person who opens the repository, whether or not they have the agent installed |
| [**The Kitsune agent**](agent/index.md) | A complete way of working: its method, its *skills* and a setup the agent itself follows to prepare the working folder. Only text, without programs | **In each person's working folder**, outside the repository | Whoever installs it |

**The agent applies what this page says**, it does not change it, and **it is one for any technology**: what depends on the technology, the commands and how the app is started to check it, it finds out when it is installed in each project, and the person confirms it. **Without the agent**, you work with this page, the template and the *skills*.

## 2. What an agent reads

**The specification, in Markdown, from its source.** Every page of this site has its Markdown next to it, at the same path and ending in `.md`. On top of that, the site generates three files meant for an agent:

| File | What it is |
|---|---|
| `llms.txt` | The index of all the documentation in Markdown, in both languages |
| `llms-full.txt` | The whole current specification, in English, in a single file |
| `kitsune-rules.md` | The rules of a version in a single file, next to that version (`/en/spec/kitsune-rules.md`), each one with a link to where it is defined |

**None of them is written by hand**: they are generated from the specification every time the site is published, and that is why they do not go stale. A summary of the rules that someone copies into an agent's instructions does go stale, as soon as a new version comes out.

**Before touching `interface/`, its map.** The project's `kitsune.json` says what each container of `interface/` is, what it holds and what it is for ([§8.5](../spec/08-testing.md#85-the-map-of-interface)), and the tests check it against that map. **If it follows a recommended form**, like [Kitsune for screens](../implementations/screens/kitsune-screens.md), the note of its `interface` says so, and that form explains why the map is the way it is: the pieces, their levels and their names. How it applies in Flutter or in Jaspr is taught by the tutorial of each one, with its example. If the interface follows none, the project writes its own (below).

**Rules are cited by their identifier** (R41, §5.9), **in the version of the Base the project follows**. Inside a version, an identifier does not change its number, in any language. From one version to another a rule may change, and its migration guide says which ones: that is why the citation goes with the version the project declares.

## 3. What is asked of it

They are the same norms anyone on the team has to follow. Written in its `AGENTS.md`, the agent reads them before starting:

1. **What the specification does not cover is asked: it is not decided.** If a case is not written, the agent stops, proposes a solution and asks whoever maintains the project, and **the case and the approved solution are declared** as an open case, in `openCases` of its `kitsune.json` ([§1.4.1](../spec/01-introduction.md#141-a-case-the-base-does-not-cover)). An agent that decides on its own is right many times, but not always, and every decision that nobody writes down is repeated differently the next time.
2. **Before saying "Kitsune does not allow this", the rule is cited.** If there is no rule to cite, it is not a prohibition: it is an open case. An agent tends to take as a rule what is only habit.
3. **A table of what there is, is not a rule.** A list of what a container holds today, for example the one for what is global in `interface/`, describes the project: it does not say what is allowed. An agent that reads it as a norm rejects what the specification does allow.
4. **Business logic goes in a policy**, in `core/rules/policies/` ([R41](../spec/07-rules.md#r41)), never in a data rule or in the interface. It is the most frequent mistake: a calculation fits anywhere, and without this norm written where the agent reads it, it ends up spread across the models.
5. **No deviation** ([Adopting Kitsune](../guides/adopting-kitsune.md#6-deviations-none)). No layer is invented, no barrel is skipped, no file is put where it is convenient and there is no "just this once".
6. **If the code and the specification don't match, the specification rules.** The code that already exists is not the model to copy. It may be in the exceptions of its `kitsune.json`, waiting for someone to fix it.

And before any decision, the [validation question](../spec/07-rules.md#76-cross-cutting-concerns): **is this element doing exactly what it should, and only that, in the place where it should?**

## 4. The barrier: the architecture tests

**Instructions are not enough.** An agent can read every norm and still put an import where it does not belong, above all in a large change. Faults come in one at a time, each one reasonable in its context, and with nothing failing nobody sees them until there are many.

**What stops them is the [architecture tests](../spec/08-testing.md#84-architecture-tests)**, which run on every change. In Dart, Kitsune's tool, `kitsune_check_dart`, checks the Base by reading the code, with the map and the lists of `kitsune.json`:

- **The agent runs them before calling a piece of work finished**, and a piece of work with an architecture test in red is not finished.
- **The exceptions only shrink.** An agent does not add an exception to make the tests pass. If a fault does not fit in the work in progress, it says so and asks: **declaring it is a decision for a person**, with the work that will resolve it written next to it.
- **The lists that grow** (the *shared kernel*, the coordinating consumers, the atomic cases) **carry each entry with its reason**. Adding one is a design decision, so the agent proposes it and asks before writing it.
- **The map of `interface/` is not changed to make the tests pass.** Changing it is changing the form of the project: the agent proposes it and asks. That is why the tool only learns the map when it is asked to (`learn`), and does not do it behind anyone's back.

The [example project](https://github.com/Kitsune-Architecture/kitsune_task_flow) has these tests in `test/architecture/`: one that runs the tool, and those Kitsune for screens recommends. The [Flutter tutorial](../tutorials/flutter/kitsune-task-flow/08-the-tests.md) explains how they are made.

## 5. A single source

**An agent's instructions point to the specification: they do not copy it.** If two texts say the same thing, at some point one of them stops saying it, and the agent does not know which one holds.

- **The *skills* of Kitsune** are three, **none per technology**: `kitsune`, for the Base; `kitsune-screens`, for the recommended form of interfaces with screens; and `kitsune-setup`, the setup of the [agent](agent/index.md). **They only say where to read** and what to ask for. They come in the open format *Agent Skills*, a folder with its `SKILL.md`. They are on this site, each one in its folder (`/skills/kitsune/SKILL.md`), all together in `/downloads/kitsune-skills.zip`, and in the [agent's repository](https://github.com/Kitsune-Architecture/kitsune-agents). They are installed by copying their folder to where the agent looks for *skills* (`.claude/skills/` in Claude Code, `.opencode/skills/` in OpenCode, `.agents/skills/` in others), or with a *skills* installer.
- **No *skills* or instructions from a framework that contradict Kitsune are installed.** A framework's guides teach its own way of organising code: loading data from the screen, for example, which breaks [R13](../spec/07-rules.md#r13). If the agent has both, at some point it picks the wrong one. If they are needed for another reason, the `AGENTS.md` says that **in the structure, Kitsune wins**.

## 6. If its interface does not follow a recommended form

**The whole Base holds in any technology.** Inside `interface/` it only fixes the border with `core/` ([§4.4.1](../spec/04-structure.md#441-the-border-with-core)): the consumers are the door, the injections live in `injections/` and there is no business logic in `interface/`. **The rest is the project's** ([§4.4.2](../spec/04-structure.md#442-the-rest-is-the-projects)), which writes its form in its map. Today Kitsune recommends a form for interfaces with screens, in any technology: [Kitsune for screens](../implementations/screens/index.md). For another type of interface (a server, a command line), or if it does not follow that one, **the project writes its own**:

- **In its map**, `kitsune.json` ([§8.5](../spec/08-testing.md#85-the-map-of-interface)): each container of `interface/`, what it holds and what it is for. The tests check `interface/` against it.
- **If the form deserves an explanation** (its pieces, its levels, what each one is called), **in a document** like [Kitsune for screens](../implementations/screens/kitsune-screens.md), `kitsune-<type of interface>.md`. It cites the rules of the Base by their number, never repeats them in its own words, and does not change them.
- **The agent proposes it, but does not decide it.** Each part is approved by whoever maintains the project.
- **The form grows with the project.** When a container or a piece appears that is not in it, the agent asks, and the answer is written in the map and, if there is one, in the document.

**And it can be shared.** The agent reminds the person of it **when the project starts and when it ends**: that form, with its map and its document, can be sent to the [Kitsune repository](https://github.com/Kitsune-Architecture/kitsune-architecture) as a contribution ([how](../../../../CONTRIBUTING.md)). Whoever maintains Kitsune reviews it, tries it in a project and, if it works, takes it in as the recommended form of that type of interface, with its first version. That way the experience of one project serves the next ones.

## 7. The project's `AGENTS.md`

`AGENTS.md`, at the root of the repository, is the file agents read when they start. Claude Code reads `CLAUDE.md`, which can hold a single line, `@AGENTS.md`, so that there is only one file to maintain.

**Short, and without copying the specification.** It says:

- **which version of Kitsune the project follows** and which recommended form, with its version and its links, or where it writes its own if it follows none. Its `kitsune.json` declares it: the Base in `base`, and the form in the note of `interface`;
- **the norms** of this page;
- **where its lists are**: the map, the exceptions, the pairs, the *shared kernel* and the open cases, all in `kitsune.json`; and the table of domains, in the project's document;
- **the commands** to analyse and test, with the architecture tests among them.

The [template](agents-template.md) has all of it, with gaps for what changes from one project to another.
