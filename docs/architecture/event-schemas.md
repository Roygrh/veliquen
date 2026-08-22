# Event Schemas — F0-6

> **Deliverable:** F0-6, Phase 0 block 2, sub-step 2b.
> **Companion files:** `service-contract.md` (delivery guarantees), `aggregate-model.md` §4.1
> (the events as drawn), `aggregates.md` (the producing aggregates).
>
> **Question this file answers:** what is actually in each message that crosses the service
> boundary, and what may change about it later.
>
> **Rule applied throughout.** Every event is produced by an aggregate that already exists in
> `aggregates.md`, and every event is consumed by a read model that already needs it. No event
> here was invented to complete a pattern, and none was omitted because it was inconvenient.

---

## 1. The closed set

Five messages cross the boundary. Four go from Service B to Service A; one goes from Service A
to Service B.

| # | Event | Version | Producing aggregate | Context | Consumed by | Trace |
|---|---|---|---|---|---|---|
| E-1 | `dataset.production-state-changed` | v1 | StagingBatch | Ingestion, B | Catalog — Dataset read side | XAG-DS-06, REQ-A-03 |
| E-2 | `official-figure.promoted` | v1 | OfficialFigure | Calculation, B | Catalog — Dataset read side and search index | XAG-OF-06, REQ-A-16 |
| E-3 | `corpus-document.upserted` | v1 | CorpusDocument | Ingestion, B | Catalog — search index and corpus read side | APP-CD-05, REQ-A-08 |
| E-4 | `governed-asset.hiding-changed` | v1 | HidingDecision | Governance, B | Catalog — search index, corpus read side, Dataset read side | XAG-HD-05, REQ-A-10 |
| E-5 | `audit.record-captured` | v1 | Dataset, Export — the served action | Catalog and Export, A | Governance — AuditChain | REQ-B-14, `service-contract.md` §4 |

### 1.1 Why these five and no others — the derivation

Working from the read models rather than from the aggregates, because a missing event is
found by asking what a projection cannot answer.

| Read model or aggregate | What it must hold | Event that supplies it |
|---|---|---|
| Catalog Dataset read side | production state `loaded`, `validated`, `superseded` | E-1 |
| Catalog Dataset read side | that a run was promoted, and its figure | E-2 |
| Catalog Dataset read side | that a dataset is hidden | E-4 |
| Search index | dataset metadata | none — written locally by Catalog, no boundary crossed |
| Search index | corpus document content and metadata | E-3 |
| Search index | that an asset is hidden, so it is absent rather than redacted | E-4 |
| Corpus read side | document content and metadata | E-3 |
| Corpus read side | hiding state | E-4 |
| AuditChain | records of accesses served by Service A | E-5 |

**Events deliberately not created**, each with the reason:

| Candidate | Why not |
|---|---|
| `snapshot.created` | No read model in Service A needs a snapshot on its own. Dataset holds a snapshot identifier in lineage (X-7), and E-1 carries it. Creating a separate event would be inventing one no consumer reads |
| `run.state-changed` | Run state is served inside Service B by endpoint B-10 (APP-RUN-08). Service A never displays a run's progress and no requirement asks it to |
| `access-grant.granted` / `.expired` | Service A never reads a grant. It asks B for a decision (`service-contract.md` §3), and a grant is an input B uses to answer. The staleness this leaves in A's decision cache is bounded by `maxAgeSeconds` and recorded as a finding, not patched with an event |
| `export.*` | Export is an aggregate of Service A. It crosses no boundary |
| `governance-request.approved` | Its outcome crosses, as E-4 for hiding. The request itself is never read outside Governance |

---

## 2. The envelope

Every one of the five carries the same envelope. Payload fields are in §3 onwards.

