---
title: "2. Principios de la Arquitectura"
---
# 2. Principios de la Arquitectura

Los principios de Kitsune no son reglas arbitrarias. Son el sustento conceptual detrás de cada decisión estructural de la arquitectura. Entenderlos permite tomar mejores decisiones cuando la arquitectura no dicta exactamente qué hacer, y ayuda a detectar cuando una solución aunque funcione rompe el espíritu de Kitsune.

Estos principios se organizan en tres grupos: los de responsabilidad y contrato, que definen cómo debe comportarse cada elemento del sistema; los estructurales propios de Kitsune, que definen cómo se organiza y encapsula el sistema; y los operativos, que garantizan que el sistema evolucione sin perder su orden.

## 2.1 Principios de responsabilidad y contrato

Kitsune adopta los principios SOLID no como una guía de diseño de clases, sino como reglas estructurales que se aplican a todos los niveles del sistema: contenedores, capas, servicios y contratos.

### Responsabilidad única — SRP

Cada contenedor, archivo y clase en Kitsune tiene una única responsabilidad claramente definida. Un service ejecuta una sola capacidad. Un adapter solo transforma datos. Un consumer solo encapsula el flujo de uso de un service. Un barrel file solo re-exporta elementos de su nivel.

La mezcla de responsabilidades es uno de los errores más graves en Kitsune porque rompe la predictibilidad del sistema: si un elemento hace más de una cosa, ya no es posible saber con certeza qué impacto tiene modificarlo.

### Abierto/cerrado — OCP

El sistema está diseñado para extenderse mediante nuevos contenedores, dominios e implementaciones, sin necesidad de modificar lo que ya existe. Agregar un nuevo dominio no requiere tocar los contratos existentes. Agregar una nueva implementación de un service no requiere modificar el consumer que lo usa.

En Kitsune esto se logra porque los contratos viven en rules/ y las implementaciones en uses/. Cambiar una implementación no afecta al contrato; agregar una implementación alternativa no afecta a las demás.

### Sustitución — LSP

Cualquier implementación concreta de un service rule puede sustituirse por otra equivalente sin afectar el comportamiento del sistema, siempre que respete el contrato definido. El consumer no sabe ni le importa qué implementación concreta está usando, solo conoce el contrato.

### Segregación de interfaces — ISP

Los contratos en Kitsune son pequeños, específicos y coherentes con una única responsabilidad. Cada service rule expone únicamente las operaciones que le corresponden, sin arrastrar dependencias innecesarias.

### Inversión de dependencias — DIP

Las capas superiores de Kitsune nunca dependen de implementaciones concretas. La capa interface depende de los contratos definidos en rules/, no de las implementaciones de uses/. Los consumers dependen de service rules, no de service uses.

La dirección de dependencias en Kitsune es interface → core, siempre. Nunca al revés. Dentro de core/, la dirección es uses/ → rules/ y uses/ → infra/.

| Principio | Cómo se aplica en kitsune |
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

Los contenedores en Kitsune se organizan en una jerarquía fija: Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico. Cada tipo de contenedor solo puede existir dentro del tipo que le corresponde según su posición en la jerarquía.

### Encapsulamiento por barrel file

Todo contenedor en Kitsune excepto los genéricos, puede tener un barrel file que actúa como único punto de acceso autorizado a su contenido. Las Capas y Sub-capas siempre lo tienen. Las Estructuras, Dominios y Nombres solo lo tienen cuando tienen múltiples hijos reales que re-exportar, si solo hay un hijo, el barrel no aporta nada y no se crea. Nada que viva dentro de un contenedor puede importarse directamente desde fuera sin pasar por su barrel file.

### Alta cohesión, bajo acoplamiento

Cada contenedor agrupa únicamente elementos relacionados con su propósito. Los contenedores se relacionan entre sí únicamente a través de sus barrel files, lo que mantiene el acoplamiento controlado y explícito.

### Separación de intereses

La lógica de infraestructura, la lógica de negocio y la lógica de presentación viven en capas distintas desde el diseño. Esta separación es una consecuencia directa de la jerarquía de contenedores que Kitsune impone.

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

## 2.3 Principios operativos y de evolución

Estos principios definen cómo Kitsune garantiza que el sistema siga siendo ordenado mientras crece.

### Estructura previsible desde el primer commit

En Kitsune, la estructura completa del proyecto está definida desde el inicio, independientemente de cuánto código existe en ese momento. Un proyecto recién creado con una sola funcionalidad tiene exactamente los mismos tipos de contenedores que un sistema con cien dominios, solo varía cuántos se han instanciado.

### Crecimiento controlado

Kitsune está diseñada para proyectos que van a crecer. Cada contenedor puede crecer internamente, agregar más dominios, más implementaciones y más componentes sin afectar a los demás. El crecimiento ocurre dentro de los contenedores, no alrededor de ellos.

### Independencia tecnológica

La estructura Kitsune no depende del lenguaje ni del framework utilizado. El mismo patrón de jerarquía aplica a proyectos Flutter, Node.js, Go o cualquier otra tecnología. Lo que Kitsune define es la organización, no la implementación.
