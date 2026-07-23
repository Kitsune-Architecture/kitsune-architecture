/// Data rule for notes.
/// Regla de datos para notas.
class NoteDataRule {
  /// Constructor.
  /// Constructor.
  const NoteDataRule._({
    required this.id,
    required this.title,
    required this.content,
  });

  /// Creates a new note.
  /// Crea una nueva nota.
  factory NoteDataRule.create({
    required int id,
    required String title,
    required String content,
  }) => NoteDataRule._(id: id, title: title, content: content);

  /// Restores a note.
  /// Restaura una nota.
  factory NoteDataRule.restore({
    required int id,
    required String title,
    required String content,
  }) => NoteDataRule._(id: id, title: title, content: content);

  /// ID of the note.
  /// ID de la nota.
  final int id;

  /// Title of the note.
  /// Título de la nota.
  final String title;

  /// Content of the note.
  /// Contenido de la nota.
  final String content;

  /// Copies a note.
  /// Copia una nota.
  NoteDataRule copyWith({int? id, String? title, String? content}) =>
      NoteDataRule._(
        id: id ?? this.id,
        title: title ?? this.title,
        content: content ?? this.content,
      );
}
