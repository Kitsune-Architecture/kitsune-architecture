---
title: "2. Principios de la Arquitectura"
---
# 2. Principios de la Arquitectura

Los principios de Kitsune no son reglas arbitrarias. Son el sustento conceptual detrás de cada decisión estructural de la arquitectura. Entenderlos permite tomar mejores decisiones cuando la arquitectura no dicta exactamente qué hacer, y ayuda a detectar cuando una solución aunque funcione rompe el espíritu de Kitsune.

Estos principios se organizan en tres grupos: los de responsabilidad y contrato, que definen cómo debe comportarse cada elemento del sistema; los estructurales propios de Kitsune, que definen cómo se organiza y encapsula el sistema; y los operativos, que garantizan que el sistema evolucione sin perder su orden.

## 2.1 Principios de responsabilidad y contrato

Kitsune adopta los principios SOLID no como una guía de diseño de clases, sino como reglas estructurales que se aplican a todos los niveles del sistema: contenedores, capas, servicios y contratos.

### 2.1.1 Responsabilidad única: SRP

Cada contenedor, archivo y clase en Kitsune tiene una única responsabilidad claramente definida. Un service hace el trabajo que su contrato declara: una tarea, o varias tareas de su dominio; el proyecto decide si lo divide, y dividirlo es crear otro service con su contrato (§2.3.1). Una policy solo decide. Un adapter solo transforma datos. Un consumer solo encapsula el flujo de uso de un service, o coordina varios sin decidir (§2.3). Un barril solo es la puerta de su contenedor.

La mezcla de responsabilidades es uno de los errores más graves en Kitsune porque rompe la predictibilidad del sistema: si un elemento hace más de una cosa, ya no es posible saber con certeza qué impacto tiene modificarlo.

### 2.1.2 Abierto/cerrado: OCP

El sistema está diseñado para extenderse mediante nuevos contenedores, dominios e implementaciones, sin necesidad de modificar lo que ya existe. Agregar un nuevo dominio no requiere tocar los contratos existentes. Agregar una nueva implementación de un service no requiere modificar el consumer que lo usa.

En Kitsune esto se logra porque los contratos viven en rules/ y las implementaciones en uses/. Cambiar una implementación no afecta al contrato; agregar una implementación alternativa no afecta a las demás.

### 2.1.3 Sustitución: LSP

Cualquier implementación concreta de un service rule puede sustituirse por otra equivalente sin afectar el comportamiento del sistema, siempre que respete el contrato definido. El consumer no sabe ni le importa qué implementación concreta está usando, solo conoce el contrato.

### 2.1.4 Segregación de interfaces: ISP

Los contratos en Kitsune son pequeños, específicos y coherentes con una única responsabilidad. Cada service rule expone únicamente las operaciones que le corresponden, sin arrastrar dependencias innecesarias.

### 2.1.5 Inversión de dependencias: DIP

En Kitsune, nadie depende de una implementación concreta. La capa interface depende de los contratos definidos en rules/, no de las implementaciones de uses/: esas solo las conoce injections/, que es donde se eligen (R14). Los consumers dependen de service rules, no de service uses.

La dirección de dependencias en Kitsune es interface → core, siempre. Nunca al revés. Dentro de core/, la dirección es uses/ → rules/ y uses/ → infra/.

| Principio | Cómo se aplica en Kitsune |
|---|---|
| SRP | Cada contenedor, archivo y clase tiene una única responsabilidad. |
| OCP | Se extiende agregando nuevos contenedores e implementaciones. Los contratos existentes no se modifican. |
| LSP | Cualquier service use puede sustituirse por otro que cumpla el mismo service rule sin afectar al consumer. |
| ISP | Los service rules son pequeños y específicos. Solo exponen las operaciones que les corresponden. |
| DIP | interface depende de rules/; de uses/, solo injections/ (R14). La dirección es interface → core, y dentro de core/, uses/ → rules/ y uses/ → infra/. |

## 2.2 Principios estructurales propios de Kitsune

Más allá de SOLID, Kitsune define principios propios que emergen de su naturaleza como arquitectura estructural.

### 2.2.1 Todo es un contenedor

En Kitsune no existen categorías estructurales distintas para capas, módulos, carpetas de dominio o carpetas internas. Todo es un contenedor, y solo hay dos tipos: el contenedor con nombre, que es toda carpeta que no es `container/`, y el genérico, `container/`, que termina la organización. Todos los contenedores con nombre siguen las mismas reglas.

