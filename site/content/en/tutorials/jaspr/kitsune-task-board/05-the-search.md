---
source_hash: e4000ac6430dd309bf18b5f11869f6e8ad216a06289a7481b5105bcacec0ac81
title: "Stage 4 · The search"
version: "1.0"
spec: "3.0"
---
# Stage 4 · The search

> **Base**: [the barrels](../../../spec/03-containers.md#33-barrel-files-the-exposure-rule) and [real time](../../../spec/05-data-flow.md#56-real-time). **Screens**: [the two environments](08-jaspr-and-dart.md#71-the-two-environments), [where the state lives](08-jaspr-and-dart.md#732-where-the-state-lives) and [the content](08-jaspr-and-dart.md#77-the-content).

**Goal**: a search, at the top of every page, that finds tasks of every project while you type. At the end, the built site has an index, `board.json`, and the browser asks for it and searches in it **through `core/`, like any other source**.

The search crosses both environments: **the index is written while generating and read in the browser**. That is why it is the stage that teaches the most about Kitsune in Jaspr.

## 4.1 While generating: writing what is not a page

`jaspr build` generates pages. **The index is not a page**, and Jaspr has no step to write other files. It is written by a tool run afterwards, `tool/after_build.dart`, which only starts:

<!-- include kitsune_task_board:tool/after_build.dart -->
```dart
/// Se corre después de `jaspr build`, desde la raíz del paquete:
///
///     dart run tool/after_build.dart
///     dart run -DBOARD_BASE=/ruta/ tool/after_build.dart
///
/// Escribe en `build/jaspr` el índice de búsqueda. Solo arranca: los
/// proyectos se leen y el índice se escribe por `core/`, con las lógicas de
/// la interfaz. `BOARD_BASE` es la ruta bajo la que se sirve el sitio: la
/// misma definición de compilación que se le da a `jaspr build`.
library;

import 'package:kitsune_task_board/interface/interface.dart';

Future<void> main() async {
  final board = await BoardLogicShared.load();
  await BuildLogicShared().writeIndex(board);
  print('Escrito el índice de búsqueda en build/jaspr.');
}
```

**Writing to the disk also goes through `core/`**, even if it is the site's own. What decides whether something goes through `core/` is not whether it is ours, but where it comes from or where it goes: the disk is an external resource. So the work is split as always:

- **The interface builds what is handed over**, because the shape of an output is its own. One entry per task, with short keys so it weighs little:

<!-- include kitsune_task_board:lib/interface/shared/outputs/index/index_output_shared.dart -->
```dart
import 'dart:convert';

import 'package:kitsune_task_board/core/core.dart';
import 'package:kitsune_task_board/interface/shared/helpers/helpers_shared.dart';
import 'package:kitsune_task_board/interface/shared/logic/logic_shared.dart';

/// **La forma del índice de búsqueda** (`board.json`): una entrada por
/// tarea, con claves cortas. Vive en la interfaz porque es una forma de
/// entregar los datos (R37); el data rule no sabe de ella.
abstract final class IndexOutputShared {
  /// El índice de [board], con las [tasks] de cada proyecto por su id.
  static String of(
    BoardLogicShared board,
    Map<String, List<TasksDataRule>> tasks,
  ) => jsonEncode([
    for (final p in board.projects)
      for (final t in tasks[p.id] ?? const <TasksDataRule>[])
        {'p': p.name, 't': t.title, 'u': board.url(projectRoute(p.id))},
  ]);
}
```

- **A logic coordinates**: it asks for the tasks of each project, builds the index and gives it to a consumer to write it. On a failure it decides, as when generating the pages: a project with a notice has no tasks to search, and any other failure stops.

<!-- include kitsune_task_board:lib/interface/shared/logic/build/build_logic_shared.dart -->
```dart
import 'package:kitsune_task_board/configs/configs.dart';
import 'package:kitsune_task_board/core/core.dart';
import 'package:kitsune_task_board/interface/shared/helpers/helpers_shared.dart';
import 'package:kitsune_task_board/interface/shared/injections/injections_shared.dart';
import 'package:kitsune_task_board/interface/shared/logic/board/board_logic_shared.dart';
import 'package:kitsune_task_board/interface/shared/outputs/outputs_shared.dart';

/// Lo que la generación escribe en el sitio además de sus páginas: el índice
/// de búsqueda. Lo arma la interfaz, porque **la forma de la salida es
/// suya** (R37), y lo escribe un consumer (Jaspr y Dart, *El
/// contenido*). Cualquier fallo para la compilación (R30).
final class BuildLogicShared {
  BuildLogicShared({TasksConsumerRule? tasks, BuildConsumerRule? build})
    : _tasks = tasks ?? tasksInjectionShared(),
      _build = build ?? buildInjectionShared();

  final TasksConsumerRule _tasks;
  final BuildConsumerRule _build;

  /// Escribe el índice de búsqueda de [board].
  Future<void> writeIndex(BoardLogicShared board) async {
    final tasks = <String, List<TasksDataRule>>{};
    for (final p in board.projects) {
      tasks[p.id] = (await _tasks.byProject(p.id)).resolve(
        onSuccess: (t, _) => t,
        // Un proyecto con un aviso no tiene tareas que buscar.
        onFailure: (failure) => switch (failure) {
          ValidationFailuresResponseRule() => const [],
          _ => _stop(failure),
        },
      );
    }
    final text = IndexOutputShared.of(board, tasks);
    (await _build.write(AppConstantConfig.indexFile, text)).resolve(
      onSuccess: (_, _) {},
      onFailure: (failure) => switch (failure) {
        NotFoundFailuresResponseRule() => throw StateError(
          'No hay sitio compilado: corre `jaspr build` antes.',
        ),
        _ => _stop(failure),
      },
    );
  }

  static Never _stop(FailuresResponseRule failure) => throw StateError(
    'No se pudo escribir el índice: ${failureText(failure)}',
  );
}
```

- **A consumer of `build` writes it**, and its `infra/` belongs to generation, like the YAML one. Only text travels towards the source.

## 4.2 In the browser: reading through `core/`

**A component that needs a file of the site does not ask for it itself.** It asks its logic, and the logic asks a consumer, like any screen. The way is that of stage 1, with another `infra/`:

```text
search (@client) → logic → injection → consumer → service → infra (fetch) → origin → adapter → data rule
```

**The `infra/` belongs to the browser**: it asks for the file over the network. It uses `universal_web`, which also compiles while generating, so it needs no `@Import`.

<!-- include kitsune_task_board:lib/core/infra/http/site/site_http_infra.dart -->
```dart
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// Los archivos que sirve el sitio, pedidos por la red.
///
/// Es del navegador: usa `fetch`. Al generar no hay navegador con el que
/// pedir, y nadie la llama.
final class SiteHttpInfra {
  SiteHttpInfra._();

  /// La única instancia.
  static final SiteHttpInfra instance = SiteHttpInfra._();

  /// El texto del archivo en [url]. Lanza si la respuesta no es un 2xx: el
  /// service use lo convierte en un fallo (R29).
  Future<String> text(String url) async {
    final response = await web.window.fetch(url.toJS).toDart;
    if (!response.ok) {
      throw StateError('$url respondió ${response.status}');
    }
    return (await response.text().toDart).toDart;
  }
}
```

The service use is the error boundary, like the tasks one. **Searching is a pure business rule** (without uppercase or accents, each word has to be there, the title counts more than the project), so it lives in a policy and the service calls it:

<!-- include kitsune_task_board:lib/core/uses/services/search/search_service_use.dart -->
```dart
import 'package:kitsune_task_board/configs/configs.dart';
import 'package:kitsune_task_board/core/infra/infra_core.dart';
import 'package:kitsune_task_board/core/rules/rules_core.dart';
import 'package:kitsune_task_board/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_board/core/uses/origins/origins_uses.dart';

/// Pide el índice de búsqueda que sirve el sitio, desde el navegador, y lo
/// busca con su policy (R42). Es la frontera de error (§5.3).
class SearchServiceUse implements SearchServiceRule {
  final SiteHttpInfra _http = SiteHttpInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<List<SearchDataRule>>> index(String base) async {
    try {
      final origin = SearchOriginUse.fromJson(
        await _http.text('$base${AppConstantConfig.indexFile}'),
      );
      return SuccessResponseRule(data: SearchAdapterUse.toDataRules(origin));
    } on Object catch (error, stack) {
      _log.error('search', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }

  @override
  ResponseRule<List<SearchDataRule>> find({
    required List<SearchDataRule> index,
    required String query,
  }) {
    try {
      return SuccessResponseRule(data: SearchPolicyRule.find(index, query));
    } on Object catch (error, stack) {
      _log.error('search', error, stack);
      return const FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(),
      );
    }
  }
}
```

## 4.3 The injection of the browser

<!-- include kitsune_task_board:lib/interface/shared/injections/search/search_injection_shared.dart -->
```dart
import 'package:kitsune_task_board/core/core.dart';

/// El índice de búsqueda que sirve el sitio. Instancia y compone, nada más
/// (R27). Es del navegador, así que solo instancia piezas que sirven en el
/// navegador (Jaspr y Dart, *Los dos entornos*).
SearchConsumerRule searchInjectionShared() =>
    SearchConsumerRule(service: SearchServiceUse());
```

**It imports `core/core.dart`, like everyone**, even though `core.dart` also has what reads the disk. This works because of what stage 0 showed:

- **Everything compiles in both environments.** What reads the disk imports `dart:io` with `@Import.onServer`, and in the browser it is a stand-in.
- **What separates the environments is who instantiates.** This injection belongs to the browser, so it only instantiates pieces that work in the browser: `SearchServiceUse`, with its network `infra/`. **Naming `TasksServiceUse` here would compile**, and fail when used. That is why a test watches it: from each `@client` piece, following the names it uses, nothing that imports with `@Import.onServer` is reached (stage 5).

**The barrel rule has no exception by environment.** Going in by `core/uses/services/search/search_service_use.dart` to avoid touching `core.dart` would be shorter. But it would skip the door of `core/`, and the Base does not allow it.

## 4.4 The logic: the state that crosses

The search keeps two things: **the loaded index**, so as not to ask for it at every letter, and **what it found last time**. The first coordinates a consumer, and the second is read by the box and its list. It is state that crosses, so **it lives in a logic**, with `jaspr_riverpod`:

<!-- include kitsune_task_board:lib/interface/layouts/board/logic/search/search_logic_board.dart#logic -->
```dart
/// La búsqueda del tablero, en el navegador. La primera vez que se usa le
/// pide el índice a su consumer, y después le pregunta qué encuentra cada
/// búsqueda: **guarda el estado y no decide nada** (§4.4). Es el punto de
/// entrada de la búsqueda (§5.11).
class SearchLogicBoard extends Notifier<StateSearchBoard> {
  @override
  StateSearchBoard build() => (failed: false, found: const []);

  final SearchConsumerRule _search = searchInjectionShared();
  List<SearchDataRule> _index = const [];
  Future<void>? _loading;

  /// Carga el índice una vez, del sitio servido bajo [base].
  Future<void> load(String base) => _loading ??= () async {
    (await _search.index(base))
        .resolve(onSuccess: (index, _) => _index = index, onFailure: _failed);
  }();

  /// Pregunta qué encuentra [query] en el índice cargado, en el acto (§5.6).
  void search(String query) {
    if (state.failed) return;
    _search
        .find(index: _index, query: query)
        .resolve(
          onSuccess: (found, _) => state = (failed: false, found: found),
          onFailure: _failed,
        );
  }

  /// Por su tipo (R30): falle lo que falle, la búsqueda dice que no puede
  /// buscar, en vez de decir que no hay nada.
  void _failed(FailuresResponseRule failure) => switch (failure) {
    InfrastructureFailuresResponseRule() ||
    NotFoundFailuresResponseRule() ||
    ValidationFailuresResponseRule() ||
    ConflictFailuresResponseRule() ||
    UnauthorizedFailuresResponseRule() => state = (
      failed: true,
      found: const [],
    ),
  };
}

/// Escrito a mano: el generador de Riverpod no puede correr con Jaspr 0.23
/// (Jaspr y Dart, *Dónde vive el estado*).
final searchLogicBoardProvider =
    NotifierProvider<SearchLogicBoard, StateSearchBoard>(SearchLogicBoard.new);
```

- **It keeps the state and decides nothing**: what is found is said by the policy, through the consumer.
- **It asks for the index only once**, the first time it is used, not when the page opens: whoever does not search does not download it.
- **On a failure, by its type**, the search says it cannot search, instead of saying there is nothing.
- **The provider is written by hand.** With Jaspr 0.23, Riverpod's generator cannot be used. It is the same Riverpod: it is declared in one line instead of being generated.

**It lives in the layout, in `layouts/board/logic/`**, because only the top bar of that frame uses it.

## 4.5 The piece that responds

The search box is the `@client` piece. It gets the base and its texts, in simple types, and **reads the logic by its provider**:

<!-- include kitsune_task_board:lib/interface/layouts/board/views/top_bar/search/search_top_bar_board.dart#state -->
```dart
class _SearchTopBarBoardState extends State<SearchTopBarBoard> {
  String _query = '';

  static const _root = '.search-top-bar-board';

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    web.EventStreamProviders.clickEvent.forTarget(web.document).listen((e) {
      if (_query.isNotEmpty && !isInsideEvent(e, _root)) {
        setState(() => _query = '');
      }
    });
  }

  /// Le pide el índice a la lógica (R13: nunca a la red).
  Future<void> _load() =>
      context.read(searchLogicBoardProvider.notifier).load(component.base);

  /// Le pregunta a la lógica qué encuentra [query]: aquí no se decide nada.
  Future<void> _search(String query) async {
    await _load();
    context.read(searchLogicBoardProvider.notifier).search(query);
    setState(() => _query = query.trim());
  }

  @override
  Component build(BuildContext context) {
    final search = context.watch(searchLogicBoardProvider);
    final found = search.found;
    return div(classes: 'search-top-bar-board', [
      input(
        type: InputType.search,
        attributes: {
          'placeholder': component.placeholder,
          'aria-label': component.label,
          'autocomplete': 'off',
        },
        onInput: (String value) => _search(value),
        events: {'focus': (_) => _load()},
      ),
      if (_query.isNotEmpty)
        ul(classes: 'search-top-bar-board__results', [
          if (found.isEmpty)
            li(classes: 'search-top-bar-board__empty', [
              .text(
                search.failed ? component.unavailable : component.noResults,
              ),
            ])
          else
            for (final e in found)
              li([
                a(href: e.url, [
                  span([.text(e.title)]),
                  small([.text(e.project)]),
                ]),
              ]),
        ]),
    ]);
  }
}
```

**A `ProviderScope` wraps `ClientApp`** in `main.client.dart`, so every `@client` piece shares the same logics even if they are hydrated apart. It is the same pattern as in the Flutter tutorial: whoever can write a logic in one can write it in the other.

## 4.6 What there is at the end

```sh
jaspr build                     # the pages
dart run tool/after_build.dart  # the index
dart run tool/serve.dart        # http://localhost:8080/
```

Type "video" in the search: it finds «Vídeo de presentación», without the accent. In stage 5, the tests that keep all of this in its place.
