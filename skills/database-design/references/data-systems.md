# Data-system principles (Kleppmann, *Designing Data-Intensive Applications*)

<!-- Moved 2026-12-17 from coding-standards (dissolved). Governs data and application architecture only, not agent management. -->

When a design decision touches one of these, **name the principle and the trade-off** in the explanation, so the reasoning is learnable and reviewable.

- **Reliability / fault tolerance**: design for failure - retries with idempotency (api-design owns the keys), graceful degradation, no single point that drops data.
- **Scalability**: know the load parameters before optimising and describe load honestly. The owner's apps are small-scale: say so and don't build for imaginary scale; premature distributed-systems complexity is optimisation theatre.
- **Maintainability**: simplicity and evolvability over cleverness.
- **Data models**: relational vs document vs graph is chosen by access pattern, not fashion. A polyglot split (e.g. relational core, document feedback, graph for relations between entities) is justified only if the access patterns really differ; challenge it if they don't.
- **Consistency and consensus**: pick the weakest guarantee that is still correct for the use case; know what needs a transaction and what tolerates eventual consistency (concurrency owns isolation levels and locks).
- **Encoding and schema evolution**: backwards and forwards compatibility for anything persisted or sent over a wire (expand/contract for the database: see SKILL.md Migrations).
