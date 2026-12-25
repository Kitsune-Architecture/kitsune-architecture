---
source_hash: 0a9c09b71976d6b284fd67179319c19e5e15485c38ea73747802d23b40f5ab1a
title: "Stage 7 · The tests"
version: "1.0"
spec: "3.0"
---
# Stage 7 · The tests

> **Base**: [test doubles](../../../spec/08-testing.md#83-test-doubles), [architecture tests](../../../spec/08-testing.md#84-architecture-tests) and [the map of `interface/`](../../../spec/08-testing.md#85-the-map-of-interface). **Screens**: [the tests it recommends](../../../implementations/screens/kitsune-screens.md#12-the-tests-it-recommends).

**Goal**: that what was built does not break without anybody seeing it. Three kinds of tests: behaviour tests, with doubles; **architecture tests**, which watch the rules of Kitsune on every run; and the script that makes the screenshots of this tutorial.

```text
test/
├── architecture/      The rules of the Base and of Kitsune for screens
├── doubles/           The services in memory
├── core/ · interface/ · configs/   The tests of each piece, in the same tree as lib/
└── widget_test.dart   The whole app, with the doubles
screenshots/           The screenshot script
```

## 7.1 The doubles: testing the interface without the database

**The injection is the only place that decides which service is used** ([stage 2](03-the-first-screen.md#21-connecting-the-pieces-the-injection)), so in a test it is enough to change the injection. The doubles in `test/doubles/` are services in memory that **use the same policies** as the real ones: the double does not invent rules.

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

With that, a test creates a repeated project and checks that the person reads *«Ya hay un proyecto con ese nombre.»* (*there is already a project with that name*), without touching Drift.

**The coordinators are tested the other way around, with the real services**: a real database and a temporary folder. What matters about them is what is left done when a step fails, and a double does not know that. The test **causes the failure** (the database rejects a write, or the folder of the backups cannot be created) and looks at which rows and which files were left.

## 7.2 The architecture tests

The rules of Kitsune can be checked by reading the code: **what each file imports, what each class is called, where it lives**. The tests in `test/architecture/` do it on every `flutter test`, and are of two kinds.

**The Base is checked by its tool, `kitsune_check_dart`.** A project does not write those tests: the tool brings them all and runs them against the code of `lib/`, the map of `interface/` and the lists of `kitsune.json`. In the example it is a single test:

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
  test('el proyecto sigue Kitsune Architecture', () {
    expect(runCommand(['.'], rules: baseRules, tool: 'kitsune_check_dart'), 0);
  });
}
```

It checks **the fixed form and the containers, and that each import goes in by the barrel it should**; **who can import whom**: layers, domains, policies, injections; **the cases between domains**, and that each one is declared; **the universal response, the data rules and the names** by their position; and **the layer of each outside package**. And it checks `interface/` **against its map**: each container in its place, with what the map says it holds.

**The map is not changed to make them pass.** The map is the form of the project: if a test fails, the code is fixed. Changing the map is changing the form, and that is decided separately.

**The rest belong to the project**: those Kitsune for screens recommends and what Flutter adds.

| Test | What it watches |
|---|---|
| `flutter` | What Kitsune for screens recommends and what Flutter adds: the owner in the name, the page as the only entrance, the independent components |
| `injections` | That only a logic reads an injection |
| `failures` | That each code of a domain has its path to a sentence in the interface |
| `interface` | That the interface does not build or transform the data rules |
| `file_readers` | That `interface/` shows a file from the disk only in a declared file |

**The exceptions can only be emptied.** A project that adopts Kitsune with previous code is born with faults: each one is declared with the work that will solve it. A new fault makes the test fail, and so does an exception that no longer occurs, so that it is deleted. **Those of the Base go in the `exceptions` list of `kitsune.json`; those of the project's tests, in `test/architecture/exceptions_architecture.dart`.** The example is born with both empty:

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
      'Faltas NUEVAS de $rule: se corrigen en este trabajo, o, si no cabe en '
      'él, se declaran en exceptionsArchitecture con el trabajo que las '
      'resolverá.',
    ),
  );
  final gone = declared.difference(found).toList()..sort();
  expect(
    gone,
    isEmpty,
    reason: listedArchitecture(
      gone,
      'Excepciones de $rule que ya no se dan: están corregidas. Bórralas de '
      'exceptionsArchitecture: la lista solo puede vaciarse.',
    ),
  );
}

/// Para las reglas que **nacen sin lista**: cualquier falta es un incumplimiento.
void expectNoFaultsArchitecture(String rule, Set<String> found) =>
    expectNoneArchitecture(
      found,
      'Faltas de $rule: esta regla no admite excepciones.',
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
    '$message\n${found.length} en total:\n${found.join('\n')}';
```

**Declaring is not exempting.** What the project decides (the atomic case, the coordinating consumers and the receipts of [stage 5](06-real-time-and-atomic.md), a *shared kernel*) goes in its list of `kitsune.json` (`atomic`, `coordinators`, `proofs`, `kernel`), with its reason, and does not have to be emptied.

## 7.3 The screenshots of this tutorial

The images of this tutorial **are not made by hand**: a test of the example makes them, mounting each screen with the doubles, painting it with the real fonts and saving the image with a manifest that says which version it comes from.

```bash
flutter test screenshots
```

Remaking them is one command, and a check of this repository requires the tutorial's ones to be, byte for byte, the example's at its tag.

## 7.4 The CI

The example checks everything on each change, with Flutter pinned: the generated code up to date, the format, the analysis and the tests, the architecture ones included. **A rule that only lives in a document gets broken; one that lives in a test does not.**
