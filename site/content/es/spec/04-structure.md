---
title: "4. Estructura del Proyecto"
---
# 4. Estructura del Proyecto

Este capítulo muestra cómo se ve físicamente un proyecto Kitsune. Los árboles de directorios representan la estructura mínima obligatoria desde el primer día, no el estado final de un proyecto maduro, sino el punto de partida correcto para cualquier proyecto, independientemente de su tamaño.

La estructura no cambia según el contexto: un proyecto pequeño y uno complejo arrancan con exactamente la misma forma fija (§3.4). Lo que crece con el tiempo es el contenido dentro de los contenedores, no la estructura que los contiene.

## 4.1 Raíz del proyecto

**Dónde se aplica Kitsune.** Kitsune ordena **la carpeta del código del proyecto**: la que el lenguaje o el framework reserva para el código que se compila y se entrega. En Dart es `lib/`; en Rust o TypeScript, `src/`; en Java, `src/main/java/`. Esta documentación la llama `lib/`.

**Lo que está fuera de esa carpeta no lo controla Kitsune**: la documentación, la configuración del repositorio y del editor, las carpetas de cada plataforma, lo compilado, los recursos (`assets/`), los datos, las pruebas (§8.1) y las herramientas. Ahí el proyecto sigue las convenciones de su ecosistema, y quien lo desarrolla puede aplicar ideas de Kitsune donde le convenga, pero no está obligado.

**Los paquetes también quedan fuera, vivan donde vivan.** Un paquete o una librería es **una dependencia** del proyecto, y una dependencia es **un proyecto aparte**, con su propia carpeta de código, aunque lo desarrolle el mismo equipo. Puede vivir dentro de la carpeta del proyecto, por ejemplo en `packages/`, o fuera de ella: dónde viva no cambia lo que es. Su arquitectura la decide quien lo desarrolla: otra arquitectura, o una variante de Kitsune pensada para paquetes. Un paquete no trabaja como una aplicación, así que lo que esta documentación fija para una aplicación no se le aplica tal cual. El proyecto lo usa como a cualquier otra dependencia externa (§4.5).

Todo proyecto Kitsune parte de la misma raíz, independientemente de si es frontend o backend:

```text
lib/
├── configs/
├── core/
├── interface/
└── main.lang (el archivo de arranque)
```

Las tres capas y el archivo de arranque son los únicos elementos permitidos en la raíz. No se agregan contenedores adicionales al mismo nivel que configs/, core/ e interface/. Todo el código del proyecto vive dentro de una de estas tres capas.

**El archivo de arranque** (`main.lang`) es el único archivo permitido en la raíz, junto con los archivos que el framework exija en ese nivel. Arranca el sistema: importa las capas, y ninguna lo importa a él (R54). Lo que genera una herramienta, sea archivo o carpeta, no cuenta (regla de invisibilidad). Ningún archivo de lógica, configuración o dominio vive fuera de las capas.

> [!WARNING]
>
> **Regla de la raíz**
>
> No se agregan capas. No se renombran capas. No se fusionan capas.
>
> La raíz siempre tiene exactamente estos tres contenedores.

## 4.2 configs/

La capa configs/ contiene toda la configuración técnica global del sistema. Es la primera en ejecutarse y no depende de ninguna otra capa (R55): la leen uses/, infra/ e interface/, y rules/ no (R31). De configs/ cuelgan directamente los contenedores que crea el proyecto, uno por tipo de configuración, y de cada uno, sus dominios (R2). El proyecto escribe en su `kitsune.json` qué guarda cada uno (§8.5).

