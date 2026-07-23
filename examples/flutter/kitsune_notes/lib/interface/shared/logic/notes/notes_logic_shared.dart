import 'dart:async';
import 'package:kitsune_notes/core/core.dart';
import 'package:kitsune_notes/interface/shared/injections/injections_shared.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notes_logic_shared.g.dart';

/// State for the notes logic.
/// Estado para la lógica de las notas.
sealed class NotesLogicSharedState {
  /// Constructor.
  /// Constructor.
  const NotesLogicSharedState();
}

/// Initial state for the notes logic.
/// Estado inicial para la lógica de las notas.
class NotesLogicSharedInitial extends NotesLogicSharedState {
  /// Constructor.
  /// Constructor.
  const NotesLogicSharedInitial();
}

/// Loading state for the notes logic.
/// Estado de carga para la lógica de las notas.
class NotesLogicSharedLoading extends NotesLogicSharedState {
  /// Constructor.
  /// Constructor.
  const NotesLogicSharedLoading();
}

/// Loaded state for the notes logic.
/// Estado de carga para la lógica de las notas.
class NotesLogicSharedLoaded extends NotesLogicSharedState {
  /// Constructor.
  /// Constructor.
  const NotesLogicSharedLoaded({required this.notes});

  /// Constructor.
  /// Constructor.
  final List<NoteDataRule> notes;
}

/// Empty state for the notes logic.
/// Estado vacío para la lógica de las notas.
class NotesLogicSharedEmpty extends NotesLogicSharedState {
  /// Constructor.
  /// Constructor.
  const NotesLogicSharedEmpty();
}

/// Failure state for the notes logic.
/// Estado de fallo para la lógica de las notas.
class NotesLogicSharedFailure extends NotesLogicSharedState {
  /// Constructor.
  /// Constructor.
  const NotesLogicSharedFailure({required this.message});

  /// Message.
  /// Mensaje.
  final String message;
}

/// Provider for the notes logic.
/// Proveedor para la lógica de las notas.
@riverpod
class NotesLogicShared extends _$NotesLogicShared {
  late final NoteConsumerRule _consumer;

  @override
  NotesLogicSharedState build() {
    _consumer = ref.read(noteInjectionProvider);

    /// Fetch all notes.
    /// Obtiene todas las notas.
    unawaited(fetchAllNotes());

    /// Return the initial state.
    /// Retorna el estado inicial.
    return const NotesLogicSharedInitial();
  }

  /// Fetch all notes.
  /// Obtiene todas las notas.
  Future<void> fetchAllNotes() async {
    state = const NotesLogicSharedLoading();
    final result = await _consumer.fetchAllNotes();
    state = result.resolve(
      onSuccess: (data, _) => data.isEmpty
          ? const NotesLogicSharedEmpty()
          : NotesLogicSharedLoaded(notes: data),
      onFailure: (message, _) => NotesLogicSharedFailure(message: message),
    );
  }

  /// Delete a note.
  /// Elimina una nota.
  Future<void> deleteNote(int id) async {
    /// Set the loading state.
    /// Establece el estado de carga.
    state = const NotesLogicSharedLoading();
    final result = await _consumer.deleteNote(id);
    result.resolve(
      onSuccess: (_, _) => fetchAllNotes(),
      onFailure: (message, _) =>
          state = NotesLogicSharedFailure(message: message),
    );
  }

  /// Refresh the notes.
  /// Refresca las notas.
  Future<void> refresh() async {
    await fetchAllNotes();
  }
}
