---
title: "Jaspr y Dart"
version: "1.0"
spec: "3.0"
---
# 7 · Jaspr y Dart

**Cómo se aplica [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md) en Jaspr**, reunido en un sitio: lo que pone el framework, lo que pone el lenguaje y los paquetes que usa este proyecto. Los capítulos anteriores lo han ido usando al construir; aquí está entero, para consultarlo. `kitsune_task_board` lo cumple, y sus pruebas de `test/architecture/` lo vigilan.

**Manda la Base, y después Kitsune para pantallas, que el ejemplo sigue en su mapa.** Lo de esta página es cómo se cumplen en Jaspr, y cada punto dice qué regla respeta: si algo de aquí contradijera a una de las dos, lo que está mal es esta página. Lo que ninguna cubre es un caso abierto ([§1.4.1](../../../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)).

**Alcance.** Está escrito para el **modo estático** de Jaspr, en el que cada página se genera como HTML al compilar. El **modo servidor** comparte todo salvo **cuándo** se generan las páginas, que es en cada petición. El **modo cliente**, que no genera HTML, queda fuera hasta que un proyecto lo use.

## 7.1 Los dos entornos

Un proyecto Jaspr corre en **dos entornos**, y casi todo lo que hay que saber sale de ahí:

| Entorno | Cuándo corre | Qué puede usar | Qué no puede usar |
|---|---|---|---|
| **Generación** (servidor) | Al compilar en modo estático; en cada petición en modo servidor | `package:jaspr/server.dart`, `dart:io` | `package:web`, `dart:js_interop` |
| **Navegador** (cliente) | Al cargar la página, en los componentes `@client` | `package:web`, `dart:js_interop` | `package:jaspr/server.dart`, `dart:io`, `dart:ffi` |

**Lo que se comparte** entre los dos usa `package:universal_web` y **comprueba `kIsWeb`** antes de tocar el navegador: durante la generación, esas llamadas no existen.

**Cómo encaja en Kitsune:**

- **`core/rules/` y `core/uses/` no saben que existen dos entornos.** No importan Jaspr ni ninguna API de un entorno (R31: *«Los data rules, las policies, los contratos y los consumers jamás conocen el framework»*).
- **`infra/` sí puede ser de un entorno**: leer un archivo con `dart:io` es de generación; una petición con `package:web`, del navegador. Cada implementación de `infra/` es de uno, o de los dos si usa algo que sirve en ambos, como `package:http`. **Lo que es de un solo entorno lo importa con `@Import`** (abajo).
- **Todo lo que viene de fuera pasa por `infra/`, en los dos entornos**: el disco al generar y la red en el navegador. Un componente `@client` que necesita un archivo del sitio (un índice de búsqueda, un JSON) **no lo pide él**: lo pide a su lógica, y la lógica a un consumer, como cualquier pantalla (R13, R17, R18).
- **Los injections no eligen por entorno.** R27 dice que un injection *«no contiene lógica de negocio ni condiciones»*, así que no hay un `if (kIsWeb)` en un injection. Un consumer que se usa al generar se lee **desde código de generación**, y su `infra/` puede ser de generación; uno que se usa en el navegador se lee **desde código del navegador**, y su `infra/` es del navegador. Si un día hace falta el mismo consumer en los dos entornos, su `infra/` tiene que servir en los dos.
- **Lo que carga el navegador entra por los mismos barriles que todo lo demás.** El entorno no cambia el §3.3: **desde fuera de un contenedor se entra por su barril**, el del contenedor más alto que contiene lo que se importa y no contiene a quien importa. Una pieza `@client` llega a `core/` por `core.dart`, a `configs/` por `configs.dart` y a lo compartido de la interfaz por `shared_interface.dart`, igual que una página. **Ningún entorno justifica entrar por un barril de más abajo**: sería saltarse el único acceso autorizado del contenedor de arriba.
- **Por eso todo lo que alcanza el navegador compila en el navegador.** Un barril reúne piezas de los dos entornos, y el navegador compila todo lo que alcanza por sus imports, aunque no lo use. Así que **una pieza que necesita una librería de un solo entorno la importa con la anotación `@Import` de Jaspr**: `@Import.onServer('dart:io', show: [#File, #Directory])` en una pieza de generación, `@Import.onWeb(…)` en una del navegador. Jaspr genera, para el otro entorno, un sustituto que falla si se llama; y para usar una de esas clases como tipo, su versión `…OrStubbed` (`FileOrStubbed`). Lo que solo existe al generar y no se puede sustituir (`package:jaspr/server.dart` y lo que lo importa) vive en piezas que el navegador no alcanza: `app/`, los layouts, las páginas.
- **`configs/` lee el entorno de la generación** (§4.2 de la Base) con lo que da el lenguaje, sin importar nada: la carpeta desde la que se compila, de `Uri.base`, y la ruta bajo la que se publica, de una definición de compilación (`String.fromEnvironment`), que sirve en los dos. **Ni lee ni escribe archivos**: eso es de `infra/`, y `dart:io` es de `core/` (§4.5), así que `configs/` no lo importa. Lo que el navegador necesita le llega como un parámetro de lo que se hidrata.
- **Lo que separa los entornos es quién instancia, no qué se importa.** Solo los injections instancian (R14), y **el injection que usa el navegador solo instancia piezas que sirven en el navegador**. Una pieza `@client` nunca llega, por los nombres que usa, a una pieza que importa con `@Import.onServer`: lo vigila una prueba (ver *Las pruebas*).