```text
configs/                                              ← capa
├── constants/                                        ← estructura
│   ├── [dominio]/                                    ← dominio con un solo archivo
│   │   └── [dominio]_constant_config.dart            ← barril compuesto del dominio
│   └── constants_configs.dart                        ← barril de la estructura
├── environments/                                     ← estructura (si hay múltiples entornos)
│   ├── [dominio]/                                    ← dominio con varios archivos
│   │   ├── container/                                ← genérico
│   │   │   ├── dev_[dominio]_environment_config.dart
│   │   │   └── prod_[dominio]_environment_config.dart
│   │   └── [dominio]_environments_configs.dart       ← barril del dominio
│   └── environments_configs.dart                     ← barril de la estructura
├── loggers/                                          ← estructura (si el proyecto lo necesita)
│   ├── [dominio]/                                    ← dominio con un solo archivo
│   │   └── [dominio]_logger_config.dart              ← barril compuesto del dominio
│   └── loggers_configs.dart                          ← barril de la estructura
└── configs.dart                                      ← barril de la capa
```

La libertad de configs/ es estructural, no conceptual. Se pueden crear las estructuras que el proyecto necesite, pero cada uno debe tener una responsabilidad técnica clara y global. No vive aquí lógica de negocio ni configuración específica de un dominio funcional.

