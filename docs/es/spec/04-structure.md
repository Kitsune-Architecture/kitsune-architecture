---
title: "4. Estructura del Proyecto"
---
# 4. Estructura del Proyecto

Este capítulo muestra cómo se ve físicamente un proyecto Kitsune. Los árboles de directorios representan la estructura mínima obligatoria desde el primer día, no el estado final de un proyecto maduro, sino el punto de partida correcto para cualquier proyecto, independientemente de su tamaño.

La estructura no cambia según el contexto: un proyecto pequeño y uno complejo arrancan con exactamente la misma jerarquía. Lo que crece con el tiempo es el contenido dentro de los contenedores, no la estructura que los contiene.

## 4.1 Raíz del proyecto

Todo proyecto Kitsune parte de la misma raíz, independientemente de si es frontend o backend:

```text
lib/
├── configs/
├── core/
├── interface/
└── main.lang (o archivo principal)
```

Las tres capas y el punto de entrada son los únicos elementos permitidos en la raíz. No se agregan carpetas adicionales al mismo nivel que configs/, core/ e interface/. Todo el código del proyecto vive dentro de una de estas tres capas.

**Main.lang** es el único archivo permitido en la raíz, junto con los archivos o carpetas que el framework requiera explícitamente en ese nivel. Ningún archivo de lógica, configuración o dominio vive fuera de las capas.

> [!WARNING]
>
> **Regla de la raíz**
>
> No se agregan capas. No se renombran capas. No se fusionan capas.
>
> La raíz siempre tiene exactamente estas tres carpetas.

## 4.2 configs/

La capa configs/ contiene toda la configuración técnica global del sistema. Es la primera en ejecutarse y no depende de ninguna otra capa. A diferencia de core/ e interface/, configs/ no tiene sub-capas sus contenedores son directamente de tipo Estructura, creados según las necesidades del proyecto.

```text
configs/                                              ← Capa
├── constants/                                        ← Estructura
│   ├── [dominio]/                                    ← Dominio con un solo archivo
│   │   └── [dominio]_constant_config.dart            ← barrel compuesto del Dominio
│   └── constants_configs.dart                        ← barrel de la estructura
├── environments/                                     ← Estructura (si hay múltiples entornos)
│   ├── [dominio]/                                    ← Dominio con varios archivos
│   │   ├── container/                                ← Genérico
│   │   │   ├── dev_[dominio]_environment_config.dart
│   │   │   └── prod_[dominio]_environment_config.dart
│   │   └── [dominio]_environments_configs.dart       ← barrel del dominio
│   └── environments_configs.dart                     ← barrel de la estructura
├── loggers/                                          ← Estructura (si el proyecto lo necesita)
│   ├── [dominio]/                                    ← Dominio con un solo archivo
│   │   └── [dominio]_logger_config.dart              ← barrel compuesto del Dominio
│   └── loggers_configs.dart                          ← barrel de la estructura
└── configs.dart                                      ← barrel de la capa
```

La libertad de configs/ es estructural, no conceptual. Se pueden crear los contenedores de Estructura que el proyecto necesite, pero cada uno debe tener una responsabilidad técnica clara y global. No vive aquí lógica de negocio ni configuración específica de un dominio funcional.

## 4.3 core/

La capa core/ es el corazón del sistema. Contiene toda la lógica de negocio, los contratos del dominio, las implementaciones concretas y el acceso a infraestructura. Es completamente independiente del framework y del tipo de interfaz utilizada, el mismo core/ funciona igual en un proyecto frontend y en uno backend.

**core/ tiene tres sub-capas fijas: rules/, uses/ e infra/.**

### core/rules/: Abstracciones del dominio

Define los contratos del sistema. Es el núcleo más puro de Kitsune: no importa ningún framework ni detalle de implementación. Todo lo que vive aquí es agnóstico al entorno de ejecución.

