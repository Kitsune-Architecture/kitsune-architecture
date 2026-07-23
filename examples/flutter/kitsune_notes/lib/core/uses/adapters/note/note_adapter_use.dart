import 'package:kitsune_notes/core/rules/data/data_rules.dart';
import 'package:kitsune_notes/core/uses/origins/origins_uses.dart';

/// Adapter use for notes.
/// Uso de adaptador para notas.
class NoteAdapterUse {
  /// Converts a note origin use to a note data rule.
  /// Convierte un uso de origen de nota a una regla de datos de nota.
  static NoteDataRule toDataRule(NoteOriginUse origin) => NoteDataRule.create(
    id: origin.id,
    title: origin.title,
    content: origin.content,
  );
}
