---
title: "3. Contenedores: El concepto central"
---
# 3. Contenedores: El concepto central

En Kitsune, un contenedor es cualquier carpeta de la carpeta del código (§4.1). Todo elemento del sistema, desde una capa hasta el último archivo, vive dentro de un contenedor.

**Hay dos tipos de contenedor: el contenedor con nombre y el genérico, `container/`.** No hay más. Lo que sí está fijo en todo proyecto (las capas, los tres contenedores de **core/**, sus estructuras, el contenedor **injections/** de **interface/**) lo dice **la forma fija de Kitsune** (§3.4), por el nombre y el sitio de cada contenedor, no por un tipo que haya que recordar.

## 3.1 Por qué todo es un contenedor

La decisión de tratar todo como un contenedor no es cosmética: tiene consecuencias prácticas.

Primero, elimina la ambigüedad. En arquitecturas tradicionales, existe una distinción entre 'módulos', 'capas', 'paquetes', 'dominios' y 'carpetas de utilidades', y cada uno tiene reglas implícitas distintas, difíciles de comunicar y de mantener. En Kitsune todos los contenedores siguen las mismas reglas: tienen su barril, se entra por él, y su nombre entra en el de todo lo que contienen. La única distinción es la del genérico, que termina la organización.

Segundo, hace la arquitectura escalable conceptualmente. No importa si el sistema tiene 5 dominios o 500, ni cómo se organice su interfaz: las mismas reglas aplican a cada contenedor. No hay categorías nuevas que aprender cuando el sistema crece.

Tercero, permite que las herramientas y las revisiones de código validen la arquitectura de forma objetiva y **sin preguntarle al proyecto cómo se organiza**: que todo contenedor con nombre tenga su barril, que `container/` sea el último nivel, que cada import entre por el barril que le toca, que cada nombre lleve su cadena completa y que la forma fija esté entera.

## 3.2 Los dos tipos de contenedor

### 3.2.1 Contenedor con nombre

El nivel que organiza. El contenedor con nombre agrupa lo que vive dentro de él bajo un nombre que dice qué es: una capa, una estructura, un dominio, una pantalla o una ruta. Lo expone por su barril, y su nombre pasa a todo lo que contiene. Es la pieza con la que se construye el árbol entero: cada nivel es un contenedor con nombre, salvo el último, cuando hace falta, que es un `container/`.

Es toda carpeta que no es `container/`.

- **Su nombre lo elige el proyecto.** Solo los contenedores de la forma fija (§3.4) vienen con el nombre que fija Kitsune.
- **Siempre tiene barril propio** (§3.3), sin depender de cuántos hijos tenga.
- **Puede anidar más contenedores con nombre**, tantos niveles como haga falta. Todos son iguales: una carpeta con su barril.
- **Sus archivos propios** (R4): **uno solo** real va directamente en él, y es su barril compuesto; **dos o más** van en su `container/`, con el barril al lado. Los archivos generados son invisibles y no cuentan.
- **El último nivel es `container/`**: cierra la organización, no tiene barril propio y sus archivos salen por el barril del contenedor que lo contiene.
- **Su nombre entra en el nombre de todo lo que vive dentro** (§6.2).

### 3.2.2 Contenedor genérico

El nivel terminal. El contenedor genérico indica que la organización termina en ese punto: los archivos que viven dentro de él no se subdividen más. Es una decisión estructural explícita, no una carpeta de conveniencia.

Siempre se llama `container/`.

- **No tiene barril propio**: sus elementos se exponen a través del barril del contenedor que lo contiene.
- **Solo se crea cuando hay dos o más archivos reales que agrupar.** Con uno solo no hay `container/` ni barril aparte: ese archivo es el barril compuesto del contenedor con nombre (§3.3).
- **Los archivos generados son invisibles** (por ejemplo, en Dart, `.g.dart` o `.freezed.dart`): no cuentan para esta decisión.
- **No se subdivide** bajo ninguna circunstancia, y **no entra en ningún nombre** (§6.2).
- **No vive en la forma fija** (R6): ni directamente en **configs/**, **core/**, **interface/**, **rules/**, **uses/** ni **infra/**, ni donde se piden dominios (R2).

> [!WARNING]
>
> **Regla crítica del contenedor genérico**
>
> container/ no tiene barril propio.
>
> Sus archivos se importan desde el barril del contenedor que lo contiene.
>
> Solo existe cuando hay más de un archivo real. Los archivos generados son invisibles.

### 3.2.3 Tres palabras para el papel de un contenedor

Para hablar de la arquitectura se usan tres palabras: capa, estructura y dominio. **No son tipos ni escalones**: no hay un orden que cumplir ni un nivel que se pueda saltar. Cada una dice qué hace un contenedor concreto. Todos son contenedores con nombre y siguen las mismas reglas: la palabra no cambia ninguna.

**Capa.** Es cada uno de los contenedores de la raíz. Separa el proyecto en sus tres partes, siempre estas tres y ninguna otra (R1):

- **configs/**: la configuración técnica global (§4.2).
- **core/**: la lógica de negocio y el acceso a aquello de lo que el sistema depende, como la base de datos, el disco u otro servicio (§4.3). Se divide en tres contenedores fijos, uno por responsabilidad: **rules/**, las abstracciones del dominio; **uses/**, sus implementaciones concretas; **infra/**, el acceso a los recursos externos.
- **interface/**: la comunicación con quien usa el sistema, sea una persona u otro sistema que lo consume (§4.4). Dentro, el proyecto crea los contenedores que necesite, según cómo hable con quien lo usa: en un frontend, por ejemplo, `layouts/` o `screens/`; en un backend, `routes/` o `commands/`; y, si lo necesita, uno para lo global, como `shared/`.

**El sistema tiene dos fronteras con el exterior, y cada una es de una capa** (§4.5): por **core/** entra y sale lo que el sistema necesita para hacer su trabajo; por **interface/**, lo que se le pide y lo que entrega.

**El nombre de un archivo termina en el contenedor del primer nivel de core/ o de interface/**: lleva cada contenedor que lo contiene, del más cercano a ese, sin saltarse ninguno. Por ejemplo, un archivo de `core/rules/services/tasks/` se llama `tasks_service_rule` (§6.2). **En interface/, un contenedor que agrupa un tipo de elementos**, como `layouts/` o `pages/`, **entra solo como el tipo del elemento que es el archivo**: `interface/layouts/home/` da `home_layout`, y una página suya, `projects_page_home`. Lo demás llega hasta el primer nivel, como en core/: `message_component_shared` (§6.2.1).

**Estructura.** Es un contenedor que agrupa elementos de un mismo tipo: `services/` guarda services; `adapters/`, adapters; `constants/`, constantes.

- **En rules/ y uses/** son fijas (§3.4).
- **En infra/** las crea el proyecto, una por recurso, como `database/`.
- **En configs/** las crea el proyecto, una por tipo de configuración, como `environments/`.
- **En interface/** la Base fija una, **injections/**, y las demás las decide el proyecto, si las necesita, como `views/` dentro de una pantalla o `presenters/` dentro de una ruta.

**En el nombre de sus elementos va en singular**, porque cada archivo es uno de ellos: `services/` da `service` (§6.2).

**injections/** agrupa los injections, que son la conexión de **interface/** con **core/** (§4.4).

- **Hay una sola, a nivel global**, en uno de estos dos sitios: directamente en **interface/**, o directamente en el contenedor de lo global, como `interface/shared/injections/`.
- **El sitio no cambia lo que es.** Directamente en **interface/** o dentro del contenedor de lo global, es lo mismo: el contenedor que agrupa los injections.
- **En los dos sitios va en singular en los nombres**: `projects_injection_shared` (§6.2).

**Dominio.** Es la palabra para un contenedor que agrupa por lo que nombra: en rules/ y en uses/, un concepto del negocio (`tasks/`, `auth/`); en infra/ y en configs/, lo que agrupa (`tables/`, `log/`, `styles/`).

- **En core/ y en configs/**, de cada estructura cuelgan dominios (R2).
- **Puede contener sub-dominios**, tan hondo como el negocio lo pida.
- **Es la palabra de las reglas entre dominios** (§5.8, R38, R43–R49): hablan de los conceptos del negocio de **core/**, y su sitio lo fija la forma.

**En el nombre va tal cual**, porque nombra un concepto y no un tipo de elemento: `tasks/` da `tasks`, no `task` (§6.2).

**Qué contenedor hace cada papel lo dice la forma fija** (§3.4), no un orden entre las palabras. Las palabras no se exigen unas a otras: es la forma fija la que pide, en sitios concretos, un contenedor que haga cada papel.

- **En core/** pide **rules/**, **uses/** e **infra/**, porque **core/** se divide por responsabilidad. En **rules/** y **uses/** fija también sus estructuras; en **infra/** las estructuras las crea el proyecto, una por recurso.
- **En configs/** no hay esa división, porque **configs/** tiene una sola responsabilidad. Sus contenedores son directamente estructuras, una por tipo de configuración: `constants/`, `environments/`, `loggers/`. Por eso, en **configs/**, el nombre de un archivo llega hasta la capa (§6.2).
- **En core/ y en configs/**, de cada estructura cuelgan dominios, nunca archivos sueltos ni un `container/` (R2). La estructura dice qué tipo de elemento es, y el dominio, de qué concepto: los dos entran en el nombre de cada archivo, como en `[dominio]_constant_config` (§6.2).
- **En interface/** pide solo una **injections/**. Todo lo demás que anida lo decide el proyecto: por pantallas, por rutas o por comandos, con estructuras o sin ellas (R3). Kitsune no fija esa forma; fija las reglas que cumple (los barriles, los nombres, por qué barril se entra) y la frontera con **core/** (§4.4).

**¿Dominio o agrupación?** Dentro de un dominio puede haber otro contenedor: si su nombre es un concepto del negocio (`oauth/` dentro de `auth/`), es un sub-dominio; si agrupa elementos por categoría (`reader/`, `writer/`, `buttons/`), es una agrupación. **Los dos son contenedores con nombre y siguen las mismas reglas**: la diferencia solo importa al leer el código, no a la arquitectura.

## 3.3 Barrel files: la regla de exposición

Un barril es el único punto de acceso autorizado al contenido de un contenedor. Ningún archivo que viva dentro de un contenedor puede importarse directamente desde fuera sin pasar por su barril.

**La regla vale en cada nivel del anidamiento.** El barril de un contenedor hijo también es parte del interior de su padre. `rules_core.dart` está dentro de **core/**, así que desde **interface/** no se entra por él, sino por `core.dart`. Desde fuera de un contenedor solo se ve su barril, por hondo que esté lo que se busca. Cuál toca en cada caso lo dice «Por qué barril se entra», más abajo.

Esta regla es la que hace posible el encapsulamiento real en Kitsune. Sin barriles, cualquier parte del sistema podría acceder directamente a cualquier archivo interno de cualquier contenedor, destruyendo los límites estructurales que Kitsune define.

### 3.3.1 Nomenclatura del barrel file

El nombre del barril sigue la regla posicional: específico → general, igual que el resto de archivos del sistema. Usa el nombre de su contenedor como primer segmento y, detrás, **cada contenedor que lo contiene, hasta el del primer nivel de core/ o de interface/, sin saltarse ninguno**, tal como está escrito (R11, §6.2). En **interface/**, los contenedores que agrupan un tipo de elementos y quedan por encima no entran: el barril de `interface/layouts/home/pages/` es `pages_home` (§6.2.1). El barril de un contenedor del primer nivel termina en core o interface, el de uno de configs/ termina en configs (`constants_configs`), y el de configs/, core/ o interface/ es solo su nombre.

El nombre no se acorta cuando no hay ambigüedad: un nombre que hoy es corto porque no hay otro igual obliga a renombrar el día que aparece un homónimo, y con él todo lo que lo importa. Con la cadena completa desde el principio, el nombre es el mismo el primer día y el último.

```text
core/                                     →  core.dart
core/rules/                               →  rules_core.dart
rules/services/                           →  services_rules.dart
services/auth/                            →  auth_services_rules.dart
services/auth/oauth/                      →  oauth_auth_services_rules.dart
interface/layouts/                        →  layouts_interface.dart
layouts/home/pages/projects/views/        →  views_projects_home.dart
```

### 3.3.2 Qué expone un barrel file

- Re-exporta los barriles de los contenedores hijos que deben ser públicos.
- Re-exporta directamente los archivos de su `container/` que sean públicos.
- No expone elementos internos que no deben ser accesibles desde fuera.

**Barril compuesto de archivo único.** Cuando un contenedor con nombre tiene un solo archivo real, ese archivo es a la vez el elemento y el punto de acceso público del contenedor, es decir, su barril compuesto. No se crea otro barril a su lado.

**Qué hace un barril compuesto.** Un barril compuesto reúne su contenedor: **importa las partes que necesita para hacer su trabajo, y re-exporta solo lo que un nivel superior necesita alcanzar**. No está obligado a re-exportar todo lo que tiene dentro, ni a re-exportar nada.

Un ejemplo, en una interfaz con pantallas: el archivo de un layout importa sus vistas, su lógica y sus páginas para montarse, **y exporta sus páginas**, porque el router vive fuera y tiene que poder nombrarlas. **La página de una pantalla suelta no exporta nada**, porque nadie por encima necesita sus partes. Las dos cosas son correctas.

La diferencia con el barril normal, entonces, no es que uno exporte y el otro no: es que **el compuesto además contiene el elemento principal de su contenedor**, y por eso decide qué sale y qué se queda dentro.

**Por qué existe un contenedor con un solo archivo visible.** Los archivos generados **no cuentan para Kitsune**: no crean un `container/`, no llevan barril y no se editan. **Pero existen en el disco.** Un contenedor por elemento (`logic/auth/auth_logic.*`) es lo que mantiene el orden cuando a su lado vive su generado. No es una excepción: es la razón de que el contenedor siga siendo una carpeta aunque solo tenga un archivo propio.

**Lo que acompaña a un elemento con generado.** Un elemento que tiene un archivo generado (un notifier, una base de datos, un conjunto de rutas) suele ser el final de su rama. Lo que necesita, como las tablas de una base de datos, vive en un contenedor hermano, y el elemento lo importa por su barril. Así, cada contenedor guarda un solo elemento y su generado, y quien lo abre ve de un vistazo qué es. Anidar contenedores con nombre debajo de él también cumple R4: es la misma forma que un layout con sus páginas.

```text
infra/database/
├── database_infra.dart                  ← barril de database/
├── app/
│   ├── app_database_infra.dart          ← la base de datos: importa tables/ por su barril
│   └── app_database_infra.g.dart        ← generado
└── tables/
    ├── tables_database_infra.dart       ← barril de tables/
    └── container/                       ← las tablas
```

> [!NOTE]
>
> **Regla de los barriles**
>
> Contenedor con nombre → siempre tiene barril.
>
> Genérico            → NUNCA tiene barril. Usa el del contenedor que lo contiene.
>
> La regla es determinista: no depende de cuántos hijos tenga el contenedor.
>
> Así no hay churn al crecer y los imports permanecen estables.

### 3.3.3 Por qué barril se entra

**Cada barril re-exporta lo público de sus hijos, así que el barril de un contenedor ya da todo lo público que hay dentro, por hondo que esté.** Por eso, para usar algo de otro contenedor no se baja hasta él: se entra por el primer barril que lo da.

Un ejemplo. El injection de tasks, en **interface/shared/injections/**, necesita el service use de tasks, que vive en **core/uses/services/tasks/**:

![Desde interface/ solo se importa core.dart, y cada barril re-exporta el de su hijo hasta llegar al service use de tasks](diagrams/barrel-entry.svg)

- `core.dart` re-exporta `uses_core.dart`;
- `uses_core.dart` re-exporta `services_uses.dart`;
- `services_uses.dart` re-exporta `tasks_service_use.dart`.

Así que el injection importa solo `core.dart`, y ya tiene `TasksServiceUse`.

**¿Cuál es «el primero que lo da»?** El del contenedor más alto que contiene lo importado y no contiene a quien importa. Desde **interface/**, `core.dart`. Pero un service use, que está dentro de **core/**, no entra por `core.dart`, porque **core/** también lo contiene a él. Si necesita el service rule de tasks, entra por `rules_core.dart`, el barril del hijo de **core/** que lleva a lo que busca.

Lo que está en el mismo contenedor que quien importa, o en un contenedor que lo contiene, se importa directamente. Lo de un `container/` solo se alcanza desde el contenedor que lo contiene (§3.2).

**Por qué.** Así cada contenedor tiene **una sola puerta hacia fuera**: su interior puede reordenarse sin tocar a quien lo usa, y quien lee un import sabe de qué contenedor depende. Entrar por un barril más profundo pasa por un barril, pero depende del interior de otro contenedor.

**Si el barril que toca no da lo que se busca, desde ahí no se puede usar.** No se entra por un barril más hondo ni por el archivo. Lo que un barril no exporta es interior de su contenedor: no es público, o no es para quien lo busca. Puede pasar por tres cosas:

- **Debería ser público y falta exportarlo**: se añade a su barril.
- **El archivo no está en su sitio**: se mueve adonde le toca.
- **Es interno de su contenedor**: no se usa desde fuera. Quien lo necesita usa lo que el contenedor sí expone.

**Una parte no importa el barril que la contiene**: el barril la importa a ella, y cada uno dependería del otro. Por eso, un tipo que necesita una parte no se escribe en ese barril: sale a su propio archivo, en el `container/` si ya lo hay, o en un contenedor con nombre.

La regla vale en todo el código del proyecto, en las tres capas (§4.1), sin excepción por tecnología ni por entorno. Las pruebas quedan fuera (§8.2), y una prueba de arquitectura la vigila (§8.4).

> [!NOTE]
>
> **Por dónde se entra**
>
> Por el barril del contenedor más alto que contiene lo importado y no contiene a quien importa.
>
> Lo del propio contenedor, o de uno que lo contiene, se importa directamente.

## 3.4 La forma fija

Todo proyecto Kitsune tiene la misma forma fija (R1). Es lo único que Kitsune nombra por el proyecto:

```text
lib/
├── configs/                  ← capa: de ella cuelgan directamente sus estructuras
├── core/                     ← capa
│   ├── rules/                ← las abstracciones del dominio
│   │   ├── consumers/        ← estructuras fijas de rules/
│   │   ├── data/
│   │   ├── policies/
│   │   ├── responses/        ← con sus dos archivos fijos: responses_rules y failures/ (§4.3)
│   │   └── services/
│   ├── uses/                 ← sus implementaciones
│   │   ├── adapters/         ← estructuras fijas de uses/
│   │   ├── origins/
│   │   └── services/
│   └── infra/                ← el acceso a los recursos: una estructura por recurso, del proyecto
└── interface/                ← capa
    ├── injections/           ← la conexión con core/ (§4.4): aquí, o en el contenedor de lo global
    └── …                     ← sus contenedores, del proyecto
```

**Lo fijo no se renombra y no se quita.** La raíz tiene exactamente las tres capas; **core/**, **rules/**, **uses/** e **infra/**; **rules/** y **uses/**, sus estructuras: a su nivel no se añade nada. En **responses/** la Base fija además los archivos de la respuesta universal y de la taxonomía de fallos, con sus clases: son iguales en todo proyecto, así que también los nombra ella (§4.3, R1).

**Los barriles de lo fijo también son fijos.** Cada contenedor de la forma fija tiene su barril (R8), y como el contenedor es igual en todo proyecto, el nombre del barril también: lo fija la Base. **Se fija el nombre, no la extensión**, que es la del lenguaje (`core.dart` en Dart, `core.ts` en TypeScript):

| Contenedor fijo | Su barril |
|---|---|
| `configs/` | `configs` |
| `core/` | `core` |
| `core/rules/` | `rules_core` |
| `core/uses/` | `uses_core` |
| `core/infra/` | `infra_core` |
| `core/rules/consumers/`, `data/`, `policies/`, `responses/`, `services/` | `consumers_rules`, `data_rules`, `policies_rules`, `responses_rules`, `services_rules` |
| `core/rules/responses/failures/` | `failures_responses_rules` |
| `core/uses/adapters/`, `origins/`, `services/` | `adapters_uses`, `origins_uses`, `services_uses` |
| `interface/` | `interface` |
| `interface/injections/` o `interface/<global>/injections/` | `injections_interface` o `injections_<global>`, por ejemplo `injections_shared` |

Los barriles de lo que crea el proyecto (sus dominios, las estructuras de **infra/** y de **configs/**, y todo **interface/** fuera de **injections/**) se nombran con la regla de siempre (R11, §6.2). **interface/** tiene siempre **un solo contenedor injections/**, a nivel global: directamente en **interface/**, o directamente en el contenedor donde el proyecto reúne lo global, por ejemplo `interface/shared/injections/`. Nunca dentro de otro contenedor. Lo que sí elige el proyecto: las estructuras de **infra/** y de **configs/**, los contenedores de **interface/** y todo lo que hay en ellos, y cuál de los dos sitios globales ocupa **injections/**.

> [!NOTE]
>
> **La forma de Kitsune, en resumen**
>
> Dos tipos de contenedor: con nombre, y el genérico, container/.
>
> La forma fija: tres capas; en core/, rules/, uses/ e infra/; en rules/ y uses/, sus estructuras; en interface/, una sola injections/, a nivel global.
>
> En core/ y configs/, de cada estructura cuelgan sus dominios.
>
> En interface/, el proyecto anida como necesite, y cumple las mismas reglas.
>
> container/ es el último nivel y solo existe con dos o más archivos reales.
