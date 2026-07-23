import 'package:kitsune_hello_flow/core/infra/infra_core.dart';

/// Origin use for the ping.
/// Uso de origen para el ping.
class PingOriginUse {
  /// Constructor for the ping origin use.
  /// Constructor para el uso de origen para el ping.
  const PingOriginUse({required this.id, required this.message});

  /// Factory for the ping origin use.
  /// Factoría para el uso de origen para el ping.
  factory PingOriginUse.fromRow(PingTableData row) =>
      PingOriginUse(id: row.id, message: row.message);

  /// Constructor for the ping origin use.
  /// Constructor para el uso de origen para el ping.
  final int id;

  /// Message of the ping.
  /// Mensaje del ping.
  final String message;
}
