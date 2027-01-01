---
title: "8. Testing"
---
# 8. Testing

Kitsune está diseñada para ser testeable: la inversión de dependencias y los contratos hacen que sustituir una implementación sea trivial. Este capítulo define dónde viven los tests, cómo se relacionan con la regla del barril y qué dobles de prueba reconoce la arquitectura.

## 8.1 Ubicación de los tests

Los tests viven **fuera de la carpeta del código** (§4.1), en la que el lenguaje usa para ellos, y por eso **Kitsune no los controla**: ni su jerarquía, ni sus barriles, ni sus nombres.

No se crea una capa de tests dentro del código de producción. Hacerlo metería el código de prueba en el empaquetado final y arrastraría sus dependencias al grafo de producción, además de contradecir la convención de la mayoría de ecosistemas.

**El ejemplo es de un proyecto Dart**: el código de producción en `lib/`, los tests en `test/` y el sufijo `_test.dart`. Cada lenguaje tiene su propia convención para la carpeta de tests y el nombre de sus archivos, y se sigue la suya. **Se recomienda que la carpeta de tests espeje la ruta de producción**: no es obligatorio, pero hace fácil encontrar la prueba de cada pieza.

```text
raiz/
├── lib/  (o la carpeta del código del proyecto)
│   ├── configs/
│   ├── core/
│   └── interface/
└── test/                        ← fuera de lib/: Kitsune no la controla
    └── core/
        └── uses/
            └── services/
                └── tasks/
                    └── tasks_service_use_test.dart   ← espeja core/uses/services/tasks/
```

**Las pruebas de arquitectura** (§8.4) recorren todo el código de producción y no espejan ningún contenedor, así que viven en una carpeta propia, fuera del espejo.

## 8.2 El barrel y los tests

El barril gobierna el acoplamiento entre contenedores **de producción**, dentro de la carpeta del código. **Los tests no forman parte de ese grafo** y viven fuera de ella (§8.1), así que **pueden importar lo que necesiten**: un barril, o un archivo de dentro de un contenedor. Con muchos archivos de prueba, obligarlos a pasar por los barriles costaría más de lo que protege.

**Lo recomendable** es entrar por el barril cuando basta, porque así una prueba no se rompe cuando cambia el interior de otro contenedor, y entrar por dentro solo en el contenedor que se prueba. Lo decide quien desarrolla.

> [!NOTE]
>
> **Regla del barril en tests**
>
> El barril gobierna el código de producción, no las pruebas.
>
> Un test importa lo que necesite: por el barril o por dentro.
>
> Lo recomendable: por el barril, salvo en el contenedor que se prueba.

## 8.3 Dobles de prueba

