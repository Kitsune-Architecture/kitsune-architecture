# Changelog

**Español** · [English](#english)

Los cambios de **la especificación** de Kitsune Architecture, por versión. Cada cambio, con su
porqué y lo que pide a un proyecto, está en su guía de migración; aquí solo se enumeran.
Kitsune para pantallas, Kitsune con agentes y los tutoriales de cada tecnología tienen su propia versión, y ellos y
los ejemplos declaran para qué versión de la especificación están escritos (`versions.yaml`).

## 3.0

Guías: [de la 2.0 a la 3.0](site/content/es/migration/v2.0-to-v3.0.md) y
[de la 1.0 directamente a la 3.0](site/content/es/migration/v1.0-to-v3.0.md). La idea: la
Base fija lo que tiene que ser igual en todo proyecto y lo que se puede comprobar sin conocer la
tecnología, y la forma de `interface/` es del proyecto, escrita en su `kitsune.json`. `core/` casi
no cambia. Algunas reglas cambian de contenido sin cambiar de número, sobre todo las de los
contenedores (R1 a R11).

- **Cambiado**: dos tipos de contenedor, el contenedor con nombre y `container/`, en lugar de seis;
  capa, estructura y dominio son palabras para el papel de un contenedor, y sub-capa desaparece. La
  **forma fija** sustituye a la jerarquía, con los nombres de sus barriles, y en `core/` y `configs/`
  de cada estructura cuelgan sus dominios (§3.2, §3.4, R1–R7).
- **Cambiado**: `interface/` se organiza como el proyecto necesite, y su forma se escribe en **el
  mapa de `kitsune.json`**, que todo proyecto tiene, con su esquema publicado; las pruebas la
  comprueban contra él (R3, §4.4, §8.5). Un solo `injections/`, a nivel global; `shared/` y `logic/`
  dejan de ser fijos (R1, R14, R34, R35).
- **Cambiado**: los nombres llevan cada contenedor hasta el del primer nivel de `core/` o de
  `interface/`; en `interface/`, un contenedor que agrupa un tipo de elementos entra como el tipo, y
  dos contenedores del primer nivel no tienen hijos con el mismo nombre (R11, R39, R53, §6.2.1). Los
  barriles de `infra/` dicen `infra`, no `infras` (§4.3.4). En `interface/`, una pieza de un elemento no
  lleva su tipo: `theme_button_shared` (R39, §6.2.4).
- **Cambiado**: todo lo que sale de `infra/` hacia la respuesta pasa por un adapter, aunque sea un
  solo valor (§5.4, R24).
- **Cambiado**: solo `infra/` toca un recurso externo (R51), y un elemento de `infra/` puede usar otro
  para su propio recurso (R16).
- **Cambiado**: un service hace una tarea o varias de su dominio; dividirlo es crear otro service,
  con su contrato; un service rule puede tener varios service uses; y un service use no recibe nada al
  crearse (§2.3.1, R33, R52).
- **Cambiado**: el shared kernel es una declaración, no una carpeta, y solo comparte datos y reglas
  puras (§5.10, R50).
- **Cambiado**: lo que se protege es `rules/`; cada paquete de fuera va en la capa de su trabajo, y el
  proyecto la declara; lo que trae un archivo generado cuenta para quien lo importa. `configs/` lee el
  entorno con que arranca el sistema, nunca un archivo ni la red (§4.5, R31, §4.2).
- **Cambiado**: el archivo de la raíz es el archivo de arranque, y nada lo importa (§4.1, R54).
- **Cambiado**: Kitsune se aplica en la carpeta del código del proyecto; lo de fuera, pruebas
  incluidas, no lo controla, y los tests ya no siguen la regla del barrel. Un paquete es una
  dependencia, un proyecto aparte (§4.1, §8.1, §8.2).
- **Cambiado**: un fallo no lleva frases para personas: clave opcional y mensaje técnico; y un fallo
  propio refina uno de los cinco tipos base y vive en la taxonomía (§5.3.1, §4.3.2, R30).
- **Añadido**: las policy rules en `core/rules/policies/` (R41–R43).
- **Añadido**: el consumer coordinador, para un caso de uso que necesita varios services, y lo que va
  entre dominios: la tabla, el comprobante, el modelo de lectura y el efecto no atómico (§2.3.2,
  §5.8.1, R44–R49).
- **Añadido**: qué hace un coordinador cuando un paso falla (§5.8.2, R49), y `andThen` y `map` en la
  respuesta universal, para que la lleve sin construirla (§5.2.7, R29).
- **Añadido**: las pruebas de arquitectura, que comprueban todas las reglas que se ven en el código, y
  las listas de `kitsune.json` que el proyecto declara para ellas, con su lista de excepciones (§8.4).
- **Añadido**: los casos abiertos. Lo que ninguna regla cubre lo resuelve el proyecto y lo declara en
  `openCases` de su `kitsune.json`; las pruebas recuerdan enviarlo a Kitsune, y no fallan por ello
  (§1.4.1, §8.4, §8.5).
- **Aclarado**: por qué barril se entra: el del contenedor más alto que contiene lo importado y no
  contiene a quien importa (§3.3.3, R8).
- **Aclarado**: el formato de los nombres lo pone el lenguaje; Kitsune fija los segmentos y su orden,
  y lo que nombra la tecnología o la fuente de datos se respeta (§6). Una clase principal por archivo,
  y las clases auxiliares (§6.3).
- **Aclarado**: qué tiene un data rule y qué no, también que no lleva de dónde se leyó (R22); qué hace
  un barril compuesto (R10); lo que el adapter no puede convertir (§5.4.1); la operación puntual
  inmediata (§5.6); las dos fronteras (§4.5); el presenter, pieza del backend (§4.4.6, R37); buscar en
  las palabras que escribe la interfaz (§5.3.2); y cómo cambia la Base (§1.4).
- **Corregido**: un dominio anidado se nombra de dentro hacia fuera, `tasks_projects_service_rule`
  (§6.2.3); el archivo único de un contenedor es su barril compuesto (R4, R10); el nombre de un barril
  lleva siempre la cadena completa (R11); y R19, el ejemplo del adapter del §5.2, la entrada
  `FailureResponseRule<T>` del glosario, la validación de negocio
  y el logging de petición del §7.6 (interface/ lo pide por un consumer).
- **Publicación**: la fuente pasa de `.docx` a Markdown, con un sitio. Se publican **Kitsune para
  pantallas 1.0**, la forma recomendada para una interfaz con pantallas, sin framework, lenguaje ni
  paquetes; dos tutoriales que la aplican paso a paso, `kitsune_task_flow` en Flutter y
  `kitsune_task_board` en Jaspr; **Kitsune con agentes 0.1, en alfa**, con un solo agente para
  cualquier tecnología, solo en texto, y sus *skills*; y la herramienta que comprueba la Base en Dart,
  `kitsune_check_dart`. La 1.0 se conserva también en Markdown, solo en español, tal como se escribió.

## 2.1 (no publicada)

Se desarrolló después de la 2.0 y no llegó a publicarse: la 3.0 ocupa su lugar. No tiene páginas,
etiqueta ni guía de migración. De la 2.0 se pasa directamente a la 3.0.

## 2.0

Rompe proyectos 1.x. Un proyecto 1.x va directamente a la 3.0, con su guía:
[de la 1.0 a la 3.0](site/content/es/migration/v1.0-to-v3.0.md).

- **Cambiado**: `core/rules/response/` pasa a `responses/`, en plural.
- **Añadido**: los fallos tipados, con su taxonomía en `responses/failures/`.
- **Cambiado**: todo contenedor tiene barril, salvo el Genérico; antes, solo si tenía varios hijos.
- **Cambiado**: los barriles de `infra/` en plural y el nombre con la cadena completa.
- **Añadido**: `Unit`, para las operaciones sin dato.
- **Cambiado**: una respuesta se consume solo con `.resolve(onSuccess:, onFailure:)`.
- **Cambiado**: singular y plural de los Dominios, unificados (`note/` pasa a `notes/`).
- **Añadido**: la frontera de error, origin y adapter, presenters, `shared/logic/`, tiempo real,
  atomicidad y referencia por identificador.

## 1.0

La primera versión publicada.

> Hasta la 2.0, este repositorio guardaba también el generador de código y los ejemplos de la
> versión 1, con sus propias entradas en este archivo. Su historia sigue en git, en la etiqueta
> `spec-v2.0`.

---

## English

The changes to **the specification** of Kitsune Architecture, by version. Each change, with its
reason and what it asks of a project, is in its migration guide; here they are only listed.
Kitsune for screens, Kitsune with agents and the tutorials of each technology have their own version, and they and
the examples say which version of the specification they are written for (`versions.yaml`).

### 3.0

Guides: [from 2.0 to 3.0](site/content/en/migration/v2.0-to-v3.0.md) and
[from 1.0 directly to 3.0](site/content/en/migration/v1.0-to-v3.0.md). The idea: the Base fixes what
has to be the same in every project and what can be checked without knowing the technology, and the
form of `interface/` is the project's, written in its `kitsune.json`. `core/` hardly changes. Some
rules change their content without changing their number, above all those of the containers (R1 to
R11).

- **Changed**: two types of container, the named container and `container/`, instead of six; layer,
  structure and domain are words for the role of a container, and sub-layer goes away. The **fixed
  form** takes the place of the hierarchy, with the names of its barrels, and in `core/` and
  `configs/` the domains hang from each structure (§3.2, §3.4, R1–R7).
- **Changed**: `interface/` is organized as the project needs, and its form is written in **the map of
  `kitsune.json`**, which every project has, with its published schema; the tests check it against the
  map (R3, §4.4, §8.5). A single `injections/`, at the global level; `shared/` and `logic/` are no
  longer fixed (R1, R14, R34, R35).
- **Changed**: names carry every container up to the first-level one of `core/` or `interface/`; in
  `interface/`, a container that groups a type of element goes in as the type, and two first-level
  containers have no children with the same name (R11, R39, R53, §6.2.1). The barrels of `infra/` say
  `infra`, not `infras` (§4.3.4). In `interface/`, a piece of an element does not carry its type:
  `theme_button_shared` (R39, §6.2.4).
- **Changed**: everything that comes out of `infra/` toward the response passes through an adapter,
  even a single value (§5.4, R24).
- **Changed**: only `infra/` touches an external resource (R51), and an element of `infra/` can use
  another one for its own resource (R16).
- **Changed**: a service does one task or several of its domain; splitting it is creating another
  service, with its contract; a service rule can have several service uses; and a service use receives
  nothing when it is created (§2.3.1, R33, R52).
- **Changed**: the shared kernel is a declaration, not a folder, and it only shares data and pure rules
  (§5.10, R50).
- **Changed**: what is protected is `rules/`; each outside package goes in the layer of its work, and
  the project declares it; what a generated file brings counts for whoever imports it. `configs/` reads
  the environment the system starts with, never a file or the network (§4.5, R31, §4.2).
- **Changed**: the file at the root is the startup file, and nothing imports it (§4.1, R54).
- **Changed**: Kitsune applies in the project's code folder; it does not control what is outside, tests
  included, and the tests no longer follow the barrel rule. A package is a dependency, a project of its
  own (§4.1, §8.1, §8.2).
- **Changed**: a failure carries no sentences for people: an optional key and a technical message; and a
  failure of its own refines one of the five base types and lives in the taxonomy (§5.3.1, §4.3.2, R30).
- **Added**: policy rules in `core/rules/policies/` (R41–R43).
- **Added**: the coordinating consumer, for a use case that needs several services, and what goes between
  domains: the table, the receipt, the read model and the non-atomic side effect (§2.3.2, §5.8.1,
  R44–R49).
- **Added**: what a coordinator does when a step fails (§5.8.2, R49), and `andThen` and `map` in the
  universal response, so that it carries it without building it (§5.2.7, R29).
- **Added**: architecture tests, which check every rule that can be seen in the code, and the lists of
  `kitsune.json` the project declares for them, with its list of exceptions (§8.4).
- **Added**: open cases. What no rule covers is solved by the project, which declares it in `openCases`
  of its `kitsune.json`; the tests remind it to send the case to Kitsune, and do not fail because of it
  (§1.4.1, §8.4, §8.5).
- **Clarified**: which barrel to go in by: the one of the highest container that holds what is imported
  and does not hold the importer (§3.3.3, R8).
- **Clarified**: the format of names is the language's; Kitsune sets the segments and their order, and
  what the technology or the data source names is respected (§6). One main class per file, and auxiliary
  classes (§6.3).
- **Clarified**: what a data rule has and what it does not, also that it does not carry where it was read
  from (R22); what a composite barrel does (R10); what the adapter cannot convert (§5.4.1); the
  immediate one-off operation (§5.6); the two borders (§4.5); the presenter, a backend piece (§4.4.6,
  R37); searching in the words the interface writes (§5.3.2); and how the Base changes (§1.4).
- **Fixed**: a nested domain is named from the inside out, `tasks_projects_service_rule` (§6.2.3); the
  single file of a container is its composite barrel (R4, R10); the name of a barrel always carries the
  full chain (R11); and R19, the example of the adapter in §5.2, the `FailureResponseRule<T>` entry of
  the glossary, the business validation and the request logging of §7.6 (interface/ asks for it through
  a consumer).
- **Publishing**: the source moves from `.docx` to Markdown, in Spanish and English, with a site. These
  are published: **Kitsune for screens 1.0**, the recommended form for an interface with screens, with
  no framework, language or packages; two tutorials that apply it step by step, `kitsune_task_flow` in
  Flutter and `kitsune_task_board` in Jaspr; **Kitsune with agents 0.1, in alpha**, with a single agent
  for any technology, only text, and its *skills*; and the tool that checks the Base in Dart,
  `kitsune_check_dart`. Version 1.0 is also kept in Markdown, in Spanish only, as it was written.

### 2.1 (not released)

It was developed after 2.0 and never released: 3.0 takes its place. It has no pages, tag or migration
guide. From 2.0, a project goes directly to 3.0.

### 2.0

It breaks 1.x projects. A 1.x project goes directly to 3.0, with its guide:
[from 1.0 to 3.0](site/content/en/migration/v1.0-to-v3.0.md).

- **Changed**: `core/rules/response/` becomes `responses/`, plural.
- **Added**: typed failures, with their taxonomy in `responses/failures/`.
- **Changed**: every container has a barrel, except the Generic one; before, only with several
  children.
- **Changed**: `infra/` barrels in plural, and the name with the full chain.
- **Added**: `Unit`, for operations with no payload.
- **Changed**: a response is consumed only with `.resolve(onSuccess:, onFailure:)`.
- **Changed**: singular and plural of Domains, unified (`note/` becomes `notes/`).
- **Added**: the error boundary, origin and adapter, presenters, `shared/logic/`, real time,
  atomicity, and reference by identifier.

### 1.0

The first published version.

> Until 2.0, this repository also held the code generator and the examples of version 1, with
> their own entries in this file. Their history stays in git, at the tag `spec-v2.0`.
