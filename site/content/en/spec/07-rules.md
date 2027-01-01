---
source_hash: c44698716233dbcc9bd1ce2f256292e531a32afeeff670c8674c7cc2101c529c
title: "7. Fundamental Rules"
---
# 7. Fundamental Rules

This chapter gathers the non-negotiable rules of Kitsune. They are neither style conventions nor recommendations: they are restrictions that define what is and what is not a valid Kitsune implementation. Any design decision that violates these rules produces an architecture incompatible with the system.

The rules are organized by area: the containers and the fixed form, barrels, dependencies between layers, data flow, responsibilities of each element and cross-cutting concerns.

## 7.1 The containers and the fixed form

Kitsune has two types of container, the named container and the generic one, and a fixed form every project shares (§3.4). Below what is fixed, each rule says what a container can hold, whatever its name.

<a id="r1"></a>

### R1 · The fixed form does not change

The root of the code folder has exactly three containers: configs/, core/ and interface/. core/ has exactly rules/, uses/ and infra/; rules/ has consumers/, data/, policies/, responses/ and services/; uses/ has adapters/, origins/ and services/. In rules/responses/, the Base also fixes two files with their classes: responses_rules, with the universal response (ResponseRule, SuccessResponseRule, FailureResponseRule and Unit), and the failures/ domain, with failures_responses_rules, the base of the taxonomy (FailuresResponseRule), and its five base failures (§4.3). Each fixed container has its barrel, and the Base fixes its name too: configs, core, interface, rules_core, uses_core, infra_core, those of the fixed containers of rules/ and uses/ (services_rules, adapters_uses…) and that of injections/ (§3.4). The extension is the language's. interface/ always has an injections/ container, and only one in the whole of interface/. Since the injections are global to the whole of interface/, that container lives at the global level: directly in interface/, or directly in the container where the project gathers what is global, which its map in kitsune.json names (§8.5; for example, interface/shared/injections/); never anywhere else. What is fixed is not renamed and not removed. Nothing is added to the root, to core/, to rules/ or to uses/ at their level; inside interface/, the project creates the containers it needs (R3).

<a id="r2"></a>

### R2 · In core/ and configs/, the domains hang from each container of a type

From each container that is directly in rules/, in uses/, in infra/ or in configs/ only named containers hang, with the name the project chooses: never loose files or a container/. Each one can contain other named containers, as deep as needed.

<a id="r3"></a>

### R3 · interface/ is organized as the project needs

interface/ nests the named containers the project needs, in the form and with the names it chooses. The project writes that form in its map, in kitsune.json, and it is checked against it (§8.5). The Base does not fix that form: it fixes that it follows the rules of the containers, of the barrels and of the names, the injections/ container (R1) and the border with core/ (§4.4). A recommended form gives it a map to start from (§4.4.2).

<a id="r4"></a>

### R4 · A named container has one file of its own or its container/

A named container can nest more named containers, as many levels as needed, and they are all alike. Its own files: a single real one goes directly in it, and is its composite barrel; two or more go in its container/, with the barrel next to it. Generated files do not count. container/ is the last level. Two real files together without container/ do not comply.

<a id="r5"></a>

### R5 · A domain can contain sub-domains

A domain can nest inside another to model hierarchies of the business (e.g. auth/ > oauth/ > google/). The depth is determined by the business, not by the architecture.

<a id="r6"></a>

### R6 · container/ does not live in the fixed form

container/ does not live directly in configs/, core/, interface/, rules/, uses/ or infra/, nor where R2 asks for domains: named containers go there. It lives where a named container the project has created ends.

<a id="r7"></a>

### R7 · Generic is always named container/ and has no children

The generic container is the last level of the tree. It only contains code files, never fewer than two real ones. Its name is always container/ with no exception.

Quick reference:

| What | Examples | Rules |
|---|---|---|
| **`Fixed form`** | `configs/ core/ interface/ · rules/ uses/ infra/ · services/ data/ … · injections/` | `Named the same in every project. It does not change (R1).` |
| **`Named container`** | `tasks/ · reader/ · layouts/ · home/ · views/` | `Always with a barrel. A file of its own, or its container/ (R4).` |
| **`Domain`** | `tasks/ · auth/ · payments/` | `What it groups: in rules/ and uses/, a concept of the business; in infra/ and configs/, what it groups (R2).` |
| **`Generic`** | `container/` | `Only with two or more real files. It never has a barrel of its own.` |
| **`Files`** | `tasks_service_rule.dart` | `Only one, in its named container; two or more, in its container/.` |

