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

Main.lang es el único archivo permitido en la raíz, junto con los archivos que el framework requiera explícitamente en ese nivel. Ningún archivo de lógica, configuración o dominio vive fuera de las capas.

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
configs/
├── constants/
│   └── [dominio]/
│       └── container/
│           └── app_constants.dart
├── environments/          (si el proyecto maneja múltiples entornos)
│   └── [dominio]/
│       └── container/
│           └── app_environment.dart
├── loggers/               (si el proyecto necesita logging)
│   └── [dominio]/
│       └── container/
│           └── app_logger.dart
└── configs.dart           ← barrel de la capa
```

La libertad de configs/ es estructural, no conceptual. Se pueden crear los contenedores de Estructura que el proyecto necesite, pero cada uno debe tener una responsabilidad técnica clara y global. No vive aquí lógica de negocio ni configuración específica de un dominio funcional.

## 4.3 core/

La capa core/ es el corazón del sistema. Contiene toda la lógica de negocio, los contratos del dominio, las implementaciones concretas y el acceso a infraestructura. Es completamente independiente del framework y del tipo de interfaz utilizada, el mismo core/ funciona igual en un proyecto frontend y en uno backend.

core/ tiene tres sub-capas fijas: rules/, uses/ e infra/.

### core/rules/ — Abstracciones del dominio

Define los contratos del sistema. Es el núcleo más puro de Kitsune: no importa ningún framework ni detalle de implementación. Todo lo que vive aquí es agnóstico al entorno de ejecución.

```text
core/
└── rules/
    ├── response/
    │   └── response_rule.dart
    ├── data/
    │   ├── [dominio]/
    │   │   ├── container/
    │   │       └── [nombre]_data_rule.dart
    │   │   └── [dominio]_data_rules.dart
    │   └── data_rules.dart
    ├── services/
    │   └── [dominio]/
    │       └── container/
    │           └── [nombre]_service_rule.dart
    │   │   └── [dominio]_services_rules.dart
    │   └── services_rules.dart
    ├── consumers/
    │   └── [dominio]/
    │       └── container/
    │           └── [nombre]_consumer_rule.dart
    │   │   └── [dominio]_consumers_rules.dart
    │   └── consumers_rules.dart
    └── rules_core.dart          ← barrel de la sub-capa
```

| Estructura | Responsabilidad |
|---|---|
| responses/ | Tipo algebraico completo del sistema: ResponseRule\<T>, SuccessResponseRule, FailureResponseRule y Unit. Un único archivo para todo el proyecto, no se divide por dominio. |
| data/ | Data rules: modelos de dominio limpios. Las entidades internas del sistema, ya transformadas desde el dato crudo. |
| services/ | Interfaces de servicios. Definen el contrato que toda implementación concreta debe cumplir. |
| consumers/ | Consumers: clases que encapsulan el uso de un service rule. Dependen de la abstracción y reciben la implementación concreta al instanciarse vía injection. |

### core/uses/ — Implementaciones concretas

Contiene las implementaciones concretas de los contratos definidos en rules/. Aquí vive la lógica de los casos de uso. Todo lo que está en uses/ depende de rules/, nunca al revés.

```text
core/
└── uses/
    ├── services/
    │   └── [dominio]/
    │       └── container/
    │           └── [nombre]_service_use.dart
    │   │   └── [dominio]_services_uses.dart
    │   └── services_uses.dart
    ├── origins/
    │   └── [dominio]/
    │       └── container/
    │           └── [nombre]_origin_use.dart
    │   │   └── [dominio]_origins_uses.dart
    │   └── origins_uses.dart
    ├── adapters/
    │   └── [dominio]/
    │       └── container/
    │           └── [nombre]_adapter_use.dart
    │   │   └── [dominio]_adapters_uses.dart
    │   └── adapters_uses.dart
    └── uses_core.dart           ← barrel de la sub-capa
