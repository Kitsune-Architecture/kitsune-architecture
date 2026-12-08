---
title: "3. Contenedores: El concepto central"
---
# 3. Contenedores: El concepto central

En Kitsune, un contenedor es cualquier carpeta del proyecto que tenga un tipo definido, una posición fija en la jerarquía y reglas propias que gobiernen su contenido. Todo elemento del sistema desde la capa raíz hasta el archivo terminal, vive dentro de un contenedor.

Esta uniformidad conceptual es lo que hace a Kitsune predecible: no existe una categoría especial para 'capas' ni una diferente para 'módulos'. Existe un solo concepto, el contenedor que se instancia en seis tipos distintos.

## 3.1 Por qué todo es un contenedor

La decisión de tratar todo como un contenedor no es cosmética tiene consecuencias prácticas fundamentales.

Primero, elimina la ambigüedad. En arquitecturas tradicionales, existe una distinción entre 'módulos', 'capas', 'paquetes', 'dominios' y 'carpetas de utilidades'. Cada uno tiene reglas implícitas distintas, y esas reglas son difíciles de comunicar y mantener. En Kitsune, hay una sola pregunta: ¿qué tipo de contenedor es este? La respuesta determina todo lo demás.

Segundo, hace la arquitectura escalable conceptualmente. No importa si el sistema tiene 5 dominios o 500: los mismos seis tipos de contenedor aplican. No hay categorías nuevas que aprender cuando el sistema crece.

Tercero, permite que las herramientas y las revisiones de código validen la arquitectura de forma objetiva. Un linter que entiende Kitsune puede verificar que ningún Dominio vive directamente dentro de una Capa, que todo container/ se llama exactamente así, que ningún barrel importa desde fuera de su contenedor padre.

## 3.2 Los seis tipos de contenedor

Kitsune define exactamente seis tipos de contenedor. Cada uno tiene un nombre, una posición fija en la jerarquía, reglas propias y un propósito claro.

### Capa

El nivel más alto de la jerarquía. Las capas dividen el sistema en responsabilidades globales: configuración, lógica central e interfaz. Son fijas, predefinidas por Kitsune y no pueden crearse nuevas, modificarse, eliminarse ni fusionarse.

Capas predefinidas: configs/, core/ y interface/

- Solo pueden existir en la raíz del proyecto.
- Cada proyecto Kitsune tiene exactamente estas tres capas, ni más ni menos.
- Siempre tienen barrel file propio.
- core/ e interface/ contienen Sub-capas; configs/ contiene directamente Estructuras (R2).

### Sub-capa

El segundo nivel de la jerarquía. Las sub-capas dividen una capa en zonas de responsabilidad bien diferenciadas. Existen en dos capas: en core/ separan los contratos del dominio, las implementaciones concretas y el acceso a infraestructura; en interface/ separan las distintas formas de interacción con el exterior según el tipo de proyecto.

**configs/ no tiene sub-capas.** Una sub-capa existe para separar zonas de responsabilidad distintas dentro de una capa, y configs/ tiene una sola: la configuración técnica global que el resto del sistema lee. No hay en ella contratos frente a implementaciones ni formas distintas de interactuar con el exterior, así que una sub-capa sería un nivel sin nada que separar. Por eso sus contenedores son directamente de tipo Estructura: constants/, environments/, loggers/ (R2, §4.2).

