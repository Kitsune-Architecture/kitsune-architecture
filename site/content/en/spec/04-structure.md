---
source_hash: a108aa37ef545fdeeb7c597ab190ee28eba6fd9e69ef3acaa13aeeb61c89e6d6
title: "4. Project Structure"
---
# 4. Project Structure

This chapter shows what a Kitsune project physically looks like. The directory trees represent the minimum mandatory structure from day one, not the final state of a mature project, but the correct starting point for any project, regardless of its size.

The structure does not change with the context: a small project and a complex one start with exactly the same fixed form (§3.4). What grows over time is the content inside the containers, not the structure that contains them.

## 4.1 Project root

**Where Kitsune applies.** Kitsune orders **the code folder of the project**: the one the language or the framework reserves for the code that is compiled and delivered. In Dart it is `lib/`; in Rust or TypeScript, `src/`; in Java, `src/main/java/`. This documentation calls it `lib/`.

**What is outside that folder is not controlled by Kitsune**: the documentation, the configuration of the repository and of the editor, the folders of each platform, what is compiled, the resources (`assets/`), the data, the tests (§8.1) and the tools. There the project follows the conventions of its ecosystem, and whoever develops it can apply ideas from Kitsune where it suits them, but is not obliged to.

**Packages are outside too, wherever they live.** A package or a library is **a dependency** of the project, and a dependency is **a separate project**, with its own code folder, even if the same team develops it. It can live inside the project's folder, for example in `packages/`, or outside it: where it lives does not change what it is. Its architecture is decided by whoever develops it: another architecture, or a variant of Kitsune designed for packages. A package does not work like an application, so what this documentation fixes for an application does not apply to it as it is. The project uses it like any other external dependency (§4.5).

Every Kitsune project starts from the same root, regardless of whether it is frontend or backend:

```text
lib/
├── configs/
├── core/
├── interface/
└── main.lang (the startup file)
```

The three layers and the startup file are the only elements allowed at the root. No additional containers are added at the same level as configs/, core/ and interface/. All the project code lives inside one of these three layers.

**The startup file** (`main.lang`) is the only file allowed at the root, together with the files the framework requires at that level. It starts the system: it imports the layers, and none of them imports it (R54). What a tool generates, be it a file or a folder, does not count (invisibility rule). No logic, configuration, or domain file lives outside the layers.**

> [!WARNING]
>
> **Rule of the root**
>
> Layers are not added. Layers are not renamed. Layers are not merged.
>
> The root always has exactly these three containers.

## 4.2 configs/

The configs/ layer contains all the global technical configuration of the system. It is the first one to run and depends on no other layer (R55): uses/, infra/ and interface/ read it, and rules/ does not (R31). The containers the project creates hang directly from configs/, one per type of configuration, and from each one, its domains (R2). The project writes in its `kitsune.json` what each one holds (§8.5).

```text
configs/                                              ← layer
├── constants/                                        ← structure
│   ├── [domain]/                                     ← domain with a single file
│   │   └── [domain]_constant_config.dart             ← composite barrel of the domain
│   └── constants_configs.dart                        ← barrel of the structure
├── environments/                                     ← structure (if there are several environments)
│   ├── [domain]/                                     ← domain with several files
│   │   ├── container/                                ← generic
│   │   │   ├── dev_[domain]_environment_config.dart
│   │   │   └── prod_[domain]_environment_config.dart
│   │   └── [domain]_environments_configs.dart        ← barrel of the domain
│   └── environments_configs.dart                     ← barrel of the structure
├── loggers/                                          ← structure (if the project needs it)
│   ├── [domain]/                                     ← domain with a single file
│   │   └── [domain]_logger_config.dart               ← composite barrel of the domain
│   └── loggers_configs.dart                          ← barrel of the structure
└── configs.dart                                      ← barrel of the layer
```

The freedom of configs/ is structural, not conceptual. The structures the project needs can be created, but each one must have a clear, global technical responsibility. No business logic or configuration specific to a functional domain lives here.

