---
source_hash: dca42eb3e094d563ef0ec6fa61610cdd2729d100bce5eb9dd5652944c3c1e978
title: "5. Data Flow"
---
# 5. Data Flow

The data flow in Kitsune is one-way and predictable. From the moment interface/ receives a user action or an external request, to the moment it delivers a response, each element of the system fulfills exactly one responsibility and passes control to the next in the chain.

This chapter describes that journey step by step: what each element does, what it receives, what it returns, and how it connects to the next. The core/ flow is identical in frontend and backend. The only thing that changes is the entry point in interface/.

## 5.1 Flow diagram

The following diagram shows the complete journey of an operation in Kitsune, from when interface/ starts it to when it receives the final response:

![](images/data-flow.png)

## 5.2 Flow elements

### Consumer Rule: core/rules/consumers/

It encapsulates the use case. It defines the public interface that the entry point can invoke without knowing anything about the concrete implementation. It receives the service rule as a dependency when instantiated, never instantiating it on its own.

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

### Service Use: core/uses/services/

The concrete implementation of the service rule. It orchestrates the internal flow: it queries infra/ to obtain the raw data, stores it in the origin use, transforms it with the adapter use, and returns a ResponseRule\<T>. It is the most complex element of the flow and the only one that coordinates the other internal elements of core/.

```dart
// core/uses/services/tasks/tasks_service_use.dart
class TasksServiceUse implements TasksServiceRule {
  final AppDatabaseInfra _database = AppDatabaseInfra.instance;

  @override
  Future<ResponseRule<TasksDataRule>> create(String title) async {
    try {
      final raw    = await _database.insertTask(title);
      final origin = TasksOriginUse.fromSource(raw);
      final data   = TasksAdapterUse.toDataRule(origin);
      return SuccessResponseRule(data: data);
    } on InfrastructureException catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.message),
      );
    }
  }
}
```

### infra/: core/infra/

It implements direct access to external resources: databases, external APIs, local storage, etc. The use/ queries infra/ directly; infra/ knows nothing about the rest of the flow and returns the raw data exactly as it comes from the external source.

Its implementations are not fixed; they are created according to the needs of the project, one for each external resource the system uses. Each implementation completely encapsulates its technology: the rest of the system does not know which database engine is used or which HTTP client.

```dart
// core/infra/database/tasks/tasks_database_infra.dart
class TasksDatabaseInfra {
  static final TasksDatabaseInfra instance = TasksDatabaseInfra._();
  TasksDatabaseInfra._();

  Future<TasksRow?>      byId(int id)              { /* consulta concreta */ }
  Future<List<TasksRow>> all()                     { /* consulta concreta */ }
  Future<TasksRow>       insert({required String title}) { /* concrete insertion */ }
}
```

### Origin Use: core/uses/origins/

It stores the raw data exactly as it returns from infra/, without any transformation. It is the source of truth for the external data within the system. Its only responsibility is to faithfully preserve the structure of the original data so that the adapter use can transform it.

```dart
// core/uses/origins/tasks/tasks_origin_use.dart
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

### Adapter Use: core/uses/adapters/

It converts an origin use into a data rule. It is the only point of transformation between the raw data and the clean domain model. An adapter use can also perform the reverse conversion from data rule to origin use when the flow requires it, as in write operations.

```dart
// core/uses/adapters/tasks/tasks_adapter_use.dart
class TasksAdapterUse {
  // Read: this is where the transformation happens.
  static TasksDataRule toDataRule(TasksOriginUse origin) => TasksDataRule(
    id: origin.id,
    title: origin.title,
    createdAt: DateTime.parse(origin.createdAt),   // the origin stored text
  );

  // Write: only write fields, never id or createdAt.
  static TasksWriteOriginUse toWriteOrigin(TasksDataRule data) => TasksWriteOriginUse(
    title: data.title,
  );
}
```

### ResponseRule<T>: core/rules/responses/

The universal return type of the system. Every core operation responds through it: a one-off operation delivers a single ResponseRule\<T>, and a continuous operation delivers a stream of ResponseRule\<T> over time. It can be a SuccessResponseRule\<T>, with the data and an optional message, or a FailureResponseRule\<T>, which wraps a typed failure from the taxonomy. Unit is the type of the data when the operation returns no payload.

**ResponseRule\<T> i**s an algebraic type: it is unique across the whole project, it is not split by domain, and it is never extended outside **core/rules/responses/**. The base type and its variants live together in the composite barrel of **responses/**, and the failure taxonomy is organized in its own Domain within that same structure.

```dart
// core/rules/responses/responses_rules.dart

/// System's algebraic response type.
abstract class ResponseRule<T> {
  const ResponseRule();

