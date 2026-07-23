import 'dart:async';

// interface/pages/note_detail/note_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_notes/interface/app/app.dart' show NotesRoute;
import 'package:kitsune_notes/interface/pages/note_detail/logic/note_detail_logic.dart';
import 'package:kitsune_notes/interface/shared/shared_interface.dart';

/// Page for the note detail.
/// Página para el detalle de la nota.
class NoteDetailPage extends HookConsumerWidget {
  /// Constructor.
  /// Constructor.
  const NoteDetailPage({super.key, this.noteId});

  /// Note ID.
  /// ID de la nota.
  final int? noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noteDetailLogicProvider);

    final titleController = useTextEditingController();
    final contentController = useTextEditingController();
    final isEditing = noteId != null;
    final hasLoadedInitialData = useRef(false);

    useEffect(() {
      if (isEditing && noteId != null) {
        unawaited(
          ref.read(noteDetailLogicProvider.notifier).fetchNoteById(noteId!),
        );
      }
      return null;
    }, [isEditing, noteId]);

    useEffect(() {
      if (state is NoteDetailLogicLoaded && !hasLoadedInitialData.value) {
        titleController.text = state.note.title;
        contentController.text = state.note.content;
        hasLoadedInitialData.value = true;
      }
      return null;
    }, [state]);

    ref.listen(noteDetailLogicProvider, (_, next) {
      if (next is NoteDetailLogicFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ ${next.message}')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar nota' : 'Nueva nota'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: 'Contenido'),
              maxLines: 5,
            ),
            const SizedBox(height: 32),
            if (state is NoteDetailLogicLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: () async {
                  final title = titleController.text.trim();
                  final content = contentController.text.trim();
                  if (isEditing) {
                    await ref
                        .read(noteDetailLogicProvider.notifier)
                        .updateNote(
                          id: noteId!,
                          title: title,
                          content: content,
                        );
                  } else {
                    await ref
                        .read(noteDetailLogicProvider.notifier)
                        .createNote(
                          title: title,
                          content: content,
                        );
                  }
                  await ref.read(notesLogicSharedProvider.notifier).refresh();
                  if (!context.mounted) {
                    return;
                  }
                  final outcome = ref.read(noteDetailLogicProvider);
                  if (outcome is NoteDetailLogicSuccess) {
                    if (context.canPop()) {
                      context.pop<void>();
                    } else {
                      const NotesRoute().go(context);
                    }
                  }
                },
                child: Text(isEditing ? 'Guardar cambios' : 'Crear nota'),
              ),
          ],
        ),
      ),
    );
  }
}
