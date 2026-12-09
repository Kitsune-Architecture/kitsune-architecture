# Changelog

**Español** · [English](#english)

Los cambios de **la especificación** de Kitsune Architecture, por versión. Cada cambio, con su
porqué y lo que pide a un proyecto, está en su guía de migración; aquí solo se enumeran.
Kitsune para Flutter y la app de ejemplo declaran qué versión implementan (`versions.yaml`).

## 2.1

Guía: [de la 2.0 a la 2.1](docs/es/migration/v2.0-to-v2.1.md). Ningún cambio rompe un proyecto
2.0 que ya cumplía; algunos piden ajustes a quien no cumplía lo que la 2.0 quería decir.

- **Añadido**: las policy rules en `core/rules/policies/` (R41–R43).
- **Añadido**: lo que va entre dominios: la tabla, el consumer coordinador, el comprobante, el
  modelo de lectura y el efecto no atómico (§5.8 bis, R44–R49).
- **Añadido**: las pruebas de arquitectura (§8.4).
- **Aclarado**: un fallo no lleva frases para personas: clave opcional y mensaje técnico (§5.3).
- **Aclarado**: el shared kernel es una declaración, no una carpeta (§5.10).
- **Aclarado**: qué hace un barril compuesto, lo que el adapter no puede convertir, la operación
  puntual inmediata, las dos fronteras, las clases auxiliares, R19, R22 y R24.
- **Aclarado**: `interface/` no tiene contenedores por defecto, `shared/` es lo global de
  `interface/`, y el presenter es una pieza del backend (§4.4, R37).
- **Errata**: E1–E8, entre ellas que un fallo propio vive en la taxonomía (E6), que el archivo
  único de un Dominio es su barril compuesto (E7) y que el nombre de un barril lleva siempre la
  cadena completa (E8).
- **Publicación**: la fuente pasa de `.docx` a Markdown, en español y en inglés, con un sitio, y
  se publica **Kitsune para Flutter**, la implementación normativa para Flutter,
  con su guía paso a paso. La 1.0 se conserva también en Markdown, solo en español, tal como
  se escribió.

## 2.0

Guía: [de la 1 a la 2](docs/es/migration/v1-to-v2.md). Rompe proyectos 1.x.

- **Cambiado**: `core/rules/response/` pasa a `responses/`, en plural.
- **Añadido**: los fallos tipados, con su taxonomía en `responses/failures/`.
- **Cambiado**: todo contenedor tiene barril, salvo el Genérico; antes, solo si tenía varios hijos.
- **Cambiado**: los barriles de `infra/` en plural y el nombre con la cadena completa.
- **Añadido**: `Unit`, para las operaciones sin dato.
- **Cambiado**: una respuesta se consume solo con `.resolve(onSuccess:, onFailure:)`.
- **Cambiado**: singular y plural de los Dominios, unificados (`note/` pasa a `notes/`).
- **Añadido**: la frontera de error, origin y adapter, presenters, `shared/logic/`, tiempo real,
  atomicidad y referencia por identificador.

## 1.0

La primera versión publicada.

> Hasta la 2.0, este repositorio guardaba también el generador de código y los ejemplos de la
> versión 1, con sus propias entradas en este archivo. Su historia sigue en git, en la etiqueta
> `spec-v2.0`.

---

## English

The changes to **the specification** of Kitsune Architecture, by version. Each change, with its
reason and what it asks of a project, is in its migration guide; here they are only listed.
Kitsune for Flutter and the example app say which version they implement (`versions.yaml`).

### 2.1

Guide: [from 2.0 to 2.1](docs/en/migration/v2.0-to-v2.1.md). No change breaks a 2.0 project that
already complied; some ask for adjustments from those that did not comply with what 2.0 meant.

- **Added**: policy rules in `core/rules/policies/` (R41–R43).
- **Added**: what goes between domains: the table, the coordinating consumer, the receipt, the
  read model, and the non-atomic side effect (§5.8 bis, R44–R49).
- **Added**: architecture tests (§8.4).
- **Clarified**: a failure carries no sentences for people: an optional key and a technical
  message (§5.3).
- **Clarified**: the shared kernel is a declaration, not a folder (§5.10).
- **Clarified**: what a composite barrel does, what the adapter cannot convert, the immediate
  one-off operation, the two borders, auxiliary classes, R19, R22, and R24.
- **Clarified**: `interface/` has no default containers, `shared/` is what is global to
  `interface/`, and the presenter is a backend piece (§4.4, R37).
- **Errata**: E1–E8, among them that a failure of its own lives in the taxonomy (E6), that the
  single file of a Domain is its composite barrel (E7), and that a barrel name always carries the
  full chain (E8).
- **Publishing**: the source moves from `.docx` to Markdown, in Spanish and English, with a site,
  and **Kitsune for Flutter**, the normative implementation for Flutter, is published, with its
  step-by-step guide. Version 1.0 is also kept in Markdown, in Spanish only, as it was written.

### 2.0

Guide: [from 1 to 2](docs/en/migration/v1-to-v2.md). It breaks 1.x projects.

- **Changed**: `core/rules/response/` becomes `responses/`, plural.
- **Added**: typed failures, with their taxonomy in `responses/failures/`.
- **Changed**: every container has a barrel, except the Generic one; before, only with several
  children.
- **Changed**: `infra/` barrels in plural, and the name with the full chain.
- **Added**: `Unit`, for operations with no payload.
- **Changed**: a response is consumed only with `.resolve(onSuccess:, onFailure:)`.
- **Changed**: singular and plural of Domains, unified (`note/` becomes `notes/`).
- **Added**: the error boundary, origin and adapter, presenters, `shared/logic/`, real time,
  atomicity, and reference by identifier.

### 1.0

The first published version.

> Until 2.0, this repository also held the code generator and the examples of version 1, with
> their own entries in this file. Their history stays in git, at the tag `spec-v2.0`.
