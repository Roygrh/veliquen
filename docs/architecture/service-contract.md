# Service Contract — Service A to Service B — F0-6

> **Deliverable:** F0-6, Phase 0 block 2, sub-step 2b.
> **Companion files:** `event-schemas.md` (the field-level schemas), `context-map.md`
> (the boundaries), `aggregates.md` (the rules each clause serves).
>
> **Question this file answers:** what exactly passes between the two services, in which
> direction, with what guarantee when it fails.
>
> **Rule applied throughout.** Every clause carries the `REQ-` or `NFR-` identifier it
> satisfies. A clause with no identifier is a preference and does not belong in a contract.
>
> **Scope.** The boundary only. Nothing here specifies a service's internal structure, and
> nothing here restates an endpoint already inventoried in `../product/requirements.md` §5.

---

## 1. The two paths, and there are only two

| Path | Direction | Transport | Guarantee | Clause |
|---|---|---|---|---|
| Authorization decision | A calls B, synchronous | HTTP, endpoint B-11 | Answer or deny. Never "unknown" | §3 |
| Domain events | B to A, asynchronous | Outbox, at least once | Eventual, ordered per aggregate instance | §5 |
| Audit records | A to B, asynchronous | Outbox, at least once | Eventual, never lost, never duplicated in the chain | §4 |

Three flows across two paths. Nothing else crosses the boundary.

---

## 2. Dependency direction

**Service B never calls Service A.** Not for data, not for validation, not for a callback,
not to warm a cache, not to check whether a projection has caught up.

| Why | Trace |
|---|---|
| B's write path must not fail when A is unavailable. A promotion that cannot complete because a catalog is down inverts the dependency the service split exists to create | OD-01, position B |
| A is the read side. A read side that the write side depends on is not a read side | `context-map.md` §2 |
| Every B-to-A flow is an event, which by construction cannot block B's transaction | NFR-27 |

**This is a testable property, not an aspiration.** Service B's deployment carries no
address, credential or client for Service A. If a design requires B to call A, that is a
**finding to raise, not a design to implement** — and the finding is that a rule has been
put in the wrong service.

The converse is not symmetric: A calls B synchronously, once, for the authorization decision
of §3, and fails closed when it cannot.

---

## 3. Synchronous path — the authorization decision

Endpoint **B-11**, `POST /api/v1/authorization/decisions`, serving REQ-B-13. Called by
Service A before serving a restricted asset and before producing or serving an export
(REQ-A-18, XAG-DS-09, XAG-EX-09).

### 3.1 Request, at field level

| Field | Required | Meaning | Trace |
|---|---|---|---|
| `correlationId` | yes | The identifier assigned at A's edge, propagated unchanged | REQ-X-01, NFR-42 |
| `subjectId` | yes | The authenticated principal. B resolves its own entitlement facts; A never asserts them | REQ-B-13 |
| `action` | yes | One of `read-metadata`, `read-content`, `export`, `verify-chain` | REQ-B-13 |
| `resourceType` | yes | `dataset`, `dataset-version`, `corpus-document`, `export` | REQ-X-03 |
| `resourceId` | yes | Identifier only. A never sends resource content | `aggregates.md` §0 |
| `resourceClassification` | yes | The sensitivity classification A holds for the resource, so B can decide without reading A's store | REQ-X-03, INV-DS-02, INV-CD-01 |
| `legalEntity` | yes | Selects the AuditChain partition for the record this decision produces | INV-AC-01 |
| `deadlineMs` | yes | Milliseconds of budget remaining, from A's own request budget | NFR-40 |

A does not send a proposed answer, a role list or a policy identifier. Every one of those
would let A influence a decision it is not entitled to make.

### 3.2 Response, at field level