```text
core/
└── rules/                                             ← Sub-capa
    ├── responses/                                     ← Estructura
    │   ├── failures/                                  ← Dominio
    │   │   ├── container/                             ← Genérico
    │   │   │   ├── not_found_failures_response_rule.dart
    │   │   │   ├── validation_failures_response_rule.dart
    │   │   │   └── conflict_failures_response_rule.dart
    │   │   └── failures_responses_rules.dart          ← barrel del dominio
    │   └── responses_rules.dart                       ← barrel compuesto de la estructura
    │                                                     (ResponseRule, Success, Failure, Unit)
    ├── data/                                          ← Estructura
    │   ├── [dominio]/                                 ← Dominio con un solo archivo
    │   │   └── [dominio]_data_rule.dart               ← barrel compuesto del Dominio
    │   └── data_rules.dart                            ← barrel de la estructura
    ├── policies/                                      ← Estructura
    │   ├── [dominio]/                                 ← Dominio con un solo archivo
    │   │   └── [dominio]_policy_rule.dart             ← barrel compuesto del Dominio
    │   └── policies_rules.dart                        ← barrel de la estructura
    ├── services/                                      ← Estructura
    │   ├── [dominio]/                                 ← Dominio con varios archivos
    │   │   ├── container/                             ← Genérico
    │   │   │   ├── reader_[dominio]_service_rule.dart
    │   │   │   └── writer_[dominio]_service_rule.dart
    │   │   └── [dominio]_services_rules.dart          ← barrel del dominio
    │   └── services_rules.dart                        ← barrel de la estructura
    ├── consumers/                                     ← Estructura
    │   ├── [dominio]/                                 ← Dominio con un solo archivo
    │   │   └── [dominio]_consumer_rule.dart           ← barrel compuesto del Dominio
    │   └── consumers_rules.dart                       ← barrel de la estructura
    └── rules_core.dart                                ← barrel de la sub-capa
```

| Estructura | Responsabilidad |
|---|---|
| responses/ | Tipo algebraico de respuesta del sistema (ResponseRule\<T>, SuccessResponseRule, FailureResponseRule y Unit) junto con la taxonomía de fallos tipados. No se divide por dominio funcional: el tipo base vive en el barrel compuesto de la estructura y los fallos en su propio Dominio. |
| data/ | Data rules: modelos de dominio limpios. Las entidades internas del sistema, ya transformadas desde el dato crudo. |
| policies/ | Policy rules: las reglas de negocio puras de un dominio. Deciden sobre data rules y valores simples y devuelven data rules y valores simples. No acceden a infra/, no tienen estado, no conocen el framework y no producen la respuesta universal. |
| services/ | Interfaces de servicios. Definen el contrato que toda implementación concreta debe cumplir. |
| consumers/ | Consumers: clases que encapsulan el uso de un service rule. Dependen de la abstracción y reciben la implementación concreta al instanciarse vía injection. |

### core/rules/responses/: respuesta universal y fallos tipados

