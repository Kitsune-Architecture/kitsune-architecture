---
source_hash: 8c02647312a3ddc199aa09de48a185ef974aacc753c74fd45bbaa597038ca016
title: "Glossary"
---
# Glossary

This glossary gathers the technical terms specific to Kitsune and the architectural concepts used throughout the document. Each entry includes a reference to the chapter where the concept is developed in detail.

The terms are ordered alphabetically. The terms in italics within the definitions have their own entry in the glossary.

**A**

**Adapter Use**

Element of core/uses/adapters/ responsible for transforming an Origin Use into a Data Rule, or vice versa. It has no state, does not access infra/, and makes no business decisions. It is the only point of transformation between the raw data and the domain model.

*See also: Origin Use, Data Rule, Service Use*

**ResponseRule\<T>**

Universal algebraic return type of all Service Uses. It has two concrete subtypes: SuccessResponseRule\<T> for successful operations with data, and FailureResponseRule\<T> for failed operations with an error message. It is resolved with the .resolve() method using the named parameters onSuccess and onFailure.

*See also: SuccessResponseRule, FailureResponseRule, Unit, .resolve()*

**B**

**Composite barrel**

Type of barrel file that, in addition to re-exporting internal elements, contains its own primary code. It is used when the container has an identifiable central element that acts as an entry point, for example the root widget of the app, the main router, or the widget of a layout. The single file of a Domain or Name is also a composite barrel: when the position has a single real file, that file is at once the element and the public access point, and no separate barrel is created. The separate barrel appears only with container/, that is, two or more real files.

*See also: Barrel file, Normal barrel*

**Barrel file**

File that acts as the only public access point to a container. It re-exports the elements of the container that must be accessible from outside. Every container except the Generic one has a barrel file, always, regardless of how many children it has. Its name follows the same deterministic positional rule as the rest of the system's files.

*See also: Normal barrel, Composite barrel, Generic Container*

**Barrel normal**

Type of barrel file that only re-exports internal elements, without containing its own code. It is the standard case for the vast majority of containers in Kitsune.

*See also: Barrel file, Composite barrel*

**C**

**Layer**

First level of the Kitsune hierarchy. A Kitsune project has exactly three layers: configs/, core/, and interface/. The layers are fixed and cannot be added, renamed, or merged. Each layer has a distinct global responsibility: technical configuration, business logic, and interface with the outside.

