---
source_hash: fbaf262f6fb503c124b28b7fb7e0d0120818249e43526aca73008ad9ed231892
title: "7. Fundamental Rules"
---
# 7. Fundamental Rules

This chapter gathers the non-negotiable rules of Kitsune. They are not style conventions or recommendations, they are restrictions that define what is and what is not a valid Kitsune implementation. Any design decision that violates these rules produces an architecture incompatible with the system.

The rules are organized by area: container hierarchy, barrel files, dependencies between layers, data flow, and responsibilities of each element.

## 7.1 Container hierarchy

Kitsune defines six container types organized in a strict hierarchy. Each type can only contain the types that follow it in the hierarchy, never skipping levels, never inverting the order.

<a id="r1"></a>

### R1 · The hierarchy is fixed and is not inverted

Layer → Sub-layer → Structure → Domain → Name → Generic. No type may contain a type that precedes it in the hierarchy.

<a id="r2"></a>

### R2 · Layer only contains Sub-layers, except configs/

configs/ is the only layer that goes directly to Structure (with no intermediate Sub-layer). The rest of the layers (core/, interface/) contain only Sub-layers.

<a id="r3"></a>

### R3 · Sub-layer only contains Structure

A Sub-layer never contains Domains directly. Between a Sub-layer and its Domains there is always a Structure.

<a id="r4"></a>

### R4 · Structure only contains Domains

A Structure never contains code files directly or other types distinct from Domain.

<a id="r5"></a>

### R5 · Domain can contain Name, Generic, or sub-Domains

A Domain can be nested inside another Domain to model hierarchies of the business domain (e.g. auth/ > oauth/ > google/). The depth is determined by the domain, not the architecture.

<a id="r6"></a>

### R6 · Name only contains Generic

A Name container groups variants of the same element (e.g. buttons/ > primary/, buttons/ > secondary/). Its only children are a Generic container.

<a id="r7"></a>

### R7 · Generic is always named container/ and has no children

The Generic container is the last level of the tree. It contains only code files. Its name is always container/ with no exception.

Quick reference for the complete hierarchy:

| Level | Examples | Rules and exceptions |
|---|---|---|
| **`Layer`** | `core/ · interface/ · configs/` | `Fixed. Exactly these three, no more, no less.` |
| **`Sub-layer`** | `rules/ uses/ infra/ in core · app/ shared/ pages/ in interface` | `In core they are fixed. In interface they vary by technology. configs/ has no sub-layer: it goes directly to Structure.` |
| **`Structure`** | `services/ data/ consumers/ responses/ · components/ routes/` | `Fixed in rules/ and uses/. They vary in infra/, configs/, and interface/.` |
| **`Domain`** | `tasks/ · auth/ · payments/` | `The only one the team creates freely. It can contain sub-Domains: it is the only recursion.` |
| **`Name`** | `buttons/ · cards/ · fields/` | `Optional. Only when the number of elements justifies grouping by category.` |
| **`Generic`** | `container/` | `Only if there is more than one real file. It never has its own barrel.` |
| **`Files`** | `tasks_service_rule.dart` | `They hang from the Generic, or directly from the Domain or the Name when they are unique.` |

## 7.2 Barrel files

Barrel files are the export points of each container. Their presence or absence is not optional, it is determined by the container type.

<a id="r8"></a>

### R8 · Layer, Sub-layer, Structure, Domain, and Name have their own barrel, always

Every container of these five types has a barrel file that re-exports the content of its children, regardless of how many children it has. The barrel name follows the deterministic positional rule.

<a id="r9"></a>

### R9 · Generic has no barrel of its own

container/ has no barrel file. Its files are exported by the parent container's barrel (Name or Domain). It is the only exception to the previous rule.

<a id="r10"></a>

### R10 · Composite barrels have primary code in addition to re-exporting

Some barrels, in addition to re-exporting, contain the primary definition of the element, the app, the router, the layout. They are composite barrels. The positional rule applies the same. The single file of a Domain or Name is also a composite barrel: if the position has a single real file, that file is its own barrel and no separate one is created.

<a id="r11"></a>

### R11 · The barrel name is the complete chain of its position, from specific to general

