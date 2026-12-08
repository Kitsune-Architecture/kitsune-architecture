---
title: Guía de migración v1 → v2
spec: none
---
# Guía de migración v1 → v2

**Español** · [English](../../en/migration/v1-to-v2.md)

Esta guía explica qué cambia entre Kitsune Architecture v1 y v2, por qué, y cómo actualizar un
proyecto existente. Los cambios marcados **BREAKING** rompen la estructura o los nombres de un
proyecto v1: hay que aplicarlos para poder declarar conformidad con v2.

> Fuente de verdad: `docs/base/es/kitsune_architecture_documentation_es_v2.docx`. Ante cualquier
> discrepancia, manda el documento.

## Resumen de cambios

| # | Cambio | ¿Rompe? |
|---|---|---|
| 1 | `core/rules/response/` (singular) → `core/rules/responses/` (plural) | **BREAKING** |
| 2 | Fallos tipados: nueva taxonomía en `responses/failures/` | **BREAKING** |
| 3 | Barrel **siempre**, salvo el Genérico (antes: solo si había varios hijos) | **BREAKING** |
| 4 | Barrels de infra en plural (`_infras.dart`) y cadena de nombre completa | **BREAKING** |
| 5 | `Unit` para operaciones sin dato | Aditivo |
| 6 | `.resolve(onSuccess:, onFailure:)` como única forma de consumo | **BREAKING** |
| 7 | Dominio singular/plural unificado (`note/` → `notes/`) | **BREAKING** |
| 8 | Conceptos nuevos: frontera de error, origin/adapter, presenters, `shared/logic/`, tiempo real, atomicidad, referencia por ID | Aditivo |

## 1. `rules/response/` → `rules/responses/` (BREAKING)

La estructura de respuesta se pluraliza para alinearse con el resto de estructuras de `core/rules/`
(`data/`, `services/`, `consumers/`). Deja de ser un único archivo: `responses/` pasa a albergar el
tipo algebraico base **y** la taxonomía de fallos, organizada con los mecanismos de contenedores de
Kitsune (un barrel compuesto que expone la respuesta base y re-exporta los sub-contenedores).

Migración: renombrar la carpeta y el archivo (`response_rule.dart` → estructura `responses/` con su
barrel compuesto). En Windows con `core.ignorecase=true`, usar `git mv` para que el renombrado se
registre.

## 2. Fallos tipados (BREAKING)

Un fallo deja de ser un mensaje de texto y pasa a ser un **tipo**. La taxonomía base vive en
`responses/failures/` con cinco casos globales:

- `not_found_` — no encontrado
- `validation_` — validación
- `conflict_` — conflicto
- `unauthorized_` — no autorizado
- `infrastructure_failures_response_rule.dart` — error de infraestructura

`FailureResponseRule` envuelve uno de estos tipos. Esto permite que `interface/` decida la
presentación según el **tipo** de fallo, de forma exhaustiva, en lugar de comparar cadenas de texto
frágiles. Los fallos base son globales y no se dividen por dominio; un dominio puede definir sus
propios fallos específicos cuando lo necesite, y en ese caso viven junto al dominio.

## 3. Barrel siempre (BREAKING)

En v1 un barrel se emitía solo si el contenedor tenía varios hijos. En v2 **todo contenedor tiene
barrel file, siempre**, salvo el Contenedor Genérico (`container/`), que nunca lo tiene: sus
archivos se re-exportan desde el barrel del padre.

Matiz importante (barrel compuesto): que el barrel exista siempre no significa que siempre sea un
archivo separado. Cuando un Dominio (o un Nombre) tiene **un único archivo real**, ese mismo archivo
**es** su barrel, un *barrel compuesto*: es a la vez el elemento y el punto de acceso público, y el
barrel de la Estructura padre lo exporta directo. El barrel **separado** (un barrel normal que solo
re-exporta) aparece únicamente cuando hay **varios archivos reales**, agrupados en un `container/`.
Los archivos generados (`*.g.dart`) son invisibles: no cuentan para decidir si hay uno o varios
archivos reales.

