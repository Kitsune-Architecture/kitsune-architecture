---
title: "7. Reglas Fundamentales"
---
# 7. Reglas Fundamentales

Este capítulo reúne las reglas no negociables de Kitsune. No son convenciones de estilo ni recomendaciones: son restricciones que definen qué es y qué no es una implementación Kitsune válida. Cualquier decisión de diseño que viole estas reglas produce una arquitectura incompatible con el sistema.

Las reglas están organizadas por área: los contenedores y la forma fija, barriles, dependencias entre capas, flujo de datos, responsabilidades de cada elemento y concerns transversales.

## 7.1 Los contenedores y la forma fija

Kitsune tiene dos tipos de contenedor, el contenedor con nombre y el genérico, y una forma fija que todo proyecto comparte (§3.4). Debajo de lo fijo, cada regla dice qué puede contener un contenedor, sea cual sea su nombre.

<a id="r1"></a>

### R1 · La forma fija no se cambia

La raíz de la carpeta del código tiene exactamente tres contenedores: configs/, core/ e interface/. core/ tiene exactamente rules/, uses/ e infra/; rules/ tiene consumers/, data/, policies/, responses/ y services/; uses/ tiene adapters/, origins/ y services/. En rules/responses/, la Base fija también dos archivos con sus clases: responses_rules, con la respuesta universal (ResponseRule, SuccessResponseRule, FailureResponseRule y Unit), y el dominio failures/, con failures_responses_rules, la base de la taxonomía (FailuresResponseRule), y sus cinco fallos base (§4.3). Cada contenedor fijo tiene su barril, y su nombre también lo fija la Base: configs, core, interface, rules_core, uses_core, infra_core, los de los contenedores fijos de rules/ y uses/ (services_rules, adapters_uses…) y el de injections/ (§3.4). La extensión es la del lenguaje. interface/ tiene siempre un contenedor injections/, y solo uno en toda interface/. Como los injections son globales para toda interface/, ese contenedor vive a nivel global: directamente en interface/, o directamente en el contenedor donde el proyecto reúne lo global, que dice su mapa en kitsune.json (§8.5; por ejemplo, interface/shared/injections/); nunca en otro sitio. Lo fijo no se renombra y no se quita. A la raíz, a core/, a rules/ y a uses/ no se les añade nada a su nivel; dentro de interface/, el proyecto crea los contenedores que necesite (R3).

<a id="r2"></a>

### R2 · En core/ y configs/, de cada contenedor de un tipo cuelgan sus dominios

De cada contenedor que está directamente en rules/, en uses/, en infra/ o en configs/ solo cuelgan contenedores con nombre, con el nombre que elija el proyecto: nunca archivos sueltos ni un container/. Cada uno puede contener otros contenedores con nombre, tan hondo como haga falta.

<a id="r3"></a>

### R3 · interface/ se organiza como el proyecto necesite

interface/ anida los contenedores con nombre que el proyecto necesite, en la forma y con los nombres que elija. El proyecto escribe esa forma en su mapa, en kitsune.json, y se comprueba contra él (§8.5). La Base no fija esa forma: fija que cumpla las reglas de los contenedores, de los barriles y de los nombres, el contenedor injections/ (R1) y la frontera con core/ (§4.4). Una forma recomendada le da un mapa para empezar (§4.4.2).

<a id="r4"></a>

### R4 · Un contenedor con nombre tiene un archivo propio o su container/

Un contenedor con nombre puede anidar más contenedores con nombre, tantos niveles como haga falta, y todos son iguales. Sus archivos propios: uno solo real va directamente en él, y es su barril compuesto; dos o más van en su container/, con el barril al lado. Los archivos generados no cuentan. container/ es el último nivel. Dos archivos reales juntos sin container/ no cumplen.

<a id="r5"></a>

### R5 · Un dominio puede contener sub-dominios

Un dominio puede anidarse dentro de otro para modelar jerarquías del negocio (ej. auth/ > oauth/ > google/). La profundidad la determina el negocio, no la arquitectura.

<a id="r6"></a>

### R6 · container/ no vive en la forma fija

container/ no vive directamente en configs/, core/, interface/, rules/, uses/ ni infra/, ni donde R2 pide dominios: ahí van contenedores con nombre. Vive donde termina un contenedor con nombre que el proyecto ha creado.

<a id="r7"></a>