| Field | Always present | Meaning | Trace |
|---|---|---|---|
| `decision` | yes | `permit` or `deny`. There is no third value | NFR-41 |
| `reasonCode` | yes | Stable machine-readable code, on permit and on deny alike | NFR-41 |
| `policyVersionId` | yes | The single reference-data version evaluated | APP-PV-01, REF-PV-02 |
| `decisionId` | yes | Identifies this decision in B's own audit record of issuing it | REQ-B-14 |
| `evaluatedAt` | yes | Time of evaluation, B's clock | REQ-B-14 |
| `maxAgeSeconds` | yes | How long A may cache this answer. Finite and set by B, never by A | §3.3 |

**B records the decision in its own local transaction when it issues it** (REQ-B-14). That
record exists whether the answer was permit or deny, and whether or not A subsequently uses
it.

### 3.3 Cache semantics

| Rule | Statement | Trace |
|---|---|---|
| C-1 | A may cache a `permit` for at most `maxAgeSeconds`, keyed on `subjectId` + `action` + `resourceType` + `resourceId` + `resourceClassification` | NFR-07 |
| C-2 | `maxAgeSeconds` is finite and is set by B. A never extends it, and a response without it is treated as uncacheable | NFR-41 |
| C-3 | A `deny` is never cached. A denial is cheap to recompute and caching one risks outliving the grant that would have lifted it | NFR-41 |
| C-4 | A cache entry is invalidated when the resource's classification changes | REQ-X-03 |
| C-5 | **A cached decision does not suppress an audit record.** Every access produces one access record, cache hit or miss | REQ-B-14, §4.2 |

**C-5 is the failure mode this design most easily hides, and it is stated here for that
reason.** The obvious optimisation — one decision, one audit record, subsequent cache hits
free — turns the access log into a log of cache misses. That is a sample, and INT-02 §16
rejects anything that records less than every access: a sampled control is not a control. The
cache exists to make the *decision* cheap (NFR-07), never to make the *record* optional.

**The exposure window is the TTL, and it is stated rather than hidden.** An AccessGrant
revoked or expired inside a live cache entry remains effective in A until that entry lapses.
`maxAgeSeconds` is therefore the maximum time by which a withdrawn permission can outlive its
withdrawal. **No stakeholder stated a tolerable value** and none is invented here; the number
is a finding recorded in `../plan/F0-block2-audit.md` and owed to block 3, alongside the NFR
row that must carry it. What this contract fixes is the property: the window is finite,
bounded by a value B controls, and non-zero.

### 3.4 Cascading deadline

A sends `deadlineMs`. B's own downstream timeouts are strictly less than the budget it
receives, and B answers within it or not at all (NFR-40). A's client timeout is strictly less
than A's remaining request budget, so a slow decision degrades into a deny inside A's budget
rather than into a timeout at A's caller.

### 3.5 Failure modes, and what A does in each

Fail-closed is a single rule with no exceptions: **whatever A cannot resolve to an explicit
`permit`, A denies** (REQ-A-18, NFR-41, APP-PV-04, INT-02 §24).

| # | What happens | A's behaviour | Trace |
|---|---|---|---|
| F-1 | B answers `deny` | Deny. Log the denial with `reasonCode` | NFR-41 |
| F-2 | B answers 5xx | Deny. Log as a denial with reason `decision-unavailable` | NFR-41 |
| F-3 | B answers `503` with `Retry-After` — deliberate load shedding | Deny this request. Surface `Retry-After` to A's caller. Not an availability failure for either service | REQ-X-05, NFR-38 |
| F-4 | Timeout or deadline exhausted | Deny, reason `decision-timeout` | NFR-40, NFR-41 |
| F-5 | Connection refused, DNS failure, TLS failure | Deny, reason `decision-unreachable` | NFR-41 |
| F-6 | Response missing a required field of §3.2, or unparseable | Deny, reason `decision-malformed`. A never infers a missing field | NFR-41 |
| F-7 | B answers `permit` | Serve. Write the access record of §4 in the same local transaction as serving | REQ-B-14 |

**No fallback is permissive.** There is no cached-stale-on-error path, no allow-list of
resources that skip the call, and no degraded mode. INT-02 §24 states the reasoning in the
stakeholder's own terms: an outage is preferable to an unlogged disclosure.

