// interface/pages/notes/notes_page.dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_notes/configs/configs.dart';
import 'package:kitsune_notes/interface/app/app.dart' show NoteDetailRoute;
import 'package:kitsune_notes/interface/shared/shared_interface.dart';

/// Page for the notes.
/// Página para las notas.
class NotesPage extends HookConsumerWidget {
  /// Constructor.
  /// Constructor.
  const NotesPage({super.key});

  /// Builds the page.
  /// Construye la página.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesLogicSharedProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notas'),
        leading: IconButton(
          onPressed: () {
            showAboutDialog(
              context: context,
              applicationName: ConstantsConfig.applicationName,
              applicationVersion: ConstantsConfig.applicationVersion,
              applicationLegalese: ConstantsConfig.applicationLegales,
              applicationIcon: Image.asset(
                ConstantsConfig.applicationIcon,
                width: 100,
                height: 100,
              ),
            );
          },
          icon: const Icon(Icons.info),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => const NoteDetailRoute().push<void>(context),
        child: const Icon(Icons.add),
      ),
      body: switch (state) {
        NotesLogicSharedInitial() => const SizedBox.shrink(),
        NotesLogicSharedLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        NotesLogicSharedEmpty() => const Center(
          child: Text('No hay notas aún'),
        ),
        NotesLogicSharedLoaded(:final notes) => ListView.builder(
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return ListTile(
              title: Text(note.title),
              subtitle: Text(
                note.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => NoteDetailRoute(noteId: note.id).push<void>(context),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => ref
                    .read(notesLogicSharedProvider.notifier)
                    .deleteNote(note.id),
              ),
            );
          },
        ),
        NotesLogicSharedFailure(:final message) => Center(
          child: Text('❌ $message'),
        ),
      },
    );
  }
}
