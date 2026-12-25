---
title: "Glosario"
---
# Glosario

Este glosario reúne los términos técnicos propios de Kitsune y los conceptos arquitectónicos que se usan a lo largo del documento. Cada entrada incluye una referencia al capítulo donde el concepto se desarrolla en detalle.

Los términos están ordenados alfabéticamente. Los términos en cursiva dentro de las definiciones tienen su propia entrada en el glosario.

**A**

**Adapter Use**

Elemento de core/uses/adapters/ responsable de transformar un Origin Use en un Data Rule, o viceversa. No tiene estado, no accede a infra/ y no toma decisiones de negocio. Es el único punto de transformación entre el dato crudo y el modelo de dominio.

*Ver también: Origin Use, Data Rule, Service Use*

**ResponseRule\<T>**

Tipo algebraico universal de retorno de todos los Service Uses. Tiene dos subtipos concretos: SuccessResponseRule\<T> para operaciones exitosas con dato, y FailureResponseRule\<T> para operaciones fallidas con mensaje de error. Se resuelve con el método .resolve() usando los parámetros nombrados onSuccess y onFailure.

*Ver también: SuccessResponseRule, FailureResponseRule, Unit, .resolve()*

**B**

**Tipo de barrel file que además de re-exportar elementos internos contiene código principal propio.**

Se usa cuando el contenedor tiene un elemento central identificable que actúa como punto de entrada, por ejemplo el widget raíz de la app, el router principal o el widget de un layout. También es un barril compuesto el archivo único de un Dominio o Nombre: cuando la posición tiene un solo archivo real, ese archivo es a la vez el elemento y el punto de acceso público, y no se crea un barril separado. El barril separado solo aparece con container/, es decir dos o más archivos reales.

Tipo de barrel file que además de re-exportar elementos internos contiene código principal propio. Se usa cuando el contenedor tiene un elemento central identificable que actúa como punto de entrada por ejemplo, el widget raíz de la app, el router principal o el widget de un layout.

*Ver también: Barrel file, Barrel normal*

**Barrel file**

Archivo que actúa como único punto de acceso público a un contenedor. Re-exporta los elementos del contenedor que deben ser accesibles desde fuera. Todo contenedor excepto el Genérico tiene un barrel file, siempre, sin depender de cuántos hijos tenga. Su nombre sigue la misma regla posicional determinista que el resto de archivos del sistema.

*Ver también: Barrel normal, Barrel compuesto, Contenedor Genérico*

**Barrel normal**

Tipo de barrel file que solo re-exporta elementos internos, sin contener código propio. Es el caso estándar para la gran mayoría de contenedores en Kitsune.

*Ver también: Barrel file, Barrel compuesto*

**C**

**Capa**

Primer nivel de la jerarquía Kitsune. Un proyecto Kitsune tiene exactamente tres capas: configs/, core/ e interface/. Las capas son fijas y no se pueden agregar, renombrar ni fusionar. Cada capa tiene una responsabilidad global distinta: configuración técnica, lógica de negocio e interfaz con el exterior.