## 7.2 Barrel files

Barrels are the export points of each container. Their presence or absence is not optional: it is determined by the container type.

<a id="r8"></a>

### R8 · Every named container has its own barrel, always

Every named container has a barrel file that re-exports the content of its children, no matter how many children it has. The name of the barrel follows the deterministic positional rule.

**And one goes in by it**: whoever imports something from another container goes in by the barrel of the highest container that holds what is imported and does not hold the importer (§3.3).

<a id="r9"></a>

### R9 · Generic has no barrel of its own

container/ has no barrel file. Its files are exported by the barrel of the container that holds it. It is not a named container, so R8 does not concern it: it is the only container without a barrel.

<a id="r10"></a>

### R10 · Composite barrels have main code besides re-exporting

Some barrels, besides re-exporting, contain the main definition of the element: the app, the router, the layout. They are composite barrels. The positional rule applies the same. The single file of a named container is also a composite barrel: if it has a single real file, that file is its own barrel and no separate one is created.

A composite barrel assembles its container: it imports the parts it needs to do its job, and re-exports only what a higher level needs to reach. It is not obliged to re-export everything it holds, nor to re-export anything (§3.3).

<a id="r11"></a>

### R11 · The name of the barrel is the full chain of its position, from specific to general

The barrel of core/rules/services/tasks/ is called tasks_services_rules. It is built with the exact names of its container and of every container that holds it, up to the first-level one of core/ or interface/ (in configs/, up to configs/), without skipping any and without counting levels until uniqueness is reached. In interface/, the containers above it that group a type of element do not go in: interface/layouts/home/pages/ gives pages_home, and interface/shared/components/, components_shared (§6.2.1, R39). That of a first-level container ends in core or interface, and that of one of configs/, in configs: layouts_interface, rules_core, constants_configs.

## 7.3 Dependencies between layers

Kitsune defines what can import what. These rules ensure that the core of the system has no dependencies toward the outside and that the flow of dependencies is always one-way.

<a id="r12"></a>

### R12 · No element of core/ imports anything from interface/

core/ is the autonomous core of the system. It is completely unaware of interface/. The dependency is always in the opposite direction: interface/ → core/.

<a id="r13"></a>

### R13 · interface/ only accesses core/ through consumer rules

Outside injections/, no piece of interface/ instantiates services (R14); and none, not even an injection, accesses origins or adapters, or knows infra/. The consumer rule is the only door from core/ to interface/: interface/ uses the consumers, and what they receive and return, the data rules and the universal response with its failures (§4.4.1).

<a id="r14"></a>

### R14 · The injection is the only place where the concrete implementation is decided

Only the injections/ container of interface/ (R1) instantiates concrete service uses. Neither the logic nor the consumer decides which implementation to use; that decision belongs exclusively to the injection. The injection decides **which** implementation is behind a contract, not which pieces it is put together with: the service use receives nothing when it is created (R52).

<a id="r15"></a>

### R15 · The consumer rule depends on the service rule, never on the service use

The consumer receives a TasksServiceRule (abstraction), not a TasksServiceUse (implementation). This allows the implementation to be replaced without modifying the consumer or the logic.

<a id="r16"></a>

### R16 · infra/ knows no element of core/ outside infra/

infra/ only exposes access to external resources. It does not import data rules, or service rules, or consumers, or anything from uses/. It is the most isolated piece of the architecture.

**An element of infra/ can use another one of infra/ for its own resource**: to open it, to locate it or to compute something technical it needs, like a database that asks the files where it lives or a backup that computes a hash with the system's library. Inside a structure, its parts are used that way: the database imports its tables (§3.3.2). **It goes in by its barrel** (§3.3) and **without cycles**: if a structure uses another, the other does not use it, neither directly nor through a third one. **What combines several resources for a use case belongs to the service** (R25). It is a permission, not an obligation: a resource that can locate itself does not need another, and when its place is a decision of the project shared by several, that decision lives in a single place and the rest use it.

