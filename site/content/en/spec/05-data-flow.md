---
source_hash: 956c0dda5e98e7ffcb81d930919297fa09c1f200c59f63273af19333cc9b332d
title: "5. Data Flow"
---
# 5. Data Flow

The data flow in Kitsune is one-way and predictable. From the moment interface/ receives a user action or an external request, to the moment it delivers a response, each element of the system fulfills exactly one responsibility and passes control to the next in the chain.

This chapter describes that journey step by step: what each element does, what it receives, what it returns, and how it connects to the next. The core/ flow is identical in frontend and backend. The only thing that changes is the entry point in interface/.

## 5.1 Flow diagram

The following diagram shows the complete journey of an operation in Kitsune, from when interface/ starts it to when it receives the final response:

![The data flow of Kitsune](diagrams/data-flow.svg)

## 5.2 Flow elements

### 5.2.1 Consumer Rule: core/rules/consumers/

It encapsulates the use case. It defines the public interface the logic of **interface/** can invoke without knowing anything about the concrete implementation. It receives the service rule as a dependency when it is instantiated, and never instantiates it on its own: it asks for the contract, which is abstract, and the injection gives it the service use that implements it. The one-to-one consumer receives one; the coordinator, several (§2.3.2).

The consumer is the boundary between interface/ and the system core. Everything interface/ needs to do with core/ passes through a consumer.

```dart
// core/rules/consumers/tasks/tasks_consumer_rule.dart
class TasksConsumerRule {
  final TasksServiceRule _service;
  TasksConsumerRule({required TasksServiceRule service}) : _service = service;

  Future<ResponseRule<TasksDataRule>> create(String title) =>
      _service.create(title);
}
```

### 5.2.2 Service Use: core/uses/services/

The concrete implementation of the service rule. It orchestrates the internal flow: it queries infra/ to obtain the raw data, stores it in the origin use, transforms it with the adapter use, and returns a ResponseRule\<T>. It is the most complex element of the flow and the only one that coordinates the other internal elements of core/.

**It receives nothing when it is created** (R52): it takes its infra/ itself, as in the example. Its operations are its methods, and they receive only the data of the task and what another service gives, if a coordinating consumer passes it.

```dart
// core/uses/services/tasks/tasks_service_use.dart
class TasksServiceUse implements TasksServiceRule {
  final AppDatabaseInfra _database = AppDatabaseInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<TasksDataRule>> create(String title) async {
    try {
      final raw    = await _database.insertTask(title: title);
      final origin = TasksOriginUse.fromSource(raw);
      final data   = TasksAdapterUse.toDataRule(origin);
      return SuccessResponseRule(data: data);
    } on InfrastructureException catch (error, stack) {
      _log.error(error, stack);   // what is caught is logged here and does not travel (§5.3)
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
```

**A service that grows is split into other services**, each one with its contract and its implementation, in the container of its domain (§2.3.1). There are no pieces of a service without a contract.

- **What only decides** goes to a policy (R41), and **what touches a resource**, to **infra/** (R51).
- **What a service needs from another**, even one of its own domain, is passed to it as a parameter of a method by a coordinating consumer (§2.3.2). Or it reads it itself at its source, through **infra/**, if it belongs to its domain.
- **What decides when it is split is not a number of lines**, but that each service can be understood whole on its own.

### 5.2.3 Policy Rule: core/rules/policies/

A pure business rule: it receives data rules and simple values and returns data rules and simple values. **It is not in the chain of the flow**: the service use **consults it** while it orchestrates, just as it uses the adapter. It does not access **infra/**, has no state, and does not produce the universal response: the service decides which response comes out of what the policy computed.

```dart
// core/rules/policies/trash/trash_policy_rule.dart
abstract final class TrashPolicyRule {
  static const Duration retention = Duration(days: 30);

  static bool isExpired(DateTime deletedAt, {required DateTime now}) =>
      now.difference(deletedAt) > retention;
}
```

**The concrete form is set by the language; what Kitsune requires is that it has no state.** In Dart, a class without instances with static members. In Go, functions of the domain package. In TypeScript, functions exported from the module. In a language without free functions, an object without fields. The name of the file and of the main unit follow the positional rule like the rest (`trash_policy_rule` → `TrashPolicyRule`).

**And time and randomness come in as data**: a policy that needs "now" (`now`) or a new identifier receives it, or receives a function that gives it, when several are needed. **It does not read a clock, does not wait and does not draw at random**: that would be an external resource, and would make it non-deterministic. A value the language does not promise to be the same in another run, like the *hash* code of an object, is also randomness if it is saved or shown.

### 5.2.4 infra/: core/infra/

It implements direct access to external resources: databases, external APIs, local storage, etc. The **service use** queries infra/ directly; infra/ knows nothing about the rest of the flow and returns the raw data exactly as it comes from the external source: **the data, never what it comes from**.

Its implementations are not fixed; they are created according to the needs of the project, one for each external resource the system uses. Each implementation completely encapsulates its technology: the rest of the system does not know which database engine is used or which HTTP client.

**Only infra/ touches an external resource** (R51): the files, the database, the network, the processes, the system clock, randomness. A service use asks **infra/** for it; it never touches it itself. **What an element of uses/ knows of its source is its format, not the resource** (§5.4): the type of a row an origin reads, or the one of a value a service use writes. **Opening the connection is touching the resource. The service rule knows neither**: it is the contract, it lives in rules/ and only uses pure packages (R31). And what several service uses need to know at once, like which project is open, is also a resource: it lives in **infra/**, and they all consult it there.

**infra/ does not hand over the resource**: whoever holds it can already touch it, even without naming it. What it hands over is a closed list, and what it returns counts the same as what it passes to a function it receives:

- **values of the language** (texts, numbers, dates, bytes), and lists, maps and records of them;
- **types of infra/'s own**, which come out through its barrel, its exceptions too;
- **types of a pure package**, which touches neither data nor platform (R31): what they hold comes from this same list;
- **types that only give the format of the source**, like the one of a row, which the project declares by name (§8.4). A row that can save or delete itself is not data: it is the resource;
- **what is already the caller's**: what the caller gives it, or what the function given by the caller returns, as in a transaction (§5.9).

It counts the same if it arrives later or one at a time, like a response that is awaited or a stream.

**The type that receives the operations of a package does not leave infra/**, not even if it receives them through another one: the one that inherits from a class of the package, or the one that embeds it, depending on the language. It is private, or its barrel does not re-export it, and nothing that comes out hands it over. What a service use sees is a type that only has the operations the project wrote in it. **And an operation of infra/ says what it does; it does not receive an order in the language of the resource**, like a query written by the caller.

**Measuring or waiting for a time in core/ also belongs to infra/**, even a wait of zero: if a service gives up after five seconds, time decides its response, and testing it would mean waiting for them. In interface/, a wait belongs to the screen, and a moment still belongs to infra/. **Randomness that ends up in a piece of data is given by infra/**; the one that only decorates the screen belongs to the screen.

**In core/, every value has a known type**, where the language checks them. A value whose type is not checked (in Dart, `dynamic`) lets the resource be used without naming it. One of which only being an object is known can be handed over, because using it requires saying what it is, and inside it goes only what the list allows. That is why **uses/ does not turn a value into a function**: it would be the resource, in another disguise.

```dart
// core/infra/database/app/app_database_infra.dart
class AppDatabaseInfra {
  static final AppDatabaseInfra instance = AppDatabaseInfra._();
  AppDatabaseInfra._();

  Future<TasksRow?>      taskById(int id)              { /* consulta concreta */ }
  Future<List<TasksRow>> allTasks()                     { /* consulta concreta */ }
  Future<TasksRow>       insertTask({required String title}) { /* concrete insert */ }
}
```

### 5.2.5 Origin Use: core/uses/origins/

It stores the raw data exactly as it returns from infra/, without any transformation. It is the source of truth for the external data within the system. Its only responsibility is to faithfully preserve the structure of the original data so that the adapter use can transform it.

```dart
// core/uses/origins/tasks/container/tasks_origin_use.dart
class TasksOriginUse {
  final int id;
  final String title;
  final String createdAt;   // kept exactly as it comes from the source

