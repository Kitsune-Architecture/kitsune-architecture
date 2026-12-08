---
title: "6. Convenciones de Nomenclatura"
---
# 6. Convenciones de Nomenclatura

Kitsune define reglas de nomenclatura precisas para cada tipo de elemento del sistema. Estas reglas no son sugerencias de estilo, son parte de la arquitectura. Un nombre incorrecto rompe la predictibilidad del sistema y puede producir conflictos en los barrel files.

Las convenciones son agnósticas a la tecnología y al lenguaje. Se aplican igual independientemente del framework, la plataforma o el lenguaje de programación utilizado. Se dividen en tres áreas: carpetas, archivos y clases. Los barrel files son archivos y siguen exactamente las mismas reglas que cualquier otro archivo del sistema.

## 6.1 Carpetas

Todas las carpetas del sistema son contenedores. Su nombre siempre usa snake_case en minúsculas sin mayúsculas, sin guiones, sin espacios.

- snake_case en minúsculas para todas las carpetas sin excepción.
- El nombre refleja el propósito del contenedor, no su implementación técnica.
- Los nombres son siempre sustantivos o sustantivos compuestos, nunca verbos.
- El contenedor genérico siempre se llama container/  sin variaciones.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `tasks/` | `Tasks/  o  TASKS/` |
| `taskde_tails/` | `taskDetails/  o  task-details/` |
| `secret_questions/` | `secretQuestions/  o  SecretQuestions/` |
| `container/` | `containers/  o  cont/  o  generic/` |

Los contenedores de Capa, Sub-capa y Estructura son predefinidos por Kitsune, sus nombres son fijos y no se modifican. Solo los contenedores de Dominio y Nombre son definidos libremente por el equipo del proyecto, con nombres funcionales, nunca técnicos.

## 6.2 Archivos

Todos los archivos del sistema de código y barrel files usan la misma convención de nomenclatura: snake_case construido por posición jerárquica, ordenado de específico a general.

### La regla de posición: de específico a general

El nombre de un archivo se construye leyendo la jerarquía desde donde está el archivo hacia afuera. El primer segmento del nombre es el contenedor más inmediato, el más específico, y los segmentos siguientes son los contenedores padre, en orden ascendente.

Cada segmento toma el nombre exacto de su carpeta correspondiente, respetando singular y plural tal como está definido. La cantidad de niveles no se decide caso por caso: el nombre incluye siempre la cadena completa de dominios hasta la estructura.

> [!NOTE]
>
> Patrón de construcción
>
> \[contenedor_inmediato]\_\[padre]\_\[abuelo].dart
>
> Se construye desde el archivo hacia afuera. Cada segmento es el nombre exacto de la carpeta contenedora.

### Ejemplos de construcción por posición

El siguiente árbol muestra cómo se deriva el nombre de cada archivo a partir de su posición en la jerarquía:

```text
core/
└── rules/                                    ← Sub-capa
    ├── services/                             ← Estructura
    │   ├── tasks/                            ← Dominio
    │   │   ├── tasks_service_rule.dart       ← tasks → service → rule
    │   │   └── tasks_services_rules.dart     ← barrel del Dominio
    │   └── services_rules.dart               ← barrel de la Estructura
    └── rules_core.dart                       ← barrel de la Sub-capa
```

```text
core/
└── uses/                                              ← Sub-capa
    ├── services/                                      ← Estructura
    │   ├── tasks/                                     ← Dominio
    │   │   ├── reader/                                ← Nombre
    │   │   │   ├── reader_tasks_service_use.dart      ← reader → tasks → service → use
    │   │   │   └── reader_tasks_services_uses.dart    ← barrel del Nombre
    │   │   ├── writer/                                ← Nombre
    │   │   │   ├── writer_tasks_service_use.dart      ← writer → tasks → service → use
    │   │   │   └── writer_tasks_services_uses.dart    ← barrel del Nombre
    │   │   └── tasks_services_uses.dart               ← barrel del Dominio
    │   └── services_uses.dart                         ← barrel de la Estructura
    └── uses_core.dart                                 ← barrel de la Sub-capa
```

Obsérvese que reader_tasks_service_use.dart y writer_tasks_service_use.dart son ambos unívocamente identificables solo con su nombre, sin necesidad de conocer su ruta completa.

### Cuántos niveles incluir

El nombre de un archivo es una función pura de su posición: incluye siempre todos los ancestros de dominio hasta la estructura, exista o no otro contenedor con el mismo nombre en otra parte del proyecto. No se cuentan niveles hasta lograr unicidad.

- Se parte del contenedor inmediato (el padre de container/) y se añaden todos los contenedores de Dominio hacia afuera, hasta llegar a la Estructura.
- Los segmentos de Estructura y Sub-capa cierran el nombre y determinan el tipo de elemento.
- El nombre no depende de qué otros archivos existan: es idéntico el primer día del proyecto y el último.
- Agregar en otra parte un dominio con el mismo nombre no obliga a renombrar ningún archivo existente.

