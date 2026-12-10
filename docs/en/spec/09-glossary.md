---
source_hash: 3f5d7de161f2104f4ca5d9c3944efe10f91447ccba3551eb6045a39015304c19
title: "Glossary"
---
# Glossary

This glossary gathers the technical terms specific to Kitsune and the architectural concepts used throughout the document. Each entry ends with the related terms and the chapter where the concept is developed in detail.

The terms are grouped in three sections, each in alphabetical order: the fundamental ones, those added in version 2, and those added in version 2.1.

## Fundamental terms

### Adapter Use

Element of core/uses/adapters/ responsible for transforming an Origin Use into a Data Rule, or vice versa, and the raw data of a single value into a value of the language. It has no state, does not access infra/, and makes no business decisions. It is the only point of transformation between the raw data and what core/ delivers: everything that comes out of infra/ toward the response passes through it, however much data there is. What it cannot convert it does not invent: it declares it.

*See also: Origin Use, Data Rule, Service Use. Chapter [5](05-data-flow.md).*

### Barrel file

File that acts as the only public access point to a container. It re-exports the elements of the container that must be accessible from outside. Every container except the Generic one has a barrel file, always, regardless of how many children it has. Its name follows the same deterministic positional rule as the rest of the system's files.

*See also: Normal barrel, Composite barrel, Generic Container. Chapter [3](03-containers.md).*

### Composite barrel

Type of barrel file that, in addition to re-exporting internal elements, contains its own primary code.

It is used when the container has an identifiable central element that acts as an entry point, for example the root widget of the app, the main router, or the widget of a layout. The single file of a Domain or Name is also a composite barrel: when the position has a single real file, that file is at once the element and the public access point, and no separate barrel is created. The separate barrel appears only with container/, that is, with two or more real files.

*See also: Barrel file, Normal barrel. Chapter [3](03-containers.md).*

### configs/

Layer that contains all the global technical configuration of the system. Unlike core/ and interface/, configs/ has no Sub-layers: its containers are directly of the Structure type. No business logic lives in configs/.

*See also: Layer, Structure. Chapter [4](04-structure.md).*

### Consumer Rule

Class that encapsulates the use case of a domain and acts as the public interface of core/ toward interface/. It groups the domain methods that interface/ can invoke. It receives the Service Rule as a dependency in the constructor: it never instantiates it on its own. Every access from interface/ to core/ passes through a Consumer Rule.

*See also: Service Rule, Injection, Entry point, Coordinating consumer. Chapter [5](05-data-flow.md).*

### Container

Central concept of Kitsune. In Kitsune, everything is a container: the layers are containers, the sub-layers are containers, the domains are containers. A container is any project folder that has a defined type, a fixed position in the hierarchy, and its own rules that govern its content.

*See also: Layer, Sub-layer, Structure, Domain, Name Container, Generic Container. Chapter [3](03-containers.md).*

### container/

Mandatory name of the Generic Container. Every terminal container in the hierarchy is named exactly container/, with no variations. It is created only when there is more than one real file to group. It has no barrel file of its own.

*See also: Generic Container, Invisibility rule. Chapter [3](03-containers.md).*

### Container hierarchy

The strict sequence of the six container types in Kitsune: Layer → Sub-layer → Structure → Domain → Name → Generic. Each type can only exist inside the type that precedes it. Levels cannot be skipped or the order inverted. The only exception is the Domain, which can contain another Domain.

*See also: Container, Layer, Sub-layer, Structure, Domain, Name Container, Generic Container. Chapter [3](03-containers.md).*

### core/

Layer that contains all the business logic, the domain contracts, the concrete implementations, and infrastructure access. It is completely independent of interface/ and the framework used, and it does not write sentences for people. It has three fixed Sub-layers: rules/, uses/, and infra/.

*See also: rules/, uses/, infra/, Layer. Chapter [4](04-structure.md).*

### Data Rule

Clean domain model of the system. It represents the entity already transformed from the raw data. It is the type that travels inside the ResponseRule\<T> and the one that interface/ receives and consumes. It has no business logic, does not access infra/, does not depend on frameworks. Private constructor, semantic factories, and copyWith. The stored form of its values lives in it.

*See also: Origin Use, Adapter Use, ResponseRule\<T>, Policy Rule. Chapter [5](05-data-flow.md).*

### Domain

Fourth container type in the Kitsune hierarchy. It groups elements of the same business concept. Its names are freely defined by the team with functional criteria, never technical ones. It is the only container type that can contain another of the same type (recursion). Examples: auth/, tasks/, payments/, buttons/, cards/.

*See also: Structure, Name Container, Generic Container. Chapter [3](03-containers.md).*

### Domain recursion