  TasksOriginUse({required this.id, required this.title, required this.createdAt});

  factory TasksOriginUse.fromSource(TasksRow row) => TasksOriginUse(
    id: row.id,
    title: row.title,
    createdAt: row.createdAt,
  );
}
```

### 5.2.6 Adapter Use: core/uses/adapters/

It converts an origin use into a data rule, or, when what goes out is a single value, the raw data into a value of the language (§5.4). It is the only point of transformation between the raw data and what core/ delivers. When writing it does not do the reverse conversion, because the data does not go back to the origin it came in with. If the service writes a few values, like the title of a new task, it passes them to infra/ as simple values. If it writes a whole data rule, the adapter converts it into a **write origin**, different from the read one, with only the fields that are written: never those the source generates (§5.5, R32).

```dart
// core/uses/adapters/tasks/tasks_adapter_use.dart
class TasksAdapterUse {
  // Read: this is where the transformation happens.
  static TasksDataRule toDataRule(TasksOriginUse origin) => TasksDataRule.fromParts(
    id: origin.id,
    title: origin.title,
    createdAt: DateTime.parse(origin.createdAt),   // the origin stored text
  );

  // Write: only write fields, never the ones the source generates.
  static WriteTasksOriginUse toWriteOrigin(TasksDataRule data) => WriteTasksOriginUse(
    title: data.title,
  );
}
```

### 5.2.7 ResponseRule<T>: core/rules/responses/

The universal return type of the system. Every core operation responds through it: a one-off operation delivers a single ResponseRule\<T>, and a continuous operation delivers a stream of ResponseRule\<T> over time. It can be a SuccessResponseRule\<T>, with the data and an optional technical message, or a FailureResponseRule\<T>, which wraps a typed failure from the taxonomy. The message, of a success or of a failure, is for the log and is never shown (§5.3). Unit is the type of the data when the operation returns no payload.

**ResponseRule\<T>** is an algebraic type: it is unique across the whole project, it is not split by domain, and it is never extended outside **core/rules/responses/**. The base type and its variants live together in the composite barrel of **responses/**, and the failure taxonomy is organized in its own Domain inside that same structure.

```dart
// core/rules/responses/responses_rules.dart