<a id="r54"></a>

### R54 · Nothing imports the startup file

The startup file (§4.1) starts the system: it imports the layers, and none of them imports it; if there are several, none of them is imported. What a layer needs from the startup lives in the layer it belongs to: a global navigation key, in interface/; a value of the environment, in configs/; a consumer several pieces use, in the injections (R14).

<a id="r55"></a>

### R55 · configs/ depends on no layer

configs/ is the first layer to run: it does not import core/, interface/ or the startup file, or use anything they declare. It reads the environment the system starts with, with whatever its technology provides (§4.2). The dependency always goes the other way: uses/, infra/ and interface/ read configs/; rules/ does not read it (R31).

## 7.4 Data flow

The data flow in Kitsune is strictly downward and one-way. There are no steps back or jumps, and there is no lateral communication between the steps of the chain. **Inside a step there is what its rules say**: infra/ with infra/, for its own resource (R16), and a policy with those of its domain (R43).

<a id="r17"></a>

### R17 · The flow is always downward: interface/ → consumer → service → infra → origin → adapter → response

No element may invoke an element that is higher up in the chain. There are no cycles or circular dependencies.

<a id="r18"></a>

### R18 · No element may skip a step in the chain

interface/ does not directly call services or infra/. The service use does not return an origin use to interface/. Each step receives from the previous one and delivers to the next.

<a id="r19"></a>

### R19 · Every operation a service or a consumer exposes responds with ResponseRule\<T> and never throws exceptions

Errors are caught in the service use, and are turned into a typed failure inside FailureResponseRule. No exception propagates outside core/. This applies both to one-off operations and to continuous ones: in a real-time operation each emission is also a ResponseRule\<T>. The other elements of core/ (data rules, policies, origins, adapters) **are not operations**: they return their own types, and the service is the one that produces the response (R29).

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

A data rule has no business logic, does not access infra/, does not depend on frameworks. It is a pure data model with a private constructor and semantic factories. **copyWith belongs to the data rule that is edited**: if the system makes a new version of the data from another one, it makes it with copyWith. **One that is only read does not need it**, and gets it when something starts editing it. **It can have getters that derive a value from its own fields** (`isDeleted`); **it cannot decide about other data, about a collection, or about time**: that is a policy (R41).

**And it can have what serves that, always over its own fields**: private helper functions of a factory or a getter; **its canonical form** (normalizing itself, and enforcing its invariants over its own collections); **reading and writing the stored form of a value** (§5.10), and not that of an entity, which belongs to its origin and its adapter (§5.5); and named variants of copyWith. The border does not move: the question is always *what it decides about*, not how many functions it has. **A factory that walks someone else's data to decide something is not a factory, even if it returns its own type**: it is a policy that returns a data rule.

**And a query over its own coordinates**: a piece of data that **points to another** (a position to a block, a selection to two positions) can be resolved against the document it points to, for example which end comes first or which container it names. **As long as it only reads.** If it writes or chooses between product options, it is a policy.

**How to tell that it chooses**: the query says **what** the data **is**, never **what the product will do with it**. The test is a question: ***if the product changed its mind about how it behaves, would this answer change?*** If it would, it is a policy, and the interface asks for it through a consumer (R42), **even if it only reads**. "It only reads" is necessary, not sufficient: a behavior rule that reads is still a rule.

**It does not carry where it was read from**: neither its file, nor its table, nor the address it came from. That belongs to its origin (R23), and the data is identified by its id: the data rule is agnostic of the source (§5.7). **A place that is the data itself is a field like any other**, like where the folder of a project lives or the one the person chose, always as a value and never as a type of the platform (R31). **How they are told apart**: ***if the source changed (from files to a database, or to the network), would it still mean the same?*** If not, it belongs to the source.

<a id="r23"></a>

### R23 · Origin use: only store the raw data from infra/ without transforming

The origin use reflects the structure of the external source (table, API response). It does not adapt or transform anything, that is the responsibility of the adapter use.

<a id="r24"></a>

### R24 · Adapter use: the only conversion from the source

