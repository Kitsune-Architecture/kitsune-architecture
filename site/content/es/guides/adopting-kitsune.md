---
title: "Adoptar Kitsune en un proyecto existente"
spec: "3.0"
---
# Adoptar Kitsune en un proyecto existente

**Para un proyecto que ya tiene código y no sigue Kitsune**: cómo se lleva a la arquitectura sin pararlo. **No es normativa**: no añade reglas, y donde cita una, la regla está en la [Base](../spec/index.md). Es lo que funcionó en proyectos reales, escrito para que el siguiente no tenga que descubrirlo.

**Un proyecto nuevo no necesita esta guía**: nace con la [Base](../spec/index.md), su `kitsune.json` y, si su interfaz tiene pantallas, la forma recomendada [Kitsune para pantallas](../implementations/screens/index.md), con el tutorial de su tecnología, si lo hay, y [el agente de Kitsune](../agents/agent/index.md), que es uno para cualquier tecnología. **Un proyecto que ya sigue Kitsune y cambia de versión** tiene su guía de migración: [de la 2.0 a la 3.0](../migration/v2.0-to-v3.0.md) o [de la 1.0 a la 3.0](../migration/v1.0-to-v3.0.md).

**La idea en una línea**: no se pasa todo de una vez, pero **tampoco «poco a poco», sin más**, porque una lista que espera a que alguien toque cada archivo no se mueve. **Las pruebas de arquitectura dicen lo que falta, la lista de excepciones de `kitsune.json` lo declara y un trabajo propio la vacía.** Los pasos, en orden:

