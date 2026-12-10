---
title: "Glosario"
---
# Glosario

Este glosario reúne los términos técnicos propios de Kitsune y los conceptos arquitectónicos que se usan a lo largo del documento. Cada entrada termina con los términos relacionados y el capítulo donde el concepto se desarrolla en detalle.

Los términos se agrupan en tres secciones, cada una en orden alfabético: los fundamentales, los que entraron en la versión 2 y los que entraron en la versión 2.1.

## Términos fundamentales

### Adapter Use

Elemento de core/uses/adapters/ responsable de transformar un Origin Use en un Data Rule, o viceversa, y el crudo de un solo valor en un valor del lenguaje. No tiene estado, no accede a infra/ y no toma decisiones de negocio. Es el único punto de transformación entre el dato crudo y lo que core/ entrega: todo lo que sale de infra/ hacia la respuesta pasa por él, sea cual sea la cantidad de datos. Lo que no puede convertir no lo inventa: lo declara.

*Ver también: Origin Use, Data Rule, Service Use. Capítulo [5](05-data-flow.md).*

### Barrel file

Archivo que actúa como único punto de acceso público a un contenedor. Re-exporta los elementos del contenedor que deben ser accesibles desde fuera. Todo contenedor excepto el Genérico tiene un barrel file, siempre, sin depender de cuántos hijos tenga. Su nombre sigue la misma regla posicional determinista que el resto de archivos del sistema.

*Ver también: Barril normal, Barril compuesto, Contenedor Genérico. Capítulo [3](03-containers.md).*

### Barril compuesto

Tipo de barrel file que, además de re-exportar elementos internos, contiene código principal propio.

Se usa cuando el contenedor tiene un elemento central identificable que actúa como punto de entrada, por ejemplo el widget raíz de la app, el router principal o el widget de un layout. También es un barril compuesto el archivo único de un Dominio o Nombre: cuando la posición tiene un solo archivo real, ese archivo es a la vez el elemento y el punto de acceso público, y no se crea un barril separado. El barril separado solo aparece con container/, es decir con dos o más archivos reales.

*Ver también: Barrel file, Barril normal. Capítulo [3](03-containers.md).*

### Barril normal

Tipo de barrel file que solo re-exporta elementos internos, sin contener código propio. Es el caso estándar para la gran mayoría de contenedores en Kitsune.

*Ver también: Barrel file, Barril compuesto. Capítulo [3](03-containers.md).*

### Capa

Primer nivel de la jerarquía Kitsune. Un proyecto Kitsune tiene exactamente tres capas: configs/, core/ e interface/. Las capas son fijas y no se pueden agregar, renombrar ni fusionar. Cada capa tiene una responsabilidad global distinta: configuración técnica, lógica de negocio e interfaz con el exterior.

*Ver también: Sub-capa, core/, configs/, interface/. Capítulo [3](03-containers.md).*

### configs/

Capa que contiene toda la configuración técnica global del sistema. A diferencia de core/ e interface/, configs/ no tiene Sub-capas: sus contenedores son directamente de tipo Estructura. Ninguna lógica de negocio vive en configs/.

*Ver también: Capa, Estructura. Capítulo [4](04-structure.md).*

### Consumer Rule

Clase que encapsula el caso de uso de un dominio y actúa como la interfaz pública de core/ hacia interface/. Agrupa los métodos del dominio que interface/ puede invocar. Recibe el Service Rule como dependencia en el constructor: nunca lo instancia por su cuenta. Todo acceso de interface/ a core/ pasa por un Consumer Rule.

*Ver también: Service Rule, Injection, Punto de entrada, Consumer coordinador. Capítulo [5](05-data-flow.md).*

### container/

Nombre obligatorio del Contenedor Genérico. Todo contenedor terminal de la jerarquía se llama exactamente container/, sin variaciones. Solo se crea cuando hay más de un archivo real que agrupar. No tiene barrel file propio.

*Ver también: Contenedor Genérico, Regla de invisibilidad. Capítulo [3](03-containers.md).*