### R7 · Genérico siempre se llama container/ y no tiene hijos

El contenedor genérico es el último nivel del árbol. Solo contiene archivos de código, nunca menos de dos reales. Su nombre es siempre container/ sin excepción.

Referencia rápida:

| Qué | Ejemplos | Reglas |
|---|---|---|
| **`Forma fija`** | `configs/ core/ interface/ · rules/ uses/ infra/ · services/ data/ … · injections/` | `Se nombra igual en todo proyecto. No se cambia (R1).` |
| **`Contenedor con nombre`** | `tasks/ · reader/ · layouts/ · home/ · views/` | `Siempre con barril. Un archivo propio, o su container/ (R4).` |
| **`Dominio`** | `tasks/ · auth/ · payments/` | `Lo que agrupa: en rules/ y uses/, un concepto del negocio; en infra/ y configs/, lo que agrupa (R2).` |
| **`Genérico`** | `container/` | `Solo con dos o más archivos reales. Nunca tiene barril propio.` |
| **`Archivos`** | `tasks_service_rule.dart` | `Uno solo, en su contenedor con nombre; dos o más, en su container/.` |

## 7.2 Barrel files

Los barriles son los puntos de exportación de cada contenedor. Su presencia o ausencia no es opcional: está determinada por el tipo de contenedor.

<a id="r8"></a>

### R8 · Todo contenedor con nombre tiene barril propio, siempre

Todo contenedor con nombre tiene un archivo barril que re-exporta el contenido de sus hijos, sin depender de cuántos hijos tenga. El nombre del barril sigue la regla posicional determinista.

**Y se entra por él**: quien importa algo de otro contenedor entra por el barril del contenedor más alto que contiene lo importado y no contiene a quien importa (§3.3).

<a id="r9"></a>

### R9 · Genérico no tiene barril propio

container/ no tiene archivo barril. Sus archivos son exportados por el barril del contenedor que lo contiene. No es un contenedor con nombre, así que R8 no le toca: es el único contenedor sin barril.

<a id="r10"></a>

### R10 · Los barriles compuestos tienen código principal además de re-exportar

Algunos barriles además de re-exportar contienen la definición principal del elemento: la app, el router, el layout. Son barriles compuestos. La regla posicional aplica igual. También es barril compuesto el archivo único de un contenedor con nombre: si tiene un solo archivo real, ese archivo es su propio barril y no se crea uno separado.

Un barril compuesto reúne su contenedor: importa las partes que necesita para hacer su trabajo, y re-exporta solo lo que un nivel superior necesita alcanzar. No está obligado a re-exportar todo lo que tiene dentro, ni a re-exportar nada (§3.3).

<a id="r11"></a>

### R11 · El nombre del barril es la cadena completa de su posición, de específico a general

El barril de core/rules/services/tasks/ se llama tasks_services_rules. Se construye con los nombres exactos de su contenedor y de cada contenedor que lo contiene, hasta el del primer nivel de core/ o de interface/ (en configs/, hasta configs/), sin saltarse ninguno y sin contar niveles hasta lograr unicidad. En interface/, los contenedores que agrupan un tipo de elementos y quedan por encima no entran: interface/layouts/home/pages/ da pages_home, e interface/shared/components/, components_shared (§6.2.1, R39). El de un contenedor del primer nivel termina en core o interface, y el de uno de configs/, en configs: layouts_interface, rules_core, constants_configs.

## 7.3 Dependencias entre capas

Kitsune define qué puede importar qué. Estas reglas garantizan que el núcleo del sistema no tenga dependencias hacia el exterior y que el flujo de dependencias sea siempre unidireccional.

<a id="r12"></a>

### R12 · Ningún elemento de core/ importa nada de interface/

core/ es el núcleo autónomo del sistema. Desconoce completamente a interface/. La dependencia es siempre en sentido contrario: interface/ → core/.

<a id="r13"></a>

### R13 · interface/ solo accede a core/ a través de consumer rules

Fuera de injections/, ninguna pieza de interface/ instancia services (R14); y ninguna, tampoco un injection, accede a origins ni a adapters, ni conoce infra/. El consumer rule es la única puerta de core/ hacia interface/: interface/ usa los consumers, y lo que ellos reciben y devuelven, los data rules y la respuesta universal con sus fallos (§4.4.1).

<a id="r14"></a>

