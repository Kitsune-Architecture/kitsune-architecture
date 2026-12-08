---
title: "Adoptar Kitsune"
spec: "2.1"
---
# Adoptar Kitsune

**Cómo se lleva Kitsune a un proyecto y cómo se mantiene ahí**: lo que la [Base](../spec/index.md) deja decidir al equipo, y lo que conviene hacer cuando algo no encaja. **No es normativa**: no añade reglas, y donde cita una, la regla está en la Base. Es lo que funcionó en proyectos reales, escrito para que el siguiente no tenga que descubrirlo.

## Una sola fuente de verdad

**La especificación no se copia en el proyecto.** Un resumen de una especificación externa se queda viejo en cuanto sale una versión nueva, y el equipo acaba leyendo como cierto algo que dejó de serlo. Si alguien necesita saber qué es un contenedor o cómo funciona un barril, va a la Base.

**Lo que el proyecto sí escribe es cómo la aplica**, en un documento suyo y corto:

- **la versión de Kitsune que adopta**, y desde cuándo;
- **sus dominios** y **el reparto de su `interface/`**, que son lo que la Base deja al equipo;
- **lo que declara**: el *shared kernel*, los consumers coordinadores, los casos atómicos;
- **los casos abiertos** que esperan respuesta de la especificación.