Unique property of the Domain container that allows it to contain other Domains (sub-Domains). It is the only container type in Kitsune that can contain another of the same type. It is justified only when there is a clear functional distinction between the sub-Domains, not by size or organizational convenience.

*See also: Domain. Chapter [3](03-containers.md).*

### Entry point

Element of interface/ that starts the data flow. It receives the action from outside, invokes the corresponding consumer through the injection, and processes the response. It does not implement business logic. Its concrete form varies according to the technology and the type of project: in frontend it coordinates the UI state, in backend it orchestrates the response to the client.

*See also: Consumer Rule, Injection, ResponseRule\<T>. Chapter [5](05-data-flow.md).*

### FailureResponseRule\<T>

Subtype of ResponseRule\<T> that represents a failed operation. It wraps a typed failure from the taxonomy (FailuresResponseRule), which interface/ resolves by its type and, if it has one, by its key. The failure's message is technical and optional: it serves the log and is never shown. It is returned from the Service Use when an operation fails, whether due to a business error or a captured exception.

*See also: ResponseRule\<T>, SuccessResponseRule\<T>, resolve(), Typed failure, Failure key. Chapter [5](05-data-flow.md).*

### Generic Container

Sixth and last container type in the Kitsune hierarchy. It is always named container/. It is the terminal level: it contains only files, never other folders. It has no barrel file of its own: its files are re-exported from the parent container's barrel. It is created only when there is more than one real file to group; generated files do not count.

*See also: container/, Invisibility rule, Barrel file. Chapter [3](03-containers.md).*

### infra/

Sub-layer of core/ that implements access to external resources: databases, external APIs, secure storage. It is the only part of the system that accesses these resources directly. Only the Service Uses access infra/: no other element of the system knows it. Its structures are created according to the needs of the project.

*See also: core/, Service Use. Chapter [4](04-structure.md).*

### Injection

Mechanism in interface/shared/injections/ that instantiates the Consumer Rule with the concrete Service Use and exposes it so that the entry point can consume it. It is the only place in the system where it is decided which concrete implementation of a Service Rule is used. It contains no business logic or conditions: it only instantiates and composes.

*See also: Consumer Rule, Service Use, Entry point. Chapter [4](04-structure.md).*

### interface/

Layer that connects the outside with core/ without core/ knowing anything about the outside. Its internal structure varies according to the technology and the type of project. It always contains a shared/ sub-layer with the injections. It never contains business logic. It is the one that talks to the person, and therefore the one that decides how to say a failure.

*See also: Layer, core/, Injection, Entry point. Chapter [4](04-structure.md).*

### Invisibility rule

Files generated automatically by tools (.g.dart, .freezed.dart, .mocks.dart, etc.) are invisible for structural purposes in Kitsune: they do not count to determine whether container/ is needed or to decide whether a parent container needs a barrel file. They still exist on disk, and that is why a Domain with a single file of its own is still a folder.

*See also: container/, Barrel file. Chapter [3](03-containers.md).*

### Kitsune

Structural organization architecture for software projects. Its purpose is to define precisely where each element of the system lives, what responsibility it has, and how it relates to the others, independently of the language, the framework, or the technology used.

*See also: Container. Chapter [1](01-introduction.md).*

### Layer

First level of the Kitsune hierarchy. A Kitsune project has exactly three layers: configs/, core/, and interface/. The layers are fixed and cannot be added, renamed, or merged. Each layer has a distinct global responsibility: technical configuration, business logic, and interface with the outside.

*See also: Sub-layer, core/, configs/, interface/. Chapter [3](03-containers.md).*

### Name Container

Fifth container type in the Kitsune hierarchy. It represents a specific variant within a Domain. It groups a Generic Container or sub-Domains that are variants of the same concept. It always has a barrel file, like every container except the Generic one. Examples: primary/, flat/, error/ inside buttons/ or cards/.

*See also: Domain, Generic Container. Chapter [3](03-containers.md).*

### Normal barrel

Type of barrel file that only re-exports internal elements, without containing its own code. It is the standard case for the vast majority of containers in Kitsune.

*See also: Barrel file, Composite barrel. Chapter [3](03-containers.md).*

### Origin Use

Element of core/uses/origins/ that stores the raw data exactly as it returns from infra/, without any transformation. It reflects the structure of the external data source (database table, API response). It is the source of truth for the external data within the system before being transformed by the Adapter Use.

*See also: Adapter Use, Data Rule, Service Use, infra/. Chapter [5](05-data-flow.md).*

### Positional naming

Central rule of Kitsune for naming files, barrel files, classes, and methods. The name is built by reading the hierarchy from the element outward: the first segment is the most immediate container and the following segments are the parent containers in ascending order. Files, barrel files, and classes always carry the full chain of domains up to the structure, whether or not another one has the same name; methods, which only need to be told apart within their class, add segments until the name is unique.