Un dominio no anidado produce el nombre más corto natural: services/tasks/ da tasks_service_rule. Un dominio anidado incluye siempre su cadena: services/projects/tasks/ da projects_tasks_service_rule, exista o no otro tasks en el proyecto. Como cada archivo ya lleva su cadena completa desde el primer día, la aparición de un homónimo en otra rama no provoca renombrados.

> [!NOTE]
>
> **Regla determinista de nomenclatura**
>
> El nombre de un archivo es función pura de su posición en la jerarquía.
>
> Se construye de específico a general con la cadena completa de dominios
>
> hasta la estructura, sin depender del estado global del proyecto.
>
> Ventajas: es predecible desde el primer commit, no genera renombrados al crecer,
>
> sigue siendo unívoco en todo el sistema y un linter puede validarlo mirando
>
> únicamente la ruta del archivo, sin escanear el repositorio completo.

### Cuando un Dominio alberga varios elementos

La cadena de dominios identifica el contenedor donde vive el archivo, no al archivo en sí. Mientras un Dominio contiene un único elemento, ambas cosas coinciden, y el nombre del archivo es simplemente la cadena de dominios seguida de los segmentos de Estructura y Sub-capa.

Cuando un Dominio alberga varios elementos la cadena deja de bastar, porque todos los archivos compartirían el mismo nombre. En ese caso cada archivo **antepone su propio nombre de elemento** a la cadena, manteniendo siempre el orden de específico a general.

Este mecanismo no es una excepción a la regla posicional: es el mismo que ya se aplica a cualquier archivo que convive con otros dentro de un Genérico.

```text
core/rules/data/installation/
├── container/                                    ← Genérico
│   ├── history_installation_data_rule.dart
│   ├── queue_item_installation_data_rule.dart
│   └── stats_installation_data_rule.dart
└── installation_data_rules.dart                  ← barrel del Dominio
```

Las clases siguen la misma construcción: HistoryInstallationDataRule, QueueItemInstallationDataRule y StatsInstallationDataRule. El barrel del Dominio no cambia, porque sigue nombrando al contenedor y no a un elemento concreto.

### Barrel files

Los barrel files siguen exactamente la misma regla posicional que cualquier otro archivo. El barrel de un contenedor se nombra igual que los archivos que viven dentro de él porque describe la misma posición en la jerarquía.

| Contenedor | Barrel file | Lógica |
|---|---|---|
| `core/` | `core.dart` | `1 nivel, único por definición` |
| `core/rules/` | `rules_core.dart` | `1 nivel, único por definición` |
| `core/uses/` | `uses_core.dart` | `1 nivel, único por definición` |
| `core/infra/` | `infra_core.dart` | `infra → core` |
| `core/rules/services/` | `services_rules.dart` | `services → rules` |
| `core/rules/consumers/` | `consumers_rules.dart` | `consumers → rules` |
| `core/rules/data/` | `data_rules.dart` | `data → rules` |
| `core/rules/policies/` | `policies_rules.dart` | `policies → rules` |
| `core/rules/responses/` | `responses_rules.dart` | `responses → rules` |
| `core/uses/services/` | `services_uses.dart` | `services → uses` |
| `core/uses/origins/` | `origins_uses.dart` | `origins → uses` |
| `core/uses/adapters/` | `adapters_uses.dart` | `adapters → uses` |
| `core/rules/services/tasks/` | `tasks_services_rules.dart` | `tasks → services → rules` |
| `core/rules/consumers/tasks/` | `tasks_consumer_rule.dart` | `un solo archivo: es su barril compuesto` |
| `core/uses/services/tasks/` | `tasks_services_uses.dart` | `tasks → services → uses` |
| `core/uses/origins/tasks/` | `tasks_origin_use.dart` | `un solo archivo: es su barril compuesto` |
| `interface/` | `interface.dart` | `1 nivel, único por definición` |
| `interface/shared/` | `shared_interface.dart` | `1 nivel, único por definición` |
| `interface/shared/injections/` | `injections_shared.dart` | `injections → shared` |

## 6.3 Clases

Las clases usan el formato de capitalización del lenguaje utilizado. El nombre de la clase es siempre la versión capitalizada del nombre del archivo que la contiene, sin la extensión. La correspondencia entre archivo y clase es directa y predecible: mismo orden, mismos segmentos, distinto formato.

### Patrón

```text
tasks_service_rule.dart    →   clase:  TasksServiceRule   (abstracta)
tasks_service_use.dart     →   clase:  TasksServiceUse
tasks_consumer_rule.dart   →   clase:  TasksConsumerRule
tasks_data_rule.dart       →   clase:  TasksDataRule
trash_policy_rule.dart     →   clase:  TrashPolicyRule
tasks_origin_use.dart      →   clase:  TasksOriginUse
tasks_adapter_use.dart     →   clase:  TasksAdapterUse
```