```

| Estructura | Responsabilidad |
|---|---|
| services/ | Implementaciones concretas de los service rules. Se comunican con infra/ para obtener datos. Siempre retornan ResponseRule\<T>. |
| origins/ | Guardan el dato crudo tal como regresa de infra/, sin ninguna transformación. Son la fuente de verdad del dato externo dentro del sistema. |
| adapters/ | Convierten un origin use en un data rule, o viceversa. Son el único punto de transformación entre el dato crudo y el modelo de dominio. |

### core/infra/ — Infraestructura

Implementa el acceso a recursos externos: bases de datos, APIs externas u otros servicios de infraestructura. En uses/ consulta infra/ para obtener o persistir datos. Sus Estructuras no son fijas se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice.

```text
core/
└── infra/
    ├── [recurso]/                  ← Estructura (una po recurso externo)
    │   ├── [dominio]/              ← Dominio (si el recurso lo requiere)
    │   │   ├── container/
    │   │   │   └── [nombre]_[recurso]_infra.dart
    │   │   └── [dominio]_[recurso]_infra.dart ← barrel del dominio (si >1 hijo)
    │   └── [recurso]_infra.dart                ← barrel de la estructura (si >1 hijo)
    └── infra_core.dart                              ← barrel de la sub-capa
```

### core/ completo

```text
core/
├── rules/
│   ├── response/
│   │   └── response_rule.dart              
│   ├── data/
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   └── [nombre]_data_rule.dart
│   │   │   └── [dominio]_data_rules.dart      ← barrel del dominio (si >1 hijo)
│   │   └── data_rules.dart                   ← barrel de la estructura (si >1 dominio)
│   ├── services/
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   └── [nombre]_service_rule.dart
│   │   │   └── [dominio]_services_rules.dart  ← barrel del dominio (si >1 hijo)
│   │   └── services_rules.dart               ← barrel de la estructura (si >1 dominio)
│   ├── consumers/
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   └── [nombre]_consumer_rule.dart
│   │   │   └── [dominio]_consumers_rules.dart ← barrel del dominio (si >1 hijo)
│   │   └── consumers_rules.dart              ← barrel de la estructura (si >1 dominio)
│   └── rules_core.dart                       ← barrel de la sub-capa
├── uses/
│   ├── services/
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   └── [nombre]_service_use.dart
│   │   │   └── [dominio]_services_uses.dart   ← barrel del dominio (si >1 hijo)
│   │   └── services_uses.dart                ← barrel de la estructura (si >1 dominio)
│   ├── origins/
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   └── [nombre]_origin_use.dart
│   │   │   └── [dominio]_origins_uses.dart    ← barrel del dominio (si >1 hijo)
│   │   └── origins_uses.dart                 ← barrel de la estructura (si >1 dominio)
│   ├── adapters/
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   └── [nombre]_adapter_use.dart
│   │   │   └── [dominio]_adapters_uses.dart   ← barrel del dominio (si >1 hijo)
│   │   └── adapters_uses.dart                ← barrel de la estructura (si >1 dominio)
│   └── uses_core.dart                        ← barrel de la sub-capa
├── infra/
│   ├── [recurso]/                            ← Estructura (una por recurso externo)
│   │   ├── [dominio]/                        ← Dominio (si el recurso lo requiere)
│   │   │   ├── container/
│   │   │   │   └── [nombre]_[recurso]_infra.dart
│   │   │   └── [dominio]_[recurso]_infra.dart ← barrel del dominio (si >1 hijo)
│   │   └── [recurso]_infra.dart              ← barrel de la estructura (si >1 hijo)
│   └── infra_core.dart                       ← barrel de la sub-capa
└── core.dart                                 
```

## 4.4 interface/

La capa interface/ es el punto de entrada y salida del sistema. Es la única capa que varía significativamente entre tecnologías, su estructura interna depende del framework y la plataforma utilizada. El core/ permanece idéntico independientemente de cómo se implemente interface/.

Todas las implementaciones de interface/ comparten dos características invariantes:

- Siempre contiene una sub-capa shared/ que centraliza los injections, el único lugar del sistema donde se decide qué implementación concreta de un service rule se usa.
- Nunca contiene lógica de negocio. Todo lo que necesita de core/ lo obtiene a través de los consumers expuestos por los injections de shared/.

El resto de sub-capas las define cada implementación tecnológica según sus necesidades. La estructura interna de interface/ es el único aspecto de Kitsune que no es universal es específico de cada documento de implementación.

### shared/injections/ — el punto de conexión entre interface/ y core/

Los injections son el mecanismo de inyección de dependencias del sistema. Es el único lugar donde interface/ instancia los consumers con sus service uses concretos. Ningún otro elemento de interface/ instancia services directamente, siempre consume a través de los injections de shared/.

El mecanismo concreto de inyección, providers, constructores o contenedor DI, varía según la tecnología. Lo que no varía es su posición en la arquitectura ni su responsabilidad.
