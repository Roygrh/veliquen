# ADR-0002 — Hexagonal architecture

| Field | Value |
|---|---|
| Status | **Accepted** |
| Recorded | Phase 0, block 2, sub-step 2b |
| Scope | Both services |
| Related | `ADR-0001-effect-system.md`, `ADR-0004-cloud-portability.md` |
| Carries | **INT-03-D01** — the timestamp anchoring seam |

---

## Context

Three deferred items in `../product/requirements.md` §6 were accepted on one condition each,
and all three conditions are about the same thing: a boundary that lets an implementation be
replaced without restructuring the domain.

| Deferred item | Condition it leaves behind |
|---|---|
| INT-04-D01 — cold-tier storage with rehydration | The object storage port must make adding a tier additive |
| INT-03-D01 — external timestamp anchoring of the audit chain | The chain design must leave an extension seam |
| INT-02-D02 — per-entity cryptographic separation | The data model must not foreclose entity-scoped partitioning |

`scenario.md` §7 adds a fourth: there is no real federated identity provider in this build, and
a local issuer is implemented **behind a port**. The word is already load-bearing in the
repository before this ADR was written.

Two further pressures point the same way. NFR-19 requires that no blocking call reach the
compute pool, which needs a place where "this is I/O" is structurally visible. And the domain
model in `../architecture/aggregates.md` carries 40 invariants that must be enforced at a
write — an obligation that cannot be delegated to a framework callback or a database
constraint without moving the rule outside the aggregate that owns it.

## Decision

Both services are built as **ports and adapters**, with three rules:

1. **The domain depends on nothing.** Aggregates and their invariants are expressed in terms
   of the ubiquitous language and reference no HTTP, persistence, serialisation or messaging
   type. The dependency direction is enforced by an architecture test, not by convention.
2. **Every outbound dependency is a port**, defined by the domain in its own terms and
   implemented by an adapter: persistence, object storage, identity, event publication, event
   consumption, clock, and the audit chain's anchoring seam.
3. **Adapters are where the effect system's pool discipline is declared.** An adapter names
   the pool it runs on; the domain never does. This is where NFR-19 is honoured or broken, and
   the boundary makes it a single reviewable place per dependency.

### INT-03-D01 — the anchoring seam lives here

**Placed in this ADR**, and the choice is deliberate. The deferred item asks that external
timestamp authority anchoring be addable later "without restructuring". In a ports-and-adapters
design that requirement has an exact meaning: **the seam is a port**. The AuditChain publishes
its chain head through an anchoring port whose only implementation today is a no-op. Adding an
external authority later is a second adapter and touches no aggregate and no invariant.

The alternative homes were considered and rejected. It is not a cloud-portability concern
(ADR-0004), because anchoring is a domain-integrity capability rather than a deployment one;
and it is not a contract concern (ADR-0003), because nothing about it crosses the A-to-B
boundary. The constraint `DSN-AC-07` in `../architecture/aggregates.md` §5.5 is satisfied by
this port and by nothing else in the design.

**INT-02-D02 is not here.** Per-entity cryptographic separation is placed in
`ADR-0004-cloud-portability.md`, for reasons stated there. Its data-model half is already
discharged by INV-AC-01, which scopes every audit chain by legal entity.

## Alternatives considered

| Alternative | Why not |
|---|---|
| Layered architecture with the domain depending on a persistence framework | The dependency points the wrong way. Every one of the three deferred conditions becomes a rewrite rather than a second adapter, and INT-04-D01 in particular was accepted *on the promise* that it would not be |
| Anaemic domain with rules in services | Moves invariants out of the aggregate that owns them. The invariant audit in `../architecture/aggregates.md` §0.1 exists precisely to keep the boundary between "the aggregate checks this" and "a use case checks this" honest; an anaemic model erases the distinction and the audit becomes unwritable |
| Framework-first, with entities annotated for an ORM | Couples aggregate shape to storage shape. INV-AC-01 scopes chains by legal entity and period for reasons of throughput and future partitioning; a model whose shape is dictated by a mapping layer would have made that a migration rather than a design choice |
| Ports only where a substitution is already planned | This is the position that produces the three deferred items as rewrites. Each was accepted on a condition that only a port satisfies, and a port added retroactively is a restructuring by definition |

## Consequences

**Accepted costs.**

- More indirection, and more types. A single read crosses a port that a direct call would not.
- Two representations of some data — the domain's and the adapter's — with a translation
  between them. This is the price of the domain not knowing what a table is.
- The discipline is only real while the architecture test passes. It is a gate in CI, and
  removing it silently removes the decision.

**Benefits other decisions depend on.**

- INT-04-D01, INT-03-D01 and the data-model half of INT-02-D02 become additive work rather
  than restructuring, which is the condition on which all three were deferred.
- `scenario.md` §7's local identity issuer is a test adapter, and the corporate provider is a
  production one, with no domain code aware of the difference.
- NFR-19's pool discipline has exactly one place to live per dependency.
- The 40 invariants stay inside the aggregates that own them, which is what makes
  `../architecture/aggregates.md` §0.1 a checkable claim rather than a description.

**What this ADR does not decide.** Which concrete adapters ship. Those are constrained by
`ADR-0004-cloud-portability.md`.
