---
title: "5. Flujo de Datos"
---
# 5. Flujo de Datos

El flujo de datos en Kitsune es unidireccional y predecible. Desde el momento en que **interface/** recibe una acción del usuario o una request externa, hasta el momento en que entrega una respuesta, cada elemento del sistema cumple exactamente una responsabilidad y pasa el control al siguiente en la cadena.

Este capítulo describe ese recorrido paso a paso: qué hace cada elemento, qué recibe, qué retorna y cómo se conecta con el siguiente. El flujo de **core/** es idéntico en frontend y backend.  Lo único que cambia es el punto de entrada en interface/.

## 5.1 Diagrama del flujo

El siguiente diagrama muestra el recorrido completo de una operación en Kitsune, desde que interface/ la inicia hasta que recibe la respuesta final:

![El flujo de datos de Kitsune](diagrams/data-flow.svg)

## 5.2 Elementos del flujo

### 5.2.1 Consumer Rule: core/rules/consumers/

Encapsula el caso de uso. Define la interfaz pública que la lógica de **interface/** puede invocar sin saber nada de la implementación concreta. Recibe el service rule como dependencia al instanciarse, nunca lo instancia por su cuenta: pide el contrato, que es abstracto, y el injection le da el service use que lo implementa. El consumer uno a uno recibe uno; el coordinador, varios (§2.3.2).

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

### 5.2.2 Service Use: core/uses/services/

La implementación concreta del service rule. Orquesta el flujo interno: consulta **infra/** para obtener el dato crudo, lo guarda en el origin use, lo transforma con el adapter use y retorna un ResponseRule\<T>. Es el elemento más complejo del flujo y el único que coordina los demás elementos internos de **core/**.

**No recibe nada al crearse** (R52): toma él mismo su infra/, como en el ejemplo. Sus operaciones son sus métodos, y reciben solo los datos de la tarea y lo que da otro service, si un consumer coordinador se lo pasa.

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
      _log.error(error, stack);   // lo capturado se registra aquí y no viaja (§5.3)
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
```

**Un service que crece se divide en otros services**, cada uno con su contrato y su implementación, en el contenedor de su dominio (§2.3.1). No hay trozos de un service sin contrato.

- **Lo que solo decide** va a una policy (R41), y **lo que toca un recurso**, a **infra/** (R51).
- **Lo que un service necesita de otro**, aunque sea de su mismo dominio, se lo pasa como parámetro de un método un consumer coordinador (§2.3.2). O lo lee él mismo en su fuente, por **infra/**, si es de su dominio.
- **Lo que decide cuándo se divide no es un número de líneas**, sino que cada service se entienda entero por su cuenta.

### 5.2.3 Policy Rule: core/rules/policies/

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

**Y el tiempo y el azar entran como dato**: una policy que necesita «ahora» (`now`) o un identificador nuevo lo recibe, o recibe una función que lo da, cuando hacen falta varios. **No lee un reloj, no espera y no sortea**: sería un recurso externo, y la haría no determinista. Un valor que el lenguaje no promete igual en otra ejecución, como el código *hash* de un objeto, también es azar si se guarda o se enseña.

### 5.2.4 infra/: core/infra/

Implementa el acceso directo a recursos externos: bases de datos, APIs externas, almacenamiento local, etc. El **service use** consulta **infra/** directamente, **infra/** no sabe nada del resto del flujo y devuelve el dato crudo tal como viene de la fuente externa: **el dato, nunca aquello de donde sale**.

Sus implementaciones no son fijas: se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice. Cada implementación encapsula completamente su tecnología: el resto del sistema no sabe qué motor de base de datos se usa ni qué cliente HTTP.

**Solo infra/ toca un recurso externo** (R51): los archivos, la base de datos, la red, los procesos, el reloj del sistema, el azar. Un service use lo pide a **infra/**; nunca lo toca él. **Lo que un elemento de uses/ conoce de su fuente es su formato, no el recurso** (§5.4): el tipo de una fila que lee un origin, o el de un valor que escribe un service use. **Abrir la conexión sí es tocar el recurso. El service rule no conoce ni una cosa ni la otra**: es el contrato, vive en rules/ y solo usa paquetes puros (R31). Y lo que varios service uses necesitan saber a la vez, como qué proyecto está abierto, también es un recurso: vive en **infra/**, y todos lo consultan ahí.

**infra/ no entrega el recurso**: quien lo tiene en la mano ya puede tocarlo, aunque no lo nombre. Lo que entrega es una lista cerrada, y cuenta igual lo que devuelve y lo que pasa a una función que recibe:

- **valores del lenguaje** (textos, números, fechas, bytes), y listas, mapas y registros de ellos;
- **tipos propios de infra/**, que salen por su barril, también sus excepciones;
- **tipos de un paquete puro**, que no toca datos ni plataforma (R31): lo que guardan sale de esta misma lista;
- **tipos que solo dan el formato de la fuente**, como el de una fila, que el proyecto declara por su nombre (§8.4). Una fila que sabe guardarse o borrarse a sí misma no es un dato: es el recurso;
- **lo que ya es de quien la llama**: lo que él le da, o lo que devuelve la función que le da, como en una transacción (§5.9).

Vale igual si llega más tarde o de uno en uno, como una respuesta que se espera o un flujo.

**El tipo que recibe las operaciones de un paquete no sale de infra/**, tampoco si las recibe a través de otro: el que hereda de una clase suya, o el que la incorpora, según el lenguaje. Es privado, o su barril no lo re-exporta, y nada de lo que sale lo entrega. Lo que ve un service use es un tipo que solo tiene las operaciones que el proyecto escribió en él. **Y una operación de infra/ dice qué hace; no recibe una orden en el lenguaje del recurso**, como una consulta escrita por quien la llama.

**Medir o esperar un tiempo en core/ también es de infra/**, aunque sea una espera de cero: si un service se rinde a los cinco segundos, el tiempo decide su respuesta, y para probarlo habría que esperarlos. En interface/, una espera es de la pantalla, y un momento sigue siendo de infra/. **El azar que acaba en un dato lo da infra/**; el que solo adorna la pantalla es de la pantalla.

**En core/, todo valor tiene un tipo conocido**, donde el lenguaje los comprueba. Un valor cuyo tipo no se comprueba (en Dart, `dynamic`) deja usar el recurso sin nombrarlo. Uno del que solo se sabe que es un objeto sí se puede entregar, porque para usarlo hay que decir qué es, y dentro va solo lo que permite la lista. Por eso **uses/ no convierte un valor en una función**: sería el recurso, con otro disfraz.

```dart
// core/infra/database/app/app_database_infra.dart
class AppDatabaseInfra {
  static final AppDatabaseInfra instance = AppDatabaseInfra._();
  AppDatabaseInfra._();

  Future<TasksRow?>      taskById(int id)              { /* consulta concreta */ }
  Future<List<TasksRow>> allTasks()                     { /* consulta concreta */ }
  Future<TasksRow>       insertTask({required String title}) { /* inserción concreta */ }
}
```

### 5.2.5 Origin Use: core/uses/origins/

Almacena el dato crudo exactamente como regresa de **infra/**, sin ninguna transformación. Es la fuente de verdad del dato externo dentro del sistema. Su única responsabilidad es preservar fielmente la estructura del dato original para que el adapter use pueda transformarla.

```dart
// core/uses/origins/tasks/container/tasks_origin_use.dart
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

