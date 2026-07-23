# Arquitectura Kitsune

**Español** · [English](README.md)

**Kitsune** es una **arquitectura estructural** para proyectos de software. Define con precisión **dónde** vive cada tipo de código, **qué** puede hacer y **cómo** se relacionan los contenedores entre sí, **de forma independiente del lenguaje, framework o plataforma**.

Kitsune **no** es un framework (no dicta la ejecución en runtime), **no** es una librería (no aporta utilidades técnicas) y **no** es una plantilla desechable. Es un conjunto de reglas organizativas **obligatorias** para mantener un código coherente desde el primer commit y a lo largo de años.

Para la especificación completa, el glosario y la numeración exhaustiva de reglas, consulta la documentación base oficial de **Kitsune Architecture** (p. ej. *Kitsune Architecture Documentation v1.0*). Este README es una síntesis en español alineada con ese documento.

## 1. Problema que resuelve

Los proyectos suelen empezar ordenados; a medida que crecen dominios, personas y requisitos, la estructura se erosiona sin reglas firmes.

Síntomas habituales:

- Lógica de negocio mezclada con presentación.
- Dependencias cruzadas que deberían ser independientes.
- Carpetas creadas por conveniencia y no por regla.
- Convenciones inconsistentes dentro del mismo equipo.
- Refactorizaciones costosas cada vez que el sistema debe escalar.

Kitsune lo aborda fijando **tipos de contenedor**, **capas**, **encapsulación con barrel files** y **flujo de datos unidireccional**, de modo que la incorporación de gente y el cambio sigan siendo predecibles.

## 2. Estructura obligatoria

Kitsune **no** es una guía de estilo opcional. Un proyecto que declare Kitsune debe cumplir:

- La **jerarquía de contenedores** y las reglas de ubicación.
- Las convenciones de **nomenclatura** (carpetas, archivos, barrels, tipos, miembros).
- Las reglas de **dependencias** y **flujo de datos** entre capas y elementos del núcleo.

La flexibilidad existe solo **dentro** de los límites que Kitsune define (p. ej. más dominios, dividir contenedores grandes, adaptar `interface/` al stack). Ninguna extensión puede romper la jerarquía ni las reglas fundamentales.

## 3. Las tres capas (raíz del proyecto)

En la raíz del código fuente de la aplicación (p. ej. `lib/` en muchos stacks), existen **exactamente tres** carpetas de capa sin añadir, renombrar ni fusionar:

| Capa | Responsabilidad |
| ---- | ---------------- |
| **`configs/`** | Configuración **técnica** global: constantes, entornos, loggers, etc. Sin lógica de negocio. A diferencia de `core/` e `interface/`, `configs/` **no tiene sub-capa**: va **directo de Estructura → Dominio → …**. |
| **`core/`** | **Núcleo de dominio**: contratos (`rules/`), implementaciones concretas (`uses/`) y acceso a **infraestructura** (`infra/`). Misma forma en **frontend y backend**; no debe depender de detalles de UI o transporte. |
| **`interface/`** | **Frontera hacia dentro y fuera**: cómo usuarios o sistemas externos interactúan con el sistema. La estructura **varía según la tecnología**, pero **`shared/`** (con **injections**) es invariante. **Sin lógica de negocio** aquí, solo orquestación y presentación. |

Solo esas tres carpetas más el **archivo de entrada principal** (y los archivos que el framework **exija** al mismo nivel) pertenecen a esa raíz. Ningún archivo suelto de lógica o dominio fuera de las capas.

## 4. Principios

### 4.1 Responsabilidad y contrato (SOLID como estructura)

SOLID se aplica **estructuralmente** a contenedores, capas, servicios y contratos, no solo a clases.

| Principio | En Kitsune |
| --------- | ---------- |
| **SRP** | Cada contenedor, archivo y tipo principal tiene **una** responsabilidad clara (p. ej. una capacidad de servicio, un rol de adaptador, orquestación en el consumer, barrels solo re-exportan). |
| **OCP** | Se extiende con **nuevos** contenedores, dominios e implementaciones; los **contratos** en `rules/` permanecen estables mientras `uses/` crece. |
| **LSP** | Los **service uses** concretos pueden sustituirse si respetan el **service rule**. |
| **ISP** | Los **service rules** son pequeños y específicos, sin interfaces gordas. |
| **DIP** | Solo **`interface/` → `core/`**. **`interface/`** depende de **`rules/`**, no de **`uses/`**. Los consumers dependen de **service rules**, no de service uses. Dentro de **`core/`**: **`uses/` → `rules/`** y **`uses/` → `infra/`** (no al revés). |