### R14 · El injection es el único lugar donde se decide la implementación concreta

Solo el contenedor injections/ de interface/ (R1) instancia service uses concretos. Ni la lógica ni el consumer deciden qué implementación usar, esa decisión pertenece exclusivamente al injection. El injection decide **qué** implementación hay detrás de un contrato, no con qué piezas se arma: el service use no recibe nada al crearse (R52).

<a id="r15"></a>

### R15 · El consumer rule depende del service rule, nunca del service use

El consumer recibe un TasksServiceRule (abstracción), no un TasksServiceUse (implementación). Esto permite sustituir la implementación sin modificar el consumer ni la lógica.

<a id="r16"></a>

### R16 · infra/ no conoce a ningún elemento de core/ fuera de infra/

infra/ solo expone acceso a recursos externos. No importa data rules, ni service rules, ni consumers, ni nada de uses/. Es la pieza más aislada de la arquitectura.

**Un elemento de infra/ puede usar otro de infra/ para su propio recurso**: para abrirlo, situarlo o calcular algo técnico que necesita, como una base de datos que pregunta a los archivos dónde vive o una copia que calcula una huella con la biblioteca del sistema. Dentro de una estructura, sus partes se usan así: la base de datos importa sus tablas (§3.3.2). **Entra por su barril** (§3.3) y **sin ciclos**: si una estructura usa otra, la otra no la usa a ella, ni directamente ni a través de una tercera. **Lo que combina varios recursos para un caso de uso es del service** (R25). Es un permiso, no una obligación: un recurso que puede situarse solo no necesita a otro, y cuando su sitio es una decisión del proyecto que comparten varios, esa decisión vive en un solo lugar y los demás la usan.

<a id="r54"></a>

### R54 · Nada importa el archivo de arranque

El archivo de arranque (§4.1) arranca el sistema: importa las capas, y ninguna lo importa a él; si hay varios, ninguno. Lo que una capa necesita del arranque vive en la capa que le toca: una clave global de navegación, en interface/; un valor del entorno, en configs/; un consumer que usan varias piezas, en los injections (R14).

<a id="r55"></a>

### R55 · configs/ no depende de ninguna capa

configs/ es la primera capa en ejecutarse: no importa core/, interface/ ni el archivo de arranque, ni usa nada que declaren. Lee el entorno con que arranca el sistema, con lo que dé su tecnología (§4.2). La dependencia va siempre al revés: uses/, infra/ e interface/ leen configs/; rules/ no la lee (R31).

## 7.4 Flujo de datos

El flujo de datos en Kitsune es estrictamente descendente y unidireccional. No hay retrocesos ni saltos, y no hay comunicación lateral entre los pasos de la cadena. **Dentro de un paso hay la que dicen sus reglas**: infra/ con infra/, para su propio recurso (R16), y una policy con las de su dominio (R43).

<a id="r17"></a>

### R17 · El flujo es siempre descendente: interface/ → consumer → service → infra → origin → adapter → response

Ningún elemento puede invocar a un elemento que está más arriba en la cadena. No hay ciclos ni dependencias circulares.

<a id="r18"></a>

### R18 · Ningún elemento puede saltarse un paso en la cadena

interface/ no llama directamente a services ni a infra/. El service use no retorna un origin use a interface/. Cada paso recibe del anterior y entrega al siguiente.

<a id="r19"></a>

### R19 · Toda operación que un service o un consumer expone responde con ResponseRule\<T> y nunca lanza excepciones

Los errores se capturan en el service use, y se convierten en un fallo tipado dentro de FailureResponseRule. Ninguna excepción se propaga fuera de core/. Esto aplica tanto a las operaciones puntuales como a las continuas: en una operación de tiempo real cada emisión es también un ResponseRule\<T>. Los demás elementos de core/ (data rules, policies, origins, adapters) **no son operaciones**: devuelven sus propios tipos, y el service es quien produce la respuesta (R29).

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

Un data rule no tiene lógica de negocio, no accede a infra/, no depende de frameworks. Es un modelo de datos puro con constructor privado y factories semánticas. **copyWith lo tiene el data rule que se edita**: si el sistema hace una versión nueva del dato a partir de otra, la hace con copyWith. **Uno que solo se lee no lo necesita**, y se le añade cuando algo empiece a editarlo. **Puede tener getters que derivan un valor de sus propios campos** (`isDeleted`); **no puede decidir sobre otros datos, sobre una colección ni sobre el tiempo**: eso es una policy (R41).

