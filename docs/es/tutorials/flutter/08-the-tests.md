---
title: "Etapa 7 · Las pruebas"
version: "1.0"
spec: "2.1"
---
# Etapa 7 · Las pruebas

> **Base**: [dobles de prueba](../../spec/08-testing.md#83-dobles-de-prueba) y [pruebas de arquitectura](../../spec/08-testing.md#84-pruebas-de-arquitectura). **Norma**: [las pruebas de arquitectura de la interfaz](../../implementations/flutter/kitsune-flutter.md#las-pruebas-de-arquitectura-de-la-interfaz).

**Objetivo**: que lo construido no se rompa sin que nadie lo vea. Tres clases de pruebas: las de comportamiento, con dobles; **las de arquitectura**, que vigilan las reglas de Kitsune en cada pasada; y el script que hace las capturas de este tutorial.

```text
test/
├── architecture/      Las reglas de la Base y de Kitsune para Flutter
├── doubles/           Los services en memoria
├── core/ · interface/ · configs/   Las pruebas de cada pieza, en el mismo árbol que lib/
└── widget_test.dart   La app entera, con los dobles
screenshots/           El script de las capturas
```

## Los dobles: probar la interfaz sin la base de datos

**El injection es el único sitio que decide qué service se usa** ([etapa 2](03-the-first-screen.md#conectar-las-piezas-el-injection)), así que en una prueba basta con cambiar el injection. Los dobles de `test/doubles/` son services en memoria que **usan las mismas policies** que los reales: el doble no se inventa reglas.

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

Con eso, una prueba crea un proyecto repetido y comprueba que la persona lee *«Ya hay un proyecto con ese nombre.»*, sin tocar Drift.

## Las pruebas de arquitectura

Las reglas de Kitsune se pueden comprobar leyendo el código: **qué importa cada archivo, cómo se llama cada clase, dónde vive**. Las pruebas de `test/architecture/` lo hacen en cada `flutter test`:

| Prueba | Qué vigila |
|---|---|
| `structure` | La jerarquía de contenedores y los barriles |
| `dependencies` | Quién puede importar a quién: capas, dominios, policies, injections |
| `coordination` | Los casos entre dominios, y que cada uno esté declarado |
| `responses` · `data_rules` · `names` | La respuesta universal, los data rules y los nombres |
| `failures` | Que el fallo no lleve frases y que cada código tenga su frase en la interfaz |
| `interface` | Que la interfaz no construya ni modifique data rules |
| `flutter` | Las reglas de Kitsune para Flutter: el dueño en el nombre, la página como única entrada, los componentes independientes |

**La lista de excepciones solo puede vaciarse.** Un proyecto que adopta Kitsune con código previo nace con ella llena, cada entrada con el trabajo que la resolverá; una falta nueva hace fallar la prueba, y una excepción que ya no se da, también, para que se borre. El ejemplo nace con ella vacía:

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

**Declarar no es exceptuar.** Lo que el proyecto decide —el caso atómico de la [etapa 5](06-real-time-and-atomic.md#todo-o-nada-un-caso-atómico-entre-dominios), un *shared kernel*, un consumer coordinador— va en `pairs_architecture.dart`, con su porqué, y no tiene que vaciarse.

## Las capturas de este tutorial

Las imágenes de este tutorial **no se hacen a mano**: las genera una prueba del ejemplo, que monta cada pantalla con los dobles, la pinta con las fuentes reales y guarda la imagen con un manifiesto que dice de qué versión sale.

```bash
flutter test screenshots
```

Rehacerlas es un comando, y una comprobación de este repositorio exige que las del tutorial sean, byte a byte, las del ejemplo en su etiqueta.

## La CI

El ejemplo lo comprueba todo en cada cambio, con Flutter fijado: el código generado al día, el formato, el análisis y las pruebas, las de arquitectura incluidas. **Una regla que solo vive en un documento se incumple; una que vive en una prueba, no.**
