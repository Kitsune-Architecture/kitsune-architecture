---
title: "7. Reglas Fundamentales"
---
# 7. Reglas Fundamentales

Este capítulo reúne las reglas no negociables de Kitsune. No son convenciones de estilo ni recomendaciones son restricciones que definen qué es y qué no es una implementación Kitsune válida. Cualquier decisión de diseño que viole estas reglas produce una arquitectura incompatible con el sistema.

Las reglas están organizadas por área: jerarquía de contenedores, barrel files, dependencias entre capas, flujo de datos y responsabilidades de cada elemento.

## 7.1 Jerarquía de contenedores

Kitsune define seis tipos de contenedor organizados en una jerarquía estricta. Cada tipo solo puede contener los tipos que le siguen en la jerarquía nunca saltar niveles, nunca invertir el orden.

<a id="r1"></a>

### R1 · La jerarquía es fija y no se invierte

Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico. Ningún tipo puede contener a un tipo que lo precede en la jerarquía.

<a id="r2"></a>

### R2 · Capa solo contiene Sub-capas — excepto configs/

configs/ es la única capa que va directamente a Estructura (sin Sub-capa intermedia). El resto de capas (core/, interface/) contienen únicamente Sub-capas.

<a id="r3"></a>

### R3 · Sub-capa solo contiene Estructura

Una Sub-capa nunca contiene Dominios directamente. Entre una Sub-capa y sus Dominios siempre hay una Estructura.

<a id="r4"></a>

### R4 · Estructura solo contiene Dominios

Una Estructura nunca contiene archivos de código directamente ni otros tipos distintos a Dominio.

<a id="r5"></a>

### R5 · Dominio puede contener Nombre, Genérico o sub-Dominios

Un Dominio puede anidarse dentro de otro Dominio para modelar jerarquías del dominio de negocio (ej. auth/ > oauth/ > google/). La profundidad la determina el dominio, no la arquitectura.

<a id="r6"></a>

### R6 · Nombre solo contiene Genérico

Un contenedor de tipo Nombre agrupa variantes de un mismo elemento (ej. buttons/ > primary/, buttons/ > secondary/). Sus único hijos es un contenedor Genérico.

<a id="r7"></a>

### R7 · Genérico siempre se llama container/ y no tiene hijos

El contenedor Genérico es el ultimo nivel del árbol. Solo contiene archivos de código. Su nombre es siempre container/ sin excepción.

Referencia rápida de la jerarquía completa:

```text
Capa          core/  |  interface/  |  configs/
  └─ Sub-capa     rules/  |  uses/  |  infra/  |  app/  |  shared/  |  ...
       └─ Estructura    services/  |  data/  |  consumers/  |  components/  |  ...
             └─ Dominio       tasks/  |  auth/  |  payments/  |  ...
                   └─ Nombre        buttons/  |  cards/  |  fields/  |  ...
                         └─ Genérico     container/
                                └─ [archivos de código]
```

## 7.2 Barrel files

Los barrel files son los puntos de exportación de cada contenedor. Su presencia o ausencia no es opcional está determinada por el tipo de contenedor.

<a id="r8"></a>

### R8 · Capa, Sub-capa, Estructura, Dominio y Nombre tienen barrel propio

Todo contenedor de estos cinco tipos tiene un archivo barrel que re-exporta el contenido de sus hijos. El nombre del barrel sigue la regla posicional específico → general.

<a id="r9"></a>

### R9 · Genérico no tiene barrel propio

container/ no tiene archivo barrel. Sus archivos son exportados por el barrel del contenedor padre (Nombre o Dominio). Esta es la única excepción a la regla anterior.

<a id="r10"></a>

### R10 · Los barrels compuestos tienen código principal además de re-exportar

Algunos barrels además de re-exportar contienen la definición principal del elemento la app, el router, el layout. Son barrels compuestos. La regla posicional aplica igual.

<a id="r11"></a>

### R11 · El nombre del barrel es el nombre exacto de su carpeta en orden posicional

El barrel de core/rules/services/tasks/ se llama tasks_services_rules.dart. Se construye de específico a general usando los nombres exactos de las carpetas, tantos niveles como hagan falta para ser unívoco en el proyecto.

## 7.3 Dependencias entre capas

Kitsune define qué puede importar qué. Estas reglas garantizan que el núcleo del sistema no tenga dependencias hacia el exterior y que el flujo de dependencias sea siempre unidireccional.

<a id="r12"></a>

### R12 · Ningún elemento de core/ importa nada de interface/

core/ es el núcleo autónomo del sistema. Desconoce completamente a interface/. La dependencia es siempre en sentido contrario: interface/ → core/.

<a id="r13"></a>

### R13 · interface/ solo accede a core/ a través de consumer rules

El punto de entrada de interface/ no instancia services, no accede a origins ni adapters,