### Contenedor

Concepto central de Kitsune. En Kitsune, todo es un contenedor: las capas son contenedores, las sub-capas son contenedores, los dominios son contenedores. Un contenedor es cualquier carpeta del proyecto que tenga un tipo definido, una posición fija en la jerarquía y reglas propias que gobiernen su contenido.

*Ver también: Capa, Sub-capa, Estructura, Dominio, Contenedor Nombre, Contenedor Genérico. Capítulo [3](03-containers.md).*

### Contenedor Genérico

Sexto y último tipo de contenedor en la jerarquía Kitsune. Siempre se llama container/. Es el nivel terminal: solo contiene archivos, nunca otras carpetas. No tiene barrel file propio: sus archivos se re-exportan desde el barrel del contenedor padre. Solo se crea cuando hay más de un archivo real que agrupar; los archivos generados no cuentan.

*Ver también: container/, Regla de invisibilidad, Barrel file. Capítulo [3](03-containers.md).*

### Contenedor Nombre

Quinto tipo de contenedor en la jerarquía Kitsune. Representa una variante específica dentro de un Dominio. Agrupa un Contenedor Genérico o sub-Dominios que son variantes del mismo concepto. Tiene barrel file siempre, como todo contenedor salvo el Genérico. Ejemplos: primary/, flat/, error/ dentro de buttons/ o cards/.

*Ver también: Dominio, Contenedor Genérico. Capítulo [3](03-containers.md).*

### core/

Capa que contiene toda la lógica de negocio, los contratos del dominio, las implementaciones concretas y el acceso a infraestructura. Es completamente independiente de interface/ y del framework utilizado, y no escribe frases para personas. Tiene tres Sub-capas fijas: rules/, uses/ e infra/.

*Ver también: rules/, uses/, infra/, Capa. Capítulo [4](04-structure.md).*

### Data Rule

Modelo de dominio limpio del sistema. Representa la entidad ya transformada desde el dato crudo. Es el tipo que viaja dentro del ResponseRule\<T> y el que interface/ recibe y consume. No tiene lógica de negocio, no accede a infra/, no depende de frameworks. Constructor privado, factories semánticas y copyWith. La forma guardada de sus valores vive en él.

*Ver también: Origin Use, Adapter Use, ResponseRule\<T>, Policy Rule. Capítulo [5](05-data-flow.md).*

### Dominio

Cuarto tipo de contenedor en la jerarquía Kitsune. Agrupa elementos de un mismo concepto de negocio. Sus nombres son definidos libremente por el equipo con criterios funcionales, nunca técnicos. Es el único tipo de contenedor que puede contener otro del mismo tipo (recursividad). Ejemplos: auth/, tasks/, payments/, buttons/, cards/.

*Ver también: Estructura, Contenedor Nombre, Contenedor Genérico. Capítulo [3](03-containers.md).*

### Estructura

Tercer tipo de contenedor en la jerarquía Kitsune. Agrupa elementos del mismo tipo funcional dentro de una Sub-capa. Sus nombres son fijos y predefinidos por Kitsune para core/. En infra/ e interface/ se crean según las necesidades del proyecto. Ejemplos: services/, data/, consumers/, policies/, responses/, components/, routers/, handlers/.

*Ver también: Sub-capa, Dominio. Capítulo [3](03-containers.md).*

### FailureResponseRule\<T>

Subtipo de ResponseRule\<T> que representa una operación fallida. Envuelve un fallo tipado de la taxonomía (FailuresResponseRule), que interface/ resuelve por su tipo y, si la tiene, por su clave. El mensaje del fallo es técnico y opcional: sirve para el registro y nunca se muestra. Se retorna desde el Service Use cuando una operación falla, ya sea por un error de negocio o por una excepción capturada.

*Ver también: ResponseRule\<T>, SuccessResponseRule\<T>, resolve(), Fallo tipado, Clave de un fallo. Capítulo [5](05-data-flow.md).*

### infra/

