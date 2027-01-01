---
title: "Kitsune para pantallas 1.0"
version: "1.0"
spec: "3.0"
---
# Kitsune para pantallas 1.0

**La forma recomendada de Kitsune para una interfaz con pantallas**, sea cual sea su tecnología. La [Documentación Base 3.0](../../spec/index.md) deja la forma de **interface/** al proyecto (R3); esta es una forma probada para el que tiene pantallas. **Esta es la versión 1.0, escrita para la Base 3.0.** Tiene su propia versión: cambia cuando cambia lo que propone para las pantallas, aunque la Base no cambie.

## 1. Lo que contiene

| | Qué es | ¿Normativo? |
|---|---|---|
| [**Kitsune para pantallas**](kitsune-screens.md) | **La forma**: su mapa, los contenedores de `interface/`, las piezas y sus niveles, cómo navega cada una, los barriles, dónde vive y cómo se llama cada pieza, los fallos, cómo se identifica la lógica de negocio, las pruebas que recomienda y los casos que le dieron forma | **No**: un proyecto la sigue copiando su mapa en su `kitsune.json` y diciéndolo en la nota de `interface`. Desde ahí se comprueba contra su mapa, como cualquier proyecto (§4.4.2, §8.5) |

## 2. Cómo se aplica en cada tecnología

**La forma no depende del framework, del lenguaje ni de los paquetes** (§4.4.2 de la Base). Cómo se aplica en una tecnología lo enseñan su tutorial y su ejemplo, que no son normativos: construyen un proyecto real que la sigue, y reúnen en un capítulo lo que ponen su framework, su lenguaje y sus paquetes.

| Tecnología | Tutorial | Lo que pone la tecnología |
|---|---|---|
| Flutter | [`kitsune_task_flow`](../../tutorials/flutter/kitsune-task-flow/index.md) | [Flutter y Dart](../../tutorials/flutter/kitsune-task-flow/11-flutter-and-dart.md) |
| Jaspr | [`kitsune_task_board`](../../tutorials/jaspr/kitsune-task-board/index.md) | [Jaspr y Dart](../../tutorials/jaspr/kitsune-task-board/08-jaspr-and-dart.md) |

**Con un agente de código**, en estas tecnologías o en cualquier otra, está [el agente de Kitsune](../../agents/agent/index.md): uno para todas.

## 3. Las versiones

| Kitsune para pantallas | Escrita para la Base |
|---|---|
| **1.0** | 3.0 |

Un proyecto que la sigue lo dice en la nota de `interface` de su `kitsune.json`, con su versión: *«based on the recommended form Kitsune for screens 1.0»*.