The barrel of core/rules/services/tasks/ is named tasks_services_rules. It is built with the exact names of the folders, always including the complete chain of domains up to the structure, without counting levels until uniqueness is achieved.

## 7.3 Dependencies between layers

Kitsune defines what can import what. These rules ensure that the core of the system has no dependencies toward the outside and that the flow of dependencies is always one-way.

<a id="r12"></a>

### R12 · No element of core/ imports anything from interface/

core/ is the autonomous core of the system. It is completely unaware of interface/. The dependency is always in the opposite direction: interface/ → core/.

<a id="r13"></a>

### R13 · interface/ only accesses core/ through consumer rules

The entry point of interface/ does not instantiate services, does not access origins or adapters,

it does not know infra/. The consumer rule is the only public interface of core/ toward interface/.

<a id="r14"></a>

### R14 · The injection is the only place where the concrete implementation is decided

Only shared/injections/ instantiates concrete service uses. Neither the logic nor the consumer decides which implementation to use; that decision belongs exclusively to the injection.

<a id="r15"></a>

### R15 · The consumer rule depends on the service rule, never on the service use

The consumer receives a TasksServiceRule (abstraction), not a TasksServiceUse (implementation). This allows replacing the implementation without modifying the consumer or the logic.

<a id="r16"></a>

### R16 · infra/ knows no other element of core/

infra/ only exposes access to external resources. It imports no data rules, no service rules, no consumers. It is the lowest and most isolated level of the architecture.

## 7.4 Data flow

The data flow in Kitsune is strictly downward and one-way. There are no backtracks, no jumps, and no lateral communication between elements of the same level.

<a id="r17"></a>

### R17 · The flow is always downward: interface/ → consumer → service → infra → origin → adapter → response

No element may invoke an element that is higher up in the chain. There are no cycles or circular dependencies.

<a id="r18"></a>

### R18 · No element may skip a step in the chain

interface/ does not directly call services or infra/. The service use does not return an origin use to interface/. Each step receives from the previous one and delivers to the next.

<a id="r19"></a>

### R19 · Every core element responds with ResponseRule\<T> and never throws exceptions

Errors are captured in uses/, mainly in the service use, and are converted into a typed failure inside FailureResponseRule. No exception propagates outside core/. This applies both to one-off operations and to continuous ones: in a real-time operation each emission is also a ResponseRule\<T>.

<a id="r20"></a>

### R20 · Unit is the return type for operations with no payload

When an operation returns no data (create without returning the entity, delete, update with no return), the type is ResponseRule\<Unit>. void and Future\<void> are never used as the return of a service.

<a id="r21"></a>

### R21 · ResponseRule\<T> is resolved with .resolve(), onSuccess / onFailure

The resolution method is .resolve() with named parameters onSuccess and onFailure. Native language pattern matching is not used to resolve the algebraic type.

## 7.5 Single responsibility per element

Each element of the system has one and only one responsibility. Adding responsibilities that do not belong to it is a violation of Kitsune even if the code works correctly.

<a id="r22"></a>

### R22 · Data rule: only domain data structure

A data rule has no business logic, does not access infra/, does not depend on frameworks. It is a pure data model with a private constructor, semantic factories, and copyWith.

<a id="r23"></a>

### R23 · Origin use: only store the raw data from infra/ without transforming

The origin use reflects the structure of the external source (table, API response). It does not adapt or transform anything, that is the responsibility of the adapter use.

<a id="r24"></a>

### R24 · Adapter use: only transform origin use ↔ data rule

The adapter use does not access infra/, has no state, makes no business decisions. It only converts structures: toDataRule() on read and, if the payload justifies it, toWriteOrigin() on write, which contains only write fields.

<a id="r25"></a>

### R25 · Service use: orchestrate the internal flow of core/

The service use coordinates infra/, origin use, and adapter use. It does not expose the internal details outward, it only returns ResponseRule\<T>. It is the only element that accesses infra/ directly.

<a id="r26"></a>

### R26 · Consumer rule: encapsulate the use case as a public interface

The consumer groups the domain methods that interface/ can invoke. It does not implement logic, it delegates to the service rule. It receives the service as a dependency in the constructor.

<a id="r27"></a>

