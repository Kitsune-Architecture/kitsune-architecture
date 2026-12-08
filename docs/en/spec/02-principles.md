---
source_hash: bef78886eae4fa47baa8c0fdb0aeb94b933c5e657ae44e0321de25e46fc24b8a
title: "2. Architecture Principles"
---
# 2. Architecture Principles

Kitsune's principles are not arbitrary rules. They are the conceptual foundation behind every structural decision in the architecture. Understanding them makes it possible to make better decisions when the architecture does not dictate exactly what to do, and helps detect when a solution, even if it works, breaks the spirit of Kitsune.

These principles are organized into three groups: those of responsibility and contract, which define how each element of the system must behave; the structural ones specific to Kitsune, which define how the system is organized and encapsulated; and the operational ones, which ensure the system evolves without losing its order.

## 2.1 Responsibility and contract principles

Kitsune adopts the SOLID principles not as a class-design guide, but as structural rules applied at all levels of the system: containers, layers, services, and contracts.

### Single responsibility: SRP

Every container, file, and class in Kitsune has a single, clearly defined responsibility. A service performs one capability. A policy only decides. An adapter only transforms data. A consumer only encapsulates the usage flow of a service. A barrel file only re-exports elements of its level.

Mixing responsibilities is one of the most serious mistakes in Kitsune because it breaks the predictability of the system: if an element does more than one thing, it is no longer possible to know with certainty what impact modifying it has.

### Open/closed: OCP

The system is designed to be extended through new containers, domains, and implementations, without needing to modify what already exists. Adding a new domain does not require touching the existing contracts. Adding a new implementation of a service does not require modifying the consumer that uses it.

In Kitsune this is achieved because the contracts live in rules/ and the implementations in uses/. Changing an implementation does not affect the contract; adding an alternative implementation does not affect the others.

### Substitution: LSP

Any concrete implementation of a service rule can be replaced by an equivalent one without affecting the behavior of the system, as long as it respects the defined contract. The consumer neither knows nor cares which concrete implementation it is using, it only knows the contract.

### Interface segregation: ISP

Contracts in Kitsune are small, specific, and coherent with a single responsibility. Each service rule exposes only the operations that belong to it, without dragging in unnecessary dependencies.

### Dependency inversion: DIP

The upper layers of Kitsune never depend on concrete implementations. The interface layer depends on the contracts defined in rules/, not on the implementations in uses/. Consumers depend on service rules, not on service uses.

The direction of dependencies in Kitsune is interface → core, always. Never the other way around. Inside core/, the direction is uses/ → rules/ and uses/ → infra/.

| Principle | How it applies in Kitsune |
|---|---|
| SRP | Each container, file, and class has a single responsibility. |
| OCP | It is extended by adding new containers and implementations. The existing contracts are not modified. |
| LSP | Any service use can be replaced by another that fulfills the same service rule without affecting the consumer. |
| ISP | The service rules are small and specific. They only expose the operations that belong to them. |
| DIP | interface depends on rules/, never on uses/. The direction is interface → core, and inside core/, uses/ → rules/ and uses/ → infra/. |

## 2.2 Structural principles specific to Kitsune

Beyond SOLID, Kitsune defines its own principles that emerge from its nature as a structural architecture.

### Everything is a container

In Kitsune there are no distinct structural categories for layers, modules, domain folders, or internal folders. Everything is a container. What varies between them is their type, their position in the hierarchy, and the rules that govern them.

### Strict hierarchy

Containers in Kitsune are organized in a fixed hierarchy: Layer → Sub-layer → Structure → Domain → Name → Generic. Each container type can only exist inside the type that corresponds to its position in the hierarchy. There are exactly three exceptions:

- `configs/` goes from Layer to Structure, with no Sub-layer (R2);
- a Domain can contain sub-Domains (R5);
- the Structures of `infra/`, `configs/`, and `interface/` are defined by each project, because the Base fixes only those of `rules/` and `uses/`.

### Encapsulation through barrel file

Every container in Kitsune, except the generic ones, has a barrel file that acts as the only authorized access point to its content. Layers, Sub-layers, Structures, Domains, and Names always have one, regardless of how many children they have. Nothing living inside a container may be imported directly from outside without going through its barrel file.

### High cohesion, low coupling

Each container groups only elements related to its purpose. Containers relate to each other only through their barrel files, which keeps coupling controlled and explicit.

