---
source_hash: 3d404d1a9acc7f372654fd83f7865010b5049503a5fc0f88a9ecb56f2bda4612
title: "Glossary"
---
# Glossary

This glossary gathers the technical terms specific to Kitsune and the architectural concepts used throughout the document. Each entry ends with the related terms and the chapter where the concept is developed in detail.

The terms are grouped in three sections, each one in alphabetical order: the fundamental ones, those added in version 2 and those added in version 3.

## Fundamental terms

### Adapter Use

Element of core/uses/adapters/ responsible for transforming an Origin Use into a Data Rule, and the raw data of a single value into a value of the language. When writing it converts the Data Rule into a write origin, different from the read one, with only the fields that are written (R32). It has no state, does not access infra/, and makes no business decisions. It is the only point of transformation between the raw data and what core/ delivers: everything that comes out of infra/ toward the response passes through it, however much data there is. What it cannot convert it does not invent: it declares it.

*See also: Origin Use, Data Rule, Service Use. Chapter [5](05-data-flow.md).*

### Barrel file

Or **barrel**. File that acts as the only public access point to a container. It re-exports the elements of the container that must be accessible from outside. Every named container has a barrel, always, no matter how many children it has. Its name follows the same deterministic positional rule as the rest of the system's files.

*See also: Normal barrel, Composite barrel, Generic Container. Chapter [3](03-containers.md).*

### Composite barrel

Type of barrel that, besides re-exporting internal elements, contains main code of its own.

It is used when the container has an identifiable central element that acts as an access point, for example the root widget of the app, the main router or the widget of a layout. The single file of a named container is also a composite barrel: when it has a single real file, that file is both the element and the public access point, and no separate barrel is created.

*See also: Barrel file, Normal barrel. Chapter [3](03-containers.md).*

### configs/

Layer that contains all the global technical configuration of the system. The containers the project creates hang directly from it, one per type of configuration, and from each one, its domains. No business logic lives in configs/. It depends on no layer (R55): uses/, infra/ and interface/ read it, and rules/ does not (R31).

*See also: Layer, Structure. Chapter [4](04-structure.md).*

### Consumer Rule

Concrete class that encapsulates the use case and acts as the public interface of core/ toward interface/. It groups the methods interface/ can invoke. It asks for its Service Rules in the constructor, and an injection gives it the Service Uses that implement them: it never instantiates them on its own. Every access from interface/ to core/ passes through a Consumer Rule. It is a single element with two types, which live in the same place and are created the same way: the one-to-one, which receives the Service Use of its Service Rule and exists if interface/ uses it, and the coordinator, which receives those of several (§2.3).

*See also: Service Rule, Injection, Entry point, Coordinating consumer. Chapter [5](05-data-flow.md).*

### Container

Central concept of Kitsune. In Kitsune, everything is a container: any folder of the code folder. There are two types: the named container and the generic one, container/. Layer, structure and domain are words that say the role of a container, not different types.

*See also: Named container, Generic Container, Fixed form. Chapter [3](03-containers.md).*

### container/

Mandatory name of the Generic Container. Every terminal container is called exactly container/, with no variations. It is created only when there is more than one real file to group. It has no barrel of its own.

*See also: Generic Container, Invisibility rule. Chapter [3](03-containers.md).*

### core/

Layer that contains all the business logic, the domain contracts, the concrete implementations, and infrastructure access. It does not know interface/, and its form and its flow are the same in a frontend and in a backend. What knows no technology is rules/; uses/ and infra/ are its implementation with one. It does not write sentences for people. It has three fixed containers: rules/, uses/ and infra/.

*See also: rules/, uses/, infra/, Layer. Chapter [4](04-structure.md).*

### Data Rule

Clean domain model of the system. It represents the entity already transformed from the raw data. It is the type that travels inside the ResponseRule\<T> and the one that interface/ receives and consumes. It has no business logic, does not access infra/, does not depend on frameworks. Private constructor, semantic factories and, if it is edited, copyWith. The stored form of its values lives in it.

*See also: Origin Use, Adapter Use, ResponseRule\<T>, Policy Rule. Chapter [5](05-data-flow.md).*

### Domain

