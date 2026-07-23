import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_notes/interface/app/router/pages/pages_router.dart'
    show NotesRoute, pagesRouter;
export 'pages/pages_router.dart';

/// Router for the app.
/// Router para la app.
final GoRouter appRouter = GoRouter(
  initialLocation: const NotesRoute().location,
  routes: [...pagesRouter],

  debugLogDiagnostics: true,
  errorBuilder: (context, state) =>
      const Scaffold(body: Center(child: Text('Página no encontrada'))),
);
