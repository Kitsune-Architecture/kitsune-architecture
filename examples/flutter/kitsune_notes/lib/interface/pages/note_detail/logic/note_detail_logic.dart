// interface/pages/note_detail/logic/note_detail_logic.dart
import 'package:kitsune_notes/core/core.dart';
import 'package:kitsune_notes/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'note_detail_logic.g.dart';

/// State for the note detail logic.
/// Estado para la lógica del detalle de la nota.
sealed class NoteDetailLogicState {
  /// Constructor.
  /// Constructor.
  const NoteDetailLogicState();
}

/// Initial state for the note detail logic.
/// Estado inicial para la lógica del detalle de la nota.
class NoteDetailLogicInitial extends NoteDetailLogicState {
  /// Constructor.
  /// Constructor.
  const NoteDetailLogicInitial();
}

/// Loading state for the note detail logic.
/// Estado de carga para la lógica del detalle de la nota.
class NoteDetailLogicLoading extends NoteDetailLogicState {
  /// Constructor.
  /// Constructor.
  const NoteDetailLogicLoading();
}

/// Loaded state for the note detail logic.
/// Estado de carga completada para la lógica del detalle de la nota.
class NoteDetailLogicLoaded extends NoteDetailLogicState {
  /// Constructor.
  /// Constructor.
  const NoteDetailLogicLoaded({required this.note});

  /// Note.
  /// Nota.
  final NoteDataRule note;
}

/// Success state for the note detail logic.
/// Estado de éxito para la lógica del detalle de la nota.
class NoteDetailLogicSuccess extends NoteDetailLogicState {
  /// Constructor.
  /// Constructor.
  const NoteDetailLogicSuccess();
}

/// Failure state for the note detail logic.
/// Estado de fallo para la lógica del detalle de la nota.
class NoteDetailLogicFailure extends NoteDetailLogicState {
  /// Constructor.
  /// Constructor.
  const NoteDetailLogicFailure({required this.message});

  /// Message.
  /// Mensaje.
  final String message;
}

/// Provider for the note detail logic.
/// Proveedor para la lógica del detalle de la nota.
@riverpod
class NoteDetailLogic extends _$NoteDetailLogic {
  /// Consumer the note.
  /// Consumidor de la nota.
  late final NoteConsumerRule _consumer;

  @override
  NoteDetailLogicState build() {
    _consumer = ref.read(noteInjectionProvider);
    return const NoteDetailLogicInitial();
  }

  /// Fetch a note by ID.
  /// Obtiene una nota por ID.
  Future<void> fetchNoteById(int id) async {
    state = const NoteDetailLogicLoading();
    final result = await _consumer.fetchNoteById(id);
    state = result.resolve(
      onSuccess: (data, _) => NoteDetailLogicLoaded(note: data),
      onFailure: (message, _) => NoteDetailLogicFailure(message: message),
    );
  }

  /// Create a note.
  /// Crea una nota.
  Future<void> createNote({
    required String title,
    required String content,
  }) async {
    state = const NoteDetailLogicLoading();
    final result = await _consumer.createNote(
      title: title,
      content: content,
    );
    state = result.resolve(
      onSuccess: (_, _) => const NoteDetailLogicSuccess(),
      onFailure: (message, _) => NoteDetailLogicFailure(message: message),
    );
  }

  /// Update a note.
  /// Actualiza una nota.
  Future<void> updateNote({
    required int id,
    required String title,
    required String content,
  }) async {
    state = const NoteDetailLogicLoading();
    final result = await _consumer.updateNote(
      id: id,
      title: title,
      content: content,
    );
    state = result.resolve(
      onSuccess: (_, _) => const NoteDetailLogicSuccess(),
      onFailure: (message, _) => NoteDetailLogicFailure(message: message),
    );
  }
}
