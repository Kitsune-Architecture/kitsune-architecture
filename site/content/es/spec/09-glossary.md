---
title: "Glosario"
---
# Glosario

Este glosario reúne los términos técnicos propios de Kitsune y los conceptos arquitectónicos que se usan a lo largo del documento. Cada entrada termina con los términos relacionados y el capítulo donde el concepto se desarrolla en detalle.

Los términos se agrupan en tres secciones, cada una en orden alfabético: los fundamentales, los que entraron en la versión 2 y los que entraron en la versión 3.

## Términos fundamentales

### Adapter Use

Elemento de core/uses/adapters/ responsable de transformar un Origin Use en un Data Rule, y el crudo de un solo valor en un valor del lenguaje. En la escritura convierte el Data Rule en un origin de escritura, distinto del de lectura, con solo los campos que se escriben (R32). No tiene estado, no accede a infra/ y no toma decisiones de negocio. Es el único punto de transformación entre el dato crudo y lo que core/ entrega: todo lo que sale de infra/ hacia la respuesta pasa por él, sea cual sea la cantidad de datos. Lo que no puede convertir no lo inventa: lo declara.

*Ver también: Origin Use, Data Rule, Service Use. Capítulo [5](05-data-flow.md).*

### Archivo de arranque

El archivo de la raíz de la carpeta del código que arranca el sistema: `main.dart` en Dart, o los dos de Jaspr, `main.server.dart` y `main.client.dart`. Importa las capas, y ninguna lo importa a él (R54). No es el punto de entrada: ese es un elemento de interface/.

*Ver también: Capa, Punto de entrada. Capítulo [4](04-structure.md).*

### Barrel file

O **barril**. Archivo que actúa como único punto de acceso público a un contenedor. Re-exporta los elementos del contenedor que deben ser accesibles desde fuera. Todo contenedor con nombre tiene un barril, siempre, sin depender de cuántos hijos tenga. Su nombre sigue la misma regla posicional determinista que el resto de archivos del sistema.

*Ver también: Barril normal, Barril compuesto, Contenedor Genérico. Capítulo [3](03-containers.md).*

### Barril compuesto

Tipo de barril que, además de re-exportar elementos internos, contiene código principal propio.

Se usa cuando el contenedor tiene un elemento central identificable que actúa como punto de acceso, por ejemplo el widget raíz de la app, el router principal o el widget de un layout. También es un barril compuesto el archivo único de un contenedor con nombre: cuando tiene un solo archivo real, ese archivo es a la vez el elemento y el punto de acceso público, y no se crea un barril separado.

*Ver también: Barrel file, Barril normal. Capítulo [3](03-containers.md).*

### Barril normal

Tipo de barril que solo re-exporta elementos internos, sin contener código propio. Es el caso estándar para la gran mayoría de contenedores en Kitsune.

*Ver también: Barrel file, Barril compuesto. Capítulo [3](03-containers.md).*

### Capa

Uno de los tres contenedores de la raíz de la carpeta del código, en la forma fija. Un proyecto Kitsune tiene exactamente tres capas: configs/, core/ e interface/. Las capas son fijas y no se pueden agregar, renombrar ni fusionar. Cada capa tiene una responsabilidad global distinta: configuración técnica, lógica de negocio e interfaz con el exterior.

*Ver también: core/, configs/, interface/. Capítulo [3](03-containers.md).*

### configs/

Capa que contiene toda la configuración técnica global del sistema. De ella cuelgan directamente los contenedores que crea el proyecto, uno por tipo de configuración, y de cada uno, sus dominios. Ninguna lógica de negocio vive en configs/. No depende de ninguna capa (R55): la leen uses/, infra/ e interface/, y rules/ no (R31).

*Ver también: Capa, Estructura. Capítulo [4](04-structure.md).*

### Consumer Rule

Clase concreta que encapsula el caso de uso y actúa como la interfaz pública de core/ hacia interface/. Agrupa los métodos que interface/ puede invocar. Pide sus Service Rules en el constructor, y un injection le da los Service Uses que los implementan: nunca los instancia por su cuenta. Todo acceso de interface/ a core/ pasa por un Consumer Rule. Es un solo elemento con dos tipos, que viven en el mismo sitio y se crean igual: el uno a uno, que recibe el Service Use de su Service Rule y existe si interface/ lo usa, y el coordinador, que recibe los de varios (§2.3).