Word for a named container that groups by what it names: in rules/ and in uses/, a concept of the business; in infra/ and in configs/, what it groups (tables/, log/, styles/). It is not a type: it follows the rules of every named container. In core/ and configs/ it always hangs from a structure (R2), and it is what the rules between domains talk about. It can contain sub-domains. Examples: auth/, tasks/, tables/, log/.

*See also: Structure, Named container, Domain recursion. Chapter [3](03-containers.md).*

### Domain recursion

A domain can contain other domains (sub-domains), as deep as the business asks for. It is only justified when there is a clear functional distinction between the sub-domains, not by size or organizational convenience.

*See also: Domain. Chapter [3](03-containers.md).*

### Entry point

Element of interface/ that starts the data flow. It receives the action or the request from outside, passes it to the logic, which invokes the consumer through the injection, and delivers what comes back. It does not implement business logic. In a frontend it is usually the same piece as the logic; in a backend it is a route, a command or a message listener.

*See also: Logic, Consumer Rule, Injection, ResponseRule\<T>, Startup file. Chapter [5](05-data-flow.md).*

### FailureResponseRule\<T>

Subtype of ResponseRule\<T> that represents a failed operation. It wraps a typed failure from the taxonomy (FailuresResponseRule), which interface/ resolves by its type and, if it has one, by its key. The failure's message is technical and optional: it serves the log and is never shown. It is returned from the Service Use when an operation fails, whether due to a business error or a captured exception.

*See also: ResponseRule\<T>, SuccessResponseRule\<T>, resolve(), Typed failure, Failure key. Chapter [5](05-data-flow.md).*

### Generic Container

One of the two types of container. It is always named container/. It is the terminal level: it only contains files, never other containers. It has no barrel of its own: its files are re-exported from the barrel of the container that holds it. It is created only when there is more than one real file to group; generated files do not count.

*See also: container/, Invisibility rule, Barrel file. Chapter [3](03-containers.md).*

### infra/

Fixed container of core/ that implements the access to external resources: databases, external APIs, secure storage. It is the only part of the system that accesses these resources directly, including the files, the system clock and randomness (R51), and it does not hand them over: it gives values, types of its own, of a pure package or of format. Only the Service Uses access infra/: no other element of the system knows it. Its structures are created according to the needs of the project.

*See also: core/, Service Use. Chapter [4](04-structure.md).*

### Injection

Mechanism that instantiates the Consumer Rule with the concrete Service Uses it needs and exposes it so that the logic of interface/ can consume it. It lives in the only injections/ container of interface/, at the global level: interface/injections/ or, for example, interface/shared/injections/. It is the only place in the system where it is decided which concrete implementation of a Service Rule is used. It contains no business logic or conditions: it only instantiates and composes.

*See also: Consumer Rule, Service Use, Logic. Chapter [4](04-structure.md).*

### interface/

Layer that connects the outside with core/ without core/ knowing anything about the outside. Its internal form is decided by the project, which writes it in its map. It always contains an injections/ container, at the global level, and reaches core/ only through the consumers. It never contains business logic. It is the one that talks to the person, and therefore the one that decides how to say a failure.

*See also: Layer, core/, Injection, Entry point. Chapter [4](04-structure.md).*

### Invisibility rule

The files generated automatically by tools (for example, in Dart, .g.dart, .freezed.dart or .mocks.dart) are invisible for structural purposes in Kitsune: they do not count to determine whether container/ is needed or to decide whether a parent container needs a barrel. They still exist on disk, and that is why a container with a single file of its own is still a folder.

*See also: container/, Barrel file. Chapter [3](03-containers.md).*

### Kitsune

Structural organization architecture for software projects. Its purpose is to define precisely where each element of the system lives, what responsibility it has, and how it relates to the others, independently of the language, the framework, or the technology used.

*See also: Container. Chapter [1](01-introduction.md).*

### Layer

One of the three containers at the root of the code folder, in the fixed form. A Kitsune project has exactly three layers: configs/, core/, and interface/. The layers are fixed and cannot be added, renamed, or merged. Each layer has a distinct global responsibility: technical configuration, business logic, and interface with the outside.

*See also: core/, configs/, interface/. Chapter [3](03-containers.md).*