| Field | Type | Required | Meaning | Trace |
|---|---|---|---|---|
| `eventId` | identifier | yes | Unique per event. **The idempotency key.** Generated once, in the transaction that wrote the outbox row | NFR-27, AS-3 |
| `eventType` | string | yes | One of the five names in §1. Never abbreviated, never inferred from payload shape | REQ-X-06 |
| `schemaVersion` | integer | yes | Major version of the payload schema. `1` for all five today | REQ-X-06 |
| `occurredAt` | timestamp | yes | When the fact happened, on the producer's clock. **Not** when it was published or delivered | REQ-B-14, AU-4 |
| `correlationId` | identifier | yes | Carried from the request that caused the change | REQ-X-01, NFR-42, X-4 |
| `producer` | string | yes | `veliquen-control` or `veliquen-discovery`. Explicit, so a consumer never infers origin from topic | REQ-X-01 |
| `aggregateType` | string | yes | The producing aggregate | `aggregates.md` §0 |
| `aggregateId` | identifier | yes | Instance identity. **The partition key** — this is what makes O-1 ordering hold | O-1 |
| `aggregateVersion` | integer | yes | Monotonic per instance. A consumer discards an event older than the state it holds, which is how it absorbs N-3 | N-3 |
| `legalEntity` | identifier | yes | Present on all five. On E-5 it selects the AuditChain partition | INV-AC-01 |

**`aggregateVersion` is the field that makes out-of-order delivery survivable.** N-3 in
`service-contract.md` says ordering between event types is not guaranteed. Without a version
per instance, a consumer would have to trust arrival order and would corrupt its projection
the first time a retry reordered two events. With it, the projection converges regardless.

---

## 3. E-1 — `dataset.production-state-changed` v1

Produced by StagingBatch on commit or on a version being superseded. Consumed by the Catalog
Dataset read side.

| Field | Type | Required | Meaning | Trace |
|---|---|---|---|---|
| `datasetId` | identifier | yes | The dataset whose production state changed | REQ-A-03 |
| `datasetVersionId` | identifier | yes | The specific version. Production state is per version, not per dataset | INV-SB-01 |
| `productionState` | enum | yes | `loaded`, `validated`, `superseded`. **Never `approved`** | REQ-A-03 |
| `snapshotId` | identifier | no | Present when the commit produced a snapshot. Supplies the lineage reference X-7 | INV-SN-01, REQ-A-07 |
| `sourceSystemId` | identifier | yes | Which of the 23 delivered it | INV-SB-01 |
| `batchId` | identifier | yes | The committed batch. Lets an auditor trace a state change to a delivery | REQ-A-07 |
| `validationFindingCount` | integer | yes | Zero or more. The findings themselves stay in B and are served by B-05 | INV-SB-07, REQ-B-05 |

**`approved` is absent from the enum by design.** The Catalog owns descriptive state and
Ingestion owns production state (`context-map.md` §4); `approved` belongs to neither as things
stand, and that is **OD-03**, open. Carrying it in this event would be deciding OD-03 by
implication.

---

## 4. E-2 — `official-figure.promoted` v1

Produced by OfficialFigure on creation. Consumed by the Catalog Dataset read side and the
search index.

| Field | Type | Required | Meaning | Trace |
|---|---|---|---|---|
| `officialFigureId` | identifier | yes | The figure | INV-OF-03 |
| `runId` | identifier | yes | The run promoted. At most one figure exists per run | APP-OF-05 |
| `snapshotId` | identifier | yes | The pinned data. This is the identifier INT-03 §24 requires resolve to exactly one immutable thing | INV-RUN-01, INV-SN-01 |
| `engineVersion` | string | yes | Captured at run start, not at promotion | INV-RUN-02 |
| `approverId` | identifier | yes | Who promoted. Not the executor | XAG-OF-02, REQ-B-11 |
| `basis` | string | yes | The recorded basis for promotion | INV-OF-03 |
| `reportingPeriod` | string | yes | The period the figure belongs to | INV-AC-01 |
| `promotedAt` | timestamp | yes | Time of promotion. Distinct from envelope `occurredAt` only in that this one is domain data and survives replay | INV-OF-03 |

**`executorId` is deliberately absent.** Service A has no rule that needs it. The
executor-is-not-approver control is enforced in Service B at promotion (XAG-OF-02), and
shipping the executor's identity to a read side would invite a second, weaker copy of the
check to grow there.

