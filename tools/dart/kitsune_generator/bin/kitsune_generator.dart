import 'dart:io';

import 'package:ansicolor/ansicolor.dart';
import 'package:args/args.dart';

import 'package:kitsune_generator/flutter/flutter_gen.dart';
import 'package:kitsune_generator/universal/universal_gen.dart';

/// CLI entry: parses arguments and runs the Kitsune scaffold generator.
/// Punto de entrada CLI: analiza argumentos y ejecuta el generador de
/// armazón Kitsune.
Future<void> main(List<String> arguments) async {
  final redPen = AnsiPen()..red(bold: true);
  final greenPen = AnsiPen()..green(bold: true);
  final optionParser = ArgParser()
    ..addFlag(
      'help',
      abbr: 'h',
      negatable: false,
      help: 'Show usage information.\nMuestra la información de uso.',
    )
    ..addFlag(
      'force',
      abbr: 'f',
      negatable: false,
      help: 'Overwrite existing files.\nSobrescribe archivos existentes.',
    )
    ..addFlag(
      'dry-run',
      abbr: 'd',
      negatable: false,
      help:
          'Simulate generation without touching the filesystem.\n'
          'Simula la generación sin tocar el sistema de archivos.',
    )
    ..addOption(
      'path',
      abbr: 'p',
      valueHelp: 'directory',
      help:
          'Target directory (defaults to current path).\n'
          'Directorio objetivo (por defecto el actual).',
    );

  try {
    final args = List<String>.from(arguments);
    var useFlutterScaffold = false;
    if (args.isNotEmpty && args.first == 'flutter') {
      useFlutterScaffold = true;
      args.removeAt(0);
    }

    final results = optionParser.parse(args);
    if (results['help'] == true) {
      _printUsage(optionParser);
      exit(0);
    }

    final force = results['force'] == true;
    final dryRun = results['dry-run'] == true;
    final pathOption = results['path'] as String?;

    if (useFlutterScaffold) {
      final generator = FlutterGen(
        force: force,
        dryRun: dryRun,
        basePath: pathOption,
      );
      await generator.generate();
    } else {
      final generator = UniversalGen(
        force: force,
        dryRun: dryRun,
        basePath: pathOption,
      );
      await generator.generate();
    }
    stdout.writeln(
      greenPen(
        'Kitsune Architecture structure generated successfully.\n'
        'Estructura de Kitsune Architecture generada exitosamente.',
      ),
    );
  } on ArgParserException catch (error) {
    stderr.writeln(redPen(error.message));
    _printUsage(optionParser);
    exit(64);
  } on Object catch (error) {
    stderr.writeln(redPen(error.toString()));
    exit(1);
  }
}

/// Prints CLI usage to stdout.
/// Imprime el uso del CLI en stdout.
void _printUsage(ArgParser optionParser) {
  stdout
    ..writeln('Usage:')
    ..writeln('  dart run kitsune_generator [options]')
    ..writeln('  dart run kitsune_generator:kitsune_generator [options]')
    ..writeln()
    ..writeln(
      '  Default: UniversalGen — configs/ + core/ + empty interface barrel; '
      'agnostic main.dart; test/kitsune_architecture_smoke_test.dart.',
    )
    ..writeln(
      '  Por defecto: UniversalGen — configs/ + core/ + barrel interface vacío; '
      'main.dart agnóstico; test/kitsune_architecture_smoke_test.dart.',
    )
    ..writeln()
    ..writeln('  dart run kitsune_generator flutter [options]')
    ..writeln(
      '  dart run kitsune_generator:kitsune_generator flutter [options]',
    )
    ..writeln()
    ..writeln(
      '  flutter: full interface layer '
      '(app + router, shared, pages, layouts barrels).',
    )
    ..writeln(
      '  flutter: capa interface completa '
      '(app + router, shared, pages, layouts).',
    )
    ..writeln()
    ..writeln('Uso:')
    ..writeln(
      '  (raíz del paquete, o proyecto host con dependencia path/pub.dev)',
    )
    ..writeln(optionParser.usage);
}