### Normal barrel

Type of barrel that only re-exports internal elements, without containing code of its own. It is the standard case for the vast majority of containers in Kitsune.

*See also: Barrel file, Composite barrel. Chapter [3](03-containers.md).*

### Origin Use

Element of core/uses/origins/ that stores the raw data exactly as it returns from infra/, without any transformation. It reflects the structure of the external data source (database table, API response). It is the source of truth for the external data within the system before being transformed by the Adapter Use.

*See also: Adapter Use, Data Rule, Service Use, infra/. Chapter [5](05-data-flow.md).*

### Positional naming

Central rule of Kitsune for naming the pieces of a project: files, barrels, classes, and the methods and functions that return a piece. The name is built by reading the path from the element outward: the first segment is the most immediate container and the following segments are the containers that hold it, outward. Files, barrels and classes always carry every container up to the first-level one of core/ or interface/ (in configs/, up to configs/), without skipping any, whether or not there is another with the same name; in interface/, a container that groups a type of element goes in only as the type of the element the file is, and in its own barrel, and the rest reaches the first level (R39, R53); methods, which only have to be told apart inside their class, add segments until the name is unambiguous. Data and actions are named the way the language of the code says them, and what the technology or the data source names is respected.

*See also: Uniqueness rule, Barrel file. Chapter [6](06-naming.md).*

### resolve()

Method of the ResponseRule\<T> type that executes one of two functions according to the subtype of the result. It receives two named parameters: onSuccess (invoked if it is SuccessResponseRule) and onFailure (invoked if it is FailureResponseRule). It is the only authorized way to consume a ResponseRule\<T> in Kitsune: the language's native pattern matching is not used.

*See also: ResponseRule\<T>, SuccessResponseRule\<T>, FailureResponseRule\<T>. Chapter [5](05-data-flow.md).*

### ResponseRule\<T>

Universal algebraic return type of all Service Uses. It has two concrete subtypes: SuccessResponseRule\<T> for successful operations with data, and FailureResponseRule\<T> for failed operations with a typed failure. Its message, when it carries one, is technical. It is resolved with the resolve() method using the named parameters onSuccess and onFailure. A coordinating Consumer carries it without building it with andThen(), which asks for the next operation only if this one went well, and map(), which changes the data of a success (§5.2.7).

*See also: SuccessResponseRule\<T>, FailureResponseRule\<T>, Unit, resolve(). Chapter [5](05-data-flow.md).*

### rules/

Fixed container of core/ that holds the abstractions of the domain: contracts, models, pure business rules and algebraic response types. It is the purest core of Kitsune: it imports no framework or implementation detail. It has five fixed structures: responses/, data/, policies/, services/ and consumers/.

*See also: core/, uses/, Service Rule, Consumer Rule, Data Rule, Policy Rule. Chapter [4](04-structure.md).*

### Service Rule

Abstract contract that defines the operations every concrete implementation of a service must fulfill: one task or several of its domain. It has at least one Service Use, and can have several, one per implementation (R33). It lives in core/rules/services/. It has no logic or state: it is a pure abstract class. The Consumer Rule depends on the Service Rule, not on the Service Use, which allows changing the implementation without affecting the consumer.

*See also: Service Use, Consumer Rule, rules/. Chapter [5](05-data-flow.md).*

### Service Use

Concrete implementation of the Service Rule. It lives in core/uses/services/. It coordinates infra/, Origin Use, and Adapter Use to execute the operation, and consults the Policy Rules when there is a business decision. It always returns ResponseRule\<T>: it never throws exceptions outward. It is the only element of the system that accesses infra/ directly and, outside policies/, the only one that invokes policy rules. It implements a single Service Rule and receives nothing when it is created: it takes its infra/ itself (R52). If it grows a lot, it is split into other services, each one with its contract.

*See also: Service Rule, Origin Use, Adapter Use, Policy Rule, infra/, ResponseRule\<T>. Chapter [5](05-data-flow.md).*

### shared/

Usual name of the container of interface/ that gathers what is global: what is used from several pieces of interface/ or from the whole of it. The Base does not require it or fix its name: where what is global lives and what is global is decided by the project. It can hold the injections/ container, if the project does not put it directly in interface/. It contains no business logic. It is not the shared kernel, which belongs to core/.