/// System's algebraic response type.
sealed class ResponseRule<T> {
  const ResponseRule();

  bool get isSuccess;
  bool get isFailure => !isSuccess;

  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });
  /// Asks for the next operation only if this one went well; if not, its failure
  /// pasa tal cual y la siguiente no se llama.
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  );

  /// La misma respuesta con otro dato; un fallo queda igual.
  ResponseRule<R> map<R>(R Function(T data) convert);
}

final class SuccessResponseRule<T> extends ResponseRule<T> {
  final T data;
  final String? message;

  const SuccessResponseRule({required this.data, this.message});

  @override
  bool get isSuccess => true;

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  }) => onSuccess(data, message);

  @override
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  ) => next(data);

  @override
  ResponseRule<R> map<R>(R Function(T data) convert) =>
      SuccessResponseRule(data: convert(data), message: message);
}

final class FailureResponseRule<T> extends ResponseRule<T> {
  final FailuresResponseRule failure;

  const FailureResponseRule({required this.failure});

  @override
  bool get isSuccess => false;

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  }) => onFailure(failure);

  @override
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  ) async => FailureResponseRule(failure: failure);

  @override
  ResponseRule<R> map<R>(R Function(T data) convert) =>
      FailureResponseRule(failure: failure);
}

/// Sentinel for operations with no payload.
final class Unit {
  const Unit._();
}

const unit = Unit._();
```

**Three operations, and none creates a response out of nothing:**

| Operation | What it does | Who uses it |
|---|---|---|
| `resolve` | Takes out what is inside, through its two branches (R21) | Whoever consumes the response: the logic of **interface/**, and a coordinator that goes on without what failed |
| `andThen` | Asks for the next operation **only if this one went well**; if not, its failure passes through as it is | The coordinating consumer |
| `map` | Changes the data of a success; a failure stays the same | The coordinating consumer |

**With them a coordinator carries the responses without building them**: it cannot invent a success or a failure, or turn one into the other, and R29 holds for it too. What it does when a step fails is in §5.8.2.

**The names adapt to the language, with one limit**: `andThen` is never called `then`. In JavaScript and TypeScript, an object with a `then` method is taken for a promise, and awaiting it runs it instead of returning it.

Composite barrel of the **failures/** domain, with the sealed base:

```dart
// core/rules/responses/failures/failures_responses_rules.dart

/// Base de la taxonomía de fallos. Sellada para permitir resolución exhaustiva.
/// The subtypes live in container/ and are composed with part (same library).
library;

part 'container/not_found_failures_response_rule.dart';
part 'container/validation_failures_response_rule.dart';
part 'container/fields_validation_failures_response_rule.dart';
part 'container/conflict_failures_response_rule.dart';
part 'container/unauthorized_failures_response_rule.dart';
part 'container/infrastructure_failures_response_rule.dart';

sealed class FailuresResponseRule {
  /// Technical, for the log; never shown (§5.3). Optional and positional:
  /// un fallo de la 2.0 construido con su mensaje sigue compilando.
  final String message;
  const FailuresResponseRule([this.message = '']);
}
```

The concrete types, in the domain's generic:

```dart
// core/rules/responses/failures/container/not_found_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class NotFoundFailuresResponseRule extends FailuresResponseRule {
  const NotFoundFailuresResponseRule([super.message]);
}

// core/rules/responses/failures/container/validation_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class ValidationFailuresResponseRule extends FailuresResponseRule {
  const ValidationFailuresResponseRule([super.message]);
}

// core/rules/responses/failures/container/fields_validation_failures_response_rule.dart
part of '../failures_responses_rules.dart';
/// A failure of its own refines one of the five (§4.3): it is a validation,
/// with its own data.
final class FieldsValidationFailuresResponseRule extends ValidationFailuresResponseRule {
  final Map<String, String> fields;   // field → key of its reason, never a sentence
  const FieldsValidationFailuresResponseRule(this.fields);
}

// core/rules/responses/failures/container/conflict_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class ConflictFailuresResponseRule extends FailuresResponseRule {
  const ConflictFailuresResponseRule([super.message]);
}

// core/rules/responses/failures/container/unauthorized_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class UnauthorizedFailuresResponseRule extends FailuresResponseRule {
  const UnauthorizedFailuresResponseRule([super.message]);
}