  bool get isSuccess;
  bool get isFailure => !isSuccess;

  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });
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
}

/// Sentinel for operations with no payload.
final class Unit {
  const Unit._();
}

const unit = Unit._();
```

Composite barrel of the failures/ domain, with the sealed base:

```dart
// core/rules/responses/failures/failures_responses_rules.dart

/// Base of the failure taxonomy. Sealed to allow exhaustive resolution.
/// The subtypes live in container/ and are composed with part (same library).
library;

part 'container/not_found_failures_response_rule.dart';
part 'container/validation_failures_response_rule.dart';
part 'container/conflict_failures_response_rule.dart';
part 'container/unauthorized_failures_response_rule.dart';
part 'container/infrastructure_failures_response_rule.dart';

sealed class FailuresResponseRule {
  final String message;
  const FailuresResponseRule(this.message);
}
```

The concrete types, in the domain's generic:

```dart
// core/rules/responses/failures/container/not_found_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class NotFoundFailuresResponseRule extends FailuresResponseRule {
  const NotFoundFailuresResponseRule(super.message);
}

// core/rules/responses/failures/container/validation_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class ValidationFailuresResponseRule extends FailuresResponseRule {
  final Map<String, String> fields;   // the failure may carry its own data
  const ValidationFailuresResponseRule(super.message, {this.fields = const {}});
}

// core/rules/responses/failures/container/conflict_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class ConflictFailuresResponseRule extends FailuresResponseRule {
  const ConflictFailuresResponseRule(super.message);
}

// core/rules/responses/failures/container/unauthorized_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class UnauthorizedFailuresResponseRule extends FailuresResponseRule {
  const UnauthorizedFailuresResponseRule(super.message);
}