Sub-capa de core/ que implementa el acceso a recursos externos: bases de datos, APIs externas, almacenamiento seguro. Es la única parte del sistema que accede directamente a estos recursos. Solo los Service Uses acceden a infra/: ningún otro elemento del sistema la conoce. Sus estructuras se crean según las necesidades del proyecto.

*Ver también: core/, Service Use. Capítulo [4](04-structure.md).*

### Injection

Mecanismo en interface/shared/injections/ que instancia el Consumer Rule con el Service Use concreto y lo expone para que el punto de entrada pueda consumirlo. Es el único lugar del sistema donde se decide qué implementación concreta de un Service Rule se usa. No contiene lógica de negocio ni condiciones: solo instancia y compone.

*Ver también: Consumer Rule, Service Use, Punto de entrada. Capítulo [4](04-structure.md).*

### interface/

Capa que conecta el exterior con core/ sin que core/ sepa nada del exterior. Su estructura interna varía según la tecnología y el tipo de proyecto. Siempre contiene una sub-capa shared/ con los injections. Nunca contiene lógica de negocio. Es quien habla con la persona, y por eso quien decide cómo decir un fallo.

*Ver también: Capa, core/, Injection, Punto de entrada. Capítulo [4](04-structure.md).*

### Jerarquía de contenedores

La secuencia estricta de los seis tipos de contenedor en Kitsune: Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico. Cada tipo solo puede existir dentro del tipo que le precede. No se pueden saltar niveles ni invertir el orden. La única excepción es el Dominio, que puede contener otro Dominio.

*Ver también: Contenedor, Capa, Sub-capa, Estructura, Dominio, Contenedor Nombre, Contenedor Genérico. Capítulo [3](03-containers.md).*

### Kitsune

Arquitectura de organización estructural para proyectos de software. Su propósito es definir con precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con los demás, independientemente del lenguaje, el framework o la tecnología utilizada.

*Ver también: Contenedor. Capítulo [1](01-introduction.md).*

### Nomenclatura posicional

Regla central de Kitsune para nombrar archivos, barrel files, clases y métodos. El nombre se construye leyendo la jerarquía desde el elemento hacia afuera: el primer segmento es el contenedor más inmediato y los segmentos siguientes son los contenedores padre en orden ascendente. Archivos, barrel files y clases llevan siempre la cadena completa de dominios hasta la estructura, exista o no otro con el mismo nombre; los métodos, que solo tienen que distinguirse dentro de su clase, añaden segmentos hasta que el nombre es unívoco.

*Ver también: Regla de unicidad, Barrel file. Capítulo [6](06-naming.md).*

### Origin Use

Elemento de core/uses/origins/ que almacena el dato crudo tal como regresa de infra/, sin ninguna transformación. Refleja la estructura de la fuente de datos externa (tabla de base de datos, respuesta de API). Es la fuente de verdad del dato externo dentro del sistema antes de ser transformado por el Adapter Use.

*Ver también: Adapter Use, Data Rule, Service Use, infra/. Capítulo [5](05-data-flow.md).*

### Punto de entrada

Elemento de interface/ que inicia el flujo de datos. Recibe la acción del exterior, invoca el consumer correspondiente a través del injection y procesa la respuesta. No implementa lógica de negocio. Su forma concreta varía según la tecnología y el tipo de proyecto: en frontend coordina el estado de la UI, en backend orquesta la respuesta al cliente.

*Ver también: Consumer Rule, Injection, ResponseRule\<T>. Capítulo [5](05-data-flow.md).*

### Recursividad de Dominio

Propiedad única del contenedor Dominio que le permite contener otros Dominios (sub-Dominios). Es el único tipo de contenedor en Kitsune que puede contener otro del mismo tipo. Solo se justifica cuando existe una distinción funcional clara entre los sub-Dominios, no por tamaño ni por conveniencia organizativa.

*Ver también: Dominio. Capítulo [3](03-containers.md).*

### Regla de invisibilidad

