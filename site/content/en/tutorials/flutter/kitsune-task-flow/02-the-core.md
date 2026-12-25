---
source_hash: 5157973569b16ac7c86259ac266e6e2ba45572873627df97d1d60458f89f9a16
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
    ├── files/         Los archivos de las copias (etapa 5)
    └── console/       The log of failures
```

## 1.1 The model: a data rule

The first thing is to decide **what a project is**. In Kitsune, the clean model is called a **Data Rule**: it only holds the data (an id, a name, a date) and does nothing else. It does not know how to store itself, it does not validate and it does not know Flutter.

<!-- include kitsune_task_flow:lib/core/rules/data/projects/container/projects_data_rule.dart -->
```dart
/// Modelo de dominio limpio de un proyecto (Data Rule).
///
/// Dominio `projects` de la Estructura `data/`. Vive en `container/` junto a los
/// códigos de sus fallos. Constructor privado, factory semántica y
/// `copyWith`. Sin lógica de negocio, sin acceso a `infra/`, sin frameworks.
class ProjectsDataRule {
  /// Identificador.
  final int id;

  /// Nombre del proyecto.
  final String name;

  /// Fecha de creación.
  final DateTime createdAt;

  const ProjectsDataRule._({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  /// Construye un `ProjectsDataRule` a partir de sus partes ya transformadas.
  factory ProjectsDataRule.fromParts({
    required int id,
    required String name,
    required DateTime createdAt,
  }) => ProjectsDataRule._(id: id, name: name, createdAt: createdAt);

  /// Copia con cambios.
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
/// Tipo algebraico de respuesta del sistema. Es el único tipo de retorno de
/// todo `Service Use`: se resuelve siempre con `.resolve()`.
sealed class ResponseRule<T> {
  /// Constructor base.
  const ResponseRule();

  /// `true` si la operación fue exitosa.
  bool get isSuccess;

  /// `true` si la operación falló.
  bool get isFailure => !isSuccess;

  /// Resuelve la respuesta por sus dos ramas. Única forma autorizada de
  /// consumir un `ResponseRule<T>` (no se usa pattern matching nativo).
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });

  /// Pide la operación siguiente **solo si esta salió bien**; si no, su fallo
  /// pasa tal cual y la siguiente no se llama.
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  );

  /// La misma respuesta con otro dato; un fallo queda igual.
  ResponseRule<R> map<R>(R Function(T data) convert);
}
```

**`andThen` and `map` are for the core, not for the screens**: with them, whoever joins several services carries a response from one to another without building it. They are used in [stage 5](06-real-time-and-atomic.md#54-several-services-what-happens-when-a-step-fails).

When an operation returns nothing, like deleting, the response carries **`Unit`**: *it went well and there is nothing to return*, safer than leaving it empty.

<!-- include kitsune_task_flow:lib/core/rules/responses/responses_rules.dart#unit -->
```dart
/// Tipo centinela sin payload. Se usa como `ResponseRule<Unit>` en operaciones
/// que no retornan datos (eliminar, actualizar sin retorno). Reemplaza a `void`.
final class Unit {
  const Unit._();
}

/// Instancia única de [Unit].
const unit = Unit._();
```

## 1.3 Failures: the type and the key

A failure is not a text: **it has a type** that says what kind of problem it is. Kitsune gathers them in a closed list of five, **the taxonomy**: not found, invalid data, conflict, unauthorized and infrastructure failure. With the type, the screen can react differently to each case.

> **Base**: [a failure carries no sentences for people](../../../spec/05-data-flow.md#531-the-failure-carries-no-sentences-for-people).

**A failure does not carry a sentence for the person either.** `core/` says **why** it failed; **how to tell the person is decided by the interface** (stage 2). That is why the failure carries, if needed, **a key**: the code of its domain that says what happened. Its `message` is technical, for the log, and it is never shown.

<!-- include kitsune_task_flow:lib/core/rules/responses/failures/failures_responses_rules.dart#taxonomy -->
```dart
/// Base de la taxonomía de fallos. Sellada para permitir resolución exhaustiva.
///
/// **Un fallo no lleva frases para personas** (§5.3): `core/` decide **por qué**
/// falló, y la interfaz decide **cómo decirlo**. La clave entra por un
/// constructor con nombre (`.keyed`) porque Dart no deja mezclar parámetros
/// opcionales posicionales con nombrados, y el mensaje de la 2.0 era posicional.
sealed class FailuresResponseRule {
  /// Un fallo que solo dice su tipo, o la forma de la 2.0 con su [message].
  const FailuresResponseRule([this.message = '']) : key = null;

  /// Un fallo con **el código de su dominio**, que dice por qué ocurrió.
  const FailuresResponseRule.keyed(
    KeyFailuresResponseRule this.key, [
    this.message = '',
  ]);

