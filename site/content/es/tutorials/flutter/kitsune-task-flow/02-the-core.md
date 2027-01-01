---
title: "Etapa 1 · El cerebro: core/"
version: "1.0"
spec: "3.0"
---
# Etapa 1 · El cerebro: `core/`

> **Base**: [`core/`](../../../spec/04-structure.md#43-core), [el flujo de datos](../../../spec/05-data-flow.md#52-elementos-del-flujo) y [la frontera de error](../../../spec/05-data-flow.md#53-frontera-de-error).

**Objetivo**: el cerebro de la app para los proyectos, sin tocar ninguna pantalla. Al terminar, la app sabe crear, listar y borrar proyectos, aplicar sus reglas y decir por qué algo salió mal, todo sin depender de Flutter.

`core/` tiene tres contenedores fijos: `rules/` (los contratos, los modelos y las reglas), `uses/` (lo que hace el trabajo) e `infra/` (el guardado de verdad). Dentro de cada una, los que agrupan elementos de un tipo (`services/`, `data/`, `adapters/`) son **estructuras**, y de cada una cuelgan sus **dominios**: aquí, `projects`.

```text
core/
├── rules/
│   ├── data/          Los modelos (data rules) y los códigos de sus fallos
│   ├── policies/      Las reglas de negocio puras
│   ├── responses/     La respuesta universal y los fallos
│   ├── services/      El contrato de cada service
│   └── consumers/     Lo que la interfaz llama
├── uses/
│   ├── services/      Quien hace el trabajo
│   ├── origins/       La forma de los datos tal como llegan
│   └── adapters/      Del origin al data rule
└── infra/
    ├── database/      Drift
    ├── files/         Los archivos de las copias (etapa 5)
    └── console/       El registro de los fallos
```

## 1.1 El modelo: un data rule

Lo primero es decidir **qué es un proyecto**. En Kitsune, el modelo limpio se llama **Data Rule**: solo guarda los datos (un id, un nombre, una fecha) y no hace nada más. No sabe guardarse, no valida y no conoce Flutter.

<!-- include kitsune_task_flow:lib/core/rules/data/projects/container/projects_data_rule.dart -->
```dart
/// Modelo de dominio limpio de un proyecto (Data Rule).
///
/// Dominio `projects` de la estructura `data/`. Vive en `container/` junto a los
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

Vive en `container/`, junto a otro archivo de su dominio: los códigos de sus fallos, que vemos enseguida.

## 1.2 La respuesta: éxito o fallo

Cada operación (crear, borrar) tiene que poder decir dos cosas: **salió bien y aquí está el resultado**, o **salió mal y esta es la razón**. Kitsune lo resuelve con un solo tipo, **`ResponseRule<T>`**, y una sola forma de leerlo, **`.resolve()`**, que obliga a decir qué hacer en cada caso: así nunca se olvida el fallo.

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

**`andThen` y `map` son para el núcleo, no para las pantallas**: con ellas, quien junta varios services lleva una respuesta de uno a otro sin construirla. Se usan en la [etapa 5](06-real-time-and-atomic.md#54-varios-services-qué-pasa-cuando-falla-un-paso).

Cuando una operación no devuelve nada, como borrar, la respuesta lleva **`Unit`**: *salió bien y no hay nada que devolver*, más seguro que dejarla vacía.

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

## 1.3 Los fallos: el tipo y la clave

Un fallo no es un texto: **tiene un tipo** que dice qué clase de problema es. Kitsune los reúne en una lista cerrada de cinco, **la taxonomía**: no encontrado, dato no válido, conflicto, sin permiso y fallo de infraestructura. Con el tipo, la pantalla puede reaccionar distinto a cada caso.

> **Base**: [el fallo no lleva frases para personas](../../../spec/05-data-flow.md#531-el-fallo-no-lleva-frases-para-personas).

**Un fallo tampoco lleva una frase para la persona.** `core/` dice **por qué** falló; **cómo se le dice a la persona lo decide la interfaz** (etapa 2). Por eso el fallo lleva, si hace falta, **una clave**: el código de su dominio que dice qué pasó. Su `message` es técnico, para el registro, y no se enseña nunca.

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

Los cinco tipos viven en `container/`, ligados con `part` y `part of`: Dart exige que los subtipos de una clase `sealed` estén en la misma biblioteca, y así un `switch` sobre ellos sabe que no falta ninguno. Tómalo como una receta.

**Los códigos de un dominio son un `enum`** de ese dominio, porque *por qué* falló algo en `projects` lo sabe `projects`:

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

**Cuando un fallo necesita llevar datos**, no se escribe una frase con ellos: se **refina** uno de los cinco tipos. Un nombre demasiado largo es una validación que lleva su límite, y quien resuelve por los cinco tipos lo sigue viendo como una validación:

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

## 1.4 Las reglas de negocio: una policy

> **Base**: [Policy Rule](../../../spec/05-data-flow.md#523-policy-rule-corerulespolicies), y las reglas [R41](../../../spec/07-rules.md#r41) a [R43](../../../spec/07-rules.md#r43).

**¿Qué nombre puede tener un proyecto?** Es una regla de negocio, y en Kitsune tiene su sitio: **una Policy Rule**, en `core/rules/policies/`. Es pura (recibe valores y devuelve valores, sin guardar nada ni leer la base de datos) y **solo la llama el service use**.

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

Fíjate en que **devuelve la clave, no una frase**, y en que **no devuelve una respuesta**: decidir qué fallo sale es del service. `isBackupOf`, y la clave `wrongBackup`, son del borrado con copia de la [etapa 5](06-real-time-and-atomic.md#54-varios-services-qué-pasa-cuando-falla-un-paso).

## 1.5 El service use y la frontera de error

Lo que hace el trabajo vive en `uses/`, y la pieza principal es el **Service Use**: el que crea, busca y borra. **Es el único que habla con `infra/`**, el único que consulta la policy y **la frontera de error**: nada roto cruza de aquí hacia las pantallas.

Crear un proyecto es **pedirle a la policy su veredicto y decidir qué respuesta sale de él**:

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

**La frontera de error está en un solo sitio** y envuelve cada operación. Si la base de datos falla, la excepción **se registra** (con su traza, en `infra/console/`) y **no viaja en el fallo**: hacia la interfaz sale un fallo de infraestructura, sin texto.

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

## 1.6 Dónde se guardan los datos: `infra/`

`infra/` es el guardado de verdad. Aquí es una base de datos local con Drift, pero es un detalle que se puede cambiar: **solo el service use la usa**, y el resto de la app no se entera de que existe. Lo que llega de ella pasa por un **origin** (su forma tal como llega) y un **adapter** (que la convierte en data rule), para que un cambio en la tabla no llegue nunca a las pantallas.

Al terminar la etapa, los datos se guardan y se leen, aunque todavía no haya ninguna pantalla que los enseñe.
