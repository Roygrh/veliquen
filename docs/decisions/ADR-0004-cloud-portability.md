# ADR-0004 — Cloud portability

| Field | Value |
|---|---|
| Status | **Accepted** |
| Recorded | Phase 0, block 2, sub-step 2b |
| Scope | Both services, and every infrastructure dependency |
| Related | `ADR-0002-hexagonal-architecture.md` |
| Carries | **INT-02-D02** — per-entity separation must not be foreclosed |

---

## Context

`scenario.md` §7 fixes the ground: there is no production deployment to a paid cloud in this
build. That is a constraint on this project, not a prediction about the firm, and it means
every infrastructure dependency must be satisfiable by something that runs locally and in a
container.

The operational requirements point the same way and are stated by the person who would carry
the pager:

| Requirement | Statement | Turn |
|---|---|---|
| REQ-X-08 | Containers run as non-root, all configuration arrives from the environment, no secrets in images or history | INT-04 §20 |
| NFR-43 | Startup fails loudly and immediately on missing or invalid mandatory configuration, never mid-request | — |
| NFR-44 | The drain deadline is configuration, changeable without a release | INT-04 §22 |
| INT-04-D01 | Cold-tier storage is deferred; the object storage port must make adding a tier additive | INT-04 §24 |

INT-04 §20 also states that the container scanner blocks non-root violations and secrets in
images, and that no exceptions are made. That is a gate already in place at the firm, not an
aspiration of this project.

## Decision

**No managed-service primitive appears in the domain or in the application layer.** Every
infrastructure dependency is reached through a port (`ADR-0002-hexagonal-architecture.md`) and
satisfied by an adapter over a portable interface:

1. **Relational persistence** over standard SQL, with migrations that are backward compatible
   for at least one release (REQ-X-06, NFR-45). No proprietary extension is used in the domain
   path.
2. **Object storage** over an S3-compatible interface, satisfiable locally. The port is shaped
   so that adding a storage tier is a new adapter and not a rewrite, which is the condition on
   which INT-04-D01 was deferred.
3. **Event transport** behind a publication port and a consumption port. The outbox lives in
   each service's own database, so the durability guarantee of `service-contract.md` §4 AU-1
   is a local transaction and not a property of the broker.
4. **Identity** behind a port, with a local issuer for this build and the corporate provider in
   production (`scenario.md` §7).
5. **All configuration from the environment**, validated at startup, failing immediately
   (REQ-X-08, NFR-43). Secrets are read at runtime from the secrets manager, never baked.
6. **Observability over open interfaces** — structured logs, traces and metrics — so that the
   correlation identifier of REQ-X-01 is portable rather than tied to one vendor's agent.

### INT-02-D02 — per-entity separation is carried here

**Placed in this ADR**, and the choice is deliberate. The deferred item is per-legal-entity
cryptographic separation with separate keys per entity (INT-02 §26), and the constraint it
leaves behind is that the data model must not foreclose entity-scoped partitioning.

That constraint has two halves, and they belong in different places:

- **The data-model half is already discharged**, and not by this ADR. `INV-AC-01` scopes every
  AuditChain by legal entity and period rather than globally, and
  `../architecture/aggregates.md` §5.5 records that INT-02-D02 is one of the two reasons.
  Every audit record and every promoted figure carries `legalEntity` as a first-class field
  (`../architecture/event-schemas.md` §2).
- **The remaining half is infrastructure**: separate encryption keys per entity, and possibly
  separate storage per entity. That is a key-management and deployment-topology question, which
  is what this ADR governs. It is carried here for that reason rather than in ADR-0002, whose
  subject is the shape of the code.

**What this ADR commits to.** Nothing in the persistence or object-storage adapters assumes a
single key or a single physical store for all six legal entities. The entity is a field the
storage layer can partition on. **What it does not commit to** is building the separation:
INT-02 §26 explicitly does not request it now, and building it unasked would be adding scope no
requirement carries.

## Alternatives considered

| Alternative | Why not |
|---|---|
| Target one cloud and use its managed primitives directly | Contradicts `scenario.md` §7 outright. It would also make the local development and test story depend on emulators, and the demonstration this repository exists to produce could not be run |
| An abstraction layer over several clouds | Portability by lowest common denominator, at the cost of a layer nobody asked for. The ports of ADR-0002 already give substitutability where a requirement asks for it, and only there |
| Cloud-agnostic now, optimise later without ports | This is the position that turns INT-04-D01 into a rewrite. The item was deferred on the explicit promise that adding a tier would be additive |
| Bake configuration into images per environment | Blocked by the firm's scanner (INT-04 §20) and contradicted by NFR-44, which requires the drain deadline to change at three in the morning without a release |

## Consequences

**Accepted costs.**

- Managed-service features that would be genuinely useful are not used. Some work is
  reimplemented that a platform would have provided.
- The outbox is ours to operate: relay, retry, poison handling and lag metrics are code in this
  repository rather than a service someone else runs.
- Portability is only real while it is exercised. It holds because the local stack *is* the
  test stack, not because a document says so.

**Benefits.**

- `scenario.md` §7 is satisfiable: the whole platform runs without a paid cloud account.
- INT-04-D01 stays additive, as promised when it was deferred.
- The infrastructure half of INT-02-D02 stays open rather than foreclosed, with the data-model
  half already discharged by INV-AC-01.
- REQ-X-08 and NFR-43 are properties of every deployment rather than of one environment.

**What this ADR does not decide.** Which database, which object store and which broker ship in
the reference stack. Those are adapter selections; no file in this repository names one, and
none is invented here. That gap is reported as a finding in `../plan/F0-block2-audit.md`.
