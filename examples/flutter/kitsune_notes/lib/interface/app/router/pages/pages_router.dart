import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_notes/core/core.dart';
import 'package:kitsune_notes/interface/pages/pages.dart';

part 'pages_router.g.dart';

/// Exporta todas las rutas generadas
List<RouteBase> get pagesRouter => $appRoutes;

/// ===============================
/// NOTES (principal)
/// ===============================

@TypedGoRoute<NotesRoute>(path: '/notes', name: 'notes')
class NotesRoute extends GoRouteData with $NotesRoute {
  /// Constructor.
  /// Constructor.
  const NotesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const NotesPage();
  }
}

/// ===============================
/// NOTE DETAIL (detalle de nota)
/// ===============================

@TypedGoRoute<NoteDetailRoute>(path: '/note/detail', name: 'note_detail')
class NoteDetailRoute extends GoRouteData with $NoteDetailRoute {
  /// Constructor.
  /// Constructor.
  const NoteDetailRoute({this.noteId});

  /// Note ID.
  /// ID de la nota.
  final int? noteId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return NoteDetailPage(
      noteId: noteId,
    );
  }
}
