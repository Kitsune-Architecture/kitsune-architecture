import 'dart:io';

/// Provides controlled file generation for the Kitsune Architecture
/// scaffolding.
/// Proporciona generación controlada de archivos para el armazón de Kitsune
/// Architecture.
class FileGenerator {
  /// Builds a generator with overwrite and dry-run capabilities.
  /// Construye un generador con capacidad de sobrescritura y simulación.
  const FileGenerator({
    required this.force,
    required this.dryRun,
  });

  /// Defines if existing files can be overridden.
  /// Define si los archivos existentes pueden sobrescribirse.
  final bool force;

  /// When true, emits no files and only simulates the process.
  /// Cuando es verdadero, no crea archivos y solo simula el proceso.
  final bool dryRun;

  /// Writes [content] into [absolutePath] following project rules.
  /// Escribe [content] en [absolutePath] siguiendo las reglas del proyecto.
  Future<void> writeFile({
    required String absolutePath,
    required String content,
  }) async {
    final file = File(absolutePath);
    if (file.existsSync() && !force) {
      throw FileSystemException(
        'File $absolutePath already exists. Use --force to overwrite.',
        absolutePath,
      );
    }
    if (dryRun) {
      return;
    }
    await file.parent.create(recursive: true);
    await (file.openWrite()..write(_appendTrailingNewLine(content))).close();
  }

  /// Ensures every generated file finishes with a newline.
  /// Garantiza que cada archivo generado finalice con una nueva línea.
  String _appendTrailingNewLine(String value) {
    return value.endsWith('\n') ? value : '$value\n';
  }
}