**Freshness is out of scope.** How quickly Service A must reflect this event is **OD-01**,
open and owed to block 3. NFR-25 states the budget — p95 under 5 s, p99 under 15 s, ceiling
60 s — and is itself provisional pending that decision. This schema says nothing about
latency, and nothing here should be read as choosing a mechanism.

---

## 5. E-3 — `corpus-document.upserted` v1

Produced by CorpusDocument on creation or re-delivery. Consumed by the search index and the
corpus read side.

| Field | Type | Required | Meaning | Trace |
|---|---|---|---|---|
| `documentId` | identifier | yes | Stable across re-delivery of the same source document | APP-CD-02 |
| `sourceSystemId` | identifier | yes | One of S-19 to S-23 | `source-systems.md` §1 |
| `classification` | enum | yes | `public`, `internal`, `confidential`, `restricted` | INV-CD-01, REQ-X-03 |
| `title` | string | yes | Indexed and displayed. Visible for a document whose content is gated | REQ-A-10, C-01 |
| `documentType` | string | yes | A search facet | REQ-A-08 |
| `documentDate` | date | yes | A search facet | REQ-A-08 |
| `submissionStatus` | enum | yes | `submitted` or `draft`. A search facet Priya named specifically | REQ-A-08 |
| `contentRef` | identifier | yes | Where the extracted text lives. **The text itself is not in the event** | NFT-EX-08, REQ-X-09 |
| `contentHash` | string | yes | Lets the consumer skip re-indexing an unchanged document | APP-CD-02, NFR-14 |

**The document body does not travel in the event.** A 2.1 TB corpus (NFR-23) moving through a
message transport would violate the bounded-memory posture the platform holds everywhere else.
The event carries a reference; the consumer fetches. `contentHash` makes the common case — a
re-delivery of unchanged material — cost nothing.

**Hiding is not a field here.** It arrives as E-4, because a different aggregate owns it.

---

## 6. E-4 — `governed-asset.hiding-changed` v1

Produced by HidingDecision when a decision is created or revoked. Consumed by the search
index, the corpus read side and the Catalog Dataset read side.

| Field | Type | Required | Meaning | Trace |
|---|---|---|---|---|
| `hidingDecisionId` | identifier | yes | The decision | INV-HD-03 |
| `assetType` | enum | yes | `dataset` or `corpus-document` | INV-HD-03, REQ-X-03 |
| `assetId` | identifier | yes | Exactly one governed asset per decision | INV-HD-03 |
| `hidden` | boolean | yes | `true` on approval, `false` on revocation. There is no expiry, so there is no third transition | INV-HD-02 |
| `governanceRequestId` | identifier | yes | The approved request that produced it. A decision never arises on its own | XAG-HD-01 |
| `approverId` | identifier | yes | Senior approver, not the asset owner | XAG-GR-05, REQ-B-17 |
| `decidedAt` | timestamp | yes | For the exception register | REQ-X-04 |

**`reason` is deliberately absent.** The recorded reason is required (INV-GR-02) and appears
on the compliance exception register, which is served by Service B at endpoint B-14
(REQ-X-04). Shipping it to a read side would put the justification for hiding a restricted
asset into the search index — the one place a subject who may not see the asset can reach.
Marcus's own argument at INT-02 §10 is that a title can be the disclosure; a reason is worse.

**This event existed in 2a only as a clause inside E-3** — "document created, updated or
hidden". Sub-step 2b separates it for two reasons. The producing aggregate differs:
CorpusDocument is written in Ingestion, its hiding in Governance, and one event cannot have
two producers. And hiding applies to a Dataset too, which E-3 never covered.

---

## 7. E-5 — `audit.record-captured` v1

Produced by Service A in the same local transaction as the action it records. Consumed by the
Governance context and appended to the AuditChain. This is the message that carries §4 of
`service-contract.md`.