### 2.2.2 Forma fija, anidamiento libre

Kitsune separa lo que es igual en todo proyecto de lo que decide cada proyecto.

**Lo fijo** es igual en todo proyecto Kitsune (§3.4, R1):

- **Las tres capas**: `configs/`, `core/` e `interface/`.
- **Los tres contenedores de `core/`**: `rules/`, `uses/` e `infra/`.
- **Las estructuras de `rules/`** (`consumers/`, `data/`, `policies/`, `responses/` y `services/`) **y las de `uses/`** (`adapters/`, `origins/` y `services/`).
- **En `interface/`, un solo contenedor `injections/`**, donde se crea la comunicación con `core/`. Es global para toda la capa, así que vive a nivel global: directamente en `interface/` o en su contenedor de lo global, como `shared/`.

Además, en `core/` y en `configs/`, de cada estructura cuelgan sus dominios, contenedores con nombre que agrupan lo que nombran (R2).

**Lo libre** lo decide el proyecto: las estructuras de `infra/` y de `configs/`, qué dominios existen y cuánto se anidan, y toda la forma de `interface/` fuera de `injections/` (R3). Lo libre no tiene menos reglas: cumple las mismas reglas de contenedores, barriles y nombres que lo fijo.

### 2.2.3 Encapsulamiento por barrel file

Todo contenedor en Kitsune, excepto los genéricos, tiene un barril que actúa como único punto de acceso autorizado a su contenido. Todo contenedor con nombre lo tiene siempre, sin depender de cuántos hijos tenga. Nada que viva dentro de un contenedor puede importarse directamente desde fuera sin pasar por su barril.

### 2.2.4 Alta cohesión, bajo acoplamiento

Cada contenedor agrupa únicamente elementos relacionados con su propósito. Los contenedores se relacionan entre sí únicamente a través de sus barriles, lo que mantiene el acoplamiento controlado y explícito.

### 2.2.5 Separación de intereses

La presentación, el negocio y la infraestructura viven separados desde el diseño, cada uno en su sitio de la forma fija:

- **La presentación vive en la capa `interface/`**: habla con quien usa el sistema, le pide a `core/` lo que necesita y muestra o entrega lo que recibe. **Nunca implementa lógica de negocio ni toma decisiones de negocio**: eso es de `core/`.
- **El negocio y la infraestructura viven los dos en la capa `core/`, pero en contenedores distintos**:
  - **el negocio, en `rules/`**: los contratos, los datos del dominio y las reglas puras (policies), sin conocer ninguna tecnología;
  - **la infraestructura, en `infra/`**: el acceso a la base de datos, a la red o a cualquier recurso externo, sin conocer ningún elemento del negocio (R16);
  - **entre los dos, `uses/`**: los services que ejecutan cada operación del negocio, cumpliendo los contratos de `rules/` con lo que da `infra/`, y los origins y adapters que convierten lo que llega de fuera. Es el único de los tres que conoce a los dos lados: `uses/` → `rules/` y `uses/` → `infra/` (§2.1).

Esta separación es una consecuencia directa de la forma fija que Kitsune impone: no depende de que cada desarrollador la recuerde, porque cada cosa tiene un contenedor que no comparte con las otras.

### 2.2.6 Agnosticismo del adapter hacia arriba

El agnosticismo tecnológico de Kitsune se garantiza desde la frontera del adapter hacia arriba: los data rules y toda la lógica de rules/ nunca conocen el framework. Los elementos de frontera con el exterior, es decir los origins, pueden acoplarse a la fuente concreta que leen, incluido un tipo propio de una tecnología. El adapter es el firewall que produce el modelo de dominio agnóstico. Este principio se desarrolla en el Capítulo 5.

## 2.3 Principios de estructura fija

Dos elementos centrales de Kitsune tienen una estructura que es un estándar fijo e independiente de la tecnología. Esto es lo que hace que un proyecto Kitsune se vea igual sin importar el framework que haya debajo.

### 2.3.1 Estructura fija del service use

La estructura del service use es un estándar fijo e independiente de la tecnología. Nunca cambia para acomodar al framework. Lo único que varía según la tecnología es la implementación interna de sus métodos.