**Every denial is itself an audit-relevant event**, recorded by whichever service produced it:
B records the decision it issued (§3.2), and A records the denied access attempt (§4).

---

## 4. Audit propagation — REQ-B-14 across the boundary

The problem, stated plainly: REQ-B-14 requires the audit record to be written in the same
transaction as the action. Inside Service B that is a local transaction. When Service A serves
the action, a shared transaction would be a distributed transaction across two services, which
is the thing the service split exists to avoid.

### 4.1 The mechanism

| # | Clause | Trace |
|---|---|---|
| AU-1 | **Each service writes its own audit record in its own local transaction, together with the action it records.** In Service A this is an outbox row written in the same transaction as the served action. If the action commits, the record commits. If the record cannot be written, the action does not commit | REQ-B-14 |
| AU-2 | Propagation across the boundary is by outbox, at least once, with idempotent consumption | NFR-27 |
| AU-3 | Service B appends the received record to the AuditChain of the named legal entity and period | INV-AC-01, INV-AC-03 |
| AU-4 | **Every audit record carries `occurredAt`, the time of the access itself**, distinct from the time it was appended. Chain arrival order never misrepresents when the access happened | REQ-B-14, REQ-B-15 |
| AU-5 | Fail-closed still holds. No access occurs without an authorization decision from B, and B records the decision in its own transaction when it issues it | REQ-A-18, NFR-41 |
| AU-6 | The decision cache in A does not suppress records. One access, one record | REQ-B-14, §3.3 C-5 |
| AU-7 | Re-delivery of the same record appends nothing. The chain deduplicates on `auditRecordId`, which A generates once, in the transaction that wrote the outbox row | NFR-27, INV-AC-04 |

### 4.2 What this buys, precisely

| Property REQ-B-14 needs | Held? | How |
|---|---|---|
| Every access produces exactly one record | yes | AU-1 writes it, AU-7 stops a re-delivery producing a second |
| No access can occur without a record | yes | AU-1 — the record and the action share a transaction, so a visible action has a record |
| The record is unsampled | yes | AU-6 — cache hits still record |
| The record is tamper-evident | yes, once appended | AU-3, INV-AC-03, INV-AC-04 |
| The record is in the same transaction as the action | **locally yes, across the boundary no** | AU-1 holds it inside each service. Chain visibility is at-least-once with lag |

### 4.3 What is not held, and where it is recorded

The last row is the residue, and it is not papered over. Between A's commit and B's append,
the record exists and is durable but is not yet in the chain and not yet hash-linked. A query
against the chain in that window does not see the access. The window is the propagation lag of
§5, not a loss: AU-1 makes the record durable before the action is visible, and AU-2 makes
delivery eventual but certain.

**This is recorded as OD-05** in `../product/requirements.md` §1.1, open and carried to block
3. The gap is between the requirement's wording and any implementable design, not between the
design and the control the requirement exists to serve. REQ-B-14 is marked provisional in its
own row.

---

## 5. Asynchronous path — events from B to A

### 5.1 Delivery

| # | Clause | Trace |
|---|---|---|
| AS-1 | The producing service writes the event to an outbox row in the same local transaction as the aggregate change that produced it. No event describes a change that did not commit | NFR-27 |
| AS-2 | Delivery is **at least once**. Exactly-once is not offered and is not claimed | NFR-27 |
| AS-3 | Every consumer is idempotent, keyed on `eventId`. Re-delivery of a processed event is a no-op, not an error | NFR-27, APP-CD-02 |
| AS-4 | A consumer that cannot process an event does not advance past it silently. Failure is visible to the operator | INT-04 §2, REQ-X-01 |
| AS-5 | The receiver projects. It never writes back to the producer, and never calls the producer to enrich an event | §2 |

### 5.2 Ordering — guaranteed and not guaranteed

| Guaranteed | Statement | Trace |
|---|---|---|
| O-1 | Events for **one aggregate instance** are delivered in the order the producer committed them. Partitioning is by aggregate identifier | NFR-27 |
| O-2 | An event is never delivered before the transaction that produced it commits | AS-1 |