**responses/** alberga el tipo algebraico de respuesta del sistema y la taxonomía de fallos. La respuesta es el tipo de retorno universal: toda operación del core responde a través de ella.

El fallo no es un simple mensaje de texto, es un tipo. La taxonomía base, con casos como no encontrado, validación, conflicto, no autorizado y error de infraestructura, permite que **interface/** decida la presentación según el tipo de fallo y de forma exhaustiva, en lugar de comparar cadenas de texto frágiles. La respuesta fallida envuelve uno de estos tipos.

Como **responses/** pasa a contener varios elementos, se organiza con los mecanismos de contenedores de Kitsune: un barrel compuesto expone el tipo de respuesta base y re-exporta los sub-contenedores con las variantes y la taxonomía de fallos. La descripción de **responses/** como un único archivo corresponde solo al caso mínimo.

```text
core/
└── rules/
    └── responses/                                    ← Estructura
        ├── failures/                                 ← Dominio
        │   ├── container/                            ← Genérico
        │   │   ├── not_found_failures_response_rule.dart
        │   │   ├── validation_failures_response_rule.dart
        │   │   ├── conflict_failures_response_rule.dart
        │   │   ├── unauthorized_failures_response_rule.dart
        │   │   └── infrastructure_failures_response_rule.dart
        │   └── failures_responses_rules.dart         ← barrel del Dominio
        └── responses_rules.dart                      ← barrel compuesto de la Estructura
                                                        (ResponseRule, Success, Failure, Unit)
```

Los fallos de la taxonomía son globales y no se dividen por dominio. **Un fallo propio refina siempre uno de los cinco tipos base**: es uno de ellos, dicho con más precisión. **Vive en la taxonomía, junto a ellos, y no hay un sexto tipo.**

- **Quien resuelve por los cinco tipos no nota nada**: un fallo propio sigue siendo, por ejemplo, un conflicto. Quien necesita más precisión lo distingue por su tipo, nunca por su texto.
- **Un fallo propio lleva datos simples** (texto, números, otro fallo), **nunca un tipo de un dominio**: la taxonomía es de todos y no conoce ninguno.
- **Lo que un dominio sí define es la clave de sus fallos** (§5.3): **por qué** ocurrió en ese dominio. Una clave no es un fallo, y por eso no hace falta un tipo nuevo para cada motivo.

La respuesta es universal y **interface/** resuelve por los cinco tipos de forma exhaustiva. Un fallo que viviera junto a su dominio no entraría en esa resolución: sería un sexto tipo, o **interface/** tendría que conocer cada dominio para saber que existe.

### core/uses/: Implementaciones concretas

Contiene las implementaciones concretas de los contratos definidos en **rules/**. Aquí vive la lógica de los casos de uso. Todo lo que está en **uses/** depende de **rules/**, nunca al revés.

```text
core/
└── uses/                                          ← Sub-capa
    ├── services/                                  ← Estructura
    │   ├── [dominio]/                             ← Dominio con varios archivos
    │   │   ├── container/                         ← Genérico
    │   │   │   ├── reader_[dominio]_service_use.dart
    │   │   │   └── writer_[dominio]_service_use.dart
    │   │   └── [dominio]_services_uses.dart       ← barrel del dominio
    │   └── services_uses.dart                     ← barrel de la estructura
    ├── origins/                                   ← Estructura
    │   ├── [dominio]/                             ← Dominio con un solo archivo
    │   │   └── [dominio]_origin_use.dart          ← barrel compuesto del Dominio
    │   └── origins_uses.dart                      ← barrel de la estructura
    ├── adapters/                                  ← Estructura
    │   ├── [dominio]/                             ← Dominio con un solo archivo
    │   │   └── [dominio]_adapter_use.dart         ← barrel compuesto del Dominio
    │   └── adapters_uses.dart                     ← barrel de la estructura
    └── uses_core.dart                             ← barrel de la sub-capa
```

| Estructura | Responsabilidad |
|---|---|
| services/ | Implementaciones concretas de los service rules. Se comunican con infra/ para obtener datos. Siempre retornan ResponseRule\<T>. |
| origins/ | Guardan el dato crudo tal como regresa de infra/, sin ninguna transformación. Son la fuente de verdad del dato externo dentro del sistema. |
| adapters/ | Convierten un origin use en un data rule, o viceversa. Son el único punto de transformación entre el dato crudo y el modelo de dominio. |

### core/infra/: Infraestructura

Implementa el acceso a recursos externos: bases de datos, APIs externas u otros servicios de infraestructura. En **uses/** consulta **infra/** para obtener o persistir datos. Sus Estructuras no son fijas: se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice.

```text
core/
└── infra/                                              ← Sub-capa
    ├── [recurso_a]/                                    ← Estructura (una por recurso externo)
    │   ├── [dominio]/                                  ← Dominio con varios archivos
    │   │   ├── container/                              ← Genérico
    │   │   │   ├── [algo]_[dominio]_[recurso_a]_infra.dart
    │   │   │   └── [otro]_[dominio]_[recurso_a]_infra.dart
    │   │   └── [dominio]_[recurso_a]_infras.dart       ← barrel del dominio
    │   └── [recurso_a]_infras.dart                     ← barrel de la estructura
    ├── [recurso_b]/                                    ← Estructura
    │   ├── [dominio]/                                  ← Dominio con un solo archivo
    │   │   └── [dominio]_[recurso_b]_infra.dart        ← barrel compuesto del Dominio
    │   └── [recurso_b]_infras.dart                     ← barrel de la estructura
    └── infra_core.dart                                 ← barrel de la sub-capa
```

### core/ completo

```text
core/
├── rules/                                             ← Sub-capa
│   ├── responses/                                     ← Estructura
│   │   ├── failures/                                  ← Dominio
│   │   │   ├── container/                             ← Genérico
│   │   │   │   ├── not_found_failures_response_rule.dart
│   │   │   │   ├── validation_failures_response_rule.dart
│   │   │   │   ├── conflict_failures_response_rule.dart
│   │   │   │   ├── unauthorized_failures_response_rule.dart
│   │   │   │   └── infrastructure_failures_response_rule.dart
│   │   │   └── failures_responses_rules.dart          ← barrel del dominio
│   │   └── responses_rules.dart                       ← barrel compuesto de la estructura
│   │                                                    (ResponseRule, Success, Failure, Unit)
│   ├── data/                                          ← Estructura
│   │   ├── [dominio]/                                 ← Dominio con un solo archivo
│   │   │   └── [dominio]_data_rule.dart               ← barrel compuesto del Dominio
│   │   └── data_rules.dart                            ← barrel de la estructura
│   ├── policies/                                      ← Estructura
│   │   ├── [dominio]/                                 ← Dominio con un solo archivo
│   │   │   └── [dominio]_policy_rule.dart             ← barrel compuesto del Dominio
│   │   └── policies_rules.dart                        ← barrel de la estructura
│   ├── services/                                      ← Estructura
│   │   ├── [dominio]/                                 ← Dominio con varios archivos
│   │   │   ├── container/                             ← Genérico
│   │   │   │   ├── reader_[dominio]_service_rule.dart
│   │   │   │   └── writer_[dominio]_service_rule.dart
│   │   │   └── [dominio]_services_rules.dart          ← barrel del dominio
│   │   └── services_rules.dart                        ← barrel de la estructura
│   ├── consumers/                                     ← Estructura
│   │   ├── [dominio]/                                 ← Dominio con un solo archivo
│   │   │   └── [dominio]_consumer_rule.dart           ← barrel compuesto del Dominio
│   │   └── consumers_rules.dart                       ← barrel de la estructura
│   └── rules_core.dart                                ← barrel de la sub-capa
├── uses/                                              ← Sub-capa
│   ├── services/                                      ← Estructura
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   ├── reader_[dominio]_service_use.dart
│   │   │   │   └── writer_[dominio]_service_use.dart
│   │   │   └── [dominio]_services_uses.dart           ← barrel del dominio
│   │   └── services_uses.dart                         ← barrel de la estructura
│   ├── origins/                                       ← Estructura
│   │   ├── [dominio]/                                 ← Dominio con un solo archivo
│   │   │   └── [dominio]_origin_use.dart              ← barrel compuesto del Dominio
│   │   └── origins_uses.dart                          ← barrel de la estructura
│   ├── adapters/                                      ← Estructura
│   │   ├── [dominio]/                                 ← Dominio con un solo archivo
│   │   │   └── [dominio]_adapter_use.dart             ← barrel compuesto del Dominio
│   │   └── adapters_uses.dart                         ← barrel de la estructura
│   └── uses_core.dart                                 ← barrel de la sub-capa
├── infra/                                             ← Sub-capa
│   ├── [recurso]/                                     ← Estructura (una por recurso externo)
│   │   ├── [dominio]/                                 ← Dominio
│   │   │   ├── container/                             ← Genérico
│   │   │   │   ├── [algo]_[dominio]_[recurso]_infra.dart
│   │   │   │   └── [otro]_[dominio]_[recurso]_infra.dart
│   │   │   └── [dominio]_[recurso]_infras.dart        ← barrel del dominio
│   │   └── [recurso]_infras.dart                      ← barrel de la estructura
│   └── infra_core.dart                                ← barrel de la sub-capa
└── core.dart                                          ← barrel de la capa
```

## 4.4 interface/

La capa interface/ es el punto de entrada y salida del sistema: habla con quien lo usa (§4.5), sea una persona desde una pantalla o una línea de comandos, u otro sistema por una API o una cola de mensajes. Recibe lo que se le pide, se lo pasa a **core/** y entrega lo que **core/** contesta. Es la única capa cuya estructura interna depende del framework y la plataforma utilizada. El **core/** permanece idéntico independientemente de cómo se implemente **interface/**.

Todas las implementaciones de **interface/**, frontend o backend, comparten dos características invariantes:

- Siempre contiene una sub-capa **shared/** que centraliza los injections, el único lugar del sistema donde se decide qué implementación concreta de un service rule se usa.
- Nunca contiene lógica de negocio. Todo lo que necesita de **core/** lo obtiene a través de los consumers expuestos por los injections de **shared/**.

**Fuera de eso, interface/ no tiene contenedores por defecto.** Sus sub-capas y sus estructuras se crean según lo que el proyecto necesita, y cada documento de implementación define las suyas: un frontend puede organizarse en pantallas y layouts; un backend, en rutas, handlers o comandos ([capítulo 3](03-containers.md)). Lo que propone un documento de implementación es una forma válida de aplicar la Base en esa tecnología, no la única: toda implementación parte de esta Base. La estructura interna de **interface/** es el único aspecto de Kitsune que no es universal.

Lo que sí es universal es lo que **interface/** hace. Además de conectarse con **core/** por los injections, toda **interface/** coordina casos de uso, en **logic/**. Un backend tiene además el presenter, que da forma a lo que entrega. Kitsune dice qué hace cada uno; la forma concreta es de cada implementación.

### shared/: lo global de interface/

**shared/** es la sub-capa donde vive todo lo que es global para **interface/**: lo que no pertenece a una sola pieza (una pantalla, una ruta, un comando), sino que se usa desde varias o desde toda la capa. Es la única sub-capa de **interface/** que existe en toda implementación, frontend o backend, y la única cuyo nombre fija la Base.

Siempre contiene **injections/**, el punto de conexión con **core/**, y aloja el **logic/** global cuando lo hay. El resto de su contenido nace según la necesidad: una carpeta nueva aparece en **shared/** cuando algo empieza a compartirse. Por ejemplo, los componentes, los diálogos o las extensiones que usan varias pantallas de un frontend, o los presenters y la forma de responder a un fallo que comparten varias rutas de un backend.

**Lo que decide si algo va en shared/ es su alcance**, igual que en **logic/**: lo que usa una sola pieza vive junto a ella, y lo que usan varias vive en **shared/**. **shared/** no es un cajón de sastre ni una excepción a las fronteras: tampoco contiene lógica de negocio. Y no es el shared kernel (§5.10), que pertenece a **core/** y es una declaración, no una carpeta.

### shared/injections/: el punto de conexión entre interface/ y core/

Los injections son el mecanismo de inyección de dependencias del sistema. Es el único lugar donde **interface/** instancia los consumers con sus service uses concretos. Ningún otro elemento de **interface/** instancia services directamente, siempre consume a través de los injections de **shared/**.

El mecanismo concreto de inyección, providers, constructores o contenedor DI, varía según la tecnología. Lo que no varía es su posición en la arquitectura ni su responsabilidad.

### logic/: la coordinación de casos de uso

**logic/** es donde **interface/** coordina los casos de uso: consume uno o varios consumers a través de los injections y los coordina (R34). Lo que hace además depende de quién usa el sistema:

| Tipo de proyecto | Qué hace logic/ |
|---|---|
| Frontend | Coordina y, además, mantiene el estado de la interfaz: lo que la pantalla muestra y cómo cambia. |
| Backend | Pura orquestación, sin estado de interfaz. El punto de entrada (una ruta, un comando, un mensaje) recibe la petición, la pasa a **logic/** y entrega lo que vuelve. |

Kitsune define qué hace **logic/** y dónde vive según su alcance, pero no impone el patrón concreto: el gestor de estado en un frontend o la forma del orquestador en un backend son de cada implementación.

**El alcance decide la ubicación.** El logic global cubre lo transversal a todo el sistema y vive en **shared/logic/**. El logic propio vive junto a lo que lo usa: por ejemplo, una pantalla o un layout en un frontend, o un grupo de rutas o un comando en un backend. Qué piezas de **interface/** pueden tener un logic propio lo define cada implementación.

La frontera es firme: **logic/** solo consume consumers y coordina, y en frontend mantiene el estado. Cualquier decisión de dominio debe ser un service en **core/**, nunca vivir en **logic/**, y **logic/** nunca abre una transacción (R35).

### El presenter: la forma de lo que entrega un backend

**La regla vale para todos**: la forma en que se entrega un dato es un asunto de entrega y no de dominio. Vive en **interface/**, nunca en el data rule, que permanece agnóstico del transporte (R37).

**En un backend, la pieza que la cumple es el presenter.** El cliente es otro sistema, y lo que recibe tiene una forma de transporte: el cuerpo de una respuesta HTTP o un mensaje en una cola. Un presenter toma un data rule y produce la forma que el cliente espera. Dónde vive y cómo se llama su contenedor lo decide cada implementación.

**En un frontend no hay presenter.** El cliente es la propia pantalla, que lee directamente los campos del data rule. Lo único que queda de esta responsabilidad es dar formato para mostrar, por ejemplo una fecha, y también vive en **interface/**, en la forma que defina cada implementación (§5.7).

## 4.5 Las dos fronteras con el exterior

**infra/** es el acceso a recursos externos (§4.3) e **interface/** es el punto de entrada y salida del sistema (§4.4). Las dos hablan con algo de fuera, y esto es lo que las separa: **el sistema tiene dos fronteras con el exterior, y cada una es de una capa.**

- **core/ habla con aquello de lo que el sistema depende**: el disco, la base de datos, el sistema operativo, otro servicio. Es el acceso a recursos externos de **infra/**, para obtener o guardar datos o para pedirle algo, y por eso funciona igual en un proyecto frontend que en uno backend. **Y decide el trabajo**: las reglas de negocio son suyas.
- **interface/ habla con quien usa el sistema**: una persona, desde una pantalla o una línea de comandos, **u otro sistema que lo consume** por una API. Recibe lo que se le pide, se lo pasa a **core/** y entrega lo que **core/** contesta. **No decide el trabajo**: lo pide y lo entrega.

| En un taller de venta y mecánica de autos | Capa |
|---|---|
| El mostrador: atiende al cliente y le entrega el auto vendido o reparado | interface/ |
| El proveedor de repuestos, la empresa de seguridad: aquello de lo que el taller depende | core/, en infra/ |
| El taller por dentro: qué reparación toca, con qué piezas, a qué precio | core/, en sus reglas |

**core/** no entrega nada al cliente, pero decide el trabajo; el mostrador lo entrega, pero no decide cómo se hizo. **El cliente puede ser otra empresa** que compra con un sistema propio: sigue siendo el mostrador quien la atiende.

**Un paquete de fuera**, cuya estructura no controla el proyecto: si trabaja con lo de las dos capas pero **su salida es la de interface/**, se usa directamente en **interface/**. Ese camino ya lo hace el paquete solo, y **core/** nunca toca **interface/**. **Pasa por core/ solo si hay una razón**: que el sistema tenga que hacer lo suyo con sus propias reglas, como crear sus carpetas o sus archivos con una forma propia. Por ejemplo, el diálogo de guardar un archivo, abrir un enlace o reproducir un vídeo se usan en **interface/**; la base de datos, las rutas de los datos y las copias comprimidas pasan por **core/**. **Y un mismo gesto puede tocar las dos**: una descarga pregunta dónde guardarse con el diálogo, en **interface/**, y le pide a **core/** el nombre seguro y dónde entra en el proyecto.

**Lo que el proyecto implementa él mismo se reparte por capas**: lo que es de **core/**, a **core/**; la configuración, a **configs/**; y la entrada y salida con quien usa el sistema, a **interface/**. **Lo que habla con el sistema operativo**, por la vía que el lenguaje ofrezca para llamar a sus bibliotecas, **es un recurso del que se depende y va en infra/**, aunque lo que pida no sea un dato: por ejemplo, en `core/infra/native/`, calcular una huella con la biblioteca del sistema, cambiar el material de la ventana o traer al frente otra instancia de la aplicación. **La pregunta que lo decide no es si el resultado se ve, sino si el código depende del framework de interface/.** Lo que no depende de él y habla con un recurso externo es **infra/**.

**Lo que esas piezas deciden** (si un enlace se abre, qué entra al pegar, qué proyecto tiene abierto otra instancia) **es de las reglas de core/**: **interface/** lo pide y lo entrega.
