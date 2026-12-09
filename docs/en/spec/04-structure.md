---
source_hash: 3ebc31893177618f22bf0108625b63eb07c622bb7f5572e35fb163b01e8d261d
title: "4. Project Structure"
---
# 4. Project Structure

This chapter shows what a Kitsune project physically looks like. The directory trees represent the minimum mandatory structure from day one, not the final state of a mature project, but the correct starting point for any project, regardless of its size.

The structure does not change with context: a small project and a complex one start with exactly the same hierarchy. What grows over time is the content inside the containers, not the structure that contains them.

## 4.1 Project root

Every Kitsune project starts from the same root, regardless of whether it is frontend or backend:

```text
lib/
├── configs/
├── core/
├── interface/
└── main.lang (or main file)
```

The three layers and the entry point are the only elements allowed at the root. No additional folders are added at the same level as configs/, core/, and interface/. All the project code lives inside one of these three layers.

**Main.lang is the only file allowed at the root, together with the files or folders that the framework explicitly requires at that level. No logic, configuration, or domain file lives outside the layers.**

> [!WARNING]
>
> **Rule of the root**
>
> Layers are not added. Layers are not renamed. Layers are not merged.
>
> The root always has exactly these three folders.

## 4.2 configs/

The configs/ layer contains all the global technical configuration of the system. It is the first to run and does not depend on any other layer. Unlike core/ and interface/, configs/ has no sub-layers; its containers are directly of the Structure type, created according to the needs of the project.

```text
configs/                                              ← Layer
├── constants/                                        ← Structure
│   ├── [domain]/                                    ← Domain with a single file
│   │   └── [domain]_constant_config.dart            ← composite barrel of the Domain
│   └── constants_configs.dart                        ← barrel of the structure
├── environments/                                     ← Structure (if there are multiple environments)
│   ├── [domain]/                                    ← Domain with several files
│   │   ├── container/                                ← Generic
│   │   │   ├── dev_[domain]_environment_config.dart
│   │   │   └── prod_[domain]_environment_config.dart
│   │   └── [domain]_environments_configs.dart       ← barrel of the domain
│   └── environments_configs.dart                     ← barrel of the structure
├── loggers/                                          ← Structure (if the project needs it)
│   ├── [domain]/                                    ← Domain with a single file
│   │   └── [domain]_logger_config.dart              ← composite barrel of the Domain
│   └── loggers_configs.dart                          ← barrel of the structure
└── configs.dart                                      ← barrel of the layer
```

The freedom of configs/ is structural, not conceptual. You can create the Structure containers the project needs, but each one must have a clear, global technical responsibility. No business logic or configuration specific to a functional domain lives here.

## 4.3 core/

The core/ layer is the heart of the system. It contains all the business logic, the domain contracts, the concrete implementations, and infrastructure access. It is completely independent of the framework and the type of interface used; the same core/ works the same in a frontend project and in a backend one.

**core/ tiene tres sub-capas fijas: rules/, uses/ e infra/.**

### core/rules/: Domain abstractions

It defines the system's contracts. It is the purest core of Kitsune: it imports no framework or implementation detail. Everything living here is agnostic to the execution environment.

```text
core/
└── rules/                                             ← Sub-layer
    ├── responses/                                     ← Structure
    │   ├── failures/                                  ← Domain
    │   │   ├── container/                             ← Generic
    │   │   │   ├── not_found_failures_response_rule.dart
    │   │   │   ├── validation_failures_response_rule.dart
    │   │   │   └── conflict_failures_response_rule.dart
    │   │   └── failures_responses_rules.dart          ← barrel of the domain
    │   └── responses_rules.dart                       ← composite barrel of the structure
    │                                                     (ResponseRule, Success, Failure, Unit)
    ├── data/                                          ← Structure
    │   ├── [domain]/                                 ← Domain with a single file
    │   │   └── [domain]_data_rule.dart               ← composite barrel of the Domain
    │   └── data_rules.dart                            ← barrel of the structure
    ├── policies/                                      ← Structure
    │   ├── [domain]/                                 ← Domain with a single file
    │   │   └── [domain]_policy_rule.dart             ← composite barrel of the Domain
    │   └── policies_rules.dart                        ← barrel of the structure
    ├── services/                                      ← Structure
    │   ├── [domain]/                                 ← Domain with several files
    │   │   ├── container/                             ← Generic
    │   │   │   ├── reader_[domain]_service_rule.dart
    │   │   │   └── writer_[domain]_service_rule.dart
    │   │   └── [domain]_services_rules.dart          ← barrel of the domain
    │   └── services_rules.dart                        ← barrel of the structure
    ├── consumers/                                     ← Structure
    │   ├── [domain]/                                 ← Domain with a single file
    │   │   └── [domain]_consumer_rule.dart           ← composite barrel of the Domain
    │   └── consumers_rules.dart                       ← barrel of the structure
    └── rules_core.dart                                ← barrel of the sub-layer
```

