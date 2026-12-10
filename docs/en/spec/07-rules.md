---
source_hash: f42d72e13dec6785f6a3260640c4e6b97597b24cbea51a4ca73a6921df82912b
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

A Name container groups variants of the same element (e.g. buttons/ > primary/, buttons/ > secondary/). Its only child is a Generic container.

<a id="r7"></a>

### R7 · Generic is always named container/ and has no children

The Generic container is the last level of the tree. It contains only code files. Its name is always container/ with no exception.

Quick reference for the complete hierarchy:

| Level | Examples | Rules and exceptions |
|---|---|---|
| **`Layer`** | `core/ · interface/ · configs/` | `Fixed. Exactly these three, no more, no less.` |
| **`Sub-layer`** | `rules/ uses/ infra/ in core · app/ shared/ pages/ in interface` | `In core they are fixed. In interface they vary by technology. configs/ has no sub-layer: it goes directly to Structure.` |
| **`Structure`** | `services/ data/ policies/ consumers/ responses/ · components/ routes/` | `Fixed in rules/ and uses/. They vary in infra/, configs/, and interface/.` |
| **`Domain`** | `tasks/ · auth/ · payments/` | `The only one the team creates freely. It can contain sub-Domains: it is the only recursion.` |
| **`Name`** | `buttons/ · cards/ · fields/` | `Optional. Only when the number of elements justifies grouping by category.` |
| **`Generic`** | `container/` | `Only if there is more than one real file. It never has its own barrel.` |
| **`Files`** | `tasks_service_rule.dart` | `They hang from the Generic, or directly from the Domain or the Name when they are unique.` |

## 7.2 Barrel files

Barrel files are the export points of each container. Their presence or absence is not optional: it is determined by the container type.

<a id="r8"></a>

### R8 · Layer, Sub-layer, Structure, Domain, and Name have their own barrel, always

Every container of these five types has a barrel file that re-exports the content of its children, regardless of how many children it has. The barrel name follows the deterministic positional rule.

<a id="r9"></a>

### R9 · Generic has no barrel of its own

container/ has no barrel file. Its files are exported by the parent container's barrel (Name or Domain). It is the only exception to the previous rule.

<a id="r10"></a>

### R10 · Composite barrels have primary code in addition to re-exporting

Some barrels, in addition to re-exporting, contain the primary definition of the element: the app, the router, the layout. They are composite barrels. The positional rule applies the same. The single file of a Domain or Name is also a composite barrel: if the position has a single real file, that file is its own barrel and no separate one is created.

A composite barrel assembles its container: it imports the parts it needs to do its job, and re-exports only what a higher level needs to reach. It is not obliged to re-export everything it holds, nor to re-export anything (§3.3).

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

The entry point of interface/ does not instantiate services, does not access origins or adapters, and does not know infra/. The consumer rule is the only public interface of core/ toward interface/.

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

### R19 · Every operation a service or a consumer exposes responds with ResponseRule\<T> and never throws exceptions

Errors are captured in uses/, mainly in the service use, and are converted into a typed failure inside FailureResponseRule. No exception propagates outside core/. This applies both to one-off operations and to continuous ones: in a real-time operation each emission is also a ResponseRule\<T>. The other elements of core/ (data rules, policies, origins, adapters) **are not operations**: they return their own types, and the service is the one that produces the response (R29).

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

A data rule has no business logic, does not access infra/, does not depend on frameworks. It is a pure data model with a private constructor, semantic factories, and copyWith. **It can have getters that derive a value from its own fields** (`isDeleted`); **it cannot decide about other data, about a collection, or about time**: that is a policy (R41).

**And it can have what serves that, always over its own fields**: private helper functions of a factory or a getter; **its canonical form** (normalizing itself, and enforcing its invariants over its own collections); **reading and writing its stored form**; and named variants of copyWith. The border does not move: the question is always *what it decides about*, not how many functions it has. **A factory that walks someone else's data to decide something is not a factory, even if it returns its own type**: it is a policy that returns a data rule.

**And a query over its own coordinates**: a piece of data that **points to another** (a position to a block, a selection to two positions) can be resolved against the document it points to, for example which end comes first or which container it names. **As long as it only reads.** If it writes or chooses between product options, it is a policy.

**How to tell that it chooses**: the query says **what** the data **is**, never **what the product will do with it**. The test is a question: ***if the product changed its mind about how it behaves, would this answer change?*** If it would, it is a policy, and the interface asks for it through a consumer (R42), **even if it only reads**. "It only reads" is necessary, not sufficient: a behavior rule that reads is still a rule.

<a id="r23"></a>

### R23 · Origin use: only store the raw data from infra/ without transforming

The origin use reflects the structure of the external source (table, API response). It does not adapt or transform anything, that is the responsibility of the adapter use.

<a id="r24"></a>

### R24 · Adapter use: the only conversion from the source

The adapter use does not access infra/, has no state, makes no business decisions. It only converts: toDataRule() takes an origin use to its data rule; toValue() takes the raw data of a single value to a value of the language; and, if the payload justifies it, toWriteOrigin() prepares the write, which contains only write fields. **Everything that comes out of infra/ toward the response passes through an adapter, however much data there is** (§5.4). **Faced with what it cannot convert, it declares it with a typed result and does not decide what is done with it** (§5.4).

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

The entry point of interface/ invokes consumers through the injection, processes the ResponseRule\<T>, and updates the state or returns the response. It knows nothing about services, origins, adapters, or infra/.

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

