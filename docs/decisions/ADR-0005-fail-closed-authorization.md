# ADR-0005 — Fail-closed authorization

| Field | Value |
|---|---|
| Status | **Accepted** |
| Recorded | Phase 0, block 2, sub-step 2b |
| Scope | Every governed read and every export in Service A |
| Related | `../architecture/service-contract.md` §3.5 |

---

## Context

Service A serves the data. Service B decides who may see it. Every restricted asset and every
export therefore requires a synchronous decision from B before A serves anything (REQ-A-18,
endpoint B-11).

That creates a dependency on the availability of another service on the read path. The question
was put to the compliance officer directly — what happens when the authorization service is
unavailable and Service A has to decide whether to release a restricted export. The answer at
**INT-02 §24** leaves no room:

> It denies. There is no version of this where "we couldn't check, so we released it" is
> defensible. I'd rather have an outage than an unlogged disclosure.

**NFR-41** records it as a target with `[regulatory]` provenance and the note that there is no
defensible alternative in a regulated domain. **REQ-A-18** records the functional half: Service
A obtains a decision from Service B and denies when that decision is unavailable.

The tension is real and is not dismissed. NFR-36 sets 99.5% availability and NFR-37 sets 99.9%
during close and submission windows. Denying on an authorization outage converts a Service B
incident into a Service A incident, and it does so during exactly the eight days a month when
an outage is a reportable delay. The decision below is taken with that cost understood, not in
ignorance of it.

## Decision

**Whatever Service A cannot resolve to an explicit `permit`, Service A denies.**

The rule has no exceptions and no degraded mode. `../architecture/service-contract.md` §3.5
enumerates every failure mode and the behaviour in each:

| Failure | Behaviour |
|---|---|
| B answers `deny` | Deny, log with reason code |
| B answers 5xx | Deny, reason `decision-unavailable` |
| B answers `503` with `Retry-After` — deliberate shedding | Deny, surface `Retry-After` |
| Timeout or deadline exhausted | Deny, reason `decision-timeout` |
| Connection refused, DNS or TLS failure | Deny, reason `decision-unreachable` |
| Response missing a required field, or unparseable | Deny, reason `decision-malformed` |

Four properties make the rule operable rather than merely strict:

1. **Every denial is logged as a denial, with a reason** (NFR-41). A refusal that leaves no
   trace is indistinguishable from an access that was never attempted, and INT-02 §2 asks for
   evidence that access was *controlled*, not only that it happened.
2. **Every denied attempt produces an audit record** with `outcome: denied`
   (`../architecture/event-schemas.md` §7).
3. **A `deny` is never cached** (`service-contract.md` §3.3 C-3). A denial is cheap to
   recompute, and caching one risks outliving the grant that would have lifted it.
4. **A cached `permit` does not suppress the audit record.** One access, one record, cache hit
   or miss. This is stated as its own clause because it is the failure mode the design most
   easily hides: the obvious optimisation turns the access log into a log of cache misses,
   which is the sample INT-02 §16 rejects outright.

**Load shedding is not a fail-open exception.** A `503` with `Retry-After` under saturation is
a correct rejection (REQ-X-05, C-06) and is excluded from the availability error budget by
NFR-38. It results in a deny like any other unresolved call.

## Alternatives considered

| Alternative | Why not |
|---|---|
| Fail open on unavailability, log and alert | Rejected by the stakeholder in the turn quoted above, on the merits and not on cost. It is also the finding an examiner writes: an unlogged disclosure is the failure this whole platform exists to make impossible |
| Serve a stale cached `permit` when B is unreachable | Converts an outage into an unbounded exposure window. The window is bounded only while B is answering, and it is exactly when B is *not* answering that the fallback would fire. It also silently defeats time-boxed grants (REQ-B-16, NFR-35) |
| Fail open for `internal` and `confidential`, closed for `restricted` | Requires trusting a classification that A holds locally to decide whether it may skip asking. The classification is itself governed data (REQ-X-03), and a stale or wrong classification would then authorise its own disclosure |
| Queue the request until B recovers | Turns a fast no into a slow maybe. INT-04 §18 names this as the thing that generates the four a.m. call, and NFR-39 requires a shed response in under 5 ms at p99 for the same reason |

## Consequences

**Accepted costs, stated plainly.**

- Service B's availability becomes a lower bound on Service A's availability for restricted
  content and for all exports. NFR-36 and NFR-37 must be read as applying to the pair.
- A Service B incident during a close window is a reportable delay in Service A. This is the
  trade INT-02 §24 makes explicitly: an outage is preferred to an unlogged disclosure.
- Public and internal metadata reads that need no decision are unaffected, which limits the
  blast radius but does not remove it.

**What this obliges elsewhere.**

- B-11 sits on the critical path of every governed read, so its latency budget is a small
  fraction of the catalog read budget (NFR-07 cached, NFR-08 cold). That is why NFT-PV-05
  exists and why it is a measured target rather than an aggregate invariant.
- The cascading deadline of NFR-40 is required, not optional: a slow decision must degrade into
  a deny inside A's own request budget rather than into a timeout at A's caller.
- B's own availability during declared windows carries the weight of both services.

**Benefits.**

- REQ-A-18 and NFR-41 hold by construction, verified by `FailClosedAuthorizationSpec`.
- There is exactly one authorization path, with no permissive branch to audit, misconfigure or
  forget to remove.
- The behaviour is defensible to an examiner in one sentence, which is the standard INT-02 §2
  sets.
