---
source_hash: 29a2dfcb39673b1a028c850dac7d4fb0e517dc1da754490e3037ba4fed46325a
title: "2. Architecture Principles"
---
# 2. Architecture Principles

Kitsune's principles are not arbitrary rules. They are the conceptual foundation behind every structural decision in the architecture. Understanding them makes it possible to make better decisions when the architecture does not dictate exactly what to do, and helps detect when a solution, even if it works, breaks the spirit of Kitsune.

These principles are organized into three groups: those of responsibility and contract, which define how each element of the system must behave; the structural ones specific to Kitsune, which define how the system is organized and encapsulated; and the operational ones, which ensure the system evolves without losing its order.

## 2.1 Responsibility and contract principles

Kitsune adopts the SOLID principles not as a class-design guide, but as structural rules applied at all levels of the system: containers, layers, services, and contracts.

### 2.1.1 Single responsibility: SRP

Every container, file, and class in Kitsune has a single, clearly defined responsibility. A service does the work its contract declares: one task, or several tasks of its domain; the project decides whether to split it, and splitting it is creating another service with its contract (§2.3.1). A policy only decides. An adapter only transforms data. A consumer only encapsulates the use flow of a service, or coordinates several without deciding (§2.3). A barrel is only the door of its container.

Mixing responsibilities is one of the most serious mistakes in Kitsune because it breaks the predictability of the system: if an element does more than one thing, it is no longer possible to know with certainty what impact modifying it has.

### 2.1.2 Open/closed: OCP

The system is designed to be extended through new containers, domains, and implementations, without needing to modify what already exists. Adding a new domain does not require touching the existing contracts. Adding a new implementation of a service does not require modifying the consumer that uses it.

In Kitsune this is achieved because the contracts live in rules/ and the implementations in uses/. Changing an implementation does not affect the contract; adding an alternative implementation does not affect the others.

### 2.1.3 Substitution: LSP

Any concrete implementation of a service rule can be replaced by an equivalent one without affecting the behavior of the system, as long as it respects the defined contract. The consumer neither knows nor cares which concrete implementation it is using, it only knows the contract.

### 2.1.4 Interface segregation: ISP

Contracts in Kitsune are small, specific, and coherent with a single responsibility. Each service rule exposes only the operations that belong to it, without dragging in unnecessary dependencies.

### 2.1.5 Dependency inversion: DIP

In Kitsune, nobody depends on a concrete implementation. The interface layer depends on the contracts defined in rules/, not on the implementations of uses/: only injections/, where they are chosen, knows those (R14). Consumers depend on service rules, not on service uses.

The direction of dependencies in Kitsune is interface → core, always. Never the other way around. Inside core/, the direction is uses/ → rules/ and uses/ → infra/.

| Principle | How it applies in Kitsune |
|---|---|
| SRP | Each container, file, and class has a single responsibility. |
| OCP | It is extended by adding new containers and implementations. The existing contracts are not modified. |
| LSP | Any service use can be replaced by another that fulfills the same service rule without affecting the consumer. |
| ISP | The service rules are small and specific. They only expose the operations that belong to them. |
| DIP | interface depends on rules/; on uses/, only injections/ does (R14). The direction is interface → core, and inside core/, uses/ → rules/ and uses/ → infra/. |

## 2.2 Structural principles specific to Kitsune

Beyond SOLID, Kitsune defines its own principles that emerge from its nature as a structural architecture.

### 2.2.1 Everything is a container

In Kitsune there are no distinct structural categories for layers, modules, domain folders, or internal folders. Everything is a container, and there are only two types: the named container, which is every folder that is not `container/`, and the generic one, `container/`, which ends the organization. All named containers follow the same rules.

### 2.2.2 Fixed form, free nesting

Kitsune separates what is the same in every project from what each project decides.

**What is fixed** is the same in every Kitsune project (§3.4, R1):

- **The three layers**: `configs/`, `core/` and `interface/`.
- **The three containers of `core/`**: `rules/`, `uses/` and `infra/`.
- **The structures of `rules/`** (`consumers/`, `data/`, `policies/`, `responses/` and `services/`) **and those of `uses/`** (`adapters/`, `origins/` and `services/`).
- **In `interface/`, a single `injections/` container**, where the communication with `core/` is created. It is global to the whole layer, so it lives at the global level: directly in `interface/` or in its container for what is global, like `shared/`.

Besides, in `core/` and in `configs/`, the domains hang from each structure: named containers that group what they name (R2).

**What is free** is decided by the project: the structures of `infra/` and of `configs/`, which domains exist and how deep they nest, and the whole form of `interface/` outside `injections/` (R3). What is free does not have fewer rules: it follows the same rules of containers, barrels and names as what is fixed.

