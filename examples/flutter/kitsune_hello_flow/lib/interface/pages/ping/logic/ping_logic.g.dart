// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ping_logic.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PingLogic)
final pingLogicProvider = PingLogicProvider._();

final class PingLogicProvider
    extends $NotifierProvider<PingLogic, PingLogicState> {
  PingLogicProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pingLogicProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pingLogicHash();

  @$internal
  @override
  PingLogic create() => PingLogic();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PingLogicState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PingLogicState>(value),
    );
  }
}

String _$pingLogicHash() => r'fee504fead9ae887f06aaf899edea6a621135e45';

abstract class _$PingLogic extends $Notifier<PingLogicState> {
  PingLogicState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<PingLogicState, PingLogicState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PingLogicState, PingLogicState>,
              PingLogicState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
