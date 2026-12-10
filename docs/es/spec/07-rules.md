---
title: "7. Reglas Fundamentales"
---
# 7. Reglas Fundamentales

Este capítulo reúne las reglas no negociables de Kitsune. No son convenciones de estilo ni recomendaciones son restricciones que definen qué es y qué no es una implementación Kitsune válida. Cualquier decisión de diseño que viole estas reglas produce una arquitectura incompatible con el sistema.

Las reglas están organizadas por área: jerarquía de contenedores, barrel files, dependencias entre capas, flujo de datos y responsabilidades de cada elemento.

## 7.1 Jerarquía de contenedores

Kitsune define seis tipos de contenedor organizados en una jerarquía estricta. Cada tipo solo puede contener los tipos que le siguen en la jerarquía nunca saltar niveles, nunca invertir el orden.

<a id="r1"></a>

### R1 · La jerarquía es fija y no se invierte

Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico. Ningún tipo puede contener a un tipo que lo precede en la jerarquía.

<a id="r2"></a>

### R2 · Capa solo contiene Sub-capas, excepto configs/

configs/ es la única capa que va directamente a Estructura (sin Sub-capa intermedia). El resto de capas (core/, interface/) contienen únicamente Sub-capas.

<a id="r3"></a>

### R3 · Sub-capa solo contiene Estructura

Una Sub-capa nunca contiene Dominios directamente. Entre una Sub-capa y sus Dominios siempre hay una Estructura.

<a id="r4"></a>

### R4 · Estructura solo contiene Dominios

Una Estructura nunca contiene archivos de código directamente ni otros tipos distintos a Dominio.

<a id="r5"></a>

### R5 · Dominio puede contener Nombre, Genérico o sub-Dominios

Un Dominio puede anidarse dentro de otro Dominio para modelar jerarquías del dominio de negocio (ej. auth/ > oauth/ > google/). La profundidad la determina el dominio, no la arquitectura.

<a id="r6"></a>

### R6 · Nombre solo contiene Genérico

Un contenedor de tipo Nombre agrupa variantes de un mismo elemento (ej. buttons/ > primary/, buttons/ > secondary/). Su único hijo es un contenedor Genérico.

<a id="r7"></a>

### R7 · Genérico siempre se llama container/ y no tiene hijos

El contenedor Genérico es el último nivel del árbol. Solo contiene archivos de código. Su nombre es siempre container/ sin excepción.

Referencia rápida de la jerarquía completa:

| Nivel | Ejemplos | Reglas y excepciones |
|---|---|---|
| **`Capa`** | `core/ · interface/ · configs/` | `Fijas. Exactamente estas tres, ni más ni menos.` |
| **`Sub-capa`** | `rules/ uses/ infra/ en core · app/ shared/ pages/ en interface` | `En core son fijas. En interface varían por tecnología. configs/ no tiene sub-capa: va directo a Estructura.` |
| **`Estructura`** | `services/ data/ policies/ consumers/ responses/ · components/ routes/` | `Fijas en rules/ y uses/. Varían en infra/, configs/ e interface/.` |
| **`Dominio`** | `tasks/ · auth/ · payments/` | `El único que crea el equipo libremente. Puede contener sub-Dominios: es la única recursividad.` |
| **`Nombre`** | `buttons/ · cards/ · fields/` | `Opcional. Solo cuando la cantidad de elementos justifica agrupar por categoría.` |
| **`Genérico`** | `container/` | `Solo si hay más de un archivo real. Nunca tiene barrel propio.` |
| **`Archivos`** | `tasks_service_rule.dart` | `Cuelgan del Genérico, o directamente del Dominio o del Nombre cuando son únicos.` |

## 7.2 Barrel files

Los barrel files son los puntos de exportación de cada contenedor. Su presencia o ausencia no es opcional: está determinada por el tipo de contenedor.

<a id="r8"></a>

### R8 · Capa, Sub-capa, Estructura, Dominio y Nombre tienen barrel propio, siempre

Todo contenedor de estos cinco tipos tiene un archivo barrel que re-exporta el contenido de sus hijos, sin depender de cuántos hijos tenga. El nombre del barrel sigue la regla posicional determinista.

