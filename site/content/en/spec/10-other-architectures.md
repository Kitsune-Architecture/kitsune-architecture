---
source_hash: 2a8c31096c6b5d4f487d2a28b5a74ba50ba5eba60663efcb2667489f2921cc1c
title: "Kitsune compared with other architectures"
---
*Appendices · Appendix A*

# Kitsune compared to other architectures

Kitsune does not start from scratch: it takes ideas from well-known architectures and leaves others out on purpose. This appendix tells, for each one, how it works, what makes it good, where it falls short, and what Kitsune takes from it. At the end, a table translates Kitsune's names into the ones you may already know.

## 1. Layered architecture

**How it works.** It divides the application into stacked layers, usually presentation, business, and data. Each layer only calls the one below.

**Advantages.** It is easy to understand and to teach, and it separates what is seen from what is stored.

**Disadvantages.** The business depends on the data layer, so changing the database touches the business rules. And it does not say how to organize the inside of each layer: over time, each one becomes a huge folder.

**What Kitsune takes.** A few zones with a clear direction of dependency: configs/, core/, and interface/ (§4). But inside core/ the business does not depend on the data: the contracts live in rules/, and the concrete parts in uses/ and infra/.

## 2. MVC and MVVM

**How they work.** They are interface patterns. MVC separates the model (the data), the view (what is seen), and the controller (what responds to the person). MVVM replaces the controller with a view model, which prepares the state the view shows.

**Advantages.** They take the screen's logic out of the view, and the view stays simple and easy to change.

**Disadvantages.** They only organize the interface. The model tends to end up mixing business rules, data access, and network calls, and the controller or the view model grows until it does everything.

**What Kitsune takes.** The separation between the view and whoever coordinates it: it is the logic of interface/, which in a frontend also keeps the state (§4.4). But the business does not live in the interface: it is in core/, and the logic only reaches it through the consumers (R13).

## 3. Clean Architecture

**How it works.** It draws concentric circles: the entities in the center, the use cases around them, then the adapters, and outside the frameworks and the database. Its dependency rule says that code only points inward: the center knows no one.

**Advantages.** The business does not depend on the framework or the database, it is tested without them, and the technology can be changed without touching it.

**Disadvantages.** It says what depends on what, but not where each file goes or what it is called, so two teams that follow it end up with very different trees. And it asks for many pieces (interfaces, models, and converters in each layer) that weigh on a small project.

**What Kitsune takes.** The dependency rule: core/ does not know interface/ (R12), and the consumer depends on the contract, never on its implementation (R15). And it adds what Clean leaves open: where each piece lives and what it is called, in a way a test can check (§3, §6, and §8.4).

## 4. Hexagonal architecture

**How it works.** It is also called ports and adapters. The core of the application talks to the outside only through ports, which are interfaces. Adapters implement them: some bring into the core what comes from outside (a screen, an API), and others connect it with what it needs (the database, another service).

**Advantages.** The whole core can be tested by swapping the adapters for doubles, and each external technology stays enclosed in its adapter.

**Disadvantages.** One port for each external thing multiplies the interfaces, and its vocabulary (primary and secondary ports, driving and driven adapters) takes effort. It does not say how to organize the folders either.

**What Kitsune takes.** Service rules are ports: the contract the consumer uses and the service use implements. It leaves out the ports toward the infrastructure: uses/ depends directly on infra/, because infra/ is already the only piece that talks to the outside.

## 5. Domain-driven design (DDD)

**How it works.** More than a folder structure, it is a way of modeling. The code uses the language of the business, the system is split into contexts with clear boundaries, and each context has its entities, its value objects, and its rules.

**Advantages.** The code resembles the business, and the boundaries between contexts keep a change in one part from breaking another.

**Disadvantages.** It has many concepts (aggregates, repositories, domain events, bounded contexts…) and is hard to apply well. In a simple project, its ceremony does not pay off.

**What Kitsune takes.** The domain as the unit, the isolation between domains through reference by identifier, the bounded shared kernel (§5.10), and the pure business rules, which are the policies. It leaves out domain events.

## 6. Organization by feature