// core/rules/responses/failures/container/infrastructure_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class InfrastructureFailuresResponseRule extends FailuresResponseRule {
  const InfrastructureFailuresResponseRule([super.message]);
}
```

**The language sets the concrete form; what Kitsune requires is that the taxonomy be closed and resolvable by all its cases.** Closed: no failure exists outside it. Resolvable by all its cases: whoever consumes it can handle each one, and the language warns them if one is missing, when the language knows how to. The one above is Dart's form, a sealed hierarchy.

When container/ groups a sealed hierarchy, the domain barrel composes it with part/part of instead of export, because Dart requires the subtypes of a sealed class to live in the same library. It is the same mechanism as the generated files (.g.dart). container/ and exhaustive resolution are preserved.

## 5.3 Error boundary

Error handling has a single, explicit boundary, so that the universal response is truly the only result channel of the core.

- **infra/** throws its own exceptions, already classified. One of the resource that it did not expect may come out too, and the **service use** catches it **without naming it**: what it means belongs to infra/ (R51). It never produces a failure from **rules/**, because it knows neither **rules/** nor **uses/.**
- **uses/** catches and translates. Since **infra/** is only consumed from **uses/**, catching the exception and translating it into a typed failure happens in the **service use**, which is the only producer of the universal response. That is also where the failures that do not come from an exception are decided, for example an empty result that corresponds to a not-found case.
- Nothing crosses above. No exception crosses above the service use. **interface/** never receives an exception from the core: it always receives the universal response and resolves it through its two branches.

> [!NOTE]
>
> **Error boundary**
>
> infra/   → throws (its own exceptions; one of the resource that it did not expect may come out too).
>
> uses/    → captures and translates into a typed failure inside FailureResponseRule.
>
> core/    → never lets an exception escape toward interface/.
>
> A capture-and-translate helper avoids repeating the pattern in each method, without moving the location or the responsibility.

**What is known about the errors of a resource belongs to its structure of infra/**, also when several services use it. infra/ throws them already classified, with its own exceptions (it could not be reached, the server failed, it does not exist), because only it touches the resource (R51): what a status code or a connection error means belongs to the resource, not to the domain. **Each service, at its boundary, says which failure of its domain each one is**, one line per case. That way the classification is not repeated in each service, and no shared place is needed in uses/.

### 5.3.1 The failure carries no sentences for people

**core/ is not tied to a language and does not write sentences for people**: it decides **why** something failed, and whoever talks to the person, **interface/** (§4.5), decides **how to say it**.

- **If a failure has to say more than its type, it carries a key that core/ defines**, and that it interprets from the origin's response, at the error boundary. **The raw text or code of the origin is never the key**: the message of an exception or the error code of a database belong to the origin, and change with it.
- **Showing the failure is optional**, and the developer decides it. **A failure with neither key nor message is valid**: it states its type.
- **The message is technical**: it serves the log (§7.6) and **is not what is shown**. It is no longer mandatory. The same holds for the optional message of a success.
- **What is caught from an outside resource is logged at the error boundary and does not travel** in the failure.
- **The norm does not impose the form, only the principle.** The key can be **the type** of a failure of its own (§4.3) or **a code of the domain's own**, and the translation is that of each technology. The concrete forms in an interface with screens are in [Kitsune for screens](../implementations/screens/kitsune-screens.md#10-failures-the-key-and-the-sentence), and how they are written in a technology is taught by its tutorial.

**Without breaking 2.0**: a failure that was built with its message is still built the same way. What changes is that the text no longer reaches the person. How it stops being mandatory depends on the language: in Dart, the message becomes **positional and optional**, and a key, if there is one, comes in through a named constructor, because Dart does not allow mixing optional positional parameters with named ones.

**Why**: a core/ that writes sentences is tied to a language and to a way of speaking, and whoever consumes it (a screen, another screen, another system through an API) cannot say it differently. With the key, core/ says what it knows, and each interface says it in its own way.

### 5.3.2 Searching in the words the interface writes

**core/ does not write the words the person reads, but it can work with them.** A search often looks at texts core/ does not know, because interface/ writes them: the name of a category, of a status, or of a language. What matches is still business logic (R41), so **interface/ passes those words through the consumer, and a policy decides**:

- **interface/ passes candidates**: the identifier of each element and its texts, **each text with the field it comes from**. They are simple values, never a data rule built by interface/.
- **core/ fixes which fields there are**: the type of the candidate is part of the signature of the operation. interface/ fills them all in, removing none and filtering nothing beforehand. A field can have several texts, such as the topics of a project.
- **The policy decides which fields count, how they are compared, what weighs more, and in what order they go**, and the operation responds with the identifiers of those that match, in their order.
- **If interface/ shows why each one matches** (it highlights it, or says it), the response also carries, for each element, **the list of its matches: the field and the text**, as values. That way interface/ does not compare again, and it is still the one that writes the sentence.
- **It is an immediate operation** (§5.6): it waits for nothing.

```dart
// interface/ · the logic, when the person types in the search box.
// It provides the words the person sees, and does not decide which ones count.
_consumer.search(
  query: query,                 // what the person typed
  candidates: [
    // One candidate for each project interface/ already received from core/.
    for (final project in projects)
      (                         // the candidate: only simple values
        id: project.id,
        name: project.name,
        // categoryText, stageText and topicText belong to interface/:
        // they give the word the person reads, in their language.
        category: categoryText(project.category),
        stage: stageText(project.stage),
        // A field with several texts: one per topic.
        topics: [for (final topic in project.topics) topicText(topic)],
      ),
  ],
);
// core/ answers with the ids that match, in their order: its policy decides it.
```

**interface/ says which words the person reads; core/, which ones match.** If the texts are already in the data rules, no candidates are needed: the policy reads them from there.

**If several domains compare in the same way**, how a text is compared (ignoring case and accents, for example) is a concept of the shared kernel (§5.10), with its policy. Each domain decides with its own policy which fields count, and the interface asks the consumer of that domain.

## 5.4 The origin as a boundary DTO and the adapter as a firewall

The origin may know the format of its source. Since each origin exists for a single source, it is natural for it to know how to read it, whether a transport format or an already-typed object delivered by a concrete engine. This does not break Kitsune's agnosticism, because the guarantee is defined from the adapter upward: the data rules and all the logic in rules/ never know the source. The adapter is the firewall that produces the agnostic data rule.

The construction of the origin respects the direction of dependencies: infra/ returns its raw data, and it is the service use that builds the origin from that raw data and then passes it to the adapter. infra/ never knows the origin.

```dart
// read, inside the service use
final row    = await _database.taskById(id);          // infra returns its raw data
final origin = TasksOriginUse.fromSource(row); // the origin knows its source
final data   = TasksAdapterUse.toDataRule(origin); // firewall: agnostic data rule
return SuccessResponseRule(data: data);
```

**Everything that comes out of infra/ toward the response passes through an adapter, however much data there is**: an entity, a list, or a single value.

- **If it is an entity**, the adapter converts it into its data rule, from the origin.
- **If it is a single value**, the adapter converts it into a value of the language, even when the source already delivers it in that type. No origin is needed, because a single value has no structure to reflect: the adapter receives the raw data. As soon as what the source delivers has structure, such as two fields or more, there is an origin. The conversion may be a single line, but the adapter is still the only place that knows the source, and if the source changes its format tomorrow, only the adapter changes.

```dart
// a single value, inside the service use
final raw   = await _infra.dailyMessage();          // the raw data from the source
final value = MessagesAdapterUse.toValue(raw);      // a String of the language
return SuccessResponseRule(data: value);
```

**What does not come from infra/ does not need one**: `Unit`, a value the service or a policy computes, or a value from infra/ that the service only uses to decide and that does not go out in the response, such as the number of rows a write changed.

**What decides it is not how long the data lives or whether it is stored, but whether it crosses from the source into core/.** A piece of data that is only shown and disappears with the screen also came from infra/, and goes through its adapter like any other.

### 5.4.1 What the adapter cannot convert

**The adapter converts, or declares that it cannot convert.** Faced with data that does not fit the data rule, the adapter returns **a typed result that says it could not, and why**. **It never decides what is done with it**: repairing it, keeping it aside, or discarding it is a decision of the service use, which can compute it with a policy.

There are two ways to declare it, depending on what is needed to decide, and both comply:

- **If fixing a field needs something its data rule does not have** (the clock, another row, an account), **the field travels declared up to the policy**: a reading of the domain with that field as *read, or could not be and why*.
- **If "unconverted" is what the data rule itself gives to what was not stated** (the value the writer omits when saving), **the field is left unconverted** and takes that value; **an element that cannot be built does not get in**; and **both are declared in a separate list**: where, why, and what was written, as it was. The policy decides with that list in front of it, and can warn, keep, or rebuild without touching the adapter.

**Leaving a field unconverted is not repairing it**: it is inventing nothing. What would be deciding is putting in a value the model would not give by itself; that value, if needed, is knowledge of the model and becomes its default. The second way is the one for a nested format, such as a document with hundreds of fields, where the first would force a whole second model in parallel.

## 5.5 Writing

When writing, the side that goes toward the source handles only write fields, never the fields the source generates on its own. That is why the read origin never has conversion methods toward the source: it would include fields that at the moment of writing do not yet exist.

The hard invariant is that infra/ never receives a data rule or a read origin. Since the interior of a service method is free, two equivalent forms are accepted: that the service itself prepares the write representation and passes it to infra/, or that infra/ exposes a method with the simple values it needs and builds it internally. Both keep the types from rules/ and the read types out of infra/.

> [!NOTE]
>
> **Write rules**
>
> 1. The data rule never has methods to serialize an entity toward the source: **its origin mirrors it, and its adapter reads it and writes it**. **What it does have is the stored form of a value** (a date stamp, the name of a state), which is its own and which the adapters use (§5.10, R22).
>
> 2. The read origin never has conversion methods toward the source.
>
> 3. The write form contains only write fields.
>
> 4. infra/ never receives a data rule or a read origin.

## 5.6 Real time

The flow admits two wrappers over the same universal response type, depending on how the result is delivered over time. A one-off operation delivers a single result, and it is the case for most operations. A continuous operation delivers a stream of results over time, for example a reactive query or a persistent connection.

In both cases the content is the universal response. Each emission of a continuous operation is also a success or a failure, so that errors occurring midway through the flow arrive through the same typed channel as the data and the core keeps a single response channel.

> [!NOTE]
>
> **The two wrappers**
>
> One-off operation   → a single ResponseRule\<T>.
>
> Continuous operation → a stream of ResponseRule\<T> over time.
>
> The content is always the same: the system's universal response.
>
> The only thing that changes is how it is delivered over time.

**A one-off operation delivers its response immediately or deferred.** It is deferred when it waits for an external resource; **if it waits for nothing, it can be immediate** (synchronous). The form of the response does not change: it is still **ResponseRule\<T>**. This way, a domain operation that has to be resolved in the same instant, such as an interactive edit, goes through the consumer like any other.

The persistent connection or subscription is an external resource and lives in **infra/**. The adapter transforms each emission and the logic of **interface/** consumes the stream and updates the state. Real time adds a rule of its own: the lifecycle of the subscription. Whoever subscribes, normally the logic, is responsible for canceling the subscription when appropriate, for example when the screen is disposed. Without that cancellation, resource leaks occur.

## 5.7 Output serialization

Input and output are symmetric. On input, the origin lives in **core/uses/** as a DTO from the source and the adapter takes it to the data rule. On the output of a backend, a presenter lives in **interface/** as a DTO toward the client and takes the data rule to produce the transport form. The data rule is the agnostic pivot in the middle: **core/** owns the reading of sources and **interface/** owns the delivery to the client.

| Direction | Element and location |
|---|---|
| Input | origin (core/uses/origins/) converts the data from the source, and the adapter takes it to the data rule. |
| Pivot | data rule (core/rules/data/), agnostic of the source and of transport. |
| Output (backend) | presenter (interface/) converts the data rule into the form the client expects. |

In frontend there is no presenter: reading requires no serialization, because the view reads the fields of the **data rule** directly. When formatting for display is needed, that formatting lives in **interface/** and never in the data rule.

## 5.8 Use-case coordination

Service uses are atomic: a service use never coordinates with other service uses. The coordination of several use cases lives in the logic of **interface/** (§4.4), which consumes several consumers and coordinates them. In a frontend, the logic also handles the state of the interface. In backend it is symmetric but without interface state, that is pure orchestration, with thin entry points.

If a flow joins several use cases of different domains, the logic consumes the corresponding consumers through the injections and coordinates them explicitly. A single use case that needs several services, of its domain or of others, is coordinated by a coordinating consumer (§2.3.2, R49). Kitsune favors the explicit, traceable flow, and that is why it does not introduce an event bus in the base documentation. An out-of-process asynchronous messaging can be added as a deliberate and documented extension if a system truly requires it. When an operation needs something from another domain, the mechanism is decided by the table in §5.8.1.

**Who coordinates:**

```text
Service use  → atomic. It orchestrates infra, origin, adapter, and consults policies.
               It does not call other services.