1. [Lo que se decide antes de mover nada](#1-lo-que-se-decide-antes-de-mover-nada): la versión, el `kitsune.json` y el documento del proyecto.
2. [Los dominios del código que ya existe](#2-los-dominios-del-código-que-ya-existe).
3. [Las tres capas y el mapa de interface/](#3-las-tres-capas-y-el-mapa-de-interface), al lado del código viejo.
4. [Las pruebas, con la lista llena](#4-las-pruebas-con-la-lista-llena).
5. [Vaciar la lista por bloques](#5-vaciar-la-lista-por-bloques).

## 1. Lo que se decide antes de mover nada

### 1.1 La versión, en kitsune.json

**Todo proyecto Kitsune tiene su `kitsune.json`**, en la raíz del proyecto, fuera de la carpeta del código ([§8.5](../spec/08-testing.md#85-el-mapa-de-interface)). Es lo primero que se crea, porque es donde el proyecto dice que sigue Kitsune y **qué versión de la Base** (`base`). **Si sigue una forma recomendada**, como Kitsune para pantallas, lo dice la nota de `interface`, con su versión. Las pruebas de otra versión lo dicen y no comprueban nada, así que nadie tiene que adivinarlo. **En Dart**, la herramienta de Kitsune aprende el mapa de un proyecto que ya cumple la Base (`learn`) y enumera lo que falta declarar; mientras no la cumple, el mapa se escribe a mano. **Se adopta la versión actual**, entera: no se empieza por una anterior para migrar después.

### 1.2 Una sola fuente de verdad

**La especificación no se copia en el proyecto.** Un resumen de una especificación externa se queda viejo en cuanto sale una versión nueva, y el equipo acaba leyendo como cierto algo que dejó de serlo. Si alguien necesita saber qué es un contenedor o cómo funciona un barril, va a la Base.

**Lo que el proyecto declara para que las pruebas lo sepan va en su `kitsune.json`**, cada declaración con su porqué ([§8.5](../spec/08-testing.md#85-el-mapa-de-interface)):

- **el mapa de interface/**: qué es cada contenedor, qué contiene y para qué sirve;
- **las listas del [§8.4](../spec/08-testing.md#84-pruebas-de-arquitectura)**: la capa de cada paquete de fuera, el *shared kernel*, los consumers coordinadores y los casos atómicos, los comprobantes, el inventario de los data rules y las excepciones;
- **los casos abiertos** ([§1.4.1](../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)): lo que ninguna regla cubre y cómo lo resolvió el proyecto.

**Lo que no cabe ahí lo escribe el proyecto en un documento suyo y corto**:

- **sus dominios**, con qué agrupa cada uno y por qué está separado, que es lo que la Base deja al equipo;
- y, mientras dura la adopción, **los bloques que faltan**, en orden.

## 2. Los dominios del código que ya existe

> **Base**: [el dominio](../spec/03-containers.md#323-tres-palabras-para-el-papel-de-un-contenedor) y [los tipos compartidos entre dominios](../spec/05-data-flow.md#510-tipos-compartidos-entre-dominios).

**Los dominios son el primer trabajo**, porque todo lo demás se reparte por ellos: un dominio `tasks` aparece en `core/rules/data/tasks/`, en `core/rules/services/tasks/`, en `core/uses/adapters/tasks/`, y así con el resto. Son **el nivel de core/ que el equipo define con libertad**, y el único con significado de negocio.

**Algo es un dominio si tiene ciclo de vida propio** (se crea, cambia y desaparece por su cuenta) **y contratos propios**. En un proyecto que ya existe, las pistas están en la especificación del producto, en lo que ya se describe aparte con sus propias reglas, y en lo que la fuente ya guarda por separado: una tabla, una colección, un recurso de la API. **El reparto que tiene el código viejo no es una pista**: puede estar repartido por pantallas o por capas técnicas.

**No todo lo que tiene nombre en el producto es un dominio.** Crear uno sin estado propio es inventar estructura donde no la hay:

- **Un servicio derivado sin datos propios** (un índice que se calcula al abrir, unas estadísticas que salen de otro registro, los enlaces que están dentro de un texto) **vive en el dominio de lo que consulta**.
- **Un marco de la interfaz** (una barra lateral, un panel) no es un dominio: es interfaz. **Lo que ese marco recuerda** (qué grupos están plegados) es estado de la sesión, y vive en el dominio que la guarda.
- **La presentación de eventos ajenos**, como unas notificaciones que enseñan lo que pasó en otros dominios, tampoco.

**Para la granularidad, dos criterios**:

- **Lo que está demasiado acoplado para separarse va entero**, aunque sea grande. Si crece, se subdivide **dentro**, con sub-dominios o agrupaciones ([R5](../spec/07-rules.md#r5)), no partiéndolo en dominios hermanos. **Un service que crece se divide en otros services del mismo dominio**, cada uno con su contrato ([§2.3.1](../spec/02-principles.md#231-estructura-fija-del-service-use)).
- **Lo que se distingue de verdad va por separado**, aunque los dominios salgan pequeños. La referencia por id hace que eso no cueste caro.

**Lo que usan varios dominios por igual** (la forma guardada de una fecha, cómo se acuña un identificador) no se queda dentro de uno de ellos: es su propio dominio, declarado como *shared kernel* con los criterios del [§5.10](../spec/05-data-flow.md#510-tipos-compartidos-entre-dominios). **Solo tiene data rules y policies** ([R50](../spec/07-rules.md#r50)): si necesita una operación, es un dominio normal. En un código viejo suele estar en una carpeta de utilidades.

**El resultado es una tabla en el documento del proyecto**, con cada dominio, qué agrupa y por qué está separado. **Las decisiones que costaron se anotan, con su porqué**, para que nadie las rehaga desde cero:

| Dominio | Qué agrupa | Notas |
|---|---|---|
| `projects` | Crear, abrir y borrar un proyecto | |
| `tasks` | Los pendientes de un proyecto | Referencia al proyecto por id |

## 3. Las tres capas y el mapa de interface/

**Se crean las tres capas en la carpeta del código** ([§4.1](../spec/04-structure.md#41-raíz-del-proyecto)), con la forma fija ([§3.4](../spec/03-containers.md#34-la-forma-fija)): en **core/**, **rules/**, **uses/** e **infra/**, con las estructuras de los dos primeros; en **interface/**, un solo contenedor **injections/**, a nivel global. **Todo lo demás nace con su primer archivo**: un dominio, un recurso de **infra/**, un contenedor de **interface/**.

**La forma de interface/ se decide y se escribe en el mapa** ([R3](../spec/07-rules.md#r3), [§8.5](../spec/08-testing.md#85-el-mapa-de-interface)). Si la interfaz tiene pantallas, lo más corto es seguir Kitsune para pantallas y copiar su mapa. **Se escribe la forma a la que se va, no la que tiene el código viejo**: el mapa dice dónde va cada cosa, y es lo que lee quien añade algo, persona o agente. Lo que el mapa permite y el proyecto aún no usa no es una falta.

**El código viejo se queda donde está**, sin moverlo todavía. Moverlo de golpe a la capa que parece suya solo le cambia la ruta: sigue sin cumplir, y ahora parece que cumple. **Las pruebas lo marcarán, y entra en la lista** con el resto.

## 4. Las pruebas, con la lista llena

1. **Se añaden las pruebas de arquitectura** de la Base ([§8.4](../spec/08-testing.md#84-pruebas-de-arquitectura)) y las que recomiende la forma que sigue, si sigue una, y **se ejecutan sobre el código tal como está**. En Dart no se escriben: las trae la herramienta de Kitsune, [`kitsune_check_dart`](https://github.com/Kitsune-Architecture/kitsune_check_dart), que lee el código, el mapa y las listas de `kitsune.json`.
2. **Lo que falla entra en la lista de excepciones**, `exceptions` de `kitsune.json`, por regla y archivo, cada grupo **con el bloque que la resolverá** (`resolvedBy`). Las pruebas pasan en verde **con la lista llena**.
3. **Desde ese momento la lista no puede crecer** (§8.4): una falta nueva pone las pruebas en rojo. **Lo nuevo nace cumpliendo**, aunque viva al lado de lo viejo.

**Lo que se declara no es una excepción.** Un paquete con su capa, un dominio del kernel, un consumer coordinador con los dominios que usa o un caso atómico van en sus propias listas, porque la Base los permite si se declaran. Declarar es decidir: cada uno lleva su porqué, y se revisa como cualquier otra decisión de diseño.

## 5. Vaciar la lista por bloques

**La lista tiene su propio trabajo que la vacía, partido en bloques**, y el documento del proyecto dice cuáles faltan.

**Lo mecánico va primero, y por tipo**: lo que se corrige igual en todo el proyecto sin pensar cada caso, como los nombres, los barriles o la forma de un constructor. También **lo que no admite excepciones**, que la herramienta señala. Lo demás va por dominios.

**Después, un bloque es un dominio entero, de abajo arriba**: sus data rules, sus policies y sus contratos en `core/rules/`, lo que lee en `infra/`, su origin, su adapter y su service en `core/uses/`, su injection en **injections/**, y después la parte de `interface/` que lo usa. **Por qué así**: la interfaz no puede pasar a Kitsune antes que el núcleo que consume, y al terminar cada bloque **la aplicación funciona** y un dominio está entero. Empieza por el dominio que menos dependa de los demás; el *shared kernel*, el primero.

**Entre medias**, cada trabajo que toque una parte puede sacar lo suyo de la lista. Pero **no se espera a eso**: los bloques avanzan por su cuenta.

**Dentro de un bloque, primero las faltas que tapan a otras** ([§8.4](../spec/08-testing.md#84-pruebas-de-arquitectura)): un campo que guarda el reloj, o un método que recibe el recurso.

**Una excepción que ya no ocurre también hace fallar las pruebas**, así que se borra en cuanto se resuelve: la lista dice siempre lo que falta de verdad. **Cuando una regla se queda sin excepciones, vigila todo el proyecto**: cualquier falta la pone en rojo. **Cuando la lista se vacía, la adopción ha terminado**, y el proyecto es un proyecto Kitsune como cualquier otro.

**Lo mismo vale para una regla nueva** que llega con una versión de Kitsune: nace con la lista de lo que todavía no la cumple, y con el trabajo que la vacía.

## 6. Desviaciones: ninguna

**La lista no es una desviación**: cada entrada tiene un destino y una prueba que impide que crezca. **Lo que no es una salida**: inventar una capa, saltarse un barril, poner un archivo donde resulte cómodo, cambiar el mapa para que las pruebas pasen, o meter una entrada en la lista «solo por esta vez».

**Si algo del código viejo no encaja, el orden es este:**

1. **Comprobar que la especificación no lo cubre ya.** Casi siempre lo cubre, y lo que parecía un hueco era desconocer la Base. Para una librería que choca, el [§4.5.1](../spec/04-structure.md#451-lo-que-no-encaja-con-kitsune) dice qué rompe y qué se hace con ella.
2. **Replantear el diseño** para que encaje. Lo más probable es que el problema esté en cómo se planteó la pieza, y la adopción es el momento de plantearla otra vez.
3. **Declararlo como caso abierto**, si de verdad es un vacío de la especificación: el proyecto lo resuelve sin contradecir ninguna regla, lo declara en `openCases` de su `kitsune.json` y, si quiere, lo envía a Kitsune con la plantilla *Open case*. Los pasos, en el [§1.4.1](../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre).

**Y antes de decir «Kitsune no permite esto», se cita la regla.** Si no hay una regla que citar, no es una prohibición: es un caso abierto.