## 7.2 La raíz

```text
lib/
├── configs/
├── core/
├── interface/
├── main.server.dart            ← el archivo de arranque de la generación
├── main.server.options.dart    ← generado por Jaspr
├── main.client.dart            ← el archivo de arranque del navegador
├── main.client.options.dart    ← generado por Jaspr
└── generated/                  ← generado por Jaspr, si se usa @Import
```

**Dos archivos de arranque, y sus archivos generados, en la raíz de `lib/`.** No es una excepción: el §4.1 de la Base admite el archivo de arranque *«junto con los archivos que el framework exija en ese nivel»*, y Jaspr los busca ahí; lo que genera una herramienta no cuenta. **Lo que el §4.1 sigue prohibiendo se cumple igual**: ninguna carpeta propia al lado de las capas, y ningún archivo de lógica fuera de ellas. `generated/` es de Jaspr, que escribe ahí los sustitutos de `@Import`: no se edita y no entra en la jerarquía. Los dos archivos de arranque solo arrancan su entorno: el de generación monta el `Document` con la aplicación de `interface/app/`, y el del navegador, `ClientApp`.

**Fuera de `lib/` Kitsune no controla nada** (§4.1 de la Base): las pruebas, las herramientas, los datos y lo demás siguen las convenciones de Dart y de Jaspr. Jaspr usa ahí `web/` (lo que se sirve tal cual: imágenes, fuentes, el favicon) y, si el proyecto tiene documentación en Markdown, `content/` (ver *El contenido*).

## 7.3 Las pantallas en Jaspr

**Los contenedores de `interface/`, las piezas y sus niveles son los de [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md)**, que el ejemplo sigue en su mapa, también hasta dónde se puede llegar: una pantalla de un sitio suele quedarse en vistas y sub-vistas, y puede llegar a partes si lo pide su criterio. Lo que pone Jaspr es esto:

- **Un layout se genera con cada página.** En modo estático cada ruta se genera como su propio HTML, así que el marco no se queda vivo entre páginas: se genera con cada una. **Sigue siendo un layout**, porque lo que lo define es que sus páginas se relevan dentro de él.
- **Una pieza es un componente de Jaspr** (una clase que hereda de `Component`, o un método o una función que devuelve uno) **y lo que pinta es su `build`**. Su estado, `_<Componente>State`, es la otra mitad de la pieza, no otra.
- **Una pieza es pública si la usa otro archivo, o si es `@client`**: Jaspr la nombra desde lo que genera. **Sus estilos `@css` son de Jaspr**, que los recoge, y no cuentan como miembros estáticos ni como algo suelto (*Lo que dos piezas necesitan la una de la otra*, en Kitsune para pantallas).
- **Un componente puede usar el navegador para lo suyo** (desplegarse, copiar el texto que enseña, moverse), con los valores de `configs/` y con otros componentes.

### 7.3.1 Quién lee la lógica, y lo que se hidrata

**La leen la página, el layout, la vista y la sub-vista**, como en cualquier pantalla. **En Jaspr hay dos momentos**: al generar, la leen la página y el layout para cargar sus datos (*Cargar datos al generar*, abajo); **en el navegador, la pieza que lee la lógica es la que se hidrata**, porque **ninguna función cruza de lo generado a una pieza `@client`** (*Qué se hidrata*, abajo). Así que la vista o la sub-vista que lee la lógica en el navegador lleva el `@client`, o está dentro de una que lo lleva, y desde ahí sí le pasa funciones al componente que pinta.

### 7.3.2 Dónde vive el estado

**Donde dice Kitsune para pantallas**: el de un solo componente, en su `State`; el que cruza componentes o coordina consumers, en `logic/`. **Lo que pone Jaspr**: las piezas `@client` se hidratan por separado, así que **el estado que comparten tiene que vivir por encima de `ClientApp`**, en `main.client.dart`, donde todas lo ven. Cómo se hace con el de este proyecto, en *Los paquetes de este proyecto*, abajo.

### 7.3.3 Los nombres que pone Jaspr

La Base respeta lo que nombra la tecnología (§6.5), y Kitsune para pantallas dice cómo. En Dart y en Jaspr, lo más común es esto:

| De quién es | Qué se respeta | Ejemplo |
|---|---|---|
| Dart | Una excepción acaba en `Exception` | `InfrastructureException` |
| Jaspr | **El estado de un componente es `_<Componente>State`**; lo que se sobrescribe y los archivos de arranque se llaman como los pide | `_TasksViewProjectBoardState`, `createState`, `main.client.dart` |

Solo se respeta la parte que fija la convención: el resto del nombre es de Kitsune. **Lo que nombra un paquete**, en *Los paquetes de este proyecto*, abajo.

## 7.4 Qué se hidrata

**Por defecto, nada.** Un componente se genera como HTML y llega así al navegador, sin código detrás. **`@client` se pone solo en el componente interactivo más alto** de cada parte que lo necesite (un menú que se abre, una pregunta que se despliega): sus hijos se hidratan con él y no llevan la anotación.

**Por qué.** Una página entera `@client` manda al navegador **todo** su código compilado, aunque solo tres piezas respondan a algo. Y una página `@client` **no puede contener componentes que solo existen al generar** (ver *Cargar datos al generar*), así que obligaría a cargar los datos en el navegador.

**Lo que cruza del servidor al navegador.** Los parámetros de un componente `@client` se serializan al generar y se leen al hidratar: **solo tipos simples** (`int`, `String`, `double`, `bool`, `List`, `Map`) **o un tipo de `interface/` con su `@encoder` y su `@decoder`**. Nunca una función, otro componente ni un consumer.

**Y nunca un data rule.** Ponerle `@encoder` a un data rule lo ataría al framework, y R31 dice que *«Los data rules, las policies, los contratos y los consumers jamás conocen el framework»*. La Base lo resuelve con R37: **la forma en que se entrega un dato vive en `interface/`, nunca en el data rule**. Esto es un frontend, así que **no hay presenter** (§4.4, §5.7): el componente que se genera **lee los campos del data rule** y le pasa al `@client` solo lo que necesita, en tipos simples o en un tipo de `interface/` hecho para eso. El data rule sigue siendo el pivote agnóstico.

