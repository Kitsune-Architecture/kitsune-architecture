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
| rules/policies/ | Domain services o specifications (DDD) |
| Consumer coordinador | Application service que orquesta varios casos de uso |
| Shared kernel | Shared kernel (DDD) |
| Modelo de lectura | Read model (CQRS), aplicado entre dominios |
| Comprobante | Tipo testigo: un valor que solo existe si algo ocurrió antes |
| Compensación | Acción compensatoria de una saga |
| Clave de un fallo | Código de error de dominio, traducido en la presentación (i18n) |

## Qué adopta y qué deja fuera Kitsune

- Adopta: los errores tipados, el vocabulario de puertos para los service rules, el tipo Result como retorno universal, el aislamiento entre contextos mediante referencia por identificador, las reglas de negocio puras separadas del caso de uso y el shared kernel acotado.
- Deja fuera de forma deliberada: los eventos de dominio y el bus de eventos, porque prefiere la coordinación explícita, en logic/ o en un consumer coordinador con nombre propio; y los puertos de infraestructura del hexagonal completo, porque mantiene la dependencia directa de uses/ hacia infra/.
- Formaliza solo en parte la separación entre comandos y consultas: una lectura no produce efectos persistentes (R46) y los datos de otro dominio se leen con un modelo de lectura propio (R44), pero un mismo dominio no separa su modelo de escritura del de lectura.