The adapter use does not access infra/, has no state, makes no business decisions. It only converts: toDataRule() takes an origin use to its data rule; toValue() takes the raw data of a single value to a value of the language; and, if the payload justifies it, toWriteOrigin() prepares the write, which contains only write fields. **Everything that comes out of infra/ toward the response passes through an adapter, however much data there is** (§5.4). **Faced with what it cannot convert, it declares it with a typed result and does not decide what is done with it** (§5.4).

<a id="r25"></a>

### R25 · Service use: orchestrate the internal flow of core/

The service use coordinates infra/, origin use and adapter use, consults policies (R42) and reads its configuration from configs/ (R52). It does not expose the internal details outward, it only returns ResponseRule\<T>. It is the only element outside infra/ that accesses infra/ (R18, R51). It does one task or several tasks of its domain; splitting it is creating another service, with its contract (§2.3.1).

<a id="r26"></a>

### R26 · Consumer rule: encapsulate the use case as a public interface

The consumer groups the methods interface/ can invoke. It implements no logic; it delegates to the service rule. It receives the services as a dependency in the constructor: the one-to-one, that of its service; the coordinator, several (R33). It is a concrete class of rules/: there are no consumers in uses/.

<a id="r27"></a>

### R27 · Injection: instantiate and compose, nothing more

The injection contains no business logic or conditions. It only instantiates the consumer with the concrete service uses it needs and exposes it so that the logic can consume it.

<a id="r28"></a>

### R28 · The logic: coordinate use cases, do not implement business

The logic of interface/ receives the consumers from the injections, invokes them, processes the ResponseRule\<T> and, in a frontend, updates the state (§4.4.5). It knows nothing about services, origins, adapters, or infra/. The entry point, the piece that receives the action or the request, passes it on and delivers what comes back; in a frontend they are usually the same piece (§5.11).

<a id="r29"></a>

### R29 · The service use is the only producer of the universal response

infra/ throws and uses/ captures. The translation of an exception into a typed failure happens in the service use. No exception crosses above it. **A consumer does not create responses**: it returns its service's or, if it coordinates, carries the ones it receives with `andThen` and `map`, the two operations of the universal response (§5.2.7).

<a id="r30"></a>

### R30 · The failure is a type, not a text message

FailureResponseRule wraps a failure from the typed taxonomy that lives in responses/. interface/ decides the presentation by the type of failure and exhaustively, never by comparing text strings.

The taxonomy has five base types: not found, validation, conflict, unauthorized and infrastructure error. Every failure lives in core/rules/responses/failures/, and nowhere else, and it is one of the five or refines one of them. There is no sixth type (§4.3).

<a id="r31"></a>

### R31 · The origin may know its source; the adapter is the firewall

