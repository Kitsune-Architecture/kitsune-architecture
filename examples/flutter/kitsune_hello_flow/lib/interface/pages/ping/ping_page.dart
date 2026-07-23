// interface/pages/ping/ping_page.dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_hello_flow/configs/configs.dart';
import 'package:kitsune_hello_flow/interface/pages/ping/logic/ping_logic.dart';

/// Page for the ping.
/// Página para el ping.
class PingPage extends HookConsumerWidget {
  /// Constructor for the ping page.
  /// Constructor para la página del ping.
  const PingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pingLogicProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitsune Hello Flow'),
        leading: IconButton(
          onPressed: () => showAboutDialog(
            context: context,
            applicationName: ConstantsConfig.applicationName,
            applicationVersion: ConstantsConfig.applicationVersion,
            applicationLegalese: ConstantsConfig.applicationLegales,
            applicationIcon: Image.asset(
              ConstantsConfig.applicationIcon,
              width: 100,
              height: 100,
            ),
          ),
          icon: const Icon(Icons.info),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatusSection(state: state),
            const SizedBox(height: 32),
            _ActionsSection(ref: ref),
          ],
        ),
      ),
    );
  }
}

class _StatusSection extends StatelessWidget {
  /// Constructor for the status section.
  /// Constructor para la sección de estado.
  const _StatusSection({required this.state});

  /// State of the status section.
  /// Estado de la sección de estado.
  final PingLogicState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Estado', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        switch (state) {
          PingLogicInitial() => const Text('Sin actividad'),
          PingLogicLoading() => const CircularProgressIndicator(),
          PingLogicSuccess(:final message) => Text('✅ $message'),
          PingLogicAllPings(:final pings) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: pings.map((p) => Text('✅ ${p.message}')).toList(),
          ),
          PingLogicFailure(:final message) => Text('❌ $message'),
        },
      ],
    );
  }
}

class _ActionsSection extends StatelessWidget {
  /// Ref for the actions section.
  /// Ref para la sección de acciones.
  const _ActionsSection({required this.ref});

  /// Constructor for the actions section.
  /// Constructor para la sección de acciones.
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: () => ref
              .read(pingLogicProvider.notifier)
              .sendPing('ping_${DateTime.now().millisecondsSinceEpoch}'),
          child: const Text('Enviar Ping'),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => ref.read(pingLogicProvider.notifier).fetchAllPings(),
          child: const Text('Obtener Todos'),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => ref.read(pingLogicProvider.notifier).fetchLastPing(),
          child: const Text('Obtener Último'),
        ),
      ],
    );
  }
}
