---
title: "Adopting Kitsune"
spec: "2.1"
source_hash: ed84412a6a95228c5f6fb4dd27167d5d89d0d5ab054039e65563872c0aa44f58
---
# Adopting Kitsune

**How Kitsune is brought into a project and how it is kept there**: what the [Base](../spec/index.md) leaves to the team to decide, and what is worth doing when something does not fit. **It is not normative**: it adds no rules, and where it cites one, the rule is in the Base. It is what worked in real projects, written so the next one does not have to find it out.

## A single source of truth

**The specification is not copied into the project.** A summary of an external specification goes stale as soon as a new version comes out, and the team ends up reading as true something that stopped being so. If someone needs to know what a container is or how a barrel works, they go to the Base.

**What the project does write is how it applies it**, in a short document of its own:

- **the version of Kitsune it adopts**, and since when;
- **its domains** and **the distribution of its `interface/`**, which are what the Base leaves to the team;
- **what it declares**: the *shared kernel*, the coordinating consumers, the atomic cases;
- **the open cases** waiting for an answer from the specification.

**When in doubt about structure, look at the example project first** —[`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow), with [its guide](../implementations/flutter/guide/index.md)—: it is small, complete, and its comments explain why each file lives where it lives. It resolves more doubts than any explanation.

## The version it adopts

**The project says which version of Kitsune it follows**, in a place that can be checked: the example declares it in its `pubspec.yaml` (`kitsune: spec: "2.1"`) and a test watches that its README says the same.

**Moving to a new version is not automatic.** Its migration guide is read —the one [from 2.0 to 2.1](../migration/v2.0-to-v2.1.md), for example—, it is decided as a team, the decision is written down and it is done in a work of its own. Until then, the declared version rules.

## The domains

> **Base**: [the Domain](../spec/03-containers.md#domain) and [types shared between domains](../spec/05-data-flow.md#510-types-shared-between-domains).

Domains are **the only level the team defines freely**, and the only one with business meaning. They repeat in each Structure: a `tasks` domain appears in `core/rules/data/tasks/`, in `core/rules/services/tasks/`, in `core/uses/adapters/tasks/`, and so on.

### What a domain is

**Something is a domain if it has a life cycle of its own** —it is created, changes and disappears on its own— **and contracts of its own**. The most reliable hint is usually in the product's specification: what is already described apart, with its own rules, is usually a domain.

**Names go in English and in plural**, as in the example (`projects/`, `tasks/`). The interface speaks the product's language; the code does not.

### What is not a domain

**Not everything that has a name in the product is a domain.** Creating one without state of its own is inventing structure where there is none:

- **A derived service without data of its own** —an index computed on opening, statistics that come from another record, the links that are inside a text— **lives in the domain of what it queries**.
- **A frame of the interface** —a side bar, a panel— is not a domain: it is interface. **What that frame remembers** —which groups are collapsed— is session state, and lives in the domain that keeps it.
- **The presentation of other domains' events**, like notifications that show what happened elsewhere, is not one either.

### The table of domains

**The project's document carries a table with its domains**, what each one groups and why it is separate:

| Domain | What it groups | Notes |
|---|---|---|
| `projects` | Creating, opening and deleting a project | |
| `tasks` | The to-dos of a project | Refers to the project by id |

**The table is kept with the code**: a new domain enters it **in the same change** that creates it. A domain that exists in `core/` and not in the table is a domain nobody knows the owner of. And **it is announced before creating one**: creating a domain edits its parent's barrel, and that is where two works at the same time collide.

### Granularity decisions

**The decisions that were hard are written down, with their reason**, so that nobody redoes them from scratch. Two criteria usually decide them:

- **What is too coupled to be separated goes whole**, even if it is big. If it grows, it is subdivided **inside**, with sub-domains or Name containers, not split into sibling domains.
- **What is truly distinct goes separately**, even if the domains turn out small. Referencing by id makes that cheap: many small domains do not turn into a graph of dependencies.

## Folders are not created empty

**A folder is born when there is something to put in it.** The fixed containers of `core/` exist from the start because the Base fixes them; everything else —a domain, `components/` in a screen, a new folder in `shared/`— appears with its first file. An empty folder "just in case" is structure without content.

## A simulated source

Often the real source of a domain —an online service, a third-party API— arrives late, and the interface cannot wait for it. **A simulated source lets `core/` connect to the interface from the start**, if it is modelled well:

- **It lives in `infra/`**, like the real one (`infra/memory/`), not higher.
- **It returns the raw data with the shape of the final source**: the JSON as the API will give it, not a convenient shape. **A test pins that raw shape.**
- **The services are subdivided by source**, with a Name container (`uses/services/<domain>/memory/`), like the `reader/`–`writer/` example of [naming](../spec/06-naming.md#examples-of-construction-by-position).

So **on the day of the change**, `infra/http/` appears next to it, with its service in `uses/services/<domain>/http/`, and only those folders and one line of each injection are touched. **If an origin, an adapter or a data rule had to be touched, the simulation would have been modelled backwards.**

## The *shared kernel* in practice

> **Base**: [types shared between domains](../spec/05-data-flow.md#510-types-shared-between-domains).

There are rules that several domains use **and that are the same for all of them**: comparing two lists, the stored form of a date, how an identifier is minted, the deadline of a trash bin. If they lived inside one of their users, the others would depend on it for no reason.

- **The kernel is a declaration, not a folder.** Each concept remains its own domain and is declared common in the project's list —in the example, `kernelArchitecture`, in `test/architecture/pairs_architecture.dart`—, **each one with its reason**. The architecture tests apply it.
- **It enters in the same change as the code.** If the project's document has a table of the kernel, the tests' list is the source of truth and the table summarizes it: **a domain that enters one enters the other at the same time**.
- **The admission criteria are not relaxed**: no state, no identity of its own, identical for all its users and knowing no domain that is not in the kernel. A kernel that admits anything is the catch-all that was meant to be avoided.

## Deviations: none

**A Kitsune project follows the specification as it is.** The architecture is not adapted to the project's convenience. It is not a matter of style: an architecture that bends every time it gets in the way stops being an architecture and becomes a habit, and after a year nobody knows which rule still stands.

**If something does not fit, the order is this:**

1. **Check that the specification does not already cover it.** It almost always does, and what looked like a gap was not knowing the Base.
2. **Rethink the design** so that it fits. Kitsune does not depend on the language or the framework; if something does not fit, the problem is most likely in how the piece was conceived.
3. **Propose it upstream**, with the *Spec change* template ([how to contribute](../../../CONTRIBUTING.md)), if it really is a gap in the specification and not a particular case of the project.

**What is not a way out**: inventing a layer, skipping a barrel, putting a file where it is convenient or opening an exception "just this once".

**Defining the domains and the sub-layers of `interface/` is not deviating**: the specification leaves those levels to the team, and filling them in is complying with it. What does not fit is inventing levels the specification does not provide for.

## When the specification and the code do not match

1. **If the code departs for no reason, the code is fixed.**
2. **If the fault does not fit in the current work**, it is declared: it enters the list of exceptions of the architecture tests, file by file, **with the work that will solve it written next to it** ([§8.4](../spec/08-testing.md#84-architecture-tests)). The list can only shrink.
3. **If the specification is ambiguous or does not cover the case**, it is not solved by one's own judgment: whoever maintains the architecture is asked, the case is opened upstream and noted in the project's document as an **open case**, with its link, until it is resolved.

**And before saying "Kitsune does not allow this", the rule is cited.** If there is no rule to cite, it is not a prohibition: it is an open case.

## Adopting with existing code

An existing project is not moved to Kitsune all at once, but **not "little by little", without more, either**: a list that waits for someone to touch each file does not move.

1. **First, the architecture tests.** The rules of the Base and of the implementation for its technology are written, and run on the code as it is.
2. **What fails enters the list of exceptions**, each entry with the work that will solve it. The tests pass green **with the list full**, and from that moment **it cannot grow**: a new fault turns them red.
3. **The list has its own work that empties it**, split into blocks. In between, each work that touches a part can take out its own, and **what is new is born compliant**.
4. **When a rule runs out of exceptions, it stops admitting them**: its test starts failing on any fault, with no list.

The same goes for a new rule that comes with a version of Kitsune: it is born with the list of what does not comply with it yet, and with the work that empties it.
