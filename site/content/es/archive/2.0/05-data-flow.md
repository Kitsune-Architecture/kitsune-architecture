---
title: "5. Flujo de Datos"
---
# 5. Flujo de Datos

El flujo de datos en Kitsune es unidireccional y predecible. Desde el momento en que **interface/** recibe una acción del usuario o una request externa, hasta el momento en que entrega una respuesta, cada elemento del sistema cumple exactamente una responsabilidad y pasa el control al siguiente en la cadena.

Este capítulo describe ese recorrido paso a paso: qué hace cada elemento, qué recibe, qué retorna y cómo se conecta con el siguiente. El flujo de **core/** es idéntico en frontend y backend.  Lo único que cambia es el punto de entrada en interface/.

## 5.1 Diagrama del flujo

El siguiente diagrama muestra el recorrido completo de una operación en Kitsune, desde que interface/ la inicia hasta que recibe la respuesta final:

![](images/data-flow.png)

## 5.2 Elementos del flujo

### Consumer Rule: core/rules/consumers/

Encapsula el caso de uso. Define la interfaz pública que el punto de entrada puede invocar sin saber nada de la implementación concreta. Recibe el service rule como dependencia al instanciarse, nunca lo instancia por su cuenta.

El consumer es la frontera entre **interface/** y el núcleo del sistema. Todo lo que **interface/** necesita hacer con **core/** pasa por un consumer.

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

La implementación concreta del service rule. Orquesta el flujo interno: consulta **infra/** para obtener el dato crudo, lo guarda en el origin use, lo transforma con el adapter use y retorna un ResponseRule\<T>. Es el elemento más complejo del flujo y el único que coordina los demás elementos internos de **core/**.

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

Implementa el acceso directo a recursos externos: bases de datos, APIs externas, almacenamiento local, etc. El **use/** consulta **infra/** directamente, **infra/** no sabe nada del resto del flujo y devuelve el dato crudo tal como viene de la fuente externa.

Sus implementaciones no son fijas se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice. Cada implementación encapsula completamente su tecnología: el resto del sistema no sabe qué motor de base de datos se usa ni qué cliente HTTP.

```dart
// core/infra/database/tasks/tasks_database_infra.dart
class TasksDatabaseInfra {
  static final TasksDatabaseInfra instance = TasksDatabaseInfra._();
  TasksDatabaseInfra._();

  Future<TasksRow?>      byId(int id)              { /* consulta concreta */ }
  Future<List<TasksRow>> all()                     { /* consulta concreta */ }
  Future<TasksRow>       insert({required String title}) { /* inserción concreta */ }
}
```

### Origin Use: core/uses/origins/

Almacena el dato crudo exactamente como regresa de **infra/**, sin ninguna transformación. Es la fuente de verdad del dato externo dentro del sistema. Su única responsabilidad es preservar fielmente la estructura del dato original para que el adapter use pueda transformarla.

```dart
// core/uses/origins/tasks/tasks_origin_use.dart
class TasksOriginUse {
  final int id;
  final String title;
  final String createdAt;   // se conserva tal como llega de la fuente

  TasksOriginUse({required this.id, required this.title, required this.createdAt});

  factory TasksOriginUse.fromSource(TasksRow row) => TasksOriginUse(
    id: row.id,
    title: row.title,
    createdAt: row.createdAt,
  );
}
```

### Adapter Use: core/uses/adapters/

Convierte un origin use en un data rule. Es el único punto de transformación entre el dato crudo y el modelo de dominio limpio. Un adapter use puede también realizar la conversión inversa de data rule a origin use cuando el flujo lo requiere, como en operaciones de escritura.

```dart
// core/uses/adapters/tasks/tasks_adapter_use.dart
class TasksAdapterUse {
  // Lectura: aquí sí ocurre la transformación.
  static TasksDataRule toDataRule(TasksOriginUse origin) => TasksDataRule(
    id: origin.id,
    title: origin.title,
    createdAt: DateTime.parse(origin.createdAt),   // el origin guardaba texto
  );

