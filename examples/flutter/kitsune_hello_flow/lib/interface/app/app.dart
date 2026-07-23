import 'package:flutter/material.dart';
import 'package:kitsune_hello_flow/interface/pages/pages.dart';

/// Application entry point (composite barrel).
/// Punto de entrada de la aplicación (barrel compuesto).
class App extends StatelessWidget {
  /// Creates the root app widget.
  /// Crea el widget raíz de la app.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'kitsune_hello_flow', home: PingPage());
  }
}