*Ver también: Service Rule, Injection, Punto de entrada, Consumer coordinador. Capítulo [5](05-data-flow.md).*

### container/

Nombre obligatorio del Contenedor Genérico. Todo contenedor terminal se llama exactamente container/, sin variaciones. Solo se crea cuando hay más de un archivo real que agrupar. No tiene barril propio.

*Ver también: Contenedor Genérico, Regla de invisibilidad. Capítulo [3](03-containers.md).*

### Contenedor

Concepto central de Kitsune. En Kitsune, todo es un contenedor: cualquier carpeta de la carpeta del código. Hay dos tipos: el contenedor con nombre y el genérico, container/. Capa, estructura y dominio son palabras que dicen el papel de un contenedor, no tipos distintos.

*Ver también: Contenedor con nombre, Contenedor Genérico, Forma fija. Capítulo [3](03-containers.md).*

### Contenedor Genérico

Uno de los dos tipos de contenedor. Siempre se llama container/. Es el nivel terminal: solo contiene archivos, nunca otros contenedores. No tiene barril propio: sus archivos se re-exportan desde el barril del contenedor que lo contiene. Solo se crea cuando hay más de un archivo real que agrupar; los archivos generados no cuentan.

*Ver también: container/, Regla de invisibilidad, Barrel file. Capítulo [3](03-containers.md).*


### core/

Capa que contiene toda la lógica de negocio, los contratos del dominio, las implementaciones concretas y el acceso a infraestructura. No conoce interface/, y su forma y su flujo son los mismos en frontend y en backend. Lo que no conoce ninguna tecnología es rules/; uses/ e infra/ son su implementación con una. No escribe frases para personas. Tiene tres contenedores fijos: rules/, uses/ e infra/.

*Ver también: rules/, uses/, infra/, Capa. Capítulo [4](04-structure.md).*

### Data Rule

Modelo de dominio limpio del sistema. Representa la entidad ya transformada desde el dato crudo. Es el tipo que viaja dentro del ResponseRule\<T> y el que interface/ recibe y consume. No tiene lógica de negocio, no accede a infra/, no depende de frameworks. Constructor privado, factories semánticas y, si se edita, copyWith. La forma guardada de sus valores vive en él.

*Ver también: Origin Use, Adapter Use, ResponseRule\<T>, Policy Rule. Capítulo [5](05-data-flow.md).*

### Dominio

Palabra para un contenedor con nombre que agrupa por lo que nombra: en rules/ y en uses/, un concepto del negocio; en infra/ y en configs/, lo que agrupa (tables/, log/, styles/). No es un tipo: sigue las reglas de todo contenedor con nombre. En core/ y configs/ cuelga siempre de una estructura (R2), y es del que hablan las reglas entre dominios. Puede contener sub-dominios. Ejemplos: auth/, tasks/, tables/, log/.

*Ver también: Estructura, Contenedor con nombre, Recursividad de Dominio. Capítulo [3](03-containers.md).*

### Estructura

Contenedor con nombre que agrupa elementos de un mismo tipo. En rules/ y uses/ son fijas; en infra/ y configs/ las crea el proyecto, y de cada una cuelgan sus dominios (R2); en interface/, si las hay, las nombra el proyecto. En el nombre de un elemento va en singular. Ejemplos: services/, data/, consumers/, policies/, responses/, components/, handlers/.

*Ver también: Dominio, Forma fija. Capítulo [3](03-containers.md).*

### FailureResponseRule\<T>

Subtipo de ResponseRule\<T> que representa una operación fallida. Envuelve un fallo tipado de la taxonomía (FailuresResponseRule), que interface/ resuelve por su tipo y, si la tiene, por su clave. El mensaje del fallo es técnico y opcional: sirve para el registro y nunca se muestra. Se retorna desde el Service Use cuando una operación falla, ya sea por un error de negocio o por una excepción capturada.

*Ver también: ResponseRule\<T>, SuccessResponseRule\<T>, resolve(), Fallo tipado, Clave de un fallo. Capítulo [5](05-data-flow.md).*

### infra/

