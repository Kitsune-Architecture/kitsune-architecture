import 'package:kitsune_generator/shared/file_gen.dart';
import 'package:path/path.dart' as p;

/// Writes shared `configs` and `core` Kitsune layers.
/// Escribe las capas compartidas `configs` y `core` de Kitsune.
class KitsuneLayersGenerator {
  /// Creates a layer writer bound to a project root and file policy.
  /// Crea un escritor de capas ligado a la raíz del proyecto y la política de
  /// archivos.
  KitsuneLayersGenerator({
    required this.basePath,
    required FileGenerator fileGenerator,
    required void Function(String message) log,
  }) : _fileGenerator = fileGenerator,
       _emitLog = log;

  /// Absolute root of the target package.
  /// Raíz absoluta del paquete objetivo.
  final String basePath;

  final FileGenerator _fileGenerator;
  final void Function(String) _emitLog;

  Future<void> _writeRelative(String relativePath, String content) {
    return _fileGenerator.writeFile(
      absolutePath: p.join(basePath, relativePath),
      content: content,
    );
  }

  /// Generates the configs layer scaffold.
  /// Genera el armazón de la capa configs.
  Future<void> generateConfigsLayer() async {
    _emitLog('Scaffolding configs layer');
    await _writeRelative('lib/configs/configs.dart', _configsBarrelContent());
  }

  /// Generates the core layer scaffold.
  /// Genera el armazón de la capa core.
  Future<void> generateCoreLayer() async {
    _emitLog('Scaffolding core layer');
    await _writeRelative('lib/core/core.dart', _coreBarrelContent());

    // core/rules/
    await _writeRelative(
      'lib/core/rules/rules_core.dart',
      _rulesCoreBarrelContent(),
    );
    await _writeRelative(
      'lib/core/rules/response/response_rule.dart',
      _responseRuleContent(),
    );
    await _writeRelative(
      'lib/core/rules/data/data_rules.dart',
      _emptyBarrel('core/rules/data'),
    );
    await _writeRelative(
      'lib/core/rules/services/services_rules.dart',
      _emptyBarrel('core/rules/services'),
    );
    await _writeRelative(
      'lib/core/rules/consumers/consumers_rules.dart',
      _emptyBarrel('core/rules/consumers'),
    );

    // core/uses/
    await _writeRelative(
      'lib/core/uses/uses_core.dart',
      _usesCoreBarrelContent(),
    );
    await _writeRelative(
      'lib/core/uses/services/services_uses.dart',
      _emptyBarrel('core/uses/services'),
    );
    await _writeRelative(
      'lib/core/uses/origins/origins_uses.dart',
      _emptyBarrel('core/uses/origins'),
    );
    await _writeRelative(
      'lib/core/uses/adapters/adapters_uses.dart',
      _emptyBarrel('core/uses/adapters'),
    );

    // core/infra/
    await _writeRelative(
      'lib/core/infra/infra_core.dart',
      _emptyBarrel('core/infra'),
    );
  }

  // ---------------------------------------------------------------------------
  // Content builders
  // ---------------------------------------------------------------------------

  String _configsBarrelContent() {
    return '''
/// Barrel for the configs layer.
/// Barrel de la capa configs.
''';
  }

  String _coreBarrelContent() {
    return '''
/// Barrel for the core layer.
/// Barrel de la capa core.
/// NOTE: infra/ is intentionally excluded — DIP boundary.
/// NOTA: infra/ se excluye intencionalmente — frontera DIP.
export 'rules/rules_core.dart';
export 'uses/uses_core.dart';
''';
  }

  String _rulesCoreBarrelContent() {
    return '''
/// Barrel for the core/rules sub-layer.
/// Barrel de la sub-capa core/rules.
export 'response/response_rule.dart';
export 'data/data_rules.dart';
export 'services/services_rules.dart';
export 'consumers/consumers_rules.dart';
''';
  }

  String _responseRuleContent() {
    return '''
/// Algebraic response type for the entire system.
/// Tipo algebraico de respuesta para todo el sistema.
// ignore: one_member_abstracts
abstract class ResponseRule<T> {
  /// Creates a response rule.
  /// Crea una regla de respuesta.
  const ResponseRule();

  /// Resolves the result into one of the provided branches.
  /// Resuelve el resultado en una de las ramas provistas.
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(String message, String? errorCode) onFailure,
  });
}

/// Success branch of [ResponseRule].
/// Rama de éxito de [ResponseRule].
final class SuccessResponseRule<T> extends ResponseRule<T> {
  /// Payload.
  /// Datos.
  final T data;

  /// Optional message.
  /// Mensaje opcional.
  final String? message;

  /// Creates a success response.
  /// Crea una respuesta exitosa.
  const SuccessResponseRule({
    required this.data,
    this.message,
  });

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(String message, String? errorCode) onFailure,
  }) {
    return onSuccess(data, message);
  }
}

/// Failure branch of [ResponseRule].
/// Rama de fallo de [ResponseRule].
final class FailureResponseRule<T> extends ResponseRule<T> {
  /// Error message.
  /// Mensaje de error.
  final String message;

  /// Optional error code.
  /// Código de error opcional.
  final String? errorCode;

  /// Creates a failure response.
  /// Crea una respuesta fallida.
  const FailureResponseRule({
    required this.message,
    this.errorCode,
  });

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(String message, String? errorCode) onFailure,
  }) {
    return onFailure(message, errorCode);
  }
}

/// Sentinel type for operations without payload.
/// Tipo centinela para operaciones sin payload.
final class Unit {
  /// Creates a unit value.
  /// Crea un valor unitario.
  const Unit();

  /// Singleton value.
  /// Valor singleton.
  static const Unit value = Unit();
}
''';
  }

  String _usesCoreBarrelContent() {
    return '''
/// Barrel for the core/uses sub-layer.
/// Barrel de la sub-capa core/uses.
export 'services/services_uses.dart';
export 'origins/origins_uses.dart';
export 'adapters/adapters_uses.dart';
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
