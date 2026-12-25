---
title: "Etapa 3 · Lo que responde"
version: "1.0"
spec: "3.0"
---
# Etapa 3 · Lo que responde

> **Pantallas**: [qué se hidrata](08-jaspr-and-dart.md#74-qué-se-hidrata), [dónde vive el estado](08-jaspr-and-dart.md#732-dónde-vive-el-estado) y [los estilos](08-jaspr-and-dart.md#76-los-estilos).

**Objetivo**: que la lista de tareas de un proyecto se pueda filtrar por estado, en el navegador. Al terminar, la página sigue llegando generada, y solo la lista trae código detrás.

## 3.1 Por defecto, nada

**Lo que se genera llega como HTML, sin código detrás.** Una página entera que respondiera en el navegador mandaría todo su código compilado, aunque solo una pieza responda a algo. Y no podría esperar a sus datos al generar, porque `AsyncStatelessComponent` solo existe al generar.

Así que **`@client` se pone solo en la pieza interactiva más alta** de cada parte que lo necesite: aquí, la lista de tareas con su filtro. Sus hijos se hidratan con ella y no llevan la anotación.

## 3.2 Lo que cruza al navegador

Los parámetros de una pieza `@client` **se escriben en el HTML al generar y se leen al hidratar**. Así que solo pueden ser tipos simples (`String`, `int`, `bool`, `List`, `Map`) o **un tipo de `interface/` con su `@encoder` y su `@decoder`**.

**Nunca un data rule.** Ponerle `@encoder` a `TasksDataRule` lo ataría a Jaspr, y los data rules no conocen ningún framework. **La forma en que se entrega un dato es de la interfaz**, así que la interfaz tiene su propio tipo para la tarea que viaja:

<!-- include kitsune_task_board:lib/interface/layouts/board/pages/project/views/tasks/tasks_view_project_board.dart#item -->
```dart
/// Una tarea como la recibe lo que se hidrata: **un tipo de `interface/`**,
/// con su `@encoder` y su `@decoder`, y nunca el data rule (Kitsune para
/// Jaspr, *Qué se hidrata*).
class ItemTasksProjectBoard {
  const ItemTasksProjectBoard({
    required this.title,
    required this.status,
    required this.label,
  });

  @decoder
  factory ItemTasksProjectBoard.fromJson(Map<String, Object?> json) =>
      ItemTasksProjectBoard(
        title: json['title']! as String,
        status: json['status']! as String,
        label: json['label']! as String,
      );

  final String title;

  /// El código de su estado: `todo`, `doing` o `done`.
  final String status;

  /// Cómo se nombra su estado.
  final String label;

  @encoder
  Map<String, Object?> toJson() => {
    'title': title,
    'status': status,
    'label': label,
  };
}
```

Lleva el código del estado, para el color, y su nombre ya decidido. Quien lo construye es la página que vimos en la etapa 2: lee los campos del data rule y le pasa a la lista solo eso.

## 3.3 El estado de una sola pieza

**Qué estado se está mirando** solo le importa a la lista: no lo lee nadie más ni coordina nada. Es estado efímero, como el de un widget de Flutter, y **vive en el `State` de la pieza**, no en una lógica.

<!-- include kitsune_task_board:lib/interface/layouts/board/pages/project/views/tasks/tasks_view_project_board.dart#view -->
```dart
/// Las tareas de un proyecto, con un filtro por estado.
///
/// **Qué estado se está mirando es estado de esta sola pieza**: no coordina
/// nada ni lo lee nadie más, así que vive en su `State` y no en una lógica
/// (Jaspr y Dart, *Dónde vive el estado*). Sin el navegador, se ven
/// todas.
@client
class TasksViewProjectBoard extends StatefulComponent {
  const TasksViewProjectBoard({
    required this.tasks,
    required this.statuses,
    required this.all,
    required this.filter,
    required this.empty,
    required this.showAll,
    super.key,
  });

  final List<ItemTasksProjectBoard> tasks;

  /// Cada estado por su código, con su nombre, en orden.
  final Map<String, String> statuses;
  final String all;
  final String filter;
  final String empty;

  /// Lo que dice el botón que quita el filtro cuando no queda ninguna.
  final String showAll;

  @override
  State<TasksViewProjectBoard> createState() => _TasksViewProjectBoardState();

  @css
  static List<StyleRule> get styles => [
    css('.tasks-view-project-board__filter').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.5rem',
        'margin-bottom': '1rem',
      },
    ),
    css('.tasks-view-project-board__list')
        .styles(raw: {'margin': '0', 'padding': '0', 'list-style': 'none'}),
    css('.tasks-view-project-board__list li').styles(
      raw: {
        'display': 'flex',
        'align-items': 'center',
        'justify-content': 'space-between',
        'gap': '1rem',
        'padding': '0.8rem 0',
        'border-bottom': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.tasks-view-project-board__empty')
        .styles(raw: {'color': StylesConstantConfig.textSoft}),
  ];
}

class _TasksViewProjectBoardState extends State<TasksViewProjectBoard> {
  /// El estado que se mira, o `null` para todas.
  String? _status;

  void _show(String? code) => setState(() => _status = code);

  @override
  Component build(BuildContext context) {
    final shown = [
      for (final t in component.tasks)
        if (_status == null || t.status == _status) t,
    ];
    return section(classes: 'tasks-view-project-board', [
      div(
        classes: 'tasks-view-project-board__filter',
        attributes: {'role': 'group', 'aria-label': component.filter},
        [
          _button(null, component.all),
          for (final MapEntry(key: code, value: name)
              in component.statuses.entries)
            _button(code, name),
        ],
      ),
      if (shown.isEmpty)
        div(classes: 'tasks-view-project-board__empty', [
          p([.text(component.empty)]),
          ButtonComponentShared(
            label: component.showAll,
            onPressed: () => _show(null),
          ),
        ])
      else
        ul(classes: 'tasks-view-project-board__list', [
          for (final t in shown)
            li([
              span([.text(t.title)]),
              StatusComponentShared(status: t.status, label: t.label),
            ]),
        ]),
    ]);
  }

  Component _button(String? code, String name) {
    final count = code == null
        ? component.tasks.length
        : component.tasks.where((t) => t.status == code).length;
    return ButtonComponentShared(
      label: '$name · $count',
      pressed: _status == code,
      onPressed: () => _show(code),
      theme: const ThemeButtonShared.outlined(),
      settings: const SettingsButtonShared(compact: true),
    );
  }
}
```

Los botones del filtro, y el que lo quita cuando no queda ninguna tarea, son un componente que se anima al pulsarlo: se construye en [*Un componente repartido en varios archivos*](#35-un-componente-repartido-en-varios-archivos).

**Sin el navegador, se ven todas.** El HTML generado trae la lista entera, y el filtro solo la recorta: una página que no hidrata sigue diciendo lo mismo.

El estado que cruza piezas, o que coordina consumers, sí vive en una lógica. La búsqueda de la etapa 4 es de ese tipo.

## 3.4 Un componente: independiente

La etiqueta de color de cada estado aparece en la lista y en la cabecera del proyecto. **Lo que aparece en más de un sitio es un componente**, en `shared/components/`. Y un componente es independiente: no conoce lógicas, ni `core/`, ni injections. Recibe lo que pinta.

<!-- include kitsune_task_board:lib/interface/shared/components/status/status_component_shared.dart -->
```dart
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_task_board/configs/configs.dart';

/// La etiqueta del estado de una tarea, con su color. Recibe el estado como
/// texto (`todo`, `doing`, `done`), porque también la pinta lo que se
/// hidrata, que no recibe data rules.
class StatusComponentShared extends StatelessComponent {
  const StatusComponentShared({
    required this.status,
    required this.label,
    super.key,
  });

  /// El código del estado: decide el color.
  final String status;

  /// Cómo se nombra.
  final String label;

  @override
  Component build(BuildContext context) =>
      span(classes: 'status-component-shared is-$status', [.text(label)]);

  @css
  static List<StyleRule> get styles => [
    css('.status-component-shared').styles(
      raw: {
        'display': 'inline-block',
        'padding': '0.1rem 0.55rem',
        'border-radius': '999px',
        'font-size': '0.75rem',
        'font-weight': '600',
        'white-space': 'nowrap',
        'color': StylesConstantConfig.surface,
      },
    ),
    css('.status-component-shared.is-todo')
        .styles(raw: {'background': StylesConstantConfig.todo}),
    css('.status-component-shared.is-doing')
        .styles(raw: {'background': StylesConstantConfig.doing}),
    css('.status-component-shared.is-done')
        .styles(raw: {'background': StylesConstantConfig.done}),
  ];
}
```

**Recibe el estado como texto**, no el `enum` del data rule, porque también la pinta lo que se hidrata.

## 3.5 Un componente repartido en varios archivos

> **Pantallas**: [cómo se organiza un componente por dentro](../../../implementations/screens/kitsune-screens.md#422-cómo-se-organiza-por-dentro). **Base**: [el nombre de una pieza](../../../spec/06-naming.md#624-cuando-un-contenedor-alberga-varios-elementos).

`StatusComponentShared` cabe en un archivo: es la manera 1. El botón del filtro tiene tema, ajustes y cuatro animaciones, y sigue **la manera 2: una sola unidad de código en varios archivos**, uno por concepto. Es el mismo reparto que en el [tutorial de Flutter](../../flutter/kitsune-task-flow/07-the-layout.md#64-un-componente-repartido-en-varios-archivos).

```text
shared/components/button/
├── button_component_shared.dart         La cabeza: el botón, y lo único que se importa
└── container/                           Sin barril: son parte de la cabeza
    ├── animation_button_shared.dart     Cómo se mueve al pulsarlo
    ├── settings_button_shared.dart      Su tamaño y su ritmo
    └── theme_button_shared.dart         Qué colores lleva
```

**La cabeza** reúne sus partes con `part`, y sus reglas de estilo en su `@css`:

<!-- include kitsune_task_board:lib/interface/shared/components/button/button_component_shared.dart -->
```dart
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_task_board/configs/configs.dart';

part 'container/animation_button_shared.dart';
part 'container/settings_button_shared.dart';
part 'container/theme_button_shared.dart';

// #region component
/// Un botón con su texto, que se anima al pulsarlo.
///
/// **Es la cabeza de su carpeta**: lo que agrupa opciones (el tema, los ajustes
/// y la animación) está en `container/`, como parte de este archivo. Quien lo
/// usa importa solo este, y pasa solo lo que quiere cambiar.
///
/// No lleva `@client`: responde dentro de la pieza que lo usa, que es la que se
/// hidrata.
class ButtonComponentShared extends StatefulComponent {
  const ButtonComponentShared({
    required this.label,
    required this.onPressed,
    this.pressed,
    this.theme = const ThemeButtonShared.filled(),
    this.settings = const SettingsButtonShared(),
    this.animation = const AnimationButtonShared.standard(),
    super.key,
  });

  /// Lo que dice, ya escrito.
  final String label;

  /// Lo que pasa al pulsarlo.
  final void Function() onPressed;

  /// Si está elegido, cuando es uno de varios que se eligen; si no, `null`.
  final bool? pressed;

  /// Sus colores.
  final ThemeButtonShared theme;

  /// Su tamaño y su ritmo.
  final SettingsButtonShared settings;

  /// Cómo se mueve al pulsarlo.
  final AnimationButtonShared animation;

  @override
  State<ButtonComponentShared> createState() => _ButtonComponentSharedState();

  /// Las reglas de la cabeza y las de sus partes, juntas: `@css` solo se pone
  /// en una clase pública, y aquí se ve todo lo que acaba en la hoja global.
  @css
  static List<StyleRule> get styles => [
    css('.button-component-shared').styles(
      raw: {
        'font': 'inherit',
        'border': '1px solid transparent',
        'border-radius': '999px',
        'cursor': 'pointer',
      },
    ),
    ...ThemeButtonShared._styles,
    ...SettingsButtonShared._styles,
    ...AnimationButtonShared._styles,
  ];
}

class _ButtonComponentSharedState extends State<ButtonComponentShared> {
  bool _playing = false;

  void _press() {
    if (component.animation._moves) {
      setState(() => _playing = true);
    }
    component.onPressed();
  }

  @override
  Component build(BuildContext context) => button(
    type: ButtonType.button,
    classes: [
      'button-component-shared',
      component.theme._state,
      component.settings._state,
      component.animation._state,
      if (_playing) 'is-playing',
    ].join(' '),
    // Los valores que elige quien lo usa: los leen las reglas de sus partes.
    styles: Styles(
      raw: {...component.settings._values, ...component.animation._values},
    ),
    attributes: {
      if (component.pressed case final pressed?) 'aria-pressed': '$pressed',
    },
    onClick: _press,
    events: {'animationend': (_) => setState(() => _playing = false)},
    [.text(component.label)],
  );
}

// #endregion component
```

**Las animaciones** son una clase `sealed` con sus variantes en el mismo archivo, y **cada variante trae sus reglas y sus `@keyframes`**. Las variantes son privadas: quien usa el botón elige una con su constructor, y nunca la nombra.

<!-- include kitsune_task_board:lib/interface/shared/components/button/container/animation_button_shared.dart#animation -->
```dart
/// Cómo se mueve un [ButtonComponentShared] al pulsarlo.
///
/// Es una clase cerrada: sus variantes son privadas, y fuera del componente
/// solo se eligen, con sus constructores. **Una animación nueva es una variante
/// más en este archivo**, con sus reglas, y el botón no cambia.
sealed class AnimationButtonShared {
  const AnimationButtonShared._();

  /// La de todos los botones que no eligen otra. **Cambiarla aquí la cambia en
  /// todo el sitio.**
  const factory AnimationButtonShared.standard() = _ScaleAnimationButtonShared;

  /// Se encoge hasta [scale] veces su tamaño, y vuelve.
  const factory AnimationButtonShared.scale({double scale}) =
      _ScaleAnimationButtonShared;

  /// Se hunde [depth] píxeles, como una tecla, y vuelve.
  const factory AnimationButtonShared.sink({double depth}) =
      _SinkAnimationButtonShared;

  /// Se atenúa hasta [opacity], y vuelve.
  const factory AnimationButtonShared.fade({double opacity}) =
      _FadeAnimationButtonShared;

  /// No se mueve.
  const factory AnimationButtonShared.none() = _NoneAnimationButtonShared;

  /// La clase que lleva el botón: decide sus reglas.
  String get _state;

  /// Lo que eligió quien lo usa, para esas reglas.
  Map<String, String> get _values;

  /// Si hay algo que esperar a que termine.
  bool get _moves => true;

  static const _amount = '--button-component-shared-amount';

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-playing').styles(
      raw: {
        'animation-duration': 'var(${SettingsButtonShared._duration})',
        'animation-timing-function': 'ease-in-out',
      },
    ),
    ..._ScaleAnimationButtonShared._styles,
    ..._SinkAnimationButtonShared._styles,
    ..._FadeAnimationButtonShared._styles,
    // Quien pide menos movimiento en su dispositivo no lo ve. Dura algo, y no
    // cero, para que el botón se entere de que terminó.
    css.media(MediaQuery.raw('(prefers-reduced-motion: reduce)'), [
      css('.button-component-shared.is-playing')
          .styles(raw: {'animation-duration': '1ms'}),
    ]),
  ];
}

final class _ScaleAnimationButtonShared extends AnimationButtonShared {
  const _ScaleAnimationButtonShared({this.scale = 0.92}) : super._();

  final double scale;

  @override
  String get _state => 'is-scale';

  @override
  Map<String, String> get _values => {AnimationButtonShared._amount: '$scale'};

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-scale.is-playing')
        .styles(raw: {'animation-name': 'button-component-shared-scale'}),
    css.keyframes('button-component-shared-scale', {
      '50%': Styles(
        raw: {'transform': 'scale(var(${AnimationButtonShared._amount}))'},
      ),
    }),
  ];
}

final class _SinkAnimationButtonShared extends AnimationButtonShared {
  const _SinkAnimationButtonShared({this.depth = 3}) : super._();

  final double depth;

  @override
  String get _state => 'is-sink';

  @override
  Map<String, String> get _values => {
    AnimationButtonShared._amount: '${depth}px',
  };

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-sink.is-playing')
        .styles(raw: {'animation-name': 'button-component-shared-sink'}),
    css.keyframes('button-component-shared-sink', {
      '50%': Styles(
        raw: {'transform': 'translateY(var(${AnimationButtonShared._amount}))'},
      ),
    }),
  ];
}

final class _FadeAnimationButtonShared extends AnimationButtonShared {
  const _FadeAnimationButtonShared({this.opacity = 0.5}) : super._();

  final double opacity;

  @override
  String get _state => 'is-fade';

  @override
  Map<String, String> get _values => {
    AnimationButtonShared._amount: '$opacity',
  };

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-fade.is-playing')
        .styles(raw: {'animation-name': 'button-component-shared-fade'}),
    css.keyframes('button-component-shared-fade', {
      '50%': Styles(raw: {'opacity': 'var(${AnimationButtonShared._amount})'}),
    }),
  ];
}

final class _NoneAnimationButtonShared extends AnimationButtonShared {
  const _NoneAnimationButtonShared() : super._();

  @override
  String get _state => 'is-still';

  @override
  Map<String, String> get _values => const {};

  @override
  bool get _moves => false;
}
```

**El tema** dice qué valores del diseño lleva, y **los ajustes**, su tamaño y su ritmo:

<!-- include kitsune_task_board:lib/interface/shared/components/button/container/theme_button_shared.dart#theme -->
```dart
/// Los colores de un [ButtonComponentShared], por lo que pesa en su pantalla.
/// Salen de los valores del diseño: aquí solo se dice cuáles.
final class ThemeButtonShared {
  /// La acción principal: el fondo, con el color de la marca.
  const ThemeButtonShared.filled() : _state = 'is-filled';

  /// Uno de varios que se eligen: solo el elegido lleva el color de la marca.
  const ThemeButtonShared.outlined() : _state = 'is-outlined';

  final String _state;

  static List<StyleRule> get _styles => [
    css(
      '.button-component-shared.is-filled, '
      '.button-component-shared.is-outlined[aria-pressed="true"]',
    ).styles(
      raw: {
        'background': StylesConstantConfig.accent,
        'border-color': StylesConstantConfig.accent,
        'color': StylesConstantConfig.surface,
      },
    ),
    css('.button-component-shared.is-outlined').styles(
      raw: {
        'background': StylesConstantConfig.surface,
        'border-color': StylesConstantConfig.line,
        'color': StylesConstantConfig.textSoft,
      },
    ),
  ];
}
```

<!-- include kitsune_task_board:lib/interface/shared/components/button/container/settings_button_shared.dart#settings -->
```dart
/// El tamaño y el ritmo de un [ButtonComponentShared].
final class SettingsButtonShared {
  const SettingsButtonShared({
    this.compact = false,
    this.duration = const Duration(milliseconds: 240),
  });

  /// Si es pequeño, para ponerlo junto a otros.
  final bool compact;

  /// Cuánto tarda la animación, con su ida y su vuelta.
  final Duration duration;

  String get _state => compact ? 'is-compact' : 'is-regular';

  Map<String, String> get _values => {
    _duration: '${duration.inMilliseconds}ms',
  };

  static const _duration = '--button-component-shared-duration';

  static List<StyleRule> get _styles => [
    css('.button-component-shared.is-regular')
        .styles(raw: {'padding': '0.55rem 1.2rem', 'font-weight': '600'}),
    css('.button-component-shared.is-compact')
        .styles(raw: {'padding': '0.35rem 0.85rem', 'font-size': '0.9rem'}),
  ];
}
```

**Cada cambio tiene un solo sitio:**

| Qué se quiere | Dónde se cambia |
|---|---|
| Otra animación en todos los botones | `AnimationButtonShared.standard()`, una línea |
| Otra animación en un solo botón | Su parámetro: `animation: const AnimationButtonShared.sink()` |
| Una animación que no existe | Una variante más en `animation_button_shared.dart`, con sus reglas; la cabeza no cambia |

**Lo que pone Jaspr:**

- **El botón no lleva `@client`**: responde dentro de la vista que lo usa, que es la que se hidrata.
- **La hoja de estilos es una y se escribe al generar**, así que lo que elige cada botón (cuánto se encoge, cuánto tarda) le llega como una variable de CSS en su propia etiqueta, y las reglas la leen.
- **El movimiento es de CSS**: el botón pone la clase `is-playing` al pulsarlo y la quita cuando el navegador avisa de que la animación terminó.

**Lo que comprueba la herramienta** es lo mismo que en cualquier otro contenedor: `container/` tiene dos archivos o más (R7), nadie de fuera los importa (R8), hay un solo componente por archivo (§6.3.2) y **los nombres dicen lo que es cada uno** (R39): `theme_button_shared` no lleva `component`, porque el tema de un botón no es un componente.

## 3.6 Los estilos

Cada pieza lleva sus estilos con `@css`, y se van con ella si se borra. Tres reglas los mantienen en orden:

- **Un selector propio**: lo que se escribe con `@css` acaba en una hoja global, y un selector genérico pisaría a otro. **La clase raíz es el nombre de la pieza en *kebab-case*** (`StatusComponentShared` → `status-component-shared`), sus partes llevan `__` y sus estados, una clase aparte (`is-done`). Una prueba lo vigila.
- **Los valores compartidos son constantes de `configs/`**, **nombradas por su papel**: `StylesConstantConfig.accent`, no un naranja.
- **Las reglas globales** (el reinicio, `body`, los enlaces) van en `app/`, con la aplicación.

## 3.7 Qué hay al terminar

![La página de un proyecto, en estrecho](images/project_narrow.png)

La lista filtra en el navegador, y lo demás de la página sigue siendo HTML generado. En la etapa 4, la otra pieza que responde: la búsqueda, que necesita datos que la página no trae.