### 4.2 Principios estructurales propios de Kitsune

- **Todo es un contenedor:** capas, sub-capas, estructuras, dominios y carpetas son la **misma idea** con distintos **tipos** y **posiciones**.
- **Jerarquía estricta:** orden **Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico** (véase §5).
- **Encapsulamiento mediante barrel files:** el código externo entra a un contenedor solo por su **barrel autorizado** (salvo el contenedor genérico).
- **Alta cohesión, bajo acoplamiento:** cada contenedor agrupa lo relacionado; los enlaces entre contenedores pasan por **barrels** y **contratos**.
- **Separación de intereses:** infraestructura, dominio y presentación quedan separados **por diseño**.

### 4.3 Principios operativos y de evolución

- **Esqueleto previsible desde el día uno:** los mismos **tipos** de contenedor para una app pequeña y un sistema grande; solo multiplican las **instancias**.
- **Crecimiento controlado:** el crecimiento ocurre **dentro** de los contenedores (dominios, uses, piezas de UI), no inventando formas ad hoc en la raíz.
- **Independencia tecnológica:** el **patrón** es el mismo para Flutter, Node, Go, etc.; Kitsune define la **organización**, no los detalles de implementación.

## 5. Contenedores: concepto central

Un **contenedor** es cualquier carpeta con un **tipo definido**, un **lugar fijo** en la jerarquía y **reglas** para su contenido. **Todo** el árbol vive dentro de contenedores.

### 5.1 Los seis tipos de contenedor

| Tipo | Rol |
| ---- | --- |
| **Capa** | Nivel superior: solo **`configs/`**, **`core/`**, **`interface/`**. Nombres fijos; siempre tienen **barrel de capa**. Pueden contener **Sub-capa** y **Estructura** (con **`configs/`** sin Sub-capa intermedia). |
| **Sub-capa** | Divide una capa en zonas. **`core/`**: fijas **`rules/`**, **`uses/`**, **`infra/`**. **`interface/`**: depende del stack (p. ej. `app/`, `shared/`, `pages/`, `layouts/` en UI; `http/`, `cli/`, `events/`, `shared/` como ejemplos backend). Siempre tienen **barrel de sub-capa**. |
| **Estructura** | Agrupa por **rol técnico** (servicios, adaptadores, rutas, etc.). Los nombres son **fijos** bajo `core/rules` y `core/uses`; bajo `infra/`, `configs/` e `interface/` siguen la **necesidad del proyecto**. Barrel **solo si** hay varios hijos directos **reales** (los archivos generados no cuentan; véase la **regla de invisibilidad** más abajo). |
| **Dominio** | Área **funcional** (`auth/`, `tasks/`, …), **definida por el equipo**, nombres funcionales, nunca técnicos. Puede anidar **sub-dominios** cuando el negocio lo justifica. Barrel solo si hay varios hijos directos reales. |
| **Nombre** | Subdivisión dentro de un dominio cuando hay muchos elementos de **categorías distintas** (p. ej. `buttons/`, `fields/`). Barrel solo si hay varios hijos directos reales. Contiene contenedores **Genéricos**. |
| **Genérico** | Carpeta terminal: siempre se llama **`container/`**. **Sin** barrel; el barrel del padre re-exporta. Solo se crea cuando hay que agrupar **más de un archivo fuente real**; un único archivo real va directo en el padre. **Nunca** se subdivide más. |

**Regla de invisibilidad:** los artefactos generados (p. ej. `*.g.dart`, `*.freezed.dart`, mocks) se **ignoran** para “¿cuántos hijos?” y para decidir si hace falta **`container/`** o barrel en el padre.

### 5.2 Barrel files

Un **barrel** es la **única** entrada pública autorizada al contenido de un contenedor. **Nada** dentro de un contenedor puede importarse desde fuera **salvo** a través de su barrel (y luego la cadena de padres).

