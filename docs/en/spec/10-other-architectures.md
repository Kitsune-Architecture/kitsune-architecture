---
source_hash: 3416f1e4a86beb06851d164481695f984bb747884503c25aa36ea586455f45bc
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

## What Kitsune adopts and what it leaves out

- It adopts: typed errors, the ports vocabulary for the service rules, the Result type as universal return, and the isolation between contexts through reference by identifier.
- It deliberately leaves out: domain events and the event bus, because it prefers explicit coordination in logic/; and the infrastructure ports of full hexagonal, because it keeps the direct dependency of uses/ on infra/.
- It remains latent and unformalized: the separation between commands and queries, which the naming of the services already hints at.