Todo service use se ve igual: implementa su service rule, sostiene como campos las infraestructuras que necesita, cada método retorna ResponseRule\<T>, la captura y traducción de errores ocurre en su frontera, y el mapeo desde el dato externo se hace con origin y adapter. Haya detrás una base de datos, una API o cualquier otra tecnología, la forma exterior del service use es idéntica.

- **Un contrato, una o varias implementaciones.** Todo service use implementa un service rule, y uno solo; todo service rule tiene al menos un service use, y puede tener varios, uno por cada implementación (§2.1.2, §2.1.3, R33). El consumer no sabe cuál recibe.
- **Lo público es el contrato.** Un service use no tiene ninguna operación pública que no esté en su service rule, ni un campo que se lea o se cambie desde fuera (R33): lo que está fuera del contrato solo lo puede usar quien conoce la implementación (R15). En su archivo no hay nada más público.
- **Un tipo privado puede ayudarle**, en su mismo archivo (§6.3.2). No se usa fuera de él, no lleva el sufijo de un elemento, no toca un recurso (R51) ni crea la respuesta universal (R29), y lo que decide el negocio es de una policy (R41). **Hace una sola cosa**: desde fuera de él se llama como mucho a una operación suya, aunque sea privada, y el service lo crea donde lo usa y no lo conserva. Uno que elige entre varios trabajos según lo que recibe hace varias cosas. **Si hace más de una, es un service, con su contrato.** Una función privada también puede ayudarle.
- **No hay otra cosa en `uses/services/`**, tampoco lo que añade operaciones a un tipo desde fuera de él (en Dart, una extensión o un *mixin*): sobre un dato crudo, es del adapter; sobre un data rule, de él mismo o de una policy; sobre el propio service, es un método privado suyo.
- **Con varios, cada uno lleva delante lo que lo distingue**: `PrimaryTasksServiceUse` y `BackupTasksServiceUse` implementan los dos `TasksServiceRule`, y ninguno se llama `TasksServiceUse`. Ese nombre, la cadena de su rule sin nada delante, es el de un service con una sola implementación (§6.3.2).
- **Una tarea o varias.** Un service puede hacer una sola tarea o varias tareas de su dominio: lo decide el proyecto. Con un solo service, el dominio tiene `DocumentsServiceRule` y `DocumentsServiceUse`. Si se divide, cada service tiene su contrato y su implementación, y lleva delante lo que hace: `FetchDocumentsServiceRule` y `FetchDocumentsServiceUse`, en el contenedor del dominio.
- **Sus operaciones son sus métodos**, y es en ellos donde entran los parámetros: los datos de la tarea, y lo que solo puede dar otro service.
- **No recibe nada al crearse** (R52). Lo que puede hacer por sí mismo lo hace dentro: toma él mismo su infra/, sus origins, adapters y policies, y lee su configuración de **configs/**. Es la implementación con su tecnología, y por eso sabe con qué se arma.
- **Nunca recibe otro service.** Si necesita lo que da otro, un consumer coordinador se lo pide a ese service y se lo pasa como parámetro de un método (§2.3.2).

### 2.3.2 Estructura fija del consumer: un elemento, dos tipos

El consumer es un estándar fijo e independiente de la tecnología, y es la frontera estable entre **interface/** y **core/**: agrupa los métodos que **interface/** puede invocar y delega en los services. **Es un solo elemento, y tiene dos tipos:**

- **El consumer uno a uno**, el de un service: recibe el service use de un solo service rule y delega cada método en él. **Existe si interface/ lo usa**: si un service solo se usa a través de un coordinador, no tiene consumer uno a uno.
- **El consumer coordinador**, para **un caso de uso que necesita varios services**, de su dominio o de otros (§5.8.1, pregunta 3): recibe los service uses de varios service rules, pide a uno lo que necesita y se lo pasa como parámetro al método del siguiente, hasta dar una sola respuesta.

**Lo que los dos tienen igual, porque son el mismo elemento:**

- **Viven en el mismo sitio**: en `core/rules/consumers/`, en el contenedor del dominio que posee la operación. **No hay una estructura ni un contenedor aparte para los coordinadores.** Son clases concretas, no contratos abstractos: no hay consumers en **uses/**.
- **Se crean igual**: un injection de **interface/** instancia el consumer con los service uses que recibe, uno o varios (R14). Nada más lo instancia.
- **Reciben service uses, y solo vía injection**: piden el service rule, que es el contrato abstracto, y el injection les da el service use que lo implementa (§5.2.1). Nunca instancian un service por su cuenta ni reciben otra dependencia.
- **interface/ los usa igual**: los dos son clases de **rules/**, y responden con la respuesta universal (R19).
- **No toman decisiones de negocio**: las reglas siguen en los services y las policies. Su estructura tampoco cambia jamás por el framework.

**Lo que cambia es solo lo que el coordinador añade al juntar varios services**, y por eso se reconoce sin abrirlo:

| | Uno a uno | Coordinador |
|---|---|---|
| **Qué recibe** | El service use de un service rule | Los service uses de varios, de su dominio o de otros |
| **Su nombre** | El de su service: `ProjectsConsumerRule`, o `FetchDocumentsConsumerRule` si el dominio está dividido | Su caso de uso y su dominio: `RemovalProjectsConsumerRule`, por la misma regla posicional que los data rules y las policies |
| **Cómo nombra lo que recibe** | `service` | Cada uno por su service: `projects`, `backups` |
| **Qué hace** | Delega cada método en su service | Decide el orden de las llamadas y, si un paso falla, si se detiene o sigue (§5.8.2) |
| **Si necesita permiso** | No | Con services de otros dominios, solo en pares declarados y sin ciclos (§8.4); dentro de su dominio, no |
| **El comprobante** | No lo expone | Es el único que puede exponerlo (R48) |

**Ninguno de los dos crea una respuesta** (R29): el uno a uno devuelve la de su service, y el coordinador lleva las que recibe, con las dos operaciones de la respuesta universal, `andThen` y `map` (§5.2.7). Qué hace cuando un paso falla lo dice el §5.8.2.

**Los services siguen sin conocerse**: ningún service crea, importa ni llama a otro. La coordinación se hace un piso más arriba, en el consumer, a la vista y con nombre propio (R49).

> [!NOTE]
>
> **Los dos estándares fijos**
>
> Service use  → implementa un solo rule, toma él mismo sus infra sin recibir nada al crearse,
>
> retorna ResponseRule\<T>, captura errores en su frontera, mapea con origin y adapter.
>
> Consumer     → un solo elemento, de dos tipos, en el mismo sitio y creado igual por un injection:
>
> uno a uno, que recibe únicamente el service use de su service rule y delega;
>
> coordinador, que recibe los service uses de varios service rules, de su dominio o de otros, nombrados por su service, y coordina sin tomar decisiones de negocio.
>
> Lo único que varía por tecnología es el interior de los métodos del service use.

> [!NOTE]
>
> **Principios estructurales de Kitsune en resumen**
>
> • Todo es un contenedor: la uniformidad conceptual elimina la ambigüedad.
>
> • Forma fija, anidamiento libre: lo que Kitsune fija es igual en todo proyecto, y lo demás cumple las mismas reglas.
>
> • Encapsulamiento por barril: el acceso siempre pasa por el punto de exposición autorizado.
>
> • Alta cohesión, bajo acoplamiento: cada contenedor agrupa lo suyo y se relaciona solo por contratos.
>
> • Separación de intereses: la presentación en interface/; el negocio en core/rules/ y la infraestructura en core/infra/, unidos solo por core/uses/.

## 2.4 Principios operativos y de evolución

Estos principios definen cómo Kitsune garantiza que el sistema siga siendo ordenado mientras crece.

### 2.4.1 Estructura previsible desde el primer commit

En Kitsune, la estructura completa del proyecto está definida desde el inicio, independientemente de cuánto código existe en ese momento. Un proyecto recién creado con una sola funcionalidad tiene exactamente la misma forma fija que un sistema con cien dominios, solo varía cuántos contenedores se han creado.

La previsibilidad es además determinista: la posición de un elemento determina por completo su nombre y la presencia de sus barriles, sin depender del estado global del proyecto. Esto es lo que permite generar y validar la estructura de forma automática.

### 2.4.2 Crecimiento controlado

Kitsune está diseñada para proyectos que van a crecer. Cada contenedor puede crecer internamente, agregar más dominios, más implementaciones y más componentes sin afectar a los demás. El crecimiento ocurre dentro de los contenedores, no alrededor de ellos.

### 2.4.3 Independencia tecnológica

La estructura Kitsune no depende del lenguaje ni del framework utilizado. La misma forma aplica a proyectos Flutter, Node.js, Go o cualquier otra tecnología. Lo que Kitsune define es la organización, no la implementación.