### 5.2.6 Adapter Use: core/uses/adapters/

Convierte un origin use en un data rule, o, cuando lo que sale es un solo valor, el dato crudo en un valor del lenguaje (§5.4). Es el único punto de transformación entre el dato crudo y lo que core/ entrega. En la escritura no hace la conversión inversa, porque el dato no vuelve al origin con el que entró. Si el service escribe unos pocos valores, como el título de una tarea nueva, se los pasa a infra/ como valores simples. Si escribe un data rule entero, el adapter lo convierte en un **origin de escritura**, distinto del de lectura, con solo los campos que se escriben: nunca los que genera la fuente (§5.5, R32).

```dart
// core/uses/adapters/tasks/tasks_adapter_use.dart
class TasksAdapterUse {
  // Lectura: aquí sí ocurre la transformación.
  static TasksDataRule toDataRule(TasksOriginUse origin) => TasksDataRule.fromParts(
    id: origin.id,
    title: origin.title,
    createdAt: DateTime.parse(origin.createdAt),   // el origin guardaba texto
  );

  // Escritura: solo campos de escritura, nunca los que genera la fuente.
  static WriteTasksOriginUse toWriteOrigin(TasksDataRule data) => WriteTasksOriginUse(
    title: data.title,
  );
}
```

### 5.2.7 ResponseRule<T>: core/rules/responses/

El tipo de retorno universal del sistema. Toda operación del core responde a través de él: una operación puntual entrega un único **ResponseRule\<T>**, y una operación continua entrega un flujo de **ResponseRule\<T>** a lo largo del tiempo. Puede ser un **SuccessResponseRule\<T>**, con el dato y un mensaje técnico opcional, o un **FailureResponseRule\<T>**, que envuelve un fallo tipado de la taxonomía. El mensaje, de un éxito o de un fallo, es para el registro y nunca se muestra (§5.3). Unit es el tipo del dato cuando la operación no retorna payload.

