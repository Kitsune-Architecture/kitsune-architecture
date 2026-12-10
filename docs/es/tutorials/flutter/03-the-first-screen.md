---
title: "Etapa 2 · La primera pantalla"
version: "1.0"
spec: "2.1"
---
# Etapa 2 · La primera pantalla

> **Base**: [`interface/`](../../spec/04-structure.md#44-interface). **Norma**: [las piezas y sus niveles](../../implementations/flutter/kitsune-flutter.md#las-piezas-y-sus-niveles) y [los nombres](../../implementations/flutter/kitsune-flutter.md#los-nombres-el-dueño-va-en-el-nombre).

**Objetivo**: conectar el cerebro a una pantalla que funcione de verdad. Al terminar, la app enseña la lista de proyectos, deja crear y borrar, y dice con una frase clara por qué algo no se pudo hacer. Empieza `interface/`, la única capa que depende de Flutter.

```text
interface/
├── app/                       El widget raíz y el router
├── layouts/home/pages/projects/
│   ├── logic/projects/        ProjectsLogicHome: el estado de la pantalla
│   ├── views/project_list/    ProjectListViewProjectsHome: la lista
│   └── projects_page_home.dart
└── shared/
    ├── injections/            El único sitio que decide qué service se usa
    ├── helpers/failures/      Las frases de los fallos
    └── extensions/failure/    Avisar de un fallo
```

La pantalla de proyectos ya vive dentro de un layout, `home`, que llega en la [etapa 6](07-the-layout.md). Por ahora, basta con saber que es una **página**.

## Conectar las piezas: el injection

> **Norma**: [`shared/` y los injections](../../implementations/flutter/kitsune-flutter.md#shared-y-los-injections).

`interface/` nunca crea un service. **Hay un solo sitio que decide qué implementación se usa: el injection**, en `shared/injections/`. El resto de la interfaz pide el consumer desde ahí, sin saber cómo está hecho por dentro. Así se puede cambiar la implementación —o usar un doble en las pruebas, [etapa 7](08-the-tests.md)— sin tocar ninguna pantalla.

<!-- include kitsune_task_flow:lib/interface/shared/injections/projects/projects_injection_shared.dart -->
```dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';

/// Inyección del dominio de proyectos (composition root).
///
/// Único lugar de `interface/` donde se decide la implementación concreta del
/// service: crea el `ProjectsConsumerRule` con su `ProjectsServiceUse` (R14).
/// El día que el service local se cambie por uno en línea, cambia este archivo
/// y ninguna pantalla se entera.
final projectsInjectionProvider = Provider<ProjectsConsumerRule>((ref) {
  return ProjectsConsumerRule(service: ProjectsServiceUse());
});
```

## El estado de la pantalla: la lógica

Una pantalla necesita saber **en qué situación está**: cargando, sin proyectos, con proyectos o con un fallo. Esa parte es **la lógica**. No decide reglas de negocio —eso es de `core/`—: pide las operaciones por el injection, lee la respuesta con `.resolve()` y guarda el estado.

**Los estados son una clase sellada** con el dueño en el nombre: `StateProjectsHome`, y debajo `LoadingProjectsHome`, `EmptyProjectsHome`, `LoadedProjectsHome` y `FailureProjectsHome`. **El estado de fallo lleva el fallo, no una frase**: la frase la escribe quien pinta.

<!-- include kitsune_task_flow:lib/interface/layouts/home/pages/projects/logic/projects/projects_logic_home.dart#logic -->
```dart
/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` por su injection y traduce la respuesta
/// universal a estados con `.resolve()`. No decide negocio: eso vive en `core/`.
@riverpod
class ProjectsLogicHome extends _$ProjectsLogicHome {
  ProjectsConsumerRule get _consumer => ref.read(projectsInjectionProvider);

  @override
  StateProjectsHome build() {
    unawaited(fetchAll());
    return const LoadingProjectsHome();
  }

  /// Carga todos los proyectos.
  Future<void> fetchAll() async {
    final result = await _consumer.fetchAll();
    if (!ref.mounted) {
      return;
    }
    state = result.resolve<StateProjectsHome>(
      onSuccess: (data, _) => data.isEmpty
          ? const EmptyProjectsHome()
          : LoadedProjectsHome(projects: data),
      onFailure: (failure) => FailureProjectsHome(failure: failure),
    );
  }

  /// Crea un proyecto. Devuelve el fallo, o `null` si salió bien.
  Future<FailuresResponseRule?> create(String name) async =>
      _refreshing(await _consumer.create(name));

  /// Elimina un proyecto y sus tareas. Devuelve el fallo, o `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _refreshing(await _consumer.delete(id));

  /// Si salió bien, vuelve a cargar la lista.
  Future<FailuresResponseRule?> _refreshing<T>(ResponseRule<T> result) =>
      result.resolve<Future<FailuresResponseRule?>>(
        onSuccess: (_, _) async {
          await fetchAll();
          return null;
        },
        onFailure: (failure) async => failure,
      );
}
```

**La lógica vive en su pantalla**, en `projects/logic/projects/`, porque solo la usa esa pantalla. Si la usaran varias, iría a `shared/`.

## La página y su vista

La **página** es una sola ruta, compuesta de **vistas**. Aquí, la página pone la barra, el botón de crear y una vista: la lista.

![La lista de proyectos, en angosto](images/projects_narrow.png)

**La vista lee la lógica** y pinta cada estado. Lo que no es una pieza —la columna, el relleno— se queda en su `build`; lo que sí lo es tiene nombre de nivel: **una sub-vista** por cada región que la persona reconoce (el fallo, la lista) y **una parte** para lo que se repite (la fila). **La parte no lee la lógica**: recibe lo que enseña y avisa de lo que se pulsa.

<!-- include kitsune_task_flow:lib/interface/layouts/home/pages/projects/views/project_list/project_list_view_projects_home.dart#view -->
```dart
/// La lista de proyectos. **Lee la lógica** y pinta su estado; sus filas
/// reciben lo que enseñan.
class ProjectListViewProjectsHome extends ConsumerWidget {
  /// Constructor.
  const ProjectListViewProjectsHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    projectsLogicHomeProvider,
  )) {
    LoadingProjectsHome() => const Center(child: CircularProgressIndicator()),
    EmptyProjectsHome() => const MessageComponentShared(
      icon: Icons.folder_open_outlined,
      message: 'No hay proyectos aún',
    ),
    FailureProjectsHome(:final failure) => _failureSubViewProjectList(
      ref,
      failure,
    ),
    LoadedProjectsHome(:final projects) => _listSubViewProjectList(
      ref,
      projects,
    ),
  };
}

