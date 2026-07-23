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
  /// Creates a success response.
  /// Crea una respuesta exitosa.
  const SuccessResponseRule({
    required this.data,
    this.message,
  });

  /// Payload.
  /// Datos.
  final T data;

  /// Optional message.
  /// Mensaje opcional.
  final String? message;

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
  /// Creates a failure response.
  /// Crea una respuesta fallida.
  const FailureResponseRule({
    required this.message,
    this.errorCode,
  });

  /// Error message.
  /// Mensaje de error.
  final String message;

  /// Optional error code.
  /// Código de error opcional.
  final String? errorCode;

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