| **Not** guaranteed | Statement | Consequence the consumer must absorb |
|---|---|---|
| N-1 | Global ordering across all events | A consumer must not infer causality from arrival order |
| N-2 | Ordering between different aggregate instances | Two datasets' state changes may arrive in either relative order |
| N-3 | Ordering between different event types | A promotion may arrive before the production-state change of the data it used |
| N-4 | Exactly-once delivery | Handled by AS-3, not by the transport |
| N-5 | Bounded lag under all conditions | NFR-25 states a budget; the mechanism that meets it is **OD-01**, open |

**N-3 has teeth and is called out.** Every event carries the producing aggregate's version, so
a consumer can detect and discard an event older than the state it already holds. That makes
the projection converge without needing an ordering the transport does not provide.

### 5.3 The events themselves

Four events cross from B to A, and one record crosses from A to B. Each is specified field by
field, with its schema version and compatibility rule, in **`event-schemas.md`**. That file is
the normative one; this section states only that the set is closed.

**Freshness is out of scope here.** How quickly Service A must reflect a promoted figure is
**OD-01**, open and owed to block 3. NFR-25 states the budget and is itself provisional. This
contract specifies delivery, not latency.

---

## 6. Correlation identifier

| # | Clause | Trace |
|---|---|---|
| X-1 | A correlation identifier is assigned at the first edge that receives a request, or adopted from the caller if one is supplied | REQ-X-01 |
| X-2 | It is present on every log line of both services, without exception | REQ-X-01, NFR-42 |
| X-3 | It crosses the synchronous boundary as a request field (§3.1) and is echoed on the response | REQ-X-01 |
| X-4 | It crosses the asynchronous boundary as a field on the event envelope, carried from the request that caused the event | REQ-X-01, `event-schemas.md` §2 |
| X-5 | It is visible on the distributed trace spanning both services | REQ-X-01, NFR-42 |
| X-6 | An audit record carries the correlation identifier of the access it records, so a chain entry can be joined to the request that produced it | REQ-B-14, REQ-X-01 |

X-4 is the clause that makes an asynchronous flow traceable: without it, an event arriving in
A has no path back to the request in B that caused it, and INT-04 §26 describes exactly that
gap as half of the interviewee's incidents.

---

## 7. Clause-to-requirement index

Every requirement this contract discharges, and the clause that does it.

| Requirement | Discharged by |
|---|---|
| REQ-A-18 — fail-closed authorization before serving a restricted asset | §3.5, F-1 to F-7 |
| REQ-B-13 — decision for subject, action and resource against a versioned policy | §3.1, §3.2 |
| REQ-B-14 — audit record in the same transaction as the action | §4.1, locally. Residue is OD-05 |
| REQ-X-01 — correlation identifier propagated across the boundary | §6 |
| REQ-X-05 — load shedding surfaced rather than absorbed | §3.5, F-3 |
| NFR-07, NFR-08 — decision latency, cached and cold | §3.3, §3.4 |
| NFR-27 — at least once, idempotent consumers | §4.1 AU-2, §5.1 |
| NFR-40 — cascading deadline | §3.4 |
| NFR-41 — fail-closed, logged with a reason | §3.5 |
| NFR-42 — correlation on every log line | §6 X-2 |

## 8. What this contract deliberately does not decide

| Item | Where it belongs |
|---|---|
| The value of `maxAgeSeconds` | Block 3, with an NFR row to carry it. Finding recorded |
| Read-model freshness on promotion (OD-01) | Block 3 |
| Whether REQ-B-14's wording is restated (OD-05) | Block 3 |
| The transport product behind the outbox | An infrastructure decision, deliberately absent. See `../decisions/ADR-0004-cloud-portability.md` |
| Authentication of the A-to-B call | Both services verify tokens with the corporate identity provider; the mechanism is a deployment concern and no requirement in block 1 constrains it |
