---
title: "Etapa 4 · La búsqueda"
version: "1.0"
spec: "3.0"
---
# Etapa 4 · La búsqueda

> **Base**: [los barriles](../../../spec/03-containers.md#33-barrel-files-la-regla-de-exposición) y [tiempo real](../../../spec/05-data-flow.md#56-tiempo-real). **Pantallas**: [los dos entornos](08-jaspr-and-dart.md#71-los-dos-entornos), [dónde vive el estado](08-jaspr-and-dart.md#732-dónde-vive-el-estado) y [el contenido](08-jaspr-and-dart.md#77-el-contenido).

**Objetivo**: una búsqueda, arriba en todas las páginas, que encuentre tareas de todos los proyectos mientras se escribe. Al terminar, el sitio compilado tiene un índice, `board.json`, y el navegador lo pide y busca en él **por `core/`, como cualquier otra fuente**.

La búsqueda cruza los dos entornos: **el índice se escribe al generar y se lee en el navegador**. Por eso es la etapa que más enseña de Kitsune en Jaspr.

## 4.1 Al generar: escribir lo que no es una página

`jaspr build` genera páginas. **El índice no es una página**, y Jaspr no tiene un paso para escribir otros archivos. Lo escribe una herramienta que se corre después, `tool/after_build.dart`, y que solo arranca:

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

**Escribir en el disco también pasa por `core/`**, aunque sea el sitio propio. Lo que decide si algo pasa por `core/` no es si es nuestro, sino de dónde viene o adónde va: el disco es un recurso externo. Así que el trabajo se reparte como siempre:

- **La interfaz arma lo que se entrega**, porque la forma de una salida es suya. Una entrada por tarea, con claves cortas para que pese poco:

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

- **Una lógica coordina**: pide las tareas de cada proyecto, arma el índice y se lo da a un consumer para que lo escriba. Ante un fallo decide, como al generar las páginas: un proyecto con un aviso no tiene tareas que buscar, y cualquier otro fallo para.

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

- **Un consumer de `build` lo escribe**, y su `infra/` es de la generación, como la de los YAML. Hacia la fuente solo viaja texto.

## 4.2 En el navegador: leer por `core/`

**Un componente que necesita un archivo del sitio no lo pide él.** Se lo pide a su lógica, y la lógica a un consumer, como cualquier pantalla. El camino es el de la etapa 1, con otra `infra/`:

```text
búsqueda (@client) → lógica → injection → consumer → service → infra (fetch) → origin → adapter → data rule
```

**La `infra/` es del navegador**: pide el archivo por la red. Usa `universal_web`, que también compila al generar, así que no necesita `@Import`.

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

El service use es la frontera de error, como el de las tareas. **Buscar es una regla de negocio pura** (sin mayúsculas ni tildes, cada palabra tiene que estar, el título cuenta más que el proyecto), así que vive en una policy y el service la llama:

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

## 4.3 El injection del navegador

<!-- include kitsune_task_board:lib/interface/shared/injections/search/search_injection_shared.dart -->
```dart
import 'package:kitsune_task_board/core/core.dart';

/// El índice de búsqueda que sirve el sitio. Instancia y compone, nada más
/// (R27). Es del navegador, así que solo instancia piezas que sirven en el
/// navegador (Jaspr y Dart, *Los dos entornos*).
SearchConsumerRule searchInjectionShared() =>
    SearchConsumerRule(service: SearchServiceUse());
```

**Importa `core/core.dart`, como todos**, aunque `core.dart` también tenga lo que lee el disco. Esto funciona por lo que se vio en la etapa 0:

- **Todo compila en los dos entornos.** Lo que lee el disco importa `dart:io` con `@Import.onServer`, y en el navegador es un sustituto.
- **Lo que separa los entornos es quién instancia.** Este injection es del navegador, así que solo instancia piezas que sirven en el navegador: `SearchServiceUse`, con su `infra/` de red. **Nombrar aquí `TasksServiceUse` compilaría**, y fallaría al usarse. Por eso una prueba lo vigila: desde cada pieza `@client`, siguiendo los nombres que usa, no se llega a nada que importe con `@Import.onServer` (etapa 5).

**La regla de los barriles no tiene excepción por entorno.** Entrar por `core/uses/services/search/search_service_use.dart` para no tocar `core.dart` sería más corto. Pero sería saltarse la puerta de `core/`, y la Base no lo permite.

## 4.4 La lógica: el estado que cruza

La búsqueda guarda dos cosas: **el índice cargado**, para no pedirlo en cada letra, y **lo que encontró la última vez**. Lo primero coordina un consumer, y lo segundo lo leen la caja y su lista. Es estado que cruza, así que **vive en una lógica**, con `jaspr_riverpod`:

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

- **Guarda el estado y no decide nada**: qué se encuentra lo dice la policy, por el consumer.
- **Pide el índice una sola vez**, la primera vez que se usa, y no al abrir la página: quien no busca no lo descarga.
- **Ante un fallo, por su tipo**, la búsqueda dice que no puede buscar, en vez de decir que no hay nada.
- **El *provider* se escribe a mano.** Con Jaspr 0.23 no se puede usar el generador de Riverpod. Es el mismo Riverpod: se declara en una línea en vez de generarse.

**Vive en el layout, en `layouts/board/logic/`**, porque solo la usa la barra de arriba de ese marco.

## 4.5 La pieza que responde

La caja de búsqueda es la pieza `@client`. Recibe la base y sus textos, en tipos simples, y **lee la lógica por su *provider***:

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

**Un `ProviderScope` envuelve `ClientApp`** en `main.client.dart`, así que todas las piezas `@client` comparten las mismas lógicas aunque se hidraten por separado. Es el mismo patrón que en el tutorial de Flutter: quien sabe escribir una lógica en una sabe escribirla en la otra.

## 4.6 Qué hay al terminar

```sh
jaspr build                     # las páginas
dart run tool/after_build.dart  # el índice
dart run tool/serve.dart        # http://localhost:8080/
```

Escribe «video» en la búsqueda: encuentra «Vídeo de presentación», sin la tilde. En la etapa 5, las pruebas que mantienen todo esto en su sitio.
