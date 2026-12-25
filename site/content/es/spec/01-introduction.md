---
title: "1. Introducción"
---
# 1. Introducción

## 1.1 El problema que Kitsune resuelve

Todo proyecto de software comienza ordenado. Las primeras semanas el código es claro, las carpetas tienen sentido y el equipo sabe dónde está cada cosa. Pero a medida que el proyecto crece con nuevos dominios, más desarrolladores, agentes de inteligencia artificial que también escriben código y más requerimientos, ese orden se erosiona.

Sin reglas estructurales firmes, los proyectos derivan hacia los mismos problemas de siempre:

- Lógica de negocio mezclada con lógica de presentación.
- Dependencias cruzadas entre partes del sistema que deberían ser independientes.
- Carpetas y archivos creados donde resulta conveniente, no donde corresponde.
- Convenciones distintas entre desarrolladores del mismo equipo.
- Agentes de inteligencia artificial que no saben dónde va cada cosa: copian el desorden que encuentran o inventan su propia organización.
- Refactorizaciones costosas cada vez que el sistema necesita escalar.

El resultado es un sistema que funciona pero que nadie puede mantener con confianza. Cada cambio se vuelve riesgoso, cada nuevo integrante necesita semanas para orientarse, cada agente adivina, y escalar se convierte en sinónimo de desordenar.

Kitsune nace para resolver exactamente este problema. No es una respuesta parcial ni un conjunto de sugerencias: es una arquitectura estructural que establece reglas organizativas claras desde el primer commit, garantizando que el sistema pueda crecer sin perder coherencia.

Esas reglas sirven igual a las personas que a los agentes de inteligencia artificial. Un agente necesita lo mismo que un desarrollador que llega nuevo, pero no puede preguntar a nadie: reglas explícitas que pueda leer y comprobar. En Kitsune la posición de un elemento determina su nombre y su lugar, y cada regla se puede comprobar (§1.4): el agente no adivina dónde va algo, y una prueba le dice cuándo se equivocó.

## 1.2 Qué es Kitsune

Kitsune es una arquitectura de organización estructural para proyectos de software. Su propósito es definir con precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con los demás, independientemente del lenguaje, framework o tecnología utilizada.

En Kitsune, todo es un contenedor: las capas del sistema, las estructuras y los dominios son carpetas que siguen las mismas reglas. Hay dos tipos, el contenedor con nombre y el genérico, y una forma fija que comparte todo proyecto.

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

La flexibilidad existe, pero está delimitada. Kitsune permite extender la estructura, agregar contenedores de dominio, subdividir contenedores que crecen, adaptar la capa de interfaz al contexto, pero siempre dentro de los límites que la arquitectura define explícitamente. Ninguna extensión puede romper la forma fija ni las reglas fundamentales.

Esta obligatoriedad no es rigidez arbitraria. Es la garantía de que Kitsune cumple su promesa: un sistema que puede crecer durante años sin perder su orden estructural, donde cualquier desarrollador o agente de inteligencia artificial, sin importar cuándo se incorpore al proyecto, pueda orientarse con rapidez y contribuir con confianza.

## 1.4 Cómo cambia la Base

**La Base es la norma de todo proyecto Kitsune, y es estable.** Para que lo sea:

- **Una versión publicada se congela.** No cambia: un error que se encuentre en ella se corrige en la siguiente versión.
- **Las formas recomendadas parten de la Base y no la cambian.** Una forma recomendada (por ejemplo, Kitsune para pantallas) **cita las reglas de la Base por su número y nunca las repite con sus palabras**: así, cuando la Base cambia de versión, no queda una copia vieja en ningún sitio. Si encuentra algo que la Base no cubre, lo resuelve en su propio texto, como caso abierto, y lo apunta para la siguiente versión de la Base.
- **Lo que la Base fija se puede comprobar sin conocer la tecnología.** Cada regla dice qué se separa, qué se protege y quién ve qué. Las pruebas de arquitectura la traducen a lo que se ve en cada lenguaje (§8.4). Una regla que no se puede comprobar así está mal escrita.

### 1.4.1 Un caso que la Base no cubre

Un caso que no cubre ninguna regla de la Base ni la forma recomendada que sigue el proyecto es un **caso abierto**. **No es una excepción**: la lista de excepciones es para el código que incumple una regla (§8.4). Se trata así:

1. **Se comprueba que ninguna regla lo cubre.** Si una lo cubre, se aplica.
2. **El proyecto lo resuelve**, sin contradecir ninguna regla, y lo declara en `openCases`, en su `kitsune.json` (§8.5): el caso, la solución y su porqué. La solución la aprueba quien mantiene el proyecto.
3. **Se recomienda enviarlo a Kitsune**, con un *issue* en [su repositorio](https://github.com/Kitsune-Architecture/kitsune-architecture) que cuente el caso y la solución ([cómo contribuir](../../../../CONTRIBUTING.md)). Quien quiera proponer el texto añade un *pull request* enlazado a ese *issue*. Las pruebas recuerdan los casos sin enviar, y no fallan por ellos.
4. **Se cierra cuando Kitsune publica la solución**, o contesta con la regla que ya lo cubría. El proyecto la aplica y borra la entrada; antes la aprueba quien lo mantiene, sabiendo qué cambia en su código. **Lo que cubre la versión que sigue el proyecto ya no es un caso abierto**: si el código no lo cumple, es una falta (§8.4).

El CHANGELOG de cada versión de Kitsune dice qué casos abiertos cubre, con el enlace a su *issue*.