/// El fallo de la carga, con su frase y la opción de reintentar.
Widget _failureSubViewProjectList(
  WidgetRef ref,
  FailuresResponseRule failure,
) => MessageComponentShared(
  icon: Icons.error_outline,
  message: FailuresHelperShared.sentence(failure),
  action: FilledButton(
    onPressed: () => ref.read(projectsLogicHomeProvider.notifier).fetchAll(),
    child: const Text('Reintentar'),
  ),
);

/// La lista: una fila por proyecto.
Widget _listSubViewProjectList(
  WidgetRef ref,
  List<ProjectsDataRule> projects,
) => ListView.builder(
  itemCount: projects.length,
  itemBuilder: (context, index) {
    final project = projects[index];
    return _RowPartViewList(
      name: project.name,
      created: project.createdAt.label,
      onOpen: () => context.pushNamed(
        ProjectDetailPage.name,
        pathParameters: {'projectId': '${project.id}'},
      ),
      onDelete: () async {
        final failure = await ref
            .read(projectsLogicHomeProvider.notifier)
            .delete(project.id);
        if (context.mounted) {
          context.showFailure(failure);
        }
      },
    );
  },
);

/// Una fila de la lista: se repite, así que es una parte. No lee la lógica:
/// recibe lo que enseña y avisa de lo que se pulsa.
class _RowPartViewList extends StatelessWidget {
  const _RowPartViewList({
    required this.name,
    required this.created,
    required this.onOpen,
    required this.onDelete,
  });

