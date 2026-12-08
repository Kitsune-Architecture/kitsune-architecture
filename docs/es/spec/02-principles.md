---
title: "2. Principios de la Arquitectura"
---
# 2. Principios de la Arquitectura

Los principios de Kitsune no son reglas arbitrarias. Son el sustento conceptual detrás de cada decisión estructural de la arquitectura. Entenderlos permite tomar mejores decisiones cuando la arquitectura no dicta exactamente qué hacer, y ayuda a detectar cuando una solución aunque funcione rompe el espíritu de Kitsune.

Estos principios se organizan en tres grupos: los de responsabilidad y contrato, que definen cómo debe comportarse cada elemento del sistema; los estructurales propios de Kitsune, que definen cómo se organiza y encapsula el sistema; y los operativos, que garantizan que el sistema evolucione sin perder su orden.

## 2.1 Principios de responsabilidad y contrato

Kitsune adopta los principios SOLID no como una guía de diseño de clases, sino como reglas estructurales que se aplican a todos los niveles del sistema: contenedores, capas, servicios y contratos.

### Responsabilidad única: SRP

Cada contenedor, archivo y clase en Kitsune tiene una única responsabilidad claramente definida. Un service ejecuta una sola capacidad. Una policy solo decide. Un adapter solo transforma datos. Un consumer solo encapsula el flujo de uso de un service. Un barrel file solo re-exporta elementos de su nivel.

La mezcla de responsabilidades es uno de los errores más graves en Kitsune porque rompe la predictibilidad del sistema: si un elemento hace más de una cosa, ya no es posible saber con certeza qué impacto tiene modificarlo.

### Abierto/cerrado: OCP

El sistema está diseñado para extenderse mediante nuevos contenedores, dominios e implementaciones, sin necesidad de modificar lo que ya existe. Agregar un nuevo dominio no requiere tocar los contratos existentes. Agregar una nueva implementación de un service no requiere modificar el consumer que lo usa.

En Kitsune esto se logra porque los contratos viven en rules/ y las implementaciones en uses/. Cambiar una implementación no afecta al contrato; agregar una implementación alternativa no afecta a las demás.

### Sustitución: LSP

Cualquier implementación concreta de un service rule puede sustituirse por otra equivalente sin afectar el comportamiento del sistema, siempre que respete el contrato definido. El consumer no sabe ni le importa qué implementación concreta está usando, solo conoce el contrato.

### Segregación de interfaces: ISP

Los contratos en Kitsune son pequeños, específicos y coherentes con una única responsabilidad. Cada service rule expone únicamente las operaciones que le corresponden, sin arrastrar dependencias innecesarias.

### Inversión de dependencias: DIP

Las capas superiores de Kitsune nunca dependen de implementaciones concretas. La capa interface depende de los contratos definidos en rules/, no de las implementaciones de uses/. Los consumers dependen de service rules, no de service uses.

La dirección de dependencias en Kitsune es interface → core, siempre. Nunca al revés. Dentro de core/, la dirección es uses/ → rules/ y uses/ → infra/.

| Principio | Cómo se aplica en Kitsune |
|---|---|
| SRP | Cada contenedor, archivo y clase tiene una única responsabilidad. |
| OCP | Se extiende agregando nuevos contenedores e implementaciones. Los contratos existentes no se modifican. |
| LSP | Cualquier service use puede sustituirse por otro que cumpla el mismo service rule sin afectar al consumer. |
| ISP | Los service rules son pequeños y específicos. Solo exponen las operaciones que les corresponden. |
| DIP | interface depende de rules/, nunca de uses/. La dirección es interface → core, y dentro de core/, uses/ → rules/ y uses/ → infra/. |

## 2.2 Principios estructurales propios de Kitsune

Más allá de SOLID, Kitsune define principios propios que emergen de su naturaleza como arquitectura estructural.

### Todo es un contenedor

En Kitsune no existen categorías estructurales distintas para capas, módulos, carpetas de dominio o carpetas internas. Todo es un contenedor. Lo que varía entre ellos es su tipo, su posición en la jerarquía y las reglas que los gobiernan.

### Jerarquía estricta

Los contenedores en Kitsune se organizan en una jerarquía fija: Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico. Cada tipo de contenedor solo puede existir dentro del tipo que le corresponde según su posición en la jerarquía. Las excepciones son exactamente tres:

- `configs/` va de Capa a Estructura, sin Sub-capa (R2);
- un Dominio puede contener sub-Dominios (R5);
- las Estructuras de `infra/`, de `configs/` y de `interface/` las define cada proyecto, porque la Base solo fija las de `rules/` y `uses/`.

### Encapsulamiento por barrel file

Todo contenedor en Kitsune, excepto los genéricos, tiene un barrel file que actúa como único punto de acceso autorizado a su contenido. Las Capas, Sub-capas, Estructuras, Dominios y Nombres lo tienen siempre, sin depender de cuántos hijos tengan. Nada que viva dentro de un contenedor puede importarse directamente desde fuera sin pasar por su barrel file.

### Alta cohesión, bajo acoplamiento

Cada contenedor agrupa únicamente elementos relacionados con su propósito. Los contenedores se relacionan entre sí únicamente a través de sus barrel files, lo que mantiene el acoplamiento controlado y explícito.

### Separación de intereses

