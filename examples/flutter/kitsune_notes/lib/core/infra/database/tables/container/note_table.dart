import 'package:drift/drift.dart';

/// Table for notes.
/// Tabla para notas.
class NoteTable extends Table {
  /// ID of the note.
  /// ID de la nota.
  IntColumn get id => integer().autoIncrement()();

  /// Title of the note.
  /// Título de la nota.
  TextColumn get title => text()();

  /// Content of the note.
  /// Contenido de la nota.
  TextColumn get content => text()();

  /// Created at.
  /// Creado en.
  DateTimeColumn get createdAt => dateTime()();

  /// Updated at.
  /// Actualizado en.
  DateTimeColumn get updatedAt => dateTime()();
}
