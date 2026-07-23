import 'package:kitsune_hello_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_hello_flow/core/rules/response/response_rule.dart';

/// Service rule for the ping.
/// Regla de servicio para el ping.
abstract class PingServiceRule {
  /// Send a ping.
  /// Enviar un ping.
  Future<ResponseRule<Unit>> sendPing(String message);

  /// Fetch all pings.
  /// Obtener todos los pings.
  Future<ResponseRule<List<PingDataRule>>> fetchAllPings();

  /// Fetch the last ping.
  /// Obtener el último ping.
  Future<ResponseRule<PingDataRule>> fetchLastPing();
}