| Tipo de contenedor | Barrel |
| ------------------ | ------ |
| Capa, Sub-capa | **Siempre** |
| Estructura, Dominio, Nombre | **Si** hay varios hijos directos reales |
| **Genérico (`container/`)** | **Nunca**; el barrel del padre exporta sus archivos |

Los **nombres** de barrel siguen la misma regla **posicional** que los archivos: **específico → general**, con nombres de carpeta **exactos** hasta que el nombre sea **único** en el proyecto (p. ej. `core.dart`, `rules_core.dart`, `tasks_services_rules.dart`).

**Barrels compuestos:** algunos barrels también contienen el **código principal** (p. ej. widget raíz de la app, router principal). La nomenclatura posicional sigue aplicando.

### 5.3 Jerarquía y recursividad

Cadena por defecto:

**Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico**

**Excepciones:**

- **`configs/`**: **Capa → Estructura** (sin sub-capa).
- **Recursividad de dominio:** un **Dominio** puede contener otro **Dominio** para sub-áreas reales (p. ej. `auth/oauth/google/`).

**No** se deben saltar niveles (p. ej. ningún Dominio directamente bajo Capa salvo por las rutas permitidas arriba).

## 6. `core/` en detalle

### 6.1 `core/rules/`: abstracciones

Contratos y formas de dominio puros; **sin** imports de framework ni de implementación.

**Estructuras** fijas bajo `rules/`:

| Estructura | Responsabilidad |
| ---------- | --------------- |
| **`responses/`** | Tipo **algebraico de resultado** único para todo el sistema (éxito, fallo, **Unit** opcional sin payload). **Un** módulo lógico, no partido por dominio. |
| **`data/`** | **Data rules**: modelos de dominio limpios (constructores privados, factories, APIs estilo `copyWith` según corresponda). |
| **`services/`** | **Service rules**: contratos abstractos de servicios. |
| **`consumers/`** | **Consumer rules**: fachada pública hacia **`interface/`**; dependen de **service rules**, reciben implementaciones vía **inyección**. |

### 6.2 `core/uses/`: implementaciones

Todo lo que está aquí **depende de** `rules/`, nunca al revés.

| Estructura | Responsabilidad |
| ---------- | --------------- |
| **`services/`** | **Service uses**: orquestan **infra → origin → adapter → respuesta**; devuelven el tipo universal **`ApiResponseRule<T>`** (o el nombre equivalente en tu stack); **no** propagar excepciones en bruto hacia fuera; mapear fallos a la variante de error. |
| **`origins/`** | **Origin uses**: guardan datos **en bruto** tal como devuelve **`infra/`**, sin transformar. |
| **`adapters/`** | **Adapter uses**: **solo** transforman **origin ↔ data rule** (en ambos sentidos si aplica). Sin acceso a infra, sin decisiones de negocio. |

### 6.3 `core/infra/`: infraestructura

Acceso directo a sistemas externos (BD, HTTP, almacenamiento seguro, …). Las **estructuras** se crean **por recurso externo**. Los **service uses** son los **únicos** elementos del núcleo que hablan con **`infra/`**. **`infra/`** **no** importa reglas de dominio, servicios ni consumers.

## 7. `interface/` y `shared/injections/`

- **`interface/`** siempre incluye **`shared/`**, y **`shared/`** incluye **`injections/`**.
- Las **injections** son el **único** lugar que **conecta** **service uses** concretos con **consumer rules** y los expone al resto de **`interface/`**.
- Los puntos de entrada (páginas, handlers, listeners, …) **consumen consumers** mediante ese cableado; **no** instancian service uses, ni tocan origins/adapters, ni llaman a **`infra/`** directamente.
- El mecanismo **concreto** de DI (constructores, localizadores, providers del framework, …) es **específico de la tecnología**; la **posición y la responsabilidad** no lo son.

## 8. Flujo de datos (cadena canónica)

El flujo extremo a extremo es **unidireccional** y **ordenado**:

**entrada en `interface/` → consumer rule → service use → infra → origin use → adapter use → `ApiResponseRule<T>` (o equivalente) → vuelta a la entrada**

Reglas prácticas:

