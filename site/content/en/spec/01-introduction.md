---
source_hash: 9bc98a1d51c2768075ed05dd58eb161f68e74401d6e43aa66de386494a9c724f
title: "1. Introduction"
---
# 1. Introduction

## 1.1 The problem Kitsune solves

Every software project starts organized. In the first weeks the code is clear, the folders make sense, and the team knows where everything is. But as the project grows with new domains, more developers, artificial intelligence agents that also write code, and more requirements, that order erodes.

Without firm structural rules, projects drift toward the same old problems:

- Business logic mixed with presentation logic.
- Cross-dependencies between parts of the system that should be independent.
- Folders and files created where convenient, not where they belong.
- Different conventions among developers on the same team.
- Artificial intelligence agents that do not know where each thing goes: they copy the mess they find or invent their own organization.
- Costly refactors every time the system needs to scale.

The result is a system that works but that no one can maintain with confidence. Every change becomes risky, every new member needs weeks to find their way around, every agent guesses, and scaling becomes a synonym of making a mess.

Kitsune was born to solve exactly this problem. It is not a partial answer or a set of suggestions: it is a structural architecture that establishes clear organizational rules from the first commit, ensuring that the system can grow without losing coherence.

Those rules serve people as much as artificial intelligence agents. An agent needs the same as a developer who has just arrived, but it has nobody to ask: explicit rules it can read and check. In Kitsune the position of an element determines its name and its place, and every rule can be checked (§1.4): the agent does not guess where something goes, and a test tells it when it got it wrong.

## 1.2 What Kitsune is

Kitsune is a structural organization architecture for software projects. Its purpose is to define precisely where each element of the system lives, what responsibility it has, and how it relates to the others, independently of the language, framework, or technology used.

In Kitsune, everything is a container: the layers of the system, the structures and the domains are folders that follow the same rules. There are two types, the named container and the generic one, and a fixed form that every project shares.

This conceptual uniformity is one of Kitsune's strengths: once you understand what a container is and how it works, you understand the whole architecture.

> [!NOTE]
>
> Kitsune is not a framework. It does not dictate how to execute the code.
>
> Kitsune is not a library. It provides no utilities or technical abstractions.
>
> Kitsune is not a template. It is not a starting point that is modified at will.
>
> Kitsune is a structural architecture: it defines how a software project is organized
>
> so that it is coherent, scalable, and maintainable from the first day to the last.

Kitsune applies identically to backend and frontend projects. The system core, the business logic, the contracts, the implementations, is exactly the same in both cases. Only the interface layer varies to adapt to the type of project.

## 1.3 The structure is mandatory

Kitsune is not a set of recommendations or an optional style guide. It is an architecture with mandatory rules. Every project that adopts Kitsune must fully comply with its container structure, its naming conventions, and the rules that govern the relationships between containers.

Flexibility exists, but it is bounded. Kitsune allows extending the structure, adding domain containers, subdividing containers that grow, and adapting the interface layer to the context, but always within the limits the architecture defines explicitly. No extension can break the fixed form or the fundamental rules.

This obligation is not arbitrary rigidity. It is the guarantee that Kitsune keeps its promise: a system that can grow for years without losing its structural order, where any developer or artificial intelligence agent, no matter when they join the project, can find their way quickly and contribute with confidence.

## 1.4 How the Base changes

**The Base is the norm of every Kitsune project, and it is stable.** For it to be so:

- **A published version is frozen.** It does not change: a mistake found in it is fixed in the next version.
- **Recommended forms start from the Base and do not change it.** A recommended form (for example, Kitsune for screens) **cites the rules of the Base by their number and never repeats them in its own words**: so, when the Base changes version, no old copy is left anywhere. If it finds something the Base does not cover, it solves it in its own text, as an open case, and notes it down for the next version of the Base.
- **What the Base fixes can be checked without knowing the technology.** Each rule says what is separated, what is protected and who sees what. The architecture tests translate it into what is seen in each language (§8.4). A rule that cannot be checked that way is badly written.

### 1.4.1 A case the Base does not cover

A case covered by no rule of the Base nor by the recommended form the project follows is an **open case**. **It is not an exception**: the list of exceptions is for the code that breaks a rule (§8.4). It is handled like this:

1. **Check that no rule covers it.** If one does, it is applied.
2. **The project solves it**, without contradicting any rule, and declares it in `openCases`, in its `kitsune.json` (§8.5): the case, the solution and its reason. Whoever maintains the project approves the solution.
3. **Sending it to Kitsune is recommended**, with an *issue* in [its repository](https://github.com/Kitsune-Architecture/kitsune-architecture) that tells the case and the solution ([how to contribute](../../../../CONTRIBUTING.md)). Whoever wants to propose the text adds a *pull request* linked to that *issue*. The tests remind you of the cases not sent, and do not fail because of them.
4. **It is closed when Kitsune publishes the solution**, or answers with the rule that already covered it. The project applies it and deletes the entry; whoever maintains the project approves it first, knowing what changes in its code. **What the version the project follows covers is no longer an open case**: if the code does not comply, it is a fault (§8.4).

The CHANGELOG of each version of Kitsune says which open cases it covers, with the link to their *issue*.