Policy rule  → decides. Pure: it does not orchestrate or access infra. It only consults another policy of its domain or of the kernel.
Consumer     → exposes the use case. It delegates to its service rule.
Consumer     → (coordinating form) exposes ONE use case that needs several
coordinator    services, of its domain or of others: it calls them in order, passes
               what one gives to the method of the next, and does not decide.
The logic    → coordinates several consumers and, in a frontend, keeps the state.
```

### 5.8.1 The table between domains

When an operation needs something from another domain, no mechanism is invented for each case. Three questions are answered, in order, and the first one that fits decides:

1. **Do you only need to read its data?**
   Use a **read model** (R44).
2. **Must what you change there be committed or undone together with your operation?**
   Make it **atomic, in your service** (§5.9).
3. **If not, what do you need from the other domain?**
   - **That it runs one of its use cases**: a **coordinating consumer** (§2.3, R49). If your operation cannot happen without that use case, it also requires a **receipt** in its signature (R45, R48).
   - **Only to record a fact**: a **non-atomic side effect**, which your service writes with simple values through infra/ (R47).

**They are four distinct situations, not four exceptions.** A new case does not need a new rule: it needs to answer the three questions.

**The test that tells 2 from 3** is the one in §5.9: *is it committed or undone together?* A backup taken before deleting is not undone if the deletion fails, so it is not atomic: it is a prior use case (3). Creating the first task of a new project is undone with it, so it is atomic (2).

### 5.8.2 When a step of a coordinator fails

A coordinating consumer asks for several operations, and any of them can fail. **What it does then is decided by two questions, in this order:**

1. **If it fails halfway, does what is already done have to be undone?** Yes: it is not a coordinator, it is an **atomic** operation, in a single service (§5.9). It is question 2 of the table between domains (§5.8.1), and it also holds inside a single one.
2. **If not, can the main operation be done without this step?** The **main** one is the one that gives the use case its name: in "delete a project with its backup", delete.

| Can it be done without this step? | What the coordinator does | Which response comes out |
|---|---|---|
| **No** | It stops, and does not call the next ones. If nobody may forget it, the main operation requires it as a receipt (R45, R48) | The first failure, as it is |
| **Yes, and the person does not need to know** | It goes on. A technical error was already logged by the service that failed (§7.6) | That of the main operation |
| **Yes, and the person has to know** | It goes on | That of the main operation, with a piece of data that says what was not done |

**Stopping is the normal thing**: going on is what is justified, in the comment of the coordinator. **A failure that does not stop never turns the response into a failure**: the main thing was done, and saying it failed would lead the person to repeat it.

```dart
// core/rules/consumers/projects/container/removal_projects_consumer_rule.dart
// The failure stops: without a backup nothing is deleted.
Future<ResponseRule<Unit>> delete(int id) async =>
    (await _projects.fetchById(id)).andThen(
      (_) async => (await _backups.guard(id)).andThen(
        (backup) => _projects.delete(id, backup),
      ),
    );