**Sub-capas predefinidas en core/: rules/, uses/ y infra/**

Ejemplos en interface/ frontend: app/, shared/, pages/, layouts/

Ejemplos en interface/ backend: http/, cli/, events/, shared/

- Solo pueden existir dentro de las capas core/ e interface/.
- En core/ las sub-capas son fijas y predefinidas por Kitsune: rules/, uses/ e infra/ nunca cambian independientemente de la tecnología. En interface/ Kitsune define sub-capas base según el tipo de proyecto, pero estas pueden variar según el framework o la plataforma utilizada.
- Siempre tienen barrel file propio.
- Pueden contener contenedores de tipo Estructura y Dominio.

### Estructura

El tercer nivel de la jerarquía. Los contenedores de estructura agrupan elementos según su responsabilidad técnica dentro del sistema. Son los contenedores que definen qué tipo de cosa vive en cada lugar: servicios, adaptadores, orígenes, componentes, rutas, etc.

**Estructuras predefinidas en core/rules/: services/, data/, consumers/, responses/**

**Estructuras predefinidas en core/uses/: services/, origins/, adapters/**

Ejemplos en core/infra/: database/, secure_storage/ (en infra/ estas estructuras se crean según necesidad del proyecto)

Ejemplos en interface/shared/: injections/, components/, extensions/, logic/

Ejemplos en interface/http/: routes/, handlers/, middlewares/

- En core/ las estructuras son fijas y predefinidas por Kitsune para cada sub-capa.
- En core/infra/, configs/ e interface/ las estructuras varían según las necesidades del proyecto y la tecnología utilizada.
- No se crean estructuras arbitrarias, cada una tiene un propósito definido.
- Siempre tienen barrel file propio, sin depender de cuántos hijos tengan.
- Pueden contener contenedores de tipo Dominio, Nombre o Genérico.

### Dominio

El cuarto nivel de la jerarquía. Los contenedores de dominio representan conceptos funcionales del sistema: áreas de negocio, entidades o funcionalidades. Son los únicos contenedores que el equipo de desarrollo crea libremente según las necesidades del proyecto.

Ejemplos: auth/, tasks/, payments/, users/, products/, notifications/

- Su nombre es siempre un concepto funcional, no técnico.
- Solo pueden existir dentro de contenedores de Estructura o de otros Dominios.
- Representan un único concepto funcional, no mezclan dominios distintos.
- Siempre tienen barrel file propio, sin depender de cuántos hijos tengan.
- Pueden contener contenedores de tipo Nombre o Genérico, y otros Dominios si el dominio tiene sub-dominios.

### Nombre

El quinto nivel de la jerarquía. Los contenedores con nombre agrupan elementos de un mismo tipo o categoría dentro de un contenedor de Dominio, cuando la cantidad de elementos justifica la subdivisión.

Ejemplos: buttons/, fields/, overlays/, cards/

Ambos son carpetas que viven dentro de un Dominio, así que conviene un criterio explícito. Fíjate en qué clase de palabra es el nombre: si es un **concepto del negocio**, un sustantivo del lenguaje del dominio, es un sub-Dominio; si describe una categoría o un tipo de elementos, es un contenedor de tipo Nombre. Así, **oauth/** dentro de **auth/** es un sub-Dominio, mientras que **buttons/**, **fields/** o **providers/** son contenedores de tipo Nombre.

La distinción no es cosmética: determina qué puede vivir dentro. Un contenedor de tipo Nombre solo puede contener un Genérico, mientras que un Dominio puede contener Nombre, Genérico o sub-Dominios.

- Se crean cuando un contenedor tiene demasiados elementos de naturaleza distinta y tiene sentido agruparlos por categoría.
- Su nombre describe el tipo o categoría de elementos que contiene.
- Siempre tienen barrel file propio, sin depender de cuántos hijos tengan.
- Pueden contener contenedores Genéricos.

> [!TIP]
>
> **¿Cuándo usar Nombre en lugar de ir directo a Genérico?**
>
> Si los elementos pueden crecer y tiene sentido separarlos por categoría → usar Nombre.
>
> Si los elementos son pocos, simples y no crecerán por categorías → usar Genérico directamente.
>
> Ejemplo: components/ con 3 botones → container/ (Genérico).
>
> Ejemplo: components/ con 15 elementos entre botones, campos y overlays → buttons/, fields/, overlays/ (Nombre).

> [!TIP]
>
> **¿Nombre o sub-Dominio? Cómo distinguirlos**
>
> Si el nombre es un concepto del negocio → sub-Dominio.
>
> Si el nombre describe una categoría o tipo de elementos → Nombre.
>
> Ejemplo: oauth/ dentro de auth/ → sub-Dominio (concepto del negocio).
>
> Ejemplo: buttons/, fields/, providers/ → Nombre (categoría de elementos).
>
> Importa porque determina qué puede contener: un Nombre solo admite un Genérico,
>
> mientras que un Dominio admite Nombre, Genérico o sub-Dominios.

### Genérico

El nivel terminal de la jerarquía. El contenedor genérico indica que la organización termina en ese punto: los archivos que viven dentro de él no se subdividen más. Es una decisión estructural explícita, no una carpeta de conveniencia.

Por convención, el contenedor genérico siempre se llama container/

- No tiene barrel file propio, sus elementos se exponen a través del barrel del contenedor padre.
- Solo se crea cuando hay más de un archivo real que agrupar. Si hay un solo archivo real, va directo en el contenedor padre.
- Los archivos generados (.g.dart, .freezed.dart, etc.) son invisibles: no cuentan para esta decisión.
- No se subdivide internamente bajo ninguna circunstancia.

> [!WARNING]
>
> **Regla crítica del contenedor Genérico**
>
> container/ no tiene barrel propio.
>
> Sus archivos se importan desde el barrel del contenedor padre.
>
> Solo existe cuando hay más de un archivo real. Los archivos generados son invisibles.

## 3.3 Barrel files: la regla de exposición

Un barrel file es el único punto de acceso autorizado al contenido de un contenedor. Ningún archivo que viva dentro de un contenedor puede importarse directamente desde fuera sin pasar por su barrel file.

Esta regla es la que hace posible el encapsulamiento real en Kitsune. Sin barrel files, cualquier parte del sistema podría acceder directamente a cualquier archivo interno de cualquier contenedor, destruyendo los límites estructurales que Kitsune define.

### Nomenclatura del barrel file

El nombre del barrel file sigue la regla posicional: específico → general, igual que el resto de archivos del sistema. Usa el nombre del contenedor como primer segmento y, detrás, **siempre la cadena completa de los dominios que lo contienen**, sin saltarse ninguno, cerrada por la estructura y la sub-capa (R11, §6.2). El contexto no se añade solo cuando hay ambigüedad: un nombre que hoy es corto porque no hay otro igual obliga a renombrar el día que aparece un homónimo, y con él todo lo que lo importa. Con la cadena completa desde el principio, el nombre es el mismo el primer día y el último.

```text
core/                    →  core.dart
core/rules/              →  rules_core.dart
rules/services/          →  services_rules.dart
services/auth/           →  auth_services_rules.dart
services/auth/oauth/     →  oauth_auth_services_rules.dart   (la cadena completa, siempre)
```

### Qué expone un barrel file

- Re-exporta los barrel files de los contenedores hijos que deben ser públicos.
- Re-exporta directamente los archivos del contenedor Genérico (container/) que sean públicos.
- No expone elementos internos que no deben ser accesibles desde fuera.

Barril compuesto de archivo único: cuando un Dominio o un Nombre tiene un solo archivo real, ese archivo es a la vez el elemento y el punto de acceso público del contenedor, es decir, su barril compuesto. No se crea un barril separado a su lado. El barril separado, un barril normal con su container/, solo aparece cuando hay dos o más archivos reales.

**Qué hace un barril compuesto.** Un barril compuesto reúne su contenedor: **importa las partes que necesita para hacer su trabajo, y re-exporta solo lo que un nivel superior necesita alcanzar**. No está obligado a re-exportar todo lo que tiene dentro, ni a re-exportar nada.

Un ejemplo con un layout: su archivo importa sus vistas, su lógica y sus páginas para montarse, **y exporta sus páginas**, porque el router vive fuera y tiene que poder nombrarlas. **La página de una pantalla suelta no exporta nada**, porque nadie por encima necesita sus partes. Las dos cosas son correctas.

La diferencia con el barril normal, entonces, no es que uno exporte y el otro no: es que **el compuesto además contiene el elemento principal de su contenedor**, y por eso decide qué sale y qué se queda dentro.

**Por qué existe una carpeta con un solo archivo visible.** Los archivos generados **no cuentan para Kitsune**: no crean un `container/`, no llevan barril y no se editan. **Pero existen en el disco.** Una carpeta por elemento (`logic/auth/auth_logic.*`) es lo que mantiene el orden cuando a su lado vive su generado. No es una excepción: es la razón de que el Dominio siga siendo una carpeta aunque solo tenga un archivo propio.

> [!NOTE]
>
> **Regla de los barrel files**
>
> Capa            → siempre tiene barrel file.
>
> Sub-capa        → siempre tiene barrel file.
>
> Estructura      → siempre tiene barrel file.
>
> Dominio         → siempre tiene barrel file.
>
> Nombre          → siempre tiene barrel file.
>
> Genérico        → NUNCA tiene barrel. Usa el del contenedor padre.
>
> La regla es determinista: no depende de cuántos hijos tenga el contenedor.
>
> Así no hay churn al crecer y los imports permanecen estables.

## 3.4 Jerarquía y recursividad

Los contenedores en Kitsune siguen una jerarquía estricta. Cada tipo de contenedor solo puede existir dentro de los tipos que le corresponden según su posición:

```text
Capa  →  Sub-capa  →  Estructura  →  Dominio  →  Nombre  →  Genérico
```

No se pueden saltar niveles. Un Dominio no puede vivir directamente dentro de una Capa. Un Genérico no puede vivir directamente dentro de una Sub-capa. La única excepción es que configs/ va directamente a Estructura, sin Sub-capa intermedia.

La única recursividad permitida es la del Dominio: un Dominio puede contener sub-Dominios cuando el negocio lo justifica. Esto permite modelar dominios complejos con sub-áreas funcionales sin romper la jerarquía.

> [!NOTE]
>
> **Jerarquía de contenedores, reglas de posición**
>
> Capa       → solo en la raíz del proyecto.
>
> Sub-capa   → solo dentro de core/ e interface/.
>
> Estructura → solo dentro de Sub-capas o de configs/ (directamente).
>
> Dominio    → solo dentro de Estructuras o de otros Dominios.
>
> Nombre     → solo dentro de Dominios.
>
> Genérico   → solo dentro de Dominios o Nombres.