Contenedor fijo de core/ que implementa el acceso a recursos externos: bases de datos, APIs externas, almacenamiento seguro. Es la única parte del sistema que accede directamente a estos recursos, incluidos los archivos, el reloj del sistema y el azar (R51), y no los entrega: da valores, tipos suyos, de un paquete puro o de formato. Solo los Service Uses acceden a infra/: ningún otro elemento del sistema la conoce. Sus estructuras se crean según las necesidades del proyecto.

*Ver también: core/, Service Use. Capítulo [4](04-structure.md).*

### Injection

Mecanismo que instancia el Consumer Rule con los Service Uses concretos que necesita y lo expone para que la lógica de interface/ pueda consumirlo. Vive en el único contenedor injections/ de interface/, a nivel global: interface/injections/ o, por ejemplo, interface/shared/injections/. Es el único lugar del sistema donde se decide qué implementación concreta de un Service Rule se usa. No contiene lógica de negocio ni condiciones: solo instancia y compone.

*Ver también: Consumer Rule, Service Use, Lógica. Capítulo [4](04-structure.md).*

### interface/

Capa que conecta el exterior con core/ sin que core/ sepa nada del exterior. Su forma interna la decide el proyecto, y la escribe en su mapa. Siempre contiene un contenedor injections/, a nivel global, y llega a core/ solo por los consumers. Nunca contiene lógica de negocio. Es quien habla con la persona, y por eso quien decide cómo decir un fallo.

*Ver también: Capa, core/, Injection, Punto de entrada. Capítulo [4](04-structure.md).*


### Kitsune

Arquitectura de organización estructural para proyectos de software. Su propósito es definir con precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con los demás, independientemente del lenguaje, el framework o la tecnología utilizada.

*Ver también: Contenedor. Capítulo [1](01-introduction.md).*

### Nomenclatura posicional

Regla central de Kitsune para nombrar las piezas de un proyecto: archivos, barriles, clases, y los métodos y funciones que devuelven una pieza. El nombre se construye leyendo la ruta desde el elemento hacia afuera: el primer segmento es el contenedor más inmediato y los segmentos siguientes son los contenedores que lo contienen, hacia afuera. Archivos, barriles y clases llevan siempre cada contenedor hasta el del primer nivel de core/ o de interface/ (en configs/, hasta configs/), sin saltarse ninguno, exista o no otro con el mismo nombre; en interface/, un contenedor que agrupa un tipo de elementos entra solo como el tipo del elemento que es el archivo, y en su propio barril, y lo demás llega hasta el primer nivel (R39, R53); los métodos, que solo tienen que distinguirse dentro de su clase, añaden segmentos hasta que el nombre es unívoco. Los datos y las acciones se nombran como se dicen en el idioma del código, y lo que nombra la tecnología o la fuente de datos se respeta.

*Ver también: Regla de unicidad, Barrel file. Capítulo [6](06-naming.md).*

### Origin Use

Elemento de core/uses/origins/ que almacena el dato crudo tal como regresa de infra/, sin ninguna transformación. Refleja la estructura de la fuente de datos externa (tabla de base de datos, respuesta de API). Es la fuente de verdad del dato externo dentro del sistema antes de ser transformado por el Adapter Use.

*Ver también: Adapter Use, Data Rule, Service Use, infra/. Capítulo [5](05-data-flow.md).*

### Punto de entrada

Elemento de interface/ que inicia el flujo de datos. Recibe la acción o la petición del exterior, se la pasa a la lógica, que invoca el consumer a través del injection, y entrega lo que vuelve. No implementa lógica de negocio. En frontend suele ser la misma pieza que la lógica; en backend es una ruta, un comando o un oyente de mensajes.

*Ver también: Lógica, Consumer Rule, Injection, ResponseRule\<T>, Archivo de arranque. Capítulo [5](05-data-flow.md).*

### Recursividad de Dominio

Un dominio puede contener otros dominios (sub-dominios), tan hondo como el negocio lo pida. Solo se justifica cuando existe una distinción funcional clara entre los sub-dominios, no por tamaño ni por conveniencia organizativa.

*Ver también: Dominio. Capítulo [3](03-containers.md).*

### Regla de invisibilidad

Los archivos generados automáticamente por herramientas (por ejemplo, en Dart, .g.dart, .freezed.dart o .mocks.dart) son invisibles a efectos estructurales en Kitsune: no cuentan para determinar si se necesita container/ ni para decidir si un contenedor padre necesita barril. Siguen existiendo en el disco, y por eso un contenedor con un solo archivo propio sigue siendo una carpeta.

