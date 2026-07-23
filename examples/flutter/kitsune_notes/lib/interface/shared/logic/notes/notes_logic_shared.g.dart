// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_logic_shared.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for the notes logic.
/// Proveedor para la lógica de las notas.

@ProviderFor(NotesLogicShared)
final notesLogicSharedProvider = NotesLogicSharedProvider._();

/// Provider for the notes logic.
/// Proveedor para la lógica de las notas.
final class NotesLogicSharedProvider
    extends $NotifierProvider<NotesLogicShared, NotesLogicSharedState> {
  /// Provider for the notes logic.
  /// Proveedor para la lógica de las notas.
  NotesLogicSharedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesLogicSharedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesLogicSharedHash();

  @$internal
  @override
  NotesLogicShared create() => NotesLogicShared();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesLogicSharedState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotesLogicSharedState>(value),
    );
  }
}

String _$notesLogicSharedHash() => r'900f22bd1980affc8a4dbecd865156cbd06991c1';

/// Provider for the notes logic.
/// Proveedor para la lógica de las notas.

abstract class _$NotesLogicShared extends $Notifier<NotesLogicSharedState> {
  NotesLogicSharedState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<NotesLogicSharedState, NotesLogicSharedState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotesLogicSharedState, NotesLogicSharedState>,
              NotesLogicSharedState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