*See also: Injection, Logic, interface/. Chapter [4](04-structure.md).*

### Startup file

The file at the root of the code folder that starts the system: `main.dart` in Dart, or the two of Jaspr, `main.server.dart` and `main.client.dart`. It imports the layers, and none of them imports it (R54). It is not the entry point: that is an element of interface/.

*See also: Layer, Entry point. Chapter [4](04-structure.md).*

### Structure

Named container that groups elements of the same type. In rules/ and uses/ they are fixed; in infra/ and configs/ the project creates them, and their domains hang from each one (R2); in interface/, if there are any, the project names them. In the name of an element it goes in the singular. Examples: services/, data/, consumers/, policies/, responses/, components/, handlers/.

*See also: Domain, Fixed form. Chapter [3](03-containers.md).*

### SuccessResponseRule\<T>

Subtype of ResponseRule\<T> that represents a successful operation. It contains the result data of type T and an optional technical message, which is not shown. It is returned from the Service Use when the operation completes correctly.

*See also: ResponseRule\<T>, FailureResponseRule\<T>, resolve(). Chapter [5](05-data-flow.md).*

### Uniqueness rule

A file or barrel name is valid in Kitsune if and only if it unambiguously identifies its position in the system, without needing to know its full path. In interface/, where the containers that group a type do not go into the names of what lives deeper, it is also checked that no two files have the same name (R53). Uniqueness is not achieved by adding levels when a repeated name appears: the name carries the full chain of its position from the start, and that is why a homonym in another branch forces no rename.

*See also: Positional naming. Chapter [6](06-naming.md).*

### Unit

Sentinel type with no payload used as a parameter of ResponseRule\<T> when an operation returns no data. It replaces void and Future\<void> as the return type of operations with no result: delete, update with no return. It is used as ResponseRule\<Unit>.

*See also: ResponseRule\<T>, SuccessResponseRule\<T>. Chapter [5](05-data-flow.md).*

### uses/

Fixed container of core/ that holds the concrete implementations of the contracts defined in rules/. It has three fixed structures: services/ (Service Uses), origins/ (Origin Uses) and adapters/ (Adapter Uses). Everything in uses/ depends on rules/, never the other way around.

*See also: core/, rules/, Service Use, Origin Use, Adapter Use. Chapter [4](04-structure.md).*

## Terms added in version 2

### Agnosticism firewall

Role played by the Adapter Use: from it upward, no element knows the source or the framework.

*See also: Adapter Use, Origin Use. Chapter [5](05-data-flow.md).*

### Compensation

Pattern for operations that cross resources without a common transaction: on a failure the effect of the non-transactional side is explicitly undone.

*See also: Service Use. Chapter [5](05-data-flow.md).*

### Continuous operation

Operation that delivers a stream of universal responses over time, instead of a single result. Each emission is a ResponseRule\<T>.

*See also: ResponseRule\<T>, Logic. Chapter [5](05-data-flow.md).*

### Error boundary

Single point where an exception is converted into a typed failure. It is in the service use. What is caught from an external resource is logged here and does not travel in the failure.

*See also: Typed failure, Service Use. Chapter [5](05-data-flow.md).*

### Logic

Piece of interface/ that coordinates consumers. In frontend, it also holds the interface state; in backend it is pure orchestration. Its container, its name and where it lives are decided by the project: next to the piece that uses it, or with what is global to the layer if several use it. In version 2 it was the logic/ container.

*See also: Entry point, Consumer Rule, Injection. Chapter [4](04-structure.md).*

### Presenter

Piece of interface/ in a backend that converts a data rule into the form the external client expects. It keeps the data rule agnostic of transport. Its location is decided by the project. In a frontend it does not exist: the view reads the data rule directly.

*See also: Data Rule, interface/. Chapter [5](05-data-flow.md).*

### Reference by identifier

Rule of isolation between domains: a data rule references entities of other domains by their identifier and never embeds their data rule.

*See also: Shared kernel, Data Rule. Chapter [5](05-data-flow.md).*

### Shared kernel

