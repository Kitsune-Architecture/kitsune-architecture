import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_notes/core/core.dart';

/// Provider for the note injection.
/// Proveedor para la inyección de nota.
final noteInjectionProvider = Provider<NoteConsumerRule>((ref) {
  /// Return the note consumer rule.
  /// Retorna la regla de consumidor de nota.
  return NoteConsumerRule(service: NoteServiceUse());
});