**Ante una duda de estructura, mira antes el proyecto de ejemplo** —[`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow), con [su guía](../implementations/flutter/guide/index.md)—: es pequeño, completo, y sus comentarios explican por qué cada archivo vive donde vive. Resuelve más dudas que cualquier explicación.

## La versión que adopta

**El proyecto dice qué versión de Kitsune sigue**, en un sitio que se pueda comprobar: el ejemplo la declara en su `pubspec.yaml` (`kitsune: spec: "2.1"`) y una prueba vigila que su README diga lo mismo.

**Pasar a una versión nueva no es automático.** Se lee su guía de migración —la de la [2.0 a la 2.1](../migration/v2.0-to-v2.1.md), por ejemplo—, se decide en equipo, se anota la decisión y se hace en un trabajo propio. Hasta entonces, rige la versión declarada.

## Los dominios

> **Base**: [el Dominio](../spec/03-containers.md#dominio) y [los tipos compartidos entre dominios](../spec/05-data-flow.md#510-tipos-compartidos-entre-dominios).

Los dominios son **el único nivel que el equipo define con libertad**, y el único con significado de negocio. Se repiten en cada Estructura: un dominio `tasks` aparece en `core/rules/data/tasks/`, en `core/rules/services/tasks/`, en `core/uses/adapters/tasks/`, y así con el resto.

### Qué es un dominio

**Algo es un dominio si tiene ciclo de vida propio** —se crea, cambia y desaparece por su cuenta— **y contratos propios**. La pista más fiable suele estar en la especificación del producto: lo que ya se describe aparte, con sus propias reglas, suele ser un dominio.

**Los nombres van en inglés y en plural**, como en el ejemplo (`projects/`, `tasks/`). La interfaz habla el idioma del producto; el código, no.

### Lo que no es un dominio

**No todo lo que tiene nombre en el producto es un dominio.** Crear uno sin estado propio es inventar estructura donde no la hay:

- **Un servicio derivado sin datos propios** —un índice que se calcula al abrir, unas estadísticas que salen de otro registro, los enlaces que están dentro de un texto— **vive en el dominio de lo que consulta**.
- **Un marco de la interfaz** —una barra lateral, un panel— no es un dominio: es interfaz. **Lo que ese marco recuerda** —qué grupos están plegados— es estado de la sesión, y vive en el dominio que la guarda.
- **La presentación de eventos ajenos**, como unas notificaciones que enseñan lo que pasó en otros dominios, tampoco.

### La tabla de dominios

**El documento del proyecto lleva una tabla con sus dominios**, qué agrupa cada uno y por qué está separado:

| Dominio | Qué agrupa | Notas |
|---|---|---|
| `projects` | Crear, abrir y borrar un proyecto | |
| `tasks` | Los pendientes de un proyecto | Referencia al proyecto por id |

**La tabla se mantiene con el código**: un dominio nuevo entra en ella **en el mismo cambio** que lo crea. Un dominio que existe en `core/` y no en la tabla es un dominio que nadie sabe de quién es. Y **se avisa antes de crear uno**: crear un dominio edita el barril de su padre, y ahí es donde chocan dos trabajos a la vez.

### Las decisiones de granularidad

**Las decisiones que costaron se anotan, con su porqué**, para que nadie las rehaga desde cero. Dos criterios que suelen decidirlas:

- **Lo que está demasiado acoplado para separarse va entero**, aunque sea grande. Si crece, se subdivide **dentro**, con sub-dominios o contenedores de tipo Nombre, no partiéndolo en dominios hermanos.
- **Lo que se distingue de verdad va por separado**, aunque los dominios salgan pequeños. La referencia por id hace que eso no cueste caro: muchos dominios pequeños no se convierten en un grafo de dependencias.

## Las carpetas no se crean vacías

**Una carpeta nace cuando hay algo que meter dentro.** Los contenedores fijos de `core/` existen desde el principio porque la Base los fija; todo lo demás —un dominio, `components/` en una pantalla, una carpeta nueva en `shared/`— aparece con su primer archivo. Una carpeta vacía «por si acaso» es estructura sin contenido.

## Una fuente simulada

Muchas veces la fuente real de un dominio —un servicio en línea, una API de terceros— llega tarde, y la interfaz no puede esperarla. **Una fuente simulada permite conectar `core/` con la interfaz desde el principio**, si se modela bien:

- **Vive en `infra/`**, como la real (`infra/memory/`), no más arriba.
- **Devuelve el dato crudo con la forma de la fuente definitiva**: el JSON tal como lo dará la API, no una forma cómoda. **Una prueba fija esa forma cruda.**
- **Los services se subdividen por fuente**, con un contenedor de tipo Nombre (`uses/services/<dominio>/memory/`), como el ejemplo `reader/`–`writer/` de [los nombres](../spec/06-naming.md#ejemplos-de-construcción-por-posición).

Así, **el día del cambio** aparece `infra/http/` al lado, con su service en `uses/services/<dominio>/http/`, y solo se tocan esas carpetas y una línea de cada injection. **Si hubiera que tocar un origin, un adapter o un data rule, el simulacro se habría modelado al revés.**

## El *shared kernel* en la práctica

> **Base**: [los tipos compartidos entre dominios](../spec/05-data-flow.md#510-tipos-compartidos-entre-dominios).

Hay reglas que usan varios dominios **y que son la misma para todos**: comparar dos listas, la forma guardada de una fecha, cómo se acuña un identificador, el plazo de una papelera. Si vivieran dentro de uno de sus usuarios, los demás dependerían de él sin razón.

- **El kernel es una declaración, no una carpeta.** Cada concepto sigue siendo su propio dominio y se declara común en la lista del proyecto —en el ejemplo, `kernelArchitecture`, en `test/architecture/pairs_architecture.dart`—, **cada uno con su porqué**. Las pruebas de arquitectura la aplican.
- **Entra en el mismo cambio que el código.** Si el documento del proyecto tiene una tabla del kernel, la lista de las pruebas es la fuente de verdad y la tabla la resume: **un dominio que entra en una entra en la otra a la vez**.
- **Los criterios de admisión no se relajan**: sin estado, sin identidad propia, idéntico para todos sus usuarios y sin conocer a ningún dominio que no sea del kernel. Un kernel que admite cualquier cosa es el cajón de sastre que se quería evitar.

## Desviaciones: ninguna

**Un proyecto Kitsune sigue la especificación tal como está.** No se adapta la arquitectura a la conveniencia del proyecto. No es una preferencia de estilo: una arquitectura que se dobla cada vez que estorba deja de ser una arquitectura y pasa a ser una costumbre, y al cabo de un año nadie sabe qué regla sigue en pie.

**Si algo no encaja, el orden es este:**

1. **Comprobar que la especificación no lo cubre ya.** Casi siempre lo cubre, y lo que parecía un hueco era desconocer la Base.
2. **Replantear el diseño** para que encaje. Kitsune no depende del lenguaje ni del framework; si algo no cabe, lo más probable es que el problema esté en cómo se planteó la pieza.
3. **Proponerlo aguas arriba**, con la plantilla *Spec change* ([cómo contribuir](../../../CONTRIBUTING.md)), si de verdad es un vacío de la especificación y no un caso particular del proyecto.

**Lo que no es una salida**: inventar una capa, saltarse un barril, poner un archivo donde resulte cómodo o abrir una excepción «solo por esta vez».

**Definir los dominios y las sub-capas de `interface/` no es desviarse**: la especificación deja esos niveles al equipo, y rellenarlos es cumplirla. Lo que no cabe es inventar niveles que la especificación no contempla.

## Cuando la especificación y el código no coinciden

1. **Si el código se aparta sin razón, se corrige el código.**
2. **Si la falta no cabe en el trabajo en curso**, se declara: entra en la lista de excepciones de las pruebas de arquitectura, archivo por archivo, **con el trabajo que la resolverá escrito al lado** ([§8.4](../spec/08-testing.md#84-pruebas-de-arquitectura)). La lista solo puede vaciarse.
3. **Si la especificación es ambigua o no cubre el caso**, no se resuelve por criterio propio: se pregunta a quien mantiene la arquitectura, se abre el caso aguas arriba y se anota en el documento del proyecto como **caso abierto**, con su enlace, hasta que se resuelva.

**Y antes de decir «Kitsune no permite esto», se cita la regla.** Si no hay una regla que citar, no es una prohibición: es un caso abierto.

## Adoptar con código previo

Un proyecto que ya existe no se pasa a Kitsune de una vez, pero **tampoco «poco a poco», sin más**: una lista que espera a que alguien toque cada archivo no se mueve.

1. **Primero, las pruebas de arquitectura.** Se escriben las reglas de la Base y de la implementación de su tecnología, y se ejecutan sobre el código tal como está.
2. **Lo que falla entra en la lista de excepciones**, cada entrada con el trabajo que la resolverá. Las pruebas pasan en verde **con la lista llena**, y desde ese momento **no puede crecer**: una falta nueva las pone en rojo.
3. **La lista tiene su propio trabajo que la vacía**, partido en bloques. Entre medias, cada trabajo que toca una parte puede sacar lo suyo, y **lo nuevo nace cumpliendo**.
4. **Cuando una regla se queda sin excepciones, deja de admitirlas**: su prueba pasa a fallar ante cualquier falta, sin lista.

Lo mismo vale para una regla nueva que llega con una versión de Kitsune: nace con la lista de lo que todavía no la cumple, y con el trabajo que la vacía.
