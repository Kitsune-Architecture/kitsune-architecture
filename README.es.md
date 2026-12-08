<p align="center">
  <img src="assets/logo kitsune-architecture.png" alt="Kitsune Architecture" width="380">
</p>

# Kitsune Architecture

**Español** · [English](README.md)

> Repositorio canónico de la especificación **Kitsune Architecture**. Versión actual: **Spec 2.0**.

Kitsune es una arquitectura de organización estructural para proyectos de software. Define con
precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con
los demás, independientemente del lenguaje, framework o tecnología. No es un framework (no dicta
cómo ejecutar código), no es una librería (no provee utilidades) y no es una plantilla (no es un
punto de partida que se modifica a gusto libre): es una estructura obligatoria, la misma para
backend y frontend, donde solo la capa de interfaz varía según el tipo de proyecto.

## El problema que resuelve

Todo proyecto empieza ordenado. A medida que crece (más dominios, más desarrolladores, más
requerimientos) ese orden se erosiona: lógica de negocio mezclada con presentación, dependencias
cruzadas entre partes que deberían ser independientes, carpetas creadas donde resulta conveniente
y no donde corresponde, convenciones distintas entre miembros del mismo equipo. Kitsune fija reglas
organizativas desde el primer commit para que el sistema crezca sin perder coherencia.

## El concepto central: todo es un contenedor

Las capas, sub-capas, estructuras y dominios del sistema son, todos, contenedores. Lo que cambia
entre ellos no es su naturaleza sino su tipo, su posición en la jerarquía y las reglas que los
gobiernan; una vez que se entiende qué es un contenedor, se entiende toda la arquitectura. Kitsune
define exactamente **seis tipos**, en jerarquía estricta:

| Tipo | Nivel | Ejemplos | Quién lo crea |
|---|---|---|---|
| **Capa** | 1 | `configs/`, `core/`, `interface/` | Fijas, predefinidas por Kitsune |
| **Sub-capa** | 2 | `rules/`, `uses/`, `infra/` (en `core/`) | Fijas en `core/`; variables en `interface/` según proyecto |
| **Estructura** | 3 | `services/`, `origins/`, `adapters/`, `consumers/`, `responses/` | Predefinidas por Kitsune según sub-capa |
| **Dominio** | 4 | `auth/`, `tasks/`, `payments/` | Libremente, por el equipo (el único nivel funcional) |
| **Nombre** | 5 | `buttons/`, `fields/`, `overlays/` | Cuando un Dominio agrupa muchos elementos por categoría |
| **Genérico** | 6 (terminal) | `container/` | Cuando hay más de un archivo real que agrupar |

Todo contenedor (salvo el Genérico) expone su contenido a través de un **barrel file** propio: es
el único punto de acceso autorizado, y ningún archivo interno se importa directamente desde fuera.

## Estructura de un proyecto Kitsune

```
proyecto/
├── configs/     Configuración global (constantes, entornos, DI raíz)
├── core/        Lógica de negocio (idéntica en backend y frontend)
│   ├── rules/       Contratos: services, data, consumers, responses
│   ├── uses/        Implementaciones concretas: services, origins, adapters
│   └── infra/       Acceso a infraestructura (DB, storage, red)
└── interface/   Capa de presentación (varía según el tipo de proyecto)
```

## Flujo de datos

<p align="center">
  <img src="assets/flow-kitsune-architecture.png" alt="Diagrama de flujo de datos de Kitsune" width="700">
</p>

## Especificación completa

Este README es una síntesis. La especificación completa y autorizada (glosario, numeración
exhaustiva de reglas, ejemplos de código y anexos) vive en los documentos base, que son la fuente
de verdad:

- [Español — Documentación Base v2.0](docs/base/es/kitsune_architecture_documentation_es_v2.docx)
- [English — Base Documentation v2.0](docs/base/en/kitsune_architecture_documentation_en_v2.docx)

¿Migrando un proyecto desde v1? Consulta la guía de migración:
[v1 → v2](docs/es/migration/v1-to-v2.md) ([English](docs/en/migration/v1-to-v2.md)).

## Contenido del repositorio

| Ruta | Qué contiene |
|---|---|
| `docs/base/` | La especificación base completa (documentos Word en español e inglés). |
| `docs/migration/` | Guías de migración entre versiones (v1 → v2), bilingües. |
| `assets/` | Logo y diagrama de flujo de datos. |
| [`CHANGELOG.md`](CHANGELOG.md) | Historial de versiones de la especificación. |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Cómo proponer cambios a la spec. |

## Matriz de compatibilidad

Este repositorio es la fuente de verdad sobre qué versión de la especificación implementa cada repo
aguas abajo.

| Kitsune Spec | Generador (`kitsune-tools`) | Ejemplos (`kitsune-examples`) |
|---|---|---|
| **2.0** (actual) | ≥ 0.2.0 *(migración en curso)* | v2.x *(migración en curso)* |
| 1.0 | 0.1.x | v1.x |

## Repositorios relacionados

| Repo | Contenido |
|---|---|
| **kitsune-architecture** (este repo) | Especificación completa: documentación base, guías de migración, assets, CHANGELOG. El proyecto insignia. |
| [kitsune-tools](https://github.com/Kitsune-Architecture/kitsune-tools) | Generador de código (`dart/kitsune_generator/`) y futuro linter. |
| [kitsune-examples](https://github.com/Kitsune-Architecture/kitsune-examples) | Ejemplos Flutter completos (`hello_flow`, `notes`) que implementan la spec. |

## Contribuir

¿Cambios que afectan a la spec y a sus repos aguas abajo? Abrí un issue con la plantilla
**Spec change** en cualquiera de los repos de la organización: trae un checklist de qué
actualizar en cada uno. Ver [`CONTRIBUTING.md`](CONTRIBUTING.md) para más detalle.
</content>