| Field | Type | Required | Meaning | Trace |
|---|---|---|---|---|
| `auditRecordId` | identifier | yes | Generated once, in the writing transaction. **The chain deduplicates on this** | AU-7, NFR-27 |
| `occurredAt` | timestamp | yes | When the access happened. Also on the envelope, and repeated here because it is domain data the chain hashes | AU-4, REQ-B-15 |
| `subjectId` | identifier | yes | Who accessed | REQ-B-14 |
| `action` | enum | yes | `read-metadata`, `read-content`, `export`, `verify-chain` | REQ-B-13 |
| `resourceType` | enum | yes | `dataset`, `dataset-version`, `corpus-document`, `export` | REQ-X-03 |
| `resourceId` | identifier | yes | What was accessed. Identifier only — no content, ever | `aggregates.md` §0 |
| `outcome` | enum | yes | `permitted` or `denied`. **A denied attempt is recorded too** | NFR-41 |
| `decisionId` | identifier | yes | The decision B issued that authorised or refused this access | §3.2 |
| `policyVersionId` | identifier | yes | Which policy version applied | REF-PV-02, APP-PV-01 |
| `decisionSource` | enum | yes | `live` or `cached`. **Present so that a cached decision is visibly still recorded** | AU-6, C-5 |
| `legalEntity` | identifier | yes | Selects the chain partition | INV-AC-01 |
| `correlationId` | identifier | yes | Joins the chain entry to the request that produced it | X-6, REQ-X-01 |

**`decisionSource` earns its place.** It makes the C-5 rule auditable rather than merely
asserted: if the field is ever absent from cache-hit records, the log is a log of cache
misses, which is the sample INT-02 §16 rejects. A compliance query can count `cached` records
and see the control working.

**`outcome: denied` matters as much as `permitted`.** INT-02 §2 asks for evidence that access
was *controlled*, not only that it happened. A refusal with no record is indistinguishable from
an access that was never attempted.

---

## 8. Versioning and compatibility

### 8.1 The rule

| # | Rule | Trace |
|---|---|---|
| V-1 | Every schema starts at `v1`. All five are at v1 today | REQ-X-06 |
| V-2 | Within a major version, changes are **additive only**: a new optional field. Nothing else | REQ-X-06, NFR-45 |
| V-3 | A consumer ignores fields it does not recognise. A producer never relies on a consumer reading a field added after that consumer shipped | REQ-X-06 |
| V-4 | A field is never removed, renamed, retyped, or narrowed in meaning inside a major version. Widening an enum is a breaking change, because a consumer that switches exhaustively on it will fail | REQ-X-06 |
| V-5 | `schemaVersion` is on the envelope and is mandatory. A consumer that meets an unknown major version fails visibly rather than guessing | REQ-X-06, AS-4 |

### 8.2 A breaking change

A breaking change is any change V-2 does not permit. The procedure:

1. Publish the new major version **alongside** the old one. Both are emitted for the same
   fact, from the same transaction, for at least one full deployment cycle (REQ-X-06,
   NFR-45).
2. Migrate consumers to the new version. Each consumer moves independently; there is no
   coordinated cutover, because a coordinated cutover is a downtime window and INT-04 §20
   rules those out.
3. Stop emitting the old version only after every consumer has moved and one further
   deployment cycle has passed.

**Why the parallel period is not optional.** INT-04 §20 states the operational reality in the
interviewee's terms: deployment is rolling, and for a few minutes both releases are running.
An event schema is a migration like any other, and REQ-X-06 covers it for exactly that reason.

**Enum widening is the trap this rule exists to catch.** Adding `archived` to
`productionState` looks additive and is not: a consumer that handles three values exhaustively
will meet a fourth and fail. Widening an enum is a new major version.

---

## 9. Index — schema to requirement

| Event | Version | Requirements it serves |
|---|---|---|
| `dataset.production-state-changed` | v1 | REQ-A-03, REQ-A-07, REQ-B-03 |
| `official-figure.promoted` | v1 | REQ-A-16, REQ-B-11 |
| `corpus-document.upserted` | v1 | REQ-A-08, REQ-A-09, REQ-X-03 |
| `governed-asset.hiding-changed` | v1 | REQ-A-10, REQ-A-11, REQ-B-17, REQ-X-04 |
| `audit.record-captured` | v1 | REQ-B-14, REQ-B-15, REQ-X-01 |
| all five | v1 | REQ-X-06, NFR-27, NFR-45 |
