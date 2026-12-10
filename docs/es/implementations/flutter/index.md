---
title: "Kitsune para Flutter 1.0"
version: "1.0"
spec: "2.1"
---
# Kitsune para Flutter 1.0

**Kitsune Architecture en [Flutter](https://flutter.dev)**: lo que la [Documentación Base 2.1](../../spec/index.md) deja a cada tecnología, escrito para esta, y lo que hace falta para aplicarlo. **Esta es la versión 1.0, que implementa la Base 2.1.** Tiene su propia versión: cambia cuando cambia lo que fija para Flutter, aunque la Base no cambie.

## Lo que contiene

| | Qué es | ¿Normativo? |
|---|---|---|
| [**Kitsune para Flutter**](kitsune-flutter.md) | **La norma**: la estructura de `interface/`, sus piezas y sus niveles, cómo navega cada una, dónde vive y cómo se llama | **Sí**: un proyecto Kitsune en Flutter la cumple como cumple la Base |
| [**Con un agente**](with-an-agent.md) | Cómo instalar y usar el agente que va en pareja con esta versión | No |
**Y va en pareja con otras dos cosas**, que están en sus propias secciones porque no son la implementación, sino formas de aprenderla y de trabajar con ella:

| | Qué es | Dónde está |
|---|---|---|
| [**El tutorial de Kitsune para Flutter 1.0**](../../tutorials/flutter/index.md) | Construye una app real, [`kitsune_task_flow`](https://github.com/Kitsune-Architecture/kitsune_task_flow), etapa a etapa, explicando cada idea la primera vez que aparece | En «Tutoriales» |
| [**El agente de Kitsune para Flutter 1.0**](../../agents/flutter/index.md) | Un agente de código preparado para un proyecto Kitsune para Flutter, con su método y su setup | En «Agentes por implementación» |

## Por dónde empezar

- **Si no conoces Kitsune**, por [el tutorial](../../tutorials/flutter/index.md): enseña la Base y la norma a la vez, sobre código que compila.
- **Si ya la conoces**, por [la norma](kitsune-flutter.md), y el tutorial cuando haga falta un ejemplo.
- **Si vas a trabajar con un agente de código**, instala primero [el agente](with-an-agent.md): prepara la carpeta de trabajo y sigue un método fijo con cada rama. Todo su detalle está en [el agente de Kitsune para Flutter 1.0](../../agents/flutter/index.md), en «Agentes por implementación».

## Las versiones, en pareja

| Kitsune para Flutter | Implementa la Base | Su tutorial | Su agente |
|---|---|---|---|
| **1.0** | 2.1 | [Tutorial de Kitsune para Flutter 1.0](../../tutorials/flutter/index.md) | [El agente de Kitsune para Flutter 1.0](../../agents/flutter/index.md) |

Un proyecto declara las dos versiones, por ejemplo *Kitsune 2.1 y Kitsune para Flutter 1.0*, y si usa el agente, el del mismo número.
