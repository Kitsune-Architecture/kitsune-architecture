import 'package:kitsune_notes/core/rules/data/data_rules.dart';
import 'package:kitsune_notes/core/rules/response/response_rule.dart';
import 'package:kitsune_notes/core/rules/services/services_rules.dart';

/// Consumer rule for notes.
/// Regla de consumidor para notas.
class NoteConsumerRule {
  /// Service.
  /// Servicio.
  NoteConsumerRule({required NoteServiceRule service}) : _service = service;

  /// Constructor.
  /// Constructor.
  final NoteServiceRule _service;

  /// Creates a new note.
  /// Crea una nueva nota.
  Future<ResponseRule<Unit>> createNote({
    required String title,
    required String content,
  }) => _service.createNote(title: title, content: content);

  /// Updates a note.
  /// Actualiza una nota.
  Future<ResponseRule<Unit>> updateNote({
    required int id,
    required String title,
    required String content,
  }) => _service.updateNote(id: id, title: title, content: content);

  /// Deletes a note.
  /// Elimina una nota.
  Future<ResponseRule<Unit>> deleteNote(int id) => _service.deleteNote(id);

  /// Fetches all notes.
  /// Obtiene todas las notas.
  Future<ResponseRule<List<NoteDataRule>>> fetchAllNotes() =>
      _service.fetchAllNotes();

  /// Fetches a note by ID.
  /// Obtiene una nota por ID.
  Future<ResponseRule<NoteDataRule>> fetchNoteById(int id) =>
      _service.fetchNoteById(id);
}