// core/rules/responses/failures/container/infrastructure_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class InfrastructureFailuresResponseRule extends FailuresResponseRule {
  const InfrastructureFailuresResponseRule(super.message);
}
```

When container/ groups a sealed hierarchy, the domain barrel composes it with part/part of instead of export, because Dart requires the subtypes of a sealed class to live in the same library. It is the same mechanism as the generated files (.g.dart). container/ and exhaustive resolution are preserved.

## 5.3 Error boundary

Error handling has a single, explicit boundary, so that the universal response is truly the only result channel of the core.

- **infra/** throws its own exceptions or those of the external resource it uses. It never produces a failure from **rules/**, because it knows neither **rules/** nor **uses/.**
- **uses/** captures and translates. Since **infra/** is only consumed from **uses/**, capturing the exception and translating it into a typed failure happens in **uses/**, mainly in the service use, which is the only producer of the universal response. That is also where the failures that do not come from an exception are decided, for example an empty result that corresponds to a not-found case.
- Nothing crosses above. No exception crosses above the service use. **interface/** never receives an exception from the core: it always receives the universal response and resolves it through its two branches.

> [!NOTE]
>
> **Error boundary**
>
> infra/   → throws (its own exceptions or the external resource's).
>
> uses/    → captures and translates into a typed failure inside FailureResponseRule.
>
> core/    → never lets an exception escape toward interface/.
>
> A capture-and-translate helper avoids repeating the pattern in each method, without moving the location or the responsibility.

## 5.4 The origin as a boundary DTO and the adapter as a firewall

The origin may know the format of its source. Since each origin exists for a single source, it is natural for it to know how to read it, whether a transport format or an already-typed object delivered by a concrete engine. This does not break Kitsune's agnosticism, because the guarantee is defined from the adapter upward: the data rules and all the logic in rules/ never know the source. The adapter is the firewall that produces the agnostic data rule.

The construction of the origin respects the direction of dependencies: infra/ returns its raw data, and it is the service use that builds the origin from that raw data and then passes it to the adapter. infra/ never knows the origin.

```dart
// read, inside the service use
final row    = await _infra.byId(id); // infra returns its raw data
final origin = TasksOriginUse.fromSource(row); // the origin knows its source
final data   = TasksAdapterUse.toDataRule(origin); // firewall: agnostic data rule
return SuccessResponseRule(data: data);
```

The adapter is conditional: it only appears when the result is a business entity. If the operation returns a simple value, such as a number or a text, there is no adapter or data rule and the value travels directly inside the response.

## 5.5 Writing

In writing, the side that goes toward the source handles only write fields, never the fields the source generates on its own, such as auto-generated identifiers or timestamps. That is why the read origin never has conversion methods toward the source: it would include fields that at the moment of writing do not yet exist.

The hard invariant is that infra/ never receives a data rule or a read origin. Since the interior of a service method is free, two equivalent forms are accepted: that the service itself prepares the write representation and passes it to infra/, or that infra/ exposes a method with the simple values it needs and builds it internally. Both keep the types from rules/ and the read types out of infra/.

> [!NOTE]
>
> **Write rules**
>
> 1. The data rule never has serialization methods toward the source.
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

The persistent connection or subscription is an external resource and lives in **infra/**. The adapter transforms each emission and **logic/** consumes the stream and updates the state. Real time adds a rule of its own: the lifecycle of the subscription. Whoever subscribes, normally **logic/**, is responsible for cancelling it when appropriate, for example when the screen is discarded. Without that cancellation, resource leaks occur.

## 5.7 Output serialization

Input and output are symmetric. On input, the origin lives in **core/uses/** as a DTO from the source and the adapter takes it to the data rule. On output, a presenter lives in **interface/** as a DTO toward the client and takes the data rule to produce the transport form. The data rule is the agnostic pivot in the middle: **core/** owns the reading of sources and **interface/** owns the delivery to the client.

| Direction | Element and location |
|---|---|
| Input | origin (core/uses/origins/) converts the data from the source, and the adapter takes it to the data rule. |
| Pivot | data rule (core/rules/data/), agnostic of the source and of transport. |
| Output | presenter (interface/) converts the data rule into the form the client expects. |

In frontend, reading requires no serialization, because the view reads the fields of the data rule directly. A presentation model in interface/ is used only when formatting for display is needed.

## 5.8 Use-case coordination

Service uses are atomic: a service use never coordinates with other service uses. The coordination of several use cases lives in **logic/**, which consumes several consumers and coordinates them. In frontend, **logic/** also manages the interface state. In backend it is symmetric but without interface state, that is pure orchestration, with thin entry points.

Communication between domains is also resolved in **logic/**. If a flow needs data or effects from several domains, **logic/** consumes the corresponding consumers through the injections and coordinates them explicitly. Kitsune favors the explicit, traceable flow, and that is why it does not introduce an event bus in the base documentation. An out-of-process asynchronous messaging can be added as a deliberate and documented extension if a system truly requires it.

> [!NOTE]
>
> **Who coordinates**
>
> Service use → atomic. It orchestrates infra, origin, and adapter. It does not call other services.
>
> Consumer     → exposes the use case. It delegates to its service rule.
>
> logic/       → coordinates several consumers and, in frontend, holds the state.

## 5.9 Atomicity and transactions

When an operation must be atomic, that is when several writes are committed or rolled back together, atomicity is a method of a service use and not a coordination in logic/. logic/ never opens a transaction. The transaction is a capability of the technology, lives in infra/, and the service use controls the boundary by invoking it from its method.

This also resolves the case of an atomic operation that touches several domains: it is resolved within the method of the service that owns it, and the isolation between domains is kept at the data level through reference by identifier.

There are two distinct situations. In an operation over a single transactional resource, the transaction of that resource covers atomicity. In an operation that crosses resources, for example a transactional resource together with one that is not, there is no transaction that spans both and compensation is used. The rule of order is to execute the external effect within the transaction whenever possible, to obtain automatic rollback, and to compensate explicitly the non-transactional side when it is not possible.

| Situation | Mechanism |
|---|---|
| Several writes to the same transactional resource | Transaction of the resource, invoked from the service use method. |
| Operation that crosses resources | Compensation: the effect of the non-transactional side is explicitly undone on a failure. |

## 5.10 Types shared between domains

The isolation between domains is upheld by two rules. The first is reference by identifier: a data rule references an entity of another domain by its identifier and never embeds its data rule. If a view needs data from several domains, it is logic/ that combines them. The second is a bounded shared kernel: only the value objects that are truly cross-cutting, stable, and identical everywhere are shared in a common location within rules/data/, so that both domains depend on that common location and not one on the other. The admission criteria must be strict so that location does not become a catch-all.

| ✓ Correct | ✗  Incorrect |
|---|---|
| `TasksDataRule with ownerId of type text` | `TasksDataRule with an embedded UsersDataRule` |
| `Money or Email in the shared kernel` | `A complete entity of another domain in the shared kernel` |
| `logic/ combines task and user for the view` | `The tasks data rule imports the users one` |

## 5.11 Entry point: frontend vs backend

The internal flow of **core/** is identical in both contexts. The only difference is which element of **interface/** starts the flow and how it processes the final response.

|  | Frontend | Backend |
|---|---|---|
| Entry point | State manager of a page or layout | Handler, command, or listener |
| Receives | User action | Request, argument, or event |
| Invokes consumer via | Injection from shared/injections/ | Injection from shared/injections/ |
| Processes SuccessResponseRule | Updates visual state, navigates, or refreshes data | Returns a response with the data |
| Processes FailureResponseRule | Shows the error to the user | Returns a response with an error code |
