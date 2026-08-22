# ADR-0001 — Effect system

| Field | Value |
|---|---|
| Status | **Accepted** |
| Recorded | Phase 0, block 2, sub-step 2b |
| Scope | Both services |
| Related | `ADR-0002-hexagonal-architecture.md`, `../architecture/service-contract.md` |

---

## Context

Four properties in the closed requirement set are not achievable by discipline alone. Each one
is a statement about what the runtime must never do, and each is asserted in CI rather than
reviewed:

| Property | Requirement |
|---|---|
| Process memory independent of response payload size — a 4 GB export served inside a 256 MB heap | NFR-15 |
| Process memory independent of collection size — 10M rows streamed inside the same cap | NFR-16, REQ-X-09 |
| Batch ingestion memory independent of batch size, with backpressure applied to the writer | NFR-18, REQ-B-02 |
| **No blocking call on the compute pool.** Zero occurrences, enforced structurally | NFR-19 |

NFR-19 states the consequence in the plan's own words: a JDBC call on the compute pool starves
the whole service, health endpoint included. That failure is indistinguishable from an outage
and would take the health probe down with it, which is precisely the incident INT-04 §2
describes an operator being unable to diagnose at three in the morning.

Two further requirements constrain the same choice. Every event consumer must be idempotent
and every stream must apply backpressure to its producer (NFR-27, REQ-B-12). Graceful shutdown
must drain in-flight work — including an eleven-gigabyte download — inside a bounded,
reconfigurable deadline (REQ-X-07, NFR-44, INT-04 §22).

## Decision

Both services are built on a **typed, referentially transparent effect system on the JVM**,
with these properties as non-negotiable:

1. **Explicit separation of a compute pool from a blocking pool**, with blocking work shifted
   to the blocking pool at the call site. NFR-19 is enforced by an architecture test, not by
   review.
2. **Streaming as a first-class type with backpressure**, so that NFR-15, NFR-16, NFR-18 and
   REQ-X-09 are properties of the type rather than habits of the author.
3. **Effects as values**, so that retry, timeout, cancellation and resource release are
   composed rather than hand-written per call site. Cascading deadlines (NFR-40) and bounded
   drain (NFR-44) are configuration of a combinator, not bespoke code in each adapter.
4. **Structured concurrency with guaranteed finalisers**, so cancelling a run (INV-RUN-07)
   releases its resources and leaves no partial results visible.

**On naming a library.** No file in this repository names one, and none is invented here. The
concrete selection is recorded in the master plan; this ADR records the decision as the
repository evidences it, which is a set of required runtime properties. That gap is reported
as a finding in `../plan/F0-block2-audit.md` rather than closed by guessing.

## Alternatives considered

| Alternative | Why not |
|---|---|
| Blocking, thread-per-request with a large pool | Fails NFR-19 by construction: the pool *is* the blocking pool. At 90 concurrent users and 140 at peak (NFR-21), with three concurrent multi-gigabyte downloads (NFR-13), thread count becomes the capacity ceiling and memory scales with concurrency rather than staying flat |
| Plain futures with manual thread-pool discipline | Achievable and unenforceable. NFR-19 demands "zero occurrences, enforced structurally"; a convention that a reviewer must notice is not structural, and the failure mode is silent until saturation |
| Virtual threads without an effect type | Solves pool starvation and not the rest. It gives no streaming type, so NFR-15, NFR-16 and REQ-X-09 return to being author discipline, and no cancellation model, so INV-RUN-07 is hand-rolled per call site |
| A non-JVM runtime | NFR-15 states the memory bound in terms of a JVM heap cap, and NFR-19 names the JDBC failure mode. Both are stated against the JVM. Changing runtime would invalidate closed numbers with no requirement asking for it |

## Consequences

**Accepted costs.**

- A steeper learning curve, and error messages that are harder to read than direct-style code.
- Every adapter must declare which pool it runs on. This is deliberate friction: it is the
  point at which NFR-19 is either honoured or violated, and it is made visible.
- Stack traces are less useful than in direct-style code, which raises the value of the
  correlation identifier of REQ-X-01 and makes NFR-42 load-bearing rather than convenient.

**Benefits that other requirements depend on.**

- NFR-15, NFR-16, NFR-18 and REQ-X-09 become type-level properties verified by
  `BoundedMemoryDownloadSpec`, `BoundedMemoryResponseSpec` and `BatchIngestBackpressureSpec`.
- NFR-19 becomes `BlockingIsolationSpec` plus an architecture test — a gate, not a guideline.
- NFR-40 and NFR-44 compose from the same primitives rather than being reimplemented per
  adapter.

**What this ADR does not decide.** Which persistence, HTTP or serialisation libraries sit
behind the ports. Those are adapter choices and are constrained by
`ADR-0002-hexagonal-architecture.md`, not by this decision.
