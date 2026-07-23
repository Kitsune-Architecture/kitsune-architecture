import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kitsune_hello_flow/core/infra/database/tables/tables_database.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Database for the app.
/// Base de datos para la aplicación.
@DriftDatabase(tables: [PingTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(_openConnection());

  /// Instance of the database.
  /// Instancia de la base de datos.
  static final AppDatabase instance = AppDatabase._internal();

  /// Schema version of the database.
  /// Versión del esquema de la base de datos.
  @override
  int get schemaVersion => 1;

  /// Open the connection to the database.
  /// Abrir la conexión a la base de datos.
  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File('${dbFolder.path}/kitsune_hello_flow.db');
      return NativeDatabase.createInBackground(file);
    });
  }
}
