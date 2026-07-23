import 'package:kitsune_notes/core/infra/infra_core.dart';

/// Origin use for notes.
/// Uso de origen para notas.
class NoteOriginUse {
  /// Constructor.
  /// Constructor.
  const NoteOriginUse({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a new note origin use.
  /// Crea un nuevo uso de origen para una nota.
  factory NoteOriginUse.fromRow(NoteTableData row) => NoteOriginUse(
    id: row.id,
    title: row.title,
    content: row.content,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  /// ID of the note.
  /// ID de la nota.
  final int id;

  /// Title of the note.
  /// Título de la nota.
  final String title;

  /// Content of the note.
  /// Contenido de la nota.
  final String content;

  /// Created at.
  /// Creado en.
  final DateTime createdAt;

  /// Updated at.
  /// Actualizado en.
  final DateTime updatedAt;
}