Los archivos generados automáticamente por herramientas (.g.dart, .freezed.dart, .mocks.dart, etc.) son invisibles a efectos estructurales en Kitsune: no cuentan para determinar si se necesita container/ ni para decidir si un contenedor padre necesita barrel file. Siguen existiendo en el disco, y por eso un Dominio con un solo archivo propio sigue siendo una carpeta.

*Ver también: container/, Barrel file. Capítulo [3](03-containers.md).*

### Regla de unicidad

Un nombre de archivo o barrel file es válido en Kitsune si y solo si identifica de forma unívoca su posición en el sistema, sin necesidad de conocer su ruta completa. La unicidad no se consigue añadiendo niveles cuando aparece un nombre repetido: el nombre lleva desde el principio la cadena completa de su posición, y por eso un homónimo en otra rama no obliga a renombrar nada.

*Ver también: Nomenclatura posicional. Capítulo [6](06-naming.md).*

### resolve()

Método del tipo ResponseRule\<T> que ejecuta una de dos funciones según el subtipo del resultado. Recibe dos parámetros nombrados: onSuccess (invocado si es SuccessResponseRule) y onFailure (invocado si es FailureResponseRule). Es la única forma autorizada de consumir un ResponseRule\<T> en Kitsune: no se usa el pattern matching nativo del lenguaje.

*Ver también: ResponseRule\<T>, SuccessResponseRule\<T>, FailureResponseRule\<T>. Capítulo [5](05-data-flow.md).*

### ResponseRule\<T>

Tipo algebraico universal de retorno de todos los Service Uses. Tiene dos subtipos concretos: SuccessResponseRule\<T> para operaciones exitosas con dato, y FailureResponseRule\<T> para operaciones fallidas con un fallo tipado. Su mensaje, cuando lo lleva, es técnico. Se resuelve con el método resolve() usando los parámetros nombrados onSuccess y onFailure.

*Ver también: SuccessResponseRule\<T>, FailureResponseRule\<T>, Unit, resolve(). Capítulo [5](05-data-flow.md).*

### rules/

Sub-capa de core/ que contiene las abstracciones del dominio: contratos, modelos, reglas de negocio puras y tipos algebraicos de respuesta. Es el núcleo más puro de Kitsune: no importa ningún framework ni detalle de implementación. Tiene cinco Estructuras fijas: responses/, data/, policies/, services/ y consumers/.

*Ver también: core/, uses/, Service Rule, Consumer Rule, Data Rule, Policy Rule. Capítulo [4](04-structure.md).*

### Service Rule

Contrato abstracto que define las operaciones que toda implementación concreta de un servicio debe cumplir. Vive en core/rules/services/. No tiene lógica ni estado: es una clase abstracta pura. El Consumer Rule depende del Service Rule, no del Service Use, lo que permite cambiar la implementación sin afectar al consumer.

*Ver también: Service Use, Consumer Rule, rules/. Capítulo [5](05-data-flow.md).*

### Service Use

Implementación concreta del Service Rule. Vive en core/uses/services/. Coordina infra/, Origin Use y Adapter Use para ejecutar la operación, y consulta las Policy Rules cuando hay una decisión de negocio. Siempre retorna ResponseRule\<T>: nunca lanza excepciones hacia afuera. Es el único elemento del sistema que accede directamente a infra/ y el único que invoca policy rules.

*Ver también: Service Rule, Origin Use, Adapter Use, Policy Rule, infra/, ResponseRule\<T>. Capítulo [5](05-data-flow.md).*

### shared/

Sub-capa de interface/ que reúne todo lo global de la capa: lo que se usa desde varias piezas de interface/ o desde toda ella. Existe en toda implementación, frontend o backend. Siempre contiene los injections y aloja el logic/ global; el resto de su contenido nace cuando algo empieza a compartirse. No contiene lógica de negocio. No es el shared kernel, que pertenece a core/.

*Ver también: Injection, logic/, interface/. Capítulo [4](04-structure.md).*

### Sub-capa

