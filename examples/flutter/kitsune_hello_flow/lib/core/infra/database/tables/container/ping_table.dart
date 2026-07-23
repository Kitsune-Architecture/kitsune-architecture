import 'package:drift/drift.dart';

/// Table for the ping.
/// Tabla para el ping.
class PingTable extends Table {
  /// Id of the ping.
  /// Id del ping.
  IntColumn get id => integer().autoIncrement()();

  /// Message of the ping.
  /// Mensaje del ping.
  TextColumn get message => text()();
}