Only the internal implementation of the service use methods varies. The consumer is even stricter: it receives only its service rule via injection. The coordinating consumer is another form, with its own name (R49).

<a id="r34"></a>

### R34 · Service uses are atomic and coordination lives in logic/

A service use never calls another service use. Coordinating several use cases, including communication between domains, is the responsibility of logic/. When an operation needs something from another domain, the mechanism is decided by the table in §5.8.1.

<a id="r35"></a>

### R35 · Atomicity is a method of a service use, never of logic/

The transaction lives in infra/ and the service use controls its boundary. When the operation crosses resources that do not share a transaction, compensation is used.

<a id="r36"></a>

### R36 · A continuous operation delivers a stream of universal responses

Real time does not change the response channel: each emission is a ResponseRule\<T>. Whoever subscribes is responsible for cancelling the subscription.

<a id="r37"></a>

### R37 · The output toward the client lives in interface/, never in the data rule

The data rule stays agnostic of transport. In a backend, a presenter in interface/ produces the form the client expects. In a frontend there is no presenter: the view reads the data rule, and formatting for display also lives in interface/.

<a id="r38"></a>

### R38 · A data rule never embeds the data rule of another domain

Entities of other domains are referenced by identifier. Only the concepts that are truly cross-cutting are shared, declared as shared kernel (§5.10): a data rule may import that of a kernel domain.

<a id="r39"></a>

### R39 · The name of a file is a pure function of its position

The complete chain of domains up to the structure is always included, without counting levels until uniqueness is achieved and without depending on the global state of the project.

<a id="r40"></a>

### R40 · Cross-cutting concerns do not create a new layer

Cache and retries live in infra/. Error logging goes at the error boundary of the service use. Authorization and request logging go at the boundary of interface/. A logger is simply another infrastructure that the service holds.

<a id="r41"></a>

### R41 · Pure business logic lives in policy rules

A rule that decides about several pieces of data, about a collection, or about time, and that needs no external resources, is a policy of its domain. **It is not a method of a data rule** (R22) **and it is not duplicated in each service that uses it.**

<a id="r42"></a>

### R42 · Only the service use invokes policy rules

Not interface/, nor the consumer, nor the adapter, nor the data rule, nor infra/. **If interface/ needs what a policy computes, it asks for it through a consumer**, immediately if it waits for nothing (§5.6).

<a id="r43"></a>

### R43 · A policy rule knows only the data rules of its domain and those of the shared kernel

It does not call services or other policies of other domains. **The service use of any domain can invoke it.**

<a id="r44"></a>

### R44 · A service use reads data persisted by another domain only through infra/ and with its own read model

The read model is an origin, an adapter, and a data rule of its own domain. Never with the other domain's elements, never through its service, and never to write (§5.10).

<a id="r45"></a>

### R45 · A mandatory precondition in another domain is coordinated by the coordinating consumer, and the operation requires it as a receipt

The service that owns the operation calls no one: it cannot run without the receipt (§5.9, R48).

<a id="r46"></a>

### R46 · A read operation produces no persistent effects on the domain's data

Maintenance (pruning, repairing, compacting) **is an operation of the service's own**, and it is invoked explicitly. **The cross-cutting concerns of infra/** (a cache that fills on read, a log, a technical metric) **are not domain effects** and do not count (§7.6).

<a id="r47"></a>

### R47 · A non-atomic side effect in another domain is written by the service that owns the operation, only with plain values and through infra/

Without elements of the other domain. **Its failure does not break the operation and is logged at the service's error boundary.** It never conditions the result of the operation: if it does, it is atomic (§5.9) or a precondition (R45). Which one applies is told by the table in §5.8.1.

<a id="r48"></a>

### R48 · The receipt

When an operation cannot happen unless another domain has done its part, **it requires it in its signature as a piece of data that only that domain issues**. Without it, it does not compile, so nobody can forget it. **Only the coordinating consumer exposes it**, and **only its domain builds it**.

<a id="r49"></a>

### R49 · A coordinating consumer is a member of the domain that owns the operation, is named after its use case, and names its contracts by domain

It coordinates, it does not decide (§2.3). **Only in declared pairs, without cycles** (§8.4).

## 7.6 Cross-cutting concerns

Kitsune does not add an aspects or decorators layer for cross-cutting concerns, such as logging, authorization, caching, telemetry, or validation. A decorator, that is a service that wraps another service, would break the fixed structure of the service and the consumer. Instead, each concern falls into a place that already exists in the architecture.

| Concern | Where it lives |
|---|---|
| Cache, retries, pooling | Inside infra/. They are part of the technology and the service is unaware. |
| Error logging | At the error boundary of the service use, where they are already captured and translated. A single point per service. |
| Request logging and request authorization | At the boundary of interface/, through middlewares or route guards, which cut off before reaching the consumer. |
| Business authorization | A check inside the service, or an authorization infrastructure that the service consults. |
| Format validation | At the boundary of interface/, before the consumer. |
| Business validation | Decided inside the service. If the rule is reusable, it is computed in a policy (R41). |
| What is said to the person, and in which language | In interface/, from the type and the key of the failure. core/ does not write sentences for people (§5.3). |

A logger or an authorization service is, simply, another infrastructure that the service holds when needed. This keeps the fixed structure of the service intact.

> [!IMPORTANT]
>
> **Kitsune's validation question**
>
> Faced with any design decision, Kitsune has a validation question:
>
> Is this element doing exactly what belongs to it and only what belongs to it, in the place where it belongs?
>
> If the answer is no, the implementation violates the fundamental rules, regardless of whether the code compiles and works correctly.
