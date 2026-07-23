import 'package:kitsune_hello_flow/core/core.dart';
import 'package:kitsune_hello_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ping_logic.g.dart';

/// State of the ping logic.
/// Estado de la lógica del ping.
sealed class PingLogicState {
  /// Constructor for the ping logic state.
  /// Constructor para el estado de la lógica del ping.
  const PingLogicState();
}

/// Initial state of the ping logic.
/// Estado inicial de la lógica del ping.
class PingLogicInitial extends PingLogicState {
  /// Constructor for the ping logic initial state.
  /// Constructor para el estado inicial de la lógica del ping.
  const PingLogicInitial();
}

/// Loading state of the ping logic.
/// Estado de carga de la lógica del ping.
class PingLogicLoading extends PingLogicState {
  /// Constructor for the ping logic loading state.
  /// Constructor para el estado de carga de la lógica del ping.
  const PingLogicLoading();
}

/// Success state of the ping logic.
/// Estado de éxito de la lógica del ping.
class PingLogicSuccess extends PingLogicState {
  /// Constructor for the ping logic success state.
  /// Constructor para el estado de éxito de la lógica del ping.
  const PingLogicSuccess({required this.message});

  /// Message of the ping logic success state.
  /// Mensaje del estado de éxito de la lógica del ping.
  final String message;
}

/// All pings state of the ping logic.
/// Estado de todos los pings de la lógica del ping.
class PingLogicAllPings extends PingLogicState {
  /// Constructor for the ping logic all pings state.
  /// Constructor para el estado de todos los pings de la lógica del ping.
  const PingLogicAllPings({required this.pings});

  /// Pings of the ping logic all pings state.
  /// Pings del estado de todos los pings de la lógica del ping.
  final List<PingDataRule> pings;
}

/// Failure state of the ping logic.
/// Estado de fallo de la lógica del ping.
class PingLogicFailure extends PingLogicState {
  /// Constructor for the ping logic failure state.
  /// Constructor para el estado de fallo de la lógica del ping.
  const PingLogicFailure({required this.message});

  /// Message of the ping logic failure state.
  /// Mensaje del estado de fallo de la lógica del ping.
  final String message;
}

/// Logic for the ping.
/// Lógica para el ping.
@riverpod
class PingLogic extends _$PingLogic {
  /// Consumer for the ping.
  /// Consumidor para el ping.
  PingConsumerRule get _consumer => ref.read(pingInjectionProvider);

  @override
  PingLogicState build() => const PingLogicInitial();

  /// Send a ping.
  /// Enviar un ping.
  Future<void> sendPing(String message) async {
    state = const PingLogicLoading();
    final result = await _consumer.sendPing(message);
    state = result.resolve(
      onSuccess: (_, _) => const PingLogicSuccess(message: 'Ping enviado'),
      onFailure: (message, _) => PingLogicFailure(message: message),
    );
  }

  /// Fetch all pings.
  /// Obtener todos los pings.
  Future<void> fetchAllPings() async {
    state = const PingLogicLoading();
    final result = await _consumer.fetchAllPings();
    state = result.resolve(
      onSuccess: (data, _) => PingLogicAllPings(pings: data),
      onFailure: (message, _) => PingLogicFailure(message: message),
    );
  }

  /// Fetch the last ping.
  /// Obtener el último ping.
  Future<void> fetchLastPing() async {
    state = const PingLogicLoading();
    final result = await _consumer.fetchLastPing();
    state = result.resolve(
      onSuccess: (data, _) => PingLogicSuccess(message: data.message),
      onFailure: (message, _) => PingLogicFailure(message: message),
    );
  }
}
