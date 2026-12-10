---
title: "Kitsune con agentes 1.0"
version: "1.0"
spec: "2.1"
---
# Kitsune con agentes 1.0

**Cómo se trabaja en un proyecto Kitsune con agentes de IA**: qué leen, qué se les pide y cómo se comprueba lo que hacen. **No es normativa**: no añade reglas a la [Base](../spec/index.md). Lo que dice para un agente vale igual para una persona nueva en el equipo. La diferencia es que un agente no pregunta si no se le dice que pregunte, y escribe mucho código muy deprisa.

Completa [Adoptar Kitsune](../guides/adopting-kitsune.md), que explica cómo se lleva Kitsune a un proyecto. Para dárselo a un agente, la [plantilla de `AGENTS.md`](agents-template.md).

**Esta es Kitsune con agentes 1.0**, escrita para la [Base 2.1](../spec/index.md) y [Kitsune para Flutter 1.0](../implementations/flutter/kitsune-flutter.md). Como cada implementación, tiene su propia versión: cambia cuando cambia lo que se le pide a un agente, y cada versión dice para qué versiones está escrita. Las *skills* lo dicen también, en su cabecera.
## Lo general y los agentes por implementación

Con agentes hay tres cosas, en dos niveles. **Ninguna sustituye a otra**: se usan juntas.

| | Qué es | Dónde va | Para quién |
|---|---|---|---|
| **Esta página** | Lo que vale para cualquier agente y cualquier tecnología: qué lee, qué se le pide, cómo se comprueba | En ningún sitio: se lee | Todos |
| [**La plantilla de `AGENTS.md`**](agents-template.md) | El `AGENTS.md` de un proyecto: dónde está su documentación y cómo aplica Kitsune | **En el repositorio del proyecto**, con el código | Cualquier agente o persona que abra el repositorio, tenga o no un agente preparado |
| **Un agente por implementación** | Una forma de trabajar completa y montada: su método, un setup que prepara la carpeta de trabajo y los ganchos que la hacen cumplir | **En la carpeta de trabajo de cada persona**, fuera del repositorio | Quien lo instala |

**Un agente por implementación aplica lo de esta página**, no lo cambia, y va en pareja con la implementación de su tecnología: cada versión del agente trabaja con la versión de la implementación del mismo número. Hoy hay uno: [el agente de Kitsune para Flutter 1.0](flutter/index.md). **Una tecnología sin agente preparado** se trabaja con esta página y la plantilla.

## Qué lee un agente

**La especificación, en Markdown, desde su fuente.** Cada página de este sitio tiene su Markdown junto a ella, en la misma ruta y con `.md` al final. Además, el sitio genera tres archivos pensados para un agente:

| Archivo | Qué es |
|---|---|
| `llms.txt` | El índice de toda la documentación en Markdown, en los dos idiomas |
| `llms-full.txt` | La especificación actual entera, en inglés, en un solo archivo |
| `kitsune-rules.md` | Las reglas de una versión en un solo archivo, junto a esa versión (`/es/spec/kitsune-rules.md`), cada una con su enlace a donde se define |

**Ninguno se escribe a mano**: se generan a partir de la especificación cada vez que se publica el sitio, y por eso no se quedan viejos. Un resumen de las reglas que alguien copia en las instrucciones de un agente sí se queda viejo, en cuanto sale una versión nueva.

**Antes de escribir una pantalla, la implementación de su tecnología**: [Kitsune para Flutter](../implementations/flutter/kitsune-flutter.md), en un proyecto Flutter. Dice cómo se reparten la interfaz, las piezas y los nombres, que la Base deja abiertos. Si su tecnología no tiene implementación, el proyecto escribe la suya (abajo).

**Las reglas se citan por su identificador** (R41, §5.9). Un identificador no cambia nunca de número, en ninguna versión ni en ningún idioma: una cita de hoy sigue siendo válida mañana.

## Lo que se le pide

Son las mismas normas que tiene que seguir cualquiera en el equipo. Escritas en su `AGENTS.md`, el agente las lee antes de empezar:

