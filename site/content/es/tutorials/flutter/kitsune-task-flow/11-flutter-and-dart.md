---
title: "Flutter y Dart"
version: "1.0"
spec: "3.0"
---
# 10 · Flutter y Dart

**Cómo se aplica [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md) en Flutter**, reunido en un sitio: lo que pone el framework, lo que pone el lenguaje y los paquetes que usa este proyecto. Los capítulos anteriores lo han ido usando al construir; aquí está entero, para consultarlo. `kitsune_task_flow` lo cumple, y sus pruebas de `test/architecture/` lo vigilan.

**Manda la Base, y después Kitsune para pantallas, que el ejemplo sigue en su mapa.** Lo de esta página es cómo se cumplen en Flutter: si algo de aquí contradijera a una de las dos, lo que está mal es esta página. Lo que ninguna cubre es un caso abierto ([§1.4.1](../../../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)).

## 10.1 Las piezas en Flutter

**Una pieza es un widget.** Una vista, una sub-vista, una parte, un diálogo, un componente o una página es una clase que hereda de un widget, o un método o una función que devuelve uno: un `Widget`, también si puede ser nulo, una lista de ellos o un `PreferredSizeWidget`. **Lo que pinta es su `build`.**

- **Una pieza con estado propio** (un controlador, una animación, un desplazamiento) **es un `StatefulWidget`**, y su estado, **`_<Widget>State`, que hereda de `State<…>`, es la otra mitad de su widget**, no otra pieza: no lleva nivel.
- **Una pieza que lee la lógica por su cuenta es una clase**, de la forma que pida el gestor del estado (*Los paquetes de este proyecto*, abajo). Un método o una función no pueden.
- **Las piezas de un paquete que heredan de un widget son widgets**, y cuentan igual.
- **Una pieza fija que nunca cambia gana algo siendo una clase `const`**: Flutter no la vuelve a construir. Un método o una función no pueden serlo; una pieza cuyos datos vienen de su dueño se reconstruye con él igual.

## 10.2 El contexto

Flutter da cosas **por contexto**: lo que está arriba en el árbol se lo da a lo que tiene debajo, y lo de debajo lo lee del `BuildContext`.

- **Leer por contexto** es un `of(context)` (el del tema, el de las medidas, uno del proyecto), un `dependOnInheritedWidgetOfExactType`, o **una extensión de cualquier tipo que llame a uno de ellos**. Un componente no lee nada de eso del proyecto, **tampoco por otro y con cuantos pasos haya en medio** (*Un componente es independiente*, en Kitsune para pantallas). **El `of(context)` de su propio componente sí es suyo**: sus piezas de dentro lo pueden leer.
- **Lo que sí lee un componente es el tema** (`Theme.of(context)` y las extensiones del tema): es cómo se ve toda la aplicación, no un dato del componente.
- **Dar por contexto es un `InheritedWidget`** (caso F4): un componente puede dar algo a su `child`, nunca leer. Lo que da lo leen las vistas y las páginas.
- **Si un componente busca hacia arriba, dice el tipo** (`dependOnInheritedWidgetOfExactType<FrameComponentShared>()`): sin él no se ve de quién es lo que lee.

## 10.3 Navegar en Flutter

- **Nunca `Navigator` para cambiar de pantalla**: eso lo hace el router (*Cómo navega cada una*, en [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md)).
- **`Navigator` solo para cerrar el diálogo que uno abrió**: `Navigator.of(context).pop(resultado)` es la forma estándar de `showDialog`, no un cambio de pantalla.
- **Sin un `Navigator` anidado** para navegar dentro de una página: daría la pila y la animación, pero es otra vez un router, con su estado aparte, para algo que no son destinos.

## 10.4 Los nombres que pone Flutter

La Base respeta lo que nombra la tecnología (§6.5), y Kitsune para pantallas dice cómo (*Los nombres que pone la tecnología*). En Dart y en Flutter, lo más común es esto:

| De quién es | Qué se respeta | Ejemplo |
|---|---|---|
| Dart | Una excepción acaba en `Exception` | `InfrastructureException` |
| Flutter | **El estado de un widget es `_<Widget>State`**, y lo que se sobrescribe se llama como lo pide el framework | `_TextDialogSharedState`, `createState`, `build` |
| Flutter | **Una clase de estas familias acaba como Flutter nombra las suyas**: `Intent`, `Action`, `CustomPainter` (`…Painter`), `CustomClipper` (`…Clipper`), `GestureRecognizer` (`…Recognizer`), `ScrollPhysics` (`…Physics`), `ScrollBehavior` (`…Behavior`) y `TextInputFormatter` (`…Formatter`) | `_SaveSummaryIntent`, `_RulerPainter` |