**Y puede tener lo que sirve a eso, siempre sobre sus propios campos**: funciones auxiliares privadas de una factory o de un getter; **su forma canónica** (normalizarse, e imponer sus invariantes sobre sus propias colecciones); **leer y escribir la forma guardada de un valor** (§5.10), y no la de una entidad, que es de su origin y su adapter (§5.5); y variantes de copyWith con nombre. La frontera no se mueve: la pregunta es siempre *sobre qué decide*, no cuántas funciones tiene. **Una factory que recorre datos ajenos para decidir algo no es una factory, aunque devuelva su propio tipo**: es una policy que devuelve un data rule.

**Y una consulta sobre sus propias coordenadas**: un dato que **apunta a otro** (una posición a un bloque, una selección a dos posiciones) puede resolverse contra el documento al que apunta, por ejemplo qué extremo va primero o qué contenedor nombra. **Siempre que solo lea.** Si escribe o elige entre opciones del producto, es una policy.

**Cómo se reconoce que elige**: la consulta dice **qué es** el dato, nunca **qué hará el producto con él**. La prueba es una pregunta: ***si el producto cambiara de opinión sobre cómo se comporta, ¿cambiaría esta respuesta?*** Si cambiaría, es una policy, y la interfaz la pide por un consumer (R42), **aunque solo lea**. «Solo lee» es necesario, no suficiente: una regla de comportamiento que lee sigue siendo una regla.

**No lleva de dónde se leyó**: ni su archivo, ni su tabla, ni la dirección de la que vino. Eso es de su origin (R23), y el dato se identifica por su id: el data rule es agnóstico de la fuente (§5.7). **Un lugar que es el dato sí es un campo como otro**, como dónde vive la carpeta de un proyecto o la que eligió la persona, siempre como un valor y nunca como un tipo de la plataforma (R31). **Cómo se distinguen**: ***si la fuente cambiara (de archivos a una base de datos, o a la red), ¿seguiría significando lo mismo?*** Si no, es de la fuente.

<a id="r23"></a>

### R23 · Origin use: solo almacenar el dato crudo de infra/ sin transformar

El origin use refleja la estructura de la fuente externa (tabla, respuesta de API). No adapta ni transforma nada, eso es responsabilidad del adapter use.

<a id="r24"></a>

### R24 · Adapter use: la única conversión desde la fuente

El adapter use no accede a infra/, no tiene estado, no toma decisiones de negocio. Solo convierte: toDataRule() lleva un origin use a su data rule; toValue() lleva el crudo de un solo valor a un valor del lenguaje; y, si el payload lo justifica, toWriteOrigin() prepara la escritura, que contiene únicamente campos de escritura. **Todo lo que sale de infra/ hacia la respuesta pasa por un adapter, sea cual sea la cantidad de datos** (§5.4). **Ante lo que no puede convertir, lo declara con un resultado tipado y no decide qué se hace con ello** (§5.4).

<a id="r25"></a>

### R25 · Service use: orquestar el flujo interno de core/

El service use coordina infra/, origin use y adapter use, consulta policies (R42) y lee su configuración de configs/ (R52). No expone los detalles internos hacia afuera, solo retorna ResponseRule\<T>. Es el único elemento de fuera de infra/ que accede a infra/ (R18, R51). Hace una tarea o varias tareas de su dominio; dividirlo es crear otro service, con su contrato (§2.3.1).

<a id="r26"></a>

### R26 · Consumer rule: encapsular el caso de uso como interfaz pública

El consumer agrupa los métodos que interface/ puede invocar. No implementa lógica, delega en el service rule. Recibe los services como dependencia en el constructor: el uno a uno, el de su service; el coordinador, varios (R33). Es una clase concreta de rules/: no hay consumers en uses/.

<a id="r27"></a>

### R27 · Injection: instanciar y componer, nada más

El injection no contiene lógica de negocio ni condiciones. Solo instancia el consumer con los service uses concretos que necesita y lo expone para que la lógica pueda consumirlo.

<a id="r28"></a>

### R28 · La lógica: coordinar casos de uso, no implementar negocio