*Ver también: container/, Barrel file. Capítulo [3](03-containers.md).*

### Regla de unicidad

Un nombre de archivo o barril es válido en Kitsune si y solo si identifica de forma unívoca su posición en el sistema, sin necesidad de conocer su ruta completa. En interface/, donde los contenedores que agrupan un tipo no entran en los nombres de lo que vive más hondo, se comprueba además que dos archivos no se llamen igual (R53). La unicidad no se consigue añadiendo niveles cuando aparece un nombre repetido: el nombre lleva desde el principio la cadena completa de su posición, y por eso un homónimo en otra rama no obliga a renombrar nada.

*Ver también: Nomenclatura posicional. Capítulo [6](06-naming.md).*

### resolve()

Método del tipo ResponseRule\<T> que ejecuta una de dos funciones según el subtipo del resultado. Recibe dos parámetros nombrados: onSuccess (invocado si es SuccessResponseRule) y onFailure (invocado si es FailureResponseRule). Es la única forma autorizada de consumir un ResponseRule\<T> en Kitsune: no se usa el pattern matching nativo del lenguaje.

*Ver también: ResponseRule\<T>, SuccessResponseRule\<T>, FailureResponseRule\<T>. Capítulo [5](05-data-flow.md).*

### ResponseRule\<T>

Tipo algebraico universal de retorno de todos los Service Uses. Tiene dos subtipos concretos: SuccessResponseRule\<T> para operaciones exitosas con dato, y FailureResponseRule\<T> para operaciones fallidas con un fallo tipado. Su mensaje, cuando lo lleva, es técnico. Se resuelve con el método resolve() usando los parámetros nombrados onSuccess y onFailure. Un Consumer coordinador la lleva sin construirla con andThen(), que pide la operación siguiente solo si esta salió bien, y map(), que cambia el dato de un éxito (§5.2.7).

*Ver también: SuccessResponseRule\<T>, FailureResponseRule\<T>, Unit, resolve(). Capítulo [5](05-data-flow.md).*

### rules/

Contenedor fijo de core/ que contiene las abstracciones del dominio: contratos, modelos, reglas de negocio puras y tipos algebraicos de respuesta. Es el núcleo más puro de Kitsune: no importa ningún framework ni detalle de implementación. Tiene cinco estructuras fijas: responses/, data/, policies/, services/ y consumers/.

*Ver también: core/, uses/, Service Rule, Consumer Rule, Data Rule, Policy Rule. Capítulo [4](04-structure.md).*

### Service Rule

Contrato abstracto que define las operaciones que toda implementación concreta de un servicio debe cumplir: una tarea o varias de su dominio. Tiene al menos un Service Use, y puede tener varios, uno por implementación (R33). Vive en core/rules/services/. No tiene lógica ni estado: es una clase abstracta pura. El Consumer Rule depende del Service Rule, no del Service Use, lo que permite cambiar la implementación sin afectar al consumer.

*Ver también: Service Use, Consumer Rule, rules/. Capítulo [5](05-data-flow.md).*

### Service Use

Implementación concreta del Service Rule. Vive en core/uses/services/. Coordina infra/, Origin Use y Adapter Use para ejecutar la operación, y consulta las Policy Rules cuando hay una decisión de negocio. Siempre retorna ResponseRule\<T>: nunca lanza excepciones hacia afuera. Es el único elemento del sistema que accede directamente a infra/ y, fuera de policies/, el único que invoca policy rules. Implementa un solo Service Rule y no recibe nada al crearse: toma él mismo su infra/ (R52). Si crece mucho, se divide en otros services, cada uno con su contrato.

*Ver también: Service Rule, Origin Use, Adapter Use, Policy Rule, infra/, ResponseRule\<T>. Capítulo [5](05-data-flow.md).*

### shared/

Nombre habitual del contenedor de interface/ que reúne lo global: lo que se usa desde varias piezas de interface/ o desde toda ella. La Base no lo exige ni fija su nombre: dónde vive lo global y qué es global lo decide el proyecto. Puede contener el contenedor injections/, si el proyecto no lo pone directamente en interface/. No contiene lógica de negocio. No es el shared kernel, que pertenece a core/.