*See also: Uniqueness rule, Barrel file. Chapter [6](06-naming.md).*

### resolve()

Method of the ResponseRule\<T> type that executes one of two functions according to the subtype of the result. It receives two named parameters: onSuccess (invoked if it is SuccessResponseRule) and onFailure (invoked if it is FailureResponseRule). It is the only authorized way to consume a ResponseRule\<T> in Kitsune: the language's native pattern matching is not used.

*See also: ResponseRule\<T>, SuccessResponseRule\<T>, FailureResponseRule\<T>. Chapter [5](05-data-flow.md).*

### ResponseRule\<T>

Universal algebraic return type of all Service Uses. It has two concrete subtypes: SuccessResponseRule\<T> for successful operations with data, and FailureResponseRule\<T> for failed operations with a typed failure. Its message, when it carries one, is technical. It is resolved with the resolve() method using the named parameters onSuccess and onFailure.

*See also: SuccessResponseRule\<T>, FailureResponseRule\<T>, Unit, resolve(). Chapter [5](05-data-flow.md).*

### rules/

Sub-layer of core/ that contains the domain abstractions: contracts, models, pure business rules, and algebraic response types. It is the purest core of Kitsune: it imports no framework or implementation detail. It has five fixed Structures: responses/, data/, policies/, services/, and consumers/.

*See also: core/, uses/, Service Rule, Consumer Rule, Data Rule, Policy Rule. Chapter [4](04-structure.md).*

### Service Rule

Abstract contract that defines the operations that every concrete implementation of a service must fulfill. It lives in core/rules/services/. It has no logic or state: it is a pure abstract class. The Consumer Rule depends on the Service Rule, not on the Service Use, which allows changing the implementation without affecting the consumer.

*See also: Service Use, Consumer Rule, rules/. Chapter [5](05-data-flow.md).*

### Service Use

Concrete implementation of the Service Rule. It lives in core/uses/services/. It coordinates infra/, Origin Use, and Adapter Use to execute the operation, and consults the Policy Rules when there is a business decision. It always returns ResponseRule\<T>: it never throws exceptions outward. It is the only element of the system that accesses infra/ directly and the only one that invokes policy rules.

*See also: Service Rule, Origin Use, Adapter Use, Policy Rule, infra/, ResponseRule\<T>. Chapter [5](05-data-flow.md).*

### shared/

Sub-layer of interface/ that gathers everything global to the layer: what is used from several pieces of interface/ or from the whole of it. It exists in every implementation, frontend or backend. It always contains the injections and holds the global logic/; the rest of its content is born when something starts being shared. It contains no business logic. It is not the shared kernel, which belongs to core/.

*See also: Injection, logic/, interface/. Chapter [4](04-structure.md).*

### Structure

Third container type in the Kitsune hierarchy. It groups elements of the same functional type within a Sub-layer. Its names are fixed and predefined by Kitsune for core/. In infra/ and interface/ they are created according to the needs of the project. Examples: services/, data/, consumers/, policies/, responses/, components/, routers/, handlers/.

*See also: Sub-layer, Domain. Chapter [3](03-containers.md).*

### Sub-layer

Second level of the Kitsune hierarchy. Internal division of a Layer. Its names are fixed and predefined by Kitsune. In core/: rules/, uses/, infra/. In interface/: they vary according to the type of project and the technology used, but they always include shared/.

*See also: Layer, Structure. Chapter [3](03-containers.md).*

### SuccessResponseRule\<T>

Subtype of ResponseRule\<T> that represents a successful operation. It contains the result data of type T and an optional technical message, which is not shown. It is returned from the Service Use when the operation completes correctly.

*See also: ResponseRule\<T>, FailureResponseRule\<T>, resolve(). Chapter [5](05-data-flow.md).*

### Uniqueness rule

A file or barrel file name is valid in Kitsune if and only if it uniquely identifies its position in the system, without needing to know its full path. Uniqueness is not achieved by adding levels when a repeated name appears: the name carries the full chain of its position from the start, and that is why a homonym in another branch forces no rename.

*See also: Positional naming. Chapter [6](06-naming.md).*

### Unit

Sentinel type with no payload used as a parameter of ResponseRule\<T> when an operation returns no data. It replaces void and Future\<void> as the return type of operations with no result: delete, update with no return. It is used as ResponseRule\<Unit>.

*See also: ResponseRule\<T>, SuccessResponseRule\<T>. Chapter [5](05-data-flow.md).*

### uses/

Sub-layer of core/ that contains the concrete implementations of the contracts defined in rules/. It has three fixed Structures: services/ (Service Uses), origins/ (Origin Uses), and adapters/ (Adapter Uses). Everything in uses/ depends on rules/, never the other way around.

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