**rules/ is what the system protects.** The data rules, the policies, the contracts and the consumers never know the framework, nor a data library, nor the platform: they only use the language and pure packages, which touch neither data nor platform. **uses/ and infra/ are the implementation of those contracts with a technology**: they know the database, the network or the library the project chose, in the service uses too. The origins are boundary DTOs and may couple to the source they read; the adapter turns what comes from it into data rules (R24). **Changing technology is redoing infra/ and uses/**: rules/ and interface/ do not notice. Each outside package goes in the layer of its work (§4.5). **rules/ does not read configs/ either**: a rule that reads the environment would decide differently in each deployment. If it needs a configuration value, the service passes it (R52, R55).

<a id="r32"></a>

### R32 · infra/ never receives a data rule or a read origin

Toward the source only simple values or a write representation with write fields travel. The read origin never has conversion methods toward the source.

<a id="r33"></a>

### R33 · The structure of the service use and the consumer is fixed and independent of the technology

Only the internal implementation of the service use methods varies. **Every service use implements a service rule, and only one, and every service rule has at least one service use, and can have several.** The name of a service use ends in the chain of its rule; with several, each one carries in front what sets it apart (§6.3.2). **What is public in a service use, besides how it is created, is its contract**: no other operation, nor a field read or changed from outside. Its file only has, besides, private types and functions that help it, and there is nothing else in uses/services/ (§2.3.1). The consumer is even stricter, and it has two types (§2.3): the one-to-one asks for the service rule of its service, and the injection gives it only its service use (R15); it exists if interface/ uses it. The coordinator asks for the service rules of several services, of its domain or of others, and the injection gives it their service uses (R49).

<a id="r34"></a>

### R34 · Service uses are atomic and the coordination lives in the logic of interface/

A service use never calls another service use. Coordinating several use cases, whatever their domain, is the responsibility of the logic of interface/ (§4.4.5), wherever it lives. A single use case that needs several services, of its domain or of others, is coordinated by a coordinating consumer (R49).

**It is a single use case if the person asks for it as a single thing and the response only makes sense whole; they are several if each part can be asked for and shown on its own.** Looking up a user and then their posts are two use cases: the user is shown even if their posts fail. Deleting a project with its backup is one: the person asks to delete, and the backup is a step of that deletion (§5.8.2).

When an operation needs something from another domain, the mechanism is decided by the table in §5.8.1.

<a id="r35"></a>

### R35 · Atomicity is a method of a service use, never of the logic of interface/

The transaction lives in infra/ and the service use controls its boundary. When the operation crosses resources that do not share a transaction, compensation is used.

**If the atomic operation writes in another domain**, the service that owns it uses the policies and the adapter of that domain, never its service, and does not embed its data rules in its own. **It is declared in the list of pairs** (§5.9, §8.5). Outside a declared atomic case, a service does not use the pieces of another domain: it reads with its own model (R44) or writes simple values (R47).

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

Every container that holds it is always included, from the nearest to the first-level one of core/ or interface/ (in configs/, up to configs/), without skipping any, without counting levels until uniqueness is reached and without depending on the global state of the project. A container that groups a type of element goes in the singular; a domain, as it is (§6.2). In interface/, which ones group a type of element, and what their type is, is said by the project's map (§8.5), and one of them goes into the name only as the type of the element the file is, and into its own barrel; in what lives deeper it does not go in, because the element already says it (§6.2.1): interface/layouts/home/ gives home_layout; its projects page, projects_page_home; and a view of that page, project_list_view_projects_home. That is why two files from different places can arrive at the same name, and in interface/ no two files have the same name (R53). The rest reaches the first level, as in core/: interface/shared/components/message/ gives message_component_shared. A container named like the element that holds it is not repeated: the logic of the project_detail page, in logic/project_detail/, is project_detail_logic. A piece of an element, which is not another element of its type, puts its name in front and does not carry the type: the theme of the button component is theme_button_shared (§6.2.4). What hangs directly from a container that groups a type is always an element of that type, even if it is named like another container of the map: interface/app/router/pages/ is the router of pages/, pages_router_app.

<a id="r40"></a>

### R40 · Cross-cutting concerns do not create a new layer

Cache and retries live in infra/. Error logging goes at the error boundary of the service use. Request authorization goes at the boundary of interface/; business authorization, in the service. Request logging is asked for by the boundary of interface/ through a consumer (§7.6). A logger is simply another infrastructure that the service holds.

<a id="r41"></a>

### R41 · Pure business logic lives in policy rules

A rule that decides about several pieces of data, about a collection, or about time, and that needs no external resources, is a policy of its domain. **It is not a method of a data rule** (R22) **and it is not duplicated in each service that uses it.**

<a id="r42"></a>

### R42 · Outside the policies, only the service use invokes policy rules

Not interface/, nor the consumer, nor the adapter, nor the data rule, nor infra/. Inside `core/rules/policies/`, a policy can lean on another one of its domain or of the shared kernel (R43). **If interface/ needs what a policy computes, it asks for it through a consumer**, immediately if it waits for nothing (§5.6). If the policy needs words that interface/ writes, interface/ passes them as simple values (§5.3).

<a id="r43"></a>

### R43 · A policy rule knows only the data rules and policies of its domain and those of the shared kernel

It does not call services or policies of other domains. **A policy of the shared kernel can be invoked by the service use of any domain; that of another domain, only by the declared atomic case** (R35, §5.10).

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

### R47 · A non-atomic side effect in another domain is written by the service that owns the operation, only with simple values and through infra/

Without elements of the other domain. **Its failure does not break the operation and is logged at the service's error boundary.** It never conditions the result of the operation: if it does, it is atomic (§5.9) or a precondition (R45). Which one applies is told by the table in §5.8.1.

<a id="r48"></a>

### R48 · The receipt

When an operation cannot happen unless another domain has done its part, **it requires it in its signature as a piece of data that only that domain issues**. Without it, it does not compile, so nobody can forget it. **Only the coordinating consumer exposes it**, and **only its domain builds it**. Whoever requires it checks in its service that it is the right one, and passes its policy simple values, not the receipt (R43).

<a id="r49"></a>

### R49 · A coordinating consumer is a member of the domain that owns the operation, is named after its use case and names its contracts after their service

It coordinates, it does not decide (§2.3): it joins several services, of its domain or of others, and passes what one gives to the method of the next. **If a step fails, it stops and that failure comes out**, unless the main operation can be done without it: then it goes on, and the response of the main one comes out (§5.8.2). Its use case is not named like any service of its domain (§6.2.4). **With services of other domains, only in declared pairs and without cycles** (§8.4, §8.5).

<a id="r50"></a>

### R50 · A domain of the shared kernel only has data rules and policies

It lives only in core/rules/data/ and in core/rules/policies/: it has no service rule or service use, no consumer, origin, adapter or infrastructure. The kernel shares data and pure rules, never operations, and it only counts in R38 and R43: no service creates, imports or calls another, whether it belongs to the kernel or not (R34). A common concept that needs an operation is a normal domain, and is reached by the ways of §5.8 (§5.10).

<a id="r51"></a>

### R51 · Only infra/ touches an external resource

The files, the database, the network, the processes, the system clock and randomness are only touched by infra/. A service use asks infra/ for them; it never touches them itself, and neither does any other element of core/. **And infra/ does not hand it over**: it gives values, types of its own, of a pure package or of format, never the resource (§5.2.4). **In core/, measuring or waiting for a time also belongs to infra/**, because it decides the response just like a date; in interface/, waiting is its own. **What an element of uses/ knows of its source is its format, not the resource** (§5.4): the type of a row an origin reads, or the one of a value a service use writes. **Opening the connection is touching the resource. The service rule knows neither**: it is the contract, it lives in rules/ and only uses pure packages (R31). What several service uses need to know at once, like which project is open, is also a resource, and lives in infra/ (§5.2.4).

<a id="r52"></a>

### R52 · A service use receives nothing when it is created

It takes its infra/, its origins, adapters and policies itself, and reads its configuration from configs/: it is the implementation with its technology. Its operations are its methods, and they receive only the data of the task and what another service gives, which a coordinating consumer passes to it (§2.3). It never receives another service. **A private method of its own can receive a piece of infra/**, like the database of another project; an operation of its contract cannot. To test it, the resource is replaced in infra/ (§8.3).

<a id="r53"></a>

### R53 · In interface/, no two files have the same name

In interface/, a container that groups a type of element does not go into the name of what lives deeper (R39), so two files from different places can arrive at the same name, at any level: a list view in layouts/settings/views/ and another in pages/settings/views/ would both be called list_view_settings. It is checked by looking at the names of the files (§8.4), and whoever creates the second one gives it another name: nothing that already exists is renamed. Two containers can have the same name as long as what they hold does not clash: injections/tasks/ and logic/tasks/ give tasks_injection_shared and tasks_logic_shared. What a tool generates does not count.

## 7.6 Cross-cutting concerns

Kitsune does not add an aspects or decorators layer for cross-cutting concerns, such as logging, authorization, caching, telemetry, or validation. A decorator, that is a service that wraps another service, would break the fixed structure of the service and the consumer. Instead, each concern falls into a place that already exists in the architecture.

| Concern | Where it lives |
|---|---|
| Cache, retries, pooling | Inside infra/. They are part of the technology and the service is unaware. |
| Error logging | At the error boundary of the service use, where they are already captured and translated. A single point per service. What writes the log, to a file, to the console or to an outside service, is a structure of infra/ (R51). |
| Request authorization | At the boundary of interface/, through middlewares or route guards, which cut off before reaching the consumer. |
| Request logging | The boundary of interface/ asks for it through a consumer an injection gives it (§4.4.1), immediately if it waits for nothing (§5.6), and infra/ writes it. interface/ does not know the logger (R13). |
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
