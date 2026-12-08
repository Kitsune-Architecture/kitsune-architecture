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
    │   │   ├── [dominio]_data_rule.dart               ← va directo, sin container/
    │   │   └── [dominio]_data_rules.dart              ← barrel del dominio
    │   └── data_rules.dart                            ← barrel de la estructura
    ├── services/                                      ← Estructura
    │   ├── [dominio]/                                 ← Dominio con varios archivos
    │   │   ├── container/                             ← Genérico
    │   │   │   ├── reader_[dominio]_service_rule.dart
    │   │   │   └── writer_[dominio]_service_rule.dart
    │   │   └── [dominio]_services_rules.dart          ← barrel del dominio
    │   └── services_rules.dart                        ← barrel de la estructura
    ├── consumers/                                     ← Estructura
    │   ├── [dominio]/                                 ← Dominio con un solo archivo
    │   │   ├── [dominio]_consumer_rule.dart           ← va directo, sin container/
    │   │   └── [dominio]_consumers_rules.dart         ← barrel del dominio
    │   └── consumers_rules.dart                       ← barrel de la estructura
    └── rules_core.dart                                ← barrel de la sub-capa
```

| Estructura | Responsabilidad |
|---|---|
| responses/ | Tipo algebraico de respuesta del sistema (ResponseRule\<T>, SuccessResponseRule, FailureResponseRule y Unit) junto con la taxonomía de fallos tipados. No se divide por dominio funcional: el tipo base vive en el barrel compuesto de la estructura y los fallos en su propio Dominio. |
| data/ | Data rules: modelos de dominio limpios. Las entidades internas del sistema, ya transformadas desde el dato crudo. |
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

Los fallos de la taxonomía base son globales y no se dividen por dominio. Un dominio puede definir sus propios fallos específicos cuando lo necesite, y en ese caso viven junto al dominio.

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

Implementa el acceso a recursos externos: bases de datos, APIs externas u otros servicios de infraestructura. En **uses/** consulta **infra/** para obtener o persistir datos. Sus Estructuras no son fijas se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice.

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

La capa interface/ es el punto de entrada y salida del sistema. Es la única capa que varía significativamente entre tecnologías, su estructura interna depende del framework y la plataforma utilizada. El **core/** permanece idéntico independientemente de cómo se implemente **interface/**.

Todas las implementaciones de **interface/** comparten dos características invariantes:

- Siempre contiene una sub-capa **shared/** que centraliza los injections, el único lugar del sistema donde se decide qué implementación concreta de un service rule se usa.
- Nunca contiene lógica de negocio. Todo lo que necesita de **core/** lo obtiene a través de los consumers expuestos por los injections de **shared/**.

El resto de sub-capas las define cada implementación tecnológica según sus necesidades. La estructura interna de **interface/** es el único aspecto de Kitsune que no es universal es específico de cada documento de implementación.

### shared/injections/: el punto de conexión entre interface/ y core/

Los injections son el mecanismo de inyección de dependencias del sistema. Es el único lugar donde **interface/** instancia los consumers con sus service uses concretos. Ningún otro elemento de **interface/** instancia services directamente, siempre consume a través de los injections de **shared/**.

El mecanismo concreto de inyección, providers, constructores o contenedor DI, varía según la tecnología. Lo que no varía es su posición en la arquitectura ni su responsabilidad.

### shared/logic/: coordinación y estado de presentación

**logic/** es el hogar de la coordinación de casos de uso y del estado de la interfaz. Consume uno o varios consumers a través de sus injections y los coordina. En frontend, además, maneja el estado de la interfaz. Kitsune define dónde vive el estado y cuál es su responsabilidad, pero no impone el patrón concreto, que es específico de la tecnología de **interface/**.

**logic/** existe en dos alcances y la regla es que el alcance decide la ubicación. El logic global vive en **shared/** y cubre lo transversal. El logic propio vive co-locado donde está su alcance: en una página independiente, en un layout, o en una página de un layout.

| Alcance | Ubicación |
|---|---|
| Global | interface/shared/logic/, para estado y coordinación transversales a toda la aplicación. |
| Propio de una página | Dentro de la página independiente que lo usa. |
| Propio de un layout | Dentro del layout que lo usa. |
| Propio de una página de un layout | Dentro de esa página concreta del layout. |

La frontera es firme: **logic/** solo consume consumers y coordina, y en frontend mantiene el estado. Cualquier decisión de dominio debe ser un service en **core/**, nunca vivir en **logic/**.

### presenters/: la salida hacia el cliente

La forma que ve el cliente externo, por ejemplo el cuerpo de una respuesta HTTP, es un asunto de entrega y no de dominio. Vive en **interface/**, nunca en el data rule, que permanece agnóstico del transporte. Un presenter toma un data rule y produce la forma de salida que el cliente espera.