1. **Lo que la especificación no cubre se pregunta: no se decide.** Si un caso no está escrito, el agente para y pregunta a quien mantiene la arquitectura, y **la pregunta y su respuesta se anotan** como caso abierto, en el documento del proyecto. Un agente que decide por su cuenta acierta muchas veces, pero no siempre, y cada decisión que nadie anota se repite distinta la vez siguiente.
2. **Antes de decir «Kitsune no permite esto», se cita la regla.** Si no hay ninguna regla que citar, no es una prohibición: es un caso abierto. Un agente tiende a dar por regla lo que solo es costumbre.
3. **Una tabla de lo que hay no es una regla.** Una lista de lo que contiene hoy una carpeta, por ejemplo `interface/shared/`, describe el proyecto: no dice lo que está permitido. Un agente que la lee como norma rechaza lo que la especificación sí permite.
4. **La lógica de negocio va en una policy**, en `core/rules/policies/` ([R41](../spec/07-rules.md#r41)), nunca en un data rule ni en la interfaz. Es el error más frecuente: un cálculo cabe en cualquier sitio, y sin esta norma escrita donde el agente la lee, acaba repartido por los modelos.
5. **Ninguna desviación** ([Adoptar Kitsune](../guides/adopting-kitsune.md#desviaciones-ninguna)). No se inventa una capa, no se salta un barril, no se pone un archivo donde resulte cómodo y no hay «solo por esta vez».
6. **Si el código y la especificación no coinciden, manda la especificación.** El código que ya existe no es el modelo que hay que copiar. Puede estar en la lista de excepciones, esperando a que alguien lo corrija.

Y ante cualquier decisión, la [pregunta de validación](../spec/07-rules.md#76-concerns-transversales): **¿está este elemento haciendo exactamente lo que le corresponde, y solo eso, en el lugar que le corresponde?**

## La barrera: las pruebas de arquitectura

**Las instrucciones no bastan.** Un agente puede leer todas las normas y aun así poner un import donde no va, sobre todo en un cambio grande. Las faltas entran de una en una, cada una razonable en su contexto, y sin nada que falle nadie las ve hasta que son muchas.

**Lo que las para son las [pruebas de arquitectura](../spec/08-testing.md#84-pruebas-de-arquitectura)**, que se ejecutan en cada cambio:

- **El agente las ejecuta antes de dar un trabajo por terminado**, y un trabajo con una prueba de arquitectura en rojo no está terminado.
- **La lista de excepciones solo encoge.** Un agente no añade una excepción para que las pruebas pasen. Si una falta no cabe en el trabajo en curso, lo dice y pregunta: **declararla es una decisión de una persona**, con el trabajo que la resolverá escrito al lado.
- **Las listas que crecen** (el *shared kernel*, los consumers coordinadores, los casos atómicos) **llevan cada entrada con su porqué**. Añadir una es una decisión de diseño, así que el agente la propone y pregunta antes de escribirla.

El [proyecto de ejemplo](https://github.com/Kitsune-Architecture/kitsune_task_flow) tiene estas pruebas en `test/architecture/`, y el [tutorial de Flutter](../tutorials/flutter/08-the-tests.md) explica cómo están hechas.

## Una sola fuente

**Las instrucciones de un agente apuntan a la especificación: no la copian.** Si dos textos dicen lo mismo, en algún momento uno de los dos deja de decirlo, y el agente no sabe cuál vale.

- **Las *skills* de Kitsune** (en `skills/`, en el [repositorio de la especificación](https://github.com/Kitsune-Architecture/kitsune-architecture/tree/main/skills)) son **una por tecnología**: `kitsune`, para la Base, y `kitsune-flutter`. **Solo dicen dónde leer** y qué pedir. Se instalan copiando su carpeta donde el agente busca las *skills*, por ejemplo `.claude/skills/` en Claude Code.
- **No se instalan *skills* ni instrucciones de un framework que contradigan Kitsune.** Las guías de un framework enseñan su propia forma de organizar el código: cargar los datos desde la pantalla, por ejemplo, que rompe [R13](../spec/07-rules.md#r13). Si el agente tiene las dos, en algún momento elige la equivocada. Si hacen falta por otro motivo, el `AGENTS.md` dice que **en la estructura manda Kitsune**.

## Si su tecnología no tiene implementación

**La Base vale entera en cualquier tecnología.** Lo único que deja a cada una es la estructura interna de `interface/` ([§4.4](../spec/04-structure.md#44-interface)), con dos invariantes: `shared/` centraliza los injections, y en `interface/` no hay lógica de negocio. Hoy hay implementación para Flutter. Para otra tecnología, **el proyecto escribe la suya**:

- **Un documento de implementación**, `kitsune-<tecnología>.md`, con la forma de [Kitsune para Flutter](../implementations/flutter/kitsune-flutter.md): el formato de los nombres en su lenguaje, las sub-capas de `interface/`, sus piezas y sus niveles, cómo navega cada una, dónde vive y cómo se llama.
- **El agente lo propone, pero no lo decide.** Cada parte la aprueba quien mantiene la arquitectura del proyecto, como cualquier caso que la especificación no cubre, y lo que queda en duda se anota como caso abierto.
- **El documento crece con el proyecto.** Cuando aparece una pieza que no está en él, se pregunta, y la respuesta se escribe ahí.

**Y se puede compartir.** El agente se lo recuerda a la persona **al empezar y al terminar el proyecto**: ese documento se puede enviar al [repositorio de Kitsune](https://github.com/Kitsune-Architecture/kitsune-architecture) como aporte ([cómo](../../../CONTRIBUTING.md)). Quien mantiene Kitsune lo revisa, lo prueba en un proyecto y, si funciona, lo incorpora como la implementación de esa tecnología, con su primera versión. Así la experiencia de un proyecto sirve a los siguientes.

## El `AGENTS.md` del proyecto

`AGENTS.md`, en la raíz del repositorio, es el archivo que leen los agentes al empezar. Claude Code lee `CLAUDE.md`, que puede contener solo una línea, `@AGENTS.md`, para que haya un único archivo que mantener.

**Corto y sin copiar la especificación.** Dice:

- **qué versión de Kitsune sigue el proyecto** y qué implementación, con su versión y sus enlaces, o dónde escribe la suya si su tecnología no tiene;
- **las normas** de esta página;
- **dónde están sus listas**: las excepciones, los pares y el *shared kernel*, la tabla de dominios y los casos abiertos;
- **los comandos** para analizar y probar, con las pruebas de arquitectura entre ellos.

La [plantilla](agents-template.md) lo tiene todo, con huecos para lo que cambia de un proyecto a otro.