## 7.5 Cargar datos al generar

Cuando una página necesita datos **antes** de generarse (una lista que viene de una fuente externa), Jaspr da componentes que solo existen en la generación: `AsyncStatelessComponent` y `AsyncBuilder`, de `package:jaspr/server.dart`.

**El componente asíncrono espera a una lógica, nunca a una fuente.** Llamar a la fuente desde el componente (el ejemplo de la propia documentación de Jaspr) rompe R13 (*«interface/ solo accede a core/ a través de consumer rules»*), R17 y R18 (el flujo no se salta pasos). El flujo correcto es el de siempre:

```text
componente asíncrono → lógica de la página → injection → consumer → service → infra
```

**Al generar, el punto de entrada es la página** (§5.11): lo que recibe no es una acción de la persona, es su propia generación. **Se la pasa a su lógica**, que invoca el consumer (R28) y procesa la respuesta como cualquier otra:

- **`SuccessResponseRule`**: el componente pinta con los datos, o se los pasa a un `@client` en tipos simples (ver *Qué se hidrata*).
- **`FailureResponseRule`**: la lógica decide, **por el tipo del fallo y de forma exhaustiva** (R30), si la página se genera con un aviso declarado o si la compilación falla. **Nunca se traga en silencio**: una página que se publica sin sus datos y sin decir por qué es un dato falso.

## 7.6 Los estilos

- **Los estilos fijos de un componente van en el componente**, con `@css` sobre un getter estático que devuelve sus reglas. Se borra el componente y se van sus estilos.
- **Con un selector propio del componente**: lo que se escribe con `@css` acaba en una hoja global, y un selector genérico pisaría a otros. **La clase raíz es el nombre del componente en *kebab-case*** (`HeroView` → `hero-view`), **sus partes llevan `__`** (`hero-view__title`) y **sus estados, una clase aparte** (`is-open`, `is-active`). El nombre sale del componente, que ya es único por las reglas de nombres, así que no hay que inventar otro ni comprobar que no choca: lo vigila una prueba.
- **Los `@keyframes` también llevan el nombre de su componente** (`features-view__pulse`): van a la misma hoja global que las clases y se pisan igual.
- **El texto en línea (texto con un `em` o un `span` en medio) va dentro de un `p`, un `h1`–`h6`, un `label`, un `li` o un `span`, nunca suelto en un `div`.** Al generar, Jaspr formatea el HTML y solo respeta los espacios dentro de esas etiquetas: en un `div` mete saltos entre el texto y sus elementos, y un salto antes de una coma se ve como un espacio (`jaspr/lib/src/dom/validator.dart`). Un componente `@client` lo esconde, porque el navegador vuelve a pintarlo; lo generado, no.
- **Lo que se repite en varias piezas es un componente**, con sus estilos, no una clase que se copia.
- **Los valores compartidos son constantes de `configs/constants/`** (*Los valores del diseño*, en Kitsune para pantallas): Jaspr no tiene tema, y `@css` los usa por su nombre.
- **Las reglas globales** (el reinicio, `html` y `body`, las fuentes) van en `app/`, con la aplicación.
- **El estilo en línea, solo para valores que cambian** con el estado o con un parámetro. Nunca para lo que se puede escribir con `@css`, ni para `:hover`, *media queries* o animaciones.
- **No se publica CSS generado sin su fuente.** Una hoja compilada por otra herramienta y copiada al repositorio no se puede regenerar, y una clase que no esté en ella **no hace nada, sin avisar**. Si un proyecto usa una herramienta de CSS, su fuente y su configuración viven en el repositorio y se compila con él.

**Por qué `@css` y no clases de una utilidad de CSS.** El analizador revisa `@css`, que es Dart con tipos, y no ve una cadena de clases. Y queda una sola herramienta en el proyecto.

## 7.7 El contenido