### 2.2.3 Encapsulation by barrel file

Every container in Kitsune, except the generic ones, has a barrel that acts as the only authorized access point to its content. Every named container always has one, no matter how many children it has. Nothing that lives inside a container can be imported directly from outside without going through its barrel.

### 2.2.4 High cohesion, low coupling

Each container groups only elements related to its purpose. Containers relate to each other only through their barrels, which keeps the coupling controlled and explicit.

### 2.2.5 Separation of concerns

Presentation, business and infrastructure live apart by design, each one in its place of the fixed form:

- **Presentation lives in the `interface/` layer**: it talks to whoever uses the system, asks `core/` for what it needs and shows or delivers what it receives. **It never implements business logic or makes business decisions**: that belongs to `core/`.
- **Business and infrastructure both live in the `core/` layer, but in different containers**:
  - **business, in `rules/`**: the contracts, the data of the domain and the pure rules (policies), without knowing any technology;
  - **infrastructure, in `infra/`**: the access to the database, the network or any external resource, without knowing any element of the business (R16);
  - **between the two, `uses/`**: the services that carry out each operation of the business, fulfilling the contracts of `rules/` with what `infra/` gives, and the origins and adapters that convert what comes from outside. It is the only one of the three that knows both sides: `uses/` → `rules/` and `uses/` → `infra/` (§2.1).

This separation is a direct consequence of the fixed form Kitsune imposes: it does not depend on each developer remembering it, because each thing has a container it does not share with the others.

### 2.2.6 The adapter is agnostic upward

Kitsune's technological agnosticism is guaranteed from the adapter boundary upward: the data rules and all the logic in rules/ never know the framework. The elements at the boundary with the outside, that is the origins, may couple to the concrete source they read, including a type specific to a technology. The adapter is the firewall that produces the agnostic domain model. This principle is developed in Chapter 5.

## 2.3 Fixed-structure principles

Two central elements of Kitsune have a structure that is a fixed standard, independent of the technology. This is what makes a Kitsune project look the same regardless of the framework underneath.

### 2.3.1 Fixed structure of the service use

The structure of the service use is a fixed standard, independent of the technology. It never changes to accommodate the framework. The only thing that varies by technology is the internal implementation of its methods.

Every service use looks the same: it implements its service rule, holds as fields the infrastructures it needs, each method returns ResponseRule\<T>, the capture and translation of errors happens at its boundary, and the mapping from the external data is done with origin and adapter. Whether there is a database, an API, or any other technology behind it, the outer form of the service use is identical.