*See also: ResponseRule\<T>, logic/. Chapter [5](05-data-flow.md).*

### Error boundary

Single point where an exception is converted into a typed failure. It is in uses/, mainly in the service use. What is caught from an external resource is logged here and does not travel in the failure.

*See also: Typed failure, Service Use. Chapter [5](05-data-flow.md).*

### logic/

Container of interface/ that coordinates consumers. In frontend, it also holds the interface state; in backend it is pure orchestration. It exists at two scopes: global in shared/ and local, next to the piece of interface/ that uses it.

*See also: Consumer Rule, Injection. Chapter [4](04-structure.md).*

### Presenter

Piece of interface/ in a backend that converts a data rule into the form the external client expects. It keeps the data rule agnostic of transport. Each implementation decides where it lives. In a frontend it does not exist: the view reads the data rule directly.

*See also: Data Rule, interface/. Chapter [5](05-data-flow.md).*

### Reference by identifier

Rule of isolation between domains: a data rule references entities of other domains by their identifier and never embeds their data rule.

*See also: Shared kernel, Data Rule. Chapter [5](05-data-flow.md).*

### Shared kernel

Common, bounded declaration of the concepts that are truly cross-cutting: no state, no identity of their own, identical for all their users, and knowing no domain that is not in the kernel. It is not a folder: each concept is still its own Domain and is declared as kernel in a project list, each one with its reason. It can have data rules and policies. It belongs to core/rules/: its data rules are in core/rules/data/ and its policies in core/rules/policies/, like those of any Domain. It is unrelated to interface/'s shared/.

*See also: Reference by identifier, Domain. Chapter [5](05-data-flow.md).*

### Typed failure

Class of the failure taxonomy that lives in responses/, with cases such as not found, validation, conflict, unauthorized, or infrastructure error. FailureResponseRule wraps one of them. A domain's own failure refines one of those five base types and lives in the same taxonomy: there is no sixth type.

*See also: ResponseRule\<T>, Error boundary, Failure key. Chapter [5](05-data-flow.md).*

## Terms added in version 2.1

### Architecture test

Test that walks the production code to verify the dependency and structure rules, the shared kernel list, the declared pairs, and the message of failures. It lives in a folder of its own in the test zone, outside the mirror.

*See also: Shared kernel, Coordinating consumer. Chapter [8](08-testing.md).*

### Coordinating consumer

Consumer Rule that coordinates use cases of several domains for one operation. It is a member of the domain that owns the operation, is named after its use case, and names its contracts by domain: `<Case><Domain>ConsumerRule` (R49). It receives the service rules it needs, each one named after its domain, and coordinates without deciding: the rules stay in the services and the policies.

*See also: Consumer Rule, Receipt, Table between domains. Chapter [2](02-principles.md).*

### Failure key

Optional piece of data a failure carries when it has to say more than its type. core/ defines it, interpreting it from the origin's response at the error boundary; the raw text or code of the origin is never the key. interface/ translates it into the sentence the person sees. It can be the type of a failure of its own or a code of the domain's own.

*See also: Typed failure, FailureResponseRule\<T>, Error boundary. Chapter [5](05-data-flow.md).*

### Non-atomic side effect

Record an operation leaves in another domain after doing its part, which cannot condition its result: an activity log, a metric, a usage counter. The service that owns the operation writes it, only with plain values and through infra/; its failure does not break the operation and is logged at the error boundary (R47).

*See also: Service Use, Table between domains. Chapter [5](05-data-flow.md).*

### Policy Rule

Pure business rule that lives in core/rules/policies/. It receives data rules and plain values and returns data rules and plain values. It does not access infra/, has no state, does not produce the universal response, and knows only the data rules of its domain and those of the shared kernel. Only the service use invokes it (R41, R42, R43).

*See also: Service Use, Data Rule, rules/. Chapter [5](05-data-flow.md).*

### Read model

Origin, adapter, and data rule of a domain's own with which its service reads, through infra/, data that another domain persists. It describes only what that domain needs, never uses the other domain's elements, and does not write (R44).

*See also: Reference by identifier, Table between domains. Chapter [5](05-data-flow.md).*

### Receipt

Result of another domain's use case that an operation requires in its signature when it cannot happen without it. Only the issuing domain builds it, so the operation cannot run unless that use case happened first (R48).

*See also: Coordinating consumer, Table between domains. Chapter [5](05-data-flow.md).*

### Table between domains

The three questions that decide the mechanism when an operation needs something from another domain: if it only reads, read model; if what it changes there is committed or undone together, atomic case; if not, coordinating consumer, with a receipt if the operation cannot happen without it, or a non-atomic side effect if it only leaves a record.

*See also: Read model, Coordinating consumer, Receipt, Non-atomic side effect. Chapter [5](05-data-flow.md).*