*Ver también: Injection, Lógica, interface/. Capítulo [4](04-structure.md).*

### SuccessResponseRule\<T>

Subtipo de ResponseRule\<T> que representa una operación exitosa. Contiene el dato resultado de tipo T y un mensaje técnico opcional, que no se muestra. Se retorna desde el Service Use cuando la operación se completa correctamente.

*Ver también: ResponseRule\<T>, FailureResponseRule\<T>, resolve(). Capítulo [5](05-data-flow.md).*

### Unit

Tipo centinela sin payload usado como parámetro de ResponseRule\<T> cuando una operación no retorna datos. Reemplaza void y Future\<void> como tipo de retorno de operaciones sin resultado: eliminar, actualizar sin retorno. Se usa como ResponseRule\<Unit>.

*Ver también: ResponseRule\<T>, SuccessResponseRule\<T>. Capítulo [5](05-data-flow.md).*

### uses/

Contenedor fijo de core/ que contiene las implementaciones concretas de los contratos definidos en rules/. Tiene tres estructuras fijas: services/ (Service Uses), origins/ (Origin Uses) y adapters/ (Adapter Uses). Todo lo que está en uses/ depende de rules/, nunca al revés.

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

Punto único donde una excepción se convierte en un fallo tipado. Está en el service use. Lo capturado de un recurso externo se registra aquí y no viaja en el fallo.

*Ver también: Fallo tipado, Service Use. Capítulo [5](05-data-flow.md).*

### Lógica

Pieza de interface/ que coordina consumers. En frontend, además, aloja el estado de la interfaz; en backend es pura orquestación. Su contenedor, su nombre y dónde vive los decide el proyecto: junto a la pieza que la usa, o con lo global de la capa si la usan varias. En la versión 2 era el contenedor logic/.

*Ver también: Punto de entrada, Consumer Rule, Injection. Capítulo [4](04-structure.md).*

### Operación continua

Operación que entrega un flujo de respuestas universales a lo largo del tiempo, en lugar de un único resultado. Cada emisión es un ResponseRule\<T>.

*Ver también: ResponseRule\<T>, Lógica. Capítulo [5](05-data-flow.md).*

### Presenter

Pieza de interface/ en un backend que convierte un data rule en la forma que espera el cliente externo. Mantiene el data rule agnóstico del transporte. Su ubicación la decide el proyecto. En un frontend no existe: la vista lee el data rule directamente.

*Ver también: Data Rule, interface/. Capítulo [5](05-data-flow.md).*

### Referencia por identificador

Regla de aislamiento entre dominios: un data rule referencia entidades de otros dominios por su identificador y nunca embebe su data rule.

*Ver también: Shared kernel, Data Rule. Capítulo [5](05-data-flow.md).*

### Shared kernel

Declaración común y acotada de los conceptos verdaderamente transversales: sin estado, sin identidad propia, idénticos para todos sus usuarios y sin conocer a ningún dominio que no sea del kernel. No es un contenedor: cada concepto sigue siendo su propio dominio y se declara como kernel en una lista del proyecto, cada uno con su porqué. Solo tiene data rules y policies, nunca un service, un consumer, un origin, un adapter ni infraestructura (R50): comparte datos y reglas puras, nunca operaciones. Pertenece a core/rules/: sus data rules están en core/rules/data/ y sus policies en core/rules/policies/, como las de cualquier dominio. Solo cuenta en R38 y R43; ningún service importa a otro, sea o no del kernel. No tiene relación con lo global de interface/.

*Ver también: Referencia por identificador, Dominio. Capítulo [5](05-data-flow.md).*

## Términos incorporados en la versión 3

### Agrupación

Contenedor con nombre que, dentro de un dominio, agrupa elementos por categoría y no por un concepto del negocio: reader/, writer/, buttons/. Sigue las mismas reglas que cualquier contenedor con nombre, y su nombre entra en el de lo que contiene.

*Ver también: Dominio, Contenedor con nombre. Capítulo [3](03-containers.md).*

### Caso abierto

Caso que no cubre ninguna regla de la Base ni la forma recomendada que sigue el proyecto. El proyecto lo resuelve sin contradecir ninguna regla, lo declara en `openCases` de su `kitsune.json`, con la solución y su porqué, y se recomienda enviarlo a Kitsune en un *issue*. Se cierra cuando Kitsune publica la solución o contesta con la regla que ya lo cubría. No es una excepción: una excepción incumple una regla (§1.4.1, §8.4).