### Separation of concerns

Infrastructure logic, business logic, and presentation logic live in distinct layers by design. This separation is a direct consequence of the container hierarchy that Kitsune imposes.

### Adapter-upward agnosticism

Kitsune's technological agnosticism is guaranteed from the adapter boundary upward: the data rules and all the logic in rules/ never know the framework. The elements at the boundary with the outside, that is the origins, may couple to the concrete source they read, including a type specific to a technology. The adapter is the firewall that produces the agnostic domain model. This principle is developed in Chapter 5.

## 2.3 Fixed-structure principles

Two central elements of Kitsune have a structure that is a fixed standard, independent of the technology. This is what makes a Kitsune project look the same regardless of the framework underneath.

### Fixed structure of the service use

The structure of the service use is a fixed standard, independent of the technology. It never changes to accommodate the framework. The only thing that varies by technology is the internal implementation of its methods.

Every service use looks the same: it implements its service rule, holds as fields the infrastructures it needs, each method returns ResponseRule\<T>, the capture and translation of errors happens at its boundary, and the mapping from the external data is done with origin and adapter. Whether there is a database, an API, or any other technology behind it, the outer form of the service use is identical.

### Fixed structure of the consumer

The consumer is a fixed standard, independent of the technology, and stricter than the service: the only thing it receives is its service rule, via injection, and nothing else. It groups the domain methods that interface/ can invoke and delegates to the service. It never instantiates its service on its own, nor receives another dependency. Its structure never changes because of the framework either. It is the stable boundary between interface/ and core/.

### The coordinating consumer

Besides the consumer of a domain, one to one with its service and exactly as just defined, there can be a **coordinating consumer** for **a use case that needs other domains** (§5.8 bis, question 3):

- **It is a member of the domain that owns the operation, and its name states the use case**: `<Case><Domain>ConsumerRule` (`RemovalProjectsConsumerRule`), by the same positional rule as data rules and policies. The bare domain name is left for the one-to-one consumer, so you can tell which is which without opening it.
- **It receives the service rules it needs, each one named after its domain** (`projects`, `backups`). The word `service` exists only in the one-to-one consumer.
- **It coordinates and does not decide**: it decides the order of the calls and which response comes out. The rules stay in the services and the policies.
- **It exists only in declared pairs, without cycles** (§8.4).

**Services still do not know each other**: no service creates, imports, or calls another. Coordination happens one floor up, in plain sight and with its own name. **The structure of the one-to-one consumer does not change**: the coordinator is a different form, with its own name (R49).

> [!NOTE]
>
> **The two fixed standards**
>
> Service use → implements its rule, holds its infra, returns ResponseRule\<T>,
>
> captures errors at its boundary, maps with origin and adapter.
>
> Consumer     → receives only its service rule via injection and delegates.
>
> Coordinating consumer → receives the declared service rules, named by domain, and coordinates without deciding.
>
> The only thing that varies by technology is the interior of the service use methods.

> [!NOTE]
>
> **Kitsune's structural principles in summary**
>
> • Everything is a container: conceptual uniformity removes ambiguity.
>
> • Strict hierarchy: the position of each element is determined by its type.
>
> • Encapsulation through barrel file: access always passes through the authorized exposure point.
>
> • High cohesion, low coupling: each container groups its own and relates only through contracts.
>
> • Separation of concerns: infrastructure, business, and presentation in distinct layers.

## 2.4 Operational and evolution principles

These principles define how Kitsune ensures the system stays orderly as it grows.

### Predictable structure from the first commit

In Kitsune, the complete structure of the project is defined from the start, regardless of how much code exists at that moment. A newly created project with a single feature has exactly the same container types as a system with a hundred domains; only how many have been instantiated varies.

Predictability is also deterministic: the position of an element fully determines its name and the presence of its barrels, without depending on the global state of the project. This is what makes it possible to generate and validate the structure automatically.

### Controlled growth

Kitsune is designed for projects that are going to grow. Each container can grow internally, adding more domains, more implementations, and more components without affecting the others. Growth happens inside the containers, not around them.

### Technological independence

The Kitsune structure does not depend on the language or the framework used. The same hierarchy pattern applies to Flutter, Node.js, Go, or any other technology projects. What Kitsune defines is the organization, not the implementation.
