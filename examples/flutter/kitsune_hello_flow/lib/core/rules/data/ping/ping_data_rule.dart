/// Data rule for the ping.
/// datos de la regla para el ping.
class PingDataRule {
  /// Constructor for the ping data rule.
  /// Constructor para la regla de datos para el ping.
  const PingDataRule._({required this.message});

  /// Factory for the ping data rule.
  /// Factoría para la regla de datos para el ping.
  factory PingDataRule.create({required String message}) =>
      PingDataRule._(message: message);

  /// Restore the ping data rule.
  /// Restaurar la regla de datos para el ping.
  factory PingDataRule.restore({required String message}) =>
      PingDataRule._(message: message);

  /// Message of the ping.
  /// Mensaje del ping.
  final String message;

  /// Copy the ping data rule.
  /// Copiar la regla de datos para el ping.
  PingDataRule copyWith({String? message}) =>
      PingDataRule._(message: message ?? this.message);
}
