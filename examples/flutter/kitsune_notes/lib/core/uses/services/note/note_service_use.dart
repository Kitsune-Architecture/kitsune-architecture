import 'package:drift/drift.dart';
import 'package:kitsune_notes/core/infra/infra_core.dart';
import 'package:kitsune_notes/core/rules/rules_core.dart';
import 'package:kitsune_notes/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_notes/core/uses/origins/origins_uses.dart';

/// Service use for notes.
/// Uso de servicio para notas.
class NoteServiceUse implements NoteServiceRule {
  /// Database.
  /// Base de datos.
  final AppDatabase _database = AppDatabase.instance;

  /// Creates a new note.
  /// Crea una nueva nota.
  @override
  Future<ResponseRule<Unit>> createNote({
    required String title,
    required String content,
  }) async {
    try {
      await _database
          .into(_database.noteTable)
          .insert(
            NoteTableCompanion.insert(
              title: title,
              content: content,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
      return const SuccessResponseRule(data: Unit.value);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }

  @override
  Future<ResponseRule<Unit>> updateNote({
    required int id,
    required String title,
    required String content,
  }) async {
    try {
      await (_database.update(
        _database.noteTable,
      )..where((t) => t.id.equals(id))).write(
        NoteTableCompanion(
          title: Value(title),
          content: Value(content),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return const SuccessResponseRule(data: Unit.value);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }

  @override
  Future<ResponseRule<Unit>> deleteNote(int id) async {
    try {
      await (_database.delete(
        _database.noteTable,
      )..where((t) => t.id.equals(id))).go();
      return const SuccessResponseRule(data: Unit.value);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }

  @override
  Future<ResponseRule<List<NoteDataRule>>> fetchAllNotes() async {
    try {
      final rows = await _database.select(_database.noteTable).get();
      final data = rows
          .map(NoteOriginUse.fromRow)
          .map(NoteAdapterUse.toDataRule)
          .toList();
      return SuccessResponseRule<List<NoteDataRule>>(data: data);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }

  @override
  Future<ResponseRule<NoteDataRule>> fetchNoteById(int id) async {
    try {
      final query = _database.select(_database.noteTable)
        ..where((t) => t.id.equals(id));
      final rows = await query.get();
      if (rows.isEmpty) {
        return const FailureResponseRule(message: 'Note not found');
      }
      final data = NoteAdapterUse.toDataRule(NoteOriginUse.fromRow(rows.first));
      return SuccessResponseRule<NoteDataRule>(data: data);
    } on Exception catch (e) {
      return FailureResponseRule(message: e.toString());
    }
  }
}