**El texto largo que no cambia mientras el sitio funciona** (manuales, tutoriales, documentación) **se escribe en Markdown, en `content/`**, en la raíz del paquete y fuera de `lib/`. Lo que lo pinta (la plantilla de una página de documentación, su índice) es de `interface/`.

**Se lee por `core/`, como cualquier fuente.** Que el texto no cambie mientras el sitio funciona no lo saca del flujo: lo que decide si algo pasa por `core/` **no es si cambia, sino de dónde viene**, y viene del disco, que es un recurso externo (§4.3). El flujo es el de siempre (R13, R17, R18):

```text
app/ → lógica → injection → consumer → service → infra (lee content/) → origin → adapter → data rule
```

- **`infra/` lee los archivos**: el Markdown de cada página y lo que no es una página, como las imágenes. El origin guarda lo que leyó tal como lo leyó (R23), y el adapter lo lleva a sus data rules (R24): **una página es un data rule con su texto**, su título, sus encabezados y lo que diga su *frontmatter*.
- **Un data rule no lleva rutas del disco.** Dónde está un archivo es de la fuente, y el data rule es agnóstico de ella (§5.7, R31). Una ruta en un data rule le daría a la interfaz con qué leer el archivo por su cuenta.
- **Lo que convierte el Markdown en HTML solo convierte**: recibe las páginas de la lógica, y **nada de la interfaz lee el disco o la red** para conseguirlas (R13).
- **Lo que se escribe al generar** (los archivos que el sitio sirve además de sus páginas: un índice de búsqueda, una descarga) **también pasa por `core/`**. La interfaz arma lo que se entrega, porque la forma de la salida es suya (R37), y lo escribe un consumer, cuya `infra/` escribe en el disco. Hacia la fuente solo viajan valores simples (R32).

**La recarga mientras se escribe.** Con `jaspr serve`, una página que cambia en `content/` se ve al recargar el navegador, sin volver a arrancar. Es una **operación continua** (§5.6, R36):

- **`infra/` vigila `content/`**, y cada cambio llega como un `ResponseRule` con la documentación leída otra vez.
- **La lógica se suscribe y guarda el estado nuevo**, y lo que convierte las páginas las vuelve a pedir.
- **Solo en desarrollo** (`kDebugMode`): al compilar no hay nada que vigilar.
- **Quien se suscribe cancela la suscripción** (R36): la lógica, cuando Jaspr recarga el código (`onReassemble`).
- **Cancelar la para en el acto.** El service no es un `async*` que espera dentro de un `await for`: en Dart, cancelar esa suscripción espera a su siguiente `yield`, y el vigilante del disco seguiría abierto hasta el próximo cambio. **Transforma el stream de `infra/`** (`asyncMap`), y su error se registra y se emite como fallo en `handleError` (§5.3).

## 7.8 Las reglas de la API de Jaspr

Son de Jaspr, no de Kitsune. Están aquí porque romperlas rompe el proyecto aunque la arquitectura esté bien:

- **Qué importa cada entorno**, como en la tabla de *Los dos entornos*, y `kIsWeb` antes de usar el navegador desde código compartido.
- **`build` devuelve un solo `Component`.** El `build` con `sync*` que devuelve una lista es la forma antigua.
- **Los fragmentos, el texto y lo vacío, con la abreviatura de punto**: `.fragment([...])`, `.text('...')` y `.empty()`.
- **Los atributos con su parámetro tipado** (`href`, `src`, `onClick`) antes que con los mapas `attributes` o `events`. Una etiqueta que Jaspr no tiene se escribe con `.element`.
- **Un evento global** (de `window` o `document`), con `web.EventStreamProviders`, que da un `Stream` tipado.

**De dónde salen.** Jaspr publica estas reglas como *skills* para agentes de código (`jaspr install-skills`), y vienen con el paquete, en `skills/` dentro de su carpeta de la caché de pub. **No se instalan**: un agente con ellas tendría dos fuentes sobre cómo escribir el código, y una no sabe nada de Kitsune. Su propio ejemplo de carga de datos rompe R13. **Se leen como referencia de la API**, y lo que importa está escrito arriba, adaptado.