<a id="r9"></a>

### R9 · Genérico no tiene barrel propio

container/ no tiene archivo barrel. Sus archivos son exportados por el barrel del contenedor padre (Nombre o Dominio). Es la única excepción a la regla anterior.

<a id="r10"></a>

### R10 · Los barrels compuestos tienen código principal además de re-exportar

Algunos barrels además de re-exportar contienen la definición principal del elemento: la app, el router, el layout. Son barrels compuestos. La regla posicional aplica igual. También es barril compuesto el archivo único de un Dominio o Nombre: si la posición tiene un solo archivo real, ese archivo es su propio barril y no se crea uno separado.

Un barril compuesto reúne su contenedor: importa las partes que necesita para hacer su trabajo, y re-exporta solo lo que un nivel superior necesita alcanzar. No está obligado a re-exportar todo lo que tiene dentro, ni a re-exportar nada (§3.3).

<a id="r11"></a>

### R11 · El nombre del barrel es la cadena completa de su posición, de específico a general

El barrel de core/rules/services/tasks/ se llama tasks_services_rules. Se construye con los nombres exactos de las carpetas incluyendo siempre la cadena completa de dominios hasta la estructura, sin contar niveles hasta lograr unicidad.

## 7.3 Dependencias entre capas

Kitsune define qué puede importar qué. Estas reglas garantizan que el núcleo del sistema no tenga dependencias hacia el exterior y que el flujo de dependencias sea siempre unidireccional.

<a id="r12"></a>

### R12 · Ningún elemento de core/ importa nada de interface/

core/ es el núcleo autónomo del sistema. Desconoce completamente a interface/. La dependencia es siempre en sentido contrario: interface/ → core/.

<a id="r13"></a>

### R13 · interface/ solo accede a core/ a través de consumer rules

El punto de entrada de interface/ no instancia services, no accede a origins ni adapters, no conoce infra/. El consumer rule es la única interfaz pública de core/ hacia interface/.

<a id="r14"></a>

### R14 · El injection es el único lugar donde se decide la implementación concreta

Solo shared/injections/ instancia service uses concretos. Ni el logic ni el consumer deciden qué implementación usar, esa decisión pertenece exclusivamente al injection.

<a id="r15"></a>

### R15 · El consumer rule depende del service rule, nunca del service use

El consumer recibe un TasksServiceRule (abstracción), no un TasksServiceUse (implementación). Esto permite sustituir la implementación sin modificar el consumer ni el logic.

<a id="r16"></a>

### R16 · infra/ no conoce a ningún otro elemento de core/

infra/ solo expone acceso a recursos externos. No importa data rules, ni service rules, ni consumers. Es el nivel más bajo y más aislado de la arquitectura.

## 7.4 Flujo de datos

El flujo de datos en Kitsune es estrictamente descendente y unidireccional. No hay retrocesos, no hay saltos y no hay comunicación lateral entre elementos del mismo nivel.

<a id="r17"></a>

### R17 · El flujo es siempre descendente: interface/ → consumer → service → infra → origin → adapter → response

Ningún elemento puede invocar a un elemento que está más arriba en la cadena. No hay ciclos ni dependencias circulares.

<a id="r18"></a>

### R18 · Ningún elemento puede saltarse un paso en la cadena

interface/ no llama directamente a services ni a infra/. El service use no retorna un origin use a interface/. Cada paso recibe del anterior y entrega al siguiente.

<a id="r19"></a>

### R19 · Toda operación que un service o un consumer expone responde con ResponseRule\<T> y nunca lanza excepciones

Los errores se capturan en uses/, principalmente en el service use, y se convierten en un fallo tipado dentro de FailureResponseRule. Ninguna excepción se propaga fuera de core/. Esto aplica tanto a las operaciones puntuales como a las continuas: en una operación de tiempo real cada emisión es también un ResponseRule\<T>. Los demás elementos de core/ (data rules, policies, origins, adapters) **no son operaciones**: devuelven sus propios tipos, y el service es quien produce la respuesta (R29).

<a id="r20"></a>

