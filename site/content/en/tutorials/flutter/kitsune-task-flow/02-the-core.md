---
source_hash: 4b9611e60b8f77b5c7ad6e7caf2b2378c2ccd73dcea21163f7e69128cbcfbbea
title: "Stage 1 · The brain: core/"
version: "1.0"
spec: "3.0"
---
# Stage 1 · The brain: `core/`

> **Base**: [`core/`](../../../spec/04-structure.md#43-core), [the data flow](../../../spec/05-data-flow.md#52-flow-elements) and [the error boundary](../../../spec/05-data-flow.md#53-error-boundary).

**Goal**: the brain of the app for projects, without touching any screen. At the end, the app knows how to create, list and delete projects, apply their rules and say why something went wrong, all without depending on Flutter.

`core/` has three fixed containers: `rules/` (the contracts, the models and the rules), `uses/` (what does the work) and `infra/` (the actual storage). Inside each one, those that group elements of one type (`services/`, `data/`, `adapters/`) are **structures**, and from each one hang its **domains**: here, `projects`.

```text
core/
├── rules/
│   ├── data/          The models (data rules) and the codes of their failures
│   ├── policies/      The pure business rules
│   ├── responses/     The universal response and the failures
│   ├── services/      The contract of each service
│   └── consumers/     What the interface calls
├── uses/
│   ├── services/      Who does the work
│   ├── origins/       The shape of the data as it arrives
│   └── adapters/      From the origin to the data rule
└── infra/
    ├── database/      Drift
    ├── files/         The files of the backups (stage 5)
    └── console/       The log of failures
```

## 1.1 The model: a data rule

The first thing is to decide **what a project is**. In Kitsune, the clean model is called a **Data Rule**: it only holds the data (an id, a name, a date) and does nothing else. It does not know how to store itself, it does not validate and it does not know Flutter.

<!-- include kitsune_task_flow:lib/core/rules/data/projects/container/projects_data_rule.dart -->
```dart
/// Clean domain model of a project (Data Rule).
///
/// Domain `projects` of the structure `data/`. It lives in `container/` next to
/// the codes of its failures. Private constructor, semantic factory and
/// `copyWith`. No business logic, no access to `infra/`, no frameworks.
class ProjectsDataRule {
  /// Identifier.
  final int id;

  /// Name of the project.
  final String name;

  /// Creation date.
  final DateTime createdAt;

  const ProjectsDataRule._({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  /// Builds a `ProjectsDataRule` from its parts, already transformed.
  factory ProjectsDataRule.fromParts({
    required int id,
    required String name,
    required DateTime createdAt,
  }) => ProjectsDataRule._(id: id, name: name, createdAt: createdAt);

  /// Copy with changes.
  ProjectsDataRule copyWith({int? id, String? name, DateTime? createdAt}) =>
      ProjectsDataRule._(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
}
```

It lives in `container/`, next to another file of its domain: the codes of its failures, which we see right away.

## 1.2 The response: success or failure

Each operation (creating, deleting) has to be able to say two things: **it went well and here is the result**, or **it went wrong and this is the reason**. Kitsune solves it with a single type, **`ResponseRule<T>`**, and a single way to read it, **`.resolve()`**, which forces you to say what to do in each case: so the failure is never forgotten.

<!-- include kitsune_task_flow:lib/core/rules/responses/responses_rules.dart#response -->
```dart
/// Algebraic type of the system's response. It is the only return type of every
/// `Service Use`: it is always resolved with `.resolve()`.
sealed class ResponseRule<T> {
  /// Base constructor.
  const ResponseRule();

  /// `true` if the operation succeeded.
  bool get isSuccess;

  /// `true` if the operation failed.
  bool get isFailure => !isSuccess;

  /// Resolves the response through its two branches. The only authorized way to
  /// consume a `ResponseRule<T>` (native pattern matching is not used).
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });

  /// Asks for the next operation **only if this one went well**; otherwise its
  /// failure passes through as it is and the next one is not called.
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  );

  /// The same response with other data; a failure stays the same.
  ResponseRule<R> map<R>(R Function(T data) convert);
}
```

**`andThen` and `map` are for the core, not for the screens**: with them, whoever joins several services carries a response from one to another without building it. They are used in [stage 5](06-real-time-and-atomic.md#54-several-services-what-happens-when-a-step-fails).

When an operation returns nothing, like deleting, the response carries **`Unit`**: *it went well and there is nothing to return*, safer than leaving it empty.

<!-- include kitsune_task_flow:lib/core/rules/responses/responses_rules.dart#unit -->
```dart
/// Sentinel type with no payload. It is used as `ResponseRule<Unit>` in
/// operations that return no data (deleting, updating with no return). It
/// replaces `void`.
final class Unit {
  const Unit._();
}

/// Single instance of [Unit].
const unit = Unit._();
```

## 1.3 Failures: the type and the key

A failure is not a text: **it has a type** that says what kind of problem it is. Kitsune gathers them in a closed list of five, **the taxonomy**: not found, invalid data, conflict, unauthorized and infrastructure failure. With the type, the screen can react differently to each case.

> **Base**: [a failure carries no sentences for people](../../../spec/05-data-flow.md#531-the-failure-carries-no-sentences-for-people).

**A failure does not carry a sentence for the person either.** `core/` says **why** it failed; **how to tell the person is decided by the interface** (stage 2). That is why the failure carries, if needed, **a key**: the code of its domain that says what happened. Its `message` is technical, for the log, and it is never shown.

<!-- include kitsune_task_flow:lib/core/rules/responses/failures/failures_responses_rules.dart#taxonomy -->
```dart
/// Base of the taxonomy of failures. Sealed to allow exhaustive resolution.
///
/// **A failure carries no sentences for people** (§5.3): `core/` decides
/// **why** it failed, and the interface decides **how to say it**. The key
/// comes in through a named constructor (`.keyed`) because Dart does not allow
/// mixing optional positional parameters with named ones, and the message of
/// 2.0 was positional.
sealed class FailuresResponseRule {
  /// A failure that only says its type, or the 2.0 form with its [message].
  const FailuresResponseRule([this.message = '']) : key = null;

  /// A failure with **the code of its domain**, which says why it happened.
  const FailuresResponseRule.keyed(
    KeyFailuresResponseRule this.key, [
    this.message = '',
  ]);

  /// For a refined type (§4.3), whose fields already say why: the [key] says in
  /// which operation of its domain it happened.
  const FailuresResponseRule._refined(this.key) : message = '';

  /// **Technical, for the log; never shown.** Empty, unless it adds something
  /// to the log, which already keeps the exception.
  final String message;

  /// The code of the domain that says why it failed, or `null` if the type is
  /// enough.
  final KeyFailuresResponseRule? key;

  /// Technical, for the log: the type, the key and the message. Never a
  /// sentence for a person.
  @override
  String toString() => [
    '$runtimeType',
    if (key != null) '$key',
    if (message.isNotEmpty) message,
  ].join(' · ');
}
```

The five types live in `container/`, bound with `part` and `part of`: Dart requires the subtypes of a `sealed` class to be in the same library, and so a `switch` over them knows none is missing. Take it as a recipe.

**The codes of a domain are an `enum`** of that domain, because *why* something failed in `projects` is known by `projects`:

<!-- include kitsune_task_flow:lib/core/rules/data/projects/container/key_projects_data_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// **Why an operation of the domain of projects failed** (§5.3).
///
/// It is the key of a failure when the only thing that changes is the sentence:
/// the interface resolves it with an exhaustive `switch`, so a new code without
/// its sentence does not compile. **It is not a sentence**: what the person is
/// told is decided by the interface.
enum KeyProjectsDataRule implements KeyFailuresResponseRule {
  /// There is no project with that id.
  notFound,

  /// The name is empty once its spaces are removed.
  nameEmpty,

  /// The name exceeds the maximum length.
  nameTooLong,

  /// There is already a project with that name.
  nameTaken,

  /// The backup belongs to another project.
  wrongBackup,
}
```

**When a failure needs to carry data**, no sentence is written with it: one of the five types is **refined**. A name that is too long is a validation that carries its limit, and whoever resolves by the five types still sees it as a validation:

<!-- include kitsune_task_flow:lib/core/rules/responses/failures/container/too_long_validation_failures_response_rule.dart -->
```dart
part of '../failures_responses_rules.dart';

/// Failure: a text exceeds its maximum length.
///
/// **It is a validation, not a sixth type** (§4.3): it refines
/// [ValidationFailuresResponseRule], so whoever resolves by the five types
/// still sees it as a validation, and whoever needs more tells it apart by its
/// type. **It carries the data, not the sentence**: the [limit] the interface
/// writes its own with, and a [key] that says which text it was.
final class TooLongValidationFailuresResponseRule
    extends ValidationFailuresResponseRule {
  /// Constructor.
  const TooLongValidationFailuresResponseRule(
    KeyFailuresResponseRule super.key, {
    required this.limit,
  }) : super._refined();

  /// The maximum length, in characters.
  final int limit;
}
```

## 1.4 The business rules: a policy

> **Base**: [Policy Rule](../../../spec/05-data-flow.md#523-policy-rule-corerulespolicies), and the rules [R41](../../../spec/07-rules.md#r41) to [R43](../../../spec/07-rules.md#r43).

**What name can a project have?** It is a business rule, and in Kitsune it has its place: **a Policy Rule**, in `core/rules/policies/`. It is pure (it receives values and returns values, without storing anything or reading the database) and **only the service use calls it**.

<!-- include kitsune_task_flow:lib/core/rules/policies/projects/projects_policy_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';

/// The pure business rules of the domain of projects (R41).
///
/// No state, no `infra/` and no universal response: it receives simple values
/// and returns simple values and data rules of its domain. Only the service use
/// consults it (R42), and decides which response comes out of what the policy
/// worked out.
abstract final class ProjectsPolicyRule {
  /// Maximum length of the name of a project.
  ///
  /// The table limits it too, but there a long name would be an infrastructure
  /// failure. Deciding it here makes it a validation with its own key.
  static const int nameMaxLength = 120;

  /// The name as it is kept: no spaces around it.
  static String normalizedName(String name) => name.trim();

  /// Why an already normalized name cannot be used, or `null` if it can.
  ///
  /// It returns **the key**, never a sentence: what the person is told is
  /// decided by the interface (§5.3).
  static KeyProjectsDataRule? nameProblem(String name) {
    if (name.isEmpty) {
      return KeyProjectsDataRule.nameEmpty;
    }
    if (name.length > nameMaxLength) {
      return KeyProjectsDataRule.nameTooLong;
    }
    return null;
  }

  /// Whether the backup is the one of this project.
  static bool isBackupOf(int id, {required int copied}) => copied == id;
}
```

Notice that **it returns the key, not a sentence**, and that **it does not return a response**: deciding which failure comes out is the service's job. `isBackupOf`, and the `wrongBackup` key, belong to the delete with a backup of [stage 5](06-real-time-and-atomic.md#54-several-services-what-happens-when-a-step-fails).

## 1.5 The service use and the error boundary

What does the work lives in `uses/`, and the main piece is the **Service Use**: the one that creates, finds and deletes. **It is the only one that talks to `infra/`**, the only one that asks the policy and **the error boundary**: nothing broken crosses from here towards the screens.

Creating a project is **asking the policy for its verdict and deciding which response comes out of it**:

<!-- include kitsune_task_flow:lib/core/uses/services/projects/projects_service_use.dart#create -->
```dart
@override
Future<ResponseRule<ProjectsDataRule>> create(String name) =>
    _boundary(() async {
      // The policy decides the rule; the service decides which response comes
      // out.
      final normalized = ProjectsPolicyRule.normalizedName(name);
      final invalid = switch (ProjectsPolicyRule.nameProblem(normalized)) {
        null => null,
        KeyProjectsDataRule.nameTooLong =>
          const TooLongValidationFailuresResponseRule(
            KeyProjectsDataRule.nameTooLong,
            limit: ProjectsPolicyRule.nameMaxLength,
          ),
        final problem => ValidationFailuresResponseRule.keyed(problem),
      };
      if (invalid != null) {
        return FailureResponseRule(failure: invalid);
      }
      if (await _database.existsByName(normalized)) {
        return const FailureResponseRule(
          failure: ConflictFailuresResponseRule.keyed(
            KeyProjectsDataRule.nameTaken,
          ),
        );
      }
      final row = await _database.insertProject(name: normalized);
      return SuccessResponseRule(data: _toDataRule(row));
    });
```

**The error boundary is in one place** and wraps each operation. If the database fails, the exception **is logged** (with its trace, in `infra/console/`) and **does not travel in the failure**: what goes out to the interface is an infrastructure failure, without text.

<!-- include kitsune_task_flow:lib/core/uses/services/projects/projects_service_use.dart#boundary -->
```dart
/// The error boundary, in a single place (§5.3): what is caught is logged and
/// **does not travel** in the failure.
Future<ResponseRule<T>> _boundary<T>(
  Future<ResponseRule<T>> Function() operation,
) async {
  try {
    return await operation();
  } on Object catch (error, stack) {
    _log.error('projects', error, stack);
    return FailureResponseRule(
      failure: const InfrastructureFailuresResponseRule(),
    );
  }
}
```

## 1.6 Where the data is stored: `infra/`

`infra/` is the actual storage. Here it is a local database with Drift, but it is a detail that can be changed: **only the service use uses it**, and the rest of the app does not notice it exists. What comes from it goes through an **origin** (its shape as it arrives) and an **adapter** (which turns it into a data rule), so that a change in the table never reaches the screens.

At the end of the stage, the data is stored and read, even though there is still no screen to show it.
