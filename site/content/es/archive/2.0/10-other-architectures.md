---
title: "Kitsune frente a otras arquitecturas"
---
*Anexos · Anexo A*

# Kitsune frente a otras arquitecturas

Kitsune se relaciona directamente con corrientes conocidas. Este mapa acelera el aprendizaje de quien ya las conoce y muestra que sus decisiones no son arbitrarias.

| Kitsune | Equivalente conocido |
|---|---|
| rules/services/ | Ports (Hexagonal) o boundaries (Clean Architecture) |
| rules/data/ | Entities (Clean Architecture) o modelos de dominio |
| rules/responses/ | Result o Either, con taxonomía de errores tipada |
| uses/ (services, origins, adapters) | Capa de aplicación: casos de uso y mappers |
| infra/ | Infrastructure o adaptadores secundarios |
| interface/ | Presentation o Delivery: adaptadores primarios |
| consumer | Facade, Interactor o Input port |
| injection | Composition root |
| logic/ | Coordinación de aplicación y estado de presentación |
| ResponseRule\<T> | Result o Either |
| Operación continua | Flujos reactivos o casos de uso observables |
| origin | DTO específico de una fuente |
| adapter | Mapper o capa anticorrupción |
| presenter | DTO de salida o Presenter |
| Referencia por identificador | Aislamiento entre bounded contexts (DDD) |

## Qué adopta y qué deja fuera Kitsune

- Adopta: los errores tipados, el vocabulario de puertos para los service rules, el tipo Result como retorno universal, y el aislamiento entre contextos mediante referencia por identificador.
- Deja fuera de forma deliberada: los eventos de dominio y el bus de eventos, porque prefiere la coordinación explícita en logic/; y los puertos de infraestructura del hexagonal completo, porque mantiene la dependencia directa de uses/ hacia infra/.
- Queda latente y sin formalizar: la separación entre comandos y consultas, que la nomenclatura de los services ya insinúa.
