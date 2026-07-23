import 'package:kitsune_notes/core/rules/data/data_rules.dart';
import 'package:kitsune_notes/core/rules/response/response_rule.dart';

/// Service rule for notes.
/// Regla de servicio para notas.
abstract class NoteServiceRule {
  /// Creates a new note.
  /// Crea una nueva nota.
  Future<ResponseRule<Unit>> createNote({
    required String title,
    required String content,
  });

  /// Updates a note.
  /// Actualiza una nota.
  Future<ResponseRule<Unit>> updateNote({
    required int id,
    required String title,
    required String content,
  });

  /// Deletes a note.
  /// Elimina una nota.
  Future<ResponseRule<Unit>> deleteNote(int id);

  /// Fetches all notes.
  /// Obtiene todas las notas.
  Future<ResponseRule<List<NoteDataRule>>> fetchAllNotes();

  /// Fetches a note by ID.
  /// Obtiene una nota por ID.
  Future<ResponseRule<NoteDataRule>> fetchNoteById(int id);
}