Common, bounded declaration of the concepts that are truly cross-cutting: no state, no identity of their own, identical for all their users, and knowing no domain that is not in the kernel. It is not a container: each concept is still its own domain and is declared as kernel in a list of the project, each one with its reason. It only has data rules and policies, never a service, a consumer, an origin, an adapter or infrastructure (R50): it shares data and pure rules, never operations. It belongs to core/rules/: its data rules are in core/rules/data/ and its policies in core/rules/policies/, like those of any domain. It only counts in R38 and R43; no service imports another, whether it belongs to the kernel or not. It has no relation to what is global in interface/.

*See also: Reference by identifier, Domain. Chapter [5](05-data-flow.md).*

### Typed failure

Class of the failure taxonomy that lives in responses/, with cases such as not found, validation, conflict, unauthorized, or infrastructure error. FailureResponseRule wraps one of them. A domain's own failure refines one of those five base types and lives in the same taxonomy: there is no sixth type.

*See also: ResponseRule\<T>, Error boundary, Failure key. Chapter [5](05-data-flow.md).*

## Terms added in version 3

### Architecture test

Test that walks the production code to verify the dependency and structure rules, the shared kernel list, the declared pairs, and the message of failures. It lives in a folder of its own in the test zone, outside the mirror.

*See also: Shared kernel, Coordinating consumer. Chapter [8](08-testing.md).*

### Atomic case

Operation of a service use that also writes in another domain inside its same transaction: the two writes are committed or rolled back together (§5.9). It is the only case in which a service uses the policies and the adapter of another domain, never its service, and it is declared in the `atomic` list of `kitsune.json` (R35).

*See also: Service Use, Coordinating consumer, Non-atomic side effect, Table between domains. Chapter [5](05-data-flow.md).*

### Coordinating consumer

One of the two types of Consumer Rule, not a separate element: the one that coordinates several services, of its domain or of others, for one operation: it asks one for what it needs and passes it as a parameter to the method of the next. It lives in core/rules/consumers/, in the container of the domain that owns the operation, and an injection creates it like the one-to-one. It is named after its use case and names its contracts after their service: `<Case><Domain>ConsumerRule` (R49). It receives the service uses of the service rules it needs, each one named after its service, and coordinates without making business decisions: the rules stay in the services and the policies. It does not create responses: it carries the ones it receives, and if a step fails it stops, unless the main operation can be done without it (§5.8.2).

*See also: Consumer Rule, Receipt, Table between domains. Chapter [2](02-principles.md).*

### Failure key

Optional piece of data a failure carries when it has to say more than its type. core/ defines it, interpreting it from the origin's response at the error boundary; the raw text or code of the origin is never the key. interface/ translates it into the sentence the person sees. It can be the type of a failure of its own or a code of the domain's own.

*See also: Typed failure, FailureResponseRule\<T>, Error boundary. Chapter [5](05-data-flow.md).*

### Fixed form