  /// Para un tipo refinado (§4.3), cuyos campos ya dicen por qué: la [key]
  /// dice en qué operación de su dominio ocurrió.
  const FailuresResponseRule._refined(this.key) : message = '';

  /// **Técnico, para el registro; nunca se muestra.** Vacío, salvo que le añada
  /// algo al registro, que ya guarda la excepción.
  final String message;

  /// El código del dominio que dice por qué falló, o `null` si basta el tipo.
  final KeyFailuresResponseRule? key;

  /// Técnico, para el registro: el tipo, la clave y el mensaje. Nunca una frase
  /// para una persona.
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

/// **Por qué falló una operación del dominio de proyectos** (§5.3).
///
/// Es la clave de un fallo cuando lo único que cambia es la frase: la interfaz
/// la resuelve con un `switch` exhaustivo, así que un código nuevo sin su frase
/// no compila. **No es una frase**: lo que se le dice a la persona lo decide la
/// interfaz.
enum KeyProjectsDataRule implements KeyFailuresResponseRule {
  /// No existe un proyecto con ese id.
  notFound,

  /// El nombre está vacío después de quitarle los espacios.
  nameEmpty,

  /// El nombre supera el largo máximo.
  nameTooLong,

  /// Ya existe un proyecto con ese nombre.
  nameTaken,

  /// La copia de seguridad es de otro proyecto.
  wrongBackup,
}
```

**When a failure needs to carry data**, no sentence is written with it: one of the five types is **refined**. A name that is too long is a validation that carries its limit, and whoever resolves by the five types still sees it as a validation:

<!-- include kitsune_task_flow:lib/core/rules/responses/failures/container/too_long_validation_failures_response_rule.dart -->
```dart
part of '../failures_responses_rules.dart';

/// Fallo: un texto supera su largo máximo.
///
/// **Es una validación, no un sexto tipo** (§4.3): refina
/// [ValidationFailuresResponseRule], así que quien resuelve por los cinco tipos
/// lo sigue viendo como una validación, y quien necesita más lo distingue por
/// su tipo. **Lleva el dato, no la frase**: el [limit] con que la interfaz
/// escribe la suya, y una [key] que dice qué texto era.
final class TooLongValidationFailuresResponseRule
    extends ValidationFailuresResponseRule {
  /// Constructor.
  const TooLongValidationFailuresResponseRule(
    KeyFailuresResponseRule super.key, {
    required this.limit,
  }) : super._refined();

  /// El largo máximo, en caracteres.
  final int limit;
}
```

## 1.4 The business rules: a policy

> **Base**: [Policy Rule](../../../spec/05-data-flow.md#523-policy-rule-corerulespolicies), and the rules [R41](../../../spec/07-rules.md#r41) to [R43](../../../spec/07-rules.md#r43).

**What name can a project have?** It is a business rule, and in Kitsune it has its place: **a Policy Rule**, in `core/rules/policies/`. It is pure (it receives values and returns values, without storing anything or reading the database) and **only the service use calls it**.

<!-- include kitsune_task_flow:lib/core/rules/policies/projects/projects_policy_rule.dart -->
```dart
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';

/// Las reglas de negocio puras del dominio de proyectos (R41).
///
/// Sin estado, sin `infra/` y sin la respuesta universal: recibe valores
/// simples y devuelve valores simples y data rules de su dominio. Solo la
/// consulta el service use (R42), que decide qué respuesta sale de lo que la
/// policy calculó.
abstract final class ProjectsPolicyRule {
  /// Largo máximo del nombre de un proyecto.
  ///
  /// La tabla también lo limita, pero allí un nombre largo sería un fallo de
  /// infraestructura. Decidirlo aquí lo convierte en una validación con su
  /// propia clave.
  static const int nameMaxLength = 120;

  /// El nombre tal como se guarda: sin espacios alrededor.
  static String normalizedName(String name) => name.trim();

  /// Por qué un nombre ya normalizado no se puede usar, o `null` si se puede.
  ///
  /// Devuelve **la clave**, nunca una frase: lo que se le dice a la persona lo
  /// decide la interfaz (§5.3).
  static KeyProjectsDataRule? nameProblem(String name) {
    if (name.isEmpty) {
      return KeyProjectsDataRule.nameEmpty;
    }
    if (name.length > nameMaxLength) {
      return KeyProjectsDataRule.nameTooLong;
    }
    return null;
  }

  /// Si la copia es la de este proyecto.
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
      // La regla la decide la policy; el service decide qué respuesta sale.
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
/// La frontera de error, en un solo sitio (§5.3): lo capturado se registra y
/// **no viaja** en el fallo.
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
