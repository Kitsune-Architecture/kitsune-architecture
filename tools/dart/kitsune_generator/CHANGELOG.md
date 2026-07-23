## 0.0.1

* **English:** Default CLI uses `UniversalGen`: shared `configs/` + `core/` via `KitsuneLayersGenerator`, empty `interface.dart` barrel, framework-agnostic `lib/main.dart`, and `test/kitsune_architecture_smoke_test.dart`. The `flutter` subcommand uses `FlutterGen` for the full Flutter interface, `main.dart` with `runApp`, and `test/widget_test.dart`.
* **Español:** El CLI por defecto usa `UniversalGen`: `configs/` + `core/` compartidos vía `KitsuneLayersGenerator`, barrel vacío `interface.dart`, `lib/main.dart` agnóstico al framework y `test/kitsune_architecture_smoke_test.dart`. El subcomando `flutter` usa `FlutterGen` para la interface Flutter completa, `main.dart` con `runApp` y `test/widget_test.dart`.