**configs/ reads the environment the system starts with**: the environment variables, the compile-time definitions, the arguments and the working folder. The configuration comes from there, and on a server it is the way to give each deployment its values. **It never reads a file or the network**: a configuration file is a source, and it is read through **core/** (§4.5). What the environment is read with depends on the technology.

## 4.3 core/

The core/ layer is the heart of the system. It contains all the business logic, the domain contracts, the concrete implementations, and infrastructure access. **It does not know interface/** (R12) **and does not depend on the type of interface**: its form and its flow are the same in a frontend project and in a backend one (§5.11). **What knows no technology is rules/** (R31). uses/ and infra/ implement it with the technology the project chose (§4.5): that of its data and, from the framework, only what the project declares as belonging to both layers, for the part they use.

**core/ has three fixed containers: rules/, uses/ and infra/.**

### 4.3.1 core/rules/: Domain abstractions

It defines the system's contracts. It is the purest core of Kitsune: it imports no framework or implementation detail. Everything living here is agnostic to the execution environment.

```text
core/
└── rules/                                             ← first level of core/
    ├── responses/                                     ← structure
    │   ├── failures/                                  ← domain
    │   │   ├── container/                             ← generic
    │   │   │   ├── not_found_failures_response_rule.dart
    │   │   │   ├── validation_failures_response_rule.dart
    │   │   │   ├── conflict_failures_response_rule.dart
    │   │   │   ├── unauthorized_failures_response_rule.dart
    │   │   │   └── infrastructure_failures_response_rule.dart
    │   │   └── failures_responses_rules.dart          ← composite barrel of the domain (FailuresResponseRule)
    │   └── responses_rules.dart                       ← composite barrel of the structure
    │                                                     (ResponseRule, Success, Failure, Unit)
    ├── data/                                          ← structure
    │   ├── [domain]/                                  ← domain with a single file
    │   │   └── [domain]_data_rule.dart                ← composite barrel of the domain
    │   └── data_rules.dart                            ← barrel of the structure
    ├── policies/                                      ← structure
    │   ├── [domain]/                                  ← domain with a single file
    │   │   └── [domain]_policy_rule.dart              ← composite barrel of the domain
    │   └── policies_rules.dart                        ← barrel of the structure
    ├── services/                                      ← structure
    │   ├── [domain]/                                  ← domain with several files
    │   │   ├── container/                             ← generic
    │   │   │   ├── reader_[domain]_service_rule.dart
    │   │   │   └── writer_[domain]_service_rule.dart
    │   │   └── [domain]_services_rules.dart           ← barrel of the domain
    │   └── services_rules.dart                        ← barrel of the structure
    ├── consumers/                                     ← structure
    │   ├── [domain]/                                  ← domain with a single file
    │   │   └── [domain]_consumer_rule.dart            ← composite barrel of the domain
    │   └── consumers_rules.dart                       ← barrel of the structure
    └── rules_core.dart                                ← barrel of rules/
```

| Structure | Responsibility |
|---|---|
| responses/ | System's algebraic response type (ResponseRule\<T>, SuccessResponseRule, FailureResponseRule, and Unit) together with the typed-failure taxonomy. It is not divided by functional domain: the base type lives in the composite barrel of the structure and the failures in a Domain of their own. |
| data/ | Data rules: clean domain models. The internal entities of the system, already transformed from the raw data. |
| policies/ | Policy rules: the pure business rules of a domain. They decide over data rules and simple values and return data rules and simple values. They do not access infra/, have no state, do not know the framework and do not produce the universal response. |
| services/ | Service interfaces. They define the contract that every concrete implementation must fulfill. |
| consumers/ | Consumers: classes that encapsulate the use of a service rule, or that coordinate several (§2.3). They depend on the abstraction and receive the concrete implementation when instantiated via injection. |

### 4.3.2 core/rules/responses/: universal response and typed failures

**responses/** holds the system's algebraic response type and the failure taxonomy. The response is the universal return type: every core operation responds through it.

The failure is not a simple text message, it is a type. The base taxonomy, with cases such as not found, validation, conflict, unauthorized, and infrastructure error, lets interface/ decide the presentation according to the type of failure and exhaustively, instead of comparing fragile text strings. The failed response wraps one of these types.

**responses/** is organized with Kitsune's container mechanisms: its composite barrel has the response type and re-exports the **failures/** domain, with the failure taxonomy.

```text
core/
└── rules/
    └── responses/                                    ← structure
        ├── failures/                                 ← domain
        │   ├── container/                            ← generic
        │   │   ├── not_found_failures_response_rule.dart
        │   │   ├── validation_failures_response_rule.dart
        │   │   ├── conflict_failures_response_rule.dart
        │   │   ├── unauthorized_failures_response_rule.dart
        │   │   └── infrastructure_failures_response_rule.dart
        │   └── failures_responses_rules.dart         ← composite barrel of the domain (FailuresResponseRule)
        └── responses_rules.dart                      ← composite barrel of the structure
                                                        (ResponseRule, Success, Failure, Unit)
```

The failures of the taxonomy are global and are not divided by domain. **A failure of your own always refines one of the five base types**: it is one of them, said more precisely. **It lives in the taxonomy, next to them, and there is no sixth type** (R30).

- **Whoever resolves by the five types notices nothing**: a failure of your own is still, for example, a conflict. Whoever needs more precision tells it apart by its type, never by its text.
- **A failure of your own carries simple data** (text, numbers, another failure), **never a type of a domain**: the taxonomy belongs to everyone and knows none of them.
- **What a domain does define is the key of its failures** (§5.3): **why** it happened in that domain. A key is not a failure, and that is why no new type is needed for each reason.

The response is universal and **interface/** resolves by the five types exhaustively. A failure that lived next to its domain would not take part in that resolution: it would be a sixth type, or **interface/** would have to know each domain to know it exists.

### 4.3.3 core/uses/: Concrete implementations

It contains the concrete implementations of the contracts defined in rules/. Here lives the logic of the use cases. Everything in uses/ depends on rules/, never the other way around.

```text
core/
└── uses/                                          ← first level of core/
    ├── services/                                  ← structure
    │   ├── [domain]/                              ← domain with several files
    │   │   ├── container/                         ← generic
    │   │   │   ├── reader_[domain]_service_use.dart
    │   │   │   └── writer_[domain]_service_use.dart
    │   │   └── [domain]_services_uses.dart        ← barrel of the domain
    │   └── services_uses.dart                     ← barrel of the structure
    ├── origins/                                   ← structure
    │   ├── [domain]/                              ← domain with a single file
    │   │   └── [domain]_origin_use.dart           ← composite barrel of the domain
    │   └── origins_uses.dart                      ← barrel of the structure
    ├── adapters/                                  ← structure
    │   ├── [domain]/                              ← domain with a single file
    │   │   └── [domain]_adapter_use.dart          ← composite barrel of the domain
    │   └── adapters_uses.dart                     ← barrel of the structure
    └── uses_core.dart                             ← barrel of uses/
```

| Structure | Responsibility |
|---|---|
| services/ | Concrete implementations of the service rules. They communicate with infra/ to obtain data. They always return ResponseRule\<T>. |
| origins/ | They store the raw data exactly as it returns from infra/, without any transformation. They are the source of truth for the external data within the system. |
| adapters/ | They convert an origin use into a data rule and, when writing, a data rule into a write origin (§5.5). They are the only point of transformation between the raw data and the domain model. |

### 4.3.4 core/infra/: Infrastructure

It implements access to external resources: databases, external APIs, or other infrastructure services. In uses/, infra/ is queried to obtain or persist data. Its structures are not fixed: they are created according to the needs of the project, one for each external resource the system uses, and the project writes in its `kitsune.json` which resource each one is (§8.5).

```text
core/
└── infra/                                              ← first level of core/
    ├── [resource_a]/                                   ← structure (one per external resource)
    │   ├── [domain]/                                   ← domain with several files
    │   │   ├── container/                              ← generic
    │   │   │   ├── [something]_[domain]_[resource_a]_infra.dart
    │   │   │   └── [other]_[domain]_[resource_a]_infra.dart
    │   │   └── [domain]_[resource_a]_infra.dart        ← barrel of the domain
    │   └── [resource_a]_infra.dart                     ← barrel of the structure
    ├── [resource_b]/                                   ← structure
    │   ├── [domain]/                                   ← domain with a single file
    │   │   └── [domain]_[resource_b]_infra.dart        ← composite barrel of the domain
    │   └── [resource_b]_infra.dart                     ← barrel of the structure
    └── infra_core.dart                                 ← barrel of infra/
```

**The barrels of infra/ say `infra`, not `infras`**: a barrel writes its containers as they are (R11), and the container is called `infra/`. Since `infra` is the same in the singular, what keeps the barrel of a domain and the files of its `container/` from being confused is not that, but that each file of the `container/` carries in front what sets it apart (§6.2): `[domain]_[resource_a]_infra` is the barrel, and `[something]_[domain]_[resource_a]_infra`, one of its files.

### 4.3.5 The complete core/

```text
core/
├── rules/                                             ← first level of core/
│   ├── responses/                                     ← structure
│   │   ├── failures/                                  ← domain
│   │   │   ├── container/                             ← generic
│   │   │   │   ├── not_found_failures_response_rule.dart
│   │   │   │   ├── validation_failures_response_rule.dart
│   │   │   │   ├── conflict_failures_response_rule.dart
│   │   │   │   ├── unauthorized_failures_response_rule.dart
│   │   │   │   └── infrastructure_failures_response_rule.dart
│   │   │   └── failures_responses_rules.dart          ← composite barrel of the domain (FailuresResponseRule)
│   │   └── responses_rules.dart                       ← composite barrel of the structure
│   │                                                    (ResponseRule, Success, Failure, Unit)
│   ├── data/                                          ← structure
│   │   ├── [domain]/                                  ← domain with a single file
│   │   │   └── [domain]_data_rule.dart                ← composite barrel of the domain
│   │   └── data_rules.dart                            ← barrel of the structure
│   ├── policies/                                      ← structure
│   │   ├── [domain]/                                  ← domain with a single file
│   │   │   └── [domain]_policy_rule.dart              ← composite barrel of the domain
│   │   └── policies_rules.dart                        ← barrel of the structure
│   ├── services/                                      ← structure
│   │   ├── [domain]/                                  ← domain with several files
│   │   │   ├── container/                             ← generic
│   │   │   │   ├── reader_[domain]_service_rule.dart
│   │   │   │   └── writer_[domain]_service_rule.dart
│   │   │   └── [domain]_services_rules.dart           ← barrel of the domain
│   │   └── services_rules.dart                        ← barrel of the structure
│   ├── consumers/                                     ← structure
│   │   ├── [domain]/                                  ← domain with a single file
│   │   │   └── [domain]_consumer_rule.dart            ← composite barrel of the domain
│   │   └── consumers_rules.dart                       ← barrel of the structure
│   └── rules_core.dart                                ← barrel of rules/
├── uses/                                              ← first level of core/
│   ├── services/                                      ← structure
│   │   ├── [domain]/
│   │   │   ├── container/
│   │   │   │   ├── reader_[domain]_service_use.dart
│   │   │   │   └── writer_[domain]_service_use.dart
│   │   │   └── [domain]_services_uses.dart            ← barrel of the domain
│   │   └── services_uses.dart                         ← barrel of the structure
│   ├── origins/                                       ← structure
│   │   ├── [domain]/                                  ← domain with a single file
│   │   │   └── [domain]_origin_use.dart               ← composite barrel of the domain
│   │   └── origins_uses.dart                          ← barrel of the structure
│   ├── adapters/                                      ← structure
│   │   ├── [domain]/                                  ← domain with a single file
│   │   │   └── [domain]_adapter_use.dart              ← composite barrel of the domain
│   │   └── adapters_uses.dart                         ← barrel of the structure
│   └── uses_core.dart                                 ← barrel of uses/
├── infra/                                             ← first level of core/
│   ├── [resource]/                                    ← structure (one per external resource)
│   │   ├── [domain]/                                  ← domain
│   │   │   ├── container/                             ← generic
│   │   │   │   ├── [something]_[domain]_[resource]_infra.dart
│   │   │   │   └── [other]_[domain]_[resource]_infra.dart
│   │   │   └── [domain]_[resource]_infra.dart         ← barrel of the domain
│   │   └── [resource]_infra.dart                      ← barrel of the structure
│   └── infra_core.dart                                ← barrel of infra/
└── core.dart                                          ← barrel of the layer
```

## 4.4 interface/

The interface/ layer is the point of entry and exit of the system: it talks to whoever uses it (§4.5), be it a person from a screen or a command line, or another system through an API or a message queue. It receives what is asked, passes it to **core/** and delivers what **core/** answers. It is the only layer whose internal form is decided by the project. **core/** stays identical no matter how **interface/** is organized.

**interface/ complies with the Base like any other layer**: its containers, its barrels, where you go in by, its names and the direction of its dependencies follow the same rules as in **configs/** and in **core/** (chapters 3 and 6).

### 4.4.1 The border with core/

**The only thing the Base fixes inside interface/ is how it talks to core/:**

- **The consumers are the entrance to core/** (R13). **interface/** does not reach **core/** any other way: it uses the consumers, and what they receive and return, the data rules and the universal response.
- **An injection is where that communication is created**: it instantiates a consumer with the service uses it needs. It is the only place in the system that decides which implementation is used (R14), and it lives in the **injections/** container, the only one of **interface/** the Base names.
- **Everything in interface/ that needs core/ receives the consumer from an injection.** Nothing else in **interface/** instantiates a consumer or a service.

**And what interface/ never does**, however it is organized:

- **Implement business logic or make business decisions.** The rules of the product belong to **core/** (R41): **interface/** asks and delivers.
- **Open a transaction.** Atomicity is a method of a service use (R35).
- **Show the message of a failure.** What the person sees is written by **interface/** from the failure, never from its message (§5.3).
- **Use a data package.** What brings or stores data goes through **core/** (§4.5).

### 4.4.2 The rest is the project's

**Outside the border, interface/ has no default form.** Which containers it has, what they are called and how they nest; whether the coordination lives next to each screen or is shared; whether there are layouts, pages, routes or commands. **The project writes the form it chooses in its map** (§8.5): what each container is, what it holds and what it is for; the tests check **interface/** against it, and whoever arrives at the project, a person or an agent, knows where each thing goes. A container can be called `pages/` or `screens/`, `logic/` or `state/`, `components/` or `widgets/`: **what counts is that it follows the rules of the containers, of the names and of the border**, not what it is called or how it is organized.

**Recommended forms are followed, not imposed.** Kitsune recommends forms of **interface/** for a type of interface, like [Kitsune for screens](../implementations/screens/kitsune-screens.md), which hold in any technology. **A project that follows one copies its map** (§8.5) **and says so in the note of `interface`**; the tests then check it against that map, as against any other. A recommended form starts from the Base: **it cites its rules by their number, never repeats them in its own words, and does not change it** (§1.4).

**How it applies in a technology** (what its framework, its language and some packages bring) **is taught by its tutorial and its example**, which are not normative.

**No norm names a third-party package.** A package has its versions, its changes and its incompatibilities, and Kitsune controls none of them. What can only be said with a package goes in a tutorial.

### 4.4.3 injections/: the connection point between interface/ and core/

The injections are the system's dependency injection mechanism. It is the only place where interface/ instantiates the consumers with their concrete service uses. No other element of **interface/** instantiates services directly: it always consumes through the injections.

**There is a single injections/ container, and it lives at the global level** (R1). The injections are global to the whole layer: any container of **interface/** may need them. That is why they live at the global level, where any container of **interface/** reaches them. There are two such places, and the project chooses:

- **directly in interface/**: `interface/injections/`;
- **directly in the container where the project gathers what is global**: `interface/shared/injections/`, or whatever name that container has, which the project writes in its map, in `kitsune.json` (§8.5).

Never inside a screen, a route, a command or any other container. That way they are found the same in every project, and a test checks that there is only one, in one of those two places, and that there is no other place where the communication with **core/** is created (§8.4).

The concrete injection mechanism, providers, constructors, or a DI container, varies by technology. What does not vary is its position in the architecture or its responsibility.

### 4.4.4 What is global in interface/

What does not belong to a single piece (a screen, a route, a command), but is used from several or from the whole layer, **is placed by the project where it decides**: for example, in a `shared/` or `common/` container, which can also hold **injections/**. The Base does not require that container or name it, and **the project decides what is global**: the components or dialogs several screens of a frontend use, or the presenters and the way of answering a failure that several routes of a backend share.

What is global is not an exception to the borders: it does not hold business logic either. And it is not the shared kernel (§5.10), which belongs to **core/** and is a declaration, not a container.

### 4.4.5 The logic: the coordination of use cases

**Every interface/ coordinates use cases**: it receives from the injections the consumers it needs and coordinates them (R34). This documentation calls the piece that does it **the logic**. **Its container, its name and where it lives are decided by the project**: next to the screen, the route or the command that uses it, or with what is global to the layer if several use it. What it does depends on who uses the system:

| Type of project | What the logic does |
|---|---|
| Frontend | It coordinates and, besides, keeps the state of the interface: what the screen shows and how it changes. |
| Backend | Pure orchestration, with no interface state. The entry point (a route, a command, a message) receives the request, passes it to the logic and delivers what comes back. |

Kitsune does not impose the concrete pattern: the state manager in a frontend or the form of the orchestrator in a backend are the project's.

**They are two levels of coordination.** The logic coordinates use cases: it calls one or several consumers and combines what they return. A coordinating consumer (§2.3) coordinates, inside **core/**, a single use case that needs several services, of its domain or of others; to the logic it is one more consumer.

The border is firm: **the logic only uses the consumers the injections give it, and coordinates them**, and in a frontend it keeps the state. Any domain decision must be a service in **core/**, never live in the logic, and the logic never opens a transaction (R35).

### 4.4.6 The presenter: the form of what a backend delivers

**The rule holds for everyone**: the form in which a piece of data is delivered is a matter of delivery and not of the domain. It lives in **interface/**, never in the data rule, which stays agnostic of the transport (R37).

**In a backend, the piece that fulfills it is the presenter.** The client is another system, and what it receives has a transport form: the body of an HTTP response or a message in a queue. A presenter takes a data rule and produces the form the client expects. The project decides where it lives and what its container is called.

**In a frontend there is no presenter.** The client is the screen itself, which reads the fields of the data rule directly. All that is left of this responsibility is formatting for display, for example a date, and that also lives in **interface/** (§5.7).

## 4.5 The two borders with the outside

**infra/** is the access to external resources (§4.3) and **interface/** is the point of entry and exit of the system (§4.4). Both talk to something outside, and this is what separates them: **the system has two borders with the outside, and each one belongs to a layer.**

- **core/ talks to what the system depends on**: the disk, the database, the operating system, another service. It is the access to external resources of **infra/**, to get or store data or to ask it for something, and that is why it works the same in a frontend project as in a backend one. **And it decides the work**: the business rules are its own.
- **interface/ talks to whoever uses the system**: a person, from a screen or a command line, **or another system that consumes it** through an API. It receives what is asked, passes it to **core/** and delivers what **core/** answers. **It does not decide the work**: it asks for it and delivers it.

| In a workshop that sells and repairs cars | Layer |
|---|---|
| The front desk: it attends to the client and hands over the car sold or repaired | interface/ |
| The parts supplier, the security company: what the workshop depends on | core/, in infra/ |
| The workshop inside: which repair is due, with which parts, at what price | core/, in its rules |

**core/** delivers nothing to the client, but it decides the work; the front desk delivers it, but does not decide how it was done. **The client can be another company** that buys with a system of its own: it is still the front desk that attends to it.

**An outside package**, whose structure the project does not control: if it works with what belongs to both layers but **its output is that of interface/**, it is used directly in **interface/**. The package already travels that path on its own, and **core/** never touches **interface/**. **It goes through core/ only if there is a reason**: that the system has to do its part with its own rules, like creating its folders or its files with a form of its own. For example, the save-file dialog, opening a link or playing a video are used in **interface/**; the database, the paths of the data and the compressed backups go through **core/**. **And a single gesture can touch both**: a download asks where to be saved with the dialog, in **interface/**, and asks **core/** for the safe name and for where it goes in the project.

**Each outside package goes in the layer of its work** (R31), and the project declares the layer of each one it imports, with its reason (§8.4). **The libraries of the language itself count the same**: the one that reads the disk is a data one, and the one that paints belongs to the interface. **And what a generated file brings counts for whoever imports it**: a generated file does not count for the structure (§3.2.2), but what it imports from outside belongs to whoever uses it. Otherwise, any generator would be a door to use a package in a layer that is not its own.

| What the package does | Where it is used |
|---|---|
| It brings or stores data: the database, the network, the disk, a format | **core/**, in **infra/** and in **uses/** |
| It is the technology of the interface: painting, the state of the screen, the routes, the dialogs | **interface/** and the startup files (R54) |
| It is pure: it touches neither data nor platform (collections, text) | Any layer, **rules/** included |

**configs/** only uses pure packages, and what reads the environment the system starts with (§4.2), with whatever its technology provides. **interface/ never uses a data package**: nothing skips **core/**. **A package that touches the interface and also the data is evaluated one by one**, and its declaration says which part is used: only the interface one (of a file picker, the dialog; the chosen path goes to **core/**), or a whole journey whose output belongs to the interface (showing a document, playing a video), of which **core/** decides the file; or a journey of the interface that **leaves a file where core/ tells it**, and which afterwards only **core/** reads, moves or deletes (saving the page on display as a PDF). If it is none of the three, it is wrapped in the layer it belongs to or replaced with another. **What nobody imports is not declared**, like a native library or a font: it cannot be in a layer that is not its own.

**A package of your own counts as an outside one** if it is apart, with its own manifest, and does not know the project: it imports nothing of it and does not use its types. If it knows it, it is code of the project in another folder, and it is distributed by layers like the rest.

**What the project implements itself is distributed by layers**: what belongs to **core/**, to **core/**; the configuration, to **configs/**; and the entry and exit with whoever uses the system, to **interface/**. **What talks to the operating system**, by whatever way the language offers to call its libraries, **is a resource the system depends on and goes in infra/**, even if what it asks for is not data: for example, in `core/infra/native/`, computing a hash with the system's library, changing the material of the window or bringing another instance of the application to the front. **The question that decides it is not whether the result is seen, but whether the code depends on the framework of interface/.** What does not depend on it and talks to an external resource is **infra/**.

**What those pieces decide** (whether a link is opened, what goes in when pasting, which project another instance has open) **belongs to the rules of core/**: **interface/** asks for it and delivers it.

### 4.5.1 What does not fit with Kitsune

A library does not fit with Kitsune because of what it does, not because of its name. **What makes it clash** is one of these things, and each one breaks a rule:

| What the library does | What it breaks |
|---|---|
| It imposes its own structure of folders or layers | The containers and the fixed form (chapter 3, §4.1) |
| It reads the source from the interface: a piece that makes the query, a loader that reads the disk or the network | R13: **interface/** only reaches **core/** through the consumers |
| A model that saves itself, or that the interface has to use in order to paint | R31 and the table above: the data does not know its technology, and **interface/** never uses a data package |
| A global locator called from anywhere | §4.4: the injections are the only place that decides which service is used. **It fits if it is used only from there** |
| It mixes interface and data with no parts that can be separated | None of the three ways of using a package of two layers |
| It asks for the rules of the product to live in its interface pieces | §4.4 and R41: business logic belongs to **core/** |

**What is done with it**: it is wrapped in the layer it belongs to, only the part that fits is used, or it is replaced with another. **The names of the libraries that clash do not go in a norm**, because they change: the tutorials teach them, with the version they were checked with.
