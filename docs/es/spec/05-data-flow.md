---
title: "5. Flujo de Datos"
---
# 5. Flujo de Datos

El flujo de datos en Kitsune es unidireccional y predecible. Desde el momento en que **interface/** recibe una acción del usuario o una request externa, hasta el momento en que entrega una respuesta, cada elemento del sistema cumple exactamente una responsabilidad y pasa el control al siguiente en la cadena.

Este capítulo describe ese recorrido paso a paso: qué hace cada elemento, qué recibe, qué retorna y cómo se conecta con el siguiente. El flujo de **core/** es idéntico en frontend y backend.  Lo único que cambia es el punto de entrada en interface/.

## 5.1 Diagrama del flujo

El siguiente diagrama muestra el recorrido completo de una operación en Kitsune, desde que interface/ la inicia hasta que recibe la respuesta final:

![El flujo de datos de Kitsune 2.1](diagrams/data-flow.svg)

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
  final LogInfra _log = LogInfra.instance;

  @override
  Future<ResponseRule<TasksDataRule>> create(String title) async {
    try {
      final raw    = await _database.insertTask(title);
      final origin = TasksOriginUse.fromSource(raw);
      final data   = TasksAdapterUse.toDataRule(origin);
      return SuccessResponseRule(data: data);
    } on InfrastructureException catch (error, stack) {
      _log.error(error, stack);   // lo capturado se registra aquí y no viaja (§5.3)
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
```

### Policy Rule: core/rules/policies/

Una regla de negocio pura: recibe data rules y valores simples y devuelve data rules y valores simples. **No está en la cadena del flujo**: el service use **la consulta** mientras orquesta, igual que usa el adapter. No accede a **infra/**, no tiene estado y no produce la respuesta universal: el service decide qué respuesta sale de lo que la policy calculó.

```dart
// core/rules/policies/trash/trash_policy_rule.dart
abstract final class TrashPolicyRule {
  static const Duration retention = Duration(days: 30);

  static bool isExpired(DateTime deletedAt, {required DateTime now}) =>
      now.difference(deletedAt) > retention;
}
```

**La forma concreta la pone el lenguaje; lo que Kitsune exige es que no tenga estado.** En Dart, una clase sin instancias con miembros estáticos. En Go, funciones del paquete del dominio. En TypeScript, funciones exportadas del módulo. En un lenguaje sin funciones sueltas, un objeto sin campos. El nombre del archivo y de la unidad principal siguen la regla posicional igual que el resto (`trash_policy_rule` → `TrashPolicyRule`).

**Y el tiempo entra como dato**: una policy que necesita «ahora» lo recibe (`now`), **no lo lee de un reloj**. Leerlo sería un recurso externo, y la haría no determinista.

### infra/: core/infra/

Implementa el acceso directo a recursos externos: bases de datos, APIs externas, almacenamiento local, etc. El **service use** consulta **infra/** directamente, **infra/** no sabe nada del resto del flujo y devuelve el dato crudo tal como viene de la fuente externa.

Sus implementaciones no son fijas: se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice. Cada implementación encapsula completamente su tecnología: el resto del sistema no sabe qué motor de base de datos se usa ni qué cliente HTTP.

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

Convierte un origin use en un data rule, o, cuando lo que sale es un solo valor, el dato crudo en un valor del lenguaje (§5.4). Es el único punto de transformación entre el dato crudo y lo que core/ entrega. Un adapter use puede también realizar la conversión inversa de data rule a origin use cuando el flujo lo requiere, como en operaciones de escritura.

```dart
// core/uses/adapters/tasks/tasks_adapter_use.dart
class TasksAdapterUse {
  // Lectura: aquí sí ocurre la transformación.
  static TasksDataRule toDataRule(TasksOriginUse origin) => TasksDataRule.fromParts(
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

El tipo de retorno universal del sistema. Toda operación del core responde a través de él: una operación puntual entrega un único **ResponseRule\<T>**, y una operación continua entrega un flujo de **ResponseRule\<T>** a lo largo del tiempo. Puede ser un **SuccessResponseRule\<T>**, con el dato y un mensaje técnico opcional, o un **FailureResponseRule\<T>**, que envuelve un fallo tipado de la taxonomía. El mensaje, de un éxito o de un fallo, es para el registro y nunca se muestra (§5.3). Unit es el tipo del dato cuando la operación no retorna payload.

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
part 'container/fields_validation_failures_response_rule.dart';
part 'container/conflict_failures_response_rule.dart';
part 'container/unauthorized_failures_response_rule.dart';
part 'container/infrastructure_failures_response_rule.dart';

sealed class FailuresResponseRule {
  /// Técnico, para el registro; nunca se muestra (§5.3). Opcional y posicional:
  /// un fallo de la v2 construido con su mensaje sigue compilando.
  final String message;
  const FailuresResponseRule([this.message = '']);
}
```

Los tipos concretos, en el genérico del dominio:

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
/// Un fallo propio refina uno de los cinco (§4.3): es una validación,
/// con sus datos propios.
final class FieldsValidationFailuresResponseRule extends ValidationFailuresResponseRule {
  final Map<String, String> fields;   // campo → clave de su motivo, nunca una frase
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

### El fallo no lleva frases para personas

**core/ no se ata a un idioma y no escribe frases para personas**: decide **por qué** falló, y quien habla con la persona, **interface/** (§4.5), decide **cómo decirlo**.

- **Si un fallo tiene que decir algo más que su tipo, lleva una clave que core/ define**, y que interpreta a partir de la respuesta del origen, en la frontera de error. **El texto o el código crudo del origen nunca es la clave**: el mensaje de una excepción o el código de error de una base de datos son del origen, y cambian con él.
- **Mostrar el fallo es opcional**, y lo decide quien desarrolla. **Un fallo sin clave ni mensaje es válido**: dice su tipo.
- **El mensaje es técnico**: sirve para el registro (§7.6) y **no es lo que se muestra**. Deja de ser obligatorio. Lo mismo vale para el mensaje opcional de un éxito.
- **Lo capturado de un recurso ajeno se registra en la frontera de error y no viaja** en el fallo.
- **La norma no impone la forma, solo el principio.** La clave puede ser **el tipo** de un fallo propio (§4.3) o **un código propio** del dominio, y la traducción es la de cada tecnología. Las formas concretas van como guía en cada [implementación de Kitsune](index.md#para-llevarla-a-un-proyecto): cada una dice, en su apartado sobre los fallos, cómo se escriben la clave y la frase en su tecnología.

**Sin romper la v2**: un fallo que se construía con su mensaje sigue construyéndose igual. Lo que cambia es que ese texto ya no llega a la persona. Cómo deja de ser obligatorio depende del lenguaje: en Dart, el mensaje pasa a ser **posicional y opcional**, y una clave, si la hay, entra por un constructor con nombre, porque Dart no deja mezclar parámetros opcionales posicionales con nombrados.

**Por qué**: un core/ que escribe frases está atado a un idioma y a una forma de hablar, y quien lo consume (una pantalla, otra pantalla, otro sistema por una API) no puede decirlo de otra manera. Con la clave, core/ dice lo que sabe, y cada interfaz lo dice a su manera.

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

**Todo lo que sale de infra/ hacia la respuesta pasa por un adapter, sea cual sea la cantidad de datos**: una entidad, una lista o un solo valor.

- **Si es una entidad**, el adapter la convierte en su data rule, a partir del origin.
- **Si es un solo valor**, el adapter lo convierte en un valor del lenguaje, aunque la fuente ya lo entregue en ese tipo. No hace falta un origin, porque un solo valor no tiene estructura que reflejar: el adapter recibe el crudo. En cuanto lo que entrega la fuente tiene estructura, como dos campos o más, hay origin. La conversión puede ser una sola línea, pero el adapter sigue siendo el único sitio que conoce la fuente, y si mañana la fuente cambia su formato, solo cambia él.

```dart
// un solo valor, dentro del service use
final raw   = await _infra.dailyMessage();          // el crudo de la fuente
final value = MessagesAdapterUse.toValue(raw);      // un String del lenguaje
return SuccessResponseRule(data: value);
```

**Lo que no viene de infra/ no lo necesita**: `Unit`, un valor que calcula el service o una policy, o un valor de infra/ que el service solo usa para decidir y que no sale en la respuesta, como el número de filas que cambió una escritura.

**Lo que lo decide no es cuánto vive el dato ni si se guarda, sino si cruza de la fuente hacia core/.** Un dato que solo se muestra y desaparece con la pantalla también vino de infra/, y pasa por su adapter como cualquier otro.

### Lo que el adapter no puede convertir

**El adapter convierte, o declara que no puede convertir.** Ante un dato que no encaja en el data rule, el adapter devuelve **un resultado tipado que dice que no pudo, y por qué**. **Nunca decide qué se hace con ello**: repararlo, conservarlo aparte o descartarlo es una decisión del service use, que puede calcularla con una policy.

Hay dos formas de declararlo, según qué haga falta para decidir, y las dos cumplen:

- **Si arreglar un campo necesita algo que su data rule no tiene** (el reloj, otra fila, una cuenta), **el campo viaja declarado hasta la policy**: una lectura del dominio con ese campo como *leído, o no se pudo y por qué*.
- **Si «sin convertir» es lo que el propio data rule da a lo no dicho** (el valor que el escritor omite al guardar), **el campo se deja sin convertir** y toma ese valor; **un elemento que no se puede construir no entra**; y **los dos se declaran en una lista aparte**: dónde, por qué y lo que había escrito, tal cual. La policy decide con esa lista delante, y puede avisar, conservar o reconstruir sin tocar el adapter.

**Dejar un campo sin convertir no es repararlo**: es no inventar nada. Lo que sí sería decidir es poner un valor que el modelo no daría por sí mismo; ese valor, si hace falta, es saber del modelo y pasa a ser su omisión. La segunda forma es la de un formato anidado, como un documento con cientos de campos, donde la primera obligaría a un segundo modelo entero en paralelo.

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

**Una operación puntual entrega su respuesta de forma inmediata o diferida.** Es diferida cuando espera a un recurso externo; **si no espera a nada, puede ser inmediata** (síncrona). La forma de la respuesta no cambia: sigue siendo **ResponseRule\<T>**. Así, una operación de dominio que tiene que resolverse en el mismo instante, como una edición interactiva, pasa por el consumer como cualquier otra.

La conexión o suscripción persistente es un recurso externo y vive en **infra/**. El adapter transforma cada emisión y **logic/** consume el flujo y actualiza el estado. El tiempo real añade una regla propia: el ciclo de vida de la suscripción. Quien se suscribe, normalmente **logic/**, es responsable de cancelarla cuando corresponde, por ejemplo al descartar la pantalla. Sin esa cancelación se producen fugas de recursos.

## 5.7 Serialización de salida

La entrada y la salida son simétricas. En la entrada, el origin vive en **core/uses/** como **DTO** desde la fuente y el **adapter** lo lleva al **data rule.** En la salida de un backend, un presenter vive en interface/ como DTO hacia el cliente y toma el data rule para producir la forma de transporte. El data rule es el pivote agnóstico en el medio: **core/** posee la lectura de fuentes e **interface/** posee la entrega al cliente.

| Sentido | Elemento y ubicación |
|---|---|
| Entrada | origin (core/uses/origins/) convierte el dato de la fuente, y el adapter lo lleva al data rule. |
| Pivote | data rule (core/rules/data/), agnóstico de la fuente y del transporte. |
| Salida (backend) | presenter (interface/) convierte el data rule a la forma que espera el cliente. |

En frontend no hay presenter: la lectura no requiere serialización, porque la vista lee directamente los campos del **data rule**. Cuando hace falta dar formato para mostrar, ese formato vive en **interface/** y nunca en el data rule.

## 5.8 Coordinación de casos de uso

Los service uses son atómicos: un service use nunca coordina con otros service uses. La coordinación de varios casos de uso vive en **logic/**, que consume varios consumers y los coordina. En frontend, **logic/** además maneja el estado de la interfaz. En backend es simétrico pero sin estado de interfaz, es decir pura orquestación, con puntos de entrada finos.

La comunicación entre dominios se resuelve también en **logic/**. Si un flujo necesita datos o efectos de varios dominios, **logic/** consume los consumers correspondientes a través de los injections y los coordina de forma explícita. Kitsune privilegia el flujo explícito y trazable, y por eso no introduce un bus de eventos en la documentación base. Una mensajería asíncrona fuera de proceso puede añadirse como extensión deliberada y documentada si un sistema realmente lo requiere. Cuando una operación necesita algo de otro dominio, el mecanismo lo decide la tabla del §5.8.1.

**Quién coordina:**

```text
Service use  → atómico. Orquesta infra, origin, adapter y consulta policies.
               No llama a otros services.
Policy rule  → decide. Pura: no orquesta, no accede a infra, no llama a nadie.
Consumer     → expone el caso de uso. Delega en su service rule.
Consumer     → (forma coordinadora) expone UN caso de uso que necesita a otros
coordinador    dominios: llama a los contratos declarados, en orden, y no decide.
logic/       → coordina varios consumers y, en frontend, mantiene el estado.
```

### 5.8.1 La tabla entre dominios

Cuando una operación necesita algo de otro dominio, no se inventa un mecanismo para cada caso. Se contestan tres preguntas, en orden, y la primera que encaja decide:

1. **¿Solo necesitas leer sus datos?**
   Usa un **modelo de lectura** (R44).
2. **¿Lo que cambias allí tiene que confirmarse o deshacerse junto con tu operación?**
   Hazlo **atómico, en tu service** (§5.9).
3. **Si no, ¿qué necesitas del otro dominio?**
   - **Que ejecute uno de sus casos de uso**: un **consumer coordinador** (§2.3, R49). Si tu operación no puede hacerse sin ese caso de uso, además exige un **comprobante** en su firma (R45, R48).
   - **Solo dejar constancia de un hecho**: un **efecto no atómico**, que tu service escribe con valores simples a través de infra/ (R47).

**Son cuatro situaciones distintas, no cuatro excepciones.** Un caso nuevo no necesita una regla nueva: necesita contestar las tres preguntas.

**La prueba que distingue la 2 de la 3** es la del §5.9: *¿se confirma o se deshace junto?* Una copia de seguridad tomada antes de borrar no se deshace si el borrado falla, así que no es atómica: es un caso de uso previo (3). Crear la primera tarea de un proyecto nuevo sí se deshace con él, así que es atómica (2).

## 5.9 Atomicidad y transacciones

Cuando una operación debe ser atómica, es decir cuando varias escrituras se confirman o se revierten juntas, la atomicidad es un método de un service use y no una coordinación en **logic/**. **logic/** nunca abre una transacción. La transacción es una capacidad de la tecnología, vive en **infra/**, y el service use controla el límite invocándola desde su método.

Esto resuelve también el caso de una operación atómica que toca varios dominios: se resuelve dentro del método del service que la posee, y el aislamiento entre dominios se mantiene a nivel de dato mediante la referencia por identificador.

Hay dos situaciones distintas. En una operación sobre un único recurso transaccional, la transacción de ese recurso cubre la atomicidad. En una operación que cruza recursos, por ejemplo un recurso transaccional junto a otro que no lo es, no existe una transacción que abarque ambos y se usa compensación. La regla de orden es ejecutar el efecto externo dentro de la transacción siempre que se pueda, para obtener la reversión automática, y compensar explícitamente el lado no transaccional cuando no sea posible.

| Situación | Mecanismo |
|---|---|
| Varias escrituras al mismo recurso transaccional | Transacción del recurso, invocada desde el método del service use. |
| Operación que cruza recursos | Compensación: se deshace explícitamente el efecto del lado no transaccional ante un fallo. |

**Qué piezas usa el caso atómico.** Para escribir la parte del otro dominio dentro de su transacción, el service que posee la operación **usa las policies y el adapter de ese dominio, nunca su service**, y **no incrusta sus data rules en los propios**. Se declara en la lista de pares (§8.4).

**La precondición obligatoria.** Cuando una operación **no puede hacerse sin que otro dominio haya hecho antes un caso de uso suyo**, y dejarlo a **logic/** rompería la garantía el día que una ruta lo olvide, **la coordina el consumer coordinador** (§2.3), y **la operación exige el resultado como comprobante en su firma** (R48). El service que posee la operación no llama a nadie: simplemente no puede ejecutarse sin el comprobante. Si la precondición es un caso de uso entero, con su estado, su concurrencia y sus reintentos, copiarla en cada dueño no serviría: **dos copias de una barrera no son una barrera**.

**El efecto secundario no atómico.** Hay un tercer caso, **posterior** y no previo: una operación que, **después** de hacer lo suyo, tiene que **dejar constancia en otro dominio**, y donde **esa constancia no puede condicionar el resultado** (un registro de actividad, una métrica de negocio, un contador de uso). No es atómico a propósito, y no puede delegarse en **logic/** sin perder que haya **un solo emisor**. **Lo escribe el service que posee la operación, solo con valores simples y a través de infra/** (R47): sin data rules, adapters ni policies del otro dominio, porque el significado de esos valores es de quien los lee. **Su fallo no rompe la operación, y se registra en la frontera de error del service** (§7.6): un efecto que falla en silencio es un hueco que nadie ve.

**Lo que no es esto:** un bus de eventos. No hay suscriptores ni publicación: hay un único escritor conocido, en el método que posee la operación. Si el sistema necesita de verdad reaccionar a eventos entre dominios, eso sigue siendo la extensión deliberada que el §5.8 deja fuera de la Base.

## 5.10 Tipos compartidos entre dominios

El aislamiento entre dominios se sostiene con dos reglas. La primera es la referencia por identificador: un data rule referencia a una entidad de otro dominio por su identificador y nunca embebe su data rule. Si una vista necesita datos de varios dominios, es **logic/** quien los combina. La segunda es un shared kernel acotado: solo los conceptos verdaderamente transversales, estables e idénticos en todas partes se declaran como kernel, de modo que ambos dominios dependen de algo común y no uno del otro. Los criterios de admisión son estrictos para que el kernel no se convierta en un cajón de sastre. Y para leer datos de otro dominio hay una tercera vía, el modelo de lectura.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `TasksDataRule con ownerId de tipo texto` | `TasksDataRule con un UsersDataRule embebido` |
| `Money o Email en el shared kernel` | `Una entidad completa de otro dominio en el shared kernel` |
| `logic/ combina tarea y usuario para la vista` | `El data rule de tasks importa el de users` |

**El shared kernel es una declaración común, no una carpeta.** Cada concepto transversal **sigue siendo su propio Dominio**, con su nombre posicional de siempre, y **se declara como kernel** en una lista del proyecto, junto a la de pares declarados del §8.4, **cada uno con su porqué**. Lo que la regla protege es **la dirección de la dependencia**: que dos dominios dependan de algo común y no uno del otro. Una carpeta común obligaría a renombrar cada concepto y acabaría siendo el cajón de sastre que se quiere evitar.

**Dónde está.** El shared kernel pertenece a **core/**, en concreto a **core/rules/**. Un dominio del kernel tiene sus data rules en `core/rules/data/` y, si las tiene, sus policies en `core/rules/policies/`, en una carpeta de Dominio como la de cualquier otro. Lo que lo hace kernel no es su sitio, sino estar en la lista, que vive con las pruebas de arquitectura (§8.4; en Dart, en `test/architecture/`).

```text
core/rules/
├── data/
│   ├── money/       ← un Dominio declarado como kernel
│   ├── tasks/       ← su data rule puede importar el de money/
│   └── users/       ← el de tasks/ no puede importar este
└── policies/
    └── money/       ← las policies del kernel, si las tiene
```

**No tiene nada que ver con shared/ de interface/** (§4.4). El nombre viene del *shared kernel* de DDD, un núcleo que comparten varios dominios, y lo que comparte son tipos y reglas del negocio, no piezas de la interfaz.

- **Los criterios de admisión**, estrictos y escritos: **sin estado**, **sin identidad propia** (un value object o una regla, nunca una entidad), **idéntico para todos sus usuarios**, y **sin conocer a ningún otro dominio salvo otro del kernel**.
- **Puede tener data rules y policies.** Lo transversal en un proyecto real es sobre todo reglas: comparar dos listas, heredar un valor por defecto.
- **La forma guardada de sus valores vive en su data rule.** Leer y escribir un valor del kernel tal como se guarda (un sello de fecha, un día, el nombre de un archivo) **no es una regla: es su forma guardada**, como la de cualquier data rule (R22). **Cualquier adapter o data rule la usa**; así el adapter convierte sin llamar a una policy (R42), y lo que no se deja leer lo declara (§5.4). Si el valor es del propio lenguaje, como un `DateTime`, su data rule no tiene instancias: es el sitio de su forma guardada, como un paquete en Go o un módulo en TypeScript.
- **Vale igual en otro lenguaje**: en Go, paquetes; en TypeScript, módulos. Una lista de módulos admitidos se escribe igual en todos, y no obliga a reorganizar el árbol de un proyecto que ya existe.

R38 y R43 lo reconocen: un data rule no importa el de otro dominio, y una policy solo conoce su dominio, **salvo un dominio declarado como kernel**.

**La tercera vía: el modelo de lectura.** Cuando un service necesita **leer** datos que otro dominio persiste, para una validación de negocio o porque su lógica abarca varios dominios, **los lee a través de infra/, con un origin, un adapter y un data rule propios de su dominio**, que describen solo lo que él necesita de esos datos. **Nunca usa los elementos del otro dominio ni su service, y no escribe**: escribir en otro dominio sigue siendo exclusivo del caso atómico del §5.9 (R44).

**La forma de lo leído se repite en el modelo de lectura**, y es el precio de no acoplar contratos. Lo vigila una prueba del service lector contra el recurso real.

## 5.11 Punto de entrada: frontend vs backend

El flujo interno de **core/** es idéntico en ambos contextos. La única diferencia es qué elemento de **interface/** inicia el flujo y cómo procesa la respuesta final.

|  | Frontend | Backend |
|---|---|---|
| Punto de entrada | Gestor de estado de una page o layout | Handler, command o listener |
| Recibe | Acción del usuario | Request, argumento o evento |
| Invoca consumer via | Injection de shared/injections/ | Injection de shared/injections/ |
| Procesa SuccessResponseRule | Actualiza estado visual, navega o refresca datos | Retorna respuesta con el dato |
| Procesa FailureResponseRule | Muestra error al usuario | Retorna respuesta con código de error |