- **Solo se respeta la parte que fija la convención.** En `_TextDialogSharedState`, Flutter pone el `_…State`, y `TextDialogShared` es el nombre de Kitsune.
- **En una clase de esas familias, el sufijo va al final, y lo de antes lleva el orden de Kitsune, con su dueño**: `SaveSummaryEditorIntent`, `_OverlayManuscriptPainter`. Si tiene su propio archivo, el archivo lleva el nombre de Kitsune, sin ese sufijo. **La lista de familias es cerrada**: una clase que hereda de otra cosa (un `ChangeNotifier`, un delegado, una de un paquete) la nombra el proyecto, porque Flutter no nombra siempre igual las suyas o porque nadie lo ha escrito: `_ListenerWindowLogicShared`.
- **Lo que nombra un paquete**, en *Los paquetes de este proyecto*, abajo.

## 10.5 Los fallos: la traducción

Kitsune para pantallas dice dónde está la frase de un fallo: en un ayudante de `shared/helpers/` (*Los fallos: la clave y la frase*). **Con varios idiomas, la forma de Flutter es `gen_l10n`**: los textos van a un archivo `.arb` por idioma, y el ayudante devuelve `l10n.addressMissing` en vez de la frase. Pide las traducciones de un `BuildContext`, así que quien convierte el fallo en texto lo hace con uno delante.

## 10.6 Los valores del diseño

**Los valores que comparte toda la interfaz viven en el tema**, en `app/` (*Los valores del diseño*, en Kitsune para pantallas): la paleta, en su `ColorScheme`, y lo que el tema no tiene, en sus extensiones (`ThemeExtension`). Las piezas los leen del tema. Un valor que solo comparte la configuración, y no el tema, es una constante de `configs/constants/`.

## 10.7 Medir

**Lo que se mide en la pantalla depende de Flutter**: `TextPainter` para el texto, el tamaño de lo que se pinta. Por eso un bucle que mide y coloca vive en la interfaz, como un ayudante, y las decisiones le llegan del núcleo (caso F19, en Kitsune para pantallas). Si el proyecto mide sin Flutter, el bucle va a `core/`.

## 10.8 El código en Dart

Kitsune para pantallas dice **qué se separa, qué se protege y quién ve qué**, sin lenguaje. En Dart se hace así:

| Lo que pide Kitsune para pantallas | En Dart |
|---|---|
| Una unidad de código | **Una biblioteca**: un archivo, con sus importaciones |
| Lo privado | **`_` delante del nombre**: privado en su biblioteca. `_ListSubViewTaskList`, `_headerPartViewList(context, title)` |
| Un barril que expone lo de otros | **Un archivo que hace `export`**, y solo de lo que se usa fuera |
| Una unidad repartida en varios archivos | **`part` y `part of`** |
| Una clase base cerrada | **`sealed`**, con sus subtipos en la misma biblioteca; si no pueden estar en ella, `abstract` |
| Un comportamiento que se mezcla en otras clases | **Un `mixin`**, que se mezcla con `with` |
| Un grupo de valores con nombre | **Un registro con nombres**: `({String title, String route})` |
| Un reparto por casos sin dejarse ninguno | **Un `switch` exhaustivo** sobre un `enum` o una clase `sealed`: un caso que falta no compila |
| El formato de los nombres (§6 de la Base) | **Carpetas y archivos en snake_case** (`task_list_view_project_detail.dart`), **clases y tipos en UpperCamelCase** (`TaskListViewProjectDetail`), **métodos y funciones en lowerCamelCase** (`_formViewLogin()`) |

