import 'package:kitsune_hello_flow/core/rules/rules_core.dart';
import 'package:kitsune_hello_flow/core/uses/origins/origins_uses.dart';

/// Adapter for the ping.
/// Adaptador para el ping.
class PingAdapterUse {
  /// Convert the origin use to the data rule.
  /// Convertir el uso de origen a la regla de datos.
  static PingDataRule toDataRule(PingOriginUse origin) =>
      PingDataRule.create(message: origin.message);

  /// Convert the data rule to the origin use.
  /// Convertir la regla de datos a la uso de origen.
  static PingOriginUse toOriginUse(PingDataRule data) =>
      PingOriginUse(id: 0, message: data.message);
}
