---
source_hash: 346e727d843165a5293de9fc78019db7eeaeff4a607c66642178b701f651dcf4
title: "Stage 5 · The tests"
version: "1.0"
spec: "3.0"
---
# Stage 5 · The tests

> **Base**: [the barrel and the tests](../../../spec/08-testing.md#82-the-barrel-and-the-tests), [the doubles](../../../spec/08-testing.md#83-test-doubles) and [the architecture tests](../../../spec/08-testing.md#84-architecture-tests). **Screens**: [the tests it recommends](../../../implementations/screens/kitsune-screens.md#12-the-tests-it-recommends), and [Jaspr's own](08-jaspr-and-dart.md#711-what-its-tests-watch).

**Goal**: what was built cannot be broken without something failing. At the end, `dart test` checks the architecture by reading the code, the business rules, the services with real files, the logic with a double and the generated pages.

```text
test/
├── architecture/      The architecture, reading the code without running it
├── core/              The policies, and the services with a test board
├── interface/         The logic of the tasks, with a double
└── board_test.dart    The pages, generated with the real data
```

**The tests live outside `lib/`, and Kitsune does not control them** ([§8.2](../../../spec/08-testing.md#82-the-barrel-and-the-tests)): they can import whatever they need. This example follows what is recommended: it goes in by the barrel of each layer, and from inside only in what it tests.

## 5.1 The architecture tests

**They read the files of `lib/` and their imports, without running anything**, and are of two kinds, as in any Kitsune project ([stage 7 of the Flutter tutorial](../../flutter/kitsune-task-flow/08-the-tests.md#72-the-architecture-tests)).

**The Base is checked by its tool, `kitsune_check_dart`**: a single test runs it against the code, the map of `interface/` and the lists of `kitsune.json`.

<!-- include kitsune_task_board:test/architecture/kitsune_architecture_test.dart -->
```dart
// **The Base of Kitsune, checked by its tool** (§8.4): all its rules, against
// the code of lib/, the map of interface/ and the lists of kitsune.json. What
// does not pass comes out written, rule by rule, with each fault.
//
// The other tests of this folder are the project's: the ones Kitsune for
// screens recommends and the ones of its technology.
import 'package:kitsune_check_dart/kitsune_check_dart.dart';
import 'package:test/test.dart';

void main() {
  test('the project follows Kitsune Architecture', () {
    expect(runCommand(['.'], rules: baseRules, tool: 'kitsune_check_dart'), 0);
  });
}
```

Among what it checks there is a rule that matters more in Jaspr than in other technologies: **each import goes in by the barrel it should.** The compiler does not see it: importing a file from inside another container compiles all the same. But it breaks the only door of the container, and in Jaspr the environment tempts you to break it. It also checks that **the domains do not know each other** (a data rule, a policy or a service use does not name the rules of another, and the example declares no *kernel*), that **a response is resolved with `.resolve()`**, that **an injection has no conditions** and that **each outside package is imported in the layer its** `packages` **list declares**.

**The rest belong to the project**, in `architecture_test.dart`: what Kitsune for screens recommends and what Jaspr adds. **One matters more than the rest, because what it watches compiles even if it is wrong: a `@client` piece never reaches the generation.** Since everything compiles in both environments, the compiler does not see the browser instantiating something that reads the disk: it would fail when used. The test follows **the names** each `@client` piece uses, from file to file, and it cannot reach any that imports with `@Import.onServer`.

<!-- include kitsune_task_board:test/architecture/architecture_test.dart#names -->
```dart
test('a @client piece, by the names it uses, never reaches a '
    'piece of the generation (R14)', () {
  // Everything compiles in the two environments; what separates the
  // environments is who instantiates. The names are followed, not the
  // imports.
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

**`_none` is `expect(…, isEmpty)` with the whole list in the message**: when it shows a long list, the test only writes the first 24, and a rule with a hundred faults has to say them all.

The rest of the project's:

- **`core/rules/` knows no framework and no disk**, and of Jaspr only `infra/` knows something: its `@Import` annotation.
- **The interface does not read the source**, and of `core/` it only names consumers, data rules and responses. The injections are the exception, because they instantiate.
- **A `@client` piece does not get a data rule.**
- **The owner goes in the name**, at the end (`TasksViewProjectBoard`), and **a piece of a screen is used only by its screen**.
- **Only a logic reads an injection**, and a helper names no consumer: a single door to `core/` in the interface.
- **A component is independent**: it imports no logics, `core/`, injections, helpers, or texts of the project, and its pieces do not carry the name of a level.
- **An asynchronous component waits for a logic**: it names no consumers, injections or `infra/`.
- **A piece is called like its file** and **the styles of a piece hang from its root class**.

**Each test was checked by breaking the code on purpose**: an architecture test that cannot fail tests nothing.

## 5.2 The rules and the services

**The policies are tested alone**: they are pure functions, with nothing to prepare.

**The services of generation are tested with a test board**, in a temporary folder: the source of truth, with no doubles. That way what the double could not test is tested too: a broken YAML, a missing file.

<!-- include kitsune_task_board:test/core/uses/services/board_services_use_test.dart#tasks -->
```dart
  group('TasksServiceUse', () {
    test('reads the tasks, numbered from 1', () async {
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

    test('an unknown status is a validation', () async {
      write(
        'web',
        'name: Web\ntasks:\n  - title: Portada\n    status: hecho\n',
      );
      final response = await TasksServiceUse().byProject('web');
      final failure = (response as FailureResponseRule).failure;
      expect(failure.key, KeyTasksDataRule.statusUnknown);
    });

    test('a project that does not exist is not found', () async {
      final response = await TasksServiceUse().byProject('nada');
      expect(
        (response as FailureResponseRule).failure,
        isA<NotFoundFailuresResponseRule>(),
      );
    });

    test('a file that is not YAML is an infrastructure failure', () async {
      write('web', 'name: [sin cerrar\n');
      final response = await TasksServiceUse().byProject('web');
      expect(
        (response as FailureResponseRule).failure,
        isA<InfrastructureFailuresResponseRule>(),
      );
    });
  });
```

## 5.3 The logic, with a double

**The logic only knows the consumer**, so it is tested by putting behind it a double of the service rule, which answers whatever it is told. That way both ways out on a failure are tested without preparing a file for each:

<!-- include kitsune_task_board:test/interface/shared/logic/tasks_logic_shared_test.dart#double -->
```dart
/// A double of the service rule of tasks: it answers what it is told, without
/// files. The logic does not notice the difference, because it only knows the
/// consumer (R13).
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

## 5.4 The pages, generated

`board_test.dart` generates the home page and the page of each project **with the data of `data/projects/`**, like `jaspr build`, and checks that each page shows its tasks and that each link goes to a page that exists.

## 5.5 The screenshots

The screenshots of this tutorial are made by a script, from the built site: it serves it and asks Chrome, with no window, for an image of each page. If the site changes, they are made again, and the tutorial does not keep an old image.

```sh
dart run tool/screenshots.dart
```

## 5.6 What there is at the end

```sh
dart analyze --fatal-infos
dart test
```

No warnings, and every test green. In the closing: publishing the site and a list to review yours.
