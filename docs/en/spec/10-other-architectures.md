---
source_hash: 5ce980255ea99a6a82b5e8b56aed3f50e5af9db706970c16ab86d04921147c79
title: "Kitsune compared to other architectures"
---
*Appendices · Appendix A*

# Kitsune compared to other architectures

Kitsune relates directly to well-known currents. This map speeds up learning for those who already know them and shows that its decisions are not arbitrary.

| Kitsune | Known equivalent |
|---|---|
| rules/services/ | Ports (Hexagonal) or boundaries (Clean Architecture) |
| rules/data/ | Entities (Clean Architecture) or domain models |
| rules/responses/ | Result or Either, with a typed error taxonomy |
| uses/ (services, origins, adapters) | Application layer: use cases and mappers |
| infra/ | Infrastructure or secondary adapters |
| interface/ | Presentation or Delivery: primary adapters |
| consumer | Facade, Interactor, or Input port |
| injection | Composition root |
| logic/ | Application coordination and presentation state |
| ResponseRule\<T> | Result or Either |
| Continuous operation | Reactive streams or observable use cases |
| origin | Source-specific DTO |
| adapter | Mapper or anti-corruption layer |
| presenter | Output DTO or Presenter |
| Reference by identifier | Isolation between bounded contexts (DDD) |
| rules/policies/ | Domain services or specifications (DDD) |
| Coordinating consumer | Application service that orchestrates several use cases |
| Shared kernel | Shared kernel (DDD) |
| Read model | Read model (CQRS), applied between domains |
| Receipt | Witness type: a value that exists only if something happened before |
| Compensation | Compensating action of a saga |
| Failure key | Domain error code, translated in the presentation (i18n) |

## What Kitsune adopts and what it leaves out

- It adopts: typed errors, the ports vocabulary for the service rules, the Result type as universal return, the isolation between contexts through reference by identifier, pure business rules separated from the use case, and the bounded shared kernel.
- It deliberately leaves out: domain events and the event bus, because it prefers explicit coordination, in logic/ or in a coordinating consumer with its own name; and the infrastructure ports of full hexagonal, because it keeps the direct dependency of uses/ on infra/.
- It formalizes only in part the separation between commands and queries: a read produces no persistent effects (R46) and another domain's data is read with a read model of its own (R44), but a single domain does not separate its write model from its read model.