*Ver también: Sub-capa, core/, configs/, interface/*

**Kitsune**

Kitsune es una arquitectura de organización estructural para proyectos de software. Su propósito es definir con precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con los demás, independientemente del lenguaje, framework o tecnología utilizada.

*Ver también: Contenedor*

**configs/**

Capa que contiene toda la configuración técnica global del sistema. A diferencia de core/ e interface/, configs/ no tiene Sub-capas sus contenedores son directamente de tipo Estructura. Ninguna lógica de negocio vive en configs/.

*Ver también: Capa, Estructura*

**Consumer Rule**

Clase que encapsula el caso de uso de un dominio y actúa como la interfaz pública de core/ hacia interface/. Agrupa los métodos del dominio que interface/ puede invocar. Recibe el Service Rule como dependencia en el constructor nunca lo instancia por su cuenta. Todo acceso de interface/ a core/ pasa por un Consumer Rule.

*Ver también: Service Rule, Injection, Punto de entrada*

**container/**

Nombre obligatorio del Contenedor Genérico. Todo contenedor terminal de la jerarquía se llama exactamente container/, sin variaciones. Solo se crea cuando hay más de un archivo real que agrupar. No tiene barrel file propio.

*Ver también: Contenedor Genérico, Regla de invisibilidad*

**Contenedor**

Concepto central de Kitsune. En Kitsune, todo es un contenedor: las capas son contenedores, las sub-capas son contenedores, los dominios son contenedores. Un contenedor es cualquier carpeta del proyecto que tenga un tipo definido, una posición fija en la jerarquía y reglas propias que gobiernen su contenido.

*Ver también: Capa, Sub-capa, Estructura, Dominio, Nombre, Contenedor Genérico*

**Contenedor Genérico**

Sexto y último tipo de contenedor en la jerarquía Kitsune. Siempre se llama container/. Es el nivel terminal: solo contiene archivos, nunca otras carpetas. No tiene barrel file propio sus archivos se re-exportan desde el barrel del contenedor padre. Solo se crea cuando hay más de un archivo real que agrupar; los archivos generados no cuentan.

*Ver también: container/, Regla de invisibilidad, Barrel file*

**Contenedor Nombre**

Quinto tipo de contenedor en la jerarquía Kitsune. Representa una variante específica dentro de un Dominio. Agrupa un Contenedor Genérico o sub-Dominios que son variantes del mismo concepto. Tiene barrel file siempre, como todo contenedor salvo el Genérico. Ejemplos: primary/, flat/, error/ dentro de buttons/ o cards/.

*Ver también: Dominio, Contenedor Genérico*

**core/**

Capa que contiene toda la lógica de negocio, los contratos del dominio, las implementaciones concretas y el acceso a infraestructura. Es completamente independiente de interface/ y del framework utilizado. Tiene tres Sub-capas fijas: rules/, uses/ e infra/.

*Ver también: rules/, uses/, infra/, Capa*

**D**

**Data Rule**

Modelo de dominio limpio del sistema. Representa la entidad ya transformada desde el dato crudo. Es el tipo que viaja dentro del ResponseRule\<T> y el que interface/ recibe y consume. No tiene lógica de negocio, no accede a infra/, no depende de frameworks. Constructor privado, factories semánticas y copyWith.

*Ver también: Origin Use, Adapter Use, ResponseRule\<T>*

**Dominio**

Cuarto tipo de contenedor en la jerarquía Kitsune. Agrupa elementos de un mismo concepto de negocio. Sus nombres son definidos libremente por el equipo con criterios funcionales, nunca técnicos. Es el único tipo de contenedor que puede contener otro del mismo tipo (recursividad). Ejemplos: auth/, tasks/, payments/, buttons/, cards/.

*Ver también: Estructura, Nombre, Contenedor Genérico*

**E**

**Estructura**

Tercer tipo de contenedor en la jerarquía Kitsune. Agrupa elementos del mismo tipo funcional dentro de una Sub-capa. Sus nombres son fijos y predefinidos por Kitsune para core/. En infra/ e interface/ se crean según las necesidades del proyecto. Ejemplos: services/, data/, consumers/, responses/, components/, routers/, handlers/.

*Ver también: Sub-capa, Dominio*

**F**

**FailureResponseRule\<T>**

Subtipo de ResponseRule\<T> que representa una operación fallida. Contiene un mensaje de error obligatorio y un código de error opcional. Se retorna desde el Service Use cuando una operación falla, ya sea por un error de negocio o por una excepción capturada.

*Ver también: ResponseRule\<T>, SuccessResponseRule\<T>, .resolve()*

**I**

**infra/**

Sub-capa de core/ que implementa el acceso a recursos externos: bases de datos, APIs externas, almacenamiento seguro. Es la única parte del sistema que accede directamente a estos recursos. Solo los Service Uses acceden a infra/ ningún otro elemento del sistema la conoce. Sus estructuras se crean según las necesidades del proyecto.

*Ver también: core/, Service Use*

**Injection**

Mecanismo en interface/shared/injections/ que instancia el Consumer Rule con el Service Use concreto y lo expone para que el punto de entrada pueda consumirlo. Es el único lugar del sistema donde se decide qué implementación concreta de un Service Rule se usa. No contiene lógica de negocio ni condiciones solo instancia y compone.

*Ver también: Consumer Rule, Service Use, Punto de entrada*

**interface/**

Capa que conecta el exterior con core/ sin que core/ sepa nada del exterior. Su estructura interna varía según la tecnología y el tipo de proyecto. Siempre contiene una sub-capa shared/ con los injections. Nunca contiene lógica de negocio.

*Ver también: Capa, core/, Injection, Punto de entrada*

**J**

**Jerarquía de contenedores**

La secuencia estricta de los seis tipos de contenedor en Kitsune: Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico. Cada tipo solo puede existir dentro del tipo que le precede. No se pueden saltar niveles ni invertir el orden. La única excepción es el Dominio, que puede contener otro Dominio.

*Ver también: Contenedor, Capa, Sub-capa, Estructura, Dominio, Nombre, Contenedor Genérico*

**N**

**Nomenclatura posicional**

Regla central de Kitsune para nombrar archivos, barrel files, clases y métodos. El nombre se construye leyendo la jerarquía desde el elemento hacia afuera: el primer segmento es el contenedor más inmediato y los segmentos siguientes son los contenedores padre en orden ascendente. Se usan tantos niveles como sean necesarios para que el nombre sea unívoco en todo el proyecto.

*Ver también: Regla de unicidad, Barrel file*

**O**

**Origin Use**

Elemento de core/uses/origins/ que almacena el dato crudo tal como regresa de infra/, sin ninguna transformación. Refleja la estructura de la fuente de datos externa (tabla de base de datos, respuesta de API). Es la fuente de verdad del dato externo dentro del sistema antes de ser transformado por el Adapter Use.

*Ver también: Adapter Use, Data Rule, Service Use, infra/*

**P**

**Punto de entrada**

Elemento de interface/ que inicia el flujo de datos. Recibe la acción del exterior, invoca el consumer correspondiente a través del injection y procesa la respuesta. No implementa lógica de negocio. Su forma concreta varía según la tecnología y el tipo de proyecto en frontend coordina el estado de la UI, en backend orquesta la respuesta al cliente.

*Ver también: Consumer Rule, Injection, ResponseRule\<T>*

**R**

**Recursividad de Dominio**

Propiedad única del contenedor Dominio que le permite contener otros Dominios (sub-Dominios). Es el único tipo de contenedor en Kitsune que puede contener otro del mismo tipo. Solo se justifica cuando existe una distinción funcional clara entre los sub-Dominios no por tamaño ni por conveniencia organizativa.

*Ver también: Dominio*

**Regla de invisibilidad**

Los archivos generados automáticamente por herramientas (.g.dart, .freezed.dart, .mocks.dart, etc.) son invisibles a efectos estructurales en Kitsune: no cuentan para determinar si se necesita container/, no cuentan para decidir si un contenedor padre necesita barrel file.

*Ver también: container/, Barrel file*

**Regla de unicidad**

Un nombre de archivo o barrel file es válido en Kitsune si y solo si identifica de forma unívoca su posición en el sistema, sin necesidad de conocer su ruta completa. Si el nombre es ambiguo porque existe otro archivo con el mismo nombre en otra posición se añaden niveles posicionales hasta que sea unívoco.

*Ver también: Nomenclatura posicional*

**resolve()**

Método del tipo ResponseRule\<T> que ejecuta una de dos funciones según el subtipo del resultado. Recibe dos parámetros nombrados: onSuccess (invocado si es SuccessResponseRule) y onFailure (invocado si es FailureResponseRule). Es la única forma autorizada de consumir un ResponseRule\<T> en Kitsune no se usa pattern matching nativo del lenguaje.

*Ver también: ResponseRule\<T>, SuccessResponseRule, FailureResponseRule*

**rules/**

Sub-capa de core/ que contiene las abstracciones del dominio: contratos, modelos y tipos algebraicos de respuesta. Es el núcleo más puro de Kitsune: no importa ningún framework ni detalle de implementación. Tiene cuatro Estructuras fijas: responses/, data/, services/, consumers/.

*Ver también: core/, uses/, Service Rule, Consumer Rule, Data Rule*

**S**

**Service Rule**

Contrato abstracto que define las operaciones que toda implementación concreta de un servicio debe cumplir. Vive en core/rules/services/. No tiene lógica ni estado es una clase abstracta pura. El Consumer Rule depende del Service Rule, no del Service Use, lo que permite cambiar la implementación sin afectar al consumer.

*Ver también: Service Use, Consumer Rule, rules/*

**Service Use**

Implementación concreta del Service Rule. Vive en core/uses/services/. Coordina infra/, Origin Use y Adapter Use para ejecutar la operación. Siempre retorna ResponseRule\<T> nunca lanza excepciones hacia afuera. Es el único elemento del sistema que accede directamente a infra/.

*Ver también: Service Rule, Origin Use, Adapter Use, infra/, ResponseRule\<T>*

**Sub-capa**

Segundo nivel de la jerarquía Kitsune. División interna de una Capa. Sus nombres son fijos y predefinidos por Kitsune. En core/: rules/, uses/, infra/. En interface/: varían según el tipo de proyecto y la tecnología utilizada, pero siempre incluyen shared/.

*Ver también: Capa, Estructura*

**SuccessResponseRule\<T>**

Subtipo de ResponseRule\<T> que representa una operación exitosa. Contiene el dato resultado de tipo T y un mensaje opcional. Se retorna desde el Service Use cuando la operación se completa correctamente.

*Ver también: ResponseRule\<T>, FailureResponseRule\<T>, .resolve()*

**U**

**Unit**

Tipo centinela sin payload usado como parámetro de ResponseRule\<T> cuando una operación no retorna datos. Reemplaza void y Future\<void> como tipo de retorno de operaciones sin resultado: eliminar, actualizar sin retorno. Se usa como ResponseRule\<Unit>.

*Ver también: ResponseRule\<T>, SuccessResponseRule*

**uses/**

Sub-capa de core/ que contiene las implementaciones concretas de los contratos definidos en rules/. Tiene tres Estructuras fijas: services/ (Service Uses), origins/ (Origin Uses) y adapters/ (Adapter Uses). Todo lo que está en uses/ depende de rules/ nunca al revés.

*Ver también: core/, rules/, Service Use, Origin Use, Adapter Use*

## Términos incorporados en la versión 2

**Compensación**

Patrón para operaciones que cruzan recursos sin una transacción común: ante un fallo se deshace explícitamente el efecto del lado no transaccional. Ver también: Transacción, Service Use.

**Fallo tipado**

Clase de la taxonomía de fallos que vive en responses/, con casos como no encontrado, validación, conflicto, no autorizado o error de infraestructura. FailureResponseRule envuelve uno de ellos. Ver también: ResponseRule\<T>, Frontera de error.

**Firewall de agnosticismo**

Papel que cumple el Adapter Use: desde él hacia arriba, ningún elemento conoce la fuente ni el framework. Ver también: Adapter Use, Origin Use.

**Frontera de error**

Punto único donde una excepción se convierte en un fallo tipado. Está en uses/, principalmente en el service use. Ver también: Fallo tipado, Service Use.

**logic/**

Contenedor de interface/ que coordina consumers y, en frontend, aloja el estado de presentación. Existe en dos alcances: global en shared/ y propio en una página o layout. Ver también: Consumer Rule, Injection.

**Operación continua**

Operación que entrega un flujo de respuestas universales a lo largo del tiempo, en lugar de un único resultado. Cada emisión es un ResponseRule\<T>. Ver también: ResponseRule\<T>, logic/.

**Presenter**

Elemento de interface/ que convierte un data rule en la forma que espera el cliente externo. Mantiene el data rule agnóstico del transporte. Ver también: Data Rule, interface/.

**Referencia por identificador**

Regla de aislamiento entre dominios: un data rule referencia entidades de otros dominios por su identificador y nunca embebe su data rule. Ver también: Shared kernel, Data Rule.

**Shared kernel**

Ubicación común y acotada dentro de rules/data/ para los value objects verdaderamente transversales. Ver también: Referencia por identificador, Dominio.
