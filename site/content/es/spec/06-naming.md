---
title: "6. Convenciones de Nomenclatura"
---
# 6. Convenciones de Nomenclatura

Kitsune define reglas de nomenclatura precisas para cada tipo de elemento del sistema. Estas reglas no son sugerencias de estilo, son parte de la arquitectura. Un nombre incorrecto rompe la predictibilidad del sistema y puede producir conflictos en los barriles.

Las convenciones separan tres cosas:

- **Lo que fija Kitsune, igual en todos los lenguajes**: qué segmentos forman un nombre, el nombre exacto de cada contenedor y **el orden, de específico a general**.
- **El formato, que lo pone el lenguaje**: minúsculas o mayúsculas, y guion bajo, guion o nada entre los segmentos. Cada lenguaje tiene el suyo, y se usa el del lenguaje del proyecto. Los ejemplos de este capítulo están en snake_case, el formato de Dart.
- **Lo que ya viene nombrado, que se respeta**: los nombres que pone o fija la tecnología (el lenguaje, el framework, un paquete) y los de la fuente de datos. No los nombra el proyecto, y Kitsune no los cambia ([§6.5](#65-lo-que-kitsune-no-nombra)).

El mismo archivo, en tres lenguajes. Son formatos habituales de cada lenguaje, no normas de Kitsune:

| Lenguaje | Contenedor | Archivo | Clase |
|---|---|---|---|
| Dart | `secret_questions/` | `reader_tasks_service_use.dart` | `ReaderTasksServiceUse` |
| TypeScript | `secret-questions/` | `reader-tasks-service-use.ts` | `ReaderTasksServiceUse` |
| Java | `secretquestions/` | `ReaderTasksServiceUse.java` | `ReaderTasksServiceUse` |

Cambia la forma, nunca los segmentos ni su orden: siempre `reader → tasks → service → use`. **Dentro de un proyecto hay un solo formato** para los contenedores y uno solo para los archivos.

Las convenciones se dividen en cuatro áreas: contenedores, archivos, clases, y métodos y funciones. Los barriles son archivos y siguen exactamente las mismas reglas que cualquier otro archivo del sistema.

## 6.1 Contenedores

Todas las carpetas del sistema son contenedores. Su nombre usa el formato de carpetas del lenguaje, el mismo para todas, y nunca lleva espacios.

- Un solo formato para todos los contenedores, sin excepción: el del lenguaje.
- El nombre refleja el propósito del contenedor, no su implementación técnica.
- Los nombres son siempre sustantivos o sustantivos compuestos, nunca verbos.
- El contenedor genérico siempre se llama container/  sin variaciones.

Los nombres fijos (los de la forma fija, §3.4, y container/) también se escriben en ese formato: lo fijo es el nombre, no su forma.

En Dart, por ejemplo:

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `tasks/` | `Tasks/  o  TASKS/` |
| `task_details/` | `taskDetails/  o  task-details/` |
| `secret_questions/` | `secretQuestions/  o  SecretQuestions/` |
| `container/` | `containers/  o  cont/  o  generic/` |

Los contenedores de la forma fija (§3.4) tienen su nombre, y no se modifica. Los demás los nombra el equipo del proyecto, con lo que agrupan: en rules/ y en uses/, un concepto del negocio.

## 6.2 Archivos

Todos los archivos del sistema de código y barriles usan la misma convención de nomenclatura: un nombre construido por su posición, ordenado de específico a general, en el formato de archivos del lenguaje.

### 6.2.1 La regla de posición: de específico a general

El nombre de un archivo se construye leyendo su ruta desde el archivo hacia afuera:

1. **Lo que lo distingue**, si comparte su contenedor con otros archivos y no es el elemento que la cadena sola ya nombra (*Cuando un contenedor alberga varios elementos*, abajo). **Si el barril del contenedor ya tiene ese nombre, como en infra/, lo lleva siempre** (§4.3.4).
2. **Cada contenedor que lo contiene, del más cercano al del primer nivel de core/ o de interface/, sin saltarse ninguno.** En **configs/**, hasta configs/. En **interface/**, un contenedor que agrupa un tipo de elementos entra solo como el tipo del elemento que es el archivo, y en su propio barril (abajo).

`container/` no entra nunca: no nombra nada, solo termina la organización. La capa solo entra en **configs/** y en el barril de un contenedor del primer nivel.

**Los contenedores de un tipo en interface/.** En **interface/**, un contenedor que agrupa un tipo de elementos (los que su mapa dice que lo agrupan, §8.5, e injections/) entra en el nombre **solo como el tipo del elemento que es el archivo**, y en su propio barril. En lo que vive más hondo no entra, porque el elemento ya lo dice: `interface/layouts/home/` da `home_layout`; su página projects, `projects_page_home`, no `projects_page_home_layout`; y una vista de esa página, `project_list_view_projects_home`. **Lo demás llega hasta el primer nivel, como en core/**: `interface/shared/components/message/` da `message_component_shared`, e `interface/app/router/home/`, `home_router_app`; así el nombre dice de dónde viene. **Un contenedor que se llama como el elemento que lo contiene no se repite**: la lógica de la página project_detail, en `logic/project_detail/`, es `project_detail_logic`. **Lo que cuelga directamente de un contenedor que agrupa un tipo es siempre un elemento de ese tipo**, aunque se llame como otro contenedor del mapa: `interface/app/router/pages/` es el router de `pages/`, y se llama `pages_router_app`. Es un punto fijo, que se ve en la ruta y en el mapa: no se acorta caso por caso ni depende de qué otros archivos existan. Por eso dos archivos de sitios distintos pueden llegar al mismo nombre, y **en interface/ dos archivos no se llaman igual** (R53): quien crea el segundo le da otro nombre. En **core/** la cadena lleva siempre cada contenedor, también los que agrupan un tipo, porque son el tipo del elemento: `TasksServiceRule` y `TasksServiceUse` solo se distinguen por él.

**Singular o tal cual.** Un contenedor que agrupa un tipo de elementos (como `services/`, `rules/` o `views/`) va **en singular** en el nombre de un elemento, porque el archivo es uno de ellos: `tasks_service_rule`. Un dominio, o cualquier contenedor que nombra un concepto, va **tal cual**: `tasks/` da `tasks`, no `task`. **Un barril escribe todos sus contenedores tal cual**, porque nombra al contenedor y no a un elemento: `tasks_services_rules`. En **configs/** y **core/** lo dice la forma fija; en **interface/**, **injections/** va siempre en singular, porque la fija la Base (`projects_injection_shared`), y los demás contenedores que agrupan un tipo de elementos los dice el mapa del proyecto, con su tipo en singular (`element`, §8.5).

> [!NOTE]
>
> Patrón de construcción
>
> \[lo_que_lo_distingue]\_\[contenedor]\_\[padre]\_\[abuelo]\_…\_\[primer_nivel].dart
>
> Se construye desde el archivo hacia afuera, hasta el contenedor del primer nivel de core/ o de interface/, sin saltarse ningún contenedor; en interface/, un contenedor que agrupa un tipo de elementos entra solo como el tipo del elemento que es el archivo. El patrón está en Dart; el separador y las mayúsculas son los del lenguaje.

### 6.2.2 Ejemplos de construcción por posición

El siguiente árbol muestra cómo se deriva el nombre de cada archivo a partir de su posición:

```text
core/
└── rules/                                             ← primer nivel de core/
    ├── services/                                      ← estructura
    │   ├── tasks/                                     ← dominio
    │   │   ├── reader/                                ← agrupación, con un solo archivo
    │   │   │   └── reader_tasks_service_rule.dart     ← reader → tasks → service → rule: barril compuesto de reader/
    │   │   ├── writer/                                ← agrupación, con un solo archivo
    │   │   │   └── writer_tasks_service_rule.dart     ← writer → tasks → service → rule: barril compuesto de writer/
    │   │   └── tasks_services_rules.dart              ← barril de tasks/
    │   └── services_rules.dart                        ← barril de services/
    └── rules_core.dart                                ← barril de rules/
```

```text
core/
└── uses/                                              ← primer nivel de core/
    ├── services/                                      ← estructura
    │   ├── tasks/                                     ← dominio
    │   │   ├── reader/                                ← agrupación, con un solo archivo
    │   │   │   └── reader_tasks_service_use.dart      ← reader → tasks → service → use: barril compuesto de reader/
    │   │   ├── writer/                                ← agrupación, con un solo archivo
    │   │   │   └── writer_tasks_service_use.dart      ← writer → tasks → service → use: barril compuesto de writer/
    │   │   └── tasks_services_uses.dart               ← barril de tasks/
    │   └── services_uses.dart                         ← barril de services/
    └── uses_core.dart                                 ← barril de uses/
```

Obsérvese que reader_tasks_service_use.dart y writer_tasks_service_use.dart son ambos unívocamente identificables solo con su nombre, sin necesidad de conocer su ruta completa.

**En interface/ la regla es la misma, se organice como se organice.** Dos proyectos con pantallas, ordenados de dos formas distintas. Los dos cumplen la Base; ninguno es «la forma de Kitsune»:

```text
interface/
└── layouts/                                                  ← primer nivel de interface/
    ├── home/                                                 ← un layout
    │   ├── home_layout.dart                                  ← home → layout: barril compuesto de home/
    │   └── pages/
    │       ├── pages_home.dart                               ← barril de pages/: pages → home
    │       └── projects/
    │           ├── projects_page_home.dart                   ← projects → page → home: barril compuesto de projects/
    │           └── views/
    │               ├── views_projects_home.dart              ← barril de views/: pages no entra
    │               └── project_list/
    │                   └── project_list_view_projects_home.dart   ← project_list → view → projects → home
    └── layouts_interface.dart                                ← barril de layouts/
```

```text
interface/
└── screens/                                    ← primer nivel de interface/
    ├── home/                                   ← una pantalla
    │   ├── home_screen.dart                    ← home → screen: barril compuesto de home/
    │   └── state/
    │       ├── state_home.dart                 ← barril de state/: state → home
    │       └── session/
    │           └── session_state_home.dart     ← session → state → home: barril compuesto de session/
    └── screens_interface.dart                  ← barril de screens/
```

El mapa del primero dice que `layouts`, `pages` y `views` agrupan un tipo, y el del segundo, `screens` y `state` (§8.5). **En un contenedor que no agrupa un tipo, como `shared/`, la cadena llega hasta él**: `interface/shared/components/message/` da `message_component_shared`.

**Un nombre largo dice que la ruta es honda.** Si molesta, lo que se acorta es la ruta, no el nombre.

### 6.2.3 Cuántos niveles incluir

El nombre de un archivo es una función pura de su posición: incluye siempre todos los contenedores hasta el del primer nivel de core/ o de interface/ (en interface/, los que agrupan un tipo, solo como el tipo del elemento: §6.2.1), exista o no otro contenedor con el mismo nombre en otra parte del proyecto. No se cuentan niveles hasta lograr unicidad, y no se salta ningún contenedor: cuáles entran, y cómo, lo dice su posición.

- Se parte del contenedor inmediato (el que contiene a `container/`, si lo hay) y se añaden todos los contenedores hacia afuera, hasta el del primer nivel (en interface/, con la forma del §6.2.1).
- El nombre no depende de qué otros archivos existan: es idéntico el primer día del proyecto y el último.
- Agregar en otra parte un dominio con el mismo nombre no obliga a renombrar ningún archivo existente.

Un dominio no anidado produce el nombre más corto natural: services/tasks/ da tasks_service_rule. Un dominio anidado incluye siempre su cadena: services/projects/tasks/ da tasks_projects_service_rule, exista o no otro tasks en el proyecto. Como cada archivo ya lleva su cadena completa desde el primer día, la aparición de un homónimo en otra rama no provoca renombrados.

> [!NOTE]
>
> **Regla determinista de nomenclatura**
>
> El nombre de un archivo es función pura de su posición.
>
> Se construye de específico a general con todos los contenedores
>
> hasta el primer nivel (en interface/, los de un tipo solo como el tipo del elemento),
>
> sin saltarse ninguno y sin depender del estado global del proyecto.
>
> Ventajas: es predecible desde el primer commit, no genera renombrados al crecer,
>
> sigue siendo unívoco en todo el sistema y un linter puede validarlo mirando
>
> únicamente la ruta del archivo, sin escanear el repositorio completo.
> En interface/ hace falta además el mapa del proyecto, que dice qué
> contenedores agrupan un tipo (§8.5), y que dos archivos no se llamen
> igual se comprueba mirando los demás (R53).

### 6.2.4 Cuando un contenedor alberga varios elementos

La cadena de contenedores identifica el contenedor donde vive el archivo, no al archivo en sí. Mientras un contenedor tiene un único elemento, ambas cosas coinciden, y el nombre del archivo es simplemente su cadena.

Cuando un contenedor alberga varios elementos la cadena deja de bastar, porque todos los archivos compartirían el mismo nombre. En ese caso cada archivo **antepone su propio nombre de elemento** a la cadena, manteniendo siempre el orden de específico a general. **Solo se queda con la cadena sola el archivo que es el elemento de esa cadena**, como el consumer uno a uno de un service o el origin de lectura. **Si dos archivos son dos implementaciones de lo mismo, ninguno se queda con ella** (§6.3.2).

Este mecanismo no es una excepción a la regla posicional: es el mismo que ya se aplica a cualquier archivo que convive con otros dentro de un `container/`.

```text
core/rules/data/installation/
├── container/                                    ← genérico
│   ├── history_installation_data_rule.dart
│   ├── queue_item_installation_data_rule.dart
│   └── stats_installation_data_rule.dart
└── installation_data_rules.dart                  ← barril de installation/
```

Las clases siguen la misma construcción: HistoryInstallationDataRule, QueueItemInstallationDataRule y StatsInstallationDataRule. El barril del dominio no cambia, porque sigue nombrando al contenedor y no a un elemento concreto.

**En interface/, una pieza de un elemento no lleva su tipo.** Un elemento repartido en varios archivos tiene en su contenedor archivos que no son otro elemento de ese tipo, sino piezas suyas, como el tema de un botón. **El tipo entra solo si el archivo es un elemento de ese tipo** (§6.2.1), así que la pieza antepone su nombre a la cadena sin él: `theme_button_shared`, no `theme_button_component_shared`. Si en el mismo contenedor hay otro componente, ese sí lo lleva.

```text
interface/shared/components/button/
├── button_component_shared.dart                  ← el componente
└── container/                                    ← genérico
    ├── round_button_component_shared.dart        ← otro componente: lleva el tipo
    └── theme_button_shared.dart                  ← una pieza del componente: no lo lleva
```

Vale igual si la pieza tiene su propio contenedor con nombre: `button/theme/` da `theme_button_shared`.

**El consumer uno a uno lleva el nombre de su service.** Si el dominio tiene un solo service, es el del dominio, sin nada delante: `ProjectsConsumerRule`. Si el dominio está dividido, es el de su service: `FetchDocumentsConsumerRule`, de `FetchDocumentsServiceRule`. Cuando un dominio tiene su consumer uno a uno y además un consumer coordinador (§2.3), los dos van en el `container/` de su contenedor. **El coordinador antepone su caso de uso, como cualquier elemento que comparte contenedor, y ese caso de uso no se llama como ningún service de su dominio**: así, el nombre dice cuál es cuál (R49).

```text
core/rules/consumers/projects/
├── container/                                    ← genérico
│   ├── projects_consumer_rule.dart               ← uno a uno: el nombre de su dominio, sin nada delante
│   └── removal_projects_consumer_rule.dart       ← coordinador: su caso de uso delante
└── projects_consumers_rules.dart                 ← barril de projects/
```

Las clases son ProjectsConsumerRule y RemovalProjectsConsumerRule. **Si el dominio no tiene coordinador**, el uno a uno es su único archivo y va directamente en el contenedor, como barril compuesto: `projects/projects_consumer_rule.dart`. Cuando llega el primer coordinador, el uno a uno pasa al `container/` **sin cambiar de nombre ni de clase**, y aparece el barril normal del contenedor. Quien entra por los barriles de más arriba (`consumers_rules`, `rules_core`, `core`) no nota nada.

### 6.2.5 Barrel files

Los barriles siguen exactamente la misma regla posicional que cualquier otro archivo: su contenedor y todos los que lo contienen, hasta el del primer nivel de core/ o de interface/, escritos tal cual; en interface/, sin los contenedores que agrupan un tipo y quedan por encima (§6.2.1). El de un contenedor del primer nivel termina en core o interface.

**Los barriles de los contenedores fijos no hay que construirlos**: los fija la Base, y están en la tabla del §3.4. Salen de esta misma regla, así que no hay dos formas de nombrar. Esta tabla muestra los que nombra el proyecto, que se construyen con ella:

| Contenedor | Barril | Lógica |
|---|---|---|
| `core/rules/services/tasks/`, con `container/` | `tasks_services_rules.dart` | `tasks → services → rules` |
| `core/rules/consumers/tasks/`, con un solo archivo | `tasks_consumer_rule.dart` | `un solo archivo: es su barril compuesto` |
| `core/uses/services/tasks/`, con `container/` | `tasks_services_uses.dart` | `tasks → services → uses` |
| `core/uses/origins/tasks/`, con un solo archivo | `tasks_origin_use.dart` | `un solo archivo: es su barril compuesto` |
| `interface/layouts/` | `layouts_interface.dart` | `layouts → interface` |
| `interface/layouts/home/pages/` | `pages_home.dart` | `pages → home`: layouts no entra |
| `interface/layouts/home/pages/projects/views/` | `views_projects_home.dart` | `views → projects → home`: pages no entra |
| `interface/screens/home/state/` | `state_home.dart` | `state → home`: screens no entra |
| `interface/shared/components/` | `components_shared.dart` | `components → shared` |

## 6.3 Clases

Las clases usan el formato de capitalización del lenguaje utilizado. El nombre de la clase es siempre la versión capitalizada del nombre del archivo que la contiene, sin la extensión. La correspondencia entre archivo y clase es directa y predecible: mismo orden, mismos segmentos, distinto formato.

### 6.3.1 Patrón

```text
tasks_service_rule.dart    →   clase:  TasksServiceRule   (abstracta)
tasks_service_use.dart     →   clase:  TasksServiceUse
tasks_consumer_rule.dart   →   clase:  TasksConsumerRule
tasks_data_rule.dart       →   clase:  TasksDataRule
trash_policy_rule.dart     →   clase:  TrashPolicyRule
tasks_origin_use.dart      →   clase:  TasksOriginUse
tasks_adapter_use.dart     →   clase:  TasksAdapterUse
```

### 6.3.2 Una clase principal por archivo

- Cada archivo contiene exactamente una clase principal.
- El nombre de esa clase es siempre la versión capitalizada del nombre del archivo. Esto vale para todo lo que nombra el proyecto; los dos archivos de `responses/` y sus clases los nombra la Base, como los contenedores de la forma fija (R1, abajo).
- Clases auxiliares pequeñas (excepciones, tipos de soporte) pueden convivir en el mismo archivo, pero no son la clase principal.

**Una clase auxiliar lleva delante el nombre de su papel** (`Step…`, `Result…`), con el orden del §6.4, **y nunca el sufijo de un elemento de Kitsune** (`…ServiceUse`, `…DataRule`, `…PolicyRule`…). Ese sufijo afirma que la clase **es** ese elemento, y una auxiliar no lo es. Una excepción acaba en `…Exception` donde esa es la convención del lenguaje (§6.5).

**Un service dividido** (§2.3.1) es un service más, y su nombre lleva la cadena entera con lo que hace delante, como cualquier archivo (R39): `fetch_documents_service_use.dart` tiene `FetchDocumentsServiceUse`; su contrato, `FetchDocumentsServiceRule`; y su consumer uno a uno, si lo tiene, `FetchDocumentsConsumerRule`.

**Varios service uses de un mismo rule** (§2.3.1) llevan delante lo que distingue a cada uno, como las variantes de un tipo cerrado: `PrimaryTasksServiceUse` y `BackupTasksServiceUse` implementan los dos `TasksServiceRule`. **Ninguno se queda con el nombre sin nada delante**, `TasksServiceUse`, que es el de un service con una sola implementación. Lo que va delante de un service dividido es lo que hace, y tiene su propio rule; lo que va delante de una implementación es con qué lo hace, y comparte el rule.

**Un tipo cerrado cuenta como una sola clase principal.** Su base y sus variantes (los casos que admite) son un solo tipo, así que **pueden vivir en el mismo archivo aunque todas lleven el sufijo**; también pueden repartirse en el `container/` de su contenedor. **Las variantes de un tipo cerrado llevan delante lo que las distingue**, que es lo más específico: `NotFoundFailuresResponseRule` es uno de los `FailuresResponseRule`, y `_WriteJob`, uno de los `_Job`. El nombre de la base se puede omitir si el resto ya dice de cuál es: `EmptyProjectsHome`, variante de `StateProjectsHome`. **Una variante lleva el sufijo si lo lleva su base**, en su mismo archivo o en otro: también ella es ese elemento. Lo que se puede omitir es el nombre de la base, no el sufijo.

**«Pequeña» se refiere a su papel, no a su tamaño.** Una clase auxiliar **sirve a la principal de su archivo y no se usa fuera de él**; mientras sea así, se queda en ese archivo, aunque sea larga. Si se usa fuera, ya no es auxiliar: es **un miembro** de su elemento, o es **otro elemento**.

**Un miembro solo tiene sentido con su elemento**: es el tipo de uno de sus campos, su estado, o algo que solo él recibe o da. **Se queda en el archivo de su elemento, aunque se use fuera**, y se nombra por su papel, **sin el sufijo**: `StepTasks`, cada paso de los que guarda un `TasksDataRule`.

**Si se usa por su cuenta, es otro elemento**: una operación de un service o de una policy lo recibe o lo devuelve, o lo guarda, lo recibe o lo da otro elemento que no es el suyo. Entonces **lleva el sufijo y va en su archivo**: `StatusTasksDataRule`, en `status_tasks_data_rule.dart`, o las claves de los fallos de un dominio, `KeyTasksDataRule`. Vale para cualquier tipo, no solo para las clases: también para un `enum` o un alias. **Lo que una policy solo lee a través de su elemento es un miembro**, y quien hereda de su elemento no es otro: lo que hereda también es suyo.

**Así que el sufijo lo dice**: lo que lo lleva es el principal de su archivo. **Quitárselo a un elemento para no darle su archivo no cumple**: lo que decide es si se usa por su cuenta, no cómo se llama.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `tasks_service_rule.dart  →  class TasksServiceRule` | `tasks_service_rule.dart  →  class ServiceTasks` |
| `tasks_consumer_rule.dart  →  class TasksConsumerRule` | `tasks_consumer_rule.dart  →  class ConsumerTasks` |
| `tasks_data_rule.dart  →  class TasksDataRule` | `tasks_data_rule.dart  →  class Tasks` |

### 6.3.3 El archivo de la respuesta: un tipo cerrado

**El archivo de la respuesta universal cumple las reglas de arriba; no tiene una regla propia.** Alberga el tipo algebraico completo, y cada clase está ahí por una de ellas:

- **La respuesta es un tipo cerrado**: una respuesta es siempre un éxito o un fallo. Su base, `ResponseRule`, y sus dos variantes, `SuccessResponseRule` y `FailureResponseRule`, cuentan como una sola clase principal y viven juntas. Las variantes llevan delante lo que las distingue.
- **`Unit` es un miembro de la respuesta**: el tipo centinela de una operación sin payload (R20). Solo tiene sentido como lo que lleva una respuesta, así que se queda en su archivo y no lleva el sufijo.

Repartir el tipo en archivos lo partiría en trozos que no tienen sentido por separado.

**Sus nombres los fija la Base** (R1). La respuesta universal es igual en todo proyecto, así que no la nombra el proyecto: la Base fija sus archivos y sus clases, como fija los contenedores de la forma fija.

| Archivo fijo | Qué es | Sus clases |
|---|---|---|
| `core/rules/responses/responses_rules` | El barril compuesto de **responses/**, con la respuesta universal | `ResponseRule`, `SuccessResponseRule`, `FailureResponseRule` y `Unit` |
| `core/rules/responses/failures/failures_responses_rules` | El barril compuesto del dominio **failures/**, con la base de la taxonomía | `FailuresResponseRule` |

Como los demás barriles fijos (§3.4), se fija el nombre y no la extensión, que es la del lenguaje.

**Los archivos se llaman como barriles, y las clases como elementos**: el archivo nombra el contenedor que reúne (`responses/`), y cada clase, uno de sus elementos (una respuesta). Los cinco fallos base, en el `container/` de **failures/**, y los fallos propios que añade el proyecto se nombran con la regla de siempre: `not_found_failures_response_rule.dart` tiene `NotFoundFailuresResponseRule`.

## 6.4 Métodos y funciones

Los métodos y funciones **que devuelven una pieza** siguen la misma regla posicional que archivos y clases: el nombre se construye de específico a general, describiendo primero el elemento más inmediato y añadiendo contexto hacia afuera según sea necesario para ser unívoco.

**El orden de específico a general es obligatorio en las piezas que nombra el proyecto, públicas o privadas**: los archivos, las clases (la principal y las auxiliares), y los métodos y funciones que devuelven una pieza. No hay excepción para lo privado ni para lo que no sale de su archivo: lo privado de hoy puede ser lo público de mañana.

**Una pieza se reconoce con una pregunta: *¿podría vivir en su propio archivo?*** Una cabecera que hoy es un método, `_headerViewModal()`, puede ser mañana una clase en su archivo, y por eso su nombre ya dice qué es y a quién pertenece. El identificador de un proyecto no puede.

**Los datos y las acciones no llevan el orden: se nombran como se dice en el idioma del código.** Son los campos, las constantes y los getters (`ownerId`, `createdAt`, `nameMaxLength`, `isDeleted`), y los métodos y funciones que hacen algo o calculan un valor (`_openSummary`, `fetchByProject`). Cada uno nombra una sola cosa: darle la vuelta (`idOwner`) no dice a quién pertenece ninguna pieza, y solo lo hace más difícil de leer. Lo único que se les pide es que sean claros y unívocos donde se usan.

**Las variables locales y los parámetros** nacen y mueren en el cuerpo de un método o una función y nadie más los nombra (`row`, `result`, `i`): los deciden el lenguaje y el equipo. **Los contenedores no necesitan la regla**: cada uno es un solo segmento, y su ruta ya los ordena.

**El orden es entre los segmentos, no dentro de uno.** El concepto es un solo segmento aunque tenga varias palabras, como ya lo es su contenedor (`language_menu/`, `task_list/`), y por dentro se dice como en el idioma del código: `LanguageMenu`, `TaskList`. Se reconoce porque **dice qué pieza es**. Una palabra que dice **dónde está o de quién es** no forma parte del concepto: es otro segmento, y va detrás. En `_modalHeader`, `modal` es dónde está la cabecera, y por eso es `_headerViewModal`.

**Donde ningún tipo dice qué es la pieza, lo primero es su papel**, y después lo que la distingue: `_textSvg()`, no `_svgText()`.

**Conviene que el concepto no repita a su dueño**: en la vista `Plan`, la fila es `_RowPartViewPlan` mejor que `_PlanRowPartViewPlan`. Es un consejo, no una obligación: el nombre de un contenedor se copia siempre entero (R39).

El límite es uno solo, para no decidir caso por caso: **si lo que se nombra es una pieza, lleva el orden**.

Kitsune no dicta el formato de capitalización para métodos y funciones, eso es responsabilidad del lenguaje o del equipo. Lo que Kitsune define es el orden de construcción del nombre y la cantidad de contexto necesario.

### 6.4.1 La regla posicional aplicada a métodos

El nombre empieza por lo más específico, la pieza que devuelve el método, y añade contexto hacia afuera si es necesario para distinguirlo de otros métodos similares en la misma clase o en el sistema.

> [!NOTE]
>
> Patrón
>
> \[elemento_específico]\_\[contexto]\_\[más_contexto_si_hace_falta]
>
> El primer segmento describe lo más inmediato. Los segmentos siguientes añaden contexto hasta que el nombre sea unívoco.

### 6.4.2 Ejemplos

Una pantalla de login que tiene una sección de formulario y una sección de cabecera:

```text
_formView()          ← solo hay un formulario en esta clase, no necesita más contexto
_headerView()        ← solo hay una cabecera, no necesita más contexto
```

Si la misma pantalla crece y tiene dos secciones, login y registro, cada una con su formulario, y además abre un modal, el nombre dice **dónde está** cada pieza:

```text
_formViewLogin()     ← formulario de la sección de login
_formViewRegister()  ← formulario de la sección de registro
_headerViewMain()    ← cabecera de la zona principal
_headerViewModal()   ← cabecera del modal
```

Lo mismo aplica para clases auxiliares dentro de un archivo:

```text
FormViewLogin        ← clase del formulario de la sección de login (mismo orden)
FormViewRegister     ← clase del formulario de la sección de registro
HeaderViewMain       ← clase de la cabecera de la zona principal
```

### 6.4.3 Cuánto contexto añadir

La misma regla de unicidad que aplica a archivos aplica a métodos: se añaden segmentos hasta que el nombre identifique sin ambigüedad su propósito dentro de la clase. Si el método es el único de su tipo en la clase, un segmento es suficiente. Si hay varios del mismo tipo, se añade el contexto que los diferencia.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `_formView()  (único formulario en la clase)` | `_viewForm()  (orden invertido)` |
| `_formViewLogin()  (hay más de un formulario)` | `_loginForm()  (el contexto va antes)` |
| `_headerViewModal()  (cabecera de un modal)` | `_modalHeader()  (orden invertido)` |
| `_languageMenuView()  (el concepto tiene dos palabras)` | `_menuViewLanguage()  (parte el concepto en dos)` |

## 6.5 Lo que Kitsune no nombra

**Kitsune ordena lo que el desarrollador nombra por sí mismo. Lo que viene de la tecnología se respeta tal como es.** Un proyecto se apoya en un lenguaje, un framework, unos paquetes y unas fuentes de datos que ya tienen sus nombres, y sus convenciones las conoce quien trabaja con ellos en cualquier parte. Cambiarlas no protege nada y confunde a quien llega.

Quedan fuera del orden:

- **Lo que genera una herramienta**: los archivos generados y todo lo que declaran.
- **Lo que una herramienta exige, o usa para crear otros nombres**: un método que el framework pide sobrescribir, o la clase con la que un paquete de base de datos crea la tabla y el tipo de sus filas.
- **Lo que nombra la fuente de datos**: las columnas de una tabla o las claves de la respuesta de una API.
- **La forma que la tecnología fija por convención**, aunque el compilador admita otra, como `…Exception` en las excepciones de muchos lenguajes.

**Los nombres de la fuente llegan como mucho hasta el origin**, que guarda el dato tal como vino (R23). El adapter los traduce (R24), y desde el data rule los nombres son del proyecto: si una API responde `usr_nm`, ese nombre puede estar en infra/ y en el origin, y el data rule dice `name`.

**Cuatro límites**, para que esto no sirva de excusa a cualquier nombre:

- **La convención es de la tecnología, no de un equipo.** Está en su documentación oficial, en su linter o en lo que generan sus herramientas. **Si es del lenguaje o del framework, también cuenta cómo nombran siempre las clases de una familia suya**; la costumbre de un paquete que nadie ha escrito, no. Las que Kitsune conoce las reúne el último capítulo del tutorial de cada tecnología, como [Flutter y Dart](../tutorials/flutter/kitsune-task-flow/11-flutter-and-dart.md) y [Jaspr y Dart](../tutorials/jaspr/kitsune-task-board/08-jaspr-and-dart.md), y las de un paquete que añade un proyecto las apunta el proyecto.
- **La convención fija la forma de una familia concreta**, como las excepciones o el estado de una pieza. **Un consejo general de estilo** sobre el orden de las palabras de un nombre no lo es, aunque esté en la documentación oficial: ese orden es justo lo que decide el §6.4.
- **Usar algo de una tecnología no le da su nombre a lo tuyo.** Un valor que guardas para pasárselo a una pieza del framework lo nombras tú: no tiene que llamarse como el parámetro que lo recibe. La convención solo se respeta cuando **lo que creas es de una familia suya**.
- **Se respeta solo la parte que fija la convención.** El resto lo nombra el proyecto, y lleva el orden. Si un framework pide que el estado de una pieza se llame como ella y acabe en `State`, el de `SearchViewHome` es `SearchViewHomeState`: `State` lo pone el framework, y `SearchViewHome`, Kitsune.

> [!NOTE]
>
> **La regla unificadora de Kitsune**
>
> Contenedores: formato del lenguaje, uno solo para todos, sustantivos.
>
> Archivos: formato del lenguaje, específico → general, cada contenedor hasta el primer nivel de core/ o de interface/ (en interface/, los que agrupan un tipo, solo como el tipo del elemento), sin saltarse ninguno; en singular el que agrupa un tipo de elementos.
>
> Clases: formato del lenguaje, mismo orden específico → general.
>
> Métodos/funciones que devuelven una pieza: formato del lenguaje, mismo orden específico → general, también los privados.
>
> Datos y acciones (campos, constantes, y los demás métodos y funciones): como se dicen en el idioma del código.
>
> Variables locales y parámetros: fuera del alcance de Kitsune, los nombran el lenguaje y el equipo.
>
> Lo que nombra la tecnología o la fuente de datos: se respeta tal como es.
