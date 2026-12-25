---
title: "Etapa 5 · Las pruebas"
version: "1.0"
spec: "3.0"
---
# Etapa 5 · Las pruebas

> **Base**: [el barril y los tests](../../../spec/08-testing.md#82-el-barrel-y-los-tests), [los dobles](../../../spec/08-testing.md#83-dobles-de-prueba) y [las pruebas de arquitectura](../../../spec/08-testing.md#84-pruebas-de-arquitectura). **Pantallas**: [las pruebas que recomienda](../../../implementations/screens/kitsune-screens.md#12-las-pruebas-que-recomienda), y [las de Jaspr](08-jaspr-and-dart.md#711-lo-que-vigilan-sus-pruebas).

**Objetivo**: que lo construido no se pueda romper sin que algo falle. Al terminar, `dart test` comprueba la arquitectura leyendo el código, las reglas de negocio, los servicios con archivos de verdad, la lógica con un doble y las páginas generadas.

```text
test/
├── architecture/      La arquitectura, leyendo el código sin correrlo
├── core/              Las policies, y los services con un tablero de prueba
├── interface/         La lógica de las tareas, con un doble
└── board_test.dart    Las páginas, generadas con los datos de verdad
```

**Las pruebas viven fuera de `lib/`, y Kitsune no las controla** ([§8.2](../../../spec/08-testing.md#82-el-barrel-y-los-tests)): pueden importar lo que necesiten. Este ejemplo sigue lo recomendable: entra por el barril de cada capa, y por dentro solo en lo que prueba.

## 5.1 Las pruebas de arquitectura

**Leen los archivos de `lib/` y sus imports, sin correr nada**, y son de dos clases, como en cualquier proyecto Kitsune ([etapa 7 del tutorial de Flutter](../../flutter/kitsune-task-flow/08-the-tests.md#72-las-pruebas-de-arquitectura)).

**La Base la comprueba su herramienta, `kitsune_check_dart`**: una sola prueba la corre contra el código, el mapa de `interface/` y las listas de `kitsune.json`.

<!-- include kitsune_task_board:test/architecture/kitsune_architecture_test.dart -->
```dart
// **La Base de Kitsune, comprobada por su herramienta** (§8.4): todas sus
// reglas, contra el código de lib/, el mapa de interface/ y las listas de
// kitsune.json. Lo que no pasa sale escrito, regla por regla, con cada falta.
//
// Las demás pruebas de esta carpeta son las del proyecto: las que recomienda
// Kitsune para pantallas y las de su tecnología.
import 'package:kitsune_check_dart/kitsune_check_dart.dart';
import 'package:test/test.dart';

void main() {
  test('el proyecto sigue Kitsune Architecture', () {
    expect(runCommand(['.'], rules: baseRules, tool: 'kitsune_check_dart'), 0);
  });
}
```

Entre lo que comprueba hay una regla que en Jaspr importa más que en otras tecnologías: **cada import entra por el barril que le toca.** El compilador no la ve: importar un archivo de dentro de otro contenedor compila igual. Pero rompe la única puerta del contenedor, y en Jaspr el entorno tienta a romperla. Comprueba también que **los dominios no se conocen** (un data rule, una policy o un service use no nombra las reglas de otro, y el ejemplo no declara ningún *kernel*), que **una respuesta se resuelve con `.resolve()`**, que **un injection no tiene condiciones** y que **cada paquete de fuera se importa en la capa que declara** su lista `packages`.

**Las demás son del proyecto**, en `architecture_test.dart`: lo que recomienda Kitsune para pantallas y lo que pone Jaspr. **Una importa más que las demás, porque lo que vigila compila aunque esté mal: una pieza `@client` nunca llega a la generación.** Como todo compila en los dos entornos, el compilador no ve que el navegador instancie algo que lee el disco: fallaría al usarse. La prueba sigue **los nombres** que usa cada pieza `@client`, de archivo en archivo, y no puede llegar a ninguno que importe con `@Import.onServer`.

<!-- include kitsune_task_board:test/architecture/architecture_test.dart#names -->
```dart
test('una pieza @client, por los nombres que usa, nunca llega a una '
    'pieza de la generación (R14)', () {
  // Todo compila en los dos entornos; lo que separa los entornos es
  // quién instancia. Se siguen los nombres, no los imports.
  final declared = _declarations(files);
  final found = <String>[];
  for (final client in files.where(isClient)) {
    final seen = <String>{};
    final queue = [client.path];
    while (queue.isNotEmpty) {
      final path = queue.removeLast();
      if (!seen.add(path)) continue;
      final file = byPath[path]!;
      if (file.code.contains('@Import.onServer')) {
        found.add('${client.path} → $path');
      }
      final code = _withoutText(file.code);
      for (final m in RegExp(r'\b[A-Za-z_]\w*\b').allMatches(code)) {
        final at = declared[m[0]];
        if (at != null && at != path) queue.add(at);
      }
    }
  }
  _none(found);
});
```

**`_none` es `expect(…, isEmpty)` con la lista entera en el mensaje**: al enseñar una lista larga, la prueba solo escribe las 24 primeras, y una regla con cien faltas tiene que decirlas todas.

Las demás del proyecto:

- **`core/rules/` no conoce ningún framework ni el disco**, y de Jaspr solo `infra/` conoce algo: su anotación `@Import`.
- **La interfaz no lee la fuente**, y de `core/` solo nombra consumers, data rules y respuestas. Los injections son la excepción, porque instancian.
- **Una pieza `@client` no recibe un data rule.**
- **El dueño va en el nombre**, al final (`TasksViewProjectBoard`), y **una pieza de una pantalla solo la usa su pantalla**.
- **Solo una lógica lee un injection**, y un ayudante no nombra un consumer: una sola puerta a `core/` en la interfaz.
- **Un componente es independiente**: no importa lógicas, `core/`, injections, ayudantes ni los textos del proyecto, y sus piezas no llevan el nombre de un nivel.
- **Un componente asíncrono espera a una lógica**: no nombra consumers, injections ni `infra/`.
- **Una pieza se llama como su archivo** y **los estilos de una pieza cuelgan de su clase raíz**.

**Cada prueba se comprobó rompiendo el código a propósito**: una prueba de arquitectura que no puede fallar no prueba nada.

## 5.2 Las reglas y los servicios

**Las policies se prueban solas**: son funciones puras, sin nada que preparar.

**Los services de la generación se prueban con un tablero de prueba**, en una carpeta temporal: la fuente de verdad, sin dobles. Así se prueba también lo que el doble no podría: un YAML roto, un archivo que no está.

<!-- include kitsune_task_board:test/core/uses/services/board_services_use_test.dart#tasks -->
```dart
  group('TasksServiceUse', () {
    test('lee las tareas, numeradas desde 1', () async {
      write('web', '''
name: Web
tasks:
  - title: Portada
    status: done
  - title: Blog
    status: todo
''');
      final response = await TasksServiceUse().byProject('web');
      final tasks = (response as SuccessResponseRule<List<TasksDataRule>>).data;
      expect([for (final t in tasks) t.id], [1, 2]);
      expect(tasks.first.status, StatusTasksDataRule.done);
      expect(tasks.first.projectId, 'web');
    });

    test('un estado desconocido es una validación', () async {
      write(
        'web',
        'name: Web\ntasks:\n  - title: Portada\n    status: hecho\n',
      );
      final response = await TasksServiceUse().byProject('web');
      final failure = (response as FailureResponseRule).failure;
      expect(failure.key, KeyTasksDataRule.statusUnknown);
    });

    test('un proyecto que no existe no se encuentra', () async {
      final response = await TasksServiceUse().byProject('nada');
      expect(
        (response as FailureResponseRule).failure,
        isA<NotFoundFailuresResponseRule>(),
      );
    });

    test('un archivo que no es YAML es un fallo de infraestructura', () async {
      write('web', 'name: [sin cerrar\n');
      final response = await TasksServiceUse().byProject('web');
      expect(
        (response as FailureResponseRule).failure,
        isA<InfrastructureFailuresResponseRule>(),
      );
    });
  });
```

## 5.3 La lógica, con un doble

**La lógica solo conoce el consumer**, así que se prueba poniendo detrás un doble del service rule, que responde lo que se le diga. Así se prueban las dos salidas ante un fallo sin preparar un archivo para cada una:

<!-- include kitsune_task_board:test/interface/shared/logic/tasks_logic_shared_test.dart#double -->
```dart
/// Un doble del service rule de tareas: responde lo que se le diga, sin
/// archivos. La lógica no nota la diferencia, porque solo conoce el consumer
/// (R13).
class _TasksServiceDouble implements TasksServiceRule {
  _TasksServiceDouble(this.answer);

  final ResponseRule<List<TasksDataRule>> answer;

  @override
  Future<ResponseRule<List<TasksDataRule>>> byProject(String projectId) async =>
      answer;

  @override
  ResponseRule<ProgressTasksDataRule> progress(List<TasksDataRule> tasks) =>
      SuccessResponseRule(data: TasksPolicyRule.progress(tasks));
}

TasksLogicShared _logic(ResponseRule<List<TasksDataRule>> answer) =>
    TasksLogicShared(
      consumer: TasksConsumerRule(service: _TasksServiceDouble(answer)),
    );
```

## 5.4 Las páginas, generadas

`board_test.dart` genera la portada y la página de cada proyecto **con los datos de `data/projects/`**, como `jaspr build`, y comprueba que cada página enseña sus tareas y que cada enlace va a una página que existe.

## 5.5 Las capturas

Las capturas de este tutorial las hace un script, desde el sitio compilado: lo sirve y le pide a Chrome, sin ventana, una imagen de cada página. Si el sitio cambia, se vuelven a hacer, y el tutorial no se queda con una imagen vieja.

```sh
dart run tool/screenshots.dart
```

## 5.6 Qué hay al terminar

```sh
dart analyze --fatal-infos
dart test
```

Sin avisos, y todas las pruebas en verde. En el cierre: publicar el sitio y una lista para revisar el tuyo.
