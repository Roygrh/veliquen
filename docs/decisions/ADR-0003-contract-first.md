# ADR-0003 — Contract first

| Field | Value |
|---|---|
| Status | **Accepted** |
| Recorded | Phase 0, block 2, sub-step 2b |
| Scope | Both services, and the boundary between them |
| Related | `../architecture/service-contract.md`, `../architecture/event-schemas.md` |

---

## Context

Two closure rules were fixed in block 1 and stand at the top of
`../product/requirements.md`. They are the reason this decision is already half-made before it
is recorded here:

> Every requirement traces forwards to an endpoint and the name of the test that verifies it.
> Every endpoint in §5 is the forward trace of at least one requirement. An endpoint no
> requirement asks for is removed, not retained for symmetry.

Applying them removed `GET /api/v1/runs` and generalised `POST /api/v1/access-requests` into
`/governance-requests`, before a line of code existed. Both changes were cheap because the
surface was a document. Neither would have been cheap against a running service with clients.

The operational constraint is stated by INT-04 §20: deployment is rolling and the service is
not taken down for it, so for a few minutes both releases run at once. REQ-X-06 and NFR-45
turn that into a rule — every migration is backward compatible with the previous release for
at least one deployment cycle, "enforced, not conventional".

The same pressure applies at the asynchronous boundary. NFR-27 offers at-least-once delivery
and requires idempotent consumers, which means a consumer may meet a message produced by a
release it has never seen.

## Decision

**The contract is written, reviewed and versioned before the implementation that serves it.**
Concretely:

1. **The HTTP surface is specified before it is built.** The 29 product endpoints of
   `../product/requirements.md` §5 are the contract; the closure rules make adding one a
   requirements change rather than a coding decision.
2. **The A-to-B boundary is specified at field level** in
   `../architecture/service-contract.md`, including request and response shape, cache
   semantics, deadline propagation and behaviour in each failure mode — before either side is
   written.
3. **Every event carries an explicit `schemaVersion`**, starting at v1, with additive-only
   evolution inside a major version and a parallel-publication procedure for a breaking one
   (`../architecture/event-schemas.md` §8).
4. **The verifying test named in a requirement row is a commitment.** The test file that ships
   carries that name. A contract with no named test that exercises it is not a contract.
5. **Compatibility is a CI gate**, not a review note, consistent with REQ-X-06 and NFR-45.

## Alternatives considered

| Alternative | Why not |
|---|---|
| Code first, generate the contract from the implementation | The contract then describes whatever was built, including its accidents. The reverse closure rule becomes unenforceable: you cannot detect an endpoint no requirement asked for if the endpoint is the source of truth. The two block 1 corrections would not have been found |
| Contract as documentation, kept in sync by convention | It drifts, and the drift is discovered by a consumer at runtime. NFR-45 says "enforced, not conventional" about migrations for the same reason and in the same words |
| Version the whole API, cut consumers over at once | A coordinated cutover is a downtime window. INT-04 §20 rules those out directly, and REQ-X-06 encodes the ruling |
| No event versioning; add fields freely and let consumers cope | Works until an enum widens. `../architecture/event-schemas.md` §8.2 records that case: a consumer switching exhaustively on three values meets a fourth and fails, during the rolling window when both releases are live |

## Consequences

**Accepted costs.**

- Changing the contract costs more than changing code, deliberately. A new endpoint needs a
  requirement, a backward trace and a named test before it can exist.
- A breaking event change costs two deployment cycles and a period of dual publication.
- Some duplication between the contract documents and the code that implements them, resolved
  by the CI gate rather than by trusting authors.

**Benefits.**

- The reverse closure rule is enforceable, which is what made the two block 1 endpoint
  corrections possible at zero cost.
- REQ-X-06 and NFR-45 hold at the event boundary as well as at the database, which NFR-27's
  at-least-once delivery makes necessary rather than tidy.
- Both services can be developed against a fixed boundary without one blocking the other.

**What this ADR does not decide.** The specification format, and the tooling that enforces the
gate. Neither is constrained by any requirement in block 1, and choosing one here would be
recording a preference as a decision.