Segundo nivel de la jerarquía Kitsune. División interna de una Capa. Sus nombres son fijos y predefinidos por Kitsune. En core/: rules/, uses/, infra/. En interface/: varían según el tipo de proyecto y la tecnología utilizada, pero siempre incluyen shared/.

*Ver también: Capa, Estructura. Capítulo [3](03-containers.md).*

### SuccessResponseRule\<T>

Subtipo de ResponseRule\<T> que representa una operación exitosa. Contiene el dato resultado de tipo T y un mensaje técnico opcional, que no se muestra. Se retorna desde el Service Use cuando la operación se completa correctamente.

*Ver también: ResponseRule\<T>, FailureResponseRule\<T>, resolve(). Capítulo [5](05-data-flow.md).*

### Unit

Tipo centinela sin payload usado como parámetro de ResponseRule\<T> cuando una operación no retorna datos. Reemplaza void y Future\<void> como tipo de retorno de operaciones sin resultado: eliminar, actualizar sin retorno. Se usa como ResponseRule\<Unit>.

*Ver también: ResponseRule\<T>, SuccessResponseRule\<T>. Capítulo [5](05-data-flow.md).*

### uses/

Sub-capa de core/ que contiene las implementaciones concretas de los contratos definidos en rules/. Tiene tres Estructuras fijas: services/ (Service Uses), origins/ (Origin Uses) y adapters/ (Adapter Uses). Todo lo que está en uses/ depende de rules/, nunca al revés.

*Ver también: core/, rules/, Service Use, Origin Use, Adapter Use. Capítulo [4](04-structure.md).*

## Términos incorporados en la versión 2

### Compensación

Patrón para operaciones que cruzan recursos sin una transacción común: ante un fallo se deshace explícitamente el efecto del lado no transaccional.

*Ver también: Service Use. Capítulo [5](05-data-flow.md).*

### Fallo tipado

Clase de la taxonomía de fallos que vive en responses/, con casos como no encontrado, validación, conflicto, no autorizado o error de infraestructura. FailureResponseRule envuelve uno de ellos. Un fallo propio de un dominio refina uno de esos cinco tipos base y vive en la misma taxonomía: no hay un sexto tipo.

*Ver también: ResponseRule\<T>, Frontera de error, Clave de un fallo. Capítulo [5](05-data-flow.md).*

### Firewall de agnosticismo

Papel que cumple el Adapter Use: desde él hacia arriba, ningún elemento conoce la fuente ni el framework.

*Ver también: Adapter Use, Origin Use. Capítulo [5](05-data-flow.md).*

### Frontera de error

Punto único donde una excepción se convierte en un fallo tipado. Está en uses/, principalmente en el service use. Lo capturado de un recurso externo se registra aquí y no viaja en el fallo.

*Ver también: Fallo tipado, Service Use. Capítulo [5](05-data-flow.md).*

### logic/

Contenedor de interface/ que coordina consumers. En frontend, además, aloja el estado de la interfaz; en backend es pura orquestación. Existe en dos alcances: global en shared/ y propio junto a la pieza de interface/ que lo usa.

*Ver también: Consumer Rule, Injection. Capítulo [4](04-structure.md).*

### Operación continua

Operación que entrega un flujo de respuestas universales a lo largo del tiempo, en lugar de un único resultado. Cada emisión es un ResponseRule\<T>.

*Ver también: ResponseRule\<T>, logic/. Capítulo [5](05-data-flow.md).*

### Presenter

Pieza de interface/ en un backend que convierte un data rule en la forma que espera el cliente externo. Mantiene el data rule agnóstico del transporte. Su ubicación la decide cada implementación. En un frontend no existe: la vista lee el data rule directamente.

*Ver también: Data Rule, interface/. Capítulo [5](05-data-flow.md).*

### Referencia por identificador

Regla de aislamiento entre dominios: un data rule referencia entidades de otros dominios por su identificador y nunca embebe su data rule.

*Ver también: Shared kernel, Data Rule. Capítulo [5](05-data-flow.md).*

### Shared kernel

