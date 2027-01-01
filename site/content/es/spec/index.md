---
title: "Kitsune Architecture 3.0 · Documentación Base"
---
![Kitsune Architecture](images/cover.png)

# Kitsune Architecture

**Documentación Base** · Guía de estructura, principios y reglas fundamentales

Versión 3.0. La anterior es la [2.0](../archive/2.0/index.md).

## Índice de contenidos

- [1. Introducción](01-introduction.md)
- [2. Principios de la Arquitectura](02-principles.md)
- [3. Contenedores: El concepto central](03-containers.md)
- [4. Estructura del Proyecto](04-structure.md)
- [5. Flujo de Datos](05-data-flow.md)
- [6. Convenciones de Nomenclatura](06-naming.md)
- [7. Reglas Fundamentales](07-rules.md)
- [8. Testing](08-testing.md)
- [Glosario](09-glossary.md)
- [Kitsune frente a otras arquitecturas](10-other-architectures.md)

## Qué cambia en la 3.0

**La idea**: la Base fija lo que tiene que ser igual en todo proyecto y lo que se puede comprobar sin conocer la tecnología. La forma de **interface/** es del proyecto.

- **Dos tipos de contenedor en lugar de seis**: el contenedor con nombre y el genérico, `container/` ([§3.2](03-containers.md#32-los-dos-tipos-de-contenedor)). Capa, estructura y dominio quedan como palabras para el papel de un contenedor, no como tipos, y **sub-capa desaparece**: **rules/**, **uses/** e **infra/** se llaman por su nombre.
- **La forma fija** sustituye a la jerarquía: las tres capas, los tres contenedores de **core/**, las estructuras de **rules/** y **uses/**, y el contenedor **injections/** de **interface/** ([§3.4](03-containers.md#34-la-forma-fija), R1). En **core/** y **configs/**, de cada estructura cuelgan sus dominios (R2). La excepción de **configs/** desaparece.
- **interface/ se organiza como el proyecto necesite** (R3, [§4.4](04-structure.md#44-interface)). La Base solo fija su frontera con **core/**: los consumers son la puerta, los injections crean la comunicación, y lo que **interface/** nunca hace.
- **Los injections viven en un solo contenedor `injections/`, a nivel global**, porque son globales para toda la capa: directamente en **interface/** o directamente en su contenedor de lo global, como `interface/shared/injections/` ([§4.4](04-structure.md#443-injections-el-punto-de-conexión-entre-interface-y-core), R1, R14). **shared/ deja de ser obligatoria**: dónde vive lo global de **interface/** lo decide el proyecto.
- **El mapa de interface/** ([§8.5](08-testing.md#85-el-mapa-de-interface)): todo proyecto tiene un `kitsune.json`, con su esquema publicado, que dice qué versión de la Base sigue y escribe la forma de **interface/**: qué es cada contenedor, qué contiene y para qué sirve. Las pruebas comprueban **interface/** contra él, y quien llega al proyecto, persona o agente, sabe dónde va cada cosa. De **configs/** y de **core/**, cuya forma fija la Base, solo dice qué guarda cada contenedor de **configs/** y qué recurso es cada estructura de **infra/**, lo único que crea en ellas el proyecto.
- **La lógica** deja de ser el contenedor `logic/`: es la pieza que coordina, y su contenedor y su sitio los decide el proyecto (R34, R35).
- **Los nombres llevan cada contenedor hasta el del primer nivel de core/ o de interface/, sin saltarse ninguno** (R11, R39, [§6.2](06-naming.md#62-archivos)), sea del tipo que sea. En **core/** no cambia nada. En **interface/**, un contenedor que agrupa un tipo de elementos entra solo como el tipo del elemento que es el archivo (`projects_page_home`, de `home_layout`; `project_list_view_projects_home`), lo demás llega hasta el primer nivel (`message_component_shared`), y **dos archivos de interface/ no se llaman igual** (R53, nueva).
- **Las formas recomendadas se siguen, no se imponen** ([§4.4](04-structure.md#442-lo-demás-es-del-proyecto)): un proyecto que sigue una copia su mapa y lo dice; la Base no impone ninguna. Kitsune para pantallas deja de ser una norma y pasa a ser la forma recomendada para una interfaz con pantallas. Una forma recomendada cita las reglas de la Base y no las repite.
- **Cómo cambia la Base** ([§1.4](01-introduction.md#14-cómo-cambia-la-base)): una versión publicada se congela, y una implementación nunca la cambia.
- **Las pruebas de arquitectura comprueban todas las reglas de los contenedores**, R1 a R11 y R53, sin preguntar cómo se organiza **interface/** ([§8.4](08-testing.md#84-pruebas-de-arquitectura)).
- **Las reglas de los contenedores cambian de contenido** (R1 a R6) y se ajustan (R7 a R11), sin cambiar de número.
- **El shared kernel solo comparte datos y reglas puras** ([§5.10](05-data-flow.md#510-tipos-compartidos-entre-dominios), R50, nueva): un dominio del kernel solo tiene data rules y policies, nunca un service, y la lista solo cuenta en R38 y R43.
- **Un service hace una tarea o varias de su dominio**, y el proyecto decide si lo divide ([§2.3](02-principles.md#231-estructura-fija-del-service-use)). **Dividirlo es crear otro service, con su contrato**: desaparece la parte de un service, que no tenía contrato. Todo service use implementa un service rule, y uno solo, y un service rule puede tener varios service uses (R33); se comprueba (§8.4).
- **El consumer uno a uno es de un service, y existe si interface/ lo usa.** El consumer coordinador junta varios services, de su dominio o de otros (R49). **Qué hace cuando un paso falla lo dice el [§5.8.2](05-data-flow.md#582-cuando-falla-un-paso-de-un-coordinador)**, y la respuesta universal gana `andThen` y `map` para llevarla sin construirla (R29).
- **Solo infra/ toca un recurso externo** (R51, nueva), con su prueba: la lista de paquetes marca cuáles tocan un recurso.
- **configs/ no depende de ninguna capa** (R55, nueva, lo que ya decía el [§4.2](04-structure.md#42-configs)), y **rules/ no lee configs/** (R31): si una regla necesita un valor de configuración, el service se lo pasa.
- **El caso atómico entre dominios** usa las policies y el adapter del otro dominio, nunca su service, y se declara (R35, [§5.9](05-data-flow.md#59-atomicidad-y-transacciones)); fuera de él, un service no usa las piezas de otro dominio (R43, R44, R47).
- **Un service use no recibe nada al crearse** (R52, nueva): toma él mismo su infra/, y lo que da otro service le llega como parámetro de un método, por un consumer coordinador.
- **Un elemento de infra/ puede usar otro de infra/ para su propio recurso**, por su barril y sin ciclos (R16): una base de datos que pregunta a los archivos dónde vive. Lo que combina varios recursos para un caso de uso sigue siendo del service (R25).
- **Nada importa el archivo de arranque** (R54, nueva), y `main.lang` se llama así ([§4.1](04-structure.md#41-raíz-del-proyecto)): «punto de entrada» queda solo para el elemento de interface/ que inicia el flujo.
- **Un data rule no lleva de dónde se leyó**, pero un lugar que es el dato es un campo como otro (R22): se distinguen preguntando si seguiría significando lo mismo con otra fuente.
- **Lo que no conoce ninguna tecnología es rules/** ([§4.3](04-structure.md#43-core)): uses/ e infra/ la implementan con la del proyecto.
- **Corregido**: un dominio anidado se nombra de dentro hacia fuera, `tasks_projects_service_rule` (la 2.0 decía `projects_tasks_service_rule`).

## Para llevarla a un proyecto

[Kitsune para pantallas 1.0](../implementations/screens/index.md), la forma recomendada para una interfaz con pantallas, tiene sus tutoriales en [Flutter](../tutorials/flutter/kitsune-task-flow/index.md) y en [Jaspr](../tutorials/jaspr/kitsune-task-board/index.md).

Un proyecto que ya sigue Kitsune tiene su guía de migración: [de la 2.0 a la 3.0](../migration/v2.0-to-v3.0.md) o [de la 1.0 a la 3.0](../migration/v1.0-to-v3.0.md). Uno que tiene código y todavía no la sigue, la guía para [adoptar Kitsune en un proyecto existente](../guides/adopting-kitsune.md).