- **`part`, solo donde Dart lo exige o Kitsune para pantallas lo deja**: los subtipos de una clase `sealed`, que Dart pide en una sola biblioteca; el archivo generado de una pieza (`.g.dart`); y la manera 2 de organizar un componente por dentro, como [el botón de la etapa 6](07-the-layout.md#64-un-componente-repartido-en-varios-archivos). **Una vista repartida por ámbitos no usa `part`** (caso F7): un `part` no tiene importaciones propias, no puede tener sus propios `part` y no se importa.
- **Una lógica con archivo generado no puede ser un `part`**: ya tiene el suyo, su generado.
- **Un método no se muda a otro archivo**: Dart no reparte una clase en varios archivos. Al repartir una vista por ámbitos, un método que pinta pasa a función (*Clase, método o función*, en Kitsune para pantallas).
- **`message`, opcional sin romper la 2.0.** En Dart no se pueden mezclar parámetros opcionales posicionales con nombrados, así que `message` es **posicional y opcional**, y la clave entra por **un constructor con nombre**:

```dart
const ValidationFailuresResponseRule();                       // only its type
const ValidationFailuresResponseRule.keyed(KeyOrdersDataRule.addressMissing);
const ValidationFailuresResponseRule('quantity <= 0');        // 2.0: still compiles
```

- **Las pruebas miden `lib/`, no `test/`**, y **de una cadena cuenta lo que interpola**, aunque lleve otra cadena dentro: se lee contando las llaves, y lo demás es texto.

## 10.9 Los paquetes de este proyecto

**Kitsune para pantallas no nombra ningún paquete** (§4.4.2 de la Base): este proyecto usa [Riverpod](https://riverpod.dev) para el estado y [go_router](https://pub.dev/packages/go_router) para las rutas, y con otros se cumplen las mismas reglas. Cómo encajan:

| Kitsune para pantallas dice | Con Riverpod y go_router |
|---|---|
| Una lógica, en el `logic/` de su alcance | Un *notifier* con su *provider*; `autoDispose` si muere cuando nadie la mira, y un parámetro (`family`) si hay una por pieza |
| Un injection | Un `Provider` en `shared/injections/` |
| Solo una lógica lee un injection (F11) | Solo un *notifier* de `logic/` hace `ref.watch` o `ref.read` de un injection |
| La pieza que lee la lógica | `ConsumerWidget`, `ConsumerStatefulWidget` o `HookConsumerWidget`; nunca un componente ni una parte |
| Un ayudante no lee estado | No recibe un `WidgetRef` ni importa un *provider*: lo que necesita le llega como una función (F19) |
| Un layout, con sus páginas como rutas | Un `ShellRoute`, no un `StatefulShellRoute`, cuando se abre encima de otra pantalla: este último destruye la de debajo |
| Una pantalla no conoce el router | Las rutas se declaran tipadas en `app/router/`, pero se navega por nombre: `context.pushNamed(ProjectDetailPage.name)` |

**Los nombres que ponen**: el *provider* acaba en `Provider` (`tasksLogicSharedProvider`), y una ruta tipada en `Route` o `RouteData`. El estado de una lógica lo nombra el proyecto: `StateTasksShared`.

**De cada paquete, la Base solo sabe su capa**, y la declara el proyecto en la lista `packages` de su `kitsune.json` (§4.5 de la Base). La herramienta comprueba que cada uno se importa solo en la suya:

```json
"packages": {
  "flutter": { "layer": "interface", "why": "The framework of the interface" },
  "hooks_riverpod": { "layer": "interface", "why": "The state of the screens, and the injections" },
  "riverpod_annotation": { "layer": "interface", "why": "The logics, generated" },
  "go_router": { "layer": "interface", "why": "The routes" }
}
```

**Lo que es cada uno para una pantalla lo saben las pruebas del proyecto**, porque Kitsune para pantallas no conoce ningún paquete (*Cómo se ve leer una lógica*, en Kitsune para pantallas). Las del ejemplo saben que **leer una lógica** es ser un `ConsumerWidget`, un `ConsumerStatefulWidget` o un `HookConsumerWidget`, o recibir un `WidgetRef`, y que **un componente no importa** el paquete del estado ni el de la navegación.

## 10.10 Lo que vigilan sus pruebas

Además de las de la Base y las de Kitsune para pantallas, las pruebas del proyecto vigilan lo que pone Flutter:

- **Una pieza se reconoce como widget**: por su superclase, en una clase, y por lo que devuelve, en un método o una función (*Las piezas en Flutter*). **El estado de un widget no lleva nivel.**
- **Una clase de una familia de Flutter acaba como ella** (*Los nombres que pone Flutter*), por su superclase.
- **En un componente, nada lee por contexto lo del proyecto**: ni un `of(context)`, ni una extensión que llame a uno, salvo los de su propio componente y el tema; y si busca hacia arriba, dice el tipo (*El contexto*).
- **`interface/` enseña un archivo del disco solo en un archivo declarado** (`Image.file`, `FileImage`, `ImmutableBuffer.fromFilePath`), con la ruta que da `core/` (§4.5 de la Base).

## 10.11 Arrancar la app desde un agente

**Un agente arranca la app antes de entregar su guion**, para ver que compila, que abre y qué dice su consola ([el método del agente](../../../agents/agent/method.md), §4.3). En Flutter hay dos cosas que saber, y la instalación del agente las apunta en los ajustes del proyecto:

- **`flutter run` se cae desde una sesión sin consola interactiva** («Lost connection to device»), porque espera sus teclas por la entrada estándar. No es un fallo de la app. Lo que aguanta es compilar (`flutter build <windows | macos | linux>`, o `flutter run` hasta que termine de compilar) y lanzar después el ejecutable que deja en `build/<plataforma>/`, con su salida a un archivo, comprobar que el proceso sigue en pie y leer esa salida, buscando `Exception`, `Error`, pantallas rojas, `setState() called after dispose` o un provider leído después de soltarse.
- **Se cierra del todo antes de volver a compilar**: una instancia viva bloquea el ejecutable, y la compilación siguiente falla sin decir por qué.