Declaración común y acotada de los conceptos verdaderamente transversales: sin estado, sin identidad propia, idénticos para todos sus usuarios y sin conocer a ningún dominio que no sea del kernel. No es una carpeta: cada concepto sigue siendo su propio Dominio y se declara como kernel en una lista del proyecto, cada uno con su porqué. Puede tener data rules y policies. Pertenece a core/rules/: sus data rules están en core/rules/data/ y sus policies en core/rules/policies/, como las de cualquier Dominio. No tiene relación con shared/ de interface/.

*Ver también: Referencia por identificador, Dominio. Capítulo [5](05-data-flow.md).*

## Términos incorporados en la versión 2.1

### Clave de un fallo

Dato opcional que un fallo lleva cuando tiene que decir algo más que su tipo. La define core/, que la interpreta a partir de la respuesta del origen en la frontera de error; el texto o el código crudo del origen nunca es la clave. interface/ la traduce a la frase que ve la persona. Puede ser el tipo de un fallo propio o un código propio del dominio.

*Ver también: Fallo tipado, FailureResponseRule\<T>, Frontera de error. Capítulo [5](05-data-flow.md).*

### Comprobante

Resultado de un caso de uso de otro dominio que una operación exige en su firma cuando no puede hacerse sin él. Solo lo construye el dominio que lo emite, de modo que la operación no puede ejecutarse si antes no ocurrió ese caso de uso (R48).

*Ver también: Consumer coordinador, Tabla entre dominios. Capítulo [5](05-data-flow.md).*

### Consumer coordinador

Consumer Rule que coordina casos de uso de varios dominios para una operación. Es miembro del dominio que posee la operación, se nombra por su caso de uso y nombra sus contratos por dominio: `<Caso><Dominio>ConsumerRule` (R49). Recibe los service rules que necesita, cada uno nombrado por su dominio, y coordina sin decidir: las reglas siguen en los services y las policies.

*Ver también: Consumer Rule, Comprobante, Tabla entre dominios. Capítulo [2](02-principles.md).*

### Efecto no atómico

Constancia que una operación deja en otro dominio después de hacer lo suyo, y que no puede condicionar su resultado: un registro de actividad, una métrica, un contador de uso. La escribe el service que posee la operación, solo con valores simples y a través de infra/; su fallo no rompe la operación y se registra en la frontera de error (R47).

*Ver también: Service Use, Tabla entre dominios. Capítulo [5](05-data-flow.md).*

### Modelo de lectura

Origin, adapter y data rule propios de un dominio con los que su service lee, a través de infra/, datos que otro dominio persiste. Describe solo lo que ese dominio necesita, nunca usa los elementos del otro dominio y no escribe (R44).

*Ver también: Referencia por identificador, Tabla entre dominios. Capítulo [5](05-data-flow.md).*

### Policy Rule

Regla de negocio pura que vive en core/rules/policies/. Recibe data rules y valores simples y devuelve data rules y valores simples. No accede a infra/, no tiene estado, no produce la respuesta universal y solo conoce los data rules de su dominio y los del shared kernel. Solo el service use la invoca (R41, R42, R43).

*Ver también: Service Use, Data Rule, rules/. Capítulo [5](05-data-flow.md).*

### Prueba de arquitectura

Prueba que recorre el código de producción para verificar las reglas de dependencia y de estructura, la lista del shared kernel, los pares declarados y el mensaje de los fallos. Vive en una carpeta propia de la zona de tests, fuera del espejo.

*Ver también: Shared kernel, Consumer coordinador. Capítulo [8](08-testing.md).*

### Tabla entre dominios

Las tres preguntas que deciden el mecanismo cuando una operación necesita algo de otro dominio: si solo lee, modelo de lectura; si lo que cambia allí se confirma o se deshace junto, caso atómico; si no, consumer coordinador, con comprobante si la operación no puede hacerse sin él, o efecto no atómico si solo deja constancia.

*Ver también: Modelo de lectura, Consumer coordinador, Comprobante, Efecto no atómico. Capítulo [5](05-data-flow.md).*