  final String name;
  final String created;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.folder_outlined),
    title: Text(name),
    subtitle: Text('Creado: $created'),
    onTap: onOpen,
    trailing: IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: 'Eliminar',
      onPressed: onDelete,
    ),
  );
}
```

> **Norma**: [cada vista, su biblioteca](../../implementations/flutter/kitsune-flutter.md#cada-vista-su-biblioteca) y [clase, método o función](../../implementations/flutter/kitsune-flutter.md#clase-método-o-función-lo-dice-lo-que-la-pieza-necesita). Las sub-vistas de esta vista son **funciones** porque no necesitan nada de su vista; la fila es **una clase privada** de su biblioteca, así que nadie de fuera puede usarla.

Cuando no hay proyectos, la vista pinta un **componente**: `MessageComponentShared`, que no lee nada y se reutiliza en varias pantallas.

![Sin proyectos: un componente](images/projects_empty.png)

## Crear, y decir por qué no se pudo

La página pide el nombre con un **diálogo** compartido y le pasa el resultado a la lógica. **La lógica devuelve el fallo, o `null` si salió bien**, y la página avisa de él:

<!-- include kitsune_task_flow:lib/interface/layouts/home/pages/projects/projects_page_home.dart#create -->
```dart
/// Pide el nombre y crea el proyecto. **Qué falló lo dice el ayudante de los
/// fallos**, a partir del tipo y la clave que da `core/`.
Future<void> _create(BuildContext context, WidgetRef ref) async {
  final name = await TextDialogShared.open(
    context,
    title: 'Nuevo proyecto',
    label: 'Nombre',
    confirm: 'Crear',
  );
  if (name == null) {
    return;
  }
  final failure = await ref
      .read(projectsLogicHomeProvider.notifier)
      .create(name);
  if (context.mounted) {
    context.showFailure(failure);
  }
}
```

![El diálogo de shared/ que pide el nombre](images/new_project.png)

## La frase de un fallo: el ayudante

> **Norma**: [los fallos: la clave y la frase](../../implementations/flutter/kitsune-flutter.md#los-fallos-la-clave-y-la-frase).

**La frase la escribe la interfaz, en un solo sitio**: `FailuresHelperShared`. Resuelve **primero por el tipo refinado**, que lleva sus datos; **después por la clave**, con un `switch` exhaustivo por dominio, y **al final por la frase general de cada tipo**, que es la de un fallo sin clave. Si un dominio añade un código y nadie le escribe su frase, **no compila**.

<!-- include kitsune_task_flow:lib/interface/shared/helpers/failures/failures_helper_shared.dart#helper -->
```dart
/// **La frase de un fallo**, escrita por la interfaz (§5.3).
///
/// `core/` dice **por qué** falló: con el tipo del fallo (uno refinado lleva sus
/// datos en sus campos) o con **el código de su dominio**. Aquí se resuelve
/// **primero por el tipo refinado, después por el código y al final por la frase
/// general de cada uno de los cinco tipos**, que es lo que dice un fallo sin
/// clave. Los `switch` son exhaustivos: un código nuevo sin su frase no compila.
///
/// **Nunca se lee `message`**: es técnico, para el registro.
abstract final class FailuresHelperShared {
  /// Lo que se le dice a la persona de [failure].
  static String sentence(FailuresResponseRule failure) {
    if (_withData(failure) case final said?) {
      return said;
    }
    if (failure.key case final key?) {
      if (ofKey(key) case final said?) {
        return said;
      }
    }
    return general(failure);
  }

  /// La frase de [key], o `null` si ningún dominio la declara.
  static String? ofKey(KeyFailuresResponseRule key) => switch (key) {
    KeyProjectsDataRule() => _projects(key),
    KeyTasksDataRule() => _tasks(key),
    _ => null,
  };

  /// La frase general de cada tipo: lo que dice un fallo sin clave.
  static String general(FailuresResponseRule failure) => switch (failure) {
    NotFoundFailuresResponseRule() => 'Lo que se busca ya no está.',
    ValidationFailuresResponseRule() => 'Hay un dato que no es válido.',
    ConflictFailuresResponseRule() => 'Ahora mismo no se puede hacer.',
    UnauthorizedFailuresResponseRule() => 'No hay permiso para hacerlo.',
    InfrastructureFailuresResponseRule() =>
      'No se pudieron leer o guardar los datos.',
  };

  /// Las frases de los tipos refinados, que llevan datos.
  static String? _withData(FailuresResponseRule failure) => switch (failure) {
    TooLongValidationFailuresResponseRule(:final key, :final limit) =>
      switch (key) {
        KeyProjectsDataRule.nameTooLong =>
          'Un nombre no pasa de $limit caracteres.',
        KeyTasksDataRule.titleTooLong =>
          'Un título no pasa de $limit caracteres.',
        _ => 'Es demasiado largo: no pasa de $limit caracteres.',
      },
    _ => null,
  };

  static String _projects(KeyProjectsDataRule key) => switch (key) {
    KeyProjectsDataRule.notFound => 'El proyecto ya no existe.',
    KeyProjectsDataRule.nameEmpty => 'Un proyecto necesita un nombre.',
    KeyProjectsDataRule.nameTooLong => 'El nombre es demasiado largo.',
    KeyProjectsDataRule.nameTaken => 'Ya hay un proyecto con ese nombre.',
  };

  static String _tasks(KeyTasksDataRule key) => switch (key) {
    KeyTasksDataRule.notFound => 'La tarea ya no existe.',
    KeyTasksDataRule.titleEmpty => 'Una tarea necesita un título.',
    KeyTasksDataRule.titleTooLong => 'El título es demasiado largo.',
  };
}
```

Y una extensión de `shared/` lo enseña en un `SnackBar`, para que ninguna pantalla lo repita:

<!-- include kitsune_task_flow:lib/interface/shared/extensions/failure/failure_extension_shared.dart -->
```dart
import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/helpers/helpers_shared.dart';

/// Avisa de un fallo con un `SnackBar`, con la frase del ayudante de los fallos.
extension FailureExtensionShared on BuildContext {
  /// Enseña la frase de [failure], si hay fallo y la pantalla sigue montada.
  void showFailure(FailuresResponseRule? failure) {
    if (failure == null || !mounted) {
      return;
    }
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(content: Text(FailuresHelperShared.sentence(failure))),
    );
  }
}
```

Así, un nombre repetido que nació en `core/` como `ConflictFailuresResponseRule.keyed(KeyProjectsDataRule.nameTaken)` llega a la persona como una frase que entiende:

![El fallo con clave, dicho por la interfaz](images/name_taken.png)