  // Escritura: solo campos de escritura, nunca id ni createdAt.
  static TasksWriteOriginUse toWriteOrigin(TasksDataRule data) => TasksWriteOriginUse(
    title: data.title,
  );
}
```

### ResponseRule<T>: core/rules/responses/

El tipo de retorno universal del sistema. Toda operación del core responde a través de él: una operación puntual entrega un único **ResponseRule\<T>**, y una operación continua entrega un flujo de **ResponseRule\<T>** a lo largo del tiempo. Puede ser un **SuccessResponseRule\<T>**, con el dato y un mensaje opcional, o un **FailureResponseRule\<T>**, que envuelve un fallo tipado de la taxonomía. Unit es el tipo del dato cuando la operación no retorna payload.

**ResponseRule\<T>** es un tipo algebraico: es único en todo el proyecto, no se divide por dominio y nunca se extiende fuera de **core/rules/responses/**. El tipo base y sus variantes viven juntos en el barrel compuesto de **responses/**, y la taxonomía de fallos se organiza en su propio Dominio dentro de esa misma estructura.

```dart
// core/rules/responses/responses_rules.dart

/// Tipo algebraico de respuesta del sistema.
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

/// Centinela para operaciones sin payload.
final class Unit {
  const Unit._();
}

const unit = Unit._();
```

Barrel compuesto del dominio **failures/**, con la base sellada:

```dart
// core/rules/responses/failures/failures_responses_rules.dart

/// Base de la taxonomía de fallos. Sellada para permitir resolución exhaustiva.
/// Los subtipos viven en container/ y se componen con part (misma librería).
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

Los tipos concretos, en el genérico del dominio:

```dart
// core/rules/responses/failures/container/not_found_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class NotFoundFailuresResponseRule extends FailuresResponseRule {
  const NotFoundFailuresResponseRule(super.message);
}

// core/rules/responses/failures/container/validation_failures_response_rule.dart
part of '../failures_responses_rules.dart';
final class ValidationFailuresResponseRule extends FailuresResponseRule {
  final Map<String, String> fields;   // el fallo puede llevar datos propios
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

Cuando container/ agrupa una jerarquía sealed, el barril del Dominio la compone con part/part of en lugar de export, porque Dart exige que los subtipos de una clase sellada vivan en la misma librería. Es el mismo mecanismo de los archivos generados (.g.dart). Se conservan container/ y la resolución exhaustiva.

## 5.3 Frontera de error

El manejo de errores tiene una frontera única y explícita, para que la respuesta universal sea de verdad el único canal de resultado del core.

- **infra/** Lanza sus propias excepciones o las del recurso externo que utiliza. Nunca produce un fallo de **rules/**, porque no conoce **rules/** ni **uses/**.
- **uses/** captura y traduce. Como **infra/** solo se consume desde **uses/**, la captura de la excepción y su traducción a un fallo tipado ocurre en **uses/**, principalmente en el **service use**, que es el único productor de la respuesta universal. Ahí también se deciden los fallos que no vienen de una excepción, por ejemplo un resultado vacío que corresponde a un caso de no encontrado.
- Nada cruza por encima. Ninguna excepción cruza por encima del **service use**. **interface/** nunca recibe una excepción del **core:** recibe siempre la respuesta universal y la resuelve por sus dos ramas.

> [!NOTE]
>
> **Frontera de error**
>
> infra/   → lanza (excepciones propias o del recurso externo).
>
> uses/    → captura y traduce a un fallo tipado dentro de FailureResponseRule.
>
> core/    → nunca deja escapar una excepción hacia interface/.
>
> Un helper de captura y traducción evita repetir el patrón en cada método, sin cambiar de lugar ni la responsabilidad.

## 5.4 El origin como DTO de frontera y el adapter como firewall

El origin puede conocer el formato de su fuente. Como cada origin existe para una única fuente, es natural que sepa leerla, ya sea un formato de transporte o un objeto ya tipado que entrega un motor concreto. Esto no rompe el agnosticismo de Kitsune, porque la garantía se define desde el adapter hacia arriba: los data rules y toda la lógica de **rules/** nunca conocen la fuente. El adapter es el firewall que produce el data rule agnóstico.

La construcción del origin respeta la dirección de dependencias: **infra/** devuelve su dato crudo, y es el service use quien arma el origin a partir de ese crudo y luego lo pasa al adapter. **infra/** nunca conoce el origin.

```dart
// lectura, dentro del service use
final row    = await _infra.byId(id);              // infra devuelve su dato crudo
final origin = TasksOriginUse.fromSource(row);     // el origin conoce su fuente
final data   = TasksAdapterUse.toDataRule(origin); // firewall: data rule agnóstico
return SuccessResponseRule(data: data);
```

El adapter es condicional: solo aparece cuando el resultado es una entidad del negocio. Si la operación devuelve un valor simple, como un número o un texto, no hay adapter ni data rule y el valor viaja directamente dentro de la respuesta.

## 5.5 Escritura

En la escritura, el lado que va hacia la fuente maneja solo campos de escritura, nunca los campos que la fuente genera por su cuenta, como identificadores autogenerados o marcas de tiempo. Por eso el origin de lectura nunca tiene métodos de conversión hacia la fuente: incluiría campos que en el momento de escribir todavía no existen.

El invariante duro es que **infra/** nunca recibe un data rule ni un origin de lectura. Como el interior de un método de service es libre, se aceptan dos formas equivalentes: que el propio service prepare la representación de escritura y se la pase a **infra/**, o que **infra/** exponga un método con los valores simples que necesita y la arme internamente. Ambas mantienen fuera de **infra/** los tipos de **rules/** y los de lectura.

> [!NOTE]
>
> **Reglas de escritura**
>
> 1. El data rule nunca tiene métodos de serialización hacia la fuente.
>
> 2. El origin de lectura nunca tiene métodos de conversión hacia la fuente.
>
> 3. La forma de escritura contiene solo campos de escritura.
>
> 4. infra/ nunca recibe un data rule ni un origin de lectura.

## 5.6 Tiempo real

El flujo admite dos envoltorios sobre el mismo tipo de respuesta universal, según cómo se entrega el resultado en el tiempo. Una operación puntual entrega un único resultado, y es el caso de la mayoría de operaciones. Una operación continua entrega un flujo de resultados a lo largo del tiempo, por ejemplo una consulta reactiva o una conexión persistente.

En ambos casos el contenido es la respuesta universal. Cada emisión de una operación continua es también un éxito o un fallo, de modo que los errores que ocurren a mitad del flujo llegan por el mismo canal tipado que los datos y el core conserva un único canal de respuesta.

> [!NOTE]
>
> **Los dos envoltorios**
>
> Operación puntual   → un único ResponseRule\<T>.
>
> Operación continua  → un flujo de ResponseRule\<T> en el tiempo.
>
> El contenido siempre es el mismo: la respuesta universal del sistema.
>
> Lo único que cambia es cómo se entrega en el tiempo.

La conexión o suscripción persistente es un recurso externo y vive en **infra/**. El adapter transforma cada emisión y **logic/** consume el flujo y actualiza el estado. El tiempo real añade una regla propia: el ciclo de vida de la suscripción. Quien se suscribe, normalmente **logic/**, es responsable de cancelarla cuando corresponde, por ejemplo al descartar la pantalla. Sin esa cancelación se producen fugas de recursos.

## 5.7 Serialización de salida

La entrada y la salida son simétricas. En la entrada, el origin vive en **core/uses/** como **DTO** desde la fuente y el **adapter** lo lleva al **data rule.** En la salida, un presenter vive en interface/ como DTO hacia el cliente y toma el data rule para producir la forma de transporte. El data rule es el pivote agnóstico en el medio: **core/** posee la lectura de fuentes e **interface/** posee la entrega al cliente.

| Sentido | Elemento y ubicación |
|---|---|
| Entrada | origin (core/uses/origins/) convierte el dato de la fuente, y el adapter lo lleva al data rule. |
| Pivote | data rule (core/rules/data/), agnóstico de la fuente y del transporte. |
| Salida | presenter (interface/) convierte el data rule a la forma que espera el cliente. |

En frontend la lectura no requiere serialización, porque la vista lee directamente los campos del **data rule**. Solo se usa un modelo de presentación en **interface/** cuando hace falta formatear para mostrar.

## 5.8 Coordinación de casos de uso

Los service uses son atómicos: un service use nunca coordina con otros service uses. La coordinación de varios casos de uso vive en **logic/**, que consume varios consumers y los coordina. En frontend, **logic/** además maneja el estado de la interfaz. En backend es simétrico pero sin estado de interfaz, es decir pura orquestación, con puntos de entrada finos.

La comunicación entre dominios se resuelve también en **logic/**. Si un flujo necesita datos o efectos de varios dominios, **logic/** consume los consumers correspondientes a través de los injections y los coordina de forma explícita. Kitsune privilegia el flujo explícito y trazable, y por eso no introduce un bus de eventos en la documentación base. Una mensajería asíncrona fuera de proceso puede añadirse como extensión deliberada y documentada si un sistema realmente lo requiere.

> [!NOTE]
>
> **Quién coordina**
>
> Service use  → atómico. Orquesta infra, origin y adapter. No llama a otros services.
>
> Consumer     → expone el caso de uso. Delega en su service rule.
>
> logic/       → coordina varios consumers y, en frontend, mantiene el estado.

## 5.9 Atomicidad y transacciones

Cuando una operación debe ser atómica, es decir cuando varias escrituras se confirman o se revierten juntas, la atomicidad es un método de un service use y no una coordinación en **logic/**. **logic/** nunca abre una transacción. La transacción es una capacidad de la tecnología, vive en **infra/**, y el service use controla el límite invocándola desde su método.

Esto resuelve también el caso de una operación atómica que toca varios dominios: se resuelve dentro del método del service que la posee, y el aislamiento entre dominios se mantiene a nivel de dato mediante la referencia por identificador.

Hay dos situaciones distintas. En una operación sobre un único recurso transaccional, la transacción de ese recurso cubre la atomicidad. En una operación que cruza recursos, por ejemplo un recurso transaccional junto a otro que no lo es, no existe una transacción que abarque ambos y se usa compensación. La regla de orden es ejecutar el efecto externo dentro de la transacción siempre que se pueda, para obtener la reversión automática, y compensar explícitamente el lado no transaccional cuando no sea posible.

| Situación | Mecanismo |
|---|---|
| Varias escrituras al mismo recurso transaccional | Transacción del recurso, invocada desde el método del service use. |
| Operación que cruza recursos | Compensación: se deshace explícitamente el efecto del lado no transaccional ante un fallo. |

## 5.10 Tipos compartidos entre dominios

El aislamiento entre dominios se sostiene con dos reglas. La primera es la referencia por identificador: un data rule referencia a una entidad de otro dominio por su identificador y nunca embebe su data rule. Si una vista necesita datos de varios dominios, es **logic/** quien los combina. La segunda es un shared kernel acotado: solo los value objects verdaderamente transversales, estables e idénticos en todas partes se comparten en una ubicación común dentro de **rules/data/**, de modo que ambos dominios dependen de esa ubicación común y no uno del otro. Los criterios de admisión deben ser estrictos para que esa ubicación no se convierta en un cajón de sastre.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `TasksDataRule con ownerId de tipo texto` | `TasksDataRule con un UsersDataRule embebido` |
| `Money o Email en el shared kernel` | `Una entidad completa de otro dominio en el shared kernel` |
| `logic/ combina tarea y usuario para la vista` | `El data rule de tasks importa el de users` |

## 5.11 Punto de entrada: frontend vs backend

El flujo interno de **core/** es idéntico en ambos contextos. La única diferencia es qué elemento de **interface/** inicia el flujo y cómo procesa la respuesta final.

|  | Frontend | Backend |
|---|---|---|
| Punto de entrada | Gestor de estado de una page o layout | Handler, command o listener |
| Recibe | Acción del usuario | Request, argumento o evento |
| Invoca consumer via | Injection de shared/injections/ | Injection de shared/injections/ |
| Procesa SuccessResponseRule | Actualiza estado visual, navega o refresca datos | Retorna respuesta con el dato |
| Procesa FailureResponseRule | Muestra error al usuario | Retorna respuesta con código de error |