La lógica de interface/ recibe los consumers de los injections, los invoca, procesa el ResponseRule\<T> y, en un frontend, actualiza el estado (§4.4.5). No sabe nada de services, origins, adapters ni infra/. El punto de entrada, la pieza que recibe la acción o la petición, se la pasa y entrega lo que vuelve; en un frontend suelen ser la misma pieza (§5.11).

<a id="r29"></a>

### R29 · El service use es el único productor de la respuesta universal

infra/ lanza y uses/ captura. La traducción de una excepción a un fallo tipado ocurre en el service use. Ninguna excepción cruza por encima de él. **Un consumer no crea respuestas**: devuelve la de su service o, si coordina, lleva las que recibe con `andThen` y `map`, las dos operaciones de la respuesta universal (§5.2.7).

<a id="r30"></a>

### R30 · El fallo es un tipo, no un mensaje de texto

FailureResponseRule envuelve un fallo de la taxonomía tipada que vive en responses/. interface/ decide la presentación por el tipo de fallo y de forma exhaustiva, nunca comparando cadenas de texto.

La taxonomía tiene cinco tipos base: no encontrado, validación, conflicto, no autorizado y error de infraestructura. Todo fallo vive en core/rules/responses/failures/, y en ningún otro sitio, y es uno de los cinco o refina uno de ellos. No hay un sexto tipo (§4.3).

<a id="r31"></a>

### R31 · El origin puede conocer su fuente; el adapter es el firewall

