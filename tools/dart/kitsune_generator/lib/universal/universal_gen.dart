import 'dart:io';

import 'package:kitsune_generator/shared/file_gen.dart';
import 'package:kitsune_generator/shared/kitsune_layers_generator.dart';
import 'package:path/path.dart' as p;

/// Generates framework-agnostic Kitsune `configs`, `core`, and a minimal
/// `interface` barrel plus Dart-only `main` and smoke tests.
/// Genera Kitsune `configs`, `core` y un barrel mínimo de `interface` de forma
/// agnóstica al framework, más `main` y pruebas de humo solo en Dart.
class UniversalGen {
  /// Builds a universal scaffold generator.
  /// Construye un generador de armazón universal.
  UniversalGen({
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

  /// Creates configs, core, empty interface barrel, and agnostic entry files.
  /// Crea configs, core, barrel interface vacío y archivos de entrada
  /// agnósticos.
  Future<void> generate() async {
    _log('Generating universal Kitsune Architecture at $basePath');
    final layers = KitsuneLayersGenerator(
      basePath: basePath,
      fileGenerator: _fileGenerator,
      log: _log,
    );
    await layers.generateConfigsLayer();
    await layers.generateCoreLayer();
    await _writeFile('lib/interface/interface.dart', _emptyInterfaceBarrel());
    await _writeFile('lib/main.dart', _universalMainContent());
    await _writeFile(
      'test/kitsune_architecture_smoke_test.dart',
      _universalTestContent(),
    );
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

  String _emptyInterfaceBarrel() {
    return '''
/// Barrel for the interface layer (empty — add exports as you scaffold UI).
/// Barrel de la capa interface (vacío — añade exports al generar UI).
''';
  }

  String _universalMainContent() {
    return '''
/// Framework-agnostic entrypoint.
/// Punto de entrada agnóstico al framework.
///
/// English: Add your UI bootstrap here (e.g. Flutter `runApp`) when you use
/// the `flutter` generator mode or wire a console/server entry.
/// Español: Añade aquí el arranque de UI (p. ej. `runApp` de Flutter) cuando
/// uses el modo generador `flutter` o conectes una entrada consola/servidor.
void main() {}
''';
  }

  String _universalTestContent() {
    return '''
import 'package:test/test.dart';

/// Smoke test without Flutter bindings (universal scaffold).
/// Prueba de humo sin acoplamiento a Flutter (armazón universal).
void main() {
  test('kitsune universal scaffold is wired', () {
    expect(true, isTrue);
  });
}
''';
  }
}