### R27 · Injection: instantiate and compose, nothing more

The injection contains no business logic or conditions. It only instantiates the consumer with the concrete service use and exposes it so that the logic can consume it.

<a id="r28"></a>

### R28 · Entry point: coordinate state or response, not implement business

The entry point of interface/ invokes consumers through the injection, processes the

ResponseRule\<T> and updates the state or returns the response. It knows nothing about

services, origins, adapters, or infra/.

<a id="r29"></a>

### R29 · The service use is the only producer of the universal response

infra/ throws and uses/ captures. The translation of an exception into a typed failure happens in uses/, mainly in the service use. No exception crosses above it.

<a id="r30"></a>

### R30 · The failure is a type, not a text message

FailureResponseRule wraps a failure from the typed taxonomy that lives in responses/. interface/ decides the presentation by the type of failure and exhaustively, never by comparing text strings.

<a id="r31"></a>

### R31 · The origin may know its source; the adapter is the firewall

Agnosticism is guaranteed from the adapter upward. The origins are boundary DTOs and may couple to the source they read. The data rules and all of rules/ never know the framework.

<a id="r32"></a>

### R32 · infra/ never receives a data rule or a read origin

Toward the source only simple values or a write representation with write fields travel. The read origin never has conversion methods toward the source.

<a id="r33"></a>

### R33 · The structure of the service use and the consumer is fixed and independent of the technology

Only the internal implementation of the service use methods varies. The consumer is even stricter: it receives only its service rule via injection.

<a id="r34"></a>

### R34 · Service uses are atomic and coordination lives in logic/

A service use never calls another service use. Coordinating several use cases, including communication between domains, is the responsibility of logic/.

<a id="r35"></a>

### R35 · Atomicity is a method of a service use, never of logic/

The transaction lives in infra/ and the service use controls its boundary. When the operation crosses resources that do not share a transaction, compensation is used.

<a id="r36"></a>

### R36 · A continuous operation delivers a stream of universal responses

Real time does not change the response channel: each emission is a ResponseRule\<T>. Whoever subscribes is responsible for cancelling the subscription.

<a id="r37"></a>

### R37 · The output toward the client lives in interface/, never in the data rule

The data rule stays agnostic of transport. A presenter in interface/ produces the form the client expects.

<a id="r38"></a>

### R38 · A data rule never embeds the data rule of another domain

Entities of other domains are referenced by identifier. Only the value objects that are truly cross-cutting are shared in the shared kernel.

<a id="r39"></a>

### R39 · The name of a file is a pure function of its position

The complete chain of domains up to the structure is always included, without counting levels until uniqueness is achieved and without depending on the global state of the project.

<a id="r40"></a>

### R40 · Cross-cutting concerns do not create a new layer

Cache and retries live in infra/. Error logging goes at the error boundary of the service use. Authorization and request logging go at the boundary of interface/. A logger is simply another infrastructure that the service holds.

## 7.6 Cross-cutting concerns

Kitsune does not add an aspects or decorators layer for cross-cutting concerns, such as logging, authorization, caching, telemetry, or validation. A decorator, that is a service that wraps another service, would break the fixed structure of the service and the consumer. Instead, each concern falls into a place that already exists in the architecture.

| Concern | Where it lives |
|---|---|
| Cache, retries, pooling | Inside infra/. They are part of the technology and the service is unaware. |
| Error logging | At the error boundary of the service use, where they are already captured and translated. A single point per service. |
| Request logging and request authorization | At the boundary of interface/, through middlewares or route guards, which cut off before reaching the consumer. |
| Business authorization | A check inside the service, or an authorization infrastructure that the service consults. |
| Format validation | At the boundary of interface/, before the consumer. |
| Business validation | Inside the service. |

A logger or an authorization service is, simply, another infrastructure that the service holds when needed. This keeps the fixed structure of the service intact.

> [!IMPORTANT]
>
> **Kitsune's validation question**
>
> Faced with any design decision, Kitsune has a validation question:
>
> Is this element doing exactly what belongs to it
>
> and only what belongs to it, in the place where it belongs?
>
> If the answer is no, the implementation violates the fundamental rules,
>
> regardless of whether the code compiles and works correctly.