*See also: Sub-layer, core/, configs/, interface/*

**Kitsune**

Kitsune is a structural organization architecture for software projects. Its purpose is to define precisely where each element of the system lives, what responsibility it has, and how it relates to the others, independently of the language, framework, or technology used.

*See also: Container*

**configs/**

Layer that contains all the global technical configuration of the system. Unlike core/ and interface/, configs/ has no Sub-layers; its containers are directly of the Structure type. No business logic lives in configs/.

*See also: Layer, Structure*

**Consumer Rule**

Class that encapsulates the use case of a domain and acts as the public interface of core/ toward interface/. It groups the domain methods that interface/ can invoke. It receives the Service Rule as a dependency in the constructor, never instantiating it on its own. Every access from interface/ to core/ passes through a Consumer Rule.

*See also: Service Rule, Injection, Entry point*

**container/**

Mandatory name of the Generic Container. Every terminal container in the hierarchy is named exactly container/, with no variations. It is created only when there is more than one real file to group. It has no barrel file of its own.

*See also: Generic Container, Invisibility rule*

**Container**

Central concept of Kitsune. In Kitsune, everything is a container: the layers are containers, the sub-layers are containers, the domains are containers. A container is any project folder that has a defined type, a fixed position in the hierarchy, and its own rules that govern its content.

*See also: Layer, Sub-layer, Structure, Domain, Name, Generic Container*

**Generic Container**

Sixth and last container type in the Kitsune hierarchy. It is always named container/. It is the terminal level: it contains only files, never other folders. It has no barrel file of its own; its files are re-exported from the parent container's barrel. It is created only when there is more than one real file to group; generated files do not count.

*See also: container/, Invisibility rule, Barrel file*

**Name Container**

Fifth container type in the Kitsune hierarchy. It represents a specific variant within a Domain. It groups a Generic Container or sub-Domains that are variants of the same concept. It always has a barrel file, like every container except the Generic one. Examples: primary/, flat/, error/ inside buttons/ or cards/.

*See also: Domain, Generic Container*

**core/**

Layer that contains all the business logic, the domain contracts, the concrete implementations, and infrastructure access. It is completely independent of interface/ and the framework used. It has three fixed Sub-layers: rules/, uses/, and infra/.

*See also: rules/, uses/, infra/, Layer*

**D**

**Data Rule**

Clean domain model of the system. It represents the entity already transformed from the raw data. It is the type that travels inside the ResponseRule\<T> and the one that interface/ receives and consumes. It has no business logic, does not access infra/, does not depend on frameworks. Private constructor, semantic factories, and copyWith.

*See also: Origin Use, Adapter Use, ResponseRule\<T>*

**Domain**

Fourth container type in the Kitsune hierarchy. It groups elements of the same business concept. Its names are freely defined by the team with functional criteria, never technical ones. It is the only container type that can contain another of the same type (recursion). Examples: auth/, tasks/, payments/, buttons/, cards/.

*See also: Structure, Name, Generic Container*

**E**

**Structure**

Third container type in the Kitsune hierarchy. It groups elements of the same functional type within a Sub-layer. Its names are fixed and predefined by Kitsune for core/. In infra/ and interface/ they are created according to the needs of the project. Examples: services/, data/, consumers/, responses/, components/, routers/, handlers/.

*See also: Sub-layer, Domain*

**F**

**FailureResponseRule\<T>**

Subtype of ResponseRule\<T> that represents a failed operation. It contains a mandatory error message and an optional error code. It is returned from the Service Use when an operation fails, whether due to a business error or a captured exception.

*See also: ResponseRule\<T>, SuccessResponseRule\<T>, .resolve()*

**I**

**infra/**

Sub-layer of core/ that implements access to external resources: databases, external APIs, secure storage. It is the only part of the system that accesses these resources directly. Only the Service Uses access infra/; no other element of the system knows it. Its structures are created according to the needs of the project.

*See also: core/, Service Use*

**Injection**

Mechanism in interface/shared/injections/ that instantiates the Consumer Rule with the concrete Service Use and exposes it so that the entry point can consume it. It is the only place in the system where it is decided which concrete implementation of a Service Rule is used. It contains no business logic or conditions, it only instantiates and composes.

*See also: Consumer Rule, Service Use, Entry point*

**interface/**

Layer that connects the outside with core/ without core/ knowing anything about the outside. Its internal structure varies according to the technology and the type of project. It always contains a shared/ sub-layer with the injections. It never contains business logic.

*See also: Layer, core/, Injection, Entry point*

**J**

**Container hierarchy**

The strict sequence of the six container types in Kitsune: Layer → Sub-layer → Structure → Domain → Name → Generic. Each type can only exist inside the type that precedes it. Levels cannot be skipped or the order inverted. The only exception is the Domain, which can contain another Domain.

*See also: Container, Layer, Sub-layer, Structure, Domain, Name, Generic Container*

**N**

**Positional naming**

Central rule of Kitsune for naming files, barrel files, classes, and methods. The name is built by reading the hierarchy from the element outward: the first segment is the most immediate container and the following segments are the parent containers in ascending order. As many levels as necessary are used so that the name is unique across the whole project.

*See also: Uniqueness rule, Barrel file*

**O**

**Origin Use**

Element of core/uses/origins/ that stores the raw data exactly as it returns from infra/, without any transformation. It reflects the structure of the external data source (database table, API response). It is the source of truth for the external data within the system before being transformed by the Adapter Use.

*See also: Adapter Use, Data Rule, Service Use, infra/*

**P**

**Entry point**

Element of interface/ that starts the data flow. It receives the action from outside, invokes the corresponding consumer through the injection, and processes the response. It does not implement business logic. Its concrete form varies according to the technology and the type of project: in frontend it coordinates the UI state, in backend it orchestrates the response to the client.

*See also: Consumer Rule, Injection, ResponseRule\<T>*

**R**

**Domain recursion**

Unique property of the Domain container that allows it to contain other Domains (sub-Domains). It is the only container type in Kitsune that can contain another of the same type. It is justified only when there is a clear functional distinction between the sub-Domains, not by size or organizational convenience.

*See also: Domain*

**Invisibility rule**

Files generated automatically by tools (.g.dart, .freezed.dart, .mocks.dart, etc.) are invisible for structural purposes in Kitsune: they do not count to determine whether container/ is needed, they do not count to decide whether a parent container needs a barrel file.

*See also: container/, Barrel file*

**Uniqueness rule**

A file or barrel file name is valid in Kitsune if and only if it uniquely identifies its position in the system, without needing to know its full path. If the name is ambiguous because another file with the same name exists in another position, positional levels are added until it is unique.

*See also: Positional naming*

**resolve()**

Method of the ResponseRule\<T> type that executes one of two functions according to the subtype of the result. It receives two named parameters: onSuccess (invoked if it is SuccessResponseRule) and onFailure (invoked if it is FailureResponseRule). It is the only authorized way to consume a ResponseRule\<T> in Kitsune, native language pattern matching is not used.

*See also: ResponseRule\<T>, SuccessResponseRule, FailureResponseRule*

**rules/**

Sub-layer of core/ that contains the domain abstractions: contracts, models, and algebraic response types. It is the purest core of Kitsune: it imports no framework or implementation detail. It has four fixed Structures: responses/, data/, services/, consumers/.

*See also: core/, uses/, Service Rule, Consumer Rule, Data Rule*

**S**

**Service Rule**

Abstract contract that defines the operations that every concrete implementation of a service must fulfill. It lives in core/rules/services/. It has no logic or state, it is a pure abstract class. The Consumer Rule depends on the Service Rule, not on the Service Use, which allows changing the implementation without affecting the consumer.

*See also: Service Use, Consumer Rule, rules/*

**Service Use**

Concrete implementation of the Service Rule. It lives in core/uses/services/. It coordinates infra/, Origin Use, and Adapter Use to execute the operation. It always returns ResponseRule\<T>, never throwing exceptions outward. It is the only element of the system that accesses infra/ directly.

*See also: Service Rule, Origin Use, Adapter Use, infra/, ResponseRule\<T>*

**Sub-layer**

Second level of the Kitsune hierarchy. Internal division of a Layer. Its names are fixed and predefined by Kitsune. In core/: rules/, uses/, infra/. In interface/: they vary according to the type of project and the technology used, but they always include shared/.

*See also: Layer, Structure*

**SuccessResponseRule\<T>**

Subtype of ResponseRule\<T> that represents a successful operation. It contains the result data of type T and an optional message. It is returned from the Service Use when the operation completes correctly.

*See also: ResponseRule\<T>, FailureResponseRule\<T>, .resolve()*

**U**

**Unit**

Sentinel type with no payload used as a parameter of ResponseRule\<T> when an operation returns no data. It replaces void and Future\<void> as the return type of operations with no result: delete, update with no return. It is used as ResponseRule\<Unit>.

*See also: ResponseRule\<T>, SuccessResponseRule*

**uses/**

Sub-layer of core/ that contains the concrete implementations of the contracts defined in rules/. It has three fixed Structures: services/ (Service Uses), origins/ (Origin Uses), and adapters/ (Adapter Uses). Everything in uses/ depends on rules/, never the other way around.

*See also: core/, rules/, Service Use, Origin Use, Adapter Use*

## Terms added in version 2

**Compensation**

Pattern for operations that cross resources without a common transaction: on a failure the effect of the non-transactional side is explicitly undone. See also: Transaction, Service Use.

**Fallo tipado**

Class of the failure taxonomy that lives in responses/, with cases such as not found, validation, conflict, unauthorized, or infrastructure error. FailureResponseRule wraps one of them. See also: ResponseRule\<T>, Error boundary.

**Agnosticism firewall**

Role played by the Adapter Use: from it upward, no element knows the source or the framework. See also: Adapter Use, Origin Use.

**Error boundary**

Single point where an exception is converted into a typed failure. It is in uses/, mainly in the service use. See also: Typed failure, Service Use.

**logic/**

Container of interface/ that coordinates consumers and, in frontend, holds the presentation state. It exists at two scopes: global in shared/ and local to a page or layout. See also: Consumer Rule, Injection.

**Continuous operation**

Operation that delivers a stream of universal responses over time, instead of a single result. Each emission is a ResponseRule\<T>. See also: ResponseRule\<T>, logic/.

**Presenter**

Element of interface/ that converts a data rule into the form the external client expects. It keeps the data rule agnostic of transport. See also: Data Rule, interface/.

**Reference by identifier**

Rule of isolation between domains: a data rule references entities of other domains by their identifier and never embeds their data rule. See also: Shared kernel, Data Rule.

**Shared kernel**

Common, bounded location within rules/data/ for the value objects that are truly cross-cutting. See also: Reference by identifier, Domain.
