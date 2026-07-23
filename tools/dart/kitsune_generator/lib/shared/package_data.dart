import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Retrieves the Flutter project name from `pubspec.yaml`.
/// Obtiene el nombre del proyecto Flutter desde `pubspec.yaml`.
String? getProjectName({required String basePath}) {
  try {
    final file = File(p.join(basePath, 'pubspec.yaml'));
    if (!file.existsSync()) {
      throw Exception('pubspec.yaml not found at ${file.path}');
    }
    final content = file.readAsStringSync();
    final yamlMap = loadYaml(content) as YamlMap?;
    if (yamlMap == null || !yamlMap.containsKey('name')) {
      throw Exception('Project name not found in pubspec.yaml');
    }
    return yamlMap['name'] as String?;
  } on Object catch (error) {
    stderr.writeln(
      'Error while reading pubspec.yaml: $error\n'
      'Error al leer pubspec.yaml: $error',
    );
    return null;
  }
}