### R20 · Unit es el tipo de retorno para operaciones sin payload

Cuando una operación no retorna datos (crear sin retornar la entidad, eliminar, actualizar sin retorno), el tipo es ResponseRule\<Unit>. Nunca se usa void ni Future\<void> como retorno de un service.

<a id="r21"></a>

### R21 · ResponseRule\<T> se resuelve con .resolve(), onSuccess / onFailure

El método de resolución es .resolve() con parámetros nombrados onSuccess y onFailure. No se usa pattern matching nativo del lenguaje para resolver el tipo algebraico.

## 7.5 Responsabilidad única por elemento

Cada elemento del sistema tiene una y solo una responsabilidad. Añadir responsabilidades que no le corresponden es una violación de Kitsune aunque el código funcione correctamente.

<a id="r22"></a>

### R22 · Data rule: solo estructura de datos del dominio

Un data rule no tiene lógica de negocio, no accede a infra/, no depende de frameworks. Es un modelo de datos puro con constructor privado, factories semánticas y copyWith. **Puede tener getters que derivan un valor de sus propios campos** (`isDeleted`); **no puede decidir sobre otros datos, sobre una colección ni sobre el tiempo**: eso es una policy (R41).

**Y puede tener lo que sirve a eso, siempre sobre sus propios campos**: funciones auxiliares privadas de una factory o de un getter; **su forma canónica** (normalizarse, e imponer sus invariantes sobre sus propias colecciones); **leer y escribir su forma guardada**; y variantes de copyWith con nombre. La frontera no se mueve: la pregunta es siempre *sobre qué decide*, no cuántas funciones tiene. **Una factory que recorre datos ajenos para decidir algo no es una factory, aunque devuelva su propio tipo**: es una policy que devuelve un data rule.

**Y una consulta sobre sus propias coordenadas**: un dato que **apunta a otro** (una posición a un bloque, una selección a dos posiciones) puede resolverse contra el documento al que apunta, por ejemplo qué extremo va primero o qué contenedor nombra. **Siempre que solo lea.** Si escribe o elige entre opciones del producto, es una policy.

**Cómo se reconoce que elige**: la consulta dice **qué es** el dato, nunca **qué hará el producto con él**. La prueba es una pregunta: ***si el producto cambiara de opinión sobre cómo se comporta, ¿cambiaría esta respuesta?*** Si cambiaría, es una policy, y la interfaz la pide por un consumer (R42), **aunque solo lea**. «Solo lee» es necesario, no suficiente: una regla de comportamiento que lee sigue siendo una regla.

<a id="r23"></a>

### R23 · Origin use: solo almacenar el dato crudo de infra/ sin transformar

El origin use refleja la estructura de la fuente externa (tabla, respuesta de API). No adapta ni transforma nada, eso es responsabilidad del adapter use.

<a id="r24"></a>

### R24 · Adapter use: la única conversión desde la fuente

El adapter use no accede a infra/, no tiene estado, no toma decisiones de negocio. Solo convierte: toDataRule() lleva un origin use a su data rule; toValue() lleva el crudo de un solo valor a un valor del lenguaje; y, si el payload lo justifica, toWriteOrigin() prepara la escritura, que contiene únicamente campos de escritura. **Todo lo que sale de infra/ hacia la respuesta pasa por un adapter, sea cual sea la cantidad de datos** (§5.4). **Ante lo que no puede convertir, lo declara con un resultado tipado y no decide qué se hace con ello** (§5.4).

<a id="r25"></a>

### R25 · Service use: orquestar el flujo interno de core/

El service use coordina infra/, origin use y adapter use. No expone los detalles internos hacia afuera, solo retorna ResponseRule\<T>. Es el único elemento que accede a infra/ directamente.

<a id="r26"></a>

### R26 · Consumer rule: encapsular el caso de uso como interfaz pública

El consumer agrupa los métodos del dominio que interface/ puede invocar. No implementa lógica, delega al service rule. Recibe el service como dependencia en el constructor.

<a id="r27"></a>

### R27 · Injection: instanciar y componer, nada más

El injection no contiene lógica de negocio ni condiciones. Solo instancia el consumer con el service use concreto y lo expone para que la logic pueda consumirlo.