| Structure | Responsibility |
|---|---|
| responses/ | System's algebraic response type (ResponseRule\<T>, SuccessResponseRule, FailureResponseRule, and Unit) together with the typed-failure taxonomy. It is not split by functional domain: the base type lives in the composite barrel of the structure and the failures in their own Domain. |
| data/ | Data rules: clean domain models. The internal entities of the system, already transformed from the raw data. |
| policies/ | Policy rules: the pure business rules of a domain. They decide on data rules and plain values and return data rules and plain values. They do not access infra/, have no state, do not know the framework, and do not produce the universal response. |
| services/ | Service interfaces. They define the contract that every concrete implementation must fulfill. |
| consumers/ | Consumers: classes that encapsulate the use of a service rule. They depend on the abstraction and receive the concrete implementation when instantiated via injection. |

### core/rules/responses/: universal response and typed failures

**responses/** holds the system's algebraic response type and the failure taxonomy. The response is the universal return type: every core operation responds through it.

The failure is not a simple text message, it is a type. The base taxonomy, with cases such as not found, validation, conflict, unauthorized, and infrastructure error, lets interface/ decide the presentation according to the type of failure and exhaustively, instead of comparing fragile text strings. The failed response wraps one of these types.

Since responses/ now contains several elements, it is organized with Kitsune's container mechanisms: a composite barrel exposes the base response type and re-exports the sub-containers with the variants and the failure taxonomy. The description of responses/ as a single file corresponds only to the minimal case.

```text
core/
└── rules/
    └── responses/                                    ← Structure
        ├── failures/                                 ← Domain
        │   ├── container/                            ← Generic
        │   │   ├── not_found_failures_response_rule.dart
        │   │   ├── validation_failures_response_rule.dart
        │   │   ├── conflict_failures_response_rule.dart
        │   │   ├── unauthorized_failures_response_rule.dart
        │   │   └── infrastructure_failures_response_rule.dart
        │   └── failures_responses_rules.dart         ← barrel of the Domain
        └── responses_rules.dart                      ← composite barrel of the Structure
                                                        (ResponseRule, Success, Failure, Unit)
```

The failures in the taxonomy are global and are not split by domain. **A failure of its own always refines one of the five base types**: it is one of them, stated more precisely. **It lives in the taxonomy, next to them, and there is no sixth type.**

- **Whoever resolves by the five types notices nothing**: a failure of its own is still, for example, a conflict. Whoever needs more precision tells it apart by its type, never by its text.
- **A failure of its own carries plain data** (text, numbers, another failure), **never a type from a domain**: the taxonomy belongs to everyone and knows none of them.
- **What a domain does define is the key of its failures** (§5.3): **why** it happened in that domain. A key is not a failure, and that is why a new type is not needed for each reason.

The response is universal and **interface/** resolves by the five types exhaustively. A failure living next to its domain would not enter that resolution: it would be a sixth type, or **interface/** would have to know every domain to know it exists.

### core/uses/: Concrete implementations

It contains the concrete implementations of the contracts defined in rules/. Here lives the logic of the use cases. Everything in uses/ depends on rules/, never the other way around.

```text
core/
└── uses/                                          ← Sub-layer
    ├── services/                                  ← Structure
    │   ├── [domain]/                             ← Domain with several files
    │   │   ├── container/                         ← Generic
    │   │   │   ├── reader_[domain]_service_use.dart
    │   │   │   └── writer_[domain]_service_use.dart
    │   │   └── [domain]_services_uses.dart       ← barrel of the domain
    │   └── services_uses.dart                     ← barrel of the structure
    ├── origins/                                   ← Structure
    │   ├── [domain]/                             ← Domain with a single file
    │   │   └── [domain]_origin_use.dart          ← composite barrel of the Domain
    │   └── origins_uses.dart                      ← barrel of the structure
    ├── adapters/                                  ← Structure
    │   ├── [domain]/                             ← Domain with a single file
    │   │   └── [domain]_adapter_use.dart         ← composite barrel of the Domain
    │   └── adapters_uses.dart                     ← barrel of the structure
    └── uses_core.dart                             ← barrel of the sub-layer
```

| Structure | Responsibility |
|---|---|
| services/ | Concrete implementations of the service rules. They communicate with infra/ to obtain data. They always return ResponseRule\<T>. |
| origins/ | They store the raw data exactly as it returns from infra/, without any transformation. They are the source of truth for the external data within the system. |
| adapters/ | They convert an origin use into a data rule, or vice versa. They are the only point of transformation between the raw data and the domain model. |

### core/infra/: Infrastructure

It implements access to external resources: databases, external APIs, or other infrastructure services. In uses/, infra/ is queried to obtain or persist data. Its Structures are not fixed; they are created according to the needs of the project, one for each external resource the system uses.

```text
core/
└── infra/                                              ← Sub-layer
    ├── [resource_a]/                                    ← Structure (one per external resource)
    │   ├── [domain]/                                  ← Domain with several files
    │   │   ├── container/                              ← Generic
    │   │   │   ├── [something]_[domain]_[resource_a]_infra.dart
    │   │   │   └── [other]_[domain]_[resource_a]_infra.dart
    │   │   └── [domain]_[resource_a]_infras.dart       ← barrel of the domain
    │   └── [resource_a]_infras.dart                     ← barrel of the structure
    ├── [resource_b]/                                    ← Structure
    │   ├── [domain]/                                  ← Domain with a single file
    │   │   └── [domain]_[resource_b]_infra.dart        ← composite barrel of the Domain
    │   └── [resource_b]_infras.dart                     ← barrel of the structure
    └── infra_core.dart                                 ← barrel of the sub-layer
```

### complete core/

```text
core/
├── rules/                                             ← Sub-layer
│   ├── responses/                                     ← Structure
│   │   ├── failures/                                  ← Domain
│   │   │   ├── container/                             ← Generic
│   │   │   │   ├── not_found_failures_response_rule.dart
│   │   │   │   ├── validation_failures_response_rule.dart
│   │   │   │   ├── conflict_failures_response_rule.dart
│   │   │   │   ├── unauthorized_failures_response_rule.dart
│   │   │   │   └── infrastructure_failures_response_rule.dart
│   │   │   └── failures_responses_rules.dart          ← barrel of the domain
│   │   └── responses_rules.dart                       ← composite barrel of the structure
│   │                                                    (ResponseRule, Success, Failure, Unit)
│   ├── data/                                          ← Structure
│   │   ├── [domain]/                                 ← Domain with a single file
│   │   │   └── [domain]_data_rule.dart               ← composite barrel of the Domain
│   │   └── data_rules.dart                            ← barrel of the structure
│   ├── policies/                                      ← Structure
│   │   ├── [domain]/                                 ← Domain with a single file
│   │   │   └── [domain]_policy_rule.dart             ← composite barrel of the Domain
│   │   └── policies_rules.dart                        ← barrel of the structure
│   ├── services/                                      ← Structure
│   │   ├── [domain]/                                 ← Domain with several files
│   │   │   ├── container/                             ← Generic
│   │   │   │   ├── reader_[domain]_service_rule.dart
│   │   │   │   └── writer_[domain]_service_rule.dart
│   │   │   └── [domain]_services_rules.dart          ← barrel of the domain
│   │   └── services_rules.dart                        ← barrel of the structure
│   ├── consumers/                                     ← Structure
│   │   ├── [domain]/                                 ← Domain with a single file
│   │   │   └── [domain]_consumer_rule.dart           ← composite barrel of the Domain
│   │   └── consumers_rules.dart                       ← barrel of the structure
│   └── rules_core.dart                                ← barrel of the sub-layer
├── uses/                                              ← Sub-layer
│   ├── services/                                      ← Structure
│   │   ├── [domain]/
│   │   │   ├── container/
│   │   │   │   ├── reader_[domain]_service_use.dart
│   │   │   │   └── writer_[domain]_service_use.dart
│   │   │   └── [domain]_services_uses.dart           ← barrel of the domain
│   │   └── services_uses.dart                         ← barrel of the structure
│   ├── origins/                                       ← Structure
│   │   ├── [domain]/                                 ← Domain with a single file
│   │   │   └── [domain]_origin_use.dart              ← composite barrel of the Domain
│   │   └── origins_uses.dart                          ← barrel of the structure
│   ├── adapters/                                      ← Structure
│   │   ├── [domain]/                                 ← Domain with a single file
│   │   │   └── [domain]_adapter_use.dart             ← composite barrel of the Domain
│   │   └── adapters_uses.dart                         ← barrel of the structure
│   └── uses_core.dart                                 ← barrel of the sub-layer
├── infra/                                             ← Sub-layer
│   ├── [resource]/                                     ← Structure (one per external resource)
│   │   ├── [domain]/                                 ← Domain
│   │   │   ├── container/                             ← Generic
│   │   │   │   ├── [something]_[domain]_[resource]_infra.dart
│   │   │   │   └── [other]_[domain]_[resource]_infra.dart
│   │   │   └── [domain]_[resource]_infras.dart        ← barrel of the domain
│   │   └── [resource]_infras.dart                      ← barrel of the structure
│   └── infra_core.dart                                ← barrel of the sub-layer
└── core.dart                                          ← barrel of the layer
```

## 4.4 interface/

The interface/ layer is the entry and exit point of the system: it talks to whoever uses it (§4.5), whether a person from a screen or a command line, or another system through an API or a message queue. It receives what is asked of it, passes it to **core/** and delivers what **core/** answers. It is the only layer whose internal structure depends on the framework and platform used. The **core/** remains identical regardless of how **interface/** is implemented.

All implementations of **interface/**, frontend or backend, share two invariant characteristics:

- It always contains a **shared/** sub-layer that centralizes the injections, the only place in the system where it is decided which concrete implementation of a service rule is used.
- It never contains business logic. Everything it needs from **core/** it obtains through the consumers exposed by the injections in **shared/**.

**Beyond that, interface/ has no default containers.** Its sub-layers and its structures are created according to what the project needs, and each implementation document defines its own: a frontend may be organized into screens and layouts; a backend, into routes, handlers or commands ([chapter 3](03-containers.md)). What an implementation document proposes is one valid way of applying the Base in that technology, not the only one: every implementation starts from this Base. The internal structure of **interface/** is the only aspect of Kitsune that is not universal.

What is universal is what **interface/** does. Besides connecting to **core/** through the injections, every **interface/** coordinates use cases, in **logic/**. A backend also has the presenter, which shapes what it delivers. Kitsune says what each one does; the concrete form belongs to each implementation.

### shared/: what is global to interface/

**shared/** is the sub-layer where everything global to **interface/** lives: what does not belong to a single piece (a screen, a route, a command), but is used from several of them or from the whole layer. It is the only sub-layer of **interface/** that exists in every implementation, frontend or backend, and the only one whose name the Base fixes.

It always contains **injections/**, the connection point with **core/**, and it holds the global **logic/** when there is one. The rest of its content is born as needed: a new folder appears in **shared/** when something starts being shared. For example, the components, dialogs or extensions that several screens of a frontend use, or the presenters and the way of responding to a failure that several routes of a backend share.

**What decides whether something goes in shared/ is its scope**, just as in **logic/**: what a single piece uses lives next to it, and what several use lives in **shared/**. **shared/** is neither a catch-all nor an exception to the boundaries: it contains no business logic either. And it is not the shared kernel (§5.10), which belongs to **core/** and is a declaration, not a folder.

### shared/injections/: the connection point between interface/ and core/

The injections are the system's dependency injection mechanism. It is the only place where interface/ instantiates the consumers with their concrete service uses. No other element of interface/ instantiates services directly; it always consumes through the injections in shared/.

The concrete injection mechanism, providers, constructors, or a DI container, varies by technology. What does not vary is its position in the architecture or its responsibility.

### logic/: the coordination of use cases

**logic/** is where **interface/** coordinates the use cases: it consumes one or more consumers through the injections and coordinates them (R34). What it does on top of that depends on who uses the system:

| Type of project | What logic/ does |
|---|---|
| Frontend | It coordinates and, in addition, holds the interface state: what the screen shows and how it changes. |
| Backend | Pure orchestration, with no interface state. The entry point (a route, a command, a message) receives the request, passes it to **logic/** and delivers what comes back. |

Kitsune defines what **logic/** does and where it lives according to its scope, but does not impose the concrete pattern: the state manager in a frontend or the shape of the orchestrator in a backend belong to each implementation.

**The scope decides the location.** The global logic covers what cuts across the whole system and lives in **shared/logic/**. The local logic lives next to what uses it: for example, a screen or a layout in a frontend, or a group of routes or a command in a backend. Which pieces of **interface/** may have a local logic is defined by each implementation.

The boundary is firm: **logic/** only consumes consumers and coordinates, and in frontend it holds the state. Any domain decision must be a service in **core/**, never live in **logic/**, and **logic/** never opens a transaction (R35).

### The presenter: the form of what a backend delivers

**The rule holds for everyone**: the form in which a piece of data is delivered is a matter of delivery and not of domain. It lives in **interface/**, never in the data rule, which stays agnostic of transport (R37).

**In a backend, the piece that fulfils it is the presenter.** The client is another system, and what it receives has a transport form: the body of an HTTP response or a message in a queue. A presenter takes a data rule and produces the form the client expects. Each implementation decides where it lives and what its container is called.

**In a frontend there is no presenter.** The client is the screen itself, which reads the fields of the data rule directly. All that remains of this responsibility is formatting for display, a date for example, and it also lives in **interface/**, in the form each implementation defines (§5.7).

## 4.5 The two borders with the outside

**infra/** is the access to external resources (§4.3) and **interface/** is the entry and exit point of the system (§4.4). Both talk to something outside, and this is what separates them: **the system has two borders with the outside, and each one belongs to a layer.**

- **core/ talks to what the system depends on**: the disk, the database, the operating system, another service. It is the access to external resources of **infra/**, to obtain or store data or to ask it for something, and that is why it works the same in a frontend project as in a backend one. **And it decides the work**: the business rules are its own.
- **interface/ talks to whoever uses the system**: a person, from a screen or a command line, **or another system that consumes it** through an API. It receives what is asked, passes it to **core/**, and delivers what **core/** answers. **It does not decide the work**: it asks for it and delivers it.

| In a car sales and repair shop | Layer |
|---|---|
| The counter: serves the customer and hands over the sold or repaired car | interface/ |
| The parts supplier, the security company: what the shop depends on | core/, in infra/ |
| The shop inside: which repair is due, with which parts, at what price | core/, in its rules |

**core/** delivers nothing to the customer, but it decides the work; the counter delivers it, but does not decide how it was done. **The customer can be another company** that buys with a system of its own: it is still the counter that serves it.

**An outside package**, whose structure the project does not control: if it works with things from both layers but **its output is that of interface/**, it is used directly in **interface/**. The package already does that path on its own, and **core/** never touches **interface/**. **It goes through core/ only if there is a reason**: that the system has to do its own part with its own rules, such as creating its folders or its files with a form of its own. For example, the save-file dialog, opening a link, or playing a video are used in **interface/**; the database, the data paths, and the compressed copies go through **core/**. **And a single gesture can touch both**: a download asks where to save itself with the dialog, in **interface/**, and asks **core/** for the safe name and where it fits in the project.

**What the project implements itself is split by layers**: what belongs to **core/**, to **core/**; the configuration, to **configs/**; and the input and output with whoever uses the system, to **interface/**. **What talks to the operating system**, through whatever way the language offers to call its libraries, **is a resource the system depends on and goes in infra/**, even if what it asks for is not data: for example, in `core/infra/native/`, computing a fingerprint with the system library, changing the window material, or bringing another instance of the application to the front. **The question that decides it is not whether the result is visible, but whether the code depends on the framework of interface/.** What does not depend on it and talks to an external resource is **infra/**.

**What those pieces decide** (whether a link opens, what gets in on paste, which project another instance has open) **belongs to the rules of core/**: **interface/** asks for it and delivers it.