**configs/ lee el entorno con que arranca el sistema**: las variables de entorno, las definiciones de compilación, los argumentos y la carpeta de trabajo. De ahí sale la configuración, y en un servidor es la forma de dar a cada despliegue sus valores. **Nunca lee un archivo ni la red**: un archivo de configuración es una fuente, y se lee por **core/** (§4.5). Con qué se lee el entorno depende de la tecnología.

## 4.3 core/

La capa core/ es el corazón del sistema. Contiene toda la lógica de negocio, los contratos del dominio, las implementaciones concretas y el acceso a infraestructura. **No conoce interface/** (R12) **ni depende del tipo de interfaz**: su forma y su flujo son los mismos en un proyecto frontend y en uno backend (§5.11). **Lo que no conoce ninguna tecnología es rules/** (R31). uses/ e infra/ lo implementan con la tecnología que el proyecto eligió (§4.5): la de sus datos y, del framework, solo lo que el proyecto declara de las dos capas, por la parte que usan.

**core/ tiene tres contenedores fijos: rules/, uses/ e infra/.**

### 4.3.1 core/rules/: Abstracciones del dominio

Define los contratos del sistema. Es el núcleo más puro de Kitsune: no importa ningún framework ni detalle de implementación. Todo lo que vive aquí es agnóstico al entorno de ejecución.

```text
core/
└── rules/                                             ← primer nivel de core/
    ├── responses/                                     ← estructura
    │   ├── failures/                                  ← dominio
    │   │   ├── container/                             ← genérico
    │   │   │   ├── not_found_failures_response_rule.dart
    │   │   │   ├── validation_failures_response_rule.dart
    │   │   │   ├── conflict_failures_response_rule.dart
    │   │   │   ├── unauthorized_failures_response_rule.dart
    │   │   │   └── infrastructure_failures_response_rule.dart
    │   │   └── failures_responses_rules.dart          ← barril compuesto del dominio (FailuresResponseRule)
    │   └── responses_rules.dart                       ← barril compuesto de la estructura
    │                                                     (ResponseRule, Success, Failure, Unit)
    ├── data/                                          ← estructura
    │   ├── [dominio]/                                 ← dominio con un solo archivo
    │   │   └── [dominio]_data_rule.dart               ← barril compuesto del dominio
    │   └── data_rules.dart                            ← barril de la estructura
    ├── policies/                                      ← estructura
    │   ├── [dominio]/                                 ← dominio con un solo archivo
    │   │   └── [dominio]_policy_rule.dart             ← barril compuesto del dominio
    │   └── policies_rules.dart                        ← barril de la estructura
    ├── services/                                      ← estructura
    │   ├── [dominio]/                                 ← dominio con varios archivos
    │   │   ├── container/                             ← genérico
    │   │   │   ├── reader_[dominio]_service_rule.dart
    │   │   │   └── writer_[dominio]_service_rule.dart
    │   │   └── [dominio]_services_rules.dart          ← barril del dominio
    │   └── services_rules.dart                        ← barril de la estructura
    ├── consumers/                                     ← estructura
    │   ├── [dominio]/                                 ← dominio con un solo archivo
    │   │   └── [dominio]_consumer_rule.dart           ← barril compuesto del dominio
    │   └── consumers_rules.dart                       ← barril de la estructura
    └── rules_core.dart                                ← barril de rules/
```

| Estructura | Responsabilidad |
|---|---|
| responses/ | Tipo algebraico de respuesta del sistema (ResponseRule\<T>, SuccessResponseRule, FailureResponseRule y Unit) junto con la taxonomía de fallos tipados. No se divide por dominio funcional: el tipo base vive en el barril compuesto de la estructura y los fallos en su propio Dominio. |
| data/ | Data rules: modelos de dominio limpios. Las entidades internas del sistema, ya transformadas desde el dato crudo. |
| policies/ | Policy rules: las reglas de negocio puras de un dominio. Deciden sobre data rules y valores simples y devuelven data rules y valores simples. No acceden a infra/, no tienen estado, no conocen el framework y no producen la respuesta universal. |
| services/ | Interfaces de servicios. Definen el contrato que toda implementación concreta debe cumplir. |
| consumers/ | Consumers: clases que encapsulan el uso de un service rule, o que coordinan varios (§2.3). Dependen de la abstracción y reciben la implementación concreta al instanciarse vía injection. |

### 4.3.2 core/rules/responses/: respuesta universal y fallos tipados

**responses/** alberga el tipo algebraico de respuesta del sistema y la taxonomía de fallos. La respuesta es el tipo de retorno universal: toda operación del core responde a través de ella.

El fallo no es un simple mensaje de texto, es un tipo. La taxonomía base, con casos como no encontrado, validación, conflicto, no autorizado y error de infraestructura, permite que **interface/** decida la presentación según el tipo de fallo y de forma exhaustiva, en lugar de comparar cadenas de texto frágiles. La respuesta fallida envuelve uno de estos tipos.

**responses/** se organiza con los mecanismos de contenedores de Kitsune: su barril compuesto tiene el tipo de respuesta y re-exporta el dominio **failures/**, con la taxonomía de fallos.

```text
core/
└── rules/
    └── responses/                                    ← estructura
        ├── failures/                                 ← dominio
        │   ├── container/                            ← genérico
        │   │   ├── not_found_failures_response_rule.dart
        │   │   ├── validation_failures_response_rule.dart
        │   │   ├── conflict_failures_response_rule.dart
        │   │   ├── unauthorized_failures_response_rule.dart
        │   │   └── infrastructure_failures_response_rule.dart
        │   └── failures_responses_rules.dart         ← barril compuesto del dominio (FailuresResponseRule)
        └── responses_rules.dart                      ← barril compuesto de la estructura
                                                        (ResponseRule, Success, Failure, Unit)
```

Los fallos de la taxonomía son globales y no se dividen por dominio. **Un fallo propio refina siempre uno de los cinco tipos base**: es uno de ellos, dicho con más precisión. **Vive en la taxonomía, junto a ellos, y no hay un sexto tipo** (R30).

- **Quien resuelve por los cinco tipos no nota nada**: un fallo propio sigue siendo, por ejemplo, un conflicto. Quien necesita más precisión lo distingue por su tipo, nunca por su texto.
- **Un fallo propio lleva datos simples** (texto, números, otro fallo), **nunca un tipo de un dominio**: la taxonomía es de todos y no conoce ninguno.
- **Lo que un dominio sí define es la clave de sus fallos** (§5.3): **por qué** ocurrió en ese dominio. Una clave no es un fallo, y por eso no hace falta un tipo nuevo para cada motivo.

La respuesta es universal y **interface/** resuelve por los cinco tipos de forma exhaustiva. Un fallo que viviera junto a su dominio no entraría en esa resolución: sería un sexto tipo, o **interface/** tendría que conocer cada dominio para saber que existe.

### 4.3.3 core/uses/: Implementaciones concretas

Contiene las implementaciones concretas de los contratos definidos en **rules/**. Aquí vive la lógica de los casos de uso. Todo lo que está en **uses/** depende de **rules/**, nunca al revés.

```text
core/
└── uses/                                          ← primer nivel de core/
    ├── services/                                  ← estructura
    │   ├── [dominio]/                             ← dominio con varios archivos
    │   │   ├── container/                         ← genérico
    │   │   │   ├── reader_[dominio]_service_use.dart
    │   │   │   └── writer_[dominio]_service_use.dart
    │   │   └── [dominio]_services_uses.dart       ← barril del dominio
    │   └── services_uses.dart                     ← barril de la estructura
    ├── origins/                                   ← estructura
    │   ├── [dominio]/                             ← dominio con un solo archivo
    │   │   └── [dominio]_origin_use.dart          ← barril compuesto del dominio
    │   └── origins_uses.dart                      ← barril de la estructura
    ├── adapters/                                  ← estructura
    │   ├── [dominio]/                             ← dominio con un solo archivo
    │   │   └── [dominio]_adapter_use.dart         ← barril compuesto del dominio
    │   └── adapters_uses.dart                     ← barril de la estructura
    └── uses_core.dart                             ← barril de uses/
```

| Estructura | Responsabilidad |
|---|---|
| services/ | Implementaciones concretas de los service rules. Se comunican con infra/ para obtener datos. Siempre retornan ResponseRule\<T>. |
| origins/ | Guardan el dato crudo tal como regresa de infra/, sin ninguna transformación. Son la fuente de verdad del dato externo dentro del sistema. |
| adapters/ | Convierten un origin use en un data rule, y en la escritura, un data rule en un origin de escritura (§5.5). Son el único punto de transformación entre el dato crudo y el modelo de dominio. |

### 4.3.4 core/infra/: Infraestructura

Implementa el acceso a recursos externos: bases de datos, APIs externas u otros servicios de infraestructura. En **uses/** consulta **infra/** para obtener o persistir datos. Sus estructuras no son fijas: se crean según las necesidades del proyecto, una por cada recurso externo que el sistema utilice, y el proyecto escribe en su `kitsune.json` qué recurso es cada una (§8.5).

```text
core/
└── infra/                                              ← primer nivel de core/
    ├── [recurso_a]/                                    ← estructura (una por recurso externo)
    │   ├── [dominio]/                                  ← dominio con varios archivos
    │   │   ├── container/                              ← genérico
    │   │   │   ├── [algo]_[dominio]_[recurso_a]_infra.dart
    │   │   │   └── [otro]_[dominio]_[recurso_a]_infra.dart
    │   │   └── [dominio]_[recurso_a]_infra.dart        ← barril del dominio
    │   └── [recurso_a]_infra.dart                      ← barril de la estructura
    ├── [recurso_b]/                                    ← estructura
    │   ├── [dominio]/                                  ← dominio con un solo archivo
    │   │   └── [dominio]_[recurso_b]_infra.dart        ← barril compuesto del dominio
    │   └── [recurso_b]_infra.dart                      ← barril de la estructura
    └── infra_core.dart                                 ← barril de infra/
```

**Los barriles de infra/ dicen `infra`, no `infras`**: un barril escribe sus contenedores tal cual (R11), y el contenedor se llama `infra/`. Como `infra` es igual en singular, el barril de un dominio y los archivos de su `container/` no se confunden por eso, sino porque cada archivo del `container/` lleva delante lo que lo distingue (§6.2): `[dominio]_[recurso_a]_infra` es el barril, y `[algo]_[dominio]_[recurso_a]_infra`, uno de sus archivos.

### 4.3.5 core/ completo

```text
core/
├── rules/                                             ← primer nivel de core/
│   ├── responses/                                     ← estructura
│   │   ├── failures/                                  ← dominio
│   │   │   ├── container/                             ← genérico
│   │   │   │   ├── not_found_failures_response_rule.dart
│   │   │   │   ├── validation_failures_response_rule.dart
│   │   │   │   ├── conflict_failures_response_rule.dart
│   │   │   │   ├── unauthorized_failures_response_rule.dart
│   │   │   │   └── infrastructure_failures_response_rule.dart
│   │   │   └── failures_responses_rules.dart          ← barril compuesto del dominio (FailuresResponseRule)
│   │   └── responses_rules.dart                       ← barril compuesto de la estructura
│   │                                                    (ResponseRule, Success, Failure, Unit)
│   ├── data/                                          ← estructura
│   │   ├── [dominio]/                                 ← dominio con un solo archivo
│   │   │   └── [dominio]_data_rule.dart               ← barril compuesto del dominio
│   │   └── data_rules.dart                            ← barril de la estructura
│   ├── policies/                                      ← estructura
│   │   ├── [dominio]/                                 ← dominio con un solo archivo
│   │   │   └── [dominio]_policy_rule.dart             ← barril compuesto del dominio
│   │   └── policies_rules.dart                        ← barril de la estructura
│   ├── services/                                      ← estructura
│   │   ├── [dominio]/                                 ← dominio con varios archivos
│   │   │   ├── container/                             ← genérico
│   │   │   │   ├── reader_[dominio]_service_rule.dart
│   │   │   │   └── writer_[dominio]_service_rule.dart
│   │   │   └── [dominio]_services_rules.dart          ← barril del dominio
│   │   └── services_rules.dart                        ← barril de la estructura
│   ├── consumers/                                     ← estructura
│   │   ├── [dominio]/                                 ← dominio con un solo archivo
│   │   │   └── [dominio]_consumer_rule.dart           ← barril compuesto del dominio
│   │   └── consumers_rules.dart                       ← barril de la estructura
│   └── rules_core.dart                                ← barril de rules/
├── uses/                                              ← primer nivel de core/
│   ├── services/                                      ← estructura
│   │   ├── [dominio]/
│   │   │   ├── container/
│   │   │   │   ├── reader_[dominio]_service_use.dart
│   │   │   │   └── writer_[dominio]_service_use.dart
│   │   │   └── [dominio]_services_uses.dart           ← barril del dominio
│   │   └── services_uses.dart                         ← barril de la estructura
│   ├── origins/                                       ← estructura
│   │   ├── [dominio]/                                 ← dominio con un solo archivo
│   │   │   └── [dominio]_origin_use.dart              ← barril compuesto del dominio
│   │   └── origins_uses.dart                          ← barril de la estructura
│   ├── adapters/                                      ← estructura
│   │   ├── [dominio]/                                 ← dominio con un solo archivo
│   │   │   └── [dominio]_adapter_use.dart             ← barril compuesto del dominio
│   │   └── adapters_uses.dart                         ← barril de la estructura
│   └── uses_core.dart                                 ← barril de uses/
├── infra/                                             ← primer nivel de core/
│   ├── [recurso]/                                     ← estructura (una por recurso externo)
│   │   ├── [dominio]/                                 ← dominio
│   │   │   ├── container/                             ← genérico
│   │   │   │   ├── [algo]_[dominio]_[recurso]_infra.dart
│   │   │   │   └── [otro]_[dominio]_[recurso]_infra.dart
│   │   │   └── [dominio]_[recurso]_infra.dart         ← barril del dominio
│   │   └── [recurso]_infra.dart                       ← barril de la estructura
│   └── infra_core.dart                                ← barril de infra/
└── core.dart                                          ← barril de la capa
```

## 4.4 interface/

La capa interface/ es el punto de entrada y salida del sistema: habla con quien lo usa (§4.5), sea una persona desde una pantalla o una línea de comandos, u otro sistema por una API o una cola de mensajes. Recibe lo que se le pide, se lo pasa a **core/** y entrega lo que **core/** contesta. Es la única capa cuya forma interna decide el proyecto. El **core/** permanece idéntico independientemente de cómo se organice **interface/**.

**interface/ cumple la Base como cualquier otra capa**: sus contenedores, sus barriles, por dónde se entra, sus nombres y la dirección de sus dependencias siguen las mismas reglas que en **configs/** y en **core/** (capítulos 3 y 6).

### 4.4.1 La frontera con core/

**Lo único que la Base fija por dentro de interface/ es cómo habla con core/:**

- **Los consumers son la puerta de entrada a core/** (R13). **interface/** no llega a **core/** por otro camino: usa los consumers, y lo que ellos reciben y devuelven, los data rules y la respuesta universal.
- **Un injection es donde se crea esa comunicación**: instancia un consumer con los service uses que necesita. Es el único lugar del sistema que decide qué implementación se usa (R14), y vive en el contenedor **injections/**, el único de **interface/** que nombra la Base.
- **Todo lo de interface/ que necesita core/ recibe el consumer de un injection.** Nada más en **interface/** instancia un consumer ni un service.

**Y lo que interface/ nunca hace**, se organice como se organice:

- **Implementar lógica de negocio o tomar decisiones de negocio.** Las reglas del producto son de **core/** (R41): **interface/** pide y entrega.
- **Abrir una transacción.** La atomicidad es un método de un service use (R35).
- **Mostrar el mensaje de un fallo.** Lo que ve la persona lo escribe **interface/** a partir del fallo, nunca de su mensaje (§5.3).
- **Usar un paquete de datos.** Lo que trae o guarda datos va por **core/** (§4.5).

### 4.4.2 Lo demás es del proyecto

**Fuera de la frontera, interface/ no tiene forma por defecto.** Qué contenedores tiene, cómo se llaman y cómo se anidan; si la coordinación vive junto a cada pantalla o compartida; si hay layouts, páginas, rutas o comandos. **El proyecto escribe la forma que elige en su mapa** (§8.5): qué es cada contenedor, qué contiene y para qué sirve; las pruebas comprueban **interface/** contra él, y quien llega al proyecto, persona o agente, sabe dónde va cada cosa. Un contenedor puede llamarse `pages/` o `screens/`, `logic/` o `state/`, `components/` o `widgets/`: **lo que cuenta es que cumpla las reglas de los contenedores, de los nombres y de la frontera**, no cómo se llama ni cómo se organiza.

**Las formas recomendadas se siguen, no se imponen.** Kitsune recomienda formas de **interface/** para un tipo de interfaz, como [Kitsune para pantallas](../implementations/screens/kitsune-screens.md), que valen en cualquier tecnología. **Un proyecto que sigue una copia su mapa** (§8.5) **y lo dice en la nota de `interface`**; entonces las pruebas lo comprueban contra ese mapa, como contra cualquier otro. Una forma recomendada parte de la Base: **cita sus reglas por su número, nunca las repite con sus palabras, y no la cambia** (§1.4).

**Cómo se aplica en una tecnología** (lo que ponen su framework, su lenguaje y unos paquetes) **lo enseñan su tutorial y su ejemplo**, que no son normativos.

**Ninguna norma nombra un paquete de terceros.** Un paquete tiene sus versiones, sus cambios y sus incompatibilidades, y Kitsune no controla ninguno. Lo que solo se puede decir con un paquete va en un tutorial.

### 4.4.3 injections/: el punto de conexión entre interface/ y core/

Los injections son el mecanismo de inyección de dependencias del sistema. Es el único lugar donde **interface/** instancia los consumers con sus service uses concretos. Ningún otro elemento de **interface/** instancia services directamente: siempre consume a través de los injections.

**Hay un solo contenedor injections/, y vive a nivel global** (R1). Los injections son globales para toda la capa: cualquier contenedor de **interface/** puede necesitarlos. Por eso viven a nivel global, donde cualquier contenedor de **interface/** los alcanza. Hay dos sitios así, y el proyecto elige:

- **directamente en interface/**: `interface/injections/`;
- **directamente en el contenedor donde el proyecto reúne lo global**: `interface/shared/injections/`, o el nombre que tenga ese contenedor, que el proyecto escribe en su mapa, en `kitsune.json` (§8.5).

Nunca dentro de una pantalla, una ruta, un comando ni ningún otro contenedor. Así se encuentran igual en todo proyecto, y una prueba comprueba que hay una sola, en uno de esos dos sitios, y que no hay otro sitio donde se cree la comunicación con **core/** (§8.4).

El mecanismo concreto de inyección, providers, constructores o contenedor DI, varía según la tecnología. Lo que no varía es su posición en la arquitectura ni su responsabilidad.

### 4.4.4 Lo global de interface/

Lo que no pertenece a una sola pieza (una pantalla, una ruta, un comando), sino que se usa desde varias o desde toda la capa, **lo coloca el proyecto donde decida**: por ejemplo, en un contenedor `shared/` o `common/`, que puede contener también **injections/**. La Base no exige ese contenedor ni le pone nombre, y **qué es global lo decide el proyecto**: los componentes o los diálogos que usan varias pantallas de un frontend, o los presenters y la forma de responder a un fallo que comparten varias rutas de un backend.

Lo global no es una excepción a las fronteras: tampoco contiene lógica de negocio. Y no es el shared kernel (§5.10), que pertenece a **core/** y es una declaración, no un contenedor.

### 4.4.5 La lógica: la coordinación de casos de uso

**Toda interface/ coordina casos de uso**: recibe de los injections los consumers que necesita y los coordina (R34). A la pieza que lo hace esta documentación la llama **la lógica**. **Su contenedor, su nombre y dónde vive los decide el proyecto**: junto a la pantalla, la ruta o el comando que la usa, o con lo global de la capa si la usan varios. Lo que hace depende de quién usa el sistema:

| Tipo de proyecto | Qué hace la lógica |
|---|---|
| Frontend | Coordina y, además, mantiene el estado de la interfaz: lo que la pantalla muestra y cómo cambia. |
| Backend | Pura orquestación, sin estado de interfaz. El punto de entrada (una ruta, un comando, un mensaje) recibe la petición, la pasa a la lógica y entrega lo que vuelve. |

Kitsune no impone el patrón concreto: el gestor de estado en un frontend o la forma del orquestador en un backend son del proyecto.

**Son dos niveles de coordinación.** La lógica coordina casos de uso: llama a uno o varios consumers y combina lo que devuelven. Un consumer coordinador (§2.3) coordina, dentro de **core/**, un solo caso de uso que necesita varios services, de su dominio o de otros; para la lógica es un consumer más.

La frontera es firme: **la lógica solo usa los consumers que le dan los injections, y los coordina**, y en frontend mantiene el estado. Cualquier decisión de dominio debe ser un service en **core/**, nunca vivir en la lógica, y la lógica nunca abre una transacción (R35).

### 4.4.6 El presenter: la forma de lo que entrega un backend

**La regla vale para todos**: la forma en que se entrega un dato es un asunto de entrega y no de dominio. Vive en **interface/**, nunca en el data rule, que permanece agnóstico del transporte (R37).

**En un backend, la pieza que la cumple es el presenter.** El cliente es otro sistema, y lo que recibe tiene una forma de transporte: el cuerpo de una respuesta HTTP o un mensaje en una cola. Un presenter toma un data rule y produce la forma que el cliente espera. Dónde vive y cómo se llama su contenedor lo decide el proyecto.

**En un frontend no hay presenter.** El cliente es la propia pantalla, que lee directamente los campos del data rule. Lo único que queda de esta responsabilidad es dar formato para mostrar, por ejemplo una fecha, y también vive en **interface/** (§5.7).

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

**Cada paquete de fuera va en la capa de su trabajo** (R31), y el proyecto declara la de cada uno que importa, con su porqué (§8.4). **Las bibliotecas del propio lenguaje cuentan igual**: la que lee el disco es de datos, y la que pinta, de la interfaz. **Y lo que trae un archivo generado cuenta para quien lo importa**: un generado no cuenta para la estructura (§3.2.2), pero lo que importa de fuera es de quien lo usa. Si no, cualquier generador sería una puerta para usar un paquete en una capa que no es la suya.

| Qué hace el paquete | Dónde se usa |
|---|---|
| Trae o guarda datos: la base de datos, la red, el disco, un formato | **core/**, en **infra/** y en **uses/** |
| Es la tecnología de la interfaz: pintar, el estado de la pantalla, las rutas, los diálogos | **interface/** y los archivos de arranque (R54) |
| Es puro: no toca datos ni plataforma (colecciones, texto) | Cualquier capa, **rules/** incluido |

**configs/** solo usa paquetes puros, y lo que lee el entorno con que arranca el sistema (§4.2), con lo que dé su tecnología. **interface/ nunca usa un paquete de datos**: nada se salta **core/**. **Un paquete que toca la interfaz y también los datos se evalúa uno por uno**, y su declaración dice qué parte se usa: solo la de la interfaz (de un selector de archivos, el diálogo; la ruta elegida va a **core/**), o un recorrido entero cuya salida es de la interfaz (mostrar un documento, reproducir un vídeo), del que **core/** decide el archivo; o un recorrido de la interfaz que **deja un archivo donde core/ le dice**, y que después solo **core/** lee, mueve o borra (guardar como PDF la página que se muestra). Si no es ninguna de las tres, se envuelve en la capa que le toca o se cambia por otro. **Lo que nadie importa no se declara**, como una biblioteca nativa o una fuente: no puede estar en una capa que no le toca.

**Un paquete propio cuenta como de fuera** si está aparte, con su propio manifiesto, y no conoce el proyecto: no importa nada suyo ni usa sus tipos. Si lo conoce, es código del proyecto en otra carpeta, y se reparte por capas como lo demás.

**Lo que el proyecto implementa él mismo se reparte por capas**: lo que es de **core/**, a **core/**; la configuración, a **configs/**; y la entrada y salida con quien usa el sistema, a **interface/**. **Lo que habla con el sistema operativo**, por la vía que el lenguaje ofrezca para llamar a sus bibliotecas, **es un recurso del que se depende y va en infra/**, aunque lo que pida no sea un dato: por ejemplo, en `core/infra/native/`, calcular una huella con la biblioteca del sistema, cambiar el material de la ventana o traer al frente otra instancia de la aplicación. **La pregunta que lo decide no es si el resultado se ve, sino si el código depende del framework de interface/.** Lo que no depende de él y habla con un recurso externo es **infra/**.

**Lo que esas piezas deciden** (si un enlace se abre, qué entra al pegar, qué proyecto tiene abierto otra instancia) **es de las reglas de core/**: **interface/** lo pide y lo entrega.

### 4.5.1 Lo que no encaja con Kitsune

Una librería no encaja con Kitsune por lo que hace, no por su nombre. **Lo que la hace chocar** es una de estas cosas, y cada una rompe una regla:

| Lo que hace la librería | Qué rompe |
|---|---|
| Impone su propia estructura de carpetas o de capas | Los contenedores y la forma fija (capítulo 3, §4.1) |
| Lee la fuente desde la interfaz: una pieza que hace la consulta, un cargador que lee el disco o la red | R13: **interface/** solo llega a **core/** por los consumers |
| Un modelo que se guarda a sí mismo, o que la interfaz tiene que usar para pintar | R31 y la tabla de arriba: el dato no conoce su tecnología, e **interface/** nunca usa un paquete de datos |
| Un localizador global al que se llama desde cualquier sitio | §4.4: los injections son el único sitio que decide qué servicio se usa. **Encaja si se usa solo desde ahí** |
| Mezcla interfaz y datos sin partes que se puedan separar | Ninguna de las tres formas de usar un paquete de dos capas |
| Pide que las reglas del producto vivan en sus piezas de interfaz | §4.4 y R41: la lógica de negocio es de **core/** |

**Qué se hace con ella**: se envuelve en la capa que le toca, se usa solo la parte que encaja, o se cambia por otra. **Los nombres de las librerías que chocan no van en una norma**, porque cambian: los enseñan los tutoriales, con la versión con que se comprobó.