**How it works.** Instead of grouping by technical type (all the controllers together, all the models together), it groups by feature: everything about "tasks" in one folder, everything about "payments" in another. It is also known as *feature-first* or vertical slices.

**Advantages.** What changes together is together, and a new feature is a new folder.

**Disadvantages.** What is common to several features has no clear place, and each folder can end up organized its own way. If nothing prevents it, one feature uses the internal pieces of another.

**What Kitsune takes.** The Domain: each business topic has its container. But the domain lives inside each structure (core/rules/services/tasks/, core/uses/services/tasks/…), and not the other way around, so all the pieces of the same type are organized the same way. The barrels prevent using another one's internal pieces (§3).

## 7. CQRS and event-driven architecture

**How they work.** CQRS separates the operations that change data (commands) from those that read it (queries), sometimes with a different model for each. Event-driven architecture connects the parts by publishing facts ("a task was created") that other parts subscribe to.

**Advantages.** Reads and writes are optimized separately, and the parts are very decoupled: whoever publishes does not know who listens.

**Disadvantages.** More models and more infrastructure. With events, besides, the flow stops being visible in the code: to know what happens when a task is created you have to look for every subscriber, and failures show up late and far from their cause.

**What Kitsune takes.** From CQRS, a part: a read produces no persistent effects (R46), and another domain's data is read with a read model of its own (R44). But a single domain does not separate its write model from its read model. It leaves events out on purpose: it prefers explicit coordination, in the logic of interface/ or in a coordinating consumer (§5.8).

## 8. And what does Kitsune cost?

Kitsune also has disadvantages, and it is worth knowing them:

- **More files.** What comes from a source goes through its origin, its adapter, and its data rule, and each container has its barrel. In an app with three screens, it is more structure than needed.
- **Long names.** A name carries the full chain of its position (`reader_tasks_service_use`). More is written, in exchange for the name saying where the piece lives.
- **A learning curve.** You have to learn the container types, the elements, and their rules before writing with ease.

What it gives in return is exactly what the others lack: where each thing goes and what it is called is decided, it is the same in every project, and a test checks it.

## 9. In short

- **It adopts**: typed errors, the vocabulary of ports for service rules, the Result type as the universal return, isolation between contexts through reference by identifier, pure business rules separated from the use case, and the bounded shared kernel.
- **It leaves out, on purpose**: domain events and the event bus, because it prefers explicit coordination, in the logic of interface/ or in a coordinating consumer with a name of its own; and the infrastructure ports of the full hexagonal architecture, because it keeps the direct dependency of uses/ on infra/.
- **It formalizes only in part** the separation between commands and queries: a read produces no persistent effects (R46) and another domain's data is read with a read model of its own (R44), but a single domain does not separate its write model from its read model.

## 10. Table of equivalences

For those who already know those architectures, each Kitsune name and its closest equivalent:

| Kitsune | Known equivalent |
|---|---|
| rules/services/ | Ports (Hexagonal) or boundaries (Clean Architecture) |
| rules/data/ | Entities (Clean Architecture) or domain models |
| rules/responses/ | Result or Either, with a typed error taxonomy |
| uses/ (services, origins, adapters) | Application layer: use cases and mappers |
| infra/ | Infrastructure or secondary adapters |
| interface/ | Presentation or Delivery: primary adapters |
| consumer | Facade, Interactor, or Input port |
| injection | Composition root |
| The logic of interface/ | Application coordination and presentation state |
| ResponseRule\<T> | Result or Either |
| Continuous operation | Reactive streams or observable use cases |
| origin | Source-specific DTO |
| adapter | Mapper or anti-corruption layer |
| presenter | Output DTO or Presenter |
| Reference by identifier | Isolation between bounded contexts (DDD) |
| rules/policies/ | Domain services or specifications (DDD) |
| Coordinating consumer | Application service that orchestrates several use cases |
| Shared kernel | Shared kernel (DDD) |
| Read model | Read model (CQRS), applied between domains |
| Receipt | Witness type: a value that exists only if something happened before |
| Compensation | Compensating action of a saga |
| Failure key | Domain error code, translated in the presentation (i18n) |