- Sin **atajos** (p. ej. **`interface/`** no debe llamar **service uses** ni **`infra/`** directamente).
- Los **service uses** devuelven el tipo **algebraico de respuesta**; evitar propagar excepciones fuera del límite de **`core`**; **capturar** y mapear a variantes de **fallo**.
- **`Unit`** (o equivalente) sustituye al “void de éxito” en operaciones **sin payload**.
- Preferir **`.resolve(onSuccess: …, onFailure: …)`** (o el equivalente documentado) para ramificar éxito/fallo, en lugar de pattern matching ad hoc del lenguaje, así el consumo es homogéneo en el código.

**Frontend vs backend:** la cadena de **`core/`** es la misma; solo cambia la **forma del punto de entrada** (p. ej. estado de UI vs handler HTTP).

## 9. Nomenclatura (resumen)

- **Carpetas:** `snake_case`, **sustantivos**, reflejan **propósito** no tecnología; la carpeta genérica es siempre **`container/`**.
- **Archivos y barrels:** `snake_case`, segmentos **específico → general**, nombres de carpeta **exactos**; añadir segmentos hasta que el nombre sea **único en todo el proyecto** sin leer la ruta completa.
- **Tipos:** seguir la convención del lenguaje; reflejar el stem del archivo (p. ej. `task_service_rule` → `TaskServiceRule`).
- **Un tipo principal por archivo**, salvo el **único** archivo compartido del **álgebra de respuesta**, que agrupa a propósito toda la familia de tipos algebraicos.
- **Métodos/funciones:** misma idea **posicional:** concepto más específico primero, luego contexto hasta desambiguar en el ámbito.

## 10. Reglas fundamentales (checklist)

**Jerarquía**

- Orden fijo: **Capa → Sub-capa → Estructura → Dominio → Nombre → Genérico**; sin inversiones.
- **`configs/`** es la **única** capa que omite **Sub-capa**.
- **Sub-capa** nunca contiene **Dominio** directamente; entre medias va **Estructura**.
- **Estructura** contiene **Dominios**, no archivos de implementación sueltos.
- **Dominio** puede anidar **Dominio**; **Nombre** solo contiene **Genérico** (`container/`).
- **`container/`** es terminal: solo archivos, **sin** subcarpetas.

**Barrels y visibilidad**

- Capas y sub-capas **siempre** tienen barrel.
- **Genérico** nunca tiene barrel propio.
- Los archivos generados son **invisibles** para decisiones de barrel y `container/`.

**Dependencias**

- **`core/`** nunca importa **`interface/`**.
- **`interface/`** llega a **`core/`** solo mediante **consumer rules**.
- Solo las **injections** eligen **service uses** concretos.
- Los consumers dependen de **service rules**, no de **service uses**.
- **`infra/`** no depende de otros conceptos de **`core`**.

**Flujo y responsabilidades**

- Seguir la **cadena canónica**; sin ciclos ni llamadas hacia arriba.
- **Data rules:** solo forma de dominio, sin infra, sin orquestación de negocio.
- **Origin uses:** solo forma externa en bruto.
- **Adapter uses:** solo mapeo.
- **Service uses:** solo orquestación y acceso a **infra**.
- **Consumers:** delegación fina hacia **service rules**.
- **Injections:** solo cableado, sin reglas de negocio.
- **Puntos de entrada:** reaccionar a resultados, sin implementar dominio.

**Pregunta de validación (de la especificación):** *¿Este elemento hace **exactamente** lo que le corresponde y **solo** eso en el **lugar** correcto?*

## 11. Estructura del repositorio

| Ruta | Propósito |
| ---- | --------- |
| `tools/dart/kitsune_generator/` | Andamiaje de referencia **Dart**: carpetas, barrels y huecos para un árbol estilo paquete Dart/Flutter. |
| `CONTRIBUTING.md` | Cómo contribuir. |
| `CHANGELOG.md` | Notas de versión. |
| `LICENSE.md` | Apache 2.0. |

## 12. Andamiaje por lenguaje

Usa el **generador oficial Kitsune para tu stack** para que nombres y layout sigan esta arquitectura.

**Este repositorio incluye hoy un generador para Dart** en `tools/dart/kitsune_generator/`. Otros lenguajes pueden añadir `tools/<idioma>/…` con el tiempo. Instalación, flags del CLI y ejemplos están en el **README de esa herramienta**, no aquí.

## Licencia

Consulta `LICENSE.md`. AGPL-3.0