### Una clase principal por archivo

- Cada archivo contiene exactamente una clase principal.
- El nombre de esa clase es siempre la versión capitalizada del nombre del archivo.
- Clases auxiliares pequeñas (excepciones, tipos de soporte) pueden convivir en el mismo archivo, pero no son la clase principal.

**Una clase auxiliar lleva el nombre de su papel** (`…Exception`, `…Step`, `…Result`), **nunca el sufijo de un elemento de Kitsune** (`…ServiceUse`, `…DataRule`, `…PolicyRule`…). Ese sufijo afirma que la clase **es** ese elemento, y una auxiliar no lo es.

**«Pequeña» se refiere a su papel, no a su tamaño.** Una clase auxiliar **sirve a la principal de su archivo y no se usa fuera de él**; mientras sea así, se queda en ese archivo, aunque sea larga. Si se usa fuera, ya no es auxiliar.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `tasks_service_rule.dart  →  class TasksServiceRule` | `tasks_service_rule.dart  →  class ServiceTasks` |
| `tasks_consumer_rule.dart  →  class TasksConsumerRule` | `tasks_consumer_rule.dart  →  class ConsumerTasks` |
| `tasks_data_rule.dart  →  class TasksDataRule` | `tasks_data_rule.dart  →  class Tasks` |

### Excepción: tipo algebraico de respuesta

El único caso donde un archivo contiene múltiples clases principales es el archivo de respuesta del sistema, que por diseño alberga el tipo algebraico completo: la clase abstracta base, la clase de éxito, la clase de fallo y el tipo centinela sin payload. Esto es una excepción estructural única, no un patrón a replicar.

## 6.4 Métodos y funciones

Los métodos y funciones siguen la misma regla posicional que archivos y clases: el nombre se construye de específico a general, describiendo primero la acción o elemento más inmediato y añadiendo contexto hacia afuera según sea necesario para ser unívoco.

Kitsune no dicta el formato de capitalización para métodos y funciones, eso es responsabilidad del lenguaje o del equipo. Lo que Kitsune define es el orden de construcción del nombre y la cantidad de contexto necesario.

### La regla posicional aplicada a métodos

El nombre empieza por lo más específico lo que hace el método y añade contexto hacia afuera si es necesario para distinguirlo de otros métodos similares en la misma clase o en el sistema.

> [!NOTE]
>
> Patrón
>
> \[acción_o_elemento_específico]\_\[contexto]\_\[más_contexto_si_hace_falta]
>
> El primer segmento describe lo más inmediato. Los segmentos siguientes añaden contexto hasta que el nombre sea unívoco.

### Ejemplos

Una pantalla de login que tiene una sección de formulario y una sección de cabecera:

```text
_formView()          ← solo hay un formulario en esta clase, no necesita más contexto
_headerView()        ← solo hay una cabecera, no necesita más contexto
```

Si la misma pantalla crece y tiene múltiples formularios o secciones que necesitan distinguirse:

```text
_formViewLogin()     ← formulario específico del login
_formViewRegister()  ← formulario específico del registro
_headerViewMain()    ← cabecera principal
_headerViewModal()   ← cabecera del modal
```

Lo mismo aplica para clases auxiliares dentro de un archivo:

```text
FormViewLogin        ← clase del formulario de login (mismo orden)
FormViewRegister     ← clase del formulario de registro
HeaderViewMain       ← clase de la cabecera principal
```

### Cuánto contexto añadir

La misma regla de unicidad que aplica a archivos aplica a métodos: se añaden segmentos hasta que el nombre identifique sin ambigüedad su propósito dentro de la clase. Si el método es el único de su tipo en la clase, un segmento es suficiente. Si hay varios del mismo tipo, se añade el contexto que los diferencia.

| ✓  Correcto | ✗  Incorrecto |
|---|---|
| `_formView()  (único formulario en la clase)` | `_viewForm()  (orden invertido)` |
| `_formViewLogin()  (hay más de un formulario)` | `_loginForm()  (el contexto va antes)` |
| `_headerViewModal()  (cabecera de un modal)` | `_modalHeader()  (orden invertido)` |

> [!NOTE]
>
> **La regla unificadora de Kitsune**
>
> Carpetas: snake_case, sustantivos, sin mayúsculas ni guiones.
>
> Archivos: snake_case, específico → general, nombre exacto de cada carpeta,tantos niveles como hagan falta para ser unívoco en el proyecto.
>
> Clases: formato del lenguaje, mismo orden específico → general.
>
> Métodos/funciones:  formato del lenguaje, mismo orden específico → general.
>
> Variables: fuera del alcance de CMI, las define el lenguaje y el equipo.
