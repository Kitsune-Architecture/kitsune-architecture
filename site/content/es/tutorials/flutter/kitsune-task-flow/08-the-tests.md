---
title: "Etapa 7 · Las pruebas"
version: "1.0"
spec: "3.0"
---
# Etapa 7 · Las pruebas

> **Base**: [dobles de prueba](../../../spec/08-testing.md#83-dobles-de-prueba) y [pruebas de arquitectura](../../../spec/08-testing.md#84-pruebas-de-arquitectura) y [el mapa de `interface/`](../../../spec/08-testing.md#85-el-mapa-de-interface). **Pantallas**: [las pruebas que recomienda](../../../implementations/screens/kitsune-screens.md#12-las-pruebas-que-recomienda).

**Objetivo**: que lo construido no se rompa sin que nadie lo vea. Tres clases de pruebas: las de comportamiento, con dobles; **las de arquitectura**, que vigilan las reglas de Kitsune en cada pasada; y el script que hace las capturas de este tutorial.

```text
test/
├── architecture/      Las reglas de la Base y de Kitsune para pantallas
├── doubles/           Los services en memoria
├── core/ · interface/ · configs/   Las pruebas de cada pieza, en el mismo árbol que lib/
└── widget_test.dart   La app entera, con los dobles
screenshots/           El script de las capturas
```

## 7.1 Los dobles: probar la interfaz sin la base de datos

**El injection es el único sitio que decide qué service se usa** ([etapa 2](03-the-first-screen.md#21-conectar-las-piezas-el-injection)), así que en una prueba basta con cambiar el injection. Los dobles de `test/doubles/` son services en memoria que **usan las mismas policies** que los reales: el doble no se inventa reglas.

<!-- include kitsune_task_flow:test/widget_test.dart#app -->
```dart
/// La app entera, con los dobles de los services en lugar de los reales: la
/// interfaz se prueba sin tocar la base de datos (§8.3).
Widget _app(
  ProjectsServiceDouble projects, {
  List<TasksDataRule> withTasks = const [],
  bool backupsFail = false,
}) {
  final tasks = TasksServiceDouble(withTasks);
  final backups = BackupsServiceDouble(fails: backupsFail);
  return ProviderScope(
    overrides: [
      projectsInjectionProvider.overrideWithValue(
        ProjectsConsumerRule(service: projects),
      ),
      openingProjectsInjectionProvider.overrideWithValue(
        OpeningProjectsConsumerRule(projects: projects, backups: backups),
      ),
      removalProjectsInjectionProvider.overrideWithValue(
        RemovalProjectsConsumerRule(projects: projects, backups: backups),
      ),
      tasksInjectionProvider.overrideWithValue(
        TasksConsumerRule(service: tasks),
      ),
      finishingTasksInjectionProvider.overrideWithValue(
        FinishingTasksConsumerRule(tasks: tasks, backups: backups),
      ),
    ],
    child: const AppInterface(),
  );
}
```

Con eso, una prueba crea un proyecto repetido y comprueba que la persona lee *«Ya hay un proyecto con ese nombre.»*, sin tocar Drift.

**Los coordinadores se prueban al revés, con los services reales**: una base de datos de verdad y una carpeta temporal. Lo que importa de ellos es qué queda hecho cuando un paso falla, y un doble no lo sabe. La prueba **provoca el fallo** (la base rechaza una escritura, o la carpeta de las copias no se puede crear) y mira qué filas y qué archivos quedaron.

## 7.2 Las pruebas de arquitectura

Las reglas de Kitsune se pueden comprobar leyendo el código: **qué importa cada archivo, cómo se llama cada clase, dónde vive**. Las pruebas de `test/architecture/` lo hacen en cada `flutter test`, y son de dos clases.

**La Base la comprueba su herramienta, `kitsune_check_dart`.** Un proyecto no escribe esas pruebas: la herramienta las trae todas y las corre contra el código de `lib/`, el mapa de `interface/` y las listas de `kitsune.json`. En el ejemplo es una sola prueba:

<!-- include kitsune_task_flow:test/architecture/kitsune_architecture_test.dart -->
```dart
// **La Base de Kitsune, comprobada por su herramienta** (§8.4): todas sus
// reglas, contra el código de lib/, el mapa de interface/ y las listas de
// kitsune.json. Lo que no pasa sale escrito, regla por regla, con cada falta.
//
// Las demás pruebas de esta carpeta son las del proyecto: las que recomienda
// Kitsune para pantallas y las de su tecnología.
import 'package:kitsune_check_dart/kitsune_check_dart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the project follows Kitsune Architecture', () {
    expect(runCommand(['.'], rules: baseRules, tool: 'kitsune_check_dart'), 0);
  });
}
```

Comprueba **la forma fija y los contenedores, y que cada import entre por el barril que le toca**; **quién puede importar a quién**: capas, dominios, policies, injections; **los casos entre dominios**, y que cada uno esté declarado; **la respuesta universal, los data rules y los nombres** por su posición; y **la capa de cada paquete de fuera**. Y comprueba `interface/` **contra su mapa**: cada contenedor en su sitio, con lo que el mapa dice que contiene.

**El mapa no se cambia para que pasen.** El mapa es la forma del proyecto: si una prueba falla, se arregla el código. Cambiar el mapa es cambiar la forma, y eso se decide aparte.

**Las demás son del proyecto**: las que recomienda Kitsune para pantallas y lo que pone Flutter.

| Prueba | Qué vigila |
|---|---|
| `flutter` | Lo que recomienda Kitsune para pantallas y lo que pone Flutter: el dueño en el nombre, la página como única entrada, los componentes independientes |
| `injections` | Que solo una lógica lea un injection |
| `failures` | Que cada código de un dominio tenga su camino hasta una frase en la interfaz |
| `interface` | Que la interfaz no construya ni transforme los data rules |
| `file_readers` | Que `interface/` enseñe un archivo del disco solo en un archivo declarado |

**Las excepciones solo pueden vaciarse.** Un proyecto que adopta Kitsune con código previo nace con faltas: cada una se declara con el trabajo que la resolverá. Una falta nueva hace fallar la prueba, y una excepción que ya no se da, también, para que se borre. **Las de la Base van en la lista `exceptions` de `kitsune.json`; las de las pruebas del proyecto, en `test/architecture/exceptions_architecture.dart`.** El ejemplo nace con las dos vacías:

<!-- include kitsune_task_flow:test/architecture/exceptions_architecture.dart -->
```dart
import 'package:flutter_test/flutter_test.dart';

/// **Los incumplimientos conocidos** de las reglas de arquitectura (§8.4).
///
/// Cada entrada es `'<regla> · <archivo> · <qué>'`, **con el trabajo que la
/// resolverá escrito al lado**, en un comentario. Un proyecto que adopta
/// Kitsune con código previo nace con esta lista llena; **solo puede
/// vaciarse**: una falta nueva hace fallar la prueba, y una excepción que ya no
/// se cumple, también, para que se borre.
///
/// El ejemplo nace con ella vacía: no tiene nada que declarar.
const Set<String> exceptionsArchitecture = {};

/// Compara lo que encontró una regla con lo que la lista declara para ella.
void expectRuleArchitecture(String rule, Set<String> found) {
  final declared = {
    for (final entry in exceptionsArchitecture)
      if (entry.startsWith('$rule · ')) entry,
  };

  final fresh = found.difference(declared).toList()..sort();
  expect(
    fresh,
    isEmpty,
    reason: listedArchitecture(
      fresh,
      'NEW faults of $rule: they are fixed in this work, or, if they do not '
      'fit in it, declared in exceptionsArchitecture with the work that will '
      'solve them.',
    ),
  );
  final gone = declared.difference(found).toList()..sort();
  expect(
    gone,
    isEmpty,
    reason: listedArchitecture(
      gone,
      'Exceptions of $rule that no longer hold: they are fixed. Delete them from '
      'exceptionsArchitecture: the list can only be emptied.',
    ),
  );
}

/// Para las reglas que **nacen sin lista**: cualquier falta es un incumplimiento.
void expectNoFaultsArchitecture(String rule, Set<String> found) =>
    expectNoneArchitecture(
      found,
      'Faults of $rule: this rule accepts no exceptions.',
    );

/// **Que [found] esté vacío**, y si no, el [message] con la lista entera.
void expectNoneArchitecture(Iterable<String> found, String message) {
  final list = found.toList()..sort();
  expect(list, isEmpty, reason: listedArchitecture(list, message));
}

/// **El mensaje, con la lista entera**: al enseñar lo que encontró, la prueba
/// solo escribe los 24 primeros de una lista larga, y el resto se ve como
/// `...`. En el mensaje van todos, con cuántos son.
String listedArchitecture(List<String> found, String message) =>
    '$message\n${found.length} in total:\n${found.join('\n')}';
```

**Declarar no es exceptuar.** Lo que el proyecto decide (el caso atómico, los consumers coordinadores y los comprobantes de la [etapa 5](06-real-time-and-atomic.md), un *shared kernel*) va en su lista de `kitsune.json` (`atomic`, `coordinators`, `proofs`, `kernel`), con su porqué, y no tiene que vaciarse.

## 7.3 Las capturas de este tutorial

Las imágenes de este tutorial **no se hacen a mano**: las genera una prueba del ejemplo, que monta cada pantalla con los dobles, la pinta con las fuentes reales y guarda la imagen con un manifiesto que dice de qué versión sale.

```bash
flutter test screenshots
```

Rehacerlas es un comando, y una comprobación de este repositorio exige que las del tutorial sean, byte a byte, las del ejemplo en su etiqueta.

## 7.4 La CI

El ejemplo lo comprueba todo en cada cambio, con Flutter fijado: el código generado al día, el formato, el análisis y las pruebas, las de arquitectura incluidas. **Una regla que solo vive en un documento se incumple; una que vive en una prueba, no.**
