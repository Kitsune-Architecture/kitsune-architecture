---
title: "Stage 7 · The tests"
version: "1.0"
spec: "2.1"
source_hash: d6d520a3d8a8ff9b7ee42d60a01aeb59dec4bca4782c298c32e3b7db58f17444
---
# Stage 7 · The tests

> **Base**: [test doubles](../../spec/08-testing.md#83-test-doubles) and [architecture tests](../../spec/08-testing.md#84-architecture-tests). **Norm**: [the architecture tests of the interface](../../implementations/flutter/kitsune-flutter.md#the-architecture-tests-of-the-interface).

**Goal**: that what was built does not break without anybody seeing it. Three kinds of tests: behaviour tests, with doubles; **architecture tests**, which watch the rules of Kitsune on every run; and the script that makes the screenshots of this tutorial.

```text
test/
├── architecture/      The rules of the Base and of Kitsune for Flutter
├── doubles/           The services in memory
├── core/ · interface/ · configs/   The tests of each piece, in the same tree as lib/
└── widget_test.dart   The whole app, with the doubles
screenshots/           The screenshot script
```

## The doubles: testing the interface without the database

**The injection is the only place that decides which service is used** ([stage 2](03-the-first-screen.md#connecting-the-pieces-the-injection)), so in a test it is enough to change the injection. The doubles in `test/doubles/` are services in memory that **use the same policies** as the real ones: the double does not invent rules.

<!-- include kitsune_task_flow:test/widget_test.dart#app -->
```dart
/// La app entera, con los dobles de los services en lugar de los reales: la
/// interfaz se prueba sin tocar la base de datos (§8.3).
Widget _app(ProjectsServiceDouble projects) => ProviderScope(
  overrides: [
    projectsInjectionProvider.overrideWithValue(
      ProjectsConsumerRule(service: projects),
    ),
    tasksInjectionProvider.overrideWithValue(
      TasksConsumerRule(service: TasksServiceDouble()),
    ),
  ],
  child: const App(),
);
```

With that, a test creates a repeated project and checks that the person reads *«Ya hay un proyecto con ese nombre.»* (*there is already a project with that name*), without touching Drift.

## The architecture tests

The rules of Kitsune can be checked by reading the code: **what each file imports, what each class is called, where it lives**. The tests in `test/architecture/` do it on every `flutter test`:

| Test | What it watches |
|---|---|
| `structure` | The hierarchy of containers and the barrels |
| `dependencies` | Who may import whom: layers, domains, policies, injections |
| `coordination` | The cases between domains, and that each one is declared |
| `responses` · `data_rules` · `names` | The universal response, the data rules and the names |
| `failures` | That the failure carries no sentences and that each code has its sentence in the interface |
| `interface` | That the interface does not build or modify data rules |
| `flutter` | The rules of Kitsune for Flutter: the owner in the name, the page as the only entrance, independent components |

**The list of exceptions can only shrink.** A project that adopts Kitsune with existing code starts with it full, each entry with the work that will solve it; a new fault makes the test fail, and so does an exception that no longer happens, so that it is deleted. The example starts with it empty:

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

  expect(
    found.difference(declared).toList()..sort(),
    isEmpty,
    reason:
        'Faltas NUEVAS de $rule: se corrigen en este trabajo, o, si no cabe en '
        'él, se declaran en exceptionsArchitecture con el trabajo que las '
        'resolverá.',
  );
  expect(
    declared.difference(found).toList()..sort(),
    isEmpty,
    reason:
        'Excepciones de $rule que ya no se dan: están corregidas. Bórralas de '
        'exceptionsArchitecture: la lista solo puede vaciarse.',
  );
}

/// Para las reglas que **nacen sin lista**: cualquier falta es un incumplimiento.
void expectNoFaultsArchitecture(String rule, Set<String> found) => expect(
  found.toList()..sort(),
  isEmpty,
  reason: 'Faltas de $rule: esta regla no admite excepciones.',
);
```

**Declaring is not exempting.** What the project decides —the atomic case of [stage 5](06-real-time-and-atomic.md#all-or-nothing-an-atomic-case-between-domains), a *shared kernel*, a coordinating consumer— goes in `pairs_architecture.dart`, with its reason, and does not have to shrink.

## The screenshots of this tutorial

The images of this tutorial **are not made by hand**: a test of the example makes them, mounting each screen with the doubles, painting it with the real fonts and saving the image with a manifest that says which version it comes from.

```bash
flutter test screenshots
```

Remaking them is one command, and a check of this repository requires the tutorial's ones to be, byte for byte, the example's at its tag.

## The CI

The example checks everything on each change, with Flutter pinned: the generated code up to date, the format, the analysis and the tests, the architecture ones included. **A rule that only lives in a document gets broken; one that lives in a test does not.**