- **One contract, one or several implementations.** Every service use implements a service rule, and only one; every service rule has at least one service use, and can have several, one for each implementation (§2.1.2, §2.1.3, R33). The consumer does not know which one it receives.
- **What is public is the contract.** A service use has no public operation that is not in its service rule, nor a field read or changed from outside (R33): what is outside the contract can only be used by whoever knows the implementation (R15). Its file has nothing else public.
- **A private type can help it**, in its same file (§6.3.2). It is not used outside it, it does not carry the suffix of an element, it does not touch a resource (R51) nor create the universal response (R29), and what decides the business belongs to a policy (R41). **It does a single thing**: from outside it, at most one operation of its own is called, even if it is private, and the service creates it where it uses it and does not keep it. One that chooses among several jobs depending on what it receives does several things. **If it does more than one, it is a service, with its contract.** A private function can also help it.
- **There is nothing else in `uses/services/`**, not even what adds operations to a type from outside it (in Dart, an extension or a *mixin*): over raw data, it belongs to the adapter; over a data rule, to itself or to a policy; over the service itself, it is a private method of its own.
- **With several, each one carries in front what sets it apart**: `PrimaryTasksServiceUse` and `BackupTasksServiceUse` both implement `TasksServiceRule`, and neither is called `TasksServiceUse`. That name, the chain of its rule with nothing in front, belongs to a service with a single implementation (§6.3.2).
- **One task or several.** A service can do a single task or several tasks of its domain: the project decides. With a single service, the domain has `DocumentsServiceRule` and `DocumentsServiceUse`. If it is split, each service has its contract and its implementation, and carries in front what it does: `FetchDocumentsServiceRule` and `FetchDocumentsServiceUse`, in the container of the domain.
- **Its operations are its methods**, and it is in them that the parameters come in: the data of the task, and what only another service can give.
- **It receives nothing when it is created** (R52). What it can do by itself it does inside: it takes its infra/, its origins, adapters and policies itself, and reads its configuration from **configs/**. It is the implementation with its technology, and that is why it knows what it is put together with.
- **It never receives another service.** If it needs what another one gives, a coordinating consumer asks that service for it and passes it as a parameter of a method (§2.3.2).

### 2.3.2 Fixed structure of the consumer: one element, two types

The consumer is a fixed standard, independent of the technology, and it is the stable border between **interface/** and **core/**: it groups the methods **interface/** can invoke and delegates to the services. **It is a single element, and it has two types:**

- **The one-to-one consumer**, that of one service: it receives the service use of a single service rule and delegates each method to it. **It exists if interface/ uses it**: if a service is only used through a coordinator, it has no one-to-one consumer.
- **The coordinating consumer**, for **a use case that needs several services**, of its domain or of others (§5.8.1, question 3): it receives the service uses of several service rules, asks one for what it needs and passes it as a parameter to the method of the next, until it gives a single response.

**What both have in common, because they are the same element:**

- **They live in the same place**: in `core/rules/consumers/`, in the container of the domain that owns the operation. **There is no structure or container apart for the coordinators.** They are concrete classes, not abstract contracts: there are no consumers in **uses/**.
- **They are created the same way**: an injection of **interface/** instantiates the consumer with the service uses it receives, one or several (R14). Nothing else instantiates it.
- **They receive service uses, and only through an injection**: they ask for the service rule, which is the abstract contract, and the injection gives them the service use that implements it (§5.2.1). They never instantiate a service on their own or receive any other dependency.
- **interface/ uses them the same way**: both are classes of **rules/**, and they answer with the universal response (R19).
- **They make no business decisions**: the rules stay in the services and the policies. Its structure never changes because of the framework either.

**What changes is only what the coordinator adds by joining several services**, and that is why it is recognized without opening it:

| | One-to-one | Coordinator |
|---|---|---|
| **What it receives** | The service use of one service rule | The service uses of several, of its domain or of others |
| **Its name** | That of its service: `ProjectsConsumerRule`, or `FetchDocumentsConsumerRule` if the domain is split | Its use case and its domain: `RemovalProjectsConsumerRule`, by the same positional rule as the data rules and the policies |
| **How it names what it receives** | `service` | Each one by its service: `projects`, `backups` |
| **What it does** | Delegates each method to its service | Decides the order of the calls and, if a step fails, whether it stops or goes on (§5.8.2) |
| **Whether it needs permission** | No | With services of other domains, only in declared pairs and without cycles (§8.4); inside its domain, no |
| **The receipt** | It does not expose it | It is the only one that can expose it (R48) |

**Neither of them creates a response** (R29): the one-to-one returns its service's, and the coordinator carries the ones it receives, with the two operations of the universal response, `andThen` and `map` (§5.2.7). What it does when a step fails is said in §5.8.2.

**Services still do not know each other**: no service creates, imports, or calls another. The coordination is done one floor up, in the consumer, in plain sight and with a name of its own (R49).

> [!NOTE]
>
> **The two fixed standards**
>
> Service use  → implements a single rule, takes its infra itself and receives nothing when created,
>
> returns ResponseRule\<T>, catches errors at its boundary, maps with origin and adapter.
>
> Consumer     → a single element, of two types, in the same place and created the same way by an injection:
>
> one-to-one, which receives only the service use of its service rule and delegates;
>
> coordinator, which receives the service uses of several service rules, of its domain or of others, named after their service, and coordinates without making business decisions.
>
> The only thing that varies by technology is the interior of the service use methods.

> [!NOTE]
>
> **Kitsune's structural principles in summary**
>
> • Everything is a container: conceptual uniformity removes ambiguity.
>
> • Fixed form, free nesting: what Kitsune fixes is the same in every project, and the rest follows the same rules.
>
> • Encapsulation by barrel: access always goes through the authorized point of exposure.
>
> • High cohesion, low coupling: each container groups its own and relates only through contracts.
>
> • Separation of concerns: presentation in interface/; business in core/rules/ and infrastructure in core/infra/, joined only by core/uses/.

## 2.4 Operational and evolution principles

These principles define how Kitsune ensures the system stays orderly as it grows.

### 2.4.1 Predictable structure from the first commit

In Kitsune, the complete structure of the project is defined from the start, regardless of how much code exists at that moment. A newly created project with a single feature has exactly the same fixed form as a system with a hundred domains; only the number of containers created varies.

Predictability is also deterministic: the position of an element fully determines its name and the presence of its barrels, without depending on the global state of the project. This is what makes it possible to generate and validate the structure automatically.

### 2.4.2 Controlled growth

Kitsune is designed for projects that are going to grow. Each container can grow internally, adding more domains, more implementations, and more components without affecting the others. Growth happens inside the containers, not around them.

### 2.4.3 Technological independence

The Kitsune structure does not depend on the language or the framework used. The same form applies to projects in Flutter, Node.js, Go or any other technology. What Kitsune defines is the organization, not the implementation.
