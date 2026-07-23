import 'dart:io';

import 'package:kitsune_generator/shared/file_gen.dart';
import 'package:kitsune_generator/shared/kitsune_layers_generator.dart';
import 'package:kitsune_generator/shared/package_data.dart';
import 'package:path/path.dart' as p;

/// Generates Kitsune Architecture for Flutter projects according to the
/// Kitsune Architecture base rules.
/// Genera Kitsune Architecture para proyectos Flutter de acuerdo con las reglas
/// base de Kitsune Architecture.
class FlutterGen {
  /// Builds a generator with optional overwrite and dry-run behavior.
  /// Construye un generador con comportamiento opcional de sobrescritura
  /// y simulación.
  FlutterGen({
    this.force = false,
    this.dryRun = false,
    String? basePath,
    void Function(String message)? logger,
  }) : basePath = Directory(basePath ?? Directory.current.path).absolute.path,
       _logger = logger ?? _defaultLogger,
       _fileGenerator = FileGenerator(force: force, dryRun: dryRun);

  /// Allows overwriting of existing files when true.
  /// Permite sobrescribir archivos existentes cuando es verdadero.
  final bool force;

  /// Avoids writing to disk and only simulates the process when true.
  /// Evita escribir en disco y solo simula el proceso cuando es verdadero.
  final bool dryRun;

  /// Absolute path used as the root for generation.
  /// Ruta absoluta utilizada como raíz para la generación.
  final String basePath;

  final void Function(String message) _logger;
  final FileGenerator _fileGenerator;

  /// Creates the complete Kitsune Architecture folder structure.
  /// Crea la estructura completa de carpetas de Kitsune Architecture.
  Future<void> generate() async {
    _log('Generating Kitsune Architecture structure at $basePath');
    final projectName = getProjectName(basePath: basePath);
    final layers = KitsuneLayersGenerator(
      basePath: basePath,
      fileGenerator: _fileGenerator,
      log: _log,
    );
    await layers.generateConfigsLayer();
    await layers.generateCoreLayer();
    await _generateInterfaceLayer(projectName);
    await _generateMainFile();
    await _generateTestFile(projectName);
  }

  Future<void> _generateInterfaceLayer(String? projectName) async {
    _log('Scaffolding interface layer');

    // interface/
    await _writeFile('lib/interface/interface.dart', _interfaceBarrelContent());

    // interface/app/ — composite barrel: App class + export router/
    await _writeFile(
      'lib/interface/app/app.dart',
      _appBarrelContent(projectName),
    );

    // interface/app/router/ — composite barrel: router instance + export pages/
    await _writeFile(
      'lib/interface/app/router/router_app.dart',
      _routerAppBarrelContent(),
    );

    // interface/app/router/pages/
    await _writeFile(
      'lib/interface/app/router/pages/pages_router.dart',
      _pagesRouterContent(),
    );

    // interface/shared/
    await _writeFile(
      'lib/interface/shared/shared_interface.dart',
      _sharedInterfaceBarrelContent(),
    );
    await _writeFile(
      'lib/interface/shared/injections/injections_shared.dart',
      _emptyBarrel('interface/shared/injections'),
    );
    await _writeFile(
      'lib/interface/shared/components/components_shared.dart',
      _emptyBarrel('interface/shared/components'),
    );
    await _writeFile(
      'lib/interface/shared/extensions/extensions_shared.dart',
      _emptyBarrel('interface/shared/extensions'),
    );
    await _writeFile(
      'lib/interface/shared/logic/logic_shared.dart',
      _emptyBarrel('interface/shared/logic'),
    );

    // interface/pages/
    await _writeFile(
      'lib/interface/pages/pages.dart',
      _emptyBarrel('interface/pages'),
    );

    // interface/layouts/
    await _writeFile(
      'lib/interface/layouts/layouts.dart',
      _emptyBarrel('interface/layouts'),
    );
  }

  Future<void> _generateMainFile() async {
    _log('Creating main.dart entrypoint');
    await _writeFile('lib/main.dart', _mainContent());
  }

  Future<void> _generateTestFile(String? projectName) async {
    _log('Creating widget test');
    await _writeFile('test/widget_test.dart', _testContent(projectName));
  }

  Future<void> _writeFile(String relativePath, String content) {
    return _fileGenerator.writeFile(
      absolutePath: p.join(basePath, relativePath),
      content: content,
    );
  }

  void _log(String message) {
    _logger('[Kitsune Generator] $message');
  }

  static void _defaultLogger(String message) {
    stdout.writeln(message);
  }

  // ---------------------------------------------------------------------------
  // Content builders
  // ---------------------------------------------------------------------------

  String _interfaceBarrelContent() {
    return '''
/// Barrel for the interface layer.
/// Barrel de la capa interface.
export 'app/app.dart';
export 'layouts/layouts.dart';
export 'pages/pages.dart';
export 'shared/shared_interface.dart';
''';
  }

  /// Composite barrel: imports + exports router/, contains App widget.
  /// Barrel compuesto: importa + exporta router/, contiene el widget App.
  String _appBarrelContent(String? projectName) {
    final name = projectName ?? 'Kitsune App';
    return '''
import 'package:flutter/material.dart';
export 'router/router_app.dart';

/// Application entry point (composite barrel).
/// Punto de entrada de la aplicación (barrel compuesto).
class App extends StatelessWidget {
  /// Creates the root app widget.
  /// Crea el widget raíz de la app.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: '$name',
      home: Scaffold(
        body: Center(child: Text('$name')),
      ),
    );
  }
}
''';
  }

  /// Composite barrel: router instance placeholder + export pages/.
  /// Barrel compuesto: placeholder de instancia router + export pages/.
  String _routerAppBarrelContent() {
    return '''
export 'pages/pages_router.dart';

/// Global router — configure your routing solution here.
/// Router global — configura tu solución de enrutamiento aquí.
///
/// Example with go_router:
/// Ejemplo con go_router:
///
///   final appRouter = GoRouter(
///     initialLocation: '/',
///     routes: [...pagesRouter],
///   );
''';
  }

  String _pagesRouterContent() {
    return r'''
/// Route definitions — add your routes here.
/// Definiciones de rutas — agrega tus rutas aquí.
///
/// Example with go_router:
/// Ejemplo con go_router:
///
///   List<RouteBase> get pagesRouter => $appRoutes;
///
///   @TypedGoRoute<HomeRoute>(path: '/', name: 'home')
///   class HomeRoute extends GoRouteData { ... }
''';
  }

  String _sharedInterfaceBarrelContent() {
    return '''
/// Barrel for interface/shared.
/// Barrel para interface/shared.
export 'components/components_shared.dart';
export 'extensions/extensions_shared.dart';
export 'injections/injections_shared.dart';
export 'logic/logic_shared.dart';
''';
  }

  String _mainContent() {
    return '''
import 'package:flutter/material.dart';

import 'interface/interface.dart';

void main() => runApp(const App());
''';
  }

  String _testContent(String? projectName) {
    final packageName = projectName ?? 'app';
    return '''
import 'package:flutter_test/flutter_test.dart';
import 'package:$packageName/interface/interface.dart';

/// Basic smoke test to validate the generated App widget.
/// Prueba básica para validar el widget App generado.
void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(find.byType(App), findsOneWidget);
  });
}
''';
  }

  /// Returns an empty barrel with a doc comment identifying its path.
  /// Retorna un barrel vacío con un comentario doc identificando su ruta.
  String _emptyBarrel(String path) {
    return '''
/// Barrel for $path.
/// Barrel para $path.
''';
  }
}