La lógica de infraestructura, la lógica de negocio y la lógica de presentación viven en capas distintas desde el diseño. Esta separación es una consecuencia directa de la jerarquía de contenedores que Kitsune impone.

### Agnosticismo del adapter hacia arriba

El agnosticismo tecnológico de Kitsune se garantiza desde la frontera del adapter hacia arriba: los data rules y toda la lógica de rules/ nunca conocen el framework. Los elementos de frontera con el exterior, es decir los origins, pueden acoplarse a la fuente concreta que leen, incluido un tipo propio de una tecnología. El adapter es el firewall que produce el modelo de dominio agnóstico. Este principio se desarrolla en el Capítulo 5.

## 2.3 Principios de estructura fija

Dos elementos centrales de Kitsune tienen una estructura que es un estándar fijo e independiente de la tecnología. Esto es lo que hace que un proyecto Kitsune se vea igual sin importar el framework que haya debajo.

### Estructura fija del service use

La estructura del service use es un estándar fijo e independiente de la tecnología. Nunca cambia para acomodar al framework. Lo único que varía según la tecnología es la implementación interna de sus métodos.

Todo service use se ve igual: implementa su service rule, sostiene como campos las infraestructuras que necesita, cada método retorna ResponseRule\<T>, la captura y traducción de errores ocurre en su frontera, y el mapeo desde el dato externo se hace con origin y adapter. Haya detrás una base de datos, una API o cualquier otra tecnología, la forma exterior del service use es idéntica.

### Estructura fija del consumer

El consumer es un estándar fijo e independiente de la tecnología, y más estricto que el service: lo único que recibe es su service rule, vía injection, y nada más. Agrupa los métodos del dominio que interface/ puede invocar y delega en el service. Nunca instancia su service por su cuenta ni recibe otra dependencia. Su estructura tampoco cambia jamás por el framework. Es la frontera estable entre interface/ y core/.

### El consumer coordinador

Además del consumer de un dominio, uno a uno con su service y exactamente como se acaba de definir, puede existir un **consumer coordinador** para **un caso de uso que necesita a otros dominios** (§5.8 bis, pregunta 3):

- **Es miembro del dominio que posee la operación, y su nombre dice el caso de uso**: `<Caso><Dominio>ConsumerRule` (`RemovalProjectsConsumerRule`), por la misma regla posicional que los data rules y las policies. El nombre del dominio solo queda para el consumer uno a uno, y así se sabe cuál es cuál sin abrirlo.
- **Recibe los service rules que necesita, cada uno nombrado por su dominio** (`projects`, `backups`). La palabra `service` solo existe en el consumer uno a uno.
- **Coordina y no decide**: decide el orden de las llamadas y qué respuesta sale. Las reglas siguen en los services y las policies.
- **Solo existe en pares declarados y sin ciclos** (§8.4).

**Los services siguen sin conocerse**: ningún service crea, importa ni llama a otro. La coordinación se hace un piso más arriba, a la vista y con nombre propio. **La estructura del consumer uno a uno no cambia**: el coordinador es una forma distinta, con nombre propio (R49).

> [!NOTE]
>
> **Los dos estándares fijos**
>
> Service use  → implementa su rule, sostiene sus infra, retorna ResponseRule\<T>,
>
> captura errores en su frontera, mapea con origin y adapter.
>
> Consumer     → recibe únicamente su service rule vía injection y delega.
>
> Consumer coordinador → recibe los service rules declarados, nombrados por dominio, y coordina sin decidir.
>
> Lo único que varía por tecnología es el interior de los métodos del service use.

> [!NOTE]
>
> **Principios estructurales de Kitsune en resumen**
>
> • Todo es un contenedor: la uniformidad conceptual elimina la ambigüedad.
>
> • Jerarquía estricta: la posición de cada elemento está determinada por su tipo.
>
> • Encapsulamiento por barrel file: el acceso siempre pasa por el punto de exposición autorizado.
>
> • Alta cohesión, bajo acoplamiento: cada contenedor agrupa lo suyo y se relaciona solo por contratos.
>
> • Separación de intereses: infraestructura, negocio y presentación en capas distintas.

## 2.4 Principios operativos y de evolución

Estos principios definen cómo Kitsune garantiza que el sistema siga siendo ordenado mientras crece.

### Estructura previsible desde el primer commit

En Kitsune, la estructura completa del proyecto está definida desde el inicio, independientemente de cuánto código existe en ese momento. Un proyecto recién creado con una sola funcionalidad tiene exactamente los mismos tipos de contenedores que un sistema con cien dominios, solo varía cuántos se han instanciado.

La previsibilidad es además determinista: la posición de un elemento determina por completo su nombre y la presencia de sus barrels, sin depender del estado global del proyecto. Esto es lo que permite generar y validar la estructura de forma automática.

### Crecimiento controlado

Kitsune está diseñada para proyectos que van a crecer. Cada contenedor puede crecer internamente, agregar más dominios, más implementaciones y más componentes sin afectar a los demás. El crecimiento ocurre dentro de los contenedores, no alrededor de ellos.

### Independencia tecnológica

La estructura Kitsune no depende del lenguaje ni del framework utilizado. El mismo patrón de jerarquía aplica a proyectos Flutter, Node.js, Go o cualquier otra tecnología. Lo que Kitsune define es la organización, no la implementación.
