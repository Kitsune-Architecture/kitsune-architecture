---
source_hash: 2ea230a18d3b26de6bebf40e75409eb627e0672a67246bfe328668229987f62f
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
    │   │   ├── [domain]_data_rule.dart               ← goes directly, no container/
    │   │   └── [domain]_data_rules.dart              ← barrel of the domain
    │   └── data_rules.dart                            ← barrel of the structure
    ├── services/                                      ← Structure
    │   ├── [domain]/                                 ← Domain with several files
    │   │   ├── container/                             ← Generic
    │   │   │   ├── reader_[domain]_service_rule.dart
    │   │   │   └── writer_[domain]_service_rule.dart
    │   │   └── [domain]_services_rules.dart          ← barrel of the domain
    │   └── services_rules.dart                        ← barrel of the structure
    ├── consumers/                                     ← Structure
    │   ├── [domain]/                                 ← Domain with a single file
    │   │   ├── [domain]_consumer_rule.dart           ← goes directly, no container/
    │   │   └── [domain]_consumers_rules.dart         ← barrel of the domain
    │   └── consumers_rules.dart                       ← barrel of the structure
    └── rules_core.dart                                ← barrel of the sub-layer
```

| Structure | Responsibility |
|---|---|
| responses/ | System's algebraic response type (ResponseRule\<T>, SuccessResponseRule, FailureResponseRule, and Unit) together with the typed-failure taxonomy. It is not split by functional domain: the base type lives in the composite barrel of the structure and the failures in their own Domain. |
| data/ | Data rules: clean domain models. The internal entities of the system, already transformed from the raw data. |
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

The failures in the base taxonomy are global and are not split by domain. A domain can define its own specific failures when it needs to, and in that case they live next to the domain.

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

The interface/ layer is the entry and exit point of the system. It is the only layer that varies significantly between technologies; its internal structure depends on the framework and platform used. The core/ remains identical regardless of how interface/ is implemented.

All implementations of interface/ share two invariant characteristics:

- It always contains a shared/ sub-layer that centralizes the injections, the only place in the system where it is decided which concrete implementation of a service rule is used.
- It never contains business logic. Everything it needs from core/ it obtains through the consumers exposed by the injections in shared/.

The rest of the sub-layers are defined by each technological implementation according to its needs. The internal structure of interface/ is the only aspect of Kitsune that is not universal; it is specific to each implementation document.

### shared/injections/: the connection point between interface/ and core/

The injections are the system's dependency injection mechanism. It is the only place where interface/ instantiates the consumers with their concrete service uses. No other element of interface/ instantiates services directly; it always consumes through the injections in shared/.

The concrete injection mechanism, providers, constructors, or a DI container, varies by technology. What does not vary is its position in the architecture or its responsibility.

### shared/logic/: coordination and presentation state

**logic/** is the home of use-case coordination and interface state. It consumes one or more consumers through their injections and coordinates them. In frontend, it also manages the interface state. Kitsune defines where the state lives and what its responsibility is, but does not impose the concrete pattern, which is specific to the **interface/** technology.

**logic/** exists at two scopes, and the rule is that the scope decides the location. The global logic lives in **shared/** and covers the cross-cutting concerns. The local logic lives co-located where its scope is: in a standalone page, in a layout, or in a page of a layout.

| Scope | Location |
|---|---|
| Global | interface/shared/logic/, for state and coordination cross-cutting to the whole application. |
| Local to a page | Inside the standalone page that uses it. |
| Local to a layout | Inside the layout that uses it. |
| Local to a page of a layout | Inside that specific page of the layout. |

The boundary is firm: logic/ only consumes consumers and coordinates, and in frontend it holds the state. Any domain decision must be a service in core/, never live in logic/.

### presenters/: the output toward the client

The form the external client sees, for example the body of an HTTP response, is a matter of delivery and not of domain. It lives in interface/, never in the data rule, which stays agnostic of transport. A presenter takes a data rule and produces the output form the client expects.
