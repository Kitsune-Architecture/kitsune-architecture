---
source_hash: 6af061706153214780db27d7f3ad5461ebf4e2893c2fe6292c6378fbd7cc304e
title: "1. Introduction"
---
# 1. Introduction

## 1.1 The problem Kitsune solves

Every software project starts organized. In the first weeks the code is clear, the folders make sense, and the team knows where everything is. But as the project grows with new domains, more developers, and more requirements, that order erodes.

Without firm structural rules, projects drift toward the same old problems:

- Business logic mixed with presentation logic.
- Cross-dependencies between parts of the system that should be independent.
- Folders and files created where convenient, not where they belong.
- Different conventions among developers on the same team.
- Costly refactors every time the system needs to scale.

The result is a system that works but that no one can maintain with confidence. Every change becomes risky, every new member needs weeks to get oriented, and scaling becomes a synonym for disorder.

Kitsune was born to solve exactly this problem. It is not a partial answer or a set of suggestions: it is a structural architecture that establishes clear organizational rules from the first commit, ensuring that the system can grow without losing coherence.

## 1.2 What Kitsune is

Kitsune is a structural organization architecture for software projects. Its purpose is to define precisely where each element of the system lives, what responsibility it has, and how it relates to the others, independently of the language, framework, or technology used.

In Kitsune, everything is a container: the layers of the system are containers, the sub-layers are containers, the internal structures are containers, the domains are containers. What varies between them is not the nature of the concept but its type, its position in the hierarchy, and the rules that govern them.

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

Flexibility exists, but it is bounded. Kitsune allows extending the structure, adding domain containers, subdividing containers that grow, and adapting the interface layer to the context, but always within the limits the architecture defines explicitly. No extension may break the hierarchy or the fundamental rules.

This obligation is not arbitrary rigidity. It is the guarantee that Kitsune keeps its promise: a system that can grow for years without losing its structural order, where any developer, no matter when they join the project, can get oriented quickly and contribute with confidence.