Migración: comprobar que cada contenedor expone un barrel, pero sin crear barrels separados
redundantes. Un Dominio de un solo archivo como `notes_data_rule.dart` no necesita un
`notes_data_rules.dart` aparte: el propio archivo es el barrel compuesto y la Estructura `data/` lo
exporta. El barrel separado solo se crea cuando el Dominio tiene `container/` con dos o más archivos
reales. Aplica a todas las estructuras de `core`: `data/`, `services/`, `consumers/`, `origins/`,
`adapters/`.

## 4. Nomenclatura de infra (BREAKING)

Los barrels y archivos de `infra/` se pluralizan y completan la cadena posicional:

| v1 | v2 |
|---|---|
| `database_infra.dart` | `database_infras.dart` |
| `app_database.dart` | `app_database_infra.dart` (+ barrel) |
| `tables_database.dart` | `tables_database_infras.dart` |

## 5. `Unit` para operaciones sin dato (aditivo)

`Unit` reemplaza `void` / `Future<void>` como tipo del dato cuando una operación no retorna payload
(eliminar, actualizar sin retorno). Se usa como `ResponseRule<Unit>`.

## 6. `.resolve(onSuccess:, onFailure:)` (BREAKING)

Es la **única** forma autorizada de consumir un `ResponseRule<T>`. Se sustituye el pattern matching
nativo del lenguaje por `.resolve()` con los dos parámetros nombrados, para que el consumo sea
uniforme en todo el código.

## 7. Dominio singular/plural unificado (BREAKING)

Los dominios se unifican al plural para eliminar inconsistencias como `core/**/note/` frente a
`logic/notes/`. Unificar a `notes/` arrastra el renombrado de tipos: `NoteDataRule` → `NotesDataRule`.

## 8. Conceptos nuevos de v2 (aditivos)

No rompen v1, pero son parte de la spec v2 y conviene incorporarlos:

- **Frontera de error.** El manejo de errores tiene una frontera única y explícita: `infra/` lanza
  excepciones, `uses/` (principalmente el service use) las captura y traduce a un fallo tipado, y
  nada cruza por encima. `interface/` nunca recibe una excepción del core, siempre la respuesta
  universal.
- **Origin como DTO de frontera, adapter como firewall.** El origin puede conocer el formato de su
  fuente; el agnosticismo se garantiza desde el adapter hacia arriba. El service use arma el origin
  a partir del crudo de `infra/` y lo pasa al adapter. El adapter es condicional: solo aparece
  cuando el resultado es una entidad del negocio.
- **`presenters/` y serialización de salida.** Entrada y salida son simétricas: el origin lee la
  fuente en `core/uses/`, el presenter entrega al cliente en `interface/`, y el data rule es el
  pivote agnóstico en el medio.
- **`shared/logic/`.** Coordina consumers y, en frontend, aloja el estado de presentación. Existe
  en dos alcances: global en `shared/` y propio en una página o layout.
- **Tiempo real / operación continua.** Una operación puede entregar un flujo de `ResponseRule<T>`
  a lo largo del tiempo, no solo un único resultado.
- **Atomicidad y transacciones.** La atomicidad es un método de un service use, nunca una
  coordinación en `logic/`. La transacción vive en `infra/`; el service use controla el límite. Si
  la operación cruza recursos sin transacción común, se usa **compensación**.
- **Referencia por identificador y shared kernel.** Un data rule referencia entidades de otros
  dominios por su identificador y nunca embebe su data rule. Los value objects verdaderamente
  transversales viven en un shared kernel acotado dentro de `rules/data/`.

## Procedimiento sugerido

1. Migrar primero `hello_flow` (el ejemplo más pequeño); idealmente regenerar el esqueleto con el
   generador ya actualizado a v2.
2. Aplicar los cambios BREAKING en orden: renombrados de carpeta/archivo (1, 4, 7) con `git mv`,
   luego barrels faltantes (3), luego respuesta y fallos (2, 6).
3. Incorporar los conceptos aditivos donde apliquen (8).
4. Verificar: `flutter analyze` limpio y estructura generada por el generador == estructura del
   ejemplo migrado.
</content>
