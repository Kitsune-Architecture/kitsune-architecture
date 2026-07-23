import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_hello_flow/core/core.dart';

/// Provider for the ping injection.
/// Proveedor para la inyección de ping.
final pingInjectionProvider = Provider<PingConsumerRule>((ref) {
  /// Return the ping consumer rule.
  /// Retorna la regla de consumidor de ping.
  return PingConsumerRule(service: PingServiceUse());
});
