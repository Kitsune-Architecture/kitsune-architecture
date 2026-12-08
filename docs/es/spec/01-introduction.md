---
title: "1. Introducción"
---
# 1. Introducción

## 1.1 El problema que Kitsune resuelve

Todo proyecto de software comienza ordenado. Las primeras semanas el código es claro, las carpetas tienen sentido y el equipo sabe dónde está cada cosa. Pero a medida que el proyecto crece con nuevos dominios, más desarrolladores y más requerimientos, ese orden se erosiona.

Sin reglas estructurales firmes, los proyectos derivan hacia los mismos problemas de siempre:

- Lógica de negocio mezclada con lógica de presentación.
- Dependencias cruzadas entre partes del sistema que deberían ser independientes.
- Carpetas y archivos creados donde resulta conveniente, no donde corresponde.
- Convenciones distintas entre desarrolladores del mismo equipo.
- Refactorizaciones costosas cada vez que el sistema necesita escalar.

El resultado es un sistema que funciona pero que nadie puede mantener con confianza. Cada cambio se vuelve riesgoso, cada nuevo integrante necesita semanas para orientarse, y escalar se convierte en sinónimo de desordenar.

Kitsune nace para resolver exactamente este problema. No es una respuesta parcial ni un conjunto de sugerencias: es una arquitectura estructural que establece reglas organizativas claras desde el primer commit, garantizando que el sistema pueda crecer sin perder coherencia.

## 1.2 Qué es Kitsune

Kitsune es una arquitectura de organización estructural para proyectos de software. Su propósito es definir con precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con los demás, independientemente del lenguaje, framework o tecnología utilizada.

En Kitsune, todo es un contenedor: las capas del sistema son contenedores, las sub-capas son contenedores, las estructuras internas son contenedores, los dominios son contenedores. Lo que varía entre ellos no es la naturaleza del concepto sino su tipo, su posición en la jerarquía y las reglas que los gobiernan.

Esta uniformidad conceptual es una de las fortalezas de Kitsune: una vez que se entiende qué es un contenedor y cómo funciona, se entiende toda la arquitectura.

> [!NOTE]
>
> Kitsune no es un framework. No dicta cómo ejecutar el código.
>
> Kitsune no es una librería. No provee utilidades ni abstracciones técnicas.
>
> Kitsune no es una plantilla. No es un punto de partida que se modifica a gusto.
>
> Kitsune es una arquitectura estructural: define cómo se organiza un proyecto de software
>
> para que sea coherente, escalable y mantenible desde el primer día hasta el último.

Kitsune aplica de forma idéntica a proyectos backend y frontend. El core del sistema, la lógica de negocio, los contratos, las implementaciones, es exactamente el mismo en ambos casos. Solo la capa de interfaz varía para adaptarse al tipo de proyecto.

## 1.3 Obligatoriedad de la estructura

Kitsune no es un conjunto de recomendaciones ni una guía de estilo opcional. Es una arquitectura con reglas obligatorias. Todo proyecto que adopte Kitsune debe cumplir íntegramente con su estructura de contenedores, sus convenciones de nomenclatura y las reglas que gobiernan las relaciones entre contenedores.

La flexibilidad existe, pero está delimitada. Kitsune permite extender la estructura, agregar contenedores de dominio, subdividir contenedores que crecen, adaptar la capa de interfaz al contexto, pero siempre dentro de los límites que la arquitectura define explícitamente. Ninguna extensión puede romper la jerarquía ni las reglas fundamentales.

Esta obligatoriedad no es rigidez arbitraria. Es la garantía de que Kitsune cumple su promesa: un sistema que puede crecer durante años sin perder su orden estructural, donde cualquier desarrollador, sin importar cuándo se incorpore al proyecto, pueda orientarse con rapidez y contribuir con confianza.
