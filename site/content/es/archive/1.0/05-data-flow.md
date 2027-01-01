---
title: "5. Flujo de Datos"
---
# 5. Flujo de Datos

El flujo de datos en Kitsune es unidireccional y predecible. Desde el momento en que interface/ recibe una acción del usuario o una request externa, hasta el momento en que entrega una respuesta, cada elemento del sistema cumple exactamente una responsabilidad y pasa el control al siguiente en la cadena.

Este capítulo describe ese recorrido paso a paso: qué hace cada elemento, qué recibe, qué retorna y cómo se conecta con el siguiente. El flujo de core/ es idéntico en frontend y backend.  Lo único que cambia es el punto de entrada en interface/.

## 5.1 Diagrama del flujo

El siguiente diagrama muestra el recorrido completo de una operación en Kitsune, desde que interface/ la inicia hasta que recibe la respuesta final:

![](images/data-flow.png)

## 5.2 Elementos del flujo

### Consumer Rule — core/rules/consumers/

Encapsula el caso de uso. Define la interfaz pública que el punto de entrada puede invocar sin saber nada de la implementación concreta. Recibe el service rule como dependencia al instanciarse, nunca lo instancia por su cuenta.

El consumer es la frontera entre interface/ y el núcleo del sistema. Todo lo que interface/ necesita hacer con core/ pasa por un consumer.

```dart
// core/rules/consumers/tasks/task_consumer_rule.dart
class TaskConsumerRule {
  final TaskServiceRule _service;
  TaskConsumerRule({required TaskServiceRule service}) : _service = service;

  Future<ResponseRule<TaskDataRule>> createTask(String title) async {
    return await _service.createTask(title);
  }
}
```

### Service Use — core/uses/services/

La implementación concreta del service rule. Orquesta el flujo interno: consulta infra/ para obtener el dato crudo, lo guarda en el origin use, lo transforma con el adapter use y retorna un ResponseRule\<T>. Es el elemento más complejo del flujo y el único que coordina los demás elementos internos de core/.

```dart
// core/uses/services/tasks/task_service_use.dart
class TaskServiceUse implements TaskServiceRule {
  final AppDatabase _database = database;
  TaskServiceUse();

  @override
  Future<ResponseRule<TaskDataRule>> createTask(String title) async {
    try {
      final raw = await _database.taskDao.insert(title);
      final origin = TaskOriginUse.fromRaw(raw);
      final data = TaskAdapterUse.toDataRule(origin);
      return SuccessResponseRule(data: data);
    } catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }
}
```

### infra/ — core/infra/

Implementa el acceso directo a recursos externos: bases de datos, APIs externas, almacenamiento local, etc. El use/ consulta infra/ directamente, infra/ no sabe nada del resto del flujo y devuelve el dato crudo tal como viene de la fuente externa.

Sus implementaciones no son fijas se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice. Cada implementación encapsula completamente su tecnología: el resto del sistema no sabe qué motor de base de datos se usa ni qué cliente HTTP.

```dart
// core/infra/database/container/database_infra.dart
class DatabaseInfra {
  Future<List<Map<String, dynamic>>> findAll(String table) async {
    // implementación concreta del acceso a datos
  }

  Future<Map<String, dynamic>> insert(String table, Map<String, dynamic> data) async {
    // implementación concreta de inserción
  }
}
```

### Origin Use — core/uses/origins/

Almacena el dato crudo exactamente como regresa de infra/, sin ninguna transformación. Es la fuente de verdad del dato externo dentro del sistema. Su única responsabilidad es preservar fielmente la estructura del dato original para que el adapter use pueda transformarla.

```dart
// core/uses/origins/tasks/task_origin_use.dart
class TaskOriginUse {
  final int id;
  final String title;
  final DateTime createdAt;

  TaskOriginUse({required this.id, required this.title, required this.createdAt});

  factory TaskOriginUse.fromRaw(Map<String, dynamic> raw) => TaskOriginUse(
    id: raw['id'] as int,
    title: raw['title'] as String,
    createdAt: DateTime.parse(raw['created_at'] as String),
  );
}
```

### Adapter Use — core/uses/adapters/

Convierte un origin use en un data rule. Es el único punto de transformación entre el dato crudo y el modelo de dominio limpio. Un adapter use puede también realizar la conversión inversa de data rule a origin use cuando el flujo lo requiere, como en operaciones de escritura.

```dart
// core/uses/adapters/tasks/task_adapter_use.dart
class TaskAdapterUse {
  static TaskDataRule toDataRule(TaskOriginUse origin) => TaskDataRule(
    id: origin.id,
    title: origin.title,
    createdAt: origin.createdAt,
  );

  static TaskOriginUse toOriginUse(TaskDataRule data) => TaskOriginUse(
    id: data.id,
    title: data.title,
    createdAt: data.createdAt,
  );
}
```

### ResponseRule\<T> — core/rules/responses/

El tipo de retorno universal del sistema. Todo service use retorna un ResponseRule\<T>, que puede ser un SuccessResponseRule\<T> con el dato y un mensaje opcional, un FailureResponseRule\<T> con el mensaje de error y un código opcional, o Unit cuando la operación no retorna payload.

ResponseRule\<T> es un tipo algebraico: tiene un único archivo en todo el proyecto, no se divide por dominio y nunca se extiende fuera de core/rules/responses/.

```dart
// core/rules/response/response_rule.dart
abstract class ResponseRule<T> {
  const ResponseRule();
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(String message, String? errorCode) onFailure,
  });
}

class SuccessResponseRule<T> extends ResponseRule<T> {
  final T data;
  final String? message;
  const SuccessResponseRule({required this.data, this.message});

  @override
  R resolve<R>({required onSuccess, required onFailure}) =>
    onSuccess(data, message);
}

class FailureResponseRule<T> extends ResponseRule<T> {
  final String message;
  final String? errorCode;
  const FailureResponseRule({required this.message, this.errorCode});

  @override
  R resolve<R>({required onSuccess, required onFailure}) =>
    onFailure(message, errorCode);
}

// Unit: centinela para operaciones sin payload
class Unit {
  const Unit();
  static const value = Unit();
}
```

## 5.3 Punto de entrada: frontend vs backend

El flujo interno de core/ es idéntico en ambos contextos. La única diferencia es qué elemento de interface/ inicia el flujo y cómo procesa la respuesta final.

|  | Frontend | Backend |
|---|---|---|
| Punto de entrada | Gestor de estado de una page o layout | Handler, command o listener |
| Recibe | Acción del usuario | Request, argumento o evento |
| Invoca consumer via | Injection de shared/injections/ | Injection de shared/injections/ |
| Procesa SuccessResponseRule | Actualiza estado visual, navega o refresca datos | Retorna respuesta con el dato |
| Procesa FailureResponseRule | Muestra error al usuario | Retorna respuesta con código de error |
