---
source_hash: f1ecbc9a8b0a64209a90de117b2f50ea63ae44a1dbbb6e56415487d927cdd21c
title: "AGENTS.md template"
version: "0.1"
spec: "3.0"
---
# `AGENTS.md` template

**The `AGENTS.md` of a project that follows Kitsune**, to copy to the root of its repository. It carries the norms of [Kitsune with agents](index.md) and leaves gaps, between `<` and `>`, for what changes from one project to another. What does not apply to the project is deleted: if it follows a recommended form, the lines of *If the project writes its form*; if it follows none, the line that links it.

**It is also needed with the [Kitsune agent](agent/index.md) installed**: the agent lives in each person's working folder, and the `AGENTS.md` in the repository, with the code, for whoever opens it. Its setup creates it from this template if the app does not have it.

**It is written in the team's language.** This template is in English, and the Spanish version of this page has it in Spanish. Agents understand both.

**For Claude Code**, next to it, a `CLAUDE.md` with a single line:

```text
@AGENTS.md
```

## 1. The template

```markdown
# AGENTS.md

<Project name> follows **Kitsune Architecture <version>** and **<the recommended form> <version>**.
Both are declared in `kitsune.json`: the Base in `base`, and the form in the note of `interface`.

## Before writing code

- **The specification**, in Markdown: <link to the version>. The rules, in a single file:
  <link to its `kitsune-rules.md`>. They are cited by their identifier (R41, §5.9).
- **Before touching `interface/`**, its map, in `kitsune.json`: what each container is, what it holds and
  what it is for. The form it follows, <the recommended form>: <link>.
- **How this project applies it**: <link to the project's document>, with its domains and what it
  declares.

## The norms

- **What the specification does not cover is an open case** (§1.4.1). The agent proposes a solution that
  contradicts no rule and asks <whoever maintains the project> before going on; the approved one is
  declared in `openCases` of `kitsune.json`, and sending it to Kitsune in an *issue* is recommended.
- **Before saying that Kitsune does not allow something, cite the rule.** If there is no rule, it is not a
  prohibition: it is an open case.
- **A table of what there is, is an inventory, not a rule.**
- **Business logic goes in a policy** (`core/rules/policies/`, R41), never in a data rule or in
  the interface.
- **No deviation**: no layer is invented, no barrel is skipped, no file is put where
  it is convenient and there is no "just this once".
- **If the code and the specification do not match, the specification rules.** The code that already exists
  is not the model to copy.
- **In the structure Kitsune rules**, also over the guides or the *skills* of a framework.

## The architecture tests

- `<command>` **before calling a piece of work done**. Work with one of these tests in red
  is not done.
- **The exceptions** are in `kitsune.json` (`exceptions`), each one with the work that
  will solve it. **They only shrink**: none is added to make the tests pass. If a fault does not fit in the
  work in progress, it is said and asked.
- **The shared kernel, the coordinating consumers and the atomic cases** are in `kitsune.json`,
  each entry with its reason. Adding one is a design decision: it is proposed and asked.
- **The map of `interface/`** is not changed to make the tests pass: changing it is changing the form
  of the project, and it is proposed and asked.

## If the project writes its form

- <Type of interface> does not follow a recommended form of Kitsune: **this project writes it**, in its
  map in `kitsune.json` and, if it deserves explaining, in <path of `kitsune-<type of interface>.md`>, like
  Kitsune for screens. It only covers what the Base leaves open: `interface/` outside its boundary
  with `core/`.
- **The agent proposes each part and <whoever maintains the project> approves it.** A container or a
  piece that is not in the form is asked, and the answer is written there.
- **When the project starts and when it ends, the agent reminds** that this form can be sent to the
  Kitsune repository (https://github.com/Kitsune-Architecture/kitsune-architecture) as a contribution,
  to be reviewed, tested and incorporated as the recommended form of <type of interface>.

## Commands

- Install: `<command>`
- Analyze: `<command>`
- Test: `<command>`
```


## 2. How it is filled in

| Gap | What goes there | In the example project |
|---|---|---|
| The versions | That of the Base and that of the recommended form, which the project declares and checks | 3.0 in `kitsune.json` (`base`), and Kitsune for screens 1.0 in the note of its `interface` |
| The specification | The page of that version on the site | 3.0 |
| The form | The recommended form it follows, with its version, or the path of the document the project writes if it follows none | Kitsune for screens 1.0 |
| The project's document | The one that explains how it applies Kitsune ([Adopting Kitsune](../guides/adopting-kitsune.md#12-a-single-source-of-truth)) | Its README and the comments in the code |
| The tests | The command that runs them, with Kitsune's tool among them | `flutter test test/architecture` |
