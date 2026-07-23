// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_detail_logic.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for the note detail logic.
/// Proveedor para la lógica del detalle de la nota.

@ProviderFor(NoteDetailLogic)
final noteDetailLogicProvider = NoteDetailLogicProvider._();

/// Provider for the note detail logic.
/// Proveedor para la lógica del detalle de la nota.
final class NoteDetailLogicProvider
    extends $NotifierProvider<NoteDetailLogic, NoteDetailLogicState> {
  /// Provider for the note detail logic.
  /// Proveedor para la lógica del detalle de la nota.
  NoteDetailLogicProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noteDetailLogicProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noteDetailLogicHash();

  @$internal
  @override
  NoteDetailLogic create() => NoteDetailLogic();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoteDetailLogicState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoteDetailLogicState>(value),
    );
  }
}

String _$noteDetailLogicHash() => r'6a79c948e46767d4c14e02a455d6acd04d9faeb2';

/// Provider for the note detail logic.
/// Proveedor para la lógica del detalle de la nota.

abstract class _$NoteDetailLogic extends $Notifier<NoteDetailLogicState> {
  NoteDetailLogicState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<NoteDetailLogicState, NoteDetailLogicState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoteDetailLogicState, NoteDetailLogicState>,
              NoteDetailLogicState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