**ResponseRule\<T>** es un tipo algebraico: es único en todo el proyecto, no se divide por dominio y nunca se extiende fuera de **core/rules/responses/**. El tipo base y sus variantes viven juntos en el barril compuesto de **responses/**, y la taxonomía de fallos se organiza en su propio Dominio dentro de esa misma estructura.

```dart
// core/rules/responses/responses_rules.dart

/// Tipo algebraico de respuesta del sistema.
sealed class ResponseRule<T> {
  const ResponseRule();

  bool get isSuccess;
  bool get isFailure => !isSuccess;

  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });
  /// Pide la operación siguiente solo si esta salió bien; si no, su fallo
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

/// Centinela para operaciones sin payload.
final class Unit {
  const Unit._();
}

const unit = Unit._();
```

**Tres operaciones, y ninguna crea una respuesta de la nada:**

| Operación | Qué hace | Quién la usa |
|---|---|---|
| `resolve` | Saca lo que hay dentro, por sus dos ramas (R21) | Quien consume la respuesta: la lógica de **interface/**, y un coordinador que sigue sin lo que falló |
| `andThen` | Pide la operación siguiente **solo si esta salió bien**; si no, su fallo pasa tal cual | El consumer coordinador |
| `map` | Cambia el dato de un éxito; un fallo queda igual | El consumer coordinador |

**Con ellas un coordinador lleva las respuestas sin construirlas**: no puede inventar un éxito ni un fallo, ni convertir uno en otro, y R29 vale también para él. Qué hace cuando un paso falla está en el §5.8.2.

**Los nombres se adaptan al lenguaje, con un límite**: `andThen` nunca se llama `then`. En JavaScript y TypeScript, un objeto con un método `then` se toma por una promesa, y esperarlo lo ejecuta en lugar de devolverlo.

Barril compuesto del dominio **failures/**, con la base sellada:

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
  /// un fallo de la 2.0 construido con su mensaje sigue compilando.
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

**La forma concreta la pone el lenguaje; lo que Kitsune exige es que la taxonomía sea cerrada y se pueda resolver por todos sus casos.** Cerrada: ningún fallo existe fuera de ella. Resoluble por todos sus casos: quien la consume puede tratar cada uno, y el lenguaje le avisa si falta alguno, cuando el lenguaje sabe hacerlo. Lo de arriba es la forma de Dart, una jerarquía sealed.

Cuando container/ agrupa una jerarquía sealed, el barril del Dominio la compone con part/part of en lugar de export, porque Dart exige que los subtipos de una clase sellada vivan en la misma librería. Es el mismo mecanismo de los archivos generados (.g.dart). Se conservan container/ y la resolución exhaustiva.

## 5.3 Frontera de error

El manejo de errores tiene una frontera única y explícita, para que la respuesta universal sea de verdad el único canal de resultado del core.

- **infra/** lanza sus propias excepciones, ya clasificadas. Una del recurso que no esperaba también puede salir, y el **service use** la captura **sin nombrarla**: qué significa es de infra/ (R51). Nunca produce un fallo de **rules/**, porque no conoce **rules/** ni **uses/**.
- **uses/** captura y traduce. Como **infra/** solo se consume desde **uses/**, la captura de la excepción y su traducción a un fallo tipado ocurre en el **service use**, que es el único productor de la respuesta universal. Ahí también se deciden los fallos que no vienen de una excepción, por ejemplo un resultado vacío que corresponde a un caso de no encontrado.
- Nada cruza por encima. Ninguna excepción cruza por encima del **service use**. **interface/** nunca recibe una excepción del **core:** recibe siempre la respuesta universal y la resuelve por sus dos ramas.

> [!NOTE]
>
> **Frontera de error**
>
> infra/   → lanza (excepciones propias; también puede salir una del recurso que no esperaba).
>
> uses/    → captura y traduce a un fallo tipado dentro de FailureResponseRule.
>
> core/    → nunca deja escapar una excepción hacia interface/.
>
> Un helper de captura y traducción evita repetir el patrón en cada método, sin cambiar de lugar ni la responsabilidad.

**Lo que se sabe de los errores de un recurso es de su estructura de infra/**, también cuando lo usan varios services. infra/ los lanza ya clasificados, con sus propias excepciones (no se pudo llegar, el servidor falló, no existe), porque solo ella toca el recurso (R51): qué significa un código de estado o un error de conexión es del recurso, no del dominio. **Cada service, en su frontera, dice qué fallo de su dominio es cada una**, una línea por caso. Así la clasificación no se repite en cada service, y no hace falta un sitio compartido en uses/.

### 5.3.1 El fallo no lleva frases para personas

**core/ no se ata a un idioma y no escribe frases para personas**: decide **por qué** falló, y quien habla con la persona, **interface/** (§4.5), decide **cómo decirlo**.

- **Si un fallo tiene que decir algo más que su tipo, lleva una clave que core/ define**, y que interpreta a partir de la respuesta del origen, en la frontera de error. **El texto o el código crudo del origen nunca es la clave**: el mensaje de una excepción o el código de error de una base de datos son del origen, y cambian con él.
- **Mostrar el fallo es opcional**, y lo decide quien desarrolla. **Un fallo sin clave ni mensaje es válido**: dice su tipo.
- **El mensaje es técnico**: sirve para el registro (§7.6) y **no es lo que se muestra**. Deja de ser obligatorio. Lo mismo vale para el mensaje opcional de un éxito.
- **Lo capturado de un recurso ajeno se registra en la frontera de error y no viaja** en el fallo.
- **La norma no impone la forma, solo el principio.** La clave puede ser **el tipo** de un fallo propio (§4.3) o **un código propio** del dominio, y la traducción es la de cada tecnología. Las formas concretas en una interfaz con pantallas están en [Kitsune para pantallas](../implementations/screens/kitsune-screens.md#10-los-fallos-la-clave-y-la-frase), y cómo se escriben en una tecnología lo enseña su tutorial.

**Sin romper la 2.0**: un fallo que se construía con su mensaje sigue construyéndose igual. Lo que cambia es que ese texto ya no llega a la persona. Cómo deja de ser obligatorio depende del lenguaje: en Dart, el mensaje pasa a ser **posicional y opcional**, y una clave, si la hay, entra por un constructor con nombre, porque Dart no deja mezclar parámetros opcionales posicionales con nombrados.

**Por qué**: un core/ que escribe frases está atado a un idioma y a una forma de hablar, y quien lo consume (una pantalla, otra pantalla, otro sistema por una API) no puede decirlo de otra manera. Con la clave, core/ dice lo que sabe, y cada interfaz lo dice a su manera.

### 5.3.2 Buscar en las palabras que escribe la interfaz

**core/ no escribe las palabras que lee la persona, pero puede trabajar con ellas.** Una búsqueda mira a menudo textos que core/ no conoce, porque los escribe interface/: el nombre de una categoría, de un estado o de un idioma. Qué coincide sigue siendo lógica de negocio (R41), así que **interface/ pasa esas palabras por el consumer, y una policy decide**:

- **interface/ pasa candidatos**: el identificador de cada elemento y sus textos, **cada texto con el campo del que sale**. Son valores simples, nunca un data rule que construya interface/.
- **Qué campos hay los fija core/**: el tipo del candidato es parte de la firma de la operación. interface/ los rellena todos, sin quitar ninguno ni filtrar antes. Un campo puede tener varios textos, como los temas de un proyecto.
- **La policy decide qué campos cuentan, cómo se comparan, qué pesa más y en qué orden van**, y la operación responde con los identificadores de los que coinciden, en su orden.
- **Si interface/ enseña por qué coincide cada uno** (lo resalta, o lo dice), la respuesta lleva también, por cada elemento, **la lista de sus coincidencias: el campo y el texto**, como valores. Así interface/ no vuelve a comparar, y la frase la sigue escribiendo ella.
- **Es una operación inmediata** (§5.6): no espera a nada.

```dart
// interface/ · la lógica, cuando la persona escribe en el buscador.
// Pone las palabras que ve la persona, y no decide cuáles cuentan.
_consumer.search(
  query: query,                 // lo que escribió la persona
  candidates: [
    // Un candidato por cada proyecto que interface/ ya recibió de core/.
    for (final project in projects)
      (                         // el candidato: solo valores simples
        id: project.id,
        name: project.name,
        // categoryText, stageText y topicText son de interface/:
        // dan la palabra que lee la persona, en su idioma.
        category: categoryText(project.category),
        stage: stageText(project.stage),
        // Un campo con varios textos: uno por tema.
        topics: [for (final topic in project.topics) topicText(topic)],
      ),
  ],
);
// core/ responde con los ids que coinciden, en su orden: lo decide su policy.
```

**interface/ dice qué palabras lee la persona; core/, cuáles coinciden.** Si los textos ya están en los data rules, no hacen falta candidatos: la policy los lee de ellos.

**Si varios dominios comparan igual**, cómo se compara un texto (sin mayúsculas ni tildes, por ejemplo) es un concepto del shared kernel (§5.10), con su policy. Cada dominio decide con la suya qué campos cuentan, y la interfaz se lo pide al consumer de ese dominio.

## 5.4 El origin como DTO de frontera y el adapter como firewall

El origin puede conocer el formato de su fuente. Como cada origin existe para una única fuente, es natural que sepa leerla, ya sea un formato de transporte o un objeto ya tipado que entrega un motor concreto. Esto no rompe el agnosticismo de Kitsune, porque la garantía se define desde el adapter hacia arriba: los data rules y toda la lógica de **rules/** nunca conocen la fuente. El adapter es el firewall que produce el data rule agnóstico.

La construcción del origin respeta la dirección de dependencias: **infra/** devuelve su dato crudo, y es el service use quien arma el origin a partir de ese crudo y luego lo pasa al adapter. **infra/** nunca conoce el origin.

```dart
// lectura, dentro del service use
final row    = await _database.taskById(id);          // infra devuelve su dato crudo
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

### 5.4.1 Lo que el adapter no puede convertir

**El adapter convierte, o declara que no puede convertir.** Ante un dato que no encaja en el data rule, el adapter devuelve **un resultado tipado que dice que no pudo, y por qué**. **Nunca decide qué se hace con ello**: repararlo, conservarlo aparte o descartarlo es una decisión del service use, que puede calcularla con una policy.

Hay dos formas de declararlo, según qué haga falta para decidir, y las dos cumplen:

- **Si arreglar un campo necesita algo que su data rule no tiene** (el reloj, otra fila, una cuenta), **el campo viaja declarado hasta la policy**: una lectura del dominio con ese campo como *leído, o no se pudo y por qué*.
- **Si «sin convertir» es lo que el propio data rule da a lo no dicho** (el valor que el escritor omite al guardar), **el campo se deja sin convertir** y toma ese valor; **un elemento que no se puede construir no entra**; y **los dos se declaran en una lista aparte**: dónde, por qué y lo que había escrito, tal cual. La policy decide con esa lista delante, y puede avisar, conservar o reconstruir sin tocar el adapter.

**Dejar un campo sin convertir no es repararlo**: es no inventar nada. Lo que sí sería decidir es poner un valor que el modelo no daría por sí mismo; ese valor, si hace falta, es saber del modelo y pasa a ser su omisión. La segunda forma es la de un formato anidado, como un documento con cientos de campos, donde la primera obligaría a un segundo modelo entero en paralelo.

## 5.5 Escritura

En la escritura, el lado que va hacia la fuente maneja solo campos de escritura, nunca los campos que la fuente genera por su cuenta. Por eso el origin de lectura nunca tiene métodos de conversión hacia la fuente: incluiría campos que en el momento de escribir todavía no existen.

El invariante duro es que **infra/** nunca recibe un data rule ni un origin de lectura. Como el interior de un método de service es libre, se aceptan dos formas equivalentes: que el propio service prepare la representación de escritura y se la pase a **infra/**, o que **infra/** exponga un método con los valores simples que necesita y la arme internamente. Ambas mantienen fuera de **infra/** los tipos de **rules/** y los de lectura.

> [!NOTE]
>
> **Reglas de escritura**
>
> 1. El data rule nunca tiene métodos para serializar una entidad hacia la fuente: **su origin la refleja, y su adapter la lee y la escribe**. **Lo que sí tiene es la forma guardada de un valor** (un sello de fecha, el nombre de un estado), que es suya y usan los adapters (§5.10, R22).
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

La conexión o suscripción persistente es un recurso externo y vive en **infra/**. El adapter transforma cada emisión y la lógica de **interface/** consume el flujo y actualiza el estado. El tiempo real añade una regla propia: el ciclo de vida de la suscripción. Quien se suscribe, normalmente la lógica, es responsable de cancelarla cuando corresponde, por ejemplo al descartar la pantalla. Sin esa cancelación se producen fugas de recursos.

## 5.7 Serialización de salida

La entrada y la salida son simétricas. En la entrada, el origin vive en **core/uses/** como **DTO** desde la fuente y el **adapter** lo lleva al **data rule.** En la salida de un backend, un presenter vive en interface/ como DTO hacia el cliente y toma el data rule para producir la forma de transporte. El data rule es el pivote agnóstico en el medio: **core/** posee la lectura de fuentes e **interface/** posee la entrega al cliente.

| Sentido | Elemento y ubicación |
|---|---|
| Entrada | origin (core/uses/origins/) convierte el dato de la fuente, y el adapter lo lleva al data rule. |
| Pivote | data rule (core/rules/data/), agnóstico de la fuente y del transporte. |
| Salida (backend) | presenter (interface/) convierte el data rule a la forma que espera el cliente. |

En frontend no hay presenter: la lectura no requiere serialización, porque la vista lee directamente los campos del **data rule**. Cuando hace falta dar formato para mostrar, ese formato vive en **interface/** y nunca en el data rule.

## 5.8 Coordinación de casos de uso

Los service uses son atómicos: un service use nunca coordina con otros service uses. La coordinación de varios casos de uso vive en la lógica de **interface/** (§4.4), que consume varios consumers y los coordina. En frontend, la lógica además maneja el estado de la interfaz. En backend es simétrico pero sin estado de interfaz, es decir pura orquestación, con puntos de entrada finos.

Si un flujo junta varios casos de uso de dominios distintos, la lógica consume los consumers correspondientes a través de los injections y los coordina de forma explícita. Un solo caso de uso que necesita varios services, de su dominio o de otros, lo coordina un consumer coordinador (§2.3.2, R49). Kitsune privilegia el flujo explícito y trazable, y por eso no introduce un bus de eventos en la documentación base. Una mensajería asíncrona fuera de proceso puede añadirse como extensión deliberada y documentada si un sistema realmente lo requiere. Cuando una operación necesita algo de otro dominio, el mecanismo lo decide la tabla del §5.8.1.

**Quién coordina:**

```text
Service use  → atómico. Orquesta infra, origin, adapter y consulta policies.
               No llama a otros services.
Policy rule  → decide. Pura: no orquesta ni accede a infra. Solo consulta otra policy de su dominio o del kernel.
Consumer     → expone el caso de uso. Delega en su service rule.
Consumer     → (forma coordinadora) expone UN caso de uso que necesita varios
coordinador    services, de su dominio o de otros: los llama en orden, pasa lo que
               da uno al método del siguiente, y no decide.
La lógica    → coordina varios consumers y, en frontend, mantiene el estado.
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

### 5.8.2 Cuando falla un paso de un coordinador

Un consumer coordinador pide varias operaciones, y cualquiera puede fallar. **Qué hace entonces lo deciden dos preguntas, en este orden:**

1. **Si falla a medias, ¿tiene que deshacerse lo ya hecho?** Sí: no es un coordinador, es una operación **atómica**, en un solo service (§5.9). Es la pregunta 2 de la tabla entre dominios (§5.8.1), y vale también dentro de uno solo.
2. **Si no, ¿puede hacerse la operación principal sin este paso?** La **principal** es la que da nombre al caso de uso: en «borrar un proyecto con su copia», borrar.

| ¿Puede hacerse sin este paso? | Qué hace el coordinador | Qué respuesta sale |
|---|---|---|
| **No** | Se detiene, y no llama a los siguientes. Si nadie puede olvidarlo, la principal lo exige como comprobante (R45, R48) | El primer fallo, tal cual |
| **Sí, y la persona no necesita saberlo** | Sigue. Un error técnico ya lo registró el service que falló (§7.6) | La de la principal |
| **Sí, y la persona tiene que saberlo** | Sigue | La de la principal, con un dato que dice qué no se hizo |

**Detenerse es lo normal**: seguir es lo que se justifica, en el comentario del coordinador. **Un fallo que no detiene nunca convierte la respuesta en un fallo**: lo principal se hizo, y decir que falló llevaría a la persona a repetirlo.

```dart
// core/rules/consumers/projects/container/removal_projects_consumer_rule.dart
// El fallo detiene: sin copia no se borra.
Future<ResponseRule<Unit>> delete(int id) async =>
    (await _projects.fetchById(id)).andThen(
      (_) async => (await _backups.guard(id)).andThen(
        (backup) => _projects.delete(id, backup),
      ),
    );

// core/rules/consumers/tasks/container/finishing_tasks_consumer_rule.dart
// El fallo no detiene, y se dice: las tareas siguen terminadas sin su copia.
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

**Y cuatro consecuencias:**

- **Si fallan la principal y un paso que no detiene, sale el fallo de la principal**, aunque el otro fallara antes: es la razón de que no se hiciera lo que se pidió.
- **Lo que un paso ya hizo se queda hecho.** Un coordinador no deshace. Por eso va primero lo que puede fallar sin dejar nada, como comprobar que el proyecto existe antes de copiarlo. Si lo que queda molesta, la respuesta a la pregunta 1 era sí.
- **Un motivo de fallo no lo decide el coordinador.** «Está en uso» o «no hay nada que restaurar» lo contesta un service, con su policy, y el coordinador lo pasa.
- **La respuesta sale siempre de un service.** Si todos los pasos son opcionales, contesta al final el service que posee la operación, con lo que se consiguió.

## 5.9 Atomicidad y transacciones

Cuando una operación debe ser atómica, es decir cuando varias escrituras se confirman o se revierten juntas, la atomicidad es un método de un service use y no una coordinación en la lógica de **interface/**. La lógica nunca abre una transacción. La transacción es una capacidad de la tecnología, vive en **infra/**, y el service use controla el límite invocándola desde su método.

Esto resuelve también el caso de una operación atómica que toca varios dominios: se resuelve dentro del método del service que la posee, y el aislamiento entre dominios se mantiene a nivel de dato mediante la referencia por identificador.

Hay dos situaciones distintas. En una operación sobre un único recurso transaccional, la transacción de ese recurso cubre la atomicidad. En una operación que cruza recursos, por ejemplo un recurso transaccional junto a otro que no lo es, no existe una transacción que abarque ambos y se usa compensación. La regla de orden es ejecutar el efecto externo dentro de la transacción siempre que se pueda, para obtener la reversión automática, y compensar explícitamente el lado no transaccional cuando no sea posible.

| Situación | Mecanismo |
|---|---|
| Varias escrituras al mismo recurso transaccional | Transacción del recurso, invocada desde el método del service use. |
| Operación que cruza recursos | Compensación: se deshace explícitamente el efecto del lado no transaccional ante un fallo. |

**Quien compensa contesta un fallo, no relanza la excepción**: el service la captura donde ocurre, la registra, deshace lo que ya hizo y devuelve su fallo (R19, §5.3).

**Qué piezas usa el caso atómico.** Para escribir la parte del otro dominio dentro de su transacción, el service que posee la operación **usa las policies y el adapter de ese dominio, nunca su service**, y **no incrusta sus data rules en los propios**. Se declara en la lista de pares (§8.4, R35).

**La precondición obligatoria.** Cuando una operación **no puede hacerse sin que otro dominio haya hecho antes un caso de uso suyo**, y dejarlo a la lógica de **interface/** rompería la garantía el día que una ruta lo olvide, **la coordina el consumer coordinador** (§2.3), y **la operación exige el resultado como comprobante en su firma** (R48). El service que posee la operación no llama a nadie: simplemente no puede ejecutarse sin el comprobante. Si la precondición es un caso de uso entero, con su estado, su concurrencia y sus reintentos, copiarla en cada dueño no serviría: **dos copias de una barrera no son una barrera**.

**El efecto secundario no atómico.** Hay un tercer caso, **posterior** y no previo: una operación que, **después** de hacer lo suyo, tiene que **dejar constancia en otro dominio**, y donde **esa constancia no puede condicionar el resultado** (un registro de actividad, una métrica de negocio, un contador de uso). No es atómico a propósito, y no puede delegarse en la lógica de **interface/** sin perder que haya **un solo emisor**. **Lo escribe el service que posee la operación, solo con valores simples y a través de infra/** (R47): sin data rules, adapters ni policies del otro dominio, porque el significado de esos valores es de quien los lee. **Su fallo no rompe la operación, y se registra en la frontera de error del service** (§7.6): un efecto que falla en silencio es un hueco que nadie ve.

**Lo que no es esto:** un bus de eventos. No hay suscriptores ni publicación: hay un único escritor conocido, en el método que posee la operación. Si el sistema necesita de verdad reaccionar a eventos entre dominios, eso sigue siendo la extensión deliberada que el §5.8 deja fuera de la Base.

## 5.10 Tipos compartidos entre dominios

El aislamiento entre dominios se sostiene con dos reglas. La primera es la referencia por identificador: un data rule referencia a una entidad de otro dominio por su identificador y nunca embebe su data rule. Si una vista necesita datos de varios dominios, es la lógica de **interface/** quien los combina. La segunda es un shared kernel acotado: solo los conceptos verdaderamente transversales, estables e idénticos en todas partes se declaran como kernel, de modo que ambos dominios dependen de algo común y no uno del otro. Los criterios de admisión son estrictos para que el kernel no se convierta en un cajón de sastre. Y para leer datos de otro dominio hay una tercera vía, el modelo de lectura.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `TasksDataRule con ownerId de tipo texto` | `TasksDataRule con un UsersDataRule embebido` |
| `Money o Email en el shared kernel` | `Una entidad completa de otro dominio en el shared kernel` |
| `La lógica combina tarea y usuario para la vista` | `El data rule de tasks importa el de users` |

**El shared kernel es una declaración común, no un contenedor.** Cada concepto transversal **sigue siendo su propio dominio**, con su nombre posicional de siempre, y **se declara como kernel** en una lista del proyecto, junto a la de pares declarados del §8.4, **cada uno con su porqué**. Lo que la regla protege es **la dirección de la dependencia**: que dos dominios dependan de algo común y no uno del otro. Un contenedor común obligaría a renombrar cada concepto y acabaría siendo el cajón de sastre que se quiere evitar.

**Dónde está.** El shared kernel pertenece a **core/**, en concreto a **core/rules/**. Un dominio del kernel tiene sus data rules en `core/rules/data/` y, si las tiene, sus policies en `core/rules/policies/`, en un contenedor de dominio como el de cualquier otro. Lo que lo hace kernel no es su sitio, sino estar en la lista, `kernel` de `kitsune.json`, que leen las pruebas de arquitectura (§8.4, §8.5).

```text
core/rules/
├── data/
│   ├── money/       ← un Dominio declarado como kernel
│   ├── tasks/       ← su data rule puede importar el de money/
│   └── users/       ← el de tasks/ no puede importar este
└── policies/
    └── money/       ← las policies del kernel, si las tiene
```

**No tiene nada que ver con lo global de interface/** (§4.4), aunque el proyecto lo ponga en un contenedor `shared/`. El nombre viene del *shared kernel* de DDD, un núcleo que comparten varios dominios, y lo que comparte son tipos y reglas del negocio, no piezas de la interfaz.

- **Los criterios de admisión**, estrictos y escritos: **sin estado**, **sin identidad propia** (un value object o una regla, nunca una entidad), **idéntico para todos sus usuarios**, y **sin conocer más dominios que los del kernel**.
- **Solo tiene data rules y policies** (R50). Lo transversal en un proyecto real es sobre todo reglas: comparar dos listas, heredar un valor por defecto. **Un dominio del kernel no tiene service rule ni service use, consumer, origin, adapter ni infraestructura**: solo existe en `core/rules/data/` y en `core/rules/policies/`. **El kernel deja compartir datos y reglas puras, nunca operaciones.** Por eso declarar un dominio como kernel no abre ninguna puerta entre services: **ningún service crea, importa ni llama a otro**, sea o no del kernel (R34). Lo que sí puede hacer el service use de cualquier dominio es invocar una policy del kernel (R43), que es una regla pura y no un service.
- **Si un concepto común necesita una operación, no es kernel.** Si hay que leerlo de una fuente, guardarlo o pedírselo a un consumer, es un dominio normal, y los demás llegan a él por las vías del §5.8: la lógica de **interface/**, el consumer coordinador o un modelo de lectura propio. **No se declara como kernel para ahorrarse esa coordinación.**
- **La forma guardada de sus valores vive en su data rule.** Leer y escribir un valor del kernel tal como se guarda (un sello de fecha, un día, el nombre de un archivo) **no es una regla: es su forma guardada**, como la de cualquier data rule (R22). **Cualquier adapter o data rule la usa**; así el adapter convierte sin llamar a una policy (R42), y lo que no se deja leer lo declara (§5.4). Si el valor es del propio lenguaje, como un `DateTime`, su data rule no tiene instancias: es el sitio de su forma guardada, como un paquete en Go o un módulo en TypeScript.
- **Vale igual en otro lenguaje**: en Go, paquetes; en TypeScript, módulos. Una lista de módulos admitidos se escribe igual en todos, y no obliga a reorganizar el árbol de un proyecto que ya existe.

R38 y R43 lo dicen así: **un data rule puede importar el de un dominio del kernel**, y **una policy conoce los data rules y las policies de su dominio y los del kernel**. **Son las dos únicas puertas que abre el kernel**: R42 recuerda la de las policies, y R50 dice qué puede tener un dominio para estar en la lista.

**La tercera vía: el modelo de lectura.** Cuando un service necesita **leer** datos que otro dominio persiste, para una validación de negocio o porque su lógica abarca varios dominios, **los lee a través de infra/, con un origin, un adapter y un data rule propios de su dominio**, que describen solo lo que él necesita de esos datos. **Nunca usa los elementos del otro dominio ni su service, y no escribe**: escribir en otro dominio sigue siendo exclusivo del caso atómico del §5.9 (R44).

**La forma de lo leído se repite en el modelo de lectura**, y es el precio de no acoplar contratos. Lo vigila una prueba del service lector contra el recurso real.

## 5.11 Punto de entrada: frontend vs backend

El flujo interno de **core/** es idéntico en ambos contextos. La única diferencia es qué elemento de **interface/** inicia el flujo, quién invoca el consumer y cómo procesa la respuesta final. El punto de entrada recibe lo que llega de fuera; la lógica invoca los consumers que le dan los injections (§4.4.5, R28).

|  | Frontend | Backend |
|---|---|---|
| Punto de entrada | Gestor de estado de una page o layout | Handler, command o listener |
| Recibe | Acción del usuario | Request, argumento o evento |
| Quién invoca el consumer | El mismo punto de entrada, que es la lógica | La lógica, a la que el punto de entrada pasa la petición |
| Invoca consumer via | Injection del contenedor injections/ | Injection del contenedor injections/ |
| Procesa SuccessResponseRule | Actualiza estado visual, navega o refresca datos | Retorna respuesta con el dato |
| Procesa FailureResponseRule | Muestra error al usuario | Retorna respuesta con código de error |