*Ver también: kitsune.json, Prueba de arquitectura. Capítulo [1](01-introduction.md).*

### Caso atómico

Operación de un service use que escribe también en otro dominio dentro de su misma transacción: las dos escrituras se confirman o se revierten juntas (§5.9). Es el único caso en que un service usa las policies y el adapter de otro dominio, nunca su service, y se declara en la lista `atomic` de `kitsune.json` (R35).

*Ver también: Service Use, Consumer coordinador, Efecto no atómico, Tabla entre dominios. Capítulo [5](05-data-flow.md).*

### Clave de un fallo

Dato opcional que un fallo lleva cuando tiene que decir algo más que su tipo. La define core/, que la interpreta a partir de la respuesta del origen en la frontera de error; el texto o el código crudo del origen nunca es la clave. interface/ la traduce a la frase que ve la persona. Puede ser el tipo de un fallo propio o un código propio del dominio.

*Ver también: Fallo tipado, FailureResponseRule\<T>, Frontera de error. Capítulo [5](05-data-flow.md).*

### Comprobante

Resultado de un caso de uso de otro dominio que una operación exige en su firma cuando no puede hacerse sin él. Solo lo construye el dominio que lo emite, de modo que la operación no puede ejecutarse si antes no ocurrió ese caso de uso (R48).

*Ver también: Consumer coordinador, Tabla entre dominios. Capítulo [5](05-data-flow.md).*

### Consumer coordinador

Uno de los dos tipos de Consumer Rule, no un elemento aparte: el que coordina varios services, de su dominio o de otros, para una operación: pide a uno lo que necesita y se lo pasa como parámetro al método del siguiente. Vive en core/rules/consumers/, en el contenedor del dominio que posee la operación, y lo crea un injection como al uno a uno. Se nombra por su caso de uso y nombra sus contratos por su service: `<Caso><Dominio>ConsumerRule` (R49). Recibe los service uses de los service rules que necesita, cada uno nombrado por su service, y coordina sin tomar decisiones de negocio: las reglas siguen en los services y las policies. No crea respuestas: lleva las que recibe, y si un paso falla se detiene, salvo que la operación principal pueda hacerse sin él (§5.8.2).

*Ver también: Consumer Rule, Comprobante, Tabla entre dominios. Capítulo [2](02-principles.md).*

### Contenedor con nombre

Uno de los dos tipos de contenedor: cualquier carpeta que no es container/. Siempre tiene barril. Puede anidar más contenedores con nombre, tantos niveles como haga falta, y todos son iguales. Sus archivos propios: uno solo, que es su barril compuesto, o dos o más en su container/, que es el último nivel; los archivos generados no cuentan. Su nombre entra en el de todo lo que vive dentro. Reemplaza a los tipos Capa, Sub-capa, Estructura, Dominio y Nombre de la versión 2: Capa, Estructura y Dominio pasan a ser palabras para el papel de un contenedor, y Sub-capa y Nombre desaparecen.

*Ver también: Contenedor, Contenedor Genérico, Forma fija. Capítulo [3](03-containers.md).*

### Efecto no atómico

Constancia que una operación deja en otro dominio después de hacer lo suyo, y que no puede condicionar su resultado: un registro de actividad, una métrica, un contador de uso. La escribe el service que posee la operación, solo con valores simples y a través de infra/; su fallo no rompe la operación y se registra en la frontera de error (R47).

*Ver también: Service Use, Tabla entre dominios. Capítulo [5](05-data-flow.md).*

### Forma fija

Lo que todo proyecto Kitsune tiene igual: las tres capas; en core/, rules/, uses/ e infra/; en rules/ y uses/, sus estructuras; en interface/, un solo contenedor injections/, a nivel global. También los barriles de esos contenedores y los dos archivos de la respuesta universal, con sus nombres (sin la extensión, que es la del lenguaje). No se renombra y no se quita, y a la raíz, a core/, a rules/ y a uses/ no se les añade nada a su nivel (R1). Debajo, en core/ y configs/, de cada estructura cuelgan sus dominios (R2), e interface/ se organiza como el proyecto necesite (R3).