<a id="r28"></a>

### R28 · Punto de entrada: coordinar estado o respuesta, no implementar negocio

El punto de entrada de interface/ invoca consumers a través del injection, procesa el ResponseRule\<T> y actualiza el estado o retorna la respuesta. No sabe nada de services, origins, adapters ni infra/.

<a id="r29"></a>

### R29 · El service use es el único productor de la respuesta universal

infra/ lanza y uses/ captura. La traducción de una excepción a un fallo tipado ocurre en uses/, principalmente en el service use. Ninguna excepción cruza por encima de él.

<a id="r30"></a>

### R30 · El fallo es un tipo, no un mensaje de texto

FailureResponseRule envuelve un fallo de la taxonomía tipada que vive en responses/. interface/ decide la presentación por el tipo de fallo y de forma exhaustiva, nunca comparando cadenas de texto.

<a id="r31"></a>

### R31 · El origin puede conocer su fuente; el adapter es el firewall

El agnosticismo se garantiza desde el adapter hacia arriba. Los origins son DTO de frontera y pueden acoplarse a la fuente que leen. Los data rules y todo rules/ jamás conocen el framework.

<a id="r32"></a>

### R32 · infra/ nunca recibe un data rule ni un origin de lectura

Hacia la fuente solo viajan valores simples o una representación de escritura con campos de escritura. El origin de lectura nunca tiene métodos de conversión hacia la fuente.

<a id="r33"></a>

### R33 · La estructura del service use y del consumer es fija e independiente de la tecnología

Solo varía la implementación interna de los métodos del service use. El consumer es aún más estricto: recibe únicamente su service rule vía injection. El consumer coordinador es otra forma, con nombre propio (R49).

<a id="r34"></a>

### R34 · Los service uses son atómicos y la coordinación vive en logic/

Un service use nunca llama a otro service use. Coordinar varios casos de uso, incluida la comunicación entre dominios, es responsabilidad de logic/. Cuando una operación necesita algo de otro dominio, el mecanismo lo decide la tabla del §5.8.1.

<a id="r35"></a>

### R35 · La atomicidad es un método de un service use, nunca de logic/

La transacción vive en infra/ y el service use controla su límite. Cuando la operación cruza recursos que no comparten transacción se usa compensación.

<a id="r36"></a>

### R36 · Una operación continua entrega un flujo de respuestas universales

El tiempo real no cambia el canal de respuesta: cada emisión es un ResponseRule\<T>. Quien se suscribe es responsable de cancelar la suscripción.

<a id="r37"></a>

### R37 · La salida hacia el cliente vive en interface/, nunca en el data rule

El data rule permanece agnóstico del transporte. En un backend, un presenter en interface/ produce la forma que espera el cliente. En un frontend no hay presenter: la vista lee el data rule, y el formato para mostrar también vive en interface/.

<a id="r38"></a>

### R38 · Un data rule nunca embebe el data rule de otro dominio

Las entidades de otros dominios se referencian por identificador. Solo los conceptos verdaderamente transversales se comparten, declarados como shared kernel (§5.10): un data rule puede importar el de un dominio del kernel.

<a id="r39"></a>

### R39 · El nombre de un archivo es función pura de su posición

Se incluye siempre la cadena completa de dominios hasta la estructura, sin contar niveles hasta lograr unicidad y sin depender del estado global del proyecto.

<a id="r40"></a>

### R40 · Los concerns transversales no crean una capa nueva

Caché y reintentos viven en infra/. El logging de errores va en la frontera de error del service use. La autorización y el logging de petición van en la frontera de interface/. Un logger es simplemente otra infraestructura que el service sostiene.

<a id="r41"></a>

### R41 · La lógica de negocio pura vive en policy rules

Una regla que decide sobre varios datos, sobre una colección o sobre el tiempo, y que no necesita recursos externos, es una policy de su dominio. **No es un método de un data rule** (R22) **ni se duplica en cada service que la usa.**

<a id="r42"></a>

### R42 · Solo el service use invoca policy rules

