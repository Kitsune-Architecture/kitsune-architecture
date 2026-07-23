import 'package:drift/drift.dart';
import 'package:kitsune_hello_flow/core/infra/infra_core.dart';
import 'package:kitsune_hello_flow/core/rules/rules_core.dart';
import 'package:kitsune_hello_flow/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_hello_flow/core/uses/origins/origins_uses.dart';

/// Service use for the ping.
/// Uso de servicio para el ping.
class PingServiceUse implements PingServiceRule {
  final AppDatabase _database = AppDatabase.instance;

  @override
  Future<ResponseRule<Unit>> sendPing(String message) async {
    try {
      await _database
          .into(_database.pingTable)
          .insert(
            PingTableCompanion.insert(message: message),
          );
      return const SuccessResponseRule(data: Unit.value);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }

  @override
  Future<ResponseRule<List<PingDataRule>>> fetchAllPings() async {
    try {
      final rows = await _database.select(_database.pingTable).get();
      final origins = rows.map(PingOriginUse.fromRow).toList();
      final data = origins.map(PingAdapterUse.toDataRule).toList();
      return SuccessResponseRule(data: data);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }

  @override
  Future<ResponseRule<PingDataRule>> fetchLastPing() async {
    try {
      final query = _database.select(_database.pingTable)
        ..orderBy([(t) => OrderingTerm.desc(t.id)])
        ..limit(1);
      final rows = await query.get();
      if (rows.isEmpty) {
        return const FailureResponseRule(message: 'No ping found');
      }
      final origin = PingOriginUse.fromRow(rows.first);
      final data = PingAdapterUse.toDataRule(origin);
      return SuccessResponseRule(data: data);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }
}