**Y la *skill* `kitsune-screens` remite a esta página en vez de copiarla**, como al capítulo de Flutter. Una copia acabaría diciendo otra cosa.


## 7.9 El código en Dart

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

- **`part`, solo donde Dart lo exige o Kitsune para pantallas lo deja**: los subtipos de una clase `sealed`, que Dart pide en una sola biblioteca; el archivo generado de una pieza (`.g.dart`); y la manera 2 de organizar un componente por dentro, como [el botón de la etapa 3](04-what-responds.md#35-un-componente-repartido-en-varios-archivos). **Una vista repartida por ámbitos no usa `part`** (caso F7): un `part` no tiene importaciones propias, no puede tener sus propios `part` y no se importa.
- **Una lógica con archivo generado no puede ser un `part`**: ya tiene el suyo, su generado.
- **Un método no se muda a otro archivo**: Dart no reparte una clase en varios archivos. Al repartir una vista por ámbitos, un método que pinta pasa a función (*Clase, método o función*, en Kitsune para pantallas).
- **`message`, opcional sin romper la 2.0.** En Dart no se pueden mezclar parámetros opcionales posicionales con nombrados, así que `message` es **posicional y opcional**, y la clave entra por **un constructor con nombre**:

```dart
const ValidationFailuresResponseRule();                       // only its type
const ValidationFailuresResponseRule.keyed(KeyOrdersDataRule.addressMissing);
const ValidationFailuresResponseRule('quantity <= 0');        // 2.0: still compiles
```

- **Las pruebas miden `lib/`, no `test/`**, y **de una cadena cuenta lo que interpola**, aunque lleve otra cadena dentro: se lee contando las llaves, y lo demás es texto.

## 7.10 Los paquetes de este proyecto

**Kitsune para pantallas no nombra ningún paquete** (§4.4.2 de la Base): este proyecto usa [jaspr_riverpod](https://pub.dev/packages/jaspr_riverpod) para el estado y [jaspr_router](https://pub.dev/packages/jaspr_router) para las rutas, y con otros se cumplen las mismas reglas. Cómo encajan:

- **Una lógica es un *notifier* con su *provider***, con Riverpod 3, como en el tutorial de Flutter. **Un `ProviderScope` envuelve `ClientApp`** en `main.client.dart`, así que todas las piezas `@client` lo comparten aunque se hidraten por separado: es el estado que cruza piezas, por encima de `ClientApp` (*Dónde vive el estado*, arriba).
- **Se lee con el contexto**: `context.watch(searchLogicBoardProvider)` y `context.read(searchLogicBoardProvider.notifier)`. En el navegador lo hacen la vista o la sub-vista `@client` que lee la lógica; al generar, la página o el layout. Nunca un componente, una parte ni un ayudante.
- **Los injections son funciones** de `shared/injections/` (`buildInjectionShared()`), y solo las llaman las lógicas (F11).
- **El *provider* se escribe a mano** (`NotifierProvider`): con Jaspr 0.23, el generador de Riverpod deja a `build_runner` recompilando en bucle. Cuando `jaspr_builder` acepte una versión más nueva de `analyzer`, los *providers* pasan a `@riverpod` sin tocar a quien los lee.
- **Un layout es una `ShellRoute`** que envuelve a sus páginas, en `app/`. **Una pantalla no importa el router**: navega con un enlace, y la ruta la da un ayudante de `shared/helpers/` (`projectRoute(project.id)`), que usan el router y las pantallas sin conocerse.

**Los nombres que ponen**: el *provider* acaba en `Provider`, también escrito a mano (`searchLogicBoardProvider`). El estado de una lógica lo nombra el proyecto: `StateSearchBoard`.

**De cada paquete, la Base solo sabe su capa**, y la declara el proyecto en la lista `packages` de su `kitsune.json` (§4.5 de la Base). La herramienta comprueba que cada uno se importa solo en la suya:

```json
"packages": {
  "jaspr_riverpod": { "layer": "interface", "why": "The state of the page, and the injections" },
  "jaspr_router": { "layer": "interface", "why": "The routes" }
}
```

**Lo que es cada uno para una pantalla lo saben las pruebas del proyecto**, porque Kitsune para pantallas no conoce ningún paquete (*Cómo se ve leer una lógica*, en Kitsune para pantallas): las del ejemplo saben que **leer una lógica** es un `context.watch`, un `context.read` o un `context.listen`.

## 7.11 Lo que vigilan sus pruebas

Además de las de la Base y las de Kitsune para pantallas, las pruebas del proyecto vigilan lo que pone Jaspr:

- **`core/rules/` y `core/uses/` no importan `package:jaspr`, `package:web`, `package:universal_web`, `dart:js_interop` ni `dart:io`.** `infra/` importa lo de su entorno, y de Jaspr solo su anotación `@Import` (R31, R16).
- **Lo que alcanza el navegador por sus imports no importa directamente `package:jaspr/server.dart`, `dart:io` ni `dart:ffi`**: si una pieza lo necesita, lo importa con `@Import.onServer`. Y lo que alcanza la generación no importa directamente `package:web` ni `dart:js_interop`.
- **Desde una pieza `@client`, siguiendo los nombres que usa, no se llega a una pieza que importa con `@Import.onServer`**: el navegador no instancia nada de la generación (R14).
- **`interface/` no lee la fuente**: no importa `dart:io` ni lo que `infra/` usa para leer, y no hace peticiones (`fetch`) (R13). Lo que lee el disco o la red con un paquete lo declara el proyecto como un paquete de `core/` en `kitsune.json` (§4.5), y la herramienta lo vigila.
- **Un componente `@client` no recibe un data rule** como parámetro (R31, R37).
- **Un componente asíncrono de generación no nombra nada de `core/` salvo lo que su lógica le da**: ni consumers, ni injections, ni `infra/` (R13, R18).
- **Una pieza se reconoce como componente**, por su superclase o por lo que devuelve; **una pieza `@client` es pública aunque solo la use su archivo**, porque Jaspr la nombra desde lo que genera; y **sus estilos `@css` no cuentan** como miembros estáticos ni como algo suelto (*Las pantallas en Jaspr*).
- **La clase raíz de cada componente es su nombre en *kebab-case***, y sus `@keyframes` lo llevan delante (*Los estilos*), también en las partes de un componente repartido en varios archivos.

## 7.12 Arrancar el sitio desde un agente

**Un agente compila y sirve el sitio antes de entregar su guion**, para ver que se genera y qué dice el servidor ([el método del agente](../../../agents/agent/method.md), §4.3). En Jaspr hay cuatro cosas que saber, y la instalación del agente las apunta en los ajustes del proyecto:

- **`jaspr build` compila lo que corre en el navegador y, en modo estático, genera cada página.** Una página que no se genera, o un import que el navegador no puede alcanzar, sale aquí y no en las pruebas. Si el proyecto tiene un paso después de compilar, como escribir lo que no es una página, se corre también.
- **`jaspr serve` se arranca en segundo plano**, con su salida a un archivo, y se espera a que diga que está sirviendo. Después se pide cada página que tocó la rama, por su dirección, y se lee la salida buscando `Exception`, `Error` o una página que se genera vacía.
- **Las piezas `@client` solo corren en el navegador.** Si el agente tiene un navegador a mano, abre las páginas y lee su consola; si no, el guion lo cubre.
- **Se para del todo antes de volver a compilar.** `jaspr serve` arranca otros procesos, el de `build_runner` y el servidor web de desarrollo, y uno vivo ocupa sus puertos: se paran todos, no solo el primero. **`jaspr build` usa ese mismo puerto** para generar las páginas, así que con el servidor en marcha falla.