no conoce infra/. El consumer rule es la única interfaz pública de core/ hacia interface/.

<a id="r14"></a>

### R14 · El injection es el único lugar donde se decide la implementación concreta

Solo shared/injections/ instancia service uses concretos. Ni el logic ni el consumer deciden qué implementación usar — esa decisión pertenece exclusivamente al injection.

<a id="r15"></a>

### R15 · El consumer rule depende del service rule, nunca del service use

El consumer recibe un TaskServiceRule (abstracción), no un TaskServiceUse (implementación). Esto permite sustituir la implementación sin modificar el consumer ni el logic.

<a id="r16"></a>

### R16 · infra/ no conoce a ningún otro elemento de core/

infra/ solo expone acceso a recursos externos. No importa data rules, ni service rules, ni consumers. Es el nivel más bajo y más aislado de la arquitectura.

## 7.4 Flujo de datos

El flujo de datos en Kitsune es estrictamente descendente y unidireccional. No hay retrocesos, no hay saltos y no hay comunicación lateral entre elementos del mismo nivel.

<a id="r17"></a>

### R17 · El flujo es siempre descendente: interface/ → consumer → service → infra → origin → adapter → response

Ningún elemento puede invocar a un elemento que está más arriba en la cadena. No hay ciclos ni dependencias circulares.

<a id="r18"></a>

### R18 · Ningún elemento puede saltarse un paso en la cadena

interface/ no llama directamente a services ni a infra/. El service use no retorna un origin use a interface/. Cada paso recibe del anterior y entrega al siguiente.

<a id="r19"></a>

### R19 · Todo service use retorna ResponseRule\<T> — nunca lanza excepciones

Los errores se capturan con try/catch dentro del service use y se convierten en FailureResponseRule. Ninguna excepción debe propagarse fuera de core/.

<a id="r20"></a>

### R20 · Unit es el tipo de retorno para operaciones sin payload

Cuando una operación no retorna datos (crear sin retornar la entidad, eliminar, actualizar sin retorno), el tipo es ResponseRule\<Unit>. Nunca se usa void ni Future\<void> como retorno de un service.

<a id="r21"></a>

### R21 · ResponseRule\<T> se resuelve con .resolve() — onSuccess / onFailure

El método de resolución es .resolve() con parámetros nombrados onSuccess y onFailure. No se usa pattern matching nativo del lenguaje para resolver el tipo algebraico.

## 7.5 Responsabilidad única por elemento

Cada elemento del sistema tiene una y solo una responsabilidad. Añadir responsabilidades que no le corresponden es una violación de Kitsune aunque el código funcione correctamente.

<a id="r22"></a>

### R22 · Data rule: solo estructura de datos del dominio

Un data rule no tiene lógica de negocio, no accede a infra/, no depende de frameworks. Es un modelo de datos puro con constructor privado, factories semánticas y copyWith.

<a id="r23"></a>

### R23 · Origin use: solo almacenar el dato crudo de infra/ sin transformar

El origin use refleja la estructura de la fuente externa (tabla, respuesta de API). No adapta ni transforma nada — eso es responsabilidad del adapter use.

<a id="r24"></a>

### R24 · Adapter use: solo transformar origin use ↔ data rule

El adapter use no accede a infra/, no tiene estado, no toma decisiones de negocio. Solo convierte estructuras: toDataRule() y, si aplica, toOriginUse().

<a id="r25"></a>

### R25 · Service use: orquestar el flujo interno de core/

El service use coordina infra/, origin use y adapter use. No expone los detalles internos hacia afuera — solo retorna ResponseRule\<T>. Es el único elemento que accede a infra/ directamente.

<a id="r26"></a>

### R26 · Consumer rule: encapsular el caso de uso como interfaz pública

El consumer agrupa los métodos del dominio que interface/ puede invocar. No implementa lógica — delega al service rule. Recibe el service como dependencia en el constructor.

<a id="r27"></a>

### R27 · Injection: instanciar y componer — nada más

El injection no contiene lógica de negocio ni condiciones. Solo instancia el consumer con el service use concreto y lo expone para que la logic pueda consumirlo.

<a id="r28"></a>

### R28 · Punto de entrada: coordinar estado o respuesta — no implementar negocio

El punto de entrada de interface/ invoca consumers a través del injection, procesa el

ResponseRule\<T> y actualiza el estado o retorna la respuesta. No sabe nada de

services, origins, adapters ni infra/.

> [!IMPORTANT]
>
> **La pregunta de validación de** Kitsune
>
> Ante cualquier decisión de diseño, Kitsune tiene una pregunta de validación:
>
> ¿Este elemento está haciendo exactamente lo que le corresponde
>
> y solo lo que le corresponde, en el lugar que le corresponde?
>
> Si la respuesta es no, la implementación viola las reglas fundamentales,
>
> independientemente de si el código compila y funciona correctamente.
