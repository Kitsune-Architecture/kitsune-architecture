---
title: "Kitsune para Flutter"
version: "1.0"
spec: "2.1"
---
# Kitsune para Flutter

**La implementación de Kitsune para [Flutter](https://flutter.dev), versión 1.0**: lo que la [Documentación Base 2.1](../../spec/index.md) deja a cada tecnología, escrito para esta. Es normativa: un proyecto Kitsune en Flutter la cumple como cumple la Base.

## Qué es este documento

La Base de Kitsune deja una sola cosa a cada tecnología: **la estructura interna de `interface/`**, que *«es el único aspecto de Kitsune que no es universal»* (§4.4). Todo lo demás —las tres capas, `core/` entero, la jerarquía, los barriles, los nombres salvo su formato, el flujo, la respuesta universal— es igual en Flutter que en cualquier otra tecnología, y aquí no se repite.

Este documento hace dos cosas:

1. **Fija lo que la Base deja abierto**: el formato de los nombres, las sub-capas de `interface/`, las piezas de la pantalla y sus niveles, cómo navega cada una, dónde vive cada nivel y cómo se llama.
2. **Traduce las reglas de la Base a lo que se ve en Flutter**: qué es un barril cuando hay `part`, qué es una pieza cuando puede ser una clase, un método o una función.

**Manda la Base.** Una regla de este documento que contradiga la Base está mal escrita, no es una excepción. Y lo que ni la Base ni este documento cubren **no se resuelve por criterio propio**: se le pregunta a quien mantiene la arquitectura y se apunta como caso abierto.

**Tiene su propia versión.** Kitsune para Flutter cambia de versión cuando cambia lo que fija para Flutter, aunque la Base no cambie, y cada versión dice qué versión de la Base implementa: la 1.0 implementa la 2.1. Un proyecto declara las dos, por ejemplo *Kitsune 2.1 y Kitsune para Flutter 1.0*. **Su [agente](with-an-agent.md) va en pareja con ella**: el agente 1.0 trabaja con Kitsune para Flutter 1.0.

Los ejemplos usan los nombres del proyecto de ejemplo de Kitsune: un layout `home` con las páginas `projects` y `about`, y una página independiente `project_detail`.

**Para aprenderla construyendo**, el [tutorial de Kitsune para Flutter 1.0](../../tutorials/flutter/index.md) levanta ese proyecto paso a paso, con su código real.

## Las sub-capas de `interface/`

La Base fija dos invariantes de `interface/` (§4.4): **`shared/` existe y centraliza los injections**, y **`interface/` nunca tiene lógica de negocio**; todo lo que necesita de `core/` lo obtiene **por los consumers** (R13). El resto lo decide la implementación, y en Flutter son cuatro:

| Sub-capa | Qué contiene |
|---|---|
| `app/` | El widget raíz, el router y el tema. Es un barril compuesto (R10) |
| `layouts/` | **Pantallas que navegan entre páginas** que comparten algo, con sus páginas dentro |
| `pages/` | Páginas independientes, sin layout |
| `shared/` | **Lo global de toda la interfaz**: los injections, y todo lo que se comparte entre pantallas —componentes, diálogos, lógicas, ayudantes, extensiones— |

**La tabla de `shared/` no es una lista cerrada.** En `shared/` va **todo lo que se comparte a nivel de interfaz**, también un ayudante o una extensión: una carpeta nueva nace cuando algo se comparte. Una tabla de reparto es un inventario, no una regla (caso F12).

## Las piezas y sus niveles

| Pieza | Qué es | Navega |
|---|---|---|
| **Layout** | Una pantalla cuyo contenido **se navega por páginas que son rutas** del router, cada una con su ruta y su estado. **Es un layout porque todas comparten algo** —la navegación, un título, un botón—, y eso va **una vez, en el marco** | **Por rutas** |
| **Página** | De un layout o independiente: **una sola ruta**, compuesta de **vistas**. **Sin navegación**, sus vistas están a la vez, cada una en su espacio; **con navegación interna**, igual que un layout: algo compartido y una vista por cada destino | Por dentro, sin rutas |
| **Vista** | Una parte de la página, compuesta de **sub-vistas** | Por dentro, entre sus sub-vistas |
| **Sub-vista** | La subdivisión de una vista, compuesta de **partes de vista** | Por dentro, entre sus partes |
| **Parte de vista** | **El último nivel** | No |
| **Diálogo** | **Una vista superpuesta**: se abre sobre la página, encima de sus vistas, en vez de ocupar un sitio. Vive en `dialogs/` | Como una vista |
| **Componente** | Interfaz que **se reutiliza** | No |

**Los niveles, en una línea: página → vista → sub-vista → parte de vista**, en una página independiente y en una de layout por igual. **Cada nivel menos el último puede navegar entre los suyos, por dentro; solo el layout navega por rutas.**

**La página es la única entrada.** Desde fuera de una página no se llega jamás a una vista, menos a una sub-vista, y menos todavía a una parte. **Son divisiones del código de la página**, para repartir responsabilidades: son de ella, y nadie más las usa (cómo se asegura, en *Dónde vive cada nivel*). **La única vista que comparten varias piezas es la de su pantalla** —la de un layout, que usan sus páginas, o la que usan dos vistas de una página—, y **tampoco sale de ella** (*Quién lee la lógica*).

### Los criterios que las reparten, sin juicio

> **Layout o página: ¿cambia de ruta?** Un layout pasa de una página a otra por el router; una página es una sola ruta, aunque navegue por dentro.

> **Un layout siempre tiene páginas.** Si no hay rutas que navegar, no es un layout: es una página, por grande que sea. El tamaño no es una responsabilidad.

> **Dos ejes, y no se mezclan.** Vista, sub-vista y parte se definen por **dónde están**: es la composición de una página. **Lo que se usa en más de un sitio se define por reutilizarse**, y es un componente desde el principio, **si no lee nada** (*Un componente es independiente*). **Si lee la lógica, es una vista de su pantalla, compartida**: el nivel lo dice lo que hace la pieza, y el sitio, su alcance (caso F2). Lo que no existe es una vista que se reutilice fuera de su pantalla.

> **Reutilizar no es replicar.** Una vista que se pinta varias veces en su sitio —una por panel de una pantalla dividida— sigue siendo vista: aparece en un solo sitio, y es ese sitio el que se divide.

> **Una vista que pone otra: ámbito o destino** (caso F8). **Lo que pinta una sola vista dentro de sí es un ámbito suyo**, en su carpeta: una figura que solo aparece dentro de un lienzo es del lienzo. **Lo que es el destino de una navegación es una vista de la página, y la pone la página**: el panel activo de un raíl, el documento que enseña un marco. La vista que lo enseña pinta lo compartido —la tira, el marco— y recibe lo de dentro por un `builder`, **sin importar la vista que enseña**; la lista de los destinos, si la hay, es composición y vive en la página.

> **Los diálogos son su propia categoría: `dialogs/`**, al mismo nivel que `views/` y `components/`. **Un diálogo es una vista superpuesta**: se abre **sobre la página**, encima de las vistas que tiene debajo, y **sigue siendo una vista** —una parte de la pantalla, que se divide en sub-vistas y partes como cualquier otra—. **Si es una vista, ¿por qué no está en `views/`?** Porque `views/` guarda las que ocupan un sitio de la página, y un diálogo no ocupa ninguno: aparece encima de todas y se va. Separarlas dice, con solo mirar la carpeta, cuáles componen la página y cuáles se le superponen. El tipo es `Dialog`, con el dueño al final (`NameDialogProjectsHome`). **Su alcance es el de siempre**: el de una pantalla, en `<pantalla>/dialogs/`; el que abren varias pantallas, en `shared/dialogs/` (`ConfirmDialogShared`).

**Una sub-vista** es **un destino de la navegación interna de su vista**, **o una región de la vista que se nombra por lo que el usuario ve**: un panel, una barra, una lista, una sección.

**Una parte** es una pieza de una sub-vista que **se repite dentro de ella** (la fila de una lista), **o tiene su propio estado** (un controlador, una animación, un desplazamiento), **o se nombra como pieza de la sub-vista** (su cabecera, su pie).

**Lo que no cumple ninguno no es una pieza**: es cómo quien lo contiene coloca sus piezas —la columna que las apila, el relleno entre ellas, el separador—. Se queda en su `build` y no lleva nombre de nivel. **Una pieza, en cambio, nunca se escribe dentro del `build`** de quien la contiene: es una clase, un método o una función (abajo).

### Los componentes

**Dos alcances, y el alcance decide dónde vive el archivo**, no si algo es componente:

| Alcance | Dónde | Cuándo |
|---|---|---|
| **Global** | `shared/components/` | Lo usa más de una pantalla |
| **De su pantalla** | `<pantalla>/components/` | Lo usan dos sub-vistas, dos vistas o la pantalla y una de sus vistas. **Es lo global de esa pantalla** |

**Una vista no tiene componentes.** Lo que comparten dos sub-vistas o dos partes **no se deja en una de ellas**: es un componente de su pantalla. Así cada cosa tiene un solo sitio y se encuentra sin pensar: una parte está en su sub-vista; si la usa más de una, es un componente. Un tercer alcance, el de la vista, costaría sin aportar nada: el día que una segunda vista necesitara lo mismo, habría que mover el archivo y reescribir sus importaciones.

**Las carpetas de una pantalla no se crean vacías.** `components/`, `dialogs/` o `views/` aparecen cuando hay algo que meter dentro. Solo los contenedores fijos de `core/` existen desde el primer commit, porque la Base los fija.

**Un componente no tiene los niveles de una vista.** Son casos distintos: una vista es una división de su página, y un componente, una pieza que se reutiliza. **Su archivo principal sí sigue la nomenclatura**, con su dueño al final: `ButtonComponentShared`, `ButtonComponentProjectDetail`. **Y también se subdivide si crece mucho** (*Cómo se organiza por dentro*, abajo), pero **sus piezas de dentro no son sub-vistas ni partes**: se nombran por su papel, como una clase auxiliar (§6.3 de la Base), sin nombre de nivel.

**Un archivo, un componente**: dos componentes no comparten archivo, y uno que se usa fuera de su archivo va en el suyo (caso F6).

#### Un componente es independiente

**Un componente recibe todo por parámetros**, y se puede llevar a otro proyecto con su carpeta sin tocarlo por dentro. Lo que enseña y lo que hace le llega de quien lo usa: los datos, y lo que pasa al pulsar, como funciones.

- **No lee nada.** Ni una lógica, ni un provider, ni un injection: no es un `ConsumerWidget`, no recibe un `ref` y no llama a ningún `of(context)` del proyecto. **La lógica la lee quien lo usa**, la vista o la sub-vista, y se lo pasa (*Quién lee la lógica*).
- **No importa el núcleo.** **Se construye a la medida de lo que enseña**: si muestra un título, pide un `String`, y le da igual de dónde venga. Si un data rule tiene cinco datos que se ven, el componente pide esos cinco, cada uno con su tipo, sin conocer el data rule. Un valor del núcleo que solo elige —un `enum`— se cambia por uno del componente o por lo que enseña. **Lo que decide una regla del producto lo llama quien lo usa**, y le pasa el resultado.
- **No importa ayudantes.** Lo que un ayudante escribe —una frase con los números del núcleo, un color elegido— le llega hecho. Una función pura que **solo usa él** se muda dentro, como pieza suya.
- **No actúa fuera: avisa.** Navegar, abrir un enlace o elegir un archivo son decisiones de la pantalla —adónde se va, qué carpeta, qué se hace si falla—, y el mismo botón en otra pantalla haría otra cosa: el componente recibe `onOpen`, `onPick` u `onGo`, y quien lo pone decide.

**Lo que sí usa:**

- **El tema** (las extensiones del contexto, `Theme.of`): es cómo se ve toda la aplicación, no un dato del componente. Al llevarlo a otro proyecto se sustituye en un solo sitio.
- **Otros componentes**, de `shared/` o de su misma pantalla: son independientes como él, así que llevarse uno es llevarse también los que usa, y nada más. Prohibirlo obligaría a copiar los controles dentro de cada componente.
- **Los paquetes que pintan** —un reproductor, un visor, una animación—, con su dependencia: lo que pinta es lo que el componente es.
- **Y puede dar por contexto, nunca leer** (`InheritedWidget`): dar algo a su `child` es su salida, como hace `Theme`, y lo que recibe le sigue llegando por parámetro. **Lo que da lo leen las vistas y las páginas**, no otros componentes (caso F4).

**Por qué.** Lo que hace dependiente a un componente es **lo que lee sin pedirlo**. Uno que recibe un tipo del núcleo hay que reescribirlo en otro proyecto; uno que pide un `String`, no: solo cambia quien lo usa. Lo que da hacia abajo no lo ata a nada.

#### Cómo se organiza por dentro

**El componente es la cabeza, de donde parte todo**, y **todo lo suyo está en su carpeta**. Sus datos y sus acciones son parámetros normales; **solo va aparte una clase que agrupa opciones** —su tema, sus ajustes, sus animaciones—, para que quien lo usa le pase solo las que decide usar en vez de una lista interminable de parámetros. Las animaciones las puede recibir como clases, o tenerlas dentro y elegir una con un `enum`.

**Cómo se reparte lo decide quien lo escribe, según lo complejo que sea**, y ninguna prueba lo vigila. Tres maneras:

1. **En un solo archivo**, si no es complejo: el componente y sus clases, juntos.
2. **Con `part`, si tiene cierta complejidad**: la cabeza es **la única biblioteca**, y todo lo demás va en **un solo `container/` genérico**, como `part of` la cabeza, **un archivo por concepto** —el tema, los ajustes, la animación— **con sus variantes dentro de su archivo**. Sin contenedores con nombre ni sub-Dominios: tendrían su barril, serían otra biblioteca, y el componente quedaría hecho de dos.
3. **Con `export`, si tiene mucha**: necesita contenedores con nombre o sub-Dominios. **Cada archivo es su propia biblioteca**, cada contenedor con nombre tiene su barril, y **cada barril exporta solo lo que se usa fuera**: la cabeza exporta la clase base de la animación, que es el tipo de un parámetro suyo, y no sus variantes, que quien lo usa alcanza con sus constructores y nunca nombra.

```text
shared/components/button/                   ← la manera 2
├── button_component_shared.dart            ← la cabeza y la única biblioteca: el componente y sus `part`
└── container/                              ← genérico, sin barril
    ├── theme_button_shared.dart            ← ThemeButtonShared
    ├── settings_button_shared.dart         ← SettingsButtonShared
    └── animation_button_shared.dart        ← AnimationButtonShared, sellada, y sus variantes, privadas
```

|  | 2 · Con `part` | 3 · Con `export` |
|---|---|---|
| Lo privado | El componente ve lo privado de sus clases, y nadie más | Lo que usa el componente tiene que ser público |
| Las variantes de un concepto | Privadas: fuera no existen | Públicas para Dart, pero su barril no las exporta |
| Una clase base con variantes | Puede ser `sealed` | Solo `abstract`: Dart pide los subtipos de una sellada en su misma biblioteca |
| Las importaciones | Todas en la cabeza | Cada archivo, las suyas |

**En las tres, quien lo usa importa solo la cabeza**, que es el barril compuesto de la Base: el elemento central que reúne lo demás, con `part` o importando y exportando. **Las clases que recibe un componente son parte de él**, no otra clase principal, aunque las construya quien lo usa (caso F5).

## La dirección de las dependencias

**El de fuera conoce al de dentro, y el de dentro no sabe quién lo usa**: la regla de dependencias de la arquitectura limpia, que la Base ya sigue entre capas, llevada dentro de `interface/`.

- **`interface/` conoce a `core/`, y `core/` no conoce a `interface/`** (R12).
- **En una pantalla**, la página conoce sus vistas, la vista sus sub-vistas y sus partes, y todas usan componentes. **El componente es lo más de dentro: no conoce a nadie** (*Un componente es independiente*).
- **Todas las piezas apuntan a la lógica, y la lógica no conoce a ninguna**: no importa una vista, un componente ni un diálogo.
- **Un ayudante es puro: conoce tipos, no lee estado.** Puede usar los tipos de una lógica o de un componente —están más dentro—, pero no lee una lógica: no recibe un `WidgetRef` ni importa un provider. Si algo de un ayudante necesita leerla, **lo lee quien lo llama** y se lo pasa; y si además abre un diálogo, es un diálogo.
- **Lo de una pantalla puede usar `shared/`, y `shared/` nada de una pantalla.**

**Y otra regla, distinta, por dónde se entra**: desde fuera no se alcanza lo de dentro de algo cerrado sino por su puerta. Nada de fuera de una pantalla usa sus piezas, y lo de un `container/` solo se alcanza por su barril (R8).

## Cómo navega cada una

### Entre pantallas: por nombre

**Toda la navegación entre pantallas pasa por el router; nunca `Navigator` para cambiar de ruta.** Las rutas se declaran tipadas en `app/router/`, pero **se navegan por nombre**: `context.pushNamed(ProjectDetailPage.name)`. Llamarlas tipadas obligaría a una pantalla a importar `app/router/`, y eso invierte la dependencia: `app/` compone la interfaz, no al revés.

**`Navigator` solo para cerrar el diálogo que uno abrió**: `Navigator.of(context).pop(resultado)` es la forma estándar de `showDialog`, no un cambio de pantalla.

### El layout, con el router

- **Un layout es un `ShellRoute`**: el marco se declara **una vez** y envuelve a sus páginas, que son sus rutas hijas. La página activa se deriva de la ruta: no hay estado manual.
- **`ShellRoute`, no `StatefulShellRoute`**, cuando el layout se abre encima de otra pantalla: el `goBranch` de este último destruye la pantalla de debajo.
- **Cómo se entra en un layout es otra cosa, y la decide la navegación**:
  - **con `go`, es un destino**: lo de antes se destruye;
  - **con `push`, se abre encima**: lo de antes sigue vivo debajo, y `pop` vuelve a ello tal como estaba. **Dentro, se cambia de página con `pushReplacement`**, que sustituye la de arriba sin tocar lo de debajo; volver no se guarda a mano, porque la pila del `Navigator` ya es el registro de dónde se estaba. Abrirlo estando ya dentro va a su página, no apila otro.

### La página, la vista y la sub-vista, por dentro

**Por estado, en la lógica del dueño.** La pieza que navega —la página, la vista o la sub-vista— guarda **cuál de los suyos se ve** en su lógica. **Lo compartido —la navegación, el título— lo pinta el dueño una vez**, y debajo, lo que toca. Es lo mismo que hace un layout, sin el router.

- **Si lo que se ve tiene que durar más que la pantalla** —volver y encontrar la misma sección—, la lógica lo guarda donde el proyecto ya guarda su sesión. **Nunca en la ruta**: sería una segunda fuente de verdad para lo mismo.
- **Sin un `Navigator` anidado.** Daría la pila y la animación, pero es otra vez un router, con su estado aparte, para algo que no son destinos.

## Dónde vive cada nivel y cómo se llama

### Cada vista, su biblioteca

```text
pages/<página>/
├── <página>_page.dart                    ← la página (barril compuesto)
├── components/                           ← lo global de la página
├── dialogs/                              ← sus diálogos
├── logic/
└── views/
    ├── views_<página>.dart               ← barril de las vistas
    ├── <vista>/
    │   └── <vista>_view_<página>.dart    ← la vista, con sus sub-vistas y sus partes
    └── <otra>/                           ← cuando alguno de sus ámbitos va a su archivo
        ├── <otra>_view_<página>.dart     ← la vista: importa sus ámbitos y no los exporta
        ├── <crece>/                      ← un ámbito que crecerá: sub-Dominio
        │   └── <crece>_sub_view_<otra>_<página>.dart ← su propio barril mientras está solo
        └── container/                    ← los que no crecerán; sin barril
            ├── <ámbito>_sub_view_<otra>_<página>.dart ← su biblioteca: un ámbito, sus sub-vistas y sus partes
            └── <ámbito>_sub_view_<otra>_<página>.dart
```

- **Cada vista es su propia biblioteca**, en su archivo, **pública y con su dueño en el nombre**: `TaskListViewProjectDetail`. La página y el barril de `views/` la importan.
- **Sus sub-vistas, privadas, en el mismo archivo de la vista**: `_ListSubViewTaskList`. Si un ámbito de la vista va a su archivo, sus sub-vistas van con él (*Cuándo se reparte…* y *El archivo de la vista…*, abajo).
- **Las partes de una sub-vista, siempre en el archivo de su sub-vista**, sin más niveles: `_HeaderPartViewList`. **Si una sub-vista tiene tantas partes que pide otro archivo, lo que hay que partir es la sub-vista**: son dos sub-vistas, no un nivel más.

**Por qué la vista y no la página.** Con la página entera como una sola biblioteca, todas sus vistas compartirían **un solo espacio de nombres privados** —dos vistas no podrían tener cada una su `_EmptyView`— y una sola lista de importaciones para todas. Cada vista con su biblioteca es pequeña, se prueba sola, y deja intactos los barriles de Kitsune.

### Cuándo se reparte el archivo de una vista: por ámbitos, cuando hace falta

**Un ámbito se queda en el archivo de su vista**, ordenado y con sus piezas nombradas por su nivel, **mientras el archivo siga siendo simple y el ámbito no vaya a crecer**. **Va a su archivo cuando una de las dos deja de ser verdad**, y sale entero, con sus sub-vistas y sus partes: el reparto es **por separación de responsabilidades**. **No por un número de líneas**, que no es un criterio: lo que se mira es **lo complejo que se ha vuelto el archivo** y **si el ámbito crecerá**. Es un juicio, y lo hace quien trabaja sobre la vista, con la misma pregunta de siempre, y lo deja escrito en el plan de ese trabajo (caso F10).

**Por qué no siempre.** Repartir tiene un coste: cada ámbito en otro archivo, con su nombre público y su cadena de dueños, y la vista importándolos. **Se paga cuando separar lo que cambia por razones distintas ayuda a trabajar en ello.** En una vista simple con ámbitos pequeños que no van a crecer, se encuentran mejor juntos, y separarlos no protege nada.

**Adónde va el que sale lo dice la Base**, no este documento, y lo elige quien lo saca según si ese ámbito va a crecer. **El Genérico, `container/`, es el nivel terminal**: para lo que son pocos elementos simples que no crecerán, y solo existe cuando hay más de un archivo real. **Un ámbito que va a crecer es un sub-Dominio**, con su carpeta: empieza con un archivo, que es su propio barril, y se subdivide cuando lo pide. **Así que las salidas son tres, con una sola pregunta**: se queda, va al `container/` de la vista o va a su sub-Dominio. **No hay criterio escrito de cuándo crece**, porque no puede haberlo: es un juicio sobre cada concepto, que se hace preguntándose *¿por qué crecería?*, y desde el inicio, no *«ya se cambiará»*. Si un ámbito resulta crecer, la Base deja cambiar su contenedor sin romper nada.

**Qué es un ámbito**: una parte de la vista que **se ocupa de una cosa distinta** —su propio dato, su propia selección, su propia sección— y que **cambia por sus propios motivos**. Puede tener varias sub-vistas.

- **Un ejemplo de varios que se reparten**: un panel de formato con una sección por cada cosa que se puede seleccionar —imagen, tabla, gráfico—. Cada una cambia cuando cambia lo suyo, y cada una crecerá con lo que se pueda hacer con ella: **se reparte, una por archivo**.
- **Un ejemplo de varios que se quedan**: una página sencilla con tres secciones pequeñas, cada una de su cosa, que no van a crecer nunca. Son ámbitos distintos, **y se quedan en el archivo de su vista**, cada uno con su sub-vista nombrada.
- **Un ejemplo de uno**: un explorador con su árbol, su barra de crear y sus estados vacío y fallido. Todo es el árbol: **se queda en un archivo**, mida lo que mida.

**La prueba del ámbito: qué petición lo haría cambiar.** Es la responsabilidad única en las palabras de quien la formuló: *reúne lo que cambia por las mismas razones; separa lo que cambia por razones distintas*, y las razones son las personas que piden los cambios. **Si el proyecto tiene sus peticiones escritas** —un documento por funcionalidad—, **dos trozos que gobiernan documentos distintos son ámbitos distintos**. Es la prueba y no la definición: un mismo documento puede cubrir dos ámbitos, y ahí manda la definición.

**Cuándo se aplica**: siempre que se trabaja sobre una vista. Si al tocarla tiene varios ámbitos juntos, en ese mismo trabajo se juzga si alguno tiene que salir, y el juicio, ámbito por ámbito, queda escrito en su plan.

**Lo que se reparte son las piezas, no el estado** (caso F9). Cuando una vista tiene estado —una clase con sus variables y sus métodos— y sus ámbitos salen a sus archivos, **el estado se queda entero en su clase**, en el archivo de la vista: sus variables son las del widget —el foco, los desplazamientos, lo que dura un gesto— y sus métodos son los que las usan, sirvan al ámbito que sirvan. **Lo que sale de cada ámbito es lo que pinta**: sus sub-vistas y sus partes, y los métodos que pintan, que pasan a funciones. **Un método que usa las variables de su clase es un método** (*Clase, método o función*, abajo): sacarlo solo lo convierte en una función que recibe esas mismas variables. Lo que cambia por razones distintas ya tiene su sitio fuera del estado —lo que es del producto, en la lógica; la aritmética, en piezas puras; los textos y las cuentas de un concepto, en sus ayudantes—, y lo que queda es el pegamento entre el gesto, la pantalla y la lógica, que comparte las variables. **Un estado grande se organiza, no se parte**: sus miembros, en bloques por lo que sirven, cada uno con un comentario que lo nombra.

### El archivo de la vista es un barril compuesto, sin `part`

Al repartir, **cada ámbito es su propia biblioteca**, con sus importaciones, y **la vista los importa sin exportarlos**: su archivo reúne sus ámbitos y solo expone la vista. Uno que es un sub-Dominio se importa **por su barril**, como cualquier Dominio, **y solo desde dentro de su vista**: el archivo de la vista es la puerta de sus ámbitos, como un layout lo es de sus páginas, y desde fuera no se llega a uno ni por su barril. Nivel a nivel: a un sub-Dominio anidado, solo desde dentro del que lo contiene (caso F7).

**Lo privado es un concepto, no el `_` de Dart.** Una sub-vista es privada porque nadie más que su vista la usa, esté donde esté. **Lo que la protege depende de dónde esté:**

- **En el archivo de su vista**, el `_` de Dart: `_ListSubViewTaskList`.
- **En su propio archivo**, es pública para Dart y sigue siendo privada en el concepto. Lleva **su cadena entera de dueños**, porque un nombre público es único en todo el proyecto: `BoardSubViewTaskListProjectDetail` es la sub-vista *Board* de la vista *TaskList* de *ProjectDetail*, y su archivo lleva la misma cadena, `board_sub_view_task_list_project_detail.dart`. La protegen **su nombre**, que dice de quién es; **el barril de su contenedor**, que no existe, y el de su pantalla, que no la exporta; y **dos pruebas**: **el acceso de R8** (lo que vive en un `container/` no se importa desde fuera de su Dominio, también desde otra vista de la misma pantalla, y a un sub-Dominio, solo desde dentro de su vista y por su barril, nivel a nivel) y **la pieza ajena** (nada de fuera de una pantalla importa una pieza suya). **Un ámbito sub-Dominio lleva la misma cadena**: el de la tabla de un lienzo de informes es `TableSubViewCanvasReport`, en `views/canvas/table/`.
- **Lo que no cruza de archivo sigue con `_`**: una parte que solo usa su sub-vista se queda en el archivo de ella, privada.

**Por qué no `part`.** Repetía con la privacidad de Dart una protección que ya dan el nombre y las pruebas, y a cambio ponía sus límites: un `part` no tiene importaciones propias, no puede tener sus propios `part` y no se importa. **La propia Base usa `part` cuando el lenguaje lo exige** —los subtipos de una clase sellada, que Dart pide en una sola biblioteca—, y eso sigue valiendo: es un caso del lenguaje, no de privacidad. **El `part` de un componente es otro caso**, con otra razón (*Cómo se organiza por dentro*, manera 2).

**La Base llama «barril compuesto» a dos cosas, y conviene no confundirlas:**

- **el compuesto con contenedor**: un elemento central —la app, el router, el layout, la página, **la vista repartida**— que además reúne otros archivos reales de su contenedor;
- **el compuesto de archivo único**: cuando un Dominio tiene **un solo archivo real**, ese archivo es a la vez el elemento y su punto de acceso. **Es un archivo final que hace de entrada porque está solo**, y no reúne nada. Una lógica con su archivo generado es de este tipo: su `part` del `.g.dart` no cuenta, porque **para Kitsune los generados son invisibles**.

**Por eso una lógica no puede ser un `part`**: ya tiene el suyo, su generado.

### Clase, método o función: lo dice lo que la pieza necesita

Una sub-vista o una parte puede ser **una clase, un método o una función privada del archivo**, y se elige por lo que necesita, no por cuántas haya:

- **Una clase**, si tiene **estado propio** —un controlador, una animación, un desplazamiento— **o lee la lógica por su cuenta**: `StatefulWidget`, `ConsumerWidget`. Ni un método ni una función pueden tener estado propio.
- **Un método**, si no tiene estado propio pero **usa lo de su dueño**: los campos de su clase. `_listSubViewTaskList()`.
- **Una función privada del archivo**, si no tiene estado propio y **solo necesita lo que recibe**: `_headerPartViewList(context, title)`.
- **Las tres llevan el nombre de su nivel**, como la Base nombra los métodos de una vista con la regla posicional (`_headerView()`, `_formViewLogin()`). Con él, una pieza es tan visible como una clase, y ninguna queda escondida.
- **Al repartir por ámbitos**, las clases y las funciones se mudan tal cual al archivo de su ámbito, y **lo que la vista usa de él pasa a público, con su cadena de dueños**; **un método no puede mudarse**, porque Dart no reparte una clase en varios archivos: **pasa a función**, recibiendo lo que antes tomaba de su dueño. **Se mudan las piezas que pintan**; el estado de la vista, con sus métodos, se queda (caso F9, arriba).
- **Lo que se separa del `build` tiene que ser una pieza**: una sub-vista, una parte o una pieza con su papel. **Un método que solo devuelve el `build` entero no es una pieza**, y su contenido va en el `build`. **Si un cambio deja así un método que antes tenía motivo, se vuelve a juntar.**
- **Fuera de una vista, lo que devuelve un `Widget` cae en algo que ya existe**, sin categoría nueva (caso F1):
  - **en un componente**, sus piezas de dentro se nombran por su papel (*Los componentes*);
  - **en una página o un layout**: lo que solo es el resto del `build` se junta con él; una región con nombre es una vista o una sub-vista; un diálogo va a `dialogs/`;
  - **y en cualquier sitio**: una correspondencia pura —qué icono o qué texto le toca a algo— es un **ayudante**; un trozo de interfaz que comparten dos piezas, un **componente** de su pantalla; el que usa una sola, una **parte** suya.

**Lo que se pierde sin clase**: un método o una función no pueden ser `const` ni salen como un nodo propio en el árbol de widgets al depurar. Una pieza fija que nunca cambia gana algo siendo una clase `const`; una cuyos datos vienen de su dueño se reconstruye con él igual.

### Quién lee la lógica

**La vista y la sub-vista leen la lógica; la parte recibe lo que enseña.** Una parte puede tener su propio estado de pantalla, pero **no lee la lógica de su pantalla**. **Si una parte necesita leerla por su cuenta, es una sub-vista**: tiene dato propio, y eso es lo que la distingue.

- **Por qué**: el nivel dice la responsabilidad. La sub-vista es la dueña del dato de su región, y la parte, de cómo se ve. Una parte que recibe sus datos se prueba dándoselos.
- **Leer más abajo reconstruye menos.** Si una parte necesita su propia reconstrucción, **pasa a ser sub-vista**: la regla no se salta.

**Un componente no lee la lógica** (*Un componente es independiente*). **Lo que la lee y comparten dos vistas, o dos páginas de un layout, es una vista de su pantalla, compartida** (caso F2): vive en `<pantalla>/views/<concepto>/`, lee la lógica y pinta el componente, que se queda en `components/` sin leer nada. Es la regla de la parte llevada un nivel arriba: si una parte necesita leer la lógica, es una sub-vista; **si un componente necesita leerla, es una vista**.

- **Su límite, uno solo: una vista se usa solo dentro de su pantalla** —su página, o su layout y las páginas de dentro—. Lo vigila la prueba que compara el nombre con la ruta del archivo que la usa.
- **Vigilar algo que cambia fuera** —un archivo en disco— **es de una lógica**, y la lee la vista que pinta: al componente le llega el valor que cambia —la ruta y su versión—, no el vigilante (caso F3).
- **Lo que se da por contexto lo leen las vistas y las páginas** (caso F4). Un componente puede darlo; si el que lo necesita es otro componente, se lo pasa por parámetro quien lo pone.

### Los nombres: el dueño va en el nombre

**El formato es el de Dart** (§6 de la Base): carpetas y archivos en snake_case (`task_list_view_project_detail.dart`), clases y tipos en UpperCamelCase (`TaskListViewProjectDetail`), y métodos y funciones en lowerCamelCase (`_formViewLogin()`). El orden de los segmentos es el de la Base, también en lo privado y en los campos y constantes; las variables locales y los parámetros quedan fuera.

**La nomenclatura es la que protege que una pieza no se use donde no corresponde**, porque dice de quién es. **La regla posicional de la Base se lleva hasta donde está el dueño en `interface/`**: la cadena de dominios llega **hasta la sub-capa**, no se corta en la estructura.

**El orden: concepto, tipo y dueño** —`<Concepto><Tipo><Dueño>`—, el mismo que ya lleva lo de `shared/` (`TasksLogicShared`, donde el dueño es la sub-capa) y el mismo con que la Base nombra los métodos de una vista (`_formViewLogin()`). **El dueño va siempre al final.**

| Pieza | Nombre |
|---|---|
| Vista de una página independiente | `TaskListViewProjectDetail` · `task_list_view_project_detail.dart` |
| Página de un layout | `ProjectsPageHome` |
| Vista de un layout | `NavigationViewHome` |
| Vista de una página de un layout | `<Vista>View<Página><Layout>`: `GridViewProjectsHome` |
| Lógica, componente o ayudante de una pantalla | `FilterLogicProjectDetail`, `EmptyComponentHome`, `DueHelperProjectDetail` |
| Diálogo de una pantalla | `NameDialogProjectsHome` |
| Lo de `shared/` | lleva `Shared`: `TasksLogicShared`, `NumberFieldComponentShared`, `ConfirmDialogShared` |

- **El dueño no se nombra a sí mismo**: `ProjectDetailPage`, `ProjectDetailLogic`, `HomeLayout`. Por encima solo tienen la sub-capa, como `TasksServiceRule` no dice `core`.
- **Lo privado lleva solo lo que lo hace único en su biblioteca**, con el mismo orden y su vista o su sub-vista como dueña: `_ListSubViewTaskList`, `_HeaderPartViewList`. Fuera de ella no existe.
- **Una clase privada que no es visual** —un puente, un adaptador, un escuchador— **sigue el mismo orden posicional**: `_ListenerWindowLogicShared`, no `_WindowLogicSharedListener`. La Base no distingue entre público y privado.
- **Los miembros públicos de un elemento** —su estado, sus enums, el tema o la configuración que recibe un componente— **se nombran por su papel, después el concepto de su elemento y al final su dueño**, `<Papel><Concepto><Dueño>`, y **nunca con el sufijo de un elemento de Kitsune** (§6.3 de la Base): el tema de `ButtonRailComponentShared` es `ThemeButtonRailShared`; el estado de `TasksLogicShared`, `StateTasksShared`. **El dueño va también aquí, y no solo cuando se repite**: dos componentes `ButtonRail` de dueños distintos tendrían cada uno su `ThemeButtonRail…`, y el nombre es público.
- **Los barriles no cambian**: `{contenedor}_{padre}.dart` —`views_project_detail.dart`, `components_home.dart`—, porque no son elementos.
- **Por qué en todas, y no solo cuando un nombre se repite**: para que esté construido correctamente desde el comienzo. La Base pide que un nombre sea **unívoco en todo el proyecto**, y que un dominio anidado lleve siempre su cadena, *exista o no otro con el mismo nombre*, para que la aparición de un homónimo no obligue a renombrar.

**Que la página sea la única entrada a sus vistas lo sostienen el nombre y su prueba**: una `TaskListViewProjectDetail` usada desde otra pantalla se lee como lo que es, y la prueba compara el nombre con la ruta del archivo que la usa. **Por debajo de la vista lo sostienen además el lenguaje**, con lo privado de su archivo, **y el acceso de R8**, con lo que vive en su `container/`.

**Un proyecto que adopta esta regla con código previo**: la prueba nace con **la lista de los nombres que todavía no llevan su dueño**, y **la lista tiene su propio trabajo que la vacía**, partido en bloques; entre medias, cada trabajo que toca una pantalla puede sacar lo suyo, y **lo nuevo nace con su dueño**. La lista solo puede vaciarse (§8.4 de la Base). **Por qué un trabajo propio y no «poco a poco»**: una lista que espera a que alguien toque cada pantalla no se mueve.

## `shared/` y los injections

**Los injections son globales, viven en `shared/injections/` y son el único sitio que decide qué servicio se usa.** Nadie más crea un consumer ni un servicio: el día que un servicio local tenga que cambiarse por uno en línea, el cambio se hace en el injection y ninguna pantalla se entera.

**Quién los lee dentro de la interfaz** (caso F11):

- **Lo normal es ir por una lógica**, que es la que coordina y mantiene el estado.
- **Si ya hay una lógica que gestiona esa pantalla** y lo que se necesita encaja con lo que hace, **va dentro de ella**.
- **Si es algo distinto**, se crea otra lógica o se lee directamente.
- **Leer directamente** en una vista, una página o un componente vale **solo para lo simple**: **un solo injection**, sin juntarlo con nada, sin estado y sin coordinar.

**Por qué**: si una vista va juntando injections, acaba coordinando, que es el trabajo de una lógica. Pero obligar siempre a una lógica dejaría lógicas huecas, que solo pasan una respuesta.

## Los fallos: la clave y la frase

La Base dice el principio (§5.3): **`core/` decide por qué falló, y la interfaz decide cómo decirlo**. Aquí están las formas que tiene en Flutter. Cuál usa cada proyecto lo decide él.

**Las dos formas de la clave**, cada una para lo suyo:

- **El tipo**, cuando el fallo **lleva datos** o la interfaz **hace algo distinto** con él: un fallo propio que refina uno de los cinco (§4.3) y lleva sus datos como campos, con tipo. Por ejemplo, un conflicto que dice cuántos elementos usan lo que se quiere borrar, o un fallo que hace que el arranque cierre la ventana porque otra instancia ya tiene abierto lo mismo. **Y también cuando la razón es la misma en todos los dominios**, aunque no lleve datos: un código es de un dominio, y la misma razón escrita en cada uno serían diez códigos iguales. Por ejemplo, que no haya nada abierto, o que los datos los guardara una versión más nueva de la aplicación, cuando eso sale de una base de datos que comparten todos los services.
- **Un código propio**, cuando **lo único que cambia es la frase**: un `enum` de cada dominio, en su `rules/data/`, que implementa la interfaz que declara la taxonomía, `KeyFailuresResponseRule`. Es la forma de la mayoría: un tipo sería una clase entera para cambiar una frase.

Las dos se juntan cuando hace falta: un fallo propio con datos también puede llevar un código, que dice en qué operación ocurrió.

**`message`, opcional sin romper la v2.** En Dart no se pueden mezclar parámetros opcionales posicionales con nombrados, así que `message` pasa a ser **posicional y opcional**, y la clave entra por **un constructor con nombre**:

```dart
const ValidationFailuresResponseRule();                       // only its type
const ValidationFailuresResponseRule.keyed(KeyOrdersDataRule.addressMissing);
const ValidationFailuresResponseRule('quantity <= 0');        // v2: still compiles
```

El texto de `message` es técnico, en el idioma del código, y **solo cuando le añade algo al registro**: la excepción ya la guarda la frontera de error.

**La frase, en un solo sitio de la interfaz**: un ayudante de `shared/helpers/` que **resuelve por el tipo y después por el código**, con un `switch` exhaustivo, y que da **una frase general por cada uno de los cinco tipos** para el fallo sin clave. Así, un código nuevo sin su frase **no compila**, y lo que se dice antes de pulsar y lo que se dice si se insiste salen del mismo sitio. **Nada de la interfaz lee `message`.**

**La traducción.** Con un solo idioma, las frases se escriben en Dart, como el resto del texto de la interfaz. Con varios, la forma de Flutter es **`gen_l10n`**: los textos van a un archivo `.arb` por idioma, y el ayudante devuelve `l10n.addressMissing` en vez de la frase; pide las traducciones de un `BuildContext`, así que quien convierte el fallo en texto lo hace con uno delante. **Lo que no se hace es mezclar**: una interfaz con unos textos en `.arb` y el resto en el código tiene dos maneras de tener sus textos.

**El contenido del proyecto no es una frase para la persona**, y se queda en `core/`: *«Sin título»*, el nombre con que nace un elemento nuevo, el texto de una plantilla. Lleva el idioma del proyecto, que la persona edita, y no el de la interfaz. **Cuando la misma palabra se usa en los dos sitios, cada uno tiene la suya**: el contenido lleva en `core/` su palabra, y la interfaz dice lo mismo con las suyas, en un ayudante. Hoy pueden decir lo mismo; el día que la interfaz hable otro idioma, solo cambian las suyas.

**La prueba de arquitectura de los fallos** (`test/architecture/failures_architecture_test.dart`) vigila **cuatro reglas**, las tres del §8.4 de la Base y una de Flutter:

1. **la interfaz no lee el `message` de un fallo**, ni una constante de texto de la taxonomía;
2. **un fallo de `core/` no lleva texto escrito**: ni un literal, ni `toString()`, ni el `.message` de lo que se capturó; sus datos van en los campos de un tipo refinado;
3. **`core/` no tiene literales en el idioma de quien usa el sistema fuera de una lista declarada**, archivo por archivo y cada entrada con su porqué: el contenido del proyecto, con sus palabras exactas, y lo que son letras y no palabras, como las tablas que quitan las tildes para ordenar y para buscar. En un proyecto en español, por ejemplo, se reconocen por sus letras: tildes, eñe, «», ¿, ¡;
4. **cada `enum` de códigos de un dominio tiene su camino a la interfaz**: el ayudante de los fallos lo resuelve, y deja en la frase general lo que no conoce. Dentro de cada dominio, el `switch` lo comprueba Dart; lo que no puede comprobar es que el `enum` entero esté en el ayudante, porque los códigos se reconocen por la interfaz que implementan, no por un tipo sellado.

**Y la prueba se prueba**: su último caso le pasa a cada regla el código que la rompe —un `message` leído en la interfaz, una frase en un fallo, una frase devuelta por una policy, un código sin su camino— y tiene que verlo.

## La lógica de negocio en la interfaz

La Base dice que `interface/` **nunca contiene lógica de negocio** (§4.4), pero no dice cómo se ve: **cada implementación lo traduce, y cada proyecto escribe la forma que tiene en su dominio** (caso F13). En Flutter, la forma más común es esta:

> **Un archivo de la interfaz que construye un data rule del dominio, o lo transforma con cualquiera de sus métodos que devuelva otro —`copyWith`, `with…`—, está editando el dato**, y eso es del núcleo. **Leerlo, compararlo, medirlo o pintarlo, no**, salvo que la lectura elija por el producto: entonces es una regla, y va al núcleo aunque solo lea.

**Una falta que no cabe en el trabajo en curso se declara, no se esconde**: entra en la lista de excepciones de su prueba, archivo por archivo, **con el trabajo que la resolverá escrito al lado**, y la lista solo puede vaciarse.

## Las pruebas de arquitectura de la interfaz

**Las de arquitectura son de la Base** (§8.4), en `test/architecture/`, y cada regla **se traduce a lo que se ve en Flutter**. Las que esta implementación añade a las de cualquier proyecto Dart:

- **El dueño en el nombre**: el nombre de cada pieza pública de un layout o de una página lleva la cadena de su ruta hasta la sub-capa, y lo de `shared/`, `Shared`. Con la lista de lo que todavía no lo lleva, si el proyecto viene de antes.
- **Una pieza de una pantalla solo la usa su pantalla**: comparando el nombre del que se importa con la ruta del archivo que importa.
- **Todo método o función privada de una vista que devuelve un widget lleva el nombre de su nivel** (`SubView`, `PartView`): un `Widget`, también si puede ser nulo, una lista de ellos o un `PreferredSizeWidget`. Fuera de una vista, lo dice *Clase, método o función*, arriba.
- **Una vista solo tiene sub-vistas, y una sub-vista solo partes**, por el nombre de cada nivel. **Toda clase privada que sea un widget** cuenta, por su superclase y no por si su nombre dice «View».
- **Ninguna parte lee la lógica**: ninguna clase con `PartView` en su nombre es un `Consumer…`.
- **Un archivo de la interfaz que no sea una lógica lee como mucho un injection.**
- **Un componente es independiente**: en un `components/` no se importa el núcleo, una lógica, un injection, un ayudante, un diálogo, el barril entero de `shared/`, el paquete del estado ni uno que actúe fuera (navegar, abrir un enlace, elegir un archivo); no hay `ConsumerWidget` ni `ref`, y no se llama a un `of(context)` del proyecto.
- **Un ayudante no lee estado**: ni un `WidgetRef` ni un provider.
- **Una lógica no conoce las piezas**: no importa vistas, componentes ni diálogos.
- **Cada una dice el archivo y la línea**, y las tres últimas nacen sin lista.
- **Miden `lib/`, no `test/`**: lo que protegen es el código que se ejecuta. Una prueba monta una pieza sola —una sub-vista, una parte de un ámbito— y tiene que llegar a ella donde está, saltándose los barriles que la esconden del resto de la pantalla; exigirle la arquitectura sería obligarla a probar cada pieza a través de toda su vista, o abrir los ámbitos a toda la pantalla para que las pruebas los alcancen.
- **La interfaz no construye ni transforma los data rules** que el proyecto declare (la forma de su lógica de negocio).

## Casos abiertos

> **Lo que ni la Base ni este documento cubren**, encontrado al aplicarlos. Se le pregunta a quien mantiene la arquitectura antes de continuar, y aquí queda la pregunta, la respuesta y en qué se convierte.

*Ninguno por ahora.*

## Casos resueltos

Los casos que dieron forma a esta implementación: la pregunta, la respuesta y dónde quedó escrita.

| # | Caso | Pregunta | Respuesta | Qué quedó |
|---|---|---|---|---|
| **F1** | **Las piezas privadas fuera de una vista.** Los niveles —vista, sub-vista, parte— dicen qué es una pieza **dentro de una vista**. Pero también hay métodos y funciones que devuelven un `Widget` **en el archivo de una página, de un layout o de un componente**, y ningún nivel los nombra | En un componente, ¿lleva niveles propios? En una página o un layout, ¿es una vista sin sacar, la composición de su marco o una pieza pequeña? | **Un componente no tiene los niveles de una vista**: su archivo principal sigue la nomenclatura, se subdivide con los contenedores de siempre si crece mucho, y sus piezas de dentro se nombran por su papel. **En una página o un layout**, cada caso cae en algo que ya existe: el resto de un `build` se junta con él, una región con nombre es una vista o una sub-vista, un diálogo va a `dialogs/`, y una correspondencia pura, como el icono de cada clase de algo, es un **ayudante** | **Sin categoría nueva**: *Los componentes*, *Los diálogos*, *Lo que se separa del `build`* y *Fuera de una vista*, arriba |
| **F2** | **Lo que lee la lógica y comparten dos vistas, o dos páginas de un layout.** Con un componente independiente, una pieza que usan dos vistas y lee la lógica —una tarjeta con su menú de acciones— no puede ser un componente; y una vista era, hasta aquí, de un solo sitio | **A**: una vista de su pantalla, compartida, que lee y pinta el componente. **B**: cada vista lee por su cuenta y le pasa lo suyo, y las acciones se escriben una vez por vista. **C**: los componentes de una pantalla pueden leer su lógica | **A**: el nivel lo dice lo que hace la pieza, y el sitio, su alcance. **El límite, uno solo: una vista se usa solo dentro de su pantalla** | *Dos ejes* y *Quién lee la lógica*, arriba |
| **F3** | **El que vigila algo que cambia fuera**, como un archivo en disco, para repintar la imagen que lo enseña. Lo usaban componentes que pintan una imagen, y así leían lógicas sin decirlo | **A**: vigilar es de una lógica, que da por archivo su sello con un provider por ruta; la vista lo lee y le pasa al componente la ruta y su versión. **B**: una categoría nueva de «lectores» en `shared/`, que solo leen y dan el valor a un `builder` | **A**: la lógica y la vista ya cubren leer estado; un widget que lee es una vista, y no hace falta una categoría nueva | *Quién lee la lógica*, arriba |
| **F4** | **Lo que se da por contexto a lo que hay debajo** (`InheritedWidget`): un marco que da sus medidas a lo de dentro, un ámbito que el layout pone a sus páginas | **A**: un componente puede dar por contexto, nunca leer; lo que da lo leen las vistas y las páginas. **B**: nada por contexto, todo por parámetros hasta abajo | **A**: lo que hace dependiente a un componente es lo que lee sin pedirlo, no lo que da hacia abajo. Un ámbito que lleva tipos de una lógica no es un componente: es una vista o una pieza del layout | *Un componente es independiente* y *Quién lee la lógica*, arriba |
| **F5** | **Las clases que recibe un componente**: su tema, sus ajustes, sus animaciones. La Base dice que una clase que se usa fuera de su archivo ya no es auxiliar (§6.3), y pide una clase principal por archivo | ¿Cada una es otra clase principal, en su archivo, o es parte del componente? | **Son parte del componente**, aunque las construya quien lo usa: pueden ir en su archivo, y con `part` son de su misma biblioteca. **Solo va aparte lo que agrupa opciones**; los datos y las acciones son parámetros | *Cómo se organiza por dentro*, arriba |
| **F6** | **Un archivo con dos componentes dentro**, y ninguno con el nombre del archivo: una lista que se desplaza y lo que se enseña cuando no hay nada | ¿Se separan, o un archivo puede tener una familia de componentes? | **Un archivo, un componente**: no es como una página, que se reparte en niveles. Una familia de dos o tres va en un `container/` genérico de su carpeta; una que crezca, en una categoría con nombre y barril | *Un archivo, un componente*, en *Los componentes*, arriba |
| **F7** | **El `part` de una vista repartida por ámbitos**, que solo servía para que sus sub-vistas siguieran siendo privadas en Dart | ¿Se queda, o cada archivo del `container/` es su biblioteca? | **Cada archivo, su biblioteca**: `part` no hacía falta. Lo privado es un concepto, y lo protegen el nombre, el barril y las pruebas del acceso de R8 y de la pieza ajena | *El archivo de la vista es un barril compuesto, sin `part`*, arriba |
| **F8** | **Una vista que pone otras vistas.** Un lienzo pinta dentro de su hoja la imagen, la tabla y la forma, que solo usa él; un raíl pone el panel activo de varios; un marco pone el documento que toca. Una vista se compone de sub-vistas, y la única vista que comparten varias piezas es la de su pantalla (F2): las que usa una sola vista no caben en ninguna | **A**: lo que pinta una sola vista dentro de sí es un ámbito suyo; lo que es el destino de una navegación es una vista de la página, y la pone la página. **B**: una vista puede poner otra vista de su página. **C**: todo lo que pone otra vista es sub-vista suya | **A**: lo que solo aparece dentro de otra vista, con su dato y su selección, es un ámbito; un panel con ámbitos propios no puede ser sub-vista, porque una sub-vista solo tiene partes. Con la página poniendo los destinos, *la página conoce sus vistas* y vuelve a ser la única entrada | *Una vista que pone otra*, en *Los criterios*, arriba |
| **F9** | **El estado de una vista con varios ámbitos.** Al repartir una vista por ámbitos, sus sub-vistas y sus partes van al archivo de su ámbito, y un método que se muda pasa a función; pero no se decía qué pasa con **el estado de la vista** —su clase, con sus variables y sus métodos— cuando sus métodos sirven a varios ámbitos. En un editor de texto, el estado puede tener miles de líneas, con decenas de variables del widget o de un gesto y más de cien métodos que las usan | **A**: el estado se queda entero en su clase; se reparten sus piezas, no su comportamiento. **B**: partirlo, con un controlador o un `mixin` por ámbito | **A**: el estado de la aplicación ya tiene su sitio en las lógicas, y un widget es una clase con variables y métodos. Lo que cambia por razones distintas ya está fuera del estado —la lógica, las piezas puras, los ayudantes—, y lo que queda comparte las variables: se organiza, no se parte | *Lo que se reparte son las piezas, no el estado*, en *Cuándo se reparte el archivo de una vista*, arriba |
| **F10** | **Cuándo va un ámbito a su propio archivo.** Una regla anterior decía *«cada ámbito a su archivo»*, siempre, para que se aplicara sin preguntar | **A**: un juicio, con la pregunta de siempre: el ámbito se queda en el archivo de su vista mientras el archivo siga siendo simple y él no vaya a crecer, y sale al `container/` o a su sub-Dominio cuando una de las dos deja de ser verdad. **B**: siempre a su archivo en cuanto hay más de uno | **A**: depende de lo complejo que se haya vuelto el archivo; una página simple con tres ámbitos pequeños que no van a crecer no gana nada separándolos. Vale igual para las sub-vistas y las partes. Lo que ya se repartió se queda, porque se juzgó que crecía | *Cuándo se reparte el archivo de una vista: por ámbitos, cuando hace falta*, arriba |
| **F11** | **Quién lee un injection dentro de la interfaz.** La Base dice que la interfaz obtiene de `core/` todo lo que necesita *«a través de los consumers expuestos por los injections de shared/»*, y que `logic/` consume consumers a través de sus injections. **No dice si una vista o una página pueden leerlos también** | **A**: solo `logic/`, con una lógica hueca donde solo se pasa una respuesta. **B**: cualquier elemento, y con el tiempo una vista acaba coordinando. **C**: se va por la lógica, y leer directamente vale solo para lo simple | **C**: ir por la lógica evita que con el tiempo una vista acumule injections. Lo que no cambia: los injections son globales y son el único sitio que decide qué servicio se usa | **Nada en la Base**: el §4.4 ya deja fuera de lo universal la estructura de `interface/`. Es una regla de esta implementación: *`shared/` y los injections*, arriba, con su prueba |
| **F12** | **Qué puede ir en `interface/shared/`.** Se dio por hecho que solo admitía unas carpetas, porque así lo listaba una tabla de reparto, y se descartó un ayudante compartido | — | **No hay tal límite**: en `shared/` va todo lo que se comparte a nivel de interfaz, también un ayudante. La tabla dice lo que hay, no lo que se permite | **Nada en la Base**: ya lo decía. **La lección: una tabla de reparto es un inventario, no una regla**; antes de decir que algo *«no se permite»*, se cita la regla |
| **F13** | **Cómo se reconoce la lógica de negocio en la interfaz, y qué se hace con una falta que no cabe en el trabajo en curso.** La Base dice que `interface/` *«nunca contiene lógica de negocio»* pero no cómo se ve; una edición que construye el dato a mano no llama a ninguna regla, y ninguna prueba la veía | ¿Qué criterio la hace visible? ¿Y una falta grande se mete en el trabajo en curso, se deja para otro, o se declara desviación? | **Construir el dato es editarlo**: un archivo de la interfaz que crea o transforma un data rule tiene lógica de negocio; leerlo, medirlo o pintarlo, no. **Y la falta va a un trabajo propio, declarada por archivo en la lista de excepciones, con su trabajo escrito** | **La práctica, en el §8.4 de la Base**: cada regla se traduce a lo que la implementación puede ver, y una falta que no cabe se declara con el trabajo que la resolverá. **La forma, aquí**: *La lógica de negocio en la interfaz* |
