import 'package:flutter/material.dart';
import 'package:kitsune_notes/interface/app/router/router_app.dart';
export 'router/router_app.dart';

/// Application entry point (composite barrel).
/// Punto de entrada de la aplicación (barrel compuesto).
class App extends StatelessWidget {
  /// Creates the root app widget.
  /// Crea el widget raíz de la app.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'kitsune_notes',
      routerConfig: appRouter,
    );
  }
}