Los dobles de prueba de un service rule son ciudadanos de primera clase de la arquitectura: implementan el contrato, viven en la zona de tests y se inyectan en el lugar donde el injection pondría la implementación real. Sirven para probar **interface/** y la coordinación de su lógica sin ejecutar **core/**.

Para probar un service use contra un recurso real de infraestructura, la recomendación es usar una instancia efímera en memoria de ese recurso e inyectarla antes de construir el service. Esto exige que la infraestructura ofrezca un punto de sustitución para pruebas, incluso cuando en producción se acceda a ella de forma centralizada.

- **Se sustituye cómo se abre el recurso, no uno ya abierto.** El punto de sustitución recibe cuál se pide, por ejemplo su carpeta, y así una prueba tiene dos a la vez.
- **Los recursos se sustituyen todos a la vez, y después se crean service uses nuevos.** Uno creado antes puede mezclar dos recursos y contestar sin error.
- **Un corte a mitad lo provoca un doble de infra/** que falla en la operación que toca. El service use no tiene un parámetro para las pruebas (R52).
- **Un recurso sustituido en un hilo puede no verse en otro.** Donde el lenguaje los separa, la misma sustitución pone el trabajo en el hilo de la prueba.

| Qué se prueba | Con qué se sustituye |
|---|---|
| La lógica de interface/ y el punto de entrada | Un doble del consumer o del service rule, inyectado en lugar del real. |
| El consumer | Un doble del service rule. |
| El service use | El recurso real en una instancia efímera en memoria, inyectado en la infraestructura. |
| El adapter y el origin | Se prueban directamente, ya que son transformaciones puras sin dependencias. |
| La policy rule | Nada: se prueba directamente, como el adapter. Es una regla pura sin dependencias. |

## 8.4 Pruebas de arquitectura

Las reglas de dependencia y de estructura **se verifican con pruebas** que recorren el código de producción, en la zona de tests. Son verificables estáticamente:

- **Los contenedores**: R1 a R10. **La forma fija está entera**, con un solo contenedor `injections/` en **interface/**, directamente en ella o directamente en el contenedor de lo global que dice su mapa (§8.5); en **core/** y **configs/**, de cada contenedor de un tipo cuelgan dominios; **cada contenedor con nombre tiene su barril**; un archivo propio o su `container/`, y `container/` como último nivel con dos o más archivos; y **que cada import entre por el barril que le toca** (§3.3).
- **Los nombres**: R11 y R39 en todo el proyecto, **de dentro hacia fuera**: cada barril y cada archivo lleva cada contenedor que lo contiene, hasta el del primer nivel de core/ o de interface/ (en configs/, hasta configs/), sin saltarse ninguno; en interface/, un contenedor que agrupa un tipo de elementos entra solo como el tipo del elemento que es el archivo y en su propio barril, y uno que se llama como el elemento que lo contiene no se repite (§6.2.1). **Dos archivos de interface/ no se llaman igual**, en ningún nivel (R53), **ni un archivo de un `container/` de infra/ se llama como su barril** (§4.3.4). **En core/ y configs/ la posición dice qué contenedor va en singular**, y se comprueba entero; **en interface/**, donde el proyecto nombra sus contenedores, se comprueba que estén los que tocan, en su orden, y que vayan en singular **injections/ y los que su mapa dice que agrupan un tipo** (`element`), y tal cual los demás (§8.5). Y **una clase principal por archivo**, también en las tres: la única que lleva el sufijo de un elemento; un tipo cerrado, con su base y sus variantes, cuenta como una, y así es el de la respuesta (§6.3). **Los barriles de lo fijo y los dos archivos de responses/ se comprueban con los nombres que fija la Base** (R1, §3.4), y las clases de esos dos archivos también. **Un elemento de `rules/data/` al que le falta el sufijo se reconoce por quién lo usa** (§6.3.2). En las demás estructuras, y si solo se le pasa a un adapter, se mira al revisar.
- **El mapa**: §8.5. **interface/ tiene la forma de su mapa** en `kitsune.json`: cada contenedor, donde el mapa lo tiene; el mapa es entero, y **cada contenedor dice para qué sirve**, también los de **configs/** y las estructuras de **infra/**.
- **Dependencias**: R12, R13, R14, R15, R16, R17, R21, R23, R34, R38, R42, R43, R44, R47, R54 y R55 (qué importa a qué y dónde se instancia qué): entre ellas, **que configs/ no dependa de ninguna capa** (R55) **y que rules/ no lea configs/** (R31). **El flujo baja** (R17): rules/ no conoce uses/ ni infra/, un origin o un adapter no conoce un service, y la respuesta no conoce a nadie; **un consumer solo guarda service rules**, nunca un service use (R15). **Un origin no conoce un data rule ni un adapter** (R23): guarda el dato crudo, y convertirlo es del adapter. **Que lo transforme de otra manera**, como al leer una fecha de un texto, se mira en la revisión. **Se miran los nombres que un archivo usa, no solo lo que importa**: por un barril de más arriba se alcanza todo. **Y cualquier nombre del otro dominio**, no solo los que llevan el sufijo del elemento: un miembro suyo, como un enum, no lo lleva (§6.3). **De infra/ con infra/ se comprueba que no haya ciclos** (R16); **que lo use para su propio recurso y no para un caso de uso no se reconoce por la forma del código**: se mira en la revisión.
- **Los services y los consumers**: R29, R33 y R52. **Solo un service use crea la respuesta universal** (R29). **Todo tipo público de `core/uses/services/` es un service use que implementa un service rule, y uno solo**, y su nombre acaba en la cadena de su rule; **todo service rule tiene al menos un service use**; y si tiene varios, ninguno se llama solo con la cadena de su rule. **El constructor de un service use no tiene parámetros**, y cada parámetro es una falta. **Lo público de un service use es su contrato**, y en su archivo no hay nada más público. **Un tipo privado cumple sus límites** (§2.3.1): desde fuera de él se llama como mucho a una operación suya, y nadie lo conserva. **Que elija entre varios trabajos según lo que recibe no se reconoce por la forma del código**: se mira en la revisión. Un consumer uno a uno recibe el service use de un solo service rule; uno que recibe los de varios es un coordinador, y se nombra como tal (R49).
- **Los paquetes de fuera**: **la lista de paquetes que importa la carpeta del código**, con las bibliotecas del propio lenguaje que tocan datos o plataforma, cada uno con su capa y su porqué, y **que cada uno solo se importe en las capas que le tocan** (§4.5, R31): rules/ solo importa paquetes puros. **La lista marca también si un paquete toca un recurso** (en Dart, `dart:io`, un cliente HTTP, la conexión de la base de datos), y **lo que toca un recurso solo se usa en infra/** (R51). La capa no basta: uses/ e infra/ están las dos en core/. **Lo que solo da el formato**, como el tipo de una fila, **la lista lo dice por su nombre**, no por su biblioteca: la misma puede traer también lo que abre la conexión. **uses/** usa esos nombres y ningún otro; **rules/, donde vive el service rule, ninguno** (R31). Un tipo generado vale si todo lo que recibe de un paquete está declarado.
- **Lo que infra/ entrega** (§5.2.4): **cada operación pública suya, contra la lista cerrada**, y lo que no se reconoce es una falta. **Que un tipo que recibe las operaciones de un paquete no salga de infra/**, ni una excepción del recurso re-exportada (§5.3); que en **core/** no haya un valor cuyo tipo no se comprueba; y que **uses/** no convierta un valor en una función. **Si el lenguaje tiene una regla propia que ve lo que no se escribe, el proyecto la enciende**, y la prueba mira que esté encendida. **Que una operación reciba una orden en el lenguaje del recurso no se reconoce por la forma del código**: se mira en la revisión.
- **El tiempo y el azar** (R51): el reloj del sistema, en todo el código fuera de **infra/**; medir, esperar y el azar, en **core/** y en **configs/**, que guarda cuánto dura una espera y no espera. **Que un azar de interface/ acabe en un dato** se mira en la revisión.
- **El shared kernel**: **la lista de dominios declarados como kernel**, cada uno con su porqué, que R38 y R43 dejan importar; que un dominio del kernel **no conoce a ninguno que no lo sea**; y que **solo tiene data rules y policies** (R50): un dominio de la lista solo aparece en `core/rules/data/` y en `core/rules/policies/`, y en ninguna otra estructura de **core/** ni de **configs/**. **La lista solo abre dos puertas, la de R38 y la de R43**: la prueba de que ningún service importa a otro (R34) no la mira.
- **La coordinación**: **la lista de pares declarados** (qué consumer coordinador, o qué caso atómico, usa qué otro dominio; dentro de su dominio no hace falta), **sin ciclos**; **que solo un caso atómico declarado use las piezas de otro dominio** (R35); y **que cada comprobante solo lo construya su dominio y solo lo exponga un consumer coordinador** (R48, R49).
- **El inventario de los data rules**: **la lista de lo que cada data rule tiene con cuerpo** (sus factories, sus estáticos, también un getter, y sus métodos con parámetros, salvo copyWith), cada uno **clasificado**: construye su dato, lee o escribe su forma guardada, consulta sus propios campos o coordenadas, ayuda a otro o es una petición que arma interface/ (R22). **Una factory que solo redirige no tiene cuerpo, y solo se declara si es una petición**: la lista dice también qué puede construir interface/. **La prueba no sabe si algo decide**: hace que quien lo añade lo conteste, y lo que decide es una policy (R41).
- **Un lugar en un data rule**: **que no lleve de dónde se leyó** (R22) **no se reconoce por la forma del código**: un campo que se llama como una carpeta puede ser el dato. Se mira en la revisión, con la pregunta de R22.
- **Los fallos**: R30. **Toda clase de fallo vive en `core/rules/responses/failures/`**, y en ningún otro sitio, y **es uno de los cinco tipos base o refina uno de ellos** (§4.3). La prueba reconoce un fallo por su tipo, no por su nombre ni por su contenedor, así que también encuentra el que esté fuera de sitio. **No hace falta una lista de fallos**: el sitio y el tipo ya dicen cuáles hay.
- **El mensaje de un fallo**: **interface/ no lee el mensaje de un fallo**, y **un fallo de core/ no lleva texto escrito**, ni una frase ni el texto de una excepción, propia o ajena. **Que core/ no escriba frases para personas por otro camino**, como una policy que devuelve por qué algo no vale como texto, **no se reconoce por la forma del código**: se mira en la revisión (§5.3.1). No se busca por el idioma de los literales: core/ tiene textos que son correctos, y una frase puede estar en cualquier idioma.

**Ninguna de estas pruebas pregunta cómo se organiza interface/**, más allá de lo que dice su mapa (§8.5). Miran los contenedores, sus barriles, sus nombres y lo que importa cada archivo, y valen igual para cualquier forma. **El proyecto puede añadir las suyas**, como las que recomienda una forma recomendada (§4.4.2).

**Cómo se escriben lo pone el lenguaje**: un análisis de importaciones, una regla de linter o una prueba que recorre el árbol de archivos. Lo que la Base fija es **qué** se comprueba, no con qué.

**Dónde viven**: en una carpeta propia de la zona de tests, **fuera del espejo** del §8.1; en un proyecto Dart, `test/architecture/`. El espejo existe para navegar, y una prueba que recorre todo el código de producción no espeja ningún contenedor: repartirla obligaría a partir en trozos las reglas que miran dos capas a la vez, como R12 o R13.

**Un proyecto que adopta Kitsune con código previo puede nacer con una lista de excepciones** en su `kitsune.json` (§8.5), sus incumplimientos conocidos, que **solo puede vaciarse**: hacen fallar las pruebas una falta que no está en la lista y una excepción que ya no ocurre, que se borra.

**Una falta se reconoce por su regla, su archivo, dónde está dentro de él y su instrucción**: lo que falla, lo que se le pide en el momento y a quién se le da. **No por su línea**, que cambia al mover otra cosa, **ni solo por su cuenta**, que deja arreglar una y meter otra igual sin que nadie lo vea. La línea se imprime para encontrarla. Lo que se repite igual en el mismo sitio lleva su cuenta.

**Hay dos cosas que una falta declarada tapa**, y por eso esas se arreglan primero: en un método que ya tiene el recurso en la mano, otro uso que no lo nombra; y lo que pasa por una puerta declarada, como un campo que guarda el reloj. En un proyecto sin excepciones no existe ninguna de las dos.

**Cada regla se traduce a lo que la prueba puede ver.** La Base dice qué está prohibido; la prueba tiene que decir **cómo se reconoce** en ese lenguaje y ese framework. Vale también para el §4.4, *«interface/ nunca implementa lógica de negocio ni toma decisiones de negocio»*: el proyecto escribe qué forma tiene ahí esa lógica (por ejemplo, construir o transformar un data rule del dominio desde la interfaz), y la prueba la busca. **Ojo con lo que se escribe igual y hace otra cosa**: en un lenguaje con patrones, desestructurar un data rule se escribe como construirlo, y solo lee. Como su constructor sin nombre es privado (R22), construir se reconoce por la factory con nombre. **Una regla sin traducción no la vigila nadie.**

**Una falta que no cabe en el trabajo en curso se declara, no se esconde.** Entra en la lista de excepciones, por regla y archivo, **con el trabajo que la resolverá escrito al lado**, y la lista sigue sin poder crecer por otra vía. No es una desviación: tiene un destino y una prueba que impide que crezca.

**Un caso que ninguna regla cubre no es una falta, y no va en esa lista**: es un caso abierto (§1.4.1), y tiene la suya, `openCases`. **Las pruebas la enseñan cada vez que se corren**, con un recordatorio en cada caso que no tiene su `issue`, y **no fallan por ella**. Tampoco desactiva ninguna regla: si el código de un caso abierto incumple una, la prueba de esa regla falla igual.

## 8.5 El mapa de interface/

**La forma de interface/ la decide el proyecto** (R3), y por eso ni una prueba ni quien abre el proyecto por primera vez, persona o agente, puede adivinarla: **qué es cada contenedor, qué contiene y para qué sirve**. El proyecto lo escribe en **`kitsune.json`**, en la raíz del proyecto, fuera de la carpeta del código (§4.1): **su mapa**. Las pruebas de arquitectura comprueban **interface/** contra él, y quien va a añadir algo lo lee para saber dónde va.

**Todo proyecto Kitsune tiene su `kitsune.json`.** Dice que el proyecto sigue Kitsune y qué versión de la Base, y tiene una parte por capa, cada una con una nota que dice quién fija su forma. La forma de **configs/** y de **core/** la fija la Base, y las pruebas la comprueban sin preguntar. **En ellas el proyecto solo crea dos clases de contenedor, y de esos el mapa dice qué guarda cada uno**: los contenedores de **configs/**, uno por tipo de configuración (§4.2), y las estructuras de **infra/**, una por recurso (§4.3.4). De lo demás de **core/** no dice nada: sus estructuras las fija la Base, y lo que crea el proyecto en ellas son dominios, que la Base ya sabe qué son por dónde están. **interface/** tiene el mapa entero. No lo lee el código del proyecto. **Las listas del §8.4 van también en él**: los paquetes, el shared kernel, los pares, los comprobantes, el inventario de los data rules, las excepciones y los casos abiertos, cada una bajo su clave y con su porqué. Así un proyecto tiene **un solo archivo de Kitsune**, que se valida entero con el mismo esquema.

```json
{
  "$schema": "https://kitsune-architecture.github.io/kitsune-architecture/schemas/kitsune-3.0.json",
  "base": "3.0",
  "language": "en",
  "note": "This project follows Kitsune Architecture 3.0. …",
  "configs": {
    "note": "Technical configuration … The Base fixes its form …",
    "map": {
      "constants": { "does": "Fixed values the whole application reads." }
    }
  },
  "core": {
    "note": "Business logic … The Base fixes all of it but the structures of infra/ …",
    "infra": {
      "map": {
        "database": { "does": "The local database where the tasks are kept." }
      }
    }
  },
  "interface": {
    "note": "Entry and exit … The project decides its form (R3) …",
    "global": "shared",
    "holds": ["layouts", "shared"],
    "map": {
      "layouts": {
        "element": "layout",
        "does": "A frame that several pages share.",
        "holds": ["pages", "views"]
      },
      "pages": { "element": "page", "does": "A screen." },
      "views": {
        "element": "view",
        "does": "A region of a layout.",
        "ownFolders": true
      },
      "shared": {
        "does": "What several layouts or pages use.",
        "holds": ["components", "injections"]
      },
      "components": { "element": "component", "does": "A reusable piece." }
    }
  }
}
```

| Clave | Qué dice |
|---|---|
| `$schema` | La dirección de su esquema (abajo), que lleva la versión de la Base. |
| `base` | La versión de la Base que sigue el proyecto. Una prueba de otra versión lo dice y no comprueba nada. |
| `language` | **El idioma del proyecto**, por su código (`en`, `es`…). **Si falta, es `en`.** En él se escriben las frases de este archivo (las `note`, las `does` y los porqués de las listas), los comentarios y la documentación del código, y lo que el proyecto deja en su historial: los mensajes de commit, los nombres de las ramas y los *pull requests*. **Un solo valor cambia todo eso.** No cambia los nombres del código (§6), y no es el idioma en que sale el producto: los textos que ve quien lo usa son de su traducción. Quien escribe en el proyecto, persona o agente, escribe en ese idioma. **El historial anterior a la adopción no se reescribe ni es una falta**; los comentarios y la documentación del código sí se ponen en él. Las pruebas no adivinan el idioma de una frase: se mira en la revisión. |
| `note` | Una frase por archivo y una por capa: qué es la capa y quién fija su forma. Es lo primero que lee quien abre el archivo. **Si el proyecto sigue una forma recomendada**, como Kitsune para pantallas, lo dice la nota de `interface`, con su versión. |
| `configs.map` | Cada contenedor de **configs/**, por su nombre, con su frase `does`: qué guarda. |
| `core.infra.map` | Cada estructura de **infra/**, por su nombre, con su frase `does`: qué recurso es. |
| `interface.global` | El contenedor de **interface/** donde el proyecto reúne lo global. El contenedor **injections/** vive directamente en él o directamente en **interface/** (R1). Si falta, **injections/** vive directamente en **interface/**. |
| `interface.holds` | Los contenedores que cuelgan directamente de **interface/**. |
| `interface.map` | Cada contenedor de **interface/**, por su nombre, con lo que es: |
| `element` | Si está, el contenedor **agrupa un tipo de elementos**, y este es el tipo, en singular: `views` → `view`. Lo que cuelga directamente de él es siempre un elemento de ese tipo, aunque se llame como otro contenedor del mapa (`app/router/pages/` es un router), y entra en los nombres solo como el tipo del elemento que es el archivo, y en su propio barril (R39, §6.2.1). Si no está, el contenedor **nombra una cosa**, y entra en los nombres tal cual. |
| `does` | Una frase: para qué sirve. **Obligatoria**: es lo que lee quien llega. |
| `holds` | Los contenedores que puede tener cada uno de sus elementos o, si nombra una cosa, él mismo. Si falta, ninguno: solo su archivo y su `container/`. |
| `ownFolders` | Si es `true`, cada elemento puede tener además **carpetas propias**, libres, como las partes de una vista que crece. Lo que cuelga de ellas no lo mira el mapa; la Base, sí. |
| `packages`, `kernel`, `coordinators`, `atomic`, `proofs`, `inventory`, `exceptions` | **Las listas del §8.4**, cada una opcional: la capa de cada paquete de fuera, si toca un recurso y, de cada biblioteca suya, los nombres que solo dan el formato (`format`); los dominios del shared kernel; los consumers coordinadores y los casos atómicos, con los dominios que usan; los comprobantes y su dominio; lo que tiene con cuerpo cada data rule, clasificado, y las peticiones que solo redirigen (R22); y las excepciones, agrupadas por regla y archivo, con el trabajo que las resolverá y cada falta por su sitio (`in`) y su instrucción (`what`). **Cada declaración lleva su porqué** (`why`, o `resolvedBy` en una excepción): declarar es decidir. Su forma la da el esquema. |
| `openCases` | **Los casos abiertos** (§1.4.1), opcional: lo que ninguna regla cubre y cómo lo resolvió el proyecto. Cada uno lleva `case`, el caso y las reglas que se miraron; `solution`, qué hizo el proyecto y dónde; `why`, su porqué; y, cuando se envía a Kitsune, `issue`, su dirección. |

**injections/ la fija la Base**, y siempre va en singular (`projects_injection_shared`): **nunca es una clave del mapa**, y aparece en el `holds` de donde vive, **interface/** o el contenedor de lo global.

**El esquema.** Las claves, sus tipos y qué significa cada una están en un esquema JSON (JSON Schema) que se publica en el sitio de Kitsune, **uno por versión de la Base**, y no cambia una vez publicado: `schemas/kitsune-3.0.json`. Un editor que lee `$schema` completa las claves y marca la que no existe; un agente lo lee para saber qué significa cada una; las pruebas validan el archivo con él antes de comprobar el proyecto.

**Cómo se comprueba:**

- **Es una lista cerrada.** Las claves las fija la Base, en su esquema; los valores, el proyecto. Una clave que no está en el esquema hace fallar las pruebas. Una clave nueva llega con una versión nueva de la Base, nunca la añade el proyecto.
- **El mapa pide más, nunca menos.** Ninguna clave desactiva una regla, y nada del mapa permite lo que la Base prohíbe: un segundo **injections/**, o uno fuera de sus dos sitios, falla igual. Las excepciones tienen su propia lista, `exceptions`, que solo puede vaciarse, y los casos abiertos, la suya, `openCases`, que no permite nada: solo informa (§8.4).
- **El mapa es entero.** Cada nombre de un `holds` está en el mapa, cada contenedor del mapa se alcanza desde **interface/**, y `global` cuelga directamente de **interface/**.
- **interface/ tiene la forma de su mapa.** Cada contenedor está donde el mapa lo tiene; uno que el mapa no tiene ahí hace fallar las pruebas, y el error dice qué contiene ese sitio según el mapa. **Lo que el mapa permite y el proyecto aún no usa no es una falta**: el mapa dice lo que puede haber. El contenedor de lo global, en cambio, existe.
- **Cada contenedor dice para qué sirve**: el `does` de cada contenedor de **interface/** y de **configs/** y de cada estructura de **infra/** está escrito, y cada contenedor de **configs/** y cada estructura de **infra/** están en el mapa.
- **El mapa cambia a propósito.** Quien cambia la forma de **interface/**, persona o agente, cambia también el mapa y escribe qué hace el contenedor nuevo; si no lo hace, las pruebas fallan y dicen qué cambiar. **El mapa se puede escribir a mano o aprender del proyecto**: lo que lo aprende solo añade, no cambia lo que escribió una persona y no escribe nada si el proyecto no cumple la Base. Lo que solo falta declarar no lo detiene: lo enumera, y las pruebas fallan hasta que se declara.