Ni interface/, ni el consumer, ni el adapter, ni el data rule, ni infra/. **Si interface/ necesita lo que una policy calcula, lo pide por un consumer**, de forma inmediata si no espera a nada (§5.6).

<a id="r43"></a>

### R43 · Una policy rule solo conoce los data rules de su dominio y los del shared kernel

No llama a services ni a otras policies de otros dominios. **La puede invocar el service use de cualquier dominio.**

<a id="r44"></a>

### R44 · Un service use lee datos persistidos de otro dominio solo a través de infra/ y con su propio modelo de lectura

El modelo de lectura es un origin, un adapter y un data rule de su dominio. Nunca con los elementos del otro dominio, nunca a través de su service y nunca para escribir (§5.10).

<a id="r45"></a>

### R45 · Una precondición obligatoria en otro dominio la coordina el consumer coordinador, y la operación la exige como comprobante

El service que posee la operación no llama a nadie: no puede ejecutarse sin el comprobante (§5.9, R48).

<a id="r46"></a>

### R46 · Una operación de lectura no produce efectos persistentes sobre los datos del dominio

El mantenimiento (podar, reparar, compactar) **es una operación propia del service**, y se invoca explícitamente. **Los concerns transversales de infra/** (una caché que se llena al leer, un log, una métrica técnica) **no son efectos de dominio** y no cuentan (§7.6).

<a id="r47"></a>

### R47 · Un efecto secundario no atómico en otro dominio lo escribe el service que posee la operación, solo con valores simples y a través de infra/

Sin elementos del otro dominio. **Su fallo no rompe la operación y se registra en la frontera de error del service.** Nunca condiciona el resultado de la operación: si lo condiciona, es atómico (§5.9) o es una precondición (R45). Cuál toca lo dice la tabla del §5.8.1.

<a id="r48"></a>

### R48 · El comprobante

Cuando una operación no puede hacerse sin que otro dominio haya hecho lo suyo, **lo exige en su firma como un dato que solo emite ese dominio**. Sin él no compila, así que nadie puede olvidarlo. **Solo lo expone el consumer coordinador**, y **solo lo construye su dominio**.

<a id="r49"></a>

### R49 · Un consumer coordinador es miembro del dominio que posee la operación, se nombra por su caso de uso y nombra sus contratos por dominio

Coordina, no decide (§2.3). **Solo en pares declarados y sin ciclos** (§8.4).

## 7.6 Concerns transversales

Kitsune no añade una capa de aspectos ni de decoradores para los concerns transversales, como el logging, la autorización, la caché, la telemetría o la validación. Un decorador, es decir un service que envuelve a otro service, rompería la estructura fija del service y del consumer. En su lugar, cada concern cae en un lugar que ya existe en la arquitectura.

| Concern | Dónde vive |
|---|---|
| Caché, reintentos, pooling | Dentro de infra/. Son parte de la tecnología y el service no se entera. |
| Logging de errores | En la frontera de error del service use, donde ya se capturan y traducen. Un solo punto por service. |
| Logging de petición y autorización de petición | En la frontera de interface/, mediante middlewares o guardas de ruta, que cortan antes de llegar al consumer. |
| Autorización de negocio | Una comprobación dentro del service, o una infraestructura de autorización que el service consulta. |
| Validación de formato | En la frontera de interface/, antes del consumer. |
| Validación de negocio | Se decide dentro del service. Si la regla es reutilizable, se calcula en una policy (R41). |
| Lo que se le dice a la persona, y en qué idioma | En interface/, a partir del tipo y la clave del fallo. core/ no escribe frases para personas (§5.3). |

Un logger o un servicio de autorización es, simplemente, otra infraestructura que el service sostiene cuando hace falta. Así se mantiene intacta la estructura fija del service.

> [!IMPORTANT]
>
> **La pregunta de validación de Kitsune**
>
> Ante cualquier decisión de diseño, Kitsune tiene una pregunta de validación:
>
> ¿Este elemento está haciendo exactamente lo que le corresponde y solo lo que le corresponde, en el lugar que le corresponde?
>
> Si la respuesta es no, la implementación viola las reglas fundamentales, independientemente de si el código compila y funciona correctamente.
