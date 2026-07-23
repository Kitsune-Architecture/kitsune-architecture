import 'package:kitsune_hello_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_hello_flow/core/rules/response/response_rule.dart';
import 'package:kitsune_hello_flow/core/rules/services/services_rules.dart';

/// Consumer for the ping.
/// Consumidor para el ping.
class PingConsumerRule {
  /// Constructor for the ping consumer.
  /// Constructor para el consumidor de ping.
  const PingConsumerRule({required PingServiceRule service})
    : _service = service;

  /// Service for the ping.
  /// Servicio para el ping.
  final PingServiceRule _service;

  /// Send a ping.
  /// Enviar un ping.
  Future<ResponseRule<Unit>> sendPing(String message) =>
      _service.sendPing(message);

  /// Fetch all pings.
  /// Obtener todos los pings.
  Future<ResponseRule<List<PingDataRule>>> fetchAllPings() =>
      _service.fetchAllPings();

  /// Fetch the last ping.
  /// Obtener el último ping.
  Future<ResponseRule<PingDataRule>> fetchLastPing() =>
      _service.fetchLastPing();
}
