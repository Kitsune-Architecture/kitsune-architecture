---
title: "Kitsune para pantallas"
version: "1.0"
spec: "3.0"
---
# Kitsune para pantallas

**La forma recomendada de Kitsune para una interfaz con pantallas, versión 1.0**, escrita para la [Documentación Base 3.0](../../spec/index.md). La Base deja la forma de **interface/** al proyecto (R3); esta es una forma probada para el que tiene pantallas, en cualquier tecnología. **No es normativa**: un proyecto la sigue copiando su mapa, y entonces se comprueba contra ese mapa como contra cualquier otro (§4.4.2, §8.5).

## 1. Qué es este documento

La Base fija la forma de **core/** y de **configs/**, y de **interface/** solo su frontera con **core/** (§4.4.1) y su contenedor **injections/** (R1). **Lo demás lo decide el proyecto y lo escribe en su mapa** (§4.4.2, §8.5). Este documento es una forma de decidirlo para una interfaz con pantallas: lo que comparten todas, sea cual sea su framework y su lenguaje. Sale de la experiencia con proyectos de pantallas, y de los casos que la pusieron a prueba (*Casos resueltos*, abajo).

Hace dos cosas:

1. **Propone una forma para lo que la Base deja al proyecto**: los contenedores de **interface/**, las piezas de la pantalla y sus niveles, cómo navega cada una, dónde vive cada nivel y cómo se llama. **Su mapa la escribe** (*El mapa de pantallas*, abajo).
2. **Aplica las reglas de la Base a una pantalla**: define qué es una pieza, qué piezas leen la lógica de estado y qué pruebas comprueban que **interface/** no contiene lógica de negocio.

**Lógica de negocio y lógica de estado.** La lógica de negocio vive en **core/** (§4.4.1, R41). En una interfaz con pantallas, **interface/** solo tiene lógica de estado: qué se muestra, si está cargando, qué está seleccionado. Vive en `logic/` y accede a **core/** a través de un injection, que le da el consumer, la única puerta de **core/** (R13, §4.4.3). En este documento, «lógica», sin más, es la lógica de estado.

**Lo que no dice**, porque no es suyo:

- **Lo que impone un framework o un lenguaje**: cómo se escribe una pieza, cómo se da algo por contexto, qué nombres pone, con qué se separa el código en unidades y qué es privado.
- **Cómo se hace con un paquete**: cómo se declara una lógica con un gestor de estado, cómo se navega con un router. **Ninguna norma nombra un paquete de terceros** (§4.4.2 de la Base), y esta forma tampoco.

**Cómo se sigue.** Un proyecto copia el mapa de pantallas en su `kitsune.json`, añade lo suyo y lo dice en la nota de `interface`: *«based on the recommended form Kitsune for screens 1.0»*. Desde ahí, las pruebas lo comprueban contra su mapa, como a cualquier proyecto (§8.5). **Las pruebas de la Base no saben si un proyecto sigue esta forma**, ni lo necesitan. Lo que esta forma añade y el mapa no puede ver, lo recogen *Las pruebas que recomienda*, abajo, que el proyecto añade a las suyas (§8.4).

**Cómo se aplica en una tecnología lo enseñan su tutorial y su ejemplo**, que no son normativos: el de [Flutter](../../tutorials/flutter/kitsune-task-flow/index.md) y el de [Jaspr](../../tutorials/jaspr/kitsune-task-board/index.md), cada uno con un capítulo que reúne lo que ponen su framework, su lenguaje y sus paquetes. Lo que hacen ahí es una forma válida de seguirla, no la única.

**No depende del lenguaje.** Cada regla dice **qué se separa, qué se protege y quién ve qué**. **Con qué se hace** (las unidades de código, lo privado, cómo un archivo expone lo de otros, cómo se reparte una unidad en varios archivos) **lo pone el lenguaje, con los mecanismos que tenga**. Los ejemplos de nombres usan un formato concreto, como los de la Base: **el orden de los segmentos es de Kitsune, y el formato, del lenguaje** (§6 de la Base).

**Manda la Base.** Esta forma parte de la Base: **cita sus reglas por su número, nunca las repite con sus palabras, y no la cambia** (§1.4). Una regla de este documento que contradiga la Base está mal escrita, no es una excepción. Lo que ni la Base ni este documento cubren es un **caso abierto**: el proyecto lo resuelve sin contradecir ninguna regla, lo declara en su `kitsune.json` y puede enviarlo a Kitsune ([§1.4.1 de la Base](../../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)).

**Tiene su propia versión.** Cambia cuando cambia lo que propone para las pantallas, aunque la Base no cambie, y cada versión dice para qué versión de la Base está escrita: la 1.0, para la 3.0. La versión va en la nota de `interface` de quien la sigue.

Los ejemplos usan los nombres del proyecto de ejemplo de Kitsune: un layout `home` con las páginas `projects` y `about`, y una página independiente `project_detail`.

## 2. El mapa de pantallas

**Esta es la forma, escrita como la lee la herramienta**: la parte `interface` de `kitsune.json` (§8.5). Un proyecto que sigue pantallas la copia en el suyo. Las frases van en inglés, el idioma por defecto del mapa (`language`, §8.5).

```json
"interface": {
  "note": "Entry and exit: what talks to whoever uses the system, here through screens. The project decides its form (R3), based on the recommended form Kitsune for screens 1.0.",
  "global": "shared",
  "holds": ["app", "layouts", "pages", "shared"],
  "map": {
    "app": { "does": "Starts the application: its root, its router and, if the framework has one, its theme." },
    "layouts": {
      "element": "layout",
      "does": "A screen of several pages, each with its own route, that share a frame.",
      "holds": ["components", "dialogs", "helpers", "logic", "pages", "views"]
    },
    "pages": {
      "element": "page",
      "does": "A screen. Directly in interface/ it stands alone, with one route; inside a layout it is one of its routes.",
      "holds": ["components", "dialogs", "helpers", "logic", "views"]
    },
    "views": {
      "element": "view",
      "does": "A part of a page or of the frame of a layout. When one of its scopes grows, it goes to a folder of its own.",
      "ownFolders": true
    },
    "dialogs": {
      "element": "dialog",
      "does": "A view laid over the page, instead of taking a place in it.",
      "ownFolders": true
    },
    "logic": {
      "element": "logic",
      "does": "Coordinates the use cases of the screen that holds it, and keeps its state."
    },
    "components": {
      "element": "component",
      "does": "A piece of the interface that is reused, and receives everything it shows."
    },
    "helpers": {
      "element": "helper",
      "does": "A pure function the interface needs, such as the sentence for a failure."
    },
    "shared": {
      "does": "What the whole interface shares, across screens.",
      "holds": ["components", "dialogs", "helpers", "injections", "logic"]
    }
  }
}
```

**Lo que dice el mapa es lo que puede haber, no lo que tiene que haber** (§8.5): una pantalla sin diálogos no tiene `dialogs/`, y no falta nada. Y las carpetas no se crean vacías (*Los componentes*, abajo).

**Lo que un proyecto añade**, con su frase `does`, sin dejar de seguir la forma:

- **lo que comparte su interfaz y no está arriba**: `extensions`, `texts`, `outputs`… en el `holds` de `shared` (caso F12);
- **lo que pone dentro de `app`**: un `router`, unos `styles`, su tema;
- **un contenedor de una pantalla que no está arriba**, en el `holds` de `layouts` o de `pages`.

**Lo que no cambia**: los contenedores de arriba, sus tipos y quién contiene a quién. Si un proyecto llama `screens/` a las páginas o `state/` a las lógicas, su mapa lo dice y la herramienta lo comprueba igual, pero ya no sigue esta forma, sino una suya (R3).

## 3. Los contenedores del primer nivel

**La Base fija dos cosas de interface/** (§4.4.1): **nunca tiene lógica de negocio**, y todo lo que necesita de `core/` lo obtiene **por los consumers** (R13), que crean los injections del único contenedor **injections/** (R1, §4.4.3). En una interfaz con pantallas, el primer nivel son cuatro contenedores:

| Contenedor | Qué contiene |
|---|---|
| `app/` | La raíz de la aplicación, el router y, si el framework lo tiene, el tema. Su archivo es un barril compuesto (R10; *Los barriles, en todos los niveles*, abajo) |
| `layouts/` | **Pantallas de varias páginas, cada una con su propia ruta**, que comparten un marco; con sus páginas dentro |
| `pages/` | **Páginas independientes**: cada una es una pantalla sola, con una sola ruta y sin layout |
| `shared/` | **Lo global de toda la interfaz** (§4.4.4): los injections, en `shared/injections/` (§4.4.3), y todo lo que se comparte entre pantallas (componentes, diálogos, lógicas, ayudantes) |

**`shared/` es el contenedor de lo global del mapa** (`global`). La Base deja que **injections/** viva directamente en **interface/** o directamente en el contenedor de lo global (§4.4.3); esta forma lo pone en `shared/`, porque los injections son lo más global que tiene la interfaz.

**Dos archivos de interface/ no se llaman igual** (R53): una página independiente puede llamarse como un layout, pero entonces sus vistas no pueden repetir los nombres de las del layout, porque darían los mismos archivos.

**Qué piezas tienen lógica propia**: **el layout y la página**, cada uno en su `logic/`. Las lógicas tienen tres alcances, y cada pieza usa las de su alcance y las de fuera:

| Lógica | Dónde vive | Quién la usa |
|---|---|---|
| **Global** | `shared/logic/` | Cualquier pieza de la interfaz |
| **De un layout** | `layouts/<layout>/logic/` | El layout y **todo lo que tiene dentro**: sus vistas, sus páginas y las piezas de ellas |
| **De una página** | `<página>/logic/` | La página y las piezas de dentro |

- **Una página de un layout** usa sus propias lógicas, las de su layout y las globales.
- **Una página independiente** usa sus propias lógicas y las globales: no tiene layout.
- **Una vista, una sub-vista o un diálogo** no tienen `logic/` propio: usan las de su pantalla, las del layout que la contiene, si lo hay, y las globales. Un componente no usa ninguna.

**`shared/` no tiene una lista cerrada.** En `shared/` va **todo lo que se comparte a nivel de interfaz**, también un ayudante o una extensión: un contenedor nuevo nace cuando algo se comparte, y entra en el mapa con su frase (caso F12).

## 4. Las piezas y sus niveles

| Pieza | Qué es | Navega |
|---|---|---|
| **Layout** | Una pantalla de **varias páginas, y cada página es una ruta propia** del router. **Es un layout porque sus páginas comparten algo** (la navegación, un título, un botón), y eso va **una vez, en el marco**. La página que se ve la dice la ruta | **Por rutas**: cambiar de página es cambiar de ruta |
| **Página de un layout** | **Una de las rutas de su layout**, que se ve dentro de su marco. Se compone de **vistas** | Por dentro, sin rutas, si lo necesita |
| **Página independiente** | **Una pantalla sola, con una sola ruta y sin layout.** Se compone de **vistas**. **Puede navegar por dentro igual que un layout** (algo compartido, pintado una vez, y una vista por cada destino), **pero sus destinos no son rutas**: cambiar de destino no cambia la ruta | Por dentro, sin rutas, si lo necesita |
| **Vista** | Una parte de la página, compuesta de **sub-vistas**. Puede poner, además, la vista compartida de su pantalla (caso F2) | Por dentro, entre sus sub-vistas |
| **Sub-vista** | La subdivisión de una vista, compuesta de **partes de vista** | Por dentro, entre sus partes |
| **Parte de vista** | **El último nivel** | No |
| **Diálogo** | **Una vista superpuesta**: se abre sobre la página, encima de sus vistas, en vez de ocupar un sitio. Vive en `dialogs/` | Como una vista |
| **Componente** | Interfaz que **se reutiliza** | No |

**Layout y página independiente se pueden parecer**: los dos pintan una vez lo compartido y cambian lo de debajo. **Lo que los separa es la ruta.** En un layout, cada destino es una página con su propia ruta: se abre por ella, y la ruta dice cuál se ve. En una página independiente, la ruta es una sola: se abre la página, y cuál de sus destinos se ve lo guarda su lógica (*La página, la vista y la sub-vista, por dentro*). **Una página de un layout también puede navegar por dentro**, de la misma forma, y sigue siendo una sola ruta.

**Una página que no navega por dentro** enseña todas sus vistas a la vez, cada una en su sitio.

**Los niveles, en una línea: página → vista → sub-vista → parte de vista**, en una página independiente y en una de layout por igual. **Cada nivel menos el último puede navegar entre los suyos, por dentro; solo el layout navega por rutas.**

**Los niveles son hasta dónde se puede llegar, no una obligación.** Una pantalla que llega solo a vistas está bien, y una que llega a partes también: cada nivel nace cuando lo pide su criterio (abajo), y no antes.

**La página es la única entrada.** Desde fuera de una página no se llega jamás a una vista, menos a una sub-vista, y menos todavía a una parte. **Son divisiones del código de la página**, para repartir responsabilidades: son de ella, y nadie más las usa (cómo se asegura, en *Dónde vive cada nivel*). **La única vista que comparten varias piezas es la de su pantalla** (la de un layout, que usan sus páginas, o la que usan dos vistas de una página), y **tampoco sale de ella** (*Quién lee la lógica*).

### 4.1 Los criterios que las reparten, sin juicio

> **Layout o página independiente: ¿cada destino es una ruta?** Si cada destino tiene su propia ruta, es un layout, y cada destino, una de sus páginas. Si la ruta es una sola y lo que cambia es lo que se ve dentro, es una página independiente, aunque navegue por dentro igual que un layout.

> **Un layout siempre tiene páginas.** Si no hay rutas que navegar, no es un layout: es una página, por grande que sea. El tamaño no es una responsabilidad.

> **Dos ejes, y no se mezclan.** Vista, sub-vista y parte se definen por **dónde están**: es la composición de una página. **Lo que se usa en más de un sitio se define por reutilizarse**, y es un componente desde el principio, **si no lee nada** (*Un componente es independiente*). **Si lee la lógica, es una vista de su pantalla, compartida**: el nivel lo dice lo que hace la pieza, y el sitio, su alcance (caso F2). Lo que no existe es una vista que se reutilice fuera de su pantalla.

> **Reutilizar no es replicar.** Una vista que se pinta varias veces en su sitio (una por panel de una pantalla dividida) sigue siendo vista: aparece en un solo sitio, y es ese sitio el que se divide.

> **Una vista que pone otra: ámbito o destino** (caso F8). **Lo que pinta una sola vista dentro de sí es un ámbito suyo**, en su carpeta: una figura que solo aparece dentro de un lienzo es del lienzo. **Lo que es el destino de una navegación es una vista de la página, y la pone la página**: el panel activo de un raíl, el documento que enseña un marco. La vista que lo enseña pinta lo compartido (la tira, el marco) y recibe lo de dentro por una función que lo construye, **sin importar la vista que enseña**; la lista de los destinos, si la hay, es composición y vive en la página. **Así que una vista a la que solo construye otra vista es una de las dos**, nunca una vista de la pantalla: la de la pantalla (caso F2) la ponen dos o más, contando su página y su layout.

> **Los diálogos son su propia categoría: `dialogs/`**, al mismo nivel que `views/` y `components/`. **Un diálogo es una vista superpuesta**: se abre **sobre la página**, encima de las vistas que tiene debajo, y **sigue siendo una vista** (una parte de la pantalla, que se divide en sub-vistas y partes como cualquier otra). **Si es una vista, ¿por qué no está en `views/`?** Porque `views/` guarda las que ocupan un sitio de la página, y un diálogo no ocupa ninguno: aparece encima de todas y se va. Separarlas dice, con solo mirar la carpeta, cuáles componen la página y cuáles se le superponen. El tipo es `Dialog`, con el dueño al final (`NameDialogProjectsHome`). **Su alcance es el de siempre**: el de una pantalla, en `<pantalla>/dialogs/`; el que abren varias pantallas, en `shared/dialogs/` (`ConfirmDialogShared`).

**Una sub-vista** es **un destino de la navegación interna de su vista**, **o una región de la vista que se nombra por lo que el usuario ve**: un panel, una barra, una lista, una sección.

**Una parte** es una pieza de una sub-vista que **es un destino de la navegación interna de su sub-vista**, **o se repite dentro de ella** (la fila de una lista), **o tiene su propio estado** (un controlador, una animación, un desplazamiento), **o se nombra como pieza de la sub-vista** (su cabecera, su pie).

**Lo que no cumple ninguno no es una pieza**: es cómo quien lo contiene coloca sus piezas (la columna que las apila, el relleno entre ellas, el separador). Se queda en lo que pinta quien la contiene y no lleva nombre de nivel. **Una pieza, en cambio, nunca se escribe dentro de lo que pinta** quien la contiene: es una clase, un método o una función (abajo).

### 4.2 Los componentes

**Dos alcances, y el alcance decide dónde vive el archivo**, no si algo es componente:

| Alcance | Dónde | Cuándo |
|---|---|---|
| **Global** | `shared/components/` | Lo usa más de una pantalla |
| **De su pantalla** | `<pantalla>/components/` | Lo usan dos sub-vistas, dos vistas o la pantalla y una de sus vistas. **Es lo global de esa pantalla** |

**Una vista no tiene componentes.** Lo que comparten dos sub-vistas o dos partes **no se deja en una de ellas**: es un componente de su pantalla. Así cada cosa tiene un solo sitio y se encuentra sin pensar: una parte está en su sub-vista; si la usa más de una, es un componente. Un tercer alcance, el de la vista, costaría sin aportar nada: el día que una segunda vista necesitara lo mismo, habría que mover el archivo y reescribir sus importaciones.

**Las carpetas de una pantalla no se crean vacías.** `components/`, `dialogs/` o `views/` aparecen cuando hay algo que meter dentro: el mapa dice lo que puede haber, no lo que tiene que haber (§8.5). Solo la forma fija existe desde el primer commit, porque la Base la fija (§3.4).

**Un componente no tiene los niveles de una vista.** Son casos distintos: una vista es una división de su página, y un componente, una pieza que se reutiliza. **Su archivo principal sí sigue la nomenclatura**, con su dueño al final: `ButtonComponentShared`, `ButtonComponentProjectDetail`. **Y también se subdivide si crece mucho** (*Cómo se organiza por dentro*, abajo), pero **sus piezas de dentro no son sub-vistas ni partes**: se nombran por su papel, como una clase auxiliar (§6.3.2 de la Base), sin nombre de nivel.

**Un archivo, un componente**: dos componentes no comparten archivo, y uno que se usa fuera de su archivo va en el suyo (caso F6).

#### 4.2.1 Un componente es independiente

**Un componente recibe todo por parámetros**, y se puede llevar a otro proyecto con su carpeta sin tocarlo por dentro. Lo que enseña y lo que hace le llega de quien lo usa: los datos, y lo que pasa al pulsar, como funciones.

- **No lee nada.** Ni una lógica, ni un injection, ni lo que el proyecto da por contexto: cómo se ve leer por contexto depende del framework. **Tampoco por otro**: ni a una extensión, **sea del contexto o de cualquier otro tipo**, que lea algo de eso o que use el núcleo, un ayudante o un paquete que actúe fuera, como una extensión que navega a los ajustes o una que abre un enlace; ni crea, hereda o mezcla algo de otra pieza que lo lea por él; **y da igual cuántos pasos haya en medio**. Usar otro componente que lee lo suyo sí puede. Lo que da por contexto su propio componente sí es suyo: sus piezas de dentro lo pueden leer. **La lógica la lee quien lo usa** (la página, el layout, la vista o la sub-vista) y se lo pasa (*Quién lee la lógica*).
- **No importa el núcleo.** **Se construye a la medida de lo que enseña**: si muestra un título, pide un texto, y le da igual de dónde venga. Si un data rule tiene cinco datos que se ven, el componente pide esos cinco, cada uno con su tipo, sin conocer el data rule. Un valor del núcleo que solo elige (una enumeración) se cambia por uno del componente o por lo que enseña. **Lo que decide una regla del producto lo llama quien lo usa**, y le pasa el resultado.
- **No importa ayudantes.** Lo que un ayudante escribe (una frase con los números del núcleo, un color elegido) le llega hecho. Una función pura que **solo usa él** se muda dentro, como pieza suya.
- **No importa los textos del proyecto**: las frases que enseña le llegan por parámetros. Con los textos dentro, no se podría llevar a otro proyecto.
- **No actúa fuera: avisa.** Navegar, abrir un enlace o elegir un archivo son decisiones de la pantalla (adónde se va, qué carpeta, qué se hace si falla), y el mismo botón en otra pantalla haría otra cosa: el componente recibe `onOpen`, `onPick` u `onGo`, y quien lo pone decide.

**Lo que sí usa:**

- **El tema y los valores del diseño** (*Los valores del diseño*, abajo): son cómo se ve toda la aplicación, no un dato del componente. Al llevarlo a otro proyecto se sustituyen en un solo sitio.
- **Otros componentes**, de `shared/` o de su misma pantalla: son independientes como él, así que llevarse uno es llevarse también los que usa, y nada más. Prohibirlo obligaría a copiar los controles dentro de cada componente.
- **Los paquetes que pintan** (un reproductor, un visor, una animación), con su dependencia: lo que pinta es lo que el componente es.
- **Y puede dar por contexto, nunca leer**: dar algo a lo que tiene debajo es su salida, como hace el tema, y lo que recibe le sigue llegando por parámetro. **Lo que da lo leen las vistas y las páginas**, no otros componentes (caso F4).

**Por qué.** Lo que hace dependiente a un componente es **lo que lee sin pedirlo**. Uno que recibe un tipo del núcleo hay que reescribirlo en otro proyecto; uno que pide un texto, no: solo cambia quien lo usa. Lo que da hacia abajo no lo ata a nada.

#### 4.2.2 Cómo se organiza por dentro

**El componente es la cabeza, de donde parte todo**, y **todo lo suyo está en su carpeta**. Sus datos y sus acciones son parámetros normales; **solo va aparte una clase que agrupa opciones** (su tema, sus ajustes, sus animaciones), para que quien lo usa le pase solo las que decide usar en vez de una lista interminable de parámetros. Las animaciones las puede recibir como clases, o tenerlas dentro y elegir una con una enumeración.

**Cuál de las tres maneras se usa lo decide quien lo escribe, según lo complejo que sea el componente.** Las tres cumplen la Base, y sus pruebas las comprueban igual (§8.4): los contenedores, los barriles, los nombres y una clase principal por archivo.

1. **En un solo archivo**, si no es complejo: el componente y sus clases, juntos.
2. **Una sola unidad de código en varios archivos, si tiene cierta complejidad**: la cabeza es **la única unidad**, y todo lo demás va en **su `container/`**, como parte de la cabeza, **un archivo por concepto** (el tema, los ajustes, la animación) **con sus variantes dentro de su archivo**. Sin contenedores con nombre: tendrían su barril, serían otra unidad, y el componente quedaría hecho de dos. **Solo existe si el lenguaje deja repartir una unidad en varios archivos**; si no, de la manera 1 se pasa a la 3.
3. **Cada archivo, su propia unidad, si tiene mucha**: necesita contenedores con nombre (§3.2.1). Cada uno tiene su barril, y **cada barril expone solo lo que se usa fuera**: la cabeza expone la clase base de la animación, que es el tipo de un parámetro suyo, y no sus variantes, que quien lo usa alcanza con sus constructores y nunca nombra.

```text
shared/components/button/                ← la manera 2
├── button_component_shared              ← la cabeza y la única unidad: el componente, y lo demás como parte suya
└── container/                           ← sin barril (R9)
    ├── theme_button_shared              ← ThemeButtonShared
    ├── settings_button_shared           ← SettingsButtonShared
    └── animation_button_shared          ← AnimationButtonShared, cerrada, y sus variantes, privadas
```

**Sus piezas no llevan `component` en el nombre**: el tema de un botón no es un componente (§6.2.4 de la Base). Este mismo botón, con su código y sus animaciones, está construido en los dos tutoriales: [en Flutter](../../tutorials/flutter/kitsune-task-flow/07-the-layout.md#64-un-componente-repartido-en-varios-archivos) y [en Jaspr](../../tutorials/jaspr/kitsune-task-board/04-what-responds.md#35-un-componente-repartido-en-varios-archivos).

|  | 2 · Una unidad en varios archivos | 3 · Cada archivo, su unidad |
|---|---|---|
| Lo privado | El componente ve lo privado de sus clases, y nadie más | Lo que usa el componente tiene que ser público |
| Las variantes de un concepto | Privadas: fuera no existen | Públicas, pero su barril no las expone |
| Una clase base con variantes | Puede ser cerrada, si el lenguaje pide sus variantes en la misma unidad | Abierta, si el lenguaje lo pide así |
| Las importaciones | Todas en la cabeza | Cada archivo, las suyas |

**En las tres, quien lo usa importa solo la cabeza**, que es su barril compuesto (R10; *Los barriles, en todos los niveles*, abajo): el elemento central que reúne lo demás, como parte suya o importando y exponiendo. **Con qué mecanismos del lenguaje se hace cada manera** depende del lenguaje. **Las clases que recibe un componente son parte de él**, no otra clase principal, aunque las construya quien lo usa (caso F5).

### 4.3 Lo que dos piezas necesitan la una de la otra

**La cadena no se rompe**: una parte es de su sub-vista, una sub-vista es de su vista, y una vista es de su página. Las vistas son la página repartida en archivos; las sub-vistas y las partes, la organización de una sola vista. **Así que nada va de lado** (caso F14): cuando dos piezas necesitan algo la una de la otra, lo que comparten sale a su sitio, y ninguna conoce a la otra.

- **El estado y los datos, en la lógica.** Una pieza los cambia y la otra los lee. **Lo que vive y muere con la pieza** (un controlador, un foco, un gesto a medio hacer) **se queda en ella**; el dato que tiene que sobrevivirle, como la posición a la que se vuelve al regresar a la pantalla, va a la lógica.
- **Lo que se pinta en varios sitios, en un componente**, que recibe por parámetros lo que enseña y, como funciones, lo que pasa al pulsar. Quien lo pone lee la lógica y se lo pasa. **Si la pieza que se comparte lee la lógica, se parte**: lo que pinta va al componente, y lo que lee se queda en quien lo pone.
- **Un nombre, una lista, una constante o un cálculo, en un ayudante** (caso F1), nunca en un miembro estático de una pieza (caso F15) **ni suelto en el archivo de una vista** (caso F17). **Una pieza no tiene estáticos públicos, salvo su entrada**: lo que la construye, como el `open` de un diálogo. **Y lo que una vista declara suelto, fuera de una clase, si es público es una pieza o una entrada**: una función que devuelve una pieza, o un grupo de valores con piezas dentro, o la que abre su diálogo. Lo que solo usa ella es privado, aunque lo lea una prueba.
- **El tipo con que una vista pasa datos a sus sub-vistas, en su propio archivo**, en el `container/` de la vista o en una carpeta suya: una sub-vista no importa el archivo de la vista que la contiene (§3.3.3 de la Base).
- **Solo compone el dueño**: la vista pone sus sub-vistas, la sub-vista sus partes, y la página, sus vistas; la vista compartida de una pantalla la ponen quienes la comparten (caso F2); el destino de una navegación lo pone la página (caso F8). **Una sub-vista no pone otra, ni siquiera su principal**, tampoco desde el archivo de la vista, donde viven las dos: ahí compone la vista. **Y la vista pone sub-vistas, no partes**: una parte es de su sub-vista. **Tampoco se compone por otro camino**: una función de un ámbito que mete sus piezas en la lista de otro también las pone ahí (caso F17), y eso lo hace quien compone.
- **Nada se mezcla** (caso F16): lo que repiten los estados de dos vistas no va a un comportamiento que las dos hereden o mezclen, porque así se conocen sin nombrarse, y lo que pinta y lee no tiene nivel ni dueño. **Se reparte como lo demás**: las acciones y lo que sigue a un gesto, a la lógica, también lo que tiene que sobrevivir a la fila donde empezó; lo que se pinta en las dos, a un componente; y lo que vive con cada pieza (su foco, lo que enseña), en cada una. **Tampoco es un ayudante**: un ayudante no lee estado.

**Una pieza es pública solo si la usa otro archivo** (caso F15): la de un ámbito con su archivo lo es, porque la usa su vista. **Que la nombre una prueba no la hace pública**: si una prueba necesita ver una pieza sola, esa pieza es un ámbito, y le toca su archivo.

## 5. La dirección de las dependencias

**El de fuera conoce al de dentro, y el de dentro no sabe quién lo usa**: la regla de dependencias de la arquitectura limpia, que la Base ya sigue entre capas, llevada dentro de `interface/`.

- **`interface/` conoce a `core/`, y `core/` no conoce a `interface/`** (R12).
- **En una pantalla**, la página conoce sus vistas, la vista sus sub-vistas, la sub-vista sus partes, y todas usan componentes. **El componente es lo más de dentro: no conoce a nadie** (*Un componente es independiente*).
- **Todas las piezas apuntan a la lógica, y la lógica no conoce a ninguna**: no importa una vista, un componente ni un diálogo.
- **Un ayudante es puro: conoce tipos, no lee estado.** Puede usar los tipos de una lógica o de un componente (están más dentro), pero no lee una lógica, **ni recibe un consumer ni un injection**. Si algo de un ayudante necesita leerla, **lo lee quien lo llama** y se lo pasa; y si además abre un diálogo, es un diálogo. **Si necesita una decisión del núcleo a mitad de su trabajo, recibe una función que la da**, de datos a datos; la construye quien lo llama con el consumer que lee su lógica (casos F11 y F19).
- **Lo de una pantalla puede usar `shared/`, y `shared/` nada de una pantalla.**

**Y otra regla, distinta, por dónde se entra**: desde fuera no se alcanza lo de dentro de algo cerrado sino por su puerta. Nada de fuera de una pantalla usa sus piezas, y lo de un `container/`, que no tiene barril, solo se alcanza por el barril del contenedor que lo tiene (R8, R9, §3.3).

## 6. Cómo navega cada una

### 6.1 Entre pantallas: una pantalla no conoce el router

**Toda la navegación entre pantallas pasa por el router**, que vive en `app/`. **Una pantalla no lo importa**: le pide ir a otra sin conocer cómo están declaradas sus rutas, y eso invierte la dependencia si se rompe, porque `app/` compone la interfaz, no al revés. Cómo se nombra un destino sin importar el router depende del router.

**Cerrar el diálogo que uno abrió no es navegar**: vuelve a lo de debajo con su resultado. Cómo se cierra lo dice el framework.

### 6.2 El layout y su marco

- **El marco de un layout se declara una vez** y envuelve a sus páginas, que son sus rutas hijas. **La página activa se deriva de la ruta**: no hay estado manual.
- **Cómo se entra en un layout es otra cosa, y la decide la navegación**:
  - **como destino**: lo de antes se destruye;
  - **encima**: lo de antes sigue vivo debajo, y volver lo encuentra tal como estaba. **Dentro, se cambia de página sustituyendo la de arriba**, sin tocar lo de debajo; volver no se guarda a mano, porque la pila de la navegación ya es el registro de dónde se estaba. Abrirlo estando ya dentro va a su página, no apila otro.
- **Un layout que se abre encima de otra pantalla no la destruye** al cambiar de página. Cómo se consigue depende del router.

### 6.3 La página, la vista y la sub-vista, por dentro

**Por estado, en una lógica.** La pieza que navega (la página, la vista o la sub-vista) guarda **cuál de los suyos se ve** en la lógica de su pantalla, o en una lógica local a la pieza si solo le importa a ella (*`shared/` y los injections*). **Lo compartido (la navegación, el título) lo pinta el dueño una vez**, y debajo, lo que toca. Es lo mismo que hace un layout, sin el router.

- **Si lo que se ve tiene que durar más que la pantalla** (volver y encontrar la misma sección), la lógica lo guarda donde el proyecto ya guarda su sesión. **Nunca en la ruta**: sería una segunda fuente de verdad para lo mismo.
- **Sin un router anidado.** Daría la pila y la animación, pero es otra vez un router, con su estado aparte, para algo que no son destinos.

## 7. Dónde vive cada nivel y cómo se llama

### 7.1 Los barriles, en todos los niveles

**Cada contenedor con nombre tiene su barril, y se entra por él** (R8, §3.3): es **su única puerta hacia fuera**. **Un barril normal** solo expone lo que deja salir su contenedor; **uno compuesto** contiene además su elemento principal, y decide qué sale y qué se queda dentro (R10, §3.3.2). Los dos aparecen en cualquier nivel. **Lo que decide cuál es lo que hay dentro, no el nivel**: una carpeta que solo agrupa lleva uno normal; la carpeta de un elemento, uno compuesto. Un generado no cuenta (§3.2.2): una lógica con su generado sigue siendo de archivo único.

**En una pantalla, cada pieza expone esto:**

| Archivo | Barril | Qué expone |
|---|---|---|
| `app` | Compuesto | La aplicación |
| El layout, `<layout>_layout` | Compuesto, con contenedor | **Sus páginas**, porque el router vive fuera y tiene que poder nombrarlas |
| La página, `<página>_page` | Compuesto, con contenedor | **Nada**: nadie por encima necesita sus partes |
| `views_<página>`, con su layout detrás si lo tiene; `components_<pantalla>`, `pages_<layout>`, `layouts_interface`… | Normal | Lo que se usa fuera de su carpeta |
| Una vista en un solo archivo | Compuesto, de archivo único | La vista |
| Una vista repartida por ámbitos | Compuesto, con contenedor | **Solo la vista**: sus ámbitos no salen de ella |
| Un ámbito en su propio contenedor, mientras está solo | Compuesto, de archivo único | Lo que usa su vista |
| La cabeza de un componente | Compuesto, de archivo único o con contenedor | El componente, y los tipos de sus parámetros |
| Una lógica, con su generado o sin él | Compuesto, de archivo único | La lógica |

**Una vista no es un caso aparte**: es un elemento más.

### 7.2 Cada vista, su unidad de código

```text
pages/<página>/
├── <página>_page                         ← la página (barril compuesto)
├── components/                           ← lo global de la página
├── dialogs/                              ← sus diálogos
├── logic/
└── views/
    ├── views_<página>                    ← barril de las vistas
    ├── <vista>/
    │   └── <vista>_view_<página>         ← la vista, con sus sub-vistas y sus partes
    └── <otra>/                           ← cuando alguno de sus ámbitos va a su archivo
        ├── <otra>_view_<página>          ← la vista: importa sus ámbitos y no los expone
        ├── <crece>/                      ← un ámbito que crecerá: su propio contenedor
        │   └── <crece>_<otra>_<página>   ← su propio barril mientras está solo
        └── container/                    ← los que no crecerán, si son dos o más; sin barril
            ├── <ámbito>_<otra>_view_<página> ← su unidad: un ámbito, sus sub-vistas y sus partes
            └── <ámbito>_<otra>_view_<página>
```

- **Cada vista es su propia unidad de código**, en su archivo, **pública y con su dueño en el nombre**: `TaskListViewProjectDetail`. La página y el barril de `views/` la importan.
- **Una vista no comparte `container/` con sus ámbitos**: su carpeta es la de un elemento, y su barril es el archivo de la vista (*Los barriles, en todos los niveles*, arriba). **Un `container/` detrás de un barril normal agrupa varias vistas**, y cada una lo es.
- **Sus sub-vistas, privadas, en el mismo archivo de la vista**: `ListSubViewTaskList`. Si un ámbito de la vista va a su archivo, sus sub-vistas van con él (*Cuándo se reparte…* y *La vista repartida…*, abajo).
- **Las partes de una sub-vista, siempre en el archivo de su sub-vista**, sin más niveles: `HeaderPartViewList`. **Si una sub-vista tiene tantas partes que pide otro archivo, lo que hay que partir es la sub-vista**: son dos sub-vistas, no un nivel más.
- **Las carpetas de los ámbitos son carpetas propias de la vista** (`ownFolders` en el mapa, §8.5): el mapa no las nombra, y la Base las comprueba como cualquier contenedor.

**Por qué la vista y no la página.** Con la página entera como una sola unidad, todas sus vistas compartirían **un solo espacio de nombres privados** (dos vistas no podrían tener cada una su `EmptyView` privada) y una sola lista de importaciones para todas. Cada vista con su unidad es pequeña, se prueba sola, y deja intactos los barriles de Kitsune.

### 7.3 Cuándo se reparte el archivo de una vista: por ámbitos, cuando hace falta

**Un ámbito se queda en el archivo de su vista**, ordenado y con sus piezas nombradas por su nivel, **mientras el archivo siga siendo simple y el ámbito no vaya a crecer**. **Va a su archivo cuando una de las dos deja de ser verdad**, y sale entero, con sus sub-vistas y sus partes: el reparto es **por separación de responsabilidades**. **No por un número de líneas**, que no es un criterio: lo que se mira es **lo complejo que se ha vuelto el archivo** y **si el ámbito crecerá**. Es un juicio, y lo hace quien trabaja sobre la vista, con la misma pregunta de siempre, y lo deja escrito en el plan de ese trabajo (caso F10).

**Por qué no siempre.** Repartir tiene un coste: cada ámbito en otro archivo, con su nombre público y su cadena de dueños, y la vista importándolos. **Se paga cuando separar lo que cambia por razones distintas ayuda a trabajar en ello.** En una vista simple con ámbitos pequeños que no van a crecer, se encuentran mejor juntos, y separarlos no protege nada.

**Adónde va el que sale lo dice la Base**, no este documento, y lo elige quien lo saca según si ese ámbito va a crecer. **`container/` es el último nivel** (§3.2.2): para lo que son pocos elementos simples que no crecerán, y solo existe cuando hay más de un archivo real (R4, R7). **Un ámbito que va a crecer va a su propio contenedor**, con su carpeta: empieza con un archivo, que es su propio barril, y se subdivide cuando lo pide (R5). **Así que las salidas son tres, con una sola pregunta**: se queda, va al `container/` de la vista o va a su propio contenedor. **No hay criterio escrito de cuándo crece**, porque no puede haberlo: es un juicio sobre cada concepto, que se hace preguntándose *¿por qué crecería?*, y desde el inicio, no *«ya se cambiará»*. Si un ámbito resulta crecer, la Base deja cambiar su contenedor sin romper nada.

**Qué es un ámbito**: una parte de la vista que **se ocupa de una cosa distinta** (su propio dato, su propia selección, su propia sección) y que **cambia por sus propios motivos**. Puede tener varias sub-vistas.

- **Un ejemplo de varios que se reparten**: un panel de formato con una sección por cada cosa que se puede seleccionar (imagen, tabla, gráfico). Cada una cambia cuando cambia lo suyo, y cada una crecerá con lo que se pueda hacer con ella: **se reparte, una por archivo**.
- **Un ejemplo de varios que se quedan**: una página sencilla con tres secciones pequeñas, cada una de su cosa, que no van a crecer nunca. Son ámbitos distintos, **y se quedan en el archivo de su vista**, cada uno con su sub-vista nombrada.
- **Un ejemplo de uno**: un explorador con su árbol, su barra de crear y sus estados vacío y fallido. Todo es el árbol: **se queda en un archivo**, mida lo que mida.

**La prueba del ámbito: qué petición lo haría cambiar.** Es la responsabilidad única en las palabras de quien la formuló: *reúne lo que cambia por las mismas razones; separa lo que cambia por razones distintas*, y las razones son las personas que piden los cambios. **Si el proyecto tiene sus peticiones escritas** (un documento por funcionalidad), **dos trozos que gobiernan documentos distintos son ámbitos distintos**. Es la prueba y no la definición: un mismo documento puede cubrir dos ámbitos, y ahí manda la definición.

**Cuándo se aplica**: siempre que se trabaja sobre una vista. Si al tocarla tiene varios ámbitos juntos, en ese mismo trabajo se juzga si alguno tiene que salir, y el juicio, ámbito por ámbito, queda escrito en su plan.

**Lo que se reparte son las piezas, no el estado** (caso F9). Cuando una vista tiene estado (una clase con sus variables y sus métodos) y sus ámbitos salen a sus archivos, **el estado se queda entero en su clase**, en el archivo de la vista: sus variables son las de la pieza (el foco, los desplazamientos, lo que dura un gesto) y sus métodos son los que las usan, sirvan al ámbito que sirvan. **Lo que sale de cada ámbito es lo que pinta**: sus sub-vistas y sus partes, y los métodos que pintan, que pasan a funciones. **Un método que usa las variables de su clase es un método** (*Clase, método o función*, abajo): sacarlo solo lo convierte en una función que recibe esas mismas variables. Lo que cambia por razones distintas ya tiene su sitio fuera del estado (lo que es del producto, en la lógica; la aritmética, en piezas puras; los textos y las cuentas de un concepto, en sus ayudantes), y lo que queda es el pegamento entre el gesto, la pantalla y la lógica, que comparte las variables. **Un estado grande se organiza, no se parte**: sus miembros, en bloques por lo que sirven, cada uno con un comentario que lo nombra.

### 7.4 La vista repartida: su archivo reúne sus ámbitos

Al repartir, **cada ámbito es su propia unidad de código**, con sus importaciones, y **la vista los importa sin exponerlos**: el archivo de la vista pasa de ser un barril compuesto de archivo único a uno **con contenedor** (*Los barriles, en todos los niveles*, arriba), que reúne sus ámbitos y solo expone la vista. Uno que va en su propio contenedor se importa **por su barril**, como cualquier contenedor con nombre, **y solo desde dentro de su vista**: el archivo de la vista es la puerta de sus ámbitos, como un layout lo es de sus páginas, y desde fuera no se llega a uno ni por su barril. Nivel a nivel: a un contenedor anidado, solo desde dentro del que lo contiene (caso F7).

**Lo privado es un concepto, no un mecanismo del lenguaje.** Una sub-vista es privada porque nadie más que su vista la usa, esté donde esté. **Lo que la protege depende de dónde esté:**

- **En el archivo de su vista**, lo privado del lenguaje: `ListSubViewTaskList`, privada.
- **En su propio archivo**, es pública para el lenguaje y sigue siendo privada en el concepto. **Su nombre es el de su posición** (R39, §6.2.1): un nombre público es único en todo el proyecto, y la posición ya dice de quién es. El ámbito `board` de la vista `task_list` de `project_detail` se llama `board_task_list_project_detail` en su propio contenedor, y `board_task_list_view_project_detail` en el `container/` de la vista; la clase, igual que su archivo (§6.3): `BoardTaskListProjectDetail`, `BoardTaskListViewProjectDetail`. **El nivel no va en el nombre del archivo**: lo dice la posición, porque un archivo dentro de la carpeta de una vista es parte de esa vista. La protegen **su nombre**, que dice de quién es; **el barril de su contenedor**, que no existe en un `container/` (R9), y el de su pantalla, que no la exporta; y **dos pruebas**: **la entrada por el barril** (R8, §3.3: a un ámbito, solo desde dentro de su vista y por su barril, nivel a nivel) y **la pieza ajena** (nada de fuera de una pantalla importa una pieza suya).
- **Lo que no cruza de archivo sigue privado para el lenguaje**: una parte que solo usa su sub-vista se queda en el archivo de ella, privada, y lleva su nivel (*Los nombres*, abajo).

**Por qué cada ámbito es su propia unidad, y no una parte de la de su vista**, aunque el lenguaje deje repartir una unidad en varios archivos: repetiría con lo privado del lenguaje una protección que ya dan el nombre y las pruebas, y a cambio cada ámbito perdería sus propias importaciones. **Una unidad se reparte en varios archivos solo cuando el lenguaje lo exige**, como los subtipos de una clase cerrada, que algunos lenguajes piden en una sola unidad: es un caso del lenguaje, no de privacidad. **La manera 2 de un componente es otro caso**, con otra razón (*Cómo se organiza por dentro*).

### 7.5 Clase, método o función: lo dice lo que la pieza necesita

Una sub-vista o una parte puede ser **una clase, un método o una función privada del archivo**, y se elige por lo que necesita, no por cuántas haya:

- **Una clase**, si tiene **estado propio** (un controlador, una animación, un desplazamiento) **o lee la lógica por su cuenta**. Ni un método ni una función pueden tener estado propio.
- **Un método**, si no tiene estado propio pero **usa lo de su dueño**: los campos de su clase. `listSubViewTaskList()`.
- **Una función privada del archivo**, si no tiene estado propio y **solo necesita lo que recibe**: `headerPartViewList(title)`.
- **Las tres llevan el nombre de su nivel**, como la Base nombra los métodos de una vista con la regla posicional (§6.4.1: `headerView()`, `formViewLogin()`). Con él, una pieza es tan visible como una clase, y ninguna queda escondida.
- **Al repartir por ámbitos**, las clases y las funciones se mudan tal cual al archivo de su ámbito, y **lo que la vista usa de él pasa a público, con el nombre de su posición**; **un método se muda pasando a función**, recibiendo lo que antes tomaba de su dueño: un método es de su clase, y la clase se queda. Si el lenguaje deja repartir una clase en varios archivos, tampoco se usa para esto: el reparto es de piezas, no de una clase. **Se mudan las piezas que pintan**; el estado de la vista, con sus métodos, se queda (caso F9, arriba).
- **Lo que se separa de lo que pinta una pieza tiene que ser una pieza**: una sub-vista, una parte o una pieza con su papel. **Un método que solo devuelve todo lo que pinta su clase no es una pieza**, y su contenido vuelve a ella. **Si un cambio deja así un método que antes tenía motivo, se vuelve a juntar.**
- **Fuera de una vista, lo que devuelve una pieza cae en algo que ya existe**, sin categoría nueva (caso F1):
  - **en un componente**, sus piezas de dentro se nombran por su papel (*Los componentes*);
  - **en una página o un layout**: lo que solo es el resto de lo que pinta se junta con ello; una región con nombre es una vista o una sub-vista; un diálogo va a `dialogs/`;
  - **y en cualquier sitio**: una correspondencia pura (qué icono o qué texto le toca a algo) es un **ayudante**; un trozo de interfaz que comparten dos piezas, un **componente** de su pantalla; el que usa una sola, una **parte** suya.

**Lo que se pierde sin clase**: un método o una función no salen como un nodo propio en el árbol de piezas al depurar, y el framework no puede reutilizarlos sin volver a construirlos. Qué más gana una pieza siendo clase depende del framework.

### 7.6 Quién lee la lógica

**La página, el layout, la vista y la sub-vista leen la lógica; la parte y el componente reciben lo que enseñan.** La página y el layout la leen para lo suyo (qué se ve, lo que pintan en su marco), y lo que pinta una región, su vista o su sub-vista. Una parte puede tener su propio estado de pantalla, pero **no lee la lógica de su pantalla**. **Si una parte necesita leerla por su cuenta, es una sub-vista**: tiene dato propio, y eso es lo que la distingue.

- **Por qué**: el nivel dice la responsabilidad. La sub-vista es la dueña del dato de su región, y la parte, de cómo se ve. Una parte que recibe sus datos se prueba dándoselos.
- **Leer más abajo reconstruye menos.** Si una parte necesita su propia reconstrucción, **pasa a ser sub-vista**: la regla no se salta.

**Un componente no lee la lógica** (*Un componente es independiente*). **Lo que la lee y comparten dos vistas, o dos páginas de un layout, es una vista de su pantalla, compartida** (caso F2): vive en `<pantalla>/views/<concepto>/`, lee la lógica y pinta el componente, que se queda en `components/` sin leer nada. Es la regla de la parte llevada un nivel arriba: si una parte necesita leer la lógica, es una sub-vista; **si un componente necesita leerla, es una vista**.

- **Su límite, uno solo: una vista se usa solo dentro de su pantalla** (su página, o su layout y las páginas de dentro). Lo vigila la prueba que compara el nombre con la ruta del archivo que la usa.
- **Vigilar algo que cambia fuera** (un archivo en disco) **es de una lógica**, y la lee la vista que pinta: al componente le llega el valor que cambia (la ruta y su versión), no el vigilante (caso F3).
- **Lo que se da por contexto lo leen las vistas y las páginas** (caso F4). Un componente puede darlo; si el que lo necesita es otro componente, se lo pasa por parámetro quien lo pone.

**Lo que una pantalla recibe de fuera**, de quien la abre o la pone, **es un tipo que ya existe, siempre que lo haya**: uno simple, como el `id` de su ruta, o un data rule, que la pantalla lee directamente, sin una copia hecha para ella (§4.4.1, §5.7). **Si son pocos valores sueltos, un grupo de valores con nombre**, si el lenguaje lo tiene: un título y una ruta, cada uno con el suyo. Dos textos sin nombre se pueden cruzar sin que nada falle. **Un tipo suyo, solo si eso no basta**: lo declara la puerta en su propio archivo, con el nombre de un miembro público (*Los nombres*, abajo). **Que una puerta no exporte nada suyo habla de lo que exporta, no de lo que declara**, y lo que pide una pieza de dentro lo construye la pantalla, no quien la abre.

### 7.7 Los nombres: el dueño va en el nombre

**Los nombres públicos los da la Base, por la posición** (R11, R39, §6.2.1, §6.3), y esta forma los usa tal cual: cada archivo lleva cada contenedor que lo contiene hasta el del primer nivel de `interface/`, y **los contenedores que el mapa dice que agrupan un tipo** (`layouts`, `pages`, `views`, `dialogs`, `logic`, `components`, `helpers`) **entran solo como el tipo del elemento que es el archivo**. Por eso **el dueño va siempre al final**: la nomenclatura es la que protege que una pieza no se use donde no corresponde, porque dice de quién es. **El formato es el del lenguaje** (§6 de la Base).

| Pieza | Nombre |
|---|---|
| Vista de una página independiente | `TaskListViewProjectDetail` · `task_list_view_project_detail` |
| Página de un layout | `ProjectsPageHome` |
| Vista de un layout | `NavigationViewHome` |
| Vista de una página de un layout | `<Vista>View<Página><Layout>`: `ProjectListViewProjectsHome` |
| Lógica, componente o ayudante de una pantalla | `FilterLogicProjectDetail`, `EmptyComponentHome`, `DueHelperProjectDetail` |
| Diálogo de una pantalla | `NameDialogProjectsHome` |
| Lo de `shared/` | lleva `Shared`: `TasksLogicShared`, `NumberFieldComponentShared`, `ConfirmDialogShared` |
| Un ámbito en su archivo | `BoardTaskListProjectDetail` en su contenedor; `BoardTaskListViewProjectDetail` en el `container/` de la vista (*La vista repartida*, arriba) |
| Un barril | `views_project_detail`, `views_projects_home`, `pages_home`, `layouts_interface` (R11) |

- **El dueño no se nombra a sí mismo**: un contenedor que se llama como el elemento que lo contiene no se repite (§6.2.1). `ProjectDetailPage`, `ProjectDetailLogic` (en `logic/project_detail/`), `HomeLayout`.
- **Los niveles privados, que la Base no nombra**: **lo privado lleva solo lo que lo hace único en su unidad de código**, con el mismo orden (concepto, tipo, dueño) y su vista o su sub-vista como dueña: `ListSubViewTaskList`, `HeaderPartViewList`. Fuera de ella no existe. Así se nombran **la sub-vista y la parte**, los dos niveles que solo existen en esta forma.
- **Una clase privada que no es visual** (un puente, un adaptador, un escuchador) **sigue el mismo orden posicional**: `ListenerWindowLogicShared`, no `WindowLogicSharedListener`.
- **Los miembros públicos de un elemento** (su estado, sus enums, el tema o la configuración que recibe un componente) **se nombran por su papel, después el concepto de su elemento y al final su dueño**, `<Papel><Concepto><Dueño>`, y **nunca con el sufijo de un elemento de Kitsune** (§6.3.2): el tema de `ButtonRailComponentShared` es `ThemeButtonRailShared`; el estado de `TasksLogicShared`, `StateTasksShared`. **El dueño va también aquí, y no solo cuando se repite**: dos componentes `ButtonRail` de dueños distintos tendrían cada uno su `ThemeButtonRail…`, y el nombre es público.

**Que la página sea la única entrada a sus vistas lo sostienen el nombre y su prueba**: una `TaskListViewProjectDetail` usada desde otra pantalla se lee como lo que es, y la prueba compara el nombre con la ruta del archivo que la usa. **Por debajo de la vista lo sostienen además lo privado del lenguaje**, en su archivo, **y la entrada por el barril** (R8, §3.3), con lo que vive en su `container/`.

**Un proyecto que sigue esta forma con código previo** declara lo que todavía no la cumple en la lista de excepciones de sus pruebas, que solo puede vaciarse (§8.4), **con el trabajo que la vacía escrito al lado**, partido en bloques; entre medias, cada trabajo que toca una pantalla puede sacar lo suyo, y **lo nuevo nace con su dueño**. **Por qué un trabajo propio y no «poco a poco»**: una lista que espera a que alguien toque cada pantalla no se mueve.

### 7.8 Los nombres que pone la tecnología

La Base respeta lo que nombra la tecnología (§6.5). **Lo que nombran el framework y sus paquetes** se respeta igual, aunque esta forma no lo liste.

- **Solo se respeta la parte que fija la convención**, y el resto del nombre es de Kitsune, con su dueño. **El archivo también es de Kitsune**: lleva su carpeta, como cualquier archivo (§6.2 de la Base).
- **El estado de una lógica lo nombra el proyecto**, si el gestor del estado no fija cómo se llama: lleva su papel delante, `StateTasksShared`.
- **Lo que se guarda para pasárselo a una pieza lo nombra el proyecto**: un relleno guardado como `cardPadding` no tiene que llamarse `padding` porque el parámetro se llame así.
- **Las listas son un inventario, no un límite.** Un paquete que no está en ninguna se respeta igual si su documentación, su linter o su generador fijan un nombre, y el proyecto lo apunta en la suya.

## 8. Los valores del diseño

**Los valores que comparte toda la interfaz (la paleta, los espacios, los radios, la tipografía) viven en un solo sitio, nombrados por su papel y no por su valor** (`surface`, no `blue600`): las constantes de `configs/constants/`, que es la capa de *«toda la configuración técnica global del sistema»* (§4.2 de la Base), o el tema de `app/`, si el framework tiene uno. Cuál de los dos depende de si el framework tiene tema. **Un valor que usa una sola pieza se queda en ella.**

## 9. `shared/` y los injections

**Los injections son globales, viven en `shared/injections/` y son el único sitio que decide qué servicio se usa** (R14, §4.4.3). Nadie más crea un consumer ni un servicio: el día que un servicio local tenga que cambiarse por uno en línea, el cambio se hace en el injection y ninguna pantalla se entera.

**Solo una lógica los lee** (caso F11): un elemento de `logic/`, viva lo que viva. Puede ser global, de una pantalla, o **local a una pieza**: una lógica que muere cuando ninguna pieza la mira, o una por cada pieza que la pide. **Una vista, una página, un layout, un componente o un ayudante no leen un injection, y tampoco el estado propio de una pieza**: lo que necesitan del núcleo lo leen de una lógica.

- **Si ya hay una lógica que gestiona esa pantalla** y lo que se necesita encaja con lo que hace, **va dentro de ella**.
- **Si es algo distinto**, se crea otra lógica, aunque sea pequeña.
- **El estado propio de una pieza** es para lo que es solo de la pantalla: una animación, un controlador de texto, el desplazamiento.

**Por qué**: así hay **una sola puerta a `core/` en la interfaz**, sin tener que juzgar qué es «simple». Si una vista lee injections, acaba coordinando, que es el trabajo de una lógica. Una lógica pequeña, que solo pasa una respuesta, es poco código, y que viva lo que su pieza ya lo da el gestor del estado.

## 10. Los fallos: la clave y la frase

La Base dice el principio (§5.3.1): **`core/` decide por qué falló, y la interfaz decide cómo decirlo**. Aquí están sus formas en una interfaz con pantallas. Cuál usa cada proyecto lo decide él.

**Las dos formas de la clave**, cada una para lo suyo:

- **El tipo**, cuando el fallo **lleva datos** o la interfaz **hace algo distinto** con él: un fallo propio que refina uno de los cinco (§4.3) y lleva sus datos como campos, con tipo. Por ejemplo, un conflicto que dice cuántos elementos usan lo que se quiere borrar, o un fallo que hace que el arranque cierre la ventana porque otra instancia ya tiene abierto lo mismo. **Y también cuando la razón es la misma en todos los dominios**, aunque no lleve datos: un código es de un dominio, y la misma razón escrita en cada uno serían diez códigos iguales. Por ejemplo, que no haya nada abierto, o que los datos los guardara una versión más nueva de la aplicación, cuando eso sale de una base de datos que comparten todos los services.
- **Un código propio**, cuando **lo único que cambia es la frase**: una enumeración de cada dominio, en su `rules/data/`, que implementa la interfaz que declara la taxonomía, `KeyFailuresResponseRule`. Es la forma de la mayoría: un tipo sería una clase entera para cambiar una frase.

Las dos se juntan cuando hace falta: un fallo propio con datos también puede llevar un código, que dice en qué operación ocurrió.

**`message` es opcional** (§5.3.1): un fallo se crea con solo su tipo, con su clave o con su `message`. Cómo se escribe eso depende del lenguaje.

El texto de `message` es técnico, en el idioma del proyecto (`language`, §8.5 de la Base), y **solo cuando le añade algo al registro**: la excepción ya la guarda la frontera de error.

**La frase, en un solo sitio de la interfaz**: un ayudante de `shared/helpers/` que **resuelve por el tipo y después por el código**, caso por caso y sin dejarse ninguno, y que da **una frase general por cada uno de los cinco tipos** para el fallo sin clave. Así, un código nuevo sin su frase **no compila**, si el lenguaje comprueba que no falta ningún caso, o lo ve la prueba de los fallos, y lo que se dice antes de pulsar y lo que se dice si se insiste salen del mismo sitio. **Nada de la interfaz lee `message`.**

**La traducción.** Con un solo idioma, las frases se escriben en el código, como el resto del texto de la interfaz. Con varios, los textos van a los archivos de traducción del framework, uno por idioma, y el ayudante devuelve la frase traducida por su clave. **Lo que no se hace es mezclar**: una interfaz con unos textos en sus archivos de traducción y el resto en el código tiene dos maneras de tener sus textos.

**El contenido del proyecto no es una frase para la persona**, y se queda en `core/`: *«Sin título»*, el nombre con que nace un elemento nuevo, el texto de una plantilla. Lleva el idioma del proyecto, que la persona edita, y no el de la interfaz. **Cuando la misma palabra se usa en los dos sitios, cada uno tiene la suya**: el contenido lleva en `core/` su palabra, y la interfaz dice lo mismo con las suyas, en un ayudante. Hoy pueden decir lo mismo; el día que la interfaz hable otro idioma, solo cambian las suyas.

**Lo que se comprueba de los fallos**: dos comprobaciones de la Base y una de esta forma.

1. **la interfaz no lee el `message` de un fallo**, ni una constante de texto de la taxonomía (§8.4);
2. **un fallo de `core/` no lleva texto escrito**: ni un literal, ni la conversión a texto de algo, ni el mensaje de lo que se capturó; sus datos van en los campos de un tipo refinado (§8.4);
3. **cada enumeración de códigos de un dominio tiene su camino a la interfaz**: el ayudante de los fallos la resuelve, y deja en la frase general lo que no conoce. Dentro de cada dominio, que no falte un código lo puede comprobar el lenguaje; lo que no puede comprobar es que la enumeración entera esté en el ayudante, porque los códigos se reconocen por la interfaz que implementan, no por un tipo cerrado.

**Que `core/` no escriba frases para personas por otro camino**, como una policy que devuelve por qué algo no vale como texto, no se reconoce por la forma del código: se mira al revisar (§8.4).

**Y la prueba se prueba**: su último caso le pasa a cada regla el código que la rompe (un `message` leído en la interfaz, una frase en un fallo, un código sin su camino) y tiene que verlo.

## 11. La lógica de negocio no va en la interfaz

**Toda la lógica de negocio vive en core/.** Este apartado define cómo se identifica en el código de la interfaz y qué puede hacer la interfaz con un data rule.

La Base dice que `interface/` **nunca implementa lógica de negocio** (§4.4.1), y que el proyecto escribe cómo se reconoce esa lógica en su tecnología (§8.4) (caso F13). En una interfaz con pantallas, la forma más común es esta:

> **Un archivo de la interfaz que construye un data rule del dominio, o lo transforma con cualquiera de sus métodos que devuelva otro (`copyWith`, `with…`), está editando el dato**, y eso es del núcleo. **Leerlo, compararlo, medirlo o pintarlo, no**, salvo que la lectura elija por el producto: entonces es una regla, y va al núcleo aunque solo lea.

**Nombrar el tipo no es construirlo.** Un patrón que desestructura un data rule, en un lenguaje que los tenga, puede escribirse igual que una construcción, y solo lee. Como el constructor sin nombre de un data rule es privado (R22), la interfaz solo podría construirlo con una factory con nombre (`TasksDataRule.fromParts(…)`), y eso es lo que se busca, junto con `copyWith` y `with…`.

**El inventario de los data rules.** De lo que un data rule tiene con cuerpo (sus `static`, sus factories y sus métodos con parámetros, salvo `copyWith`), el proyecto declara qué es cada uno, en la lista `inventory` de su `kitsune.json` (§8.4, §8.5): **una factory, su forma guardada, una consulta, una auxiliar o una petición**. R22 dice qué puede tener un data rule; el inventario dice, de lo que tiene, qué puede llamar la interfaz. Una factory que solo redirige a su constructor no tiene cuerpo, y no se clasifica. **Si la interfaz la construye para pedirle algo al núcleo, se declara como petición** (caso F18), la única clase que admite.

**Llamar a una consulta del data rule no es editarlo.** R22 deja que un data rule derive un valor de sus propios campos, y que uno que apunta a otro se resuelva contra él: qué bloque nombra una posición, qué extremo de una selección va primero. **Siempre que solo lea, y que la respuesta no cambie si el producto cambiara de opinión.** La interfaz la llama como lee un getter, si **el inventario** la clasifica como **consulta**. Dos cosas no lo son:

- **Leer la forma guardada de un valor**: lo guardado lo convierte el adapter (R24), y la interfaz lo lee ya convertido, en un getter.
- **Una función sobre datos de fuera**, que no lee los campos del dato. Por eso no es una consulta, pero tampoco tiene por qué ser una policy: dónde acaba una letra lo dice Unicode, no el producto. **La pregunta es si cambiaría con el producto**: si no, la interfaz usa el paquete que la da (§4.5 de la Base) o un método del dato sobre sus propios campos; si sí, es una policy, aunque solo lea.

**Construir un data rule para pedirle algo al núcleo no es editarlo** (caso F18), si se cumplen las dos condiciones:

- **El data rule existe en `core/`, y el núcleo dice que se construye para eso.** La interfaz no inventa un dato que el núcleo no tiene: un tipo con el sufijo de un elemento de `core/` **es** ese elemento (§6.3 de la Base), y solo se declara en `core/`. Si existe `UsersDataRule`, la interfaz no se declara un `AdminDataRule`. Y de los que existen, solo construye los que **el inventario** clasifica como **petición**, por la factory que los da.
- **Lo que lleva es lo que la interfaz leyó o midió**: la posición que tocó la persona en la pantalla, lo que seleccionó, las medidas de lo que se pinta. Eso solo lo sabe la interfaz, y se lo pasa al núcleo por un consumer.

**Lo que cambia el contenido sigue siendo del núcleo**: un bloque nuevo, un texto distinto, un dato con otro valor. La interfaz lo pide por un consumer, y lo construye el núcleo.

**Un bucle que mide no decide: aplica lo que le da el núcleo, y se lo vuelve a pedir cuando cambia lo medido** (caso F19). En algunos trabajos medir y decidir van juntos: repartir un texto en hojas, colocar las etiquetas de un gráfico sin que se tapen, encajar las columnas de un informe. Lo que se mide depende del framework de la interfaz, y lo que se decide, del producto. **El sitio del bucle lo decide la medida** (§4.5 de la Base): si medir depende del framework, el bucle que mide y coloca vive en la interfaz, como un ayudante; si el proyecto mide sin él, en `core/infra/` detrás de su origin y su adapter, el bucle va a `core/`, y una app y un servidor comparten uno solo. Lo que el bucle aplica se lo da el núcleo:

- **Las decisiones llegan como decisiones, no como parámetros.** El bucle no recibe «viudas: 2» para aplicar él la regla. Le pasa al núcleo, por un consumer inmediato (§5.6), lo que midió (el tipo del bloque, sus renglones, dónde empieza cada párrafo), y el núcleo contesta qué renglones van con el siguiente. Así la forma de la regla también es del núcleo.
- **Se vuelven a pedir cuando cambia lo medido**: un párrafo que se recompone al ancho de un hueco tiene otros renglones. Se guardan con lo medido, y la clave es todo lo que lee la policy.
- **Le llegan como una función**: el bucle es un ayudante, y un ayudante no recibe un consumer. Quien lo llama le pasa una función que da la decisión, construida con el consumer que lee su lógica (F11).
- **La policy contesta siempre**: un bucle no tiene a quién avisar de un fallo a medio camino, así que la policy es total y el service responde con éxito.
- **En el bucle solo queda la mecánica**: llenar la hoja con lo que cabe, abrir otra, que cada hoja lleve al menos una caja para que el bucle acabe. Lo que cambiaría si el producto cambiara de opinión (cuántos renglones como mínimo, qué va junto, en qué página empieza una sección, el hueco más estrecho donde se pone texto) no se escribe en el bucle.

**`core/` nunca llama a la interfaz** (R17): no declara contratos que cumpla ella, ni recibe funciones. **Si una decisión no se puede dar como un valor**, porque pide medir otra vez, el núcleo lleva el bucle por pasos: la interfaz le pasa el estado y lo medido, y el núcleo contesta el estado siguiente y qué hay que medir. Es más complejo, y solo hace falta cuando lo anterior no basta. **Ninguna prueba distingue la mecánica de una decisión**: se mira al revisar, con la pregunta de R22.

**Una falta que no cabe en el trabajo en curso se declara, no se esconde** (§8.4): entra en la lista de excepciones, con el trabajo que la resolverá escrito al lado.

## 12. Las pruebas que recomienda

**La Base se comprueba con sus pruebas, y el mapa con la suya** (§8.4, §8.5): los contenedores, los barriles, la entrada por el barril, los nombres por la posición, una clase principal por archivo, el sitio de cada contenedor de `interface/`. **Esta forma no repite ninguna.** Lo que añade y el mapa no puede ver son las pruebas de abajo, y **un proyecto que la sigue las añade a las suyas** (§8.4): son las que vigilan que una pantalla tenga la forma que dice este documento, y cada una traduce un caso que la puso a prueba. **Los ejemplos las traen escritas.** Lo que pone el framework lo añade el proyecto.

**De un texto cuenta lo que lleva de código dentro**, y lo demás es texto. **Son una red, no una demostración**: leen el texto, y siempre quedará una forma rebuscada que no ven. Está prohibida igual, y se añade a la prueba cuando aparece en código de verdad.

- **Una pieza de una pantalla solo la usa su pantalla**: comparando el nombre del que se importa con la ruta del archivo que importa, **o que la exporta**, como haría el barril de encima, `pages`. **Y su puerta tampoco la exporta**: un layout solo exporta sus páginas, y una página, nada suyo.
- **Todo método o función privada de una vista que devuelve una pieza lleva el nombre de su nivel** (`SubView`, `PartView`): la pieza, también si puede faltar, o una lista de ellas. Qué es una pieza depende del framework. Fuera de una vista, lo dice *Clase, método o función*, arriba.
- **Una vista solo tiene sub-vistas, y una sub-vista solo partes**, por el nombre de cada nivel. **Toda clase privada que sea una pieza** cuenta, por su superclase y no por si su nombre dice «View». **El estado de una pieza no es otra pieza**, sino la otra mitad de ella, y no lleva nivel.
- **Las piezas de dentro de un componente no llevan nivel**: ninguna clase ni función privada de un `components/` lleva `View`, `SubView` ni `PartView`.
- **Un nombre con el tipo de una pieza es el principal de su archivo**: en `interface/`, un nombre público que dice ser una lógica, un componente, una vista… es el del archivo, y hay uno por archivo (§6.3.2). El estado de `TasksLogicShared` es `StateTasksShared`, no `StateTasksLogicShared`; y dos lógicas son dos archivos. **Si el concepto del archivo se llama como un tipo, esa palabra es el concepto**: en `logic/layout/layout_logic_editor`, `EdgeLayoutEditor` no dice ser un layout.
- **Nada va de lado** (caso F14): una pieza pública de un ámbito de una vista (la carpeta de un ámbito, o su archivo en el `container/` de la vista) solo la usan ese ámbito y el archivo de su vista, y en él, la vista, no una de sus sub-vistas; una parte, ni siquiera la vista. **Un ámbito se reconoce por su sitio**, dentro de la carpeta de su vista, no por su nombre. **Quién la usa dentro de ese archivo** es la última pieza declarada antes: una clase que es una pieza, o una función o un método que devuelve una, y el estado cuenta como su pieza. Un método sin nivel, como el que pinta, es de su clase; lo que se declara sin ser una pieza (una clase de datos, un alias de un tipo, un grupo de valores), de la vista. **La vista se reconoce por su archivo**, `…_view_…` o `…_dialog_…`, no por su carpeta: una carpeta de `views/` puede tener varias. **Es un ámbito lo que está en el `container/` de la carpeta de una vista**, aunque su nombre lleve `_view_`, y un barril normal no es una vista. **El tipo con que la vista pasa datos a sus sub-vistas no es una pieza**: si está solo en su ámbito y el archivo de la vista lo usa, lo usan todas.
- **Una vista a la que solo construye otra vista es un ámbito de esa otra, o un destino que pone la página** (caso F8): se cuenta quién la construye en todo el código, páginas y layouts incluidos, por su nombre o un constructor con nombre, no por un miembro estático, un tipo ni lo que mezcla. Si es un solo archivo y es de otra vista, falla, y el mensaje da las dos salidas: ámbito de quien la pone, o que la ponga la página.
- **En `views/` y `dialogs/` no se declara nada para mezclarlo en otras clases** (caso F16).
- **Una pieza pública de una vista la usa otro archivo del código** (caso F15): un tipo o una función que pinta y que solo usa su archivo es privado.
- **Una pieza de una vista no tiene miembros estáticos públicos** (caso F15), salvo lo que la construye, también con un constructor con nombre. Se mira lo que declara, no quién lo usa: lo que usa otro archivo, solo ella o solo una prueba falla igual.
- **Lo que se declara suelto en `views/` y `dialogs/` y es público es una pieza o una entrada** (caso F17): una función que devuelve una pieza, o un grupo de valores con piezas dentro, como las de una capa, que además cuenta en *Nada va de lado*; o, en un diálogo, la que lo abre construyendo una pieza de su archivo. **Una función que calcula, que pinta en un lienzo, que lee la lógica o que llena la lista de otro, y una variable o una constante públicas, fallan**: el cálculo y la constante, a un ayudante; lo que lee estado, a la lógica; lo que pone piezas, a quien compone; lo que solo usa su archivo, privado. Como con los estáticos, se mira lo que declara, no quién lo usa. **Que es una pieza lo dice lo que devuelve, no su nombre**: el de un ámbito en su archivo es el de su posición, sin el nivel (caso F20).
- **Ninguna parte lee la lógica**: nada con `PartView` en su nombre lee una lógica (*Cómo se ve leer una lógica*, abajo).
- **Solo una lógica lee un injection** (caso F11): fuera de `logic/` y de `shared/injections/`, ningún archivo de la interfaz nombra lo que se declara en `shared/injections/`, se llame como se llame.
- **Un componente es independiente**: en un `components/` no se nombra nada del núcleo, de un `logic/`, de `shared/injections/`, de un ayudante, de un diálogo ni de los textos del proyecto, ni se importa un paquete que el proyecto declara como del estado, de la navegación o que actúa fuera (navegar, abrir un enlace, elegir un archivo). El papel lo declara el proyecto en estas pruebas; la capa de cada paquete ya la dice su `kitsune.json` (§8.4 de la Base, y *Cómo se ve leer una lógica*); **ni se llama a una extensión, sea del tipo que sea, que use algo de eso, ni se crea o se hereda algo de otra pieza que lo lea, por muchos pasos que haya en medio**, salvo lo de su propio componente. Lo que el framework da por contexto lo añade el proyecto. **Se miran los nombres que usa, no el barril por el que entra**: un componente entra a `shared/` por el suyo, como todos (§3.3).
- **Un ayudante no lee estado**: no nombra lo que se declara en `shared/injections/` ni un consumer (`…ConsumerRule`), y no lee una lógica (*Cómo se ve leer una lógica*, abajo).
- **Una lógica no conoce las piezas**: no importa vistas, componentes ni diálogos.
- **La interfaz no construye ni transforma los data rules** que el proyecto declara en `core/rules/data/` (la forma de su lógica de negocio), **salvo por lo que el inventario de los data rules clasifica como consulta o como petición** (caso F18). Los data rules se leen de `core/rules/data/`, sin las enumeraciones, que solo se comparan.
- **Cada enumeración de códigos de un dominio tiene su camino a la interfaz** (*Los fallos*, arriba).
- **Cada una dice el archivo y la línea**, y las de los componentes, los ayudantes y las lógicas nacen sin lista de excepciones. **El mensaje lleva la lista entera, con cuántas son**: al enseñar una lista larga, la prueba solo escribe las 24 primeras.
- **Miden el código del sistema, no sus pruebas**: lo que protegen es el código que se ejecuta. Una prueba monta una pieza sola (una sub-vista, una parte de un ámbito) y tiene que llegar a ella donde está, saltándose los barriles que la esconden del resto de la pantalla; exigirle la arquitectura sería obligarla a probar cada pieza a través de toda su vista, o abrir los ámbitos a toda la pantalla para que las pruebas los alcancen.

**Cómo se ve leer una lógica.** Las pruebas no conocen ningún paquete: miran las carpetas, los nombres que pone Kitsune y lo que importa o nombra cada archivo. Pero **leer una lógica no es lo mismo que nombrar uno de sus tipos**: un ayudante puede usar el tipo del estado de una lógica, y no leerla. **Cómo se lee con un gestor del estado lo declara el proyecto** en estas pruebas, como el papel de sus paquetes, y **los ejemplos traen la suya escrita**, explicada en su tutorial. Lo que ni así se ve se mira al revisar.

## 13. Casos abiertos

> **Los casos enviados a Kitsune que ni la Base ni este documento cubren todavía.** Cada proyecto declara los suyos en su `kitsune.json` y los envía en un *issue* ([§1.4.1 de la Base](../../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)). Aquí está cada uno mientras se resuelve; con su respuesta, pasa a *Casos resueltos*.

*Ninguno por ahora.*

## 14. Casos resueltos

Los casos que dieron forma a esta forma recomendada: la pregunta, la respuesta y dónde quedó escrita.

| # | Caso | Pregunta | Respuesta | Qué quedó |
|---|---|---|---|---|
| **F1** | **Las piezas privadas fuera de una vista.** Los niveles (vista, sub-vista, parte) dicen qué es una pieza **dentro de una vista**. Pero también hay métodos y funciones que devuelven una pieza **en el archivo de una página, de un layout o de un componente**, y ningún nivel los nombra | En un componente, ¿lleva niveles propios? En una página o un layout, ¿es una vista sin sacar, la composición de su marco o una pieza pequeña? | **Un componente no tiene los niveles de una vista**: su archivo principal sigue la nomenclatura, se subdivide con los contenedores de siempre si crece mucho, y sus piezas de dentro se nombran por su papel. **En una página o un layout**, cada caso cae en algo que ya existe: el resto de lo que pinta se junta con ello, una región con nombre es una vista o una sub-vista, un diálogo va a `dialogs/`, y una correspondencia pura, como el icono de cada clase de algo, es un **ayudante** | **Sin categoría nueva**: *Los componentes*, *Los diálogos*, *Lo que se separa de lo que pinta una pieza* y *Fuera de una vista*, arriba |
| **F2** | **Lo que lee la lógica y comparten dos vistas, o dos páginas de un layout.** Con un componente independiente, una pieza que usan dos vistas y lee la lógica (una tarjeta con su menú de acciones) no puede ser un componente; y una vista era, hasta aquí, de un solo sitio | **A**: una vista de su pantalla, compartida, que lee y pinta el componente. **B**: cada vista lee por su cuenta y le pasa lo suyo, y las acciones se escriben una vez por vista. **C**: los componentes de una pantalla pueden leer su lógica | **A**: el nivel lo dice lo que hace la pieza, y el sitio, su alcance. **El límite, uno solo: una vista se usa solo dentro de su pantalla** | *Dos ejes* y *Quién lee la lógica*, arriba |
| **F3** | **El que vigila algo que cambia fuera**, como un archivo en disco, para repintar la imagen que lo enseña. Lo usaban componentes que pintan una imagen, y así leían lógicas sin decirlo | **A**: vigilar es de una lógica, que da por archivo su sello, una por ruta; la vista lo lee y le pasa al componente la ruta y su versión. **B**: una categoría nueva de «lectores» en `shared/`, que solo leen y dan el valor a una función que construye lo de dentro | **A**: la lógica y la vista ya cubren leer estado; una pieza que lee es una vista, y no hace falta una categoría nueva | *Quién lee la lógica*, arriba |
| **F4** | **Lo que se da por contexto a lo que hay debajo**: un marco que da sus medidas a lo de dentro, un ámbito que el layout pone a sus páginas | **A**: un componente puede dar por contexto, nunca leer; lo que da lo leen las vistas y las páginas. **B**: nada por contexto, todo por parámetros hasta abajo | **A**: lo que hace dependiente a un componente es lo que lee sin pedirlo, no lo que da hacia abajo. Un ámbito que lleva tipos de una lógica no es un componente: es una vista o una pieza del layout | *Un componente es independiente* y *Quién lee la lógica*, arriba |
| **F5** | **Las clases que recibe un componente**: su tema, sus ajustes, sus animaciones. La Base dice que una clase que se usa fuera de su archivo ya no es auxiliar (§6.3.2), y pide una clase principal por archivo | ¿Cada una es otra clase principal, en su archivo, o es parte del componente? | **Son parte del componente**, aunque las construya quien lo usa: pueden ir en su archivo, o en otros como parte de su misma unidad de código. **Solo va aparte lo que agrupa opciones**; los datos y las acciones son parámetros | *Cómo se organiza por dentro*, arriba |
| **F6** | **Un archivo con dos componentes dentro**, y ninguno con el nombre del archivo: una lista que se desplaza y lo que se enseña cuando no hay nada | ¿Se separan, o un archivo puede tener una familia de componentes? | **Un archivo, un componente**: no es como una página, que se reparte en niveles. Una familia de dos o tres va en el `container/` de su carpeta; una que crezca, en un contenedor con nombre y barril | *Un archivo, un componente*, en *Los componentes*, arriba |
| **F7** | **Una vista repartida por ámbitos como una sola unidad de código en varios archivos**, que solo servía para que sus sub-vistas siguieran siendo privadas para el lenguaje | ¿Se queda, o cada archivo del `container/` es su propia unidad? | **Cada archivo, su unidad**: repartir la unidad no hacía falta. Lo privado es un concepto, y lo protegen el nombre, el barril y las pruebas de la entrada por el barril y de la pieza ajena | *La vista repartida: su archivo reúne sus ámbitos*, arriba |
| **F8** | **Una vista que pone otras vistas.** Un lienzo pinta dentro de su hoja la imagen, la tabla y la forma, que solo usa él; un raíl pone el panel activo de varios; un marco pone el documento que toca. Una vista se compone de sub-vistas, y la única vista que comparten varias piezas es la de su pantalla (F2): las que usa una sola vista no caben en ninguna | **A**: lo que pinta una sola vista dentro de sí es un ámbito suyo; lo que es el destino de una navegación es una vista de la página, y la pone la página. **B**: una vista puede poner otra vista de su página. **C**: todo lo que pone otra vista es sub-vista suya | **A**: lo que solo aparece dentro de otra vista, con su dato y su selección, es un ámbito; un panel con ámbitos propios no puede ser sub-vista, porque una sub-vista solo tiene partes. Con la página poniendo los destinos, *la página conoce sus vistas* y vuelve a ser la única entrada | *Una vista que pone otra*, en *Los criterios*, arriba |
| **F9** | **El estado de una vista con varios ámbitos.** Al repartir una vista por ámbitos, sus sub-vistas y sus partes van al archivo de su ámbito, y un método que se muda pasa a función; pero no se decía qué pasa con **el estado de la vista** (su clase, con sus variables y sus métodos) cuando sus métodos sirven a varios ámbitos. En un editor de texto, el estado puede tener miles de líneas, con decenas de variables de la pieza o de un gesto y más de cien métodos que las usan | **A**: el estado se queda entero en su clase; se reparten sus piezas, no su comportamiento. **B**: partirlo, con un controlador o un comportamiento que se mezcla por ámbito | **A**: el estado de la aplicación ya tiene su sitio en las lógicas, y una pieza es una clase con variables y métodos. Lo que cambia por razones distintas ya está fuera del estado (la lógica, las piezas puras, los ayudantes), y lo que queda comparte las variables: se organiza, no se parte | *Lo que se reparte son las piezas, no el estado*, en *Cuándo se reparte el archivo de una vista*, arriba |
| **F10** | **Cuándo va un ámbito a su propio archivo.** Una regla anterior decía *«cada ámbito a su archivo»*, siempre, para que se aplicara sin preguntar | **A**: un juicio, con la pregunta de siempre: el ámbito se queda en el archivo de su vista mientras el archivo siga siendo simple y él no vaya a crecer, y sale al `container/` o a su propio contenedor cuando una de las dos deja de ser verdad. **B**: siempre a su archivo en cuanto hay más de uno | **A**: depende de lo complejo que se haya vuelto el archivo; una página simple con tres ámbitos pequeños que no van a crecer no gana nada separándolos. Vale igual para las sub-vistas y las partes. Lo que ya se repartió se queda, porque se juzgó que crecía | *Cuándo se reparte el archivo de una vista: por ámbitos, cuando hace falta*, arriba |
| **F11** | **Quién lee un injection dentro de la interfaz.** La Base dice que todo lo de la interfaz que necesita `core/` recibe el consumer de un injection (§4.4.1), pero **no dice qué pieza lo recibe** | **A**: solo `logic/`, con una lógica hueca donde solo se pasa una respuesta. **B**: cualquier elemento, y con el tiempo una vista acaba coordinando. **C**: se va por la lógica, y leer directamente vale solo para lo simple | **A**, con la lógica como elemento de `logic/`, viva lo que viva. **Se eligió primero C**, para no dejar lógicas huecas; pero C deja un juicio (qué es «simple») que ninguna prueba puede vigilar, y una lógica pequeña que vive lo que su pieza cubre lo local sin abrir otra puerta. **El estado propio de una pieza no es una lógica**: si pudiera leer un injection, cualquier vista podría. Lo que no cambia: los injections son globales y son el único sitio que decide qué servicio se usa | **Nada en la Base**: R3 deja la forma de `interface/` al proyecto. Es una regla de esta forma: *`shared/` y los injections*, arriba, con su prueba |
| **F12** | **Qué puede ir en `interface/shared/`.** Se dio por hecho que solo admitía unas carpetas, porque así lo listaba una tabla de reparto, y se descartó un ayudante compartido | ¿Hay un límite? | **No hay tal límite**: en `shared/` va todo lo que se comparte a nivel de interfaz, también un ayudante. La tabla dice lo que hay, no lo que se permite | **Nada en la Base**: ya lo decía. **La lección: una tabla de reparto es un inventario, no una regla**; antes de decir que algo *«no se permite»*, se cita la regla. Lo que un proyecto añade a `shared/` entra en su mapa (*El mapa de pantallas*) |
| **F13** | **Cómo se reconoce la lógica de negocio en la interfaz, y qué se hace con una falta que no cabe en el trabajo en curso.** La Base dice que `interface/` *«nunca implementa lógica de negocio»* pero no cómo se ve; una edición que construye el dato a mano no llama a ninguna regla, y ninguna prueba la veía | ¿Qué criterio la hace visible? ¿Y una falta grande se mete en el trabajo en curso, se deja para otro, o se declara desviación? | **Construir el dato es editarlo**: un archivo de la interfaz que crea o transforma un data rule tiene lógica de negocio; leerlo, medirlo o pintarlo, no. **Y la falta va a un trabajo propio, declarada por archivo en la lista de excepciones, con su trabajo escrito** | **La práctica, en el §8.4 de la Base**: cada regla se traduce a lo que la prueba puede ver, y una falta que no cabe se declara con el trabajo que la resolverá. **La forma, aquí**: *La lógica de negocio no va en la interfaz* |
| **F14** | **Una sub-vista que pone otra.** Un panel de formato pone en la sección de una forma y en la de una tabla las marcas de la sección del texto; un lienzo pone dentro de su hoja piezas de otros ámbitos de su vista. F8 dice qué es cada una, pero no quién la pone | **A**: solo compone el dueño; lo que pintan dos piezas es un componente, y lo que comparten, de la lógica. **B**: un ámbito puede poner la pieza principal de otro de su misma vista. **C**: lo que usan varios ámbitos sube a un dueño común nuevo | **A**: la cadena es fija (una parte es de su sub-vista, una sub-vista de su vista, una vista de su página), y las sub-vistas y las partes son la organización de una sola vista: si se cruzan, ya no se sabe de quién es cada una. Con B los ámbitos dependen unos de otros; con C aparecen dueños que no existen | *Lo que dos piezas necesitan la una de la otra*, arriba |
| **F15** | **Lo público de una vista que no cruza de archivo.** Una sub-vista pública solo para que las pruebas la encuentren, y nombres, listas o cálculos que son miembros estáticos de una pieza y usan otras | **A**: público solo lo que usa otro archivo del código; lo que se comparte sin ser una pieza, a un ayudante o a la lógica. **B**: lo que usan las pruebas también cuenta | **A**: una prueba que necesita ver una pieza sola dice que esa pieza es un ámbito, con su archivo. Un miembro estático compartido ata a quien lo usa con la pieza entera, y un ayudante ya es el sitio de lo que se calcula. **Así que una pieza no tiene estáticos públicos, salvo su entrada** | *Lo que dos piezas necesitan la una de la otra*, arriba |
| **F16** | **Lo que repiten los estados de dos vistas.** El menú de un nodo, el mismo en una fila de un árbol y en una tarjeta de una pizarra, con lo que hace cada entrada: renombrar, borrar en varios pasos, abrir un diálogo, avisar de un fallo. Lo que sigue a un gesto sobrevive a la fila donde empezó, así que vivía en un comportamiento que mezclan los estados de las dos superficies | **A**: no es un sitio; las acciones van a la lógica, lo que pinta el menú a un componente, y lo que vive con cada pieza se queda en ella. **B**: sí, como un ayudante de su pantalla, sin nivel en el nombre | **A**: un comportamiento mezclado que pinta y lee la lógica es una pieza escondida dentro de dos vistas, que así se conocen sin nombrarse (F14); un ayudante no lee estado; y F9 ya descartó partir un estado así. Lo que tiene que sobrevivir a la pieza es un dato, y su sitio es la lógica | *Lo que dos piezas necesitan la una de la otra*, arriba |
| **F17** | **Lo que una vista declara suelto sin ser una pieza.** Una función sin resultado de un ámbito que mete sus piezas en la lista de otro, y los cálculos de un ámbito (dónde cae el cursor bajo un punto, las letras de un tramo) que llama otro. *Nada va de lado* solo miraba lo que pinta o es una pieza, así que no los veía | **A**: *Nada va de lado* cuenta cualquier nombre público de un ámbito. **B**: como con los estáticos (F15), lo que una vista declara suelto y es público es una pieza o una entrada, y lo demás va a su sitio, lo use quien lo use. **C**: se miran a mano | **B**: esta forma ya mandaba un cálculo a un ayudante, lo use quien lo use; A deja pasar el cálculo de un ámbito que usa el archivo de su vista, y C contradice que las pruebas son una red a la que se añade lo que aparece en código de verdad. Lo que devuelve piezas es una pieza, aunque vengan en un grupo de valores: lo dice lo que devuelve, no su nombre (F20) | *Lo que dos piezas necesitan la una de la otra*, arriba |
| **F18** | **Un data rule que la interfaz construye para pedirle algo al núcleo.** Un editor convierte el punto que toca la persona en una posición del documento, o mide lo que pinta para que el núcleo decida qué va junto. Solo la interfaz sabe eso, pero la forma de F13 decía que construir un data rule es editarlo | **A**: no se construye; la interfaz pasa valores sueltos y el núcleo arma el data rule. **B**: se construye, si el data rule existe en `core/`, el núcleo lo declara como petición, y lleva lo que la interfaz leyó o midió | **B**: lo que F13 protege es el contenido, y una posición tocada no cambia nada; con A, cada petición pide un consumer que solo copia sus valores en un data rule. Pero **la interfaz no inventa datos**: un tipo con el sufijo de un elemento de `core/` solo vive en `core/`, y lo que se puede construir fuera lo dice el inventario de los data rules, no quien lo usa. **Lo que solo lee es una consulta**, si lee sus propios campos o resuelve sus coordenadas | *La lógica de negocio no va en la interfaz*, arriba |
| **F19** | **Un bucle que mide y decide a la vez.** Repartir un texto en hojas pide medir a mitad de camino (cuánto de una fila de tabla cabe en lo que queda, un párrafo recompuesto al ancho del hueco que deja una figura), y en rondas hasta que nada se mueve. Medir depende del framework; qué va junto o en qué página empieza una sección, del producto | **A**: el núcleo declara contratos que cumple la interfaz, y el bucle va al núcleo. **B**: las decisiones, al núcleo; el bucle que mide y coloca, en la interfaz. **C**: todo en la interfaz | **B**: con A, el núcleo invoca a la interfaz, que está más arriba (R17); con C, las reglas del producto se quedan en la interfaz (R41, §4.4.1). **El sitio del bucle lo decide de qué depende la medida** (§4.5), y las decisiones le llegan como decisiones, pedidas otra vez cuando cambia lo medido. Si una no se puede dar como un valor, el núcleo lleva el bucle por pasos | *La lógica de negocio no va en la interfaz*, arriba |
| **F20** | **El nivel en el nombre de un ámbito que va a su archivo.** La Base 3.0 nombra cada archivo por su posición (R39, §6.2.1), y `sub_view` no es la posición de nada: la búsqueda de una barra, `search_sub_view_top_bar_board`, no cumplía | **A**: un contenedor `sub_views/` dentro de la vista, declarado como contenedor de un tipo, para que el nivel salga de la posición. **B**: el ámbito se llama solo por su posición, y el nivel queda en los nombres privados | **B**: el nivel lo dice la posición (un archivo dentro de la carpeta de una vista es parte de esa vista), y para repartir una vista no hace falta registrar ninguna carpeta especial. Las pruebas reconocen un ámbito por su sitio, no por `SubView` en su nombre | *La vista repartida* y *Los nombres*, arriba; *Nada va de lado*, en *Las pruebas que recomienda* |