What every Kitsune project has the same: the three layers; in core/, rules/, uses/ and infra/; in rules/ and uses/, their structures; in interface/, a single injections/ container, at the global level. Also the barrels of those containers and the two files of the universal response, with their names (without the extension, which is the language's). It is not renamed and not removed, and nothing is added to the root, to core/, to rules/ or to uses/ at their level (R1). Below, in core/ and configs/, the domains hang from each structure (R2), and interface/ is organized as the project needs (R3).

*See also: Layer, Structure, Named container. Chapter [3](03-containers.md).*

### Grouping

Named container that, inside a domain, groups elements by category and not by a concept of the business: reader/, writer/, buttons/. It follows the same rules as any named container, and its name goes into that of what it contains.

*See also: Domain, Named container. Chapter [3](03-containers.md).*

### kitsune.json

File at the root of every Kitsune project. It says which version of the Base it follows (`base`) and the language of the project (`language`): that of its sentences, that of the comments of the code and that of its git history; it has a note per layer that says who fixes its form, and it carries the map of interface/: what each container is, what it holds and what it is for, and which one is for what is global. About configs/ and core/ it only says what the project creates where the Base fixes the form: what each container of configs/ holds and which resource each structure of infra/ is. It also carries the lists the architecture tests read (the packages, the shared kernel, the pairs, the receipts, the inventory of the data rules and the exceptions) and the open cases, each one with its reason. The keys are fixed by the Base, in its schema; the values, by the project; none disables a rule. It is read by the architecture tests and by whoever arrives at the project, a person or an agent; the code does not read it.

*See also: Map of interface/, interface/, Injection, Architecture test. Chapter [8](08-testing.md).*

### Map of interface/

The form the project chose for interface/ (R3), written in kitsune.json: each container, by its name, whether it groups a type of element (and which) or names a thing, what it holds, whether its elements can have folders of their own and what it is for. The tests check interface/ against it: what the map does not have where it is fails, and what it allows and the project does not use does not. It changes on purpose: whoever changes the form of interface/ changes the map (§8.5).

*See also: kitsune.json, interface/, Architecture test. Chapter [8](08-testing.md).*

### Named container

One of the two types of container: any folder that is not container/. It always has a barrel. It can nest more named containers, as many levels as needed, and they are all alike. Its own files: a single one, which is its composite barrel, or two or more in its container/, which is the last level; generated files do not count. Its name goes into that of everything that lives inside. It replaces the types Layer, Sub-layer, Structure, Domain and Name of version 2: Layer, Structure and Domain become words for the role of a container, and Sub-layer and Name go away.

*See also: Container, Generic Container, Fixed form. Chapter [3](03-containers.md).*

### Non-atomic side effect

Record an operation leaves in another domain after doing its part, which cannot condition its result: an activity log, a metric, a usage counter. The service that owns the operation writes it, only with simple values and through infra/; its failure does not break the operation and is logged at the error boundary (R47).

*See also: Service Use, Table between domains. Chapter [5](05-data-flow.md).*

### Open case

Case covered by no rule of the Base nor by the recommended form the project follows. The project solves it without contradicting any rule, declares it in `openCases` in its `kitsune.json`, with the solution and its reason, and sending it to Kitsune in an *issue* is recommended. It is closed when Kitsune publishes the solution or answers with the rule that already covered it. It is not an exception: an exception breaks a rule (§1.4.1, §8.4).

*See also: kitsune.json, Architecture test. Chapter [1](01-introduction.md).*

### Policy Rule

Pure business rule that lives in core/rules/policies/. It receives data rules and simple values and returns data rules and simple values. It does not access infra/, has no state, does not produce the universal response, and knows only the data rules and policies of its domain and those of the shared kernel. Outside policies/, only the service use invokes it (R41, R42, R43).

*See also: Service Use, Data Rule, rules/. Chapter [5](05-data-flow.md).*

### Read model

Origin, adapter, and data rule of a domain's own with which its service reads, through infra/, data that another domain persists. It describes only what that domain needs, never uses the other domain's elements, and does not write (R44).

*See also: Reference by identifier, Table between domains. Chapter [5](05-data-flow.md).*

### Receipt

Result of another domain's use case that an operation requires in its signature when it cannot happen without it. Only the issuing domain builds it, so the operation cannot run unless that use case happened first (R48).

*See also: Coordinating consumer, Table between domains. Chapter [5](05-data-flow.md).*

### Recommended form

Way of organizing interface/ that Kitsune publishes for a type of interface, like Kitsune for screens. It is followed, not imposed: the project that follows it copies its map and says so in the note of `interface` in its `kitsune.json`. It cites the rules of the Base by their number and does not change them (§4.4.2).

*See also: Map of interface/, kitsune.json, interface/. Chapter [4](04-structure.md).*

### Simple value

Value of the language that is not a type of a domain: a text, a number, a date, or a list or a record of them. It is what crosses where a data rule cannot: toward infra/, toward another domain, or from interface/ to a policy.

*See also: Data Rule, Policy Rule, Non-atomic side effect. Chapter [5](05-data-flow.md).*

### Table between domains

The three questions that decide the mechanism when an operation needs something from another domain: if it only reads, read model; if what it changes there is committed or undone together, atomic case; if not, coordinating consumer, with a receipt if the operation cannot happen without it, or a non-atomic side effect if it only leaves a record.

*See also: Read model, Coordinating consumer, Receipt, Non-atomic side effect. Chapter [5](05-data-flow.md).*
