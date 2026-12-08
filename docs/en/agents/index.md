---
source_hash: 47ade9ebef5f53a1570115c24cc24db7e4d2eaae0bbadf357fbc83c176792561
title: "Kitsune with agents"
spec: "2.1"
---
# Kitsune with agents

**How to work on a Kitsune project with AI agents**: what they read, what is asked of them and how what they do is checked. **It is not normative**: it adds no rules to the [Base](../spec/index.md). What it says for an agent holds just as well for a person new to the team. The difference is that an agent does not ask unless it is told to ask, and it writes a lot of code very fast.

It complements [Adopting Kitsune](../guides/adopting-kitsune.md), which explains how Kitsune is brought into a project. To hand it to an agent, the [`AGENTS.md` template](agents-template.md).

## What an agent reads

**The specification, in Markdown, from its source.** Every page of this site has its Markdown next to it, at the same path and ending in `.md`. On top of that, the site generates three files meant for an agent:

| File | What it is |
|---|---|
| `llms.txt` | The index of all the documentation in Markdown, in both languages |
| `llms-full.txt` | The whole current specification, in English, in a single file |
| `kitsune-rules.md` | The rules of a version in a single file, next to that version (`/en/spec/kitsune-rules.md`), each one with a link to where it is defined |

**None of them is written by hand**: they are generated from the specification every time the site is published, and that is why they do not go stale. A summary of the rules that someone copies into an agent's instructions does go stale, as soon as a new version comes out.

**Before writing a screen, the implementation for its technology**: [Kitsune for Flutter](../implementations/flutter/kitsune-flutter.md), in a Flutter project. It says how the interface, the pieces and the names are laid out, which the Base leaves open.

**Rules are cited by their id** (R41, §5.9). An id never changes its number, in any version or in any language: a citation made today is still valid tomorrow.

## What is asked of it

They are the same norms anyone on the team has to follow. Written in its `AGENTS.md`, the agent reads them before starting:

1. **What the specification does not cover is asked: it is not decided.** If a case is not written down, the agent stops and asks whoever maintains the architecture, and **the question and its answer are written down** as an open case, in the project's document. An agent that decides on its own is right many times, but not always, and every decision that nobody writes down is repeated differently the next time.
2. **Before saying "Kitsune does not allow this", the rule is cited.** If there is no rule to cite, it is not a prohibition: it is an open case. An agent tends to take as a rule what is only habit.
3. **A table of what there is, is not a rule.** A list of what a folder holds today, for example `interface/shared/`, describes the project: it does not say what is allowed. An agent that reads it as a norm rejects what the specification does allow.
4. **Business logic goes in a policy**, in `core/rules/policies/` ([R41](../spec/07-rules.md#r41)), never in a data rule or in the interface. It is the most frequent mistake: a calculation fits anywhere, and without this norm written where the agent reads it, it ends up spread across the models.
5. **No deviations** ([Adopting Kitsune](../guides/adopting-kitsune.md#deviations-none)). No layer is invented, no barrel is skipped, no file is put where it is convenient and there is no "just this once".
6. **If the code and the specification do not match, the specification wins.** The code that already exists is not the model to copy. It may be on the list of exceptions, waiting for someone to fix it.

And before any decision, the [validation question](../spec/07-rules.md#76-cross-cutting-concerns): **is this element doing exactly what it should, and only that, in the place where it should?**

## The barrier: the architecture tests

**Instructions are not enough.** An agent can read every norm and still put an import where it does not belong, above all in a large change. Faults come in one at a time, each one reasonable in its context, and with nothing failing nobody sees them until there are many.

**What stops them is the [architecture tests](../spec/08-testing.md#84-architecture-tests)**, which run on every change:

- **The agent runs them before calling a piece of work finished**, and a piece of work with an architecture test in red is not finished.
- **The list of exceptions only shrinks.** An agent does not add an exception to make the tests pass. If a fault does not fit in the work in progress, it says so and asks: **declaring it is a decision for a person**, with the work that will resolve it written next to it.
- **The lists that grow** (the *shared kernel*, the coordinator consumers, the atomic cases) **carry each entry with its reason**. Adding one is a design decision, so the agent proposes it and asks before writing it.

The [example project](https://github.com/Kitsune-Architecture/kitsune_task_flow) has these tests in `test/architecture/`, and the [Flutter guide](../implementations/flutter/guide/08-the-tests.md) explains how they are made.

## A single source

**An agent's instructions point to the specification: they do not copy it.** If two texts say the same thing, at some point one of them stops saying it, and the agent does not know which one holds.

- **The Kitsune *skills*** (in `skills/`, in the [specification's repository](https://github.com/Kitsune-Architecture/kitsune-architecture/tree/main/skills)) are **one per technology**: `kitsune`, for the Base, and `kitsune-flutter`. **They only say where to read** and what to ask for. They are installed by copying their folder to where the agent looks for *skills*, for example `.claude/skills/` in Claude Code.
- **No *skills* or instructions from a framework that contradict Kitsune are installed.** A framework's guides teach its own way of organising code: loading data from the screen, for example, which breaks [R13](../spec/07-rules.md#r13). If the agent has both, at some point it picks the wrong one. If they are needed for another reason, the `AGENTS.md` says that **in the structure, Kitsune wins**.

## The project's `AGENTS.md`

`AGENTS.md`, at the root of the repository, is the file agents read when they start. Claude Code reads `CLAUDE.md`, which can hold a single line, `@AGENTS.md`, so that there is only one file to maintain.

**Short, and without copying the specification.** It says:

- **which version of Kitsune the project follows** and which implementation, with their links;
- **the norms** of this page;
- **where its lists are**: the exceptions, the pairs and the *shared kernel*, the table of domains and the open cases;
- **the commands** to analyse and test, with the architecture tests among them.

The [template](agents-template.md) has all of it, with gaps for what changes from one project to another.