// core/rules/consumers/tasks/container/finishing_tasks_consumer_rule.dart
// The failure does not stop, and it is said: the tasks stay finished without their backup.
Future<ResponseRule<FinishedTasksDataRule>> finish(int projectId) async {
  final finished = await _tasks.finishAll(projectId);
  return finished.andThen((_) async {
    final backup = await _backups.guard(projectId);
    return finished.map(
      (count) => FinishedTasksDataRule.fromParts(
        count: count,
        hasBackup: backup.resolve(onSuccess: (_, _) => true, onFailure: (_) => false),
      ),
    );
  });
}
```

**And four consequences:**

- **If the main operation and a step that does not stop both fail, the failure of the main one comes out**, even if the other failed first: it is the reason what was asked for was not done.
- **What a step already did stays done.** A coordinator does not undo. That is why what can fail without leaving anything goes first, like checking that the project exists before copying it. If what stays is a problem, the answer to question 1 was yes.
- **The coordinator does not decide a reason for failure.** "It is in use" or "there is nothing to restore" is answered by a service, with its policy, and the coordinator passes it on.
- **The response always comes from a service.** If all the steps are optional, the service that owns the operation answers at the end, with what was achieved.

## 5.9 Atomicity and transactions

When an operation must be atomic, that is, when several writes are committed or rolled back together, atomicity is a method of a service use and not a coordination in the logic of **interface/**. The logic never opens a transaction. The transaction is a capability of the technology, it lives in **infra/**, and the service use controls the boundary by invoking it from its method.

This also resolves the case of an atomic operation that touches several domains: it is resolved within the method of the service that owns it, and the isolation between domains is kept at the data level through reference by identifier.

There are two distinct situations. In an operation over a single transactional resource, the transaction of that resource covers atomicity. In an operation that crosses resources, for example a transactional resource together with one that is not, there is no transaction that spans both and compensation is used. The rule of order is to execute the external effect within the transaction whenever possible, to obtain automatic rollback, and to compensate explicitly the non-transactional side when it is not possible.

| Situation | Mechanism |
|---|---|
| Several writes to the same transactional resource | Transaction of the resource, invoked from the service use method. |
| Operation that crosses resources | Compensation: the effect of the non-transactional side is explicitly undone on a failure. |

**Whoever compensates answers with a failure, and does not rethrow the exception**: the service catches it where it happens, logs it, undoes what it already did and returns its failure (R19, §5.3).

**Which pieces the atomic case uses.** To write the other domain's part inside its transaction, the service that owns the operation **uses that domain's policies and adapter, never its service**, and **does not embed its data rules in its own**. It is declared in the list of pairs (§8.4, R35).

**The mandatory precondition.** When an operation **cannot be done unless another domain has first done a use case of its own**, and leaving it to the logic of **interface/** would break the guarantee the day a path forgets it, **the coordinating consumer coordinates it** (§2.3), and **the operation requires the result as a receipt in its signature** (R48). The service that owns the operation calls no one: it simply cannot run without the receipt. If the precondition is a whole use case, with its state, its concurrency, and its retries, copying it into each owner would not work: **two copies of a barrier are not a barrier**.

**The non-atomic side effect.** There is a third case, **after** rather than before: an operation that, **after** doing its part, has to **leave a record in another domain**, where **that record cannot condition the result** (an activity log, a business metric, a usage counter). It is not atomic on purpose, and it cannot be delegated to the logic of **interface/** without losing the fact that there is **a single emitter**. **The service that owns the operation writes it, only with simple values and through infra/** (R47): without data rules, adapters, or policies of the other domain, because the meaning of those values belongs to whoever reads them. **Its failure does not break the operation, and it is logged at the service's error boundary** (§7.6): an effect that fails silently is a gap nobody sees.

**What this is not:** an event bus. There are no subscribers or publishing: there is a single known writer, in the method that owns the operation. If the system truly needs to react to events between domains, that is still the deliberate extension that §5.8 leaves out of the Base.

## 5.10 Types shared between domains

The isolation between domains is upheld by two rules. The first is reference by identifier: a data rule references an entity of another domain by its identifier and never embeds its data rule. If a view needs data from several domains, it is the logic of **interface/** that combines them. The second is a bounded shared kernel: only the concepts that are truly cross-cutting, stable, and identical everywhere are declared as kernel, so that both domains depend on something common and not one on the other. The admission criteria are strict so that the kernel does not become a catch-all. And to read data from another domain there is a third way, the read model.

| ✓ Correct | ✗  Incorrect |
|---|---|
| `TasksDataRule with ownerId of type text` | `TasksDataRule with an embedded UsersDataRule` |
| `Money or Email in the shared kernel` | `A complete entity of another domain in the shared kernel` |
| `La lógica combina tarea y usuario para la vista` | `El data rule de tasks importa el de users` |

**The shared kernel is a common declaration, not a container.** Each cross-cutting concept **is still its own domain**, with its usual positional name, and **is declared as kernel** in a list of the project, next to that of declared pairs of §8.4, **each one with its reason**. What the rule protects is **the direction of the dependency**: that two domains depend on something common and not one on the other. A common container would force every concept to be renamed and would end up being the catch-all that is to be avoided.

**Where it is.** The shared kernel belongs to **core/**, specifically to **core/rules/**. A domain of the kernel has its data rules in `core/rules/data/` and, if it has any, its policies in `core/rules/policies/`, in a domain container like that of any other. What makes it kernel is not its place, but being in the list, `kernel` in `kitsune.json`, which the architecture tests read (§8.4, §8.5).

```text
core/rules/
├── data/
│   ├── money/       ← a Domain declared as kernel
│   ├── tasks/       ← its data rule may import money/'s
│   └── users/       ← tasks/'s may not import this one
└── policies/
    └── money/       ← the kernel's policies, if it has any