**rules/ es lo que el sistema protege.** Los data rules, las policies, los contratos y los consumers jamás conocen el framework, ni una librería de datos, ni la plataforma: solo usan el lenguaje y paquetes puros, que no tocan datos ni plataforma. **uses/ e infra/ son la implementación de esos contratos con una tecnología**: conocen la base de datos, la red o la librería que el proyecto eligió, también en los service uses. Los origins son DTO de frontera y pueden acoplarse a la fuente que leen; el adapter convierte lo que viene de ella en data rules (R24). **Cambiar de tecnología es rehacer infra/ y uses/**: rules/ e interface/ no se enteran. Cada paquete de fuera va en la capa de su trabajo (§4.5). **rules/ tampoco lee configs/**: una regla que lee el entorno decidiría distinto en cada despliegue. Si necesita un valor de configuración, el service se lo pasa (R52, R55).

<a id="r32"></a>

### R32 · infra/ nunca recibe un data rule ni un origin de lectura

Hacia la fuente solo viajan valores simples o una representación de escritura con campos de escritura. El origin de lectura nunca tiene métodos de conversión hacia la fuente.

<a id="r33"></a>

### R33 · La estructura del service use y del consumer es fija e independiente de la tecnología

Solo varía la implementación interna de los métodos del service use. **Todo service use implementa un service rule, y uno solo, y todo service rule tiene al menos un service use, y puede tener varios.** El nombre de un service use acaba en la cadena de su rule; con varios, cada uno lleva delante lo que lo distingue (§6.3.2). **Lo público de un service use, además de cómo se crea, es su contrato**: ninguna otra operación, ni un campo que se lea o se cambie desde fuera. En su archivo solo hay, además, tipos y funciones privados que le ayudan, y en uses/services/ no hay otra cosa (§2.3.1). El consumer es aún más estricto, y tiene dos tipos (§2.3): el uno a uno pide el service rule de su service, y el injection le da únicamente su service use (R15); existe si interface/ lo usa. El coordinador pide los service rules de varios services, de su dominio o de otros, y el injection le da sus service uses (R49).

<a id="r34"></a>

### R34 · Los service uses son atómicos y la coordinación vive en la lógica de interface/

Un service use nunca llama a otro service use. Coordinar varios casos de uso, sean del dominio que sean, es responsabilidad de la lógica de interface/ (§4.4.5), viva donde viva. Un solo caso de uso que necesita varios services, de su dominio o de otros, lo coordina un consumer coordinador (R49).

**Es un solo caso de uso si la persona lo pide como una sola cosa y la respuesta solo tiene sentido entera; son varios si cada parte se puede pedir y mostrar por su cuenta.** Buscar un usuario y después sus publicaciones son dos casos de uso: el usuario se muestra aunque fallen sus publicaciones. Borrar un proyecto con su copia es uno: la persona pide borrar, y la copia es un paso de ese borrado (§5.8.2).

Cuando una operación necesita algo de otro dominio, el mecanismo lo decide la tabla del §5.8.1.

<a id="r35"></a>

### R35 · La atomicidad es un método de un service use, nunca de la lógica de interface/

La transacción vive en infra/ y el service use controla su límite. Cuando la operación cruza recursos que no comparten transacción se usa compensación.

**Si la operación atómica escribe en otro dominio**, el service que la posee usa las policies y el adapter de ese dominio, nunca su service, y no incrusta sus data rules en los propios. **Se declara en la lista de pares** (§5.9, §8.5). Fuera de un caso atómico declarado, un service no usa las piezas de otro dominio: lee con su propio modelo (R44) o escribe valores simples (R47).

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

Se incluye siempre cada contenedor que lo contiene, del más cercano al del primer nivel de core/ o de interface/ (en configs/, hasta configs/), sin saltarse ninguno, sin contar niveles hasta lograr unicidad y sin depender del estado global del proyecto. Un contenedor que agrupa un tipo de elementos va en singular; un dominio, tal cual (§6.2). En interface/, cuáles agrupan un tipo de elementos, y cuál es su tipo, lo dice el mapa del proyecto (§8.5), y uno de ellos entra en el nombre solo como el tipo del elemento que es el archivo, y en su propio barril; en lo que vive más hondo no entra, porque el elemento ya lo dice (§6.2.1): interface/layouts/home/ da home_layout; su página projects, projects_page_home; y una vista de esa página, project_list_view_projects_home. Por eso dos archivos de sitios distintos pueden llegar al mismo nombre, y en interface/ dos archivos no se llaman igual (R53). Lo demás llega hasta el primer nivel, como en core/: interface/shared/components/message/ da message_component_shared. Un contenedor que se llama como el elemento que lo contiene no se repite: la lógica de la página project_detail, en logic/project_detail/, es project_detail_logic. Una pieza de un elemento, que no es otro elemento de su tipo, antepone su nombre y no lleva el tipo: el tema del componente button es theme_button_shared (§6.2.4). Lo que cuelga directamente de un contenedor que agrupa un tipo es siempre un elemento de ese tipo, aunque se llame como otro contenedor del mapa: interface/app/router/pages/ es el router de pages/, pages_router_app.

<a id="r40"></a>

### R40 · Los concerns transversales no crean una capa nueva

Caché y reintentos viven en infra/. El logging de errores va en la frontera de error del service use. La autorización de petición va en la frontera de interface/; la de negocio, en el service. El logging de petición lo pide la frontera de interface/ por un consumer (§7.6). Un logger es simplemente otra infraestructura que el service sostiene.

<a id="r41"></a>

### R41 · La lógica de negocio pura vive en policy rules

Una regla que decide sobre varios datos, sobre una colección o sobre el tiempo, y que no necesita recursos externos, es una policy de su dominio. **No es un método de un data rule** (R22) **ni se duplica en cada service que la usa.**

<a id="r42"></a>

### R42 · Fuera de las policies, solo el service use invoca policy rules

Ni interface/, ni el consumer, ni el adapter, ni el data rule, ni infra/. Dentro de `core/rules/policies/`, una policy puede apoyarse en otra de su dominio o del shared kernel (R43). **Si interface/ necesita lo que una policy calcula, lo pide por un consumer**, de forma inmediata si no espera a nada (§5.6). Si la policy necesita palabras que escribe interface/, interface/ se las pasa como valores simples (§5.3).

<a id="r43"></a>

### R43 · Una policy rule solo conoce los data rules y las policies de su dominio y los del shared kernel

No llama a services ni a policies de otros dominios. **Una policy del shared kernel la puede invocar el service use de cualquier dominio; la de otro dominio, solo el caso atómico declarado** (R35, §5.10).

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

Cuando una operación no puede hacerse sin que otro dominio haya hecho lo suyo, **lo exige en su firma como un dato que solo emite ese dominio**. Sin él no compila, así que nadie puede olvidarlo. **Solo lo expone el consumer coordinador**, y **solo lo construye su dominio**. Quien lo exige comprueba en su service que es el que toca, y a su policy le pasa valores simples, no el comprobante (R43).

<a id="r49"></a>

### R49 · Un consumer coordinador es miembro del dominio que posee la operación, se nombra por su caso de uso y nombra sus contratos por su service

Coordina, no decide (§2.3): junta varios services, de su dominio o de otros, y pasa lo que da uno al método del siguiente. **Si un paso falla, se detiene y sale ese fallo**, salvo que la operación principal pueda hacerse sin él: entonces sigue, y sale la respuesta de la principal (§5.8.2). Su caso de uso no se llama como ningún service de su dominio (§6.2.4). **Con services de otros dominios, solo en pares declarados y sin ciclos** (§8.4, §8.5).

<a id="r50"></a>

### R50 · Un dominio del shared kernel solo tiene data rules y policies

Vive solo en core/rules/data/ y en core/rules/policies/: no tiene service rule ni service use, consumer, origin, adapter ni infraestructura. El kernel comparte datos y reglas puras, nunca operaciones, y solo cuenta en R38 y R43: ningún service crea, importa ni llama a otro, sea o no del kernel (R34). Un concepto común que necesita una operación es un dominio normal, y se alcanza por las vías del §5.8 (§5.10).

<a id="r51"></a>

### R51 · Solo infra/ toca un recurso externo

Los archivos, la base de datos, la red, los procesos, el reloj del sistema y el azar solo los toca infra/. Un service use lo pide a infra/; nunca lo toca él, ni ningún otro elemento de core/. **Y infra/ no lo entrega**: da valores, tipos propios suyos, de un paquete puro o de formato, nunca el recurso (§5.2.4). **En core/, medir o esperar un tiempo también es de infra/**, porque decide la respuesta igual que una fecha; en interface/, esperar es suyo. **Lo que un elemento de uses/ conoce de su fuente es su formato, no el recurso** (§5.4): el tipo de una fila que lee un origin, o el de un valor que escribe un service use. **Abrir la conexión sí es tocar el recurso. El service rule no conoce ni una cosa ni la otra**: es el contrato, vive en rules/ y solo usa paquetes puros (R31). Lo que varios service uses necesitan saber a la vez, como qué proyecto está abierto, también es un recurso, y vive en infra/ (§5.2.4).

<a id="r52"></a>

### R52 · Un service use no recibe nada al crearse

Toma él mismo su infra/, sus origins, adapters y policies, y lee su configuración de configs/: es la implementación con su tecnología. Sus operaciones son sus métodos, y reciben solo los datos de la tarea y lo que da otro service, que le pasa un consumer coordinador (§2.3). Nunca recibe otro service. **Un método privado suyo sí puede recibir una pieza de infra/**, como la base de datos de otro proyecto; una operación de su contrato, no. Para probarlo, el recurso se sustituye en infra/ (§8.3).

<a id="r53"></a>

### R53 · En interface/, dos archivos no se llaman igual

En interface/, un contenedor que agrupa un tipo de elementos no entra en el nombre de lo que vive más hondo (R39), así que dos archivos de sitios distintos pueden llegar al mismo nombre, en cualquier nivel: una vista list en layouts/settings/views/ y otra en pages/settings/views/ se llamarían las dos list_view_settings. Se comprueba mirando los nombres de los archivos (§8.4), y quien crea el segundo le da otro nombre: no se renombra nada que ya exista. Dos contenedores sí pueden llamarse igual mientras lo que tienen dentro no choque: injections/tasks/ y logic/tasks/ dan tasks_injection_shared y tasks_logic_shared. Lo que genera una herramienta no cuenta.

## 7.6 Concerns transversales

Kitsune no añade una capa de aspectos ni de decoradores para los concerns transversales, como el logging, la autorización, la caché, la telemetría o la validación. Un decorador, es decir un service que envuelve a otro service, rompería la estructura fija del service y del consumer. En su lugar, cada concern cae en un lugar que ya existe en la arquitectura.

| Concern | Dónde vive |
|---|---|
| Caché, reintentos, pooling | Dentro de infra/. Son parte de la tecnología y el service no se entera. |
| Logging de errores | En la frontera de error del service use, donde ya se capturan y traducen. Un solo punto por service. Lo que escribe el registro, en un archivo, en la consola o en un servicio de fuera, es una estructura de infra/ (R51). |
| Autorización de petición | En la frontera de interface/, mediante middlewares o guardas de ruta, que cortan antes de llegar al consumer. |
| Logging de petición | Lo pide la frontera de interface/ por un consumer, que le da un injection (§4.4.1), de forma inmediata si no espera a nada (§5.6), y lo escribe infra/. interface/ no conoce el logger (R13). |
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
