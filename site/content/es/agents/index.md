---
title: "Kitsune con agentes 0.1"
version: "0.1"
spec: "3.0"
---
# Kitsune con agentes 0.1

> **En alfa.** Kitsune con agentes todavía se está probando: puede cambiar de una versión a otra sin guía de paso. Lo que hace falta para darlo por estable lo dice [el agente](agent/index.md#15-para-salir-de-la-alfa).

**Cómo se trabaja en un proyecto Kitsune con agentes de IA**: qué leen, qué se les pide y cómo se comprueba lo que hacen. **No es normativa**: no añade reglas a la [Base](../spec/index.md). Lo que dice para un agente vale igual para una persona nueva en el equipo. La diferencia es que un agente no pregunta si no se le dice que pregunte, y escribe mucho código muy deprisa.

Completa [Adoptar Kitsune en un proyecto existente](../guides/adopting-kitsune.md), que explica cómo se lleva Kitsune a un proyecto que ya tiene código. Para dárselo a un agente, la [plantilla de `AGENTS.md`](agents-template.md).

**Esta es Kitsune con agentes 0.1**, escrita para la [Base 3.0](../spec/index.md) y [Kitsune para pantallas 1.0](../implementations/screens/kitsune-screens.md). Tiene su propia versión, una sola para sus páginas, su método y sus *skills*: cambia cuando cambia lo que se le pide a un agente, y cada versión dice para qué versiones está escrita. Las *skills* lo dicen también, en su cabecera.

## 1. Lo general y el agente

Con agentes hay tres cosas, en dos niveles. **Ninguna sustituye a otra**: se usan juntas.

| | Qué es | Dónde va | Para quién |
|---|---|---|---|
| **Esta página** | Lo que vale para cualquier agente y cualquier tecnología: qué lee, qué se le pide, cómo se comprueba | En ningún sitio: se lee | Todos |
| [**La plantilla de `AGENTS.md`**](agents-template.md) | El `AGENTS.md` de un proyecto: dónde está su documentación y cómo aplica Kitsune | **En el repositorio del proyecto**, con el código | Cualquier agente o persona que abra el repositorio, tenga o no el agente instalado |
| [**El agente de Kitsune**](agent/index.md) | Una forma de trabajar completa: su método, sus *skills* y una instalación que el propio agente sigue para preparar la carpeta de trabajo. Solo texto, sin programas | **En la carpeta de trabajo de cada persona**, fuera del repositorio | Quien lo instala |

**El agente aplica lo de esta página**, no lo cambia, y **es uno para cualquier tecnología**: lo que depende de ella, los comandos y cómo se arranca la app para comprobarla, lo averigua al instalarse en cada proyecto, y la persona lo confirma. **Sin el agente**, se trabaja con esta página, la plantilla y las *skills*.

## 2. Qué lee un agente

**La especificación, en Markdown, desde su fuente.** Cada página de este sitio tiene su Markdown junto a ella, en la misma ruta y con `.md` al final. Además, el sitio genera tres archivos pensados para un agente:

| Archivo | Qué es |
|---|---|
| `llms.txt` | El índice de toda la documentación en Markdown, en los dos idiomas |
| `llms-full.txt` | La especificación actual entera, en inglés, en un solo archivo |
| `kitsune-rules.md` | Las reglas de una versión en un solo archivo, junto a esa versión (`/es/spec/kitsune-rules.md`), cada una con su enlace a donde se define |

**Ninguno se escribe a mano**: se generan a partir de la especificación cada vez que se publica el sitio, y por eso no se quedan viejos. Un resumen de las reglas que alguien copia en las instrucciones de un agente sí se queda viejo, en cuanto sale una versión nueva.

**Antes de tocar `interface/`, su mapa.** El `kitsune.json` del proyecto dice qué es cada contenedor de `interface/`, qué contiene y para qué sirve ([§8.5](../spec/08-testing.md#85-el-mapa-de-interface)), y las pruebas lo comprueban contra él. **Si sigue una forma recomendada**, como [Kitsune para pantallas](../implementations/screens/kitsune-screens.md), lo dice la nota de su `interface`, y esa forma explica por qué el mapa es así: las piezas, sus niveles y sus nombres. Cómo se aplica en Flutter o en Jaspr lo enseña el tutorial de cada una, con su ejemplo. Si la interfaz no sigue ninguna, el proyecto escribe la suya (abajo).

**Las reglas se citan por su identificador** (R41, §5.9), **en la versión de la Base que sigue el proyecto**. Dentro de una versión, un identificador no cambia de número, en ningún idioma. De una versión a otra una regla puede cambiar, y su guía de migración dice cuáles: por eso la cita va con la versión que el proyecto declara.

## 3. Lo que se le pide

Son las mismas normas que tiene que seguir cualquiera en el equipo. Escritas en su `AGENTS.md`, el agente las lee antes de empezar:

1. **Lo que la especificación no cubre se pregunta: no se decide.** Si un caso no está escrito, el agente para, propone una solución y pregunta a quien mantiene el proyecto, y **el caso y la solución aprobada se declaran** como caso abierto, en `openCases` de su `kitsune.json` ([§1.4.1](../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)). Un agente que decide por su cuenta acierta muchas veces, pero no siempre, y cada decisión que nadie anota se repite distinta la vez siguiente.
2. **Antes de decir «Kitsune no permite esto», se cita la regla.** Si no hay ninguna regla que citar, no es una prohibición: es un caso abierto. Un agente tiende a dar por regla lo que solo es costumbre.
3. **Una tabla de lo que hay no es una regla.** Una lista de lo que contiene hoy un contenedor, por ejemplo el de lo global de `interface/`, describe el proyecto: no dice lo que está permitido. Un agente que la lee como norma rechaza lo que la especificación sí permite.
4. **La lógica de negocio va en una policy**, en `core/rules/policies/` ([R41](../spec/07-rules.md#r41)), nunca en un data rule ni en la interfaz. Es el error más frecuente: un cálculo cabe en cualquier sitio, y sin esta norma escrita donde el agente la lee, acaba repartido por los modelos.
5. **Ninguna desviación** ([Adoptar Kitsune](../guides/adopting-kitsune.md#6-desviaciones-ninguna)). No se inventa una capa, no se salta un barril, no se pone un archivo donde resulte cómodo y no hay «solo por esta vez».
6. **Si el código y la especificación no coinciden, manda la especificación.** El código que ya existe no es el modelo que hay que copiar. Puede estar en las excepciones de su `kitsune.json`, esperando a que alguien lo corrija.

Y ante cualquier decisión, la [pregunta de validación](../spec/07-rules.md#76-concerns-transversales): **¿está este elemento haciendo exactamente lo que le corresponde, y solo eso, en el lugar que le corresponde?**

## 4. La barrera: las pruebas de arquitectura

**Las instrucciones no bastan.** Un agente puede leer todas las normas y aun así poner un import donde no va, sobre todo en un cambio grande. Las faltas entran de una en una, cada una razonable en su contexto, y sin nada que falle nadie las ve hasta que son muchas.

**Lo que las para son las [pruebas de arquitectura](../spec/08-testing.md#84-pruebas-de-arquitectura)**, que se ejecutan en cada cambio. En Dart, la herramienta de Kitsune, `kitsune_check_dart`, comprueba la Base leyendo el código, con el mapa y las listas de `kitsune.json`:

- **El agente las ejecuta antes de dar un trabajo por terminado**, y un trabajo con una prueba de arquitectura en rojo no está terminado.
- **Las excepciones solo encogen.** Un agente no añade una excepción para que las pruebas pasen. Si una falta no cabe en el trabajo en curso, lo dice y pregunta: **declararla es una decisión de una persona**, con el trabajo que la resolverá escrito al lado.
- **Las listas que crecen** (el *shared kernel*, los consumers coordinadores, los casos atómicos) **llevan cada entrada con su porqué**. Añadir una es una decisión de diseño, así que el agente la propone y pregunta antes de escribirla.
- **El mapa de `interface/` no se cambia para que las pruebas pasen.** Cambiarlo es cambiar la forma del proyecto: el agente lo propone y pregunta. Por eso la herramienta solo aprende el mapa cuando se le pide (`learn`), y no lo hace a escondidas.

El [proyecto de ejemplo](https://github.com/Kitsune-Architecture/kitsune_task_flow) tiene estas pruebas en `test/architecture/`: una que corre la herramienta, y las que recomienda Kitsune para pantallas. El [tutorial de Flutter](../tutorials/flutter/kitsune-task-flow/08-the-tests.md) explica cómo están hechas.

## 5. Una sola fuente

**Las instrucciones de un agente apuntan a la especificación: no la copian.** Si dos textos dicen lo mismo, en algún momento uno de los dos deja de decirlo, y el agente no sabe cuál vale.

- **Las *skills* de Kitsune** son tres, **ninguna por tecnología**: `kitsune`, para la Base; `kitsune-screens`, para la forma recomendada de las interfaces con pantallas; y `kitsune-setup`, la instalación del [agente](agent/index.md). **Solo dicen dónde leer** y qué pedir. Van en el formato abierto *Agent Skills*, una carpeta con su `SKILL.md`. Están en este sitio, cada una en su carpeta (`/skills/kitsune/SKILL.md`), todas juntas en `/downloads/kitsune-skills.zip`, y en el [repositorio del agente](https://github.com/Kitsune-Architecture/kitsune-agents). Se instalan copiando su carpeta donde el agente busca las *skills* (`.claude/skills/` en Claude Code, `.opencode/skills/` en OpenCode, `.agents/skills/` en otros), o con un instalador de *skills*.
- **No se instalan *skills* ni instrucciones de un framework que contradigan Kitsune.** Las guías de un framework enseñan su propia forma de organizar el código: cargar los datos desde la pantalla, por ejemplo, que rompe [R13](../spec/07-rules.md#r13). Si el agente tiene las dos, en algún momento elige la equivocada. Si hacen falta por otro motivo, el `AGENTS.md` dice que **en la estructura manda Kitsune**.

## 6. Si su interfaz no sigue una forma recomendada

**La Base vale entera en cualquier tecnología.** Dentro de `interface/` solo fija la frontera con `core/` ([§4.4.1](../spec/04-structure.md#441-la-frontera-con-core)): los consumers son la puerta, los injections viven en `injections/` y en `interface/` no hay lógica de negocio. **Lo demás es del proyecto** ([§4.4.2](../spec/04-structure.md#442-lo-demás-es-del-proyecto)), que escribe su forma en su mapa. Hoy Kitsune recomienda una forma para las interfaces con pantallas, en cualquier tecnología: [Kitsune para pantallas](../implementations/screens/index.md). Para otro tipo de interfaz (un servidor, una línea de comandos), o si no la sigue, **el proyecto escribe la suya**:

- **En su mapa**, `kitsune.json` ([§8.5](../spec/08-testing.md#85-el-mapa-de-interface)): cada contenedor de `interface/`, qué contiene y para qué sirve. Las pruebas comprueban `interface/` contra él.
- **Si la forma merece explicarse** (sus piezas, sus niveles, cómo se llama cada una), **en un documento** como [Kitsune para pantallas](../implementations/screens/kitsune-screens.md), `kitsune-<tipo de interfaz>.md`. Cita las reglas de la Base por su número, nunca las repite con sus palabras, y no las cambia.
- **El agente la propone, pero no la decide.** Cada parte la aprueba quien mantiene el proyecto.
- **La forma crece con el proyecto.** Cuando aparece un contenedor o una pieza que no está en ella, se pregunta, y la respuesta se escribe en el mapa y, si lo hay, en el documento.

**Y se puede compartir.** El agente se lo recuerda a la persona **al empezar y al terminar el proyecto**: esa forma, con su mapa y su documento, se puede enviar al [repositorio de Kitsune](https://github.com/Kitsune-Architecture/kitsune-architecture) como aporte ([cómo](../../../../CONTRIBUTING.md)). Quien mantiene Kitsune la revisa, la prueba en un proyecto y, si funciona, la incorpora como la forma recomendada de ese tipo de interfaz, con su primera versión. Así la experiencia de un proyecto sirve a los siguientes.

## 7. El `AGENTS.md` del proyecto

`AGENTS.md`, en la raíz del repositorio, es el archivo que leen los agentes al empezar. Claude Code lee `CLAUDE.md`, que puede contener solo una línea, `@AGENTS.md`, para que haya un único archivo que mantener.

**Corto y sin copiar la especificación.** Dice:

- **qué versión de Kitsune sigue el proyecto** y qué forma recomendada, con su versión y sus enlaces, o dónde escribe la suya si no sigue ninguna. Su `kitsune.json` lo declara: la Base en `base`, y la forma en la nota de `interface`;
- **las normas** de esta página;
- **dónde están sus listas**: el mapa, las excepciones, los pares, el *shared kernel* y los casos abiertos, todos en `kitsune.json`; y la tabla de dominios, en el documento del proyecto;
- **los comandos** para analizar y probar, con las pruebas de arquitectura entre ellos.

La [plantilla](agents-template.md) lo tiene todo, con huecos para lo que cambia de un proyecto a otro.