```

**It has nothing to do with what is global in interface/** (§4.4), even if the project puts that in a `shared/` container. The name comes from DDD's *shared kernel*, a core that several domains share, and what it shares are business types and rules, not pieces of the interface.

- **The admission criteria**, strict and written: **stateless**, **with no identity of its own** (a value object or a rule, never an entity), **identical for all its users**, and **knowing no domains other than those of the kernel**.
- **It only has data rules and policies** (R50). What is cross-cutting in a real project is mostly rules: comparing two lists, inheriting a default value. **A domain of the kernel has no service rule or service use, no consumer, origin, adapter or infrastructure**: it only exists in `core/rules/data/` and in `core/rules/policies/`. **The kernel lets data and pure rules be shared, never operations.** That is why declaring a domain as kernel opens no door between services: **no service creates, imports or calls another**, whether it belongs to the kernel or not (R34). What the service use of any domain can do is invoke a policy of the kernel (R43), which is a pure rule and not a service.
- **If a common concept needs an operation, it is not kernel.** If it has to be read from a source, stored or asked from a consumer, it is a normal domain, and the others reach it by the ways of §5.8: the logic of **interface/**, the coordinating consumer or a read model of their own. **It is not declared as kernel to save that coordination.**
- **The stored form of its values lives in its data rule.** Reading and writing a kernel value as it is stored (a date stamp, a day, the name of a file) **is not a rule: it is its stored form**, like that of any data rule (R22). **Any adapter or data rule uses it**; that way the adapter converts without calling a policy (R42), and what cannot be read it declares (§5.4). If the value belongs to the language itself, such as a `DateTime`, its data rule has no instances: it is the home of its stored form, like a package in Go or a module in TypeScript.
- **It holds the same in another language**: in Go, packages; in TypeScript, modules. A list of admitted modules is written the same way in all of them, and it does not force reorganizing the tree of a project that already exists.

R38 and R43 say it like this: **a data rule can import that of a domain of the kernel**, and **a policy knows the data rules and the policies of its domain and those of the kernel**. **They are the only two doors the kernel opens**: R42 recalls that of the policies, and R50 says what a domain can have in order to be in the list.

**The third way: the read model.** When a service needs to **read** data that another domain persists, for a business validation or because its logic spans several domains, **it reads them through infra/, with an origin, an adapter, and a data rule of its own domain**, which describe only what it needs from that data. **It never uses the other domain's elements or its service, and it does not write**: writing in another domain is still exclusive to the atomic case of §5.9 (R44).

**The shape of what is read is repeated in the read model**, and that is the price of not coupling contracts. A test of the reading service against the real resource watches over it.

## 5.11 Entry point: frontend vs backend

The internal flow of **core/** is identical in both contexts. The only difference is which element of **interface/** starts the flow, who invokes the consumer and how the final response is processed. The entry point receives what comes from outside; the logic invokes the consumers the injections give it (§4.4.5, R28).

|  | Frontend | Backend |
|---|---|---|
| Entry point | State manager of a page or layout | Handler, command, or listener |
| Receives | User action | Request, argument, or event |
| Who invokes the consumer | The entry point itself, which is the logic | The logic, to which the entry point passes the request |
| Invokes consumer via | Injection of the injections/ container | Injection of the injections/ container |
| Processes SuccessResponseRule | Updates visual state, navigates, or refreshes data | Returns a response with the data |
| Processes FailureResponseRule | Shows the error to the user | Returns a response with an error code |