*Ver también: Capa, Estructura, Contenedor con nombre. Capítulo [3](03-containers.md).*

### Forma recomendada

Manera de organizar interface/ que Kitsune publica para un tipo de interfaz, como Kitsune para pantallas. Se sigue, no se impone: el proyecto que la sigue copia su mapa y lo dice en la nota de `interface` de su `kitsune.json`. Cita las reglas de la Base por su número y no las cambia (§4.4.2).

*Ver también: Mapa de interface/, kitsune.json, interface/. Capítulo [4](04-structure.md).*

### kitsune.json

Archivo en la raíz de todo proyecto Kitsune. Dice qué versión de la Base sigue (`base`) y el idioma del proyecto (`language`): el de sus frases, el de los comentarios del código y el de su historial de git, tiene una nota por capa que dice quién fija su forma, y lleva el mapa de interface/: qué es cada contenedor, qué contiene y para qué sirve, y cuál es el de lo global. De configs/ y de core/ solo dice lo que crea el proyecto donde la Base fija la forma: qué guarda cada contenedor de configs/ y qué recurso es cada estructura de infra/. Lleva también las listas que leen las pruebas de arquitectura (los paquetes, el shared kernel, los pares, los comprobantes, el inventario de los data rules y las excepciones) y los casos abiertos, cada una con su porqué. Las claves las fija la Base, en su esquema; los valores, el proyecto; ninguna desactiva una regla. Lo leen las pruebas de arquitectura y quien llega al proyecto, persona o agente; no lo lee el código.

*Ver también: Mapa de interface/, interface/, Injection, Prueba de arquitectura. Capítulo [8](08-testing.md).*

### Mapa de interface/

La forma que el proyecto eligió para interface/ (R3), escrita en kitsune.json: cada contenedor, por su nombre, si agrupa un tipo de elementos (y cuál) o nombra una cosa, qué contiene, si sus elementos pueden tener carpetas propias y para qué sirve. Las pruebas comprueban interface/ contra él: lo que el mapa no tiene donde está falla, y lo que permite y el proyecto no usa, no. Cambia a propósito: quien cambia la forma de interface/ cambia el mapa (§8.5).

*Ver también: kitsune.json, interface/, Prueba de arquitectura. Capítulo [8](08-testing.md).*

### Modelo de lectura

Origin, adapter y data rule propios de un dominio con los que su service lee, a través de infra/, datos que otro dominio persiste. Describe solo lo que ese dominio necesita, nunca usa los elementos del otro dominio y no escribe (R44).

*Ver también: Referencia por identificador, Tabla entre dominios. Capítulo [5](05-data-flow.md).*

### Policy Rule

Regla de negocio pura que vive en core/rules/policies/. Recibe data rules y valores simples y devuelve data rules y valores simples. No accede a infra/, no tiene estado, no produce la respuesta universal y solo conoce los data rules y las policies de su dominio y los del shared kernel. Fuera de policies/, solo el service use la invoca (R41, R42, R43).

*Ver también: Service Use, Data Rule, rules/. Capítulo [5](05-data-flow.md).*

### Prueba de arquitectura

Prueba que recorre el código de producción para verificar las reglas de dependencia y de estructura, la lista del shared kernel, los pares declarados y el mensaje de los fallos. Vive en una carpeta propia de la zona de tests, fuera del espejo.

*Ver también: Shared kernel, Consumer coordinador. Capítulo [8](08-testing.md).*

### Tabla entre dominios

Las tres preguntas que deciden el mecanismo cuando una operación necesita algo de otro dominio: si solo lee, modelo de lectura; si lo que cambia allí se confirma o se deshace junto, caso atómico; si no, consumer coordinador, con comprobante si la operación no puede hacerse sin él, o efecto no atómico si solo deja constancia.

*Ver también: Modelo de lectura, Consumer coordinador, Comprobante, Efecto no atómico. Capítulo [5](05-data-flow.md).*

### Valor simple

Valor del lenguaje que no es un tipo de un dominio: un texto, un número, una fecha, o una lista o un registro de ellos. Es lo que cruza donde un data rule no puede: hacia infra/, hacia otro dominio, o de interface/ a una policy.

*Ver también: Data Rule, Policy Rule, Efecto no atómico. Capítulo [5](05-data-flow.md).*
