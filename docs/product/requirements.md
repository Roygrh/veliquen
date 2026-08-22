# Requirements and Traceability — F0-3

> **Closure rule, forwards.** Every requirement traces backwards to a specific interview
> turn and forwards to an endpoint and the name of the test that verifies it. A requirement
> missing either end does not enter this matrix. Test names are commitments: the test file
> that ships must carry that name.
>
> **Closure rule, backwards.** Every endpoint in §5 is the forward trace of at least one
> requirement. An endpoint no requirement asks for is removed, not retained for symmetry.
>
> **Origin exception.** A requirement with no interview origin is permitted, but must be
> labelled `[engineering]` in its Source column with the reasoning stated. Silence is not
> allowed: an engineering-originated requirement dressed in a plausible-looking turn
> citation is the failure this rule exists to prevent.
>
> Sources: `interviews/int-01..int-04`, `scenario.md`, `source-systems.md`.

---

## 1. Conflict resolutions

Six conflicts surfaced in elicitation. Their resolutions are recorded here because several
requirements below only make sense in light of them.

| ID | Conflict | Parties | Resolution | Requirements affected |
|---|---|---|---|---|
| C-01 | Discoverability vs. classification | Risk analyst vs. Compliance | Metadata visible by default for `internal` and `confidential`; content gated. `restricted` is metadata-visible unless the document is marked fully hidden, **per document, by a senior approver who is not the asset owner** (INT-01 §24), with a recorded reason. Hidden assets appear on a compliance-reviewable exceptions register. | REQ-A-10, REQ-X-03, REQ-X-04, REQ-B-17 |
| C-02 | Read-model freshness vs. eventual consistency | Risk analyst vs. architecture | **OPEN — see §1.1.** A latency budget was proposed and rejected as a resolution. Both positions stand. | REQ-A-16, NFR-25, NFR-26 |
| C-03 | Total retention vs. storage cost | Compliance vs. Platform | Retain 100% of events for 7 years; sampling rejected. Aged events may leave the hot query path and answer slowly, provided integrity verification still holds. | REQ-B-14, REQ-B-15, NFR-28, NFR-31 |
| C-04 | Export immutability vs. storage cost | Auditor vs. Platform | The **manifest** is immutable and permanent (kilobytes). The **payload** expires after 14 days by default and is regenerated on demand from the pinned snapshot, verified against the manifest hash before being served. | REQ-A-12, REQ-A-13, REQ-A-14 |
| C-05 | Regeneration vs. re-derivation | Auditor vs. architecture | Regeneration replays from the pinned data snapshot and engine version. Re-deriving against current data is prohibited. Hash mismatch refuses service and raises an incident. | REQ-A-14, REQ-B-09 |
| C-06 | Availability target vs. load shedding | Platform vs. architecture | Deliberate rejection under saturation is a requirement, not a fallback. Shed responses are excluded from the availability error budget when they carry a retry hint and are served within the shed latency budget. | REQ-X-05, NFR-38 (budget exclusion), NFR-39 (shed latency), NFR-36/37 (the budget itself) |


### 1.1 Open decisions

#### OD-01 — read-model freshness on promotion

Five of the six conflicts closed inside elicitation because a stakeholder gave ground and
said so. This one did not, and it is recorded as open rather than papered over.

**The question.** When a run is promoted to official figure in Service B, must Service A's
catalog and search reflect it on the promoting user's next read, unconditionally?

**Position A — business (INT-01 §26).** Yes. Priya states the consequence of a miss: she
assumes the promotion failed and repeats it. Repeating the promotion of an official figure
is a governance event, not an inconvenience — it produces a second approval record for the
same figure and an examiner will ask why.

**Position B — architecture.** No. Service A's read model is fed from Service B's outbox
and is eventually consistent by construction. A synchronous write-through on promotion
couples the two services on the write path and reintroduces the distributed transaction the
service split exists to avoid. It also makes B's promotion endpoint fail when A is down,
which inverts the dependency direction the whole design depends on.

**Why the latency budget does not settle it.** NFR-25 sets p95 < 5 s, p99 < 15 s and a 60 s
ceiling. A budget describes the ordinary case. Priya's failure mode lives in the tail, and
in the case a budget says nothing about at all: the projection failing or falling behind
indefinitely. A p99 that is met 99% of the time still leaves the promoting user — the person
most likely to look immediately — seeing a stale catalog several times a quarter.

**What a resolution must satisfy.** Any option carried into the ADR has to answer all four:

1. The promoting user's next read reflects the promotion, or is told plainly that it does
   not yet — silence is the failure mode, not staleness.
2. Service B's promotion endpoint does not fail when Service A is unavailable.
3. No distributed transaction across the two services.
4. The mechanism is observable: an operator can see current lag and whether the projection
   is healthy, per NFR-25 and INT-04 §2.

**Options on the table, none chosen.** Synchronous write-through on the promotion path only;
read-your-writes via a version token returned by B and presented by the client on subsequent
reads; A redirecting reads of a specific promoted resource to B until the projection catches
up; accepting the lag and surfacing staleness explicitly in the response.

**Owed to.** An emergent ADR in Phase 0 block 3. Until it is decided, REQ-A-16, NFR-25 and
NFR-26 are provisional: the numbers stand as a ceiling, but the mechanism that meets them
is undecided.

#### OD-02 — aggregate boundary for governance requests

**The question.** Are an access grant and an asset-hiding decision one aggregate with a
type discriminator, or two aggregates behind one endpoint?

**Why it is open.** §5.2 unifies the *endpoint* because the control is identical: a
request, an approver who is not the requester, a recorded reason, an audit event. That
argument is about the control surface and says nothing about the model behind it. The two
diverge where it matters for an aggregate boundary — in lifecycle. An access grant is
time-boxed, expires automatically at 30 days and can be extended by a further approved
action (REQ-B-16, NFR-35). A hiding decision has no expiry, is revoked rather than lapsing,
and is reviewed on a compliance cycle rather than a clock (REQ-B-17, REQ-X-04). An aggregate
whose invariants include "expires" and whose instances sometimes never expire is a smell.

**What must remain true either way.** The unified endpoint stays. The four-eyes rule is
enforced in exactly one place regardless of how many aggregates sit behind it — that is the
property the unification was for, and splitting the model must not split it.

**Owed to.** F0-5, Phase 0 block 2. This entry is an input to that deliverable.

**RESOLVED in Phase 0 block 2.** Three aggregates: `GovernanceRequest` as the single control
aggregate that owns approval, plus two outcome aggregates, `AccessGrant` and `HidingDecision`,
neither of which contains approval logic. The unified endpoint stands and the four-eyes rule
lives in exactly one place. Full reasoning in `../architecture/aggregates.md` §5.0.

#### OD-03 — which operation approves a dataset version

**Raised in Phase 0 block 2.**

**The question.** Which operation moves a dataset version into the `approved` state, and who
performs it?

**Why it is open.** INT-01 §8 requires the lifecycle state to be visible and names `approved`
as one of the four. REQ-A-02 and REQ-A-03 expose it. None of the 29 endpoints in §5 sets it:
A-01 registers a dataset, A-04 creates a version, A-06 checks compatibility, and the three
production states — `loaded`, `validated`, `superseded` — arrive from Service B by event.
`approved` arrives from nowhere. No interview turn states who approves a dataset version;
the two approval controls that *are* stated cover run promotion (INT-02 §22) and access
grants (INT-02 §20), neither of which is this.

**What any resolution must satisfy.** Any option carried into block 3 has to answer all three:

1. Approval is an explicit operation with a named actor and a recorded timestamp. It is not a
   side effect of a successful load or of a validation passing.
2. It cannot be self-approval, consistent with the other three controls in the platform
   (INT-02 §20, §22).
3. It produces an audit event, like every other governed action (REQ-B-14).

**Owed to.** Phase 0 block 3. Until it is decided, REQ-A-02 and REQ-A-03 are provisional in
the part that concerns the `approved` state, and the `Dataset` aggregate is marked provisional
in `../architecture/aggregates.md` §1.1.

#### OD-04 — which service ingests the document corpus

**Raised in Phase 0 block 2. OPEN, carried to Phase 0 block 3.**

**The question.** Which service ingests the document corpus, S-19 to S-23 of
`source-systems.md`?

**Why it was open.** Service A serves search over the corpus (REQ-A-08, REQ-A-09, REQ-A-10)
and no requirement says where the documents come from. Both readings were available: Service A
ingesting what it serves, or Service B ingesting everything and publishing to Service A.

**Design decision already taken.** Service B ingests all 23 source systems, documents included. The
`CorpusDocument` aggregate lives in the Ingestion context of Service B. Documents follow the
continuous-stream profile of `source-systems.md` §2.2 — no staging batch, idempotent
consumption, incremental indexing. Service B publishes events; Service A projects them into
its search index, which is a read model and not a bounded context.

The alternative was rejected because it would give Service A a write side for one class of
governed asset and not the other, splitting classification and hiding enforcement (REQ-X-03,
REQ-B-17) across both services for no gain.

**On the absence of an endpoint.** Continuous ingestion arrives through a queue or an API
adapter, not through one of the 29 HTTP endpoints in §5. No endpoint is missing and the
inventory in §5 is unaffected.

**Why this decision does not close OD-04.** A traceability gap is not closed by deciding the
design. It closes when the requirement exists. No `REQ-` identifier covers document intake:
REQ-A-08 and REQ-A-10 presuppose an ingested corpus and NFR-23 sizes it, but no requirement
asks for the intake itself. The requirement is missing, not the design. It was not added in
block 2, because adding a requirement with no elicitation trace is the failure the closure
rules at the top of this file exist to prevent.

Marking this decision closed would mean nobody opens it again in block 3, and the gap would
survive into implementation as a capability the platform has and no test verifies.

**What closes OD-04.** A `REQ-` identifier covering document intake, carrying a backward trace
to a numbered interview turn — or an `[engineering]` origin label with its reasoning stated,
per the origin exception at the top of this file — and a named verifying test, entered in §3
as a Service B requirement. The design decision above stands and is not re-litigated; block 3
inherits it and has only to write the missing requirement.

**Owed to.** Phase 0 block 3.

#### OD-05 — transactional audit across the service boundary

**Raised in Phase 0 block 2, OPEN, carried to Phase 0 block 3.**

**The question.** REQ-B-14 states that an audit event is written "in the same transaction as
the action it records". When Service A serves the action and Service B owns the chain, what
does "the same transaction" mean?

**Why it is open.** The mechanism recorded in `../architecture/service-contract.md` §4
satisfies the requirement *locally in each service*: each writes its own audit record in its
own local transaction, atomically with the action, and propagation to the chain is by outbox,
at least once, idempotently consumed (NFR-27). It does not satisfy the requirement *across the
boundary*, where visibility in the AuditChain is eventual and lags by the propagation delay.

The gap is in the wording, not in the design. "The same transaction" is stricter than any
implementable design that does not put a distributed transaction across the two services —
which is the thing the service split exists to avoid, and which INT-02 §24's fail-closed
posture does not ask for. The requirement was not rewritten here: amending a block 1
requirement without an elicitation trace is prohibited by the closure rules at the top of this
file, and no interview turn addresses the boundary case.

**What must remain true either way.** The property the control actually needs is unchanged and
already holds under the recorded mechanism:

1. Every access produces exactly one record. No sampling (INT-02 §16).
2. No access can occur without one. The record is written atomically with the action that
   discloses the data, so an action that is visible has a record.
3. The record is tamper-evident once it reaches the chain (INT-02 §6, REQ-B-15).
4. Every record carries the time of occurrence, so arrival order in the chain does not
   misrepresent when the access happened.
5. No distributed transaction crosses the service boundary.

**What a resolution looks like.** Either a restatement of REQ-B-14 that says what the control
needs rather than what a single-database implementation would do, carrying a trace to a turn
or a declared `[engineering]` origin; or a mechanism that meets the literal wording without
violating point 5. The first is the likelier answer and is still a decision, not an edit.

**Owed to.** Phase 0 block 3.

---

## 2. Requirement matrix — Service A (Veliquen Discovery)

| ID | Requirement | Source | Endpoint | Verifying test | Pri |
|---|---|---|---|---|---|
| REQ-A-01 | A data asset can be registered with owner, business line, sensitivity classification and declared schema | INT-01 §8 (F04) | `POST /api/v1/datasets` | `DatasetRegistrationSpec` | Must |
| REQ-A-02 | A dataset exposes its current approved version distinctly from later unapproved versions. **Approving operation provisional — see OD-03** | INT-01 §8 (F04) | `GET /api/v1/datasets/{id}` | `ApprovedVersionResolutionSpec` | Must |
| REQ-A-03 | A dataset exposes an explicit lifecycle state: `loaded`, `validated`, `approved`, `superseded`. **`approved` provisional — see OD-03** | INT-01 §8 (F05) | `GET /api/v1/datasets/{id}` | `DatasetLifecycleStateSpec` | Must |
| REQ-A-04 | Datasets are listable with filters and cursor pagination whose cost does not grow with page depth | INT-01 §4; INT-04 §6 | `GET /api/v1/datasets` | `DatasetKeysetPaginationSpec` | Must |
| REQ-A-05 | A new dataset version declares its schema and is classified as backward-compatible or breaking against the prior version | INT-01 §8 (F04) | `POST /api/v1/datasets/{id}/versions` | `SchemaCompatibilityClassificationSpec` | Must |
| REQ-A-06 | A proposed schema can be checked for compatibility before the version is created | INT-01 §8 | `POST /api/v1/datasets/{id}/versions/{v}/compatibility` | `CompatibilityPreflightSpec` | Should |
| REQ-A-07 | Lineage is queryable upstream (origin of a figure) and downstream (impact of a change) to a bounded depth | INT-01 §8, §10, §30 (F06, F07, F19) | `GET /api/v1/datasets/{id}/lineage` | `LineageTraversalSpec` | Must |
| REQ-A-08 | Faceted keyword search over the document corpus and catalog, with facets for year, legal entity, document type and submitted-vs-draft | INT-01 §14 (F10) | `GET /api/v1/search` | `FacetedSearchSpec` | Must |
| REQ-A-09 | Semantic and hybrid retrieval modes, selectable per query, with snippet highlighting | INT-01 §12, §14 (F09) | `POST /api/v1/search/semantic` | `HybridRetrievalModeSpec` | Must |
| REQ-A-10 | Search results include metadata for documents the caller may not read, excluding those explicitly marked hidden; hidden documents are absent, not redacted | INT-01 §22, §24; INT-02 §10 (C-01) | `GET /api/v1/search`, `GET /api/v1/search/facets` | `ClassifiedVisibilitySpec` | Must |
| REQ-A-11 | Facet counts are retrievable independently of result pages | INT-01 §14 | `GET /api/v1/search/facets` | `FacetCountConsistencySpec` | Should |
| REQ-A-12 | An export can be requested, is idempotent under `Idempotency-Key`, and produces an immutable manifest listing every file, its hash, the run id, the data snapshot id, the engine version, the approver and the timestamp | INT-03 §12 (F10); C-04 | `POST /api/v1/exports`, `GET /api/v1/exports/{id}/manifest` | `ExportManifestImmutabilitySpec` | Must |
| REQ-A-13 | Export payload downloads support HTTP range requests and resumption, and stream with memory independent of payload size | INT-01 §20; INT-03 §8 (F07) | `GET /api/v1/exports/{id}/content` | `RangeResumeDownloadSpec`, `BoundedMemoryDownloadSpec` | Must |
| REQ-A-14 | An expired export payload is regenerated by replaying the pinned snapshot and engine version, verified against the manifest hash before being served; a mismatch refuses service and raises an incident | INT-03 §14, §16 (F11–F13); C-04, C-05 | `GET /api/v1/exports/{id}/content` | `RegenerationEquivalenceSpec`, `ManifestHashMismatchRefusalSpec` | Must |
| REQ-A-15 | Export status is observable, including `pending`, `available`, `expired`, `regenerating`, `failed` | INT-01 §18; INT-04 §14 | `GET /api/v1/exports/{id}` | `ExportLifecycleStateSpec` | Must |
| REQ-A-16 | A run promoted to official figure in Service B is visible in the catalog and in search within the projection lag budget. **Mechanism provisional — see OD-01** | INT-01 §26 (F17); C-02 | `GET /api/v1/datasets/{id}`, `GET /api/v1/search` | `PromotionProjectionLagSpec` | Must |
| REQ-A-17 | Every catalog read response carries an `ETag`; conditional requests with `If-None-Match` return `304` | `[engineering]` — no interview origin. Cuts repeated-read cost at the 90-concurrent load of NFR-21, and supplies the precondition token that makes concurrent version creation (REQ-A-05) safe | `GET /api/v1/datasets/{id}` | `ConditionalGetSpec` | Should |
| REQ-A-18 | Before serving a restricted asset or producing an export, Service A obtains an authorization decision from Service B and denies when that decision is unavailable | INT-02 §24 (F16) | all restricted-asset routes | `FailClosedAuthorizationSpec` | Must |
| REQ-A-19 | A specific dataset version is retrievable by its identifier and returns the schema, lifecycle state and provenance as they stood at that version; superseded versions remain retrievable for the retention period | INT-03 §24 (F18), §10 (F08) | `GET /api/v1/datasets/{id}/versions/{v}` | `HistoricalVersionRetrievalSpec` | Must |

## 3. Requirement matrix — Service B (Veliquen Control)

| ID | Requirement | Source | Endpoint | Verifying test | Pri |
|---|---|---|---|---|---|
| REQ-B-01 | A batch is opened against a declared source system and target dataset version, entering a staging area isolated from queryable data | INT-04 §8 (F08) | `POST /api/v1/batches` | `BatchStagingIsolationSpec` | Must |
| REQ-B-02 | Records are streamed into a staging batch with bounded memory and applied backpressure | INT-04 §4 (F03) | `POST /api/v1/batches/{id}/records` | `BatchIngestBackpressureSpec` | Must |
| REQ-B-03 | Commit is atomic: the batch becomes wholly visible or leaves no trace | INT-04 §8 (F08) | `POST /api/v1/batches/{id}/commit` | `AtomicBatchCommitSpec` | Must |
| REQ-B-04 | A batch can be aborted, releasing staged data with no partial visibility | INT-04 §8 | `POST /api/v1/batches/{id}/abort` | `BatchAbortSpec` | Must |
| REQ-B-05 | Validation failures are reported per rule with affected row counts and sample keys, never as a stack trace | INT-04 §8 (F09) | `GET /api/v1/batches/{id}` | `ValidationFindingReportSpec` | Must |
| REQ-B-06 | Concurrent batches from different source systems are isolated; a slow batch does not delay others. Isolation must hold for the overlap case documented in `source-systems.md` §2.1 | INT-04 §4 (F02, F04) | `POST /api/v1/batches/{id}/records` | `SourceSystemBulkheadSpec` | Must |
| REQ-B-07 | A calculation run is started against a pinned data snapshot, is idempotent under `Idempotency-Key`, and records engine version, parameters and environment at start | INT-03 §2, §6 (F01, F04) | `POST /api/v1/runs` | `RunProvenanceCaptureSpec` | Must |
| REQ-B-08 | Run state transitions are explicit and enforced; illegal transitions are rejected | INT-03 §2; INT-04 §2 | `GET /api/v1/runs/{id}` | `RunStateMachineSpec` | Must |
| REQ-B-09 | A run is reproducible: replaying it from its recorded snapshot, engine version and parameters yields a byte-identical result artifact | INT-03 §14 (F11); C-05 | `GET /api/v1/runs/{id}` | `RunReplayDeterminismSpec` | Must |
| REQ-B-10 | A run can be cancelled, releasing resources without leaving partial results visible | INT-04 §8 | `POST /api/v1/runs/{id}/cancel` | `RunCancellationSafetySpec` | Must |
| REQ-B-11 | A run is promoted to official figure only by a subject who is not its executor, with recorded approver, basis and timestamp | INT-02 §22 (F15) | `POST /api/v1/runs/{id}/promotion` | `PromotionSegregationOfDutiesSpec` | Must |
| REQ-B-12 | Run and batch state changes are observable as a live stream with applied backpressure | INT-04 §2 (F01) | `GET /api/v1/runs/{id}/events` | `RunEventStreamSpec` | Should |
| REQ-B-13 | An authorization decision is issued for a subject, action and resource, combining role and attribute rules against a versioned policy | INT-02 §8, §20 (F05, F14) | `POST /api/v1/authorization/decisions` | `PolicyDecisionSpec` | Must |
| REQ-B-14 | Every access to regulated information is recorded as an audit event, unsampled, in the same transaction as the action it records. **Cross-boundary wording provisional — see OD-05** | INT-02 §2, §12, §16 (F01, F08, F11); C-03 | all governed routes | `AuditWriteTransactionalitySpec` | Must |
| REQ-B-15 | Audit events form a hash chain; the chain is verifiable over a range and exportable for offline verification | INT-02 §6, §28 (F04, F18); INT-03 §20 (F15, F16) | `GET /api/v1/audit/events` | `AuditChainVerificationSpec` | Must |
| REQ-B-16 | Access grants are time-boxed with a 30-day default, expire automatically, and require four-eyes approval by a subject who is neither the requester nor able to self-grant | INT-02 §18, §20 (F12–F14) | `POST /api/v1/governance-requests`, `POST /api/v1/governance-requests/{id}/approval` | `TimeBoxedGrantExpirySpec`, `FourEyesApprovalSpec` | Must |
| REQ-B-17 | Marking a governed asset fully hidden is a governance request requiring approval by a senior approver who is neither the requester nor the asset owner; the approval records approver, reason and timestamp, and is itself an audit event | INT-01 §24 (F16); INT-02 §10 (F06, F07) | `POST /api/v1/governance-requests`, `POST /api/v1/governance-requests/{id}/approval` | `AssetHidingApprovalSpec` | Must |

## 4. Cross-cutting requirements

| ID | Requirement | Source | Applies to | Verifying test | Pri |
|---|---|---|---|---|---|
| REQ-X-01 | Every request carries or is assigned a correlation identifier, present on every log line, propagated across the service boundary and visible on the distributed trace | INT-04 §26 (F19) | Both | `CorrelationPropagationSpec` | Must |
| REQ-X-02 | Health, readiness and liveness are separate endpoints with distinct semantics | INT-04 §2 (F01) | Both | `LifecycleProbeSemanticsSpec` | Must |
| REQ-X-03 | Sensitivity classification (`public`, `internal`, `confidential`, `restricted`) is a first-class attribute of every governed asset, with a per-document full-hide flag carrying a recorded reason | INT-02 §8, §10 (F05, F06); C-01 | Both | `ClassificationModelSpec` | Must |
| REQ-X-04 | The hiding-exception register is listable for compliance review, showing asset, reason, approver and date | INT-02 §10 (F07) | `GET /api/v1/governance-requests` (B) | `HiddenExceptionRegisterSpec` | Should |
| REQ-X-05 | Under saturation the service rejects immediately with `503` and `Retry-After` rather than queueing | INT-04 §18 (F14); C-06 | Both | `LoadSheddingSpec` | Must |
| REQ-X-06 | Every schema migration is backward compatible with the previous service release for at least one deployment cycle | INT-04 §20 (F15) | Both | `BackwardCompatibleMigrationSpec` | Must |
| REQ-X-07 | Graceful shutdown drains in-flight requests, including long downloads, within a configurable bounded deadline | INT-04 §22 (F17) | Both | `GracefulDrainDeadlineSpec` | Must |
| REQ-X-08 | Containers run as a non-root user; all configuration arrives from the environment; no secrets in images or history | INT-04 §20 (F16) | Both | `ContainerHardeningSpec`, `SecretScanGate` | Must |
| REQ-X-09 | No response body may materialise a full result set in memory; collection responses stream | INT-03 §8; INT-04 §4 | Both | `BoundedMemoryResponseSpec` | Must |

---

## 5. Endpoint inventory

Operational endpoints (`/health`, `/ready`, `/live`, `/metrics`, `/docs`) are excluded from
the count; they are mandated by REQ-X-02 and exist on both services.

### 5.1 Service A — Veliquen Discovery (14 product endpoints)

| # | Method and path | Capability | Requirements |
|---|---|---|---|
| A-01 | `POST /api/v1/datasets` | Catalog | REQ-A-01 |
| A-02 | `GET /api/v1/datasets` | Catalog | REQ-A-04 |
| A-03 | `GET /api/v1/datasets/{id}` | Catalog | REQ-A-02, REQ-A-03, REQ-A-16, REQ-A-17 |
| A-04 | `POST /api/v1/datasets/{id}/versions` | Catalog | REQ-A-05 |
| A-05 | `GET /api/v1/datasets/{id}/versions/{v}` | Catalog | REQ-A-19 |
| A-06 | `POST /api/v1/datasets/{id}/versions/{v}/compatibility` | Catalog | REQ-A-06 |
| A-07 | `GET /api/v1/datasets/{id}/lineage` | Catalog | REQ-A-07 |
| A-08 | `GET /api/v1/search` | Search | REQ-A-08, REQ-A-10, REQ-A-16 |
| A-09 | `POST /api/v1/search/semantic` | Search | REQ-A-09 |
| A-10 | `GET /api/v1/search/facets` | Search | REQ-A-11, REQ-A-10 |
| A-11 | `POST /api/v1/exports` | Export | REQ-A-12 |
| A-12 | `GET /api/v1/exports/{id}` | Export | REQ-A-15 |
| A-13 | `GET /api/v1/exports/{id}/content` | Export | REQ-A-13, REQ-A-14 |
| A-14 | `GET /api/v1/exports/{id}/manifest` | Export | REQ-A-12 |

### 5.2 Service B — Veliquen Control (15 product endpoints)

| # | Method and path | Capability | Requirements |
|---|---|---|---|
| B-01 | `POST /api/v1/batches` | Ingestion | REQ-B-01 |
| B-02 | `POST /api/v1/batches/{id}/records` | Ingestion | REQ-B-02, REQ-B-06 |
| B-03 | `POST /api/v1/batches/{id}/commit` | Ingestion | REQ-B-03 |
| B-04 | `POST /api/v1/batches/{id}/abort` | Ingestion | REQ-B-04 |
| B-05 | `GET /api/v1/batches/{id}` | Ingestion | REQ-B-05 |
| B-06 | `POST /api/v1/runs` | Orchestration | REQ-B-07 |
| B-07 | `GET /api/v1/runs/{id}` | Reproducibility | REQ-B-08, REQ-B-09 |
| B-08 | `POST /api/v1/runs/{id}/cancel` | Orchestration | REQ-B-10 |
| B-09 | `POST /api/v1/runs/{id}/promotion` | Reproducibility | REQ-B-11 |
| B-10 | `GET /api/v1/runs/{id}/events` | Orchestration | REQ-B-12 |
| B-11 | `POST /api/v1/authorization/decisions` | Governance | REQ-B-13 |
| B-12 | `POST /api/v1/governance-requests` | Governance | REQ-B-16, REQ-B-17 |
| B-13 | `POST /api/v1/governance-requests/{id}/approval` | Governance | REQ-B-16, REQ-B-17 |
| B-14 | `GET /api/v1/governance-requests` | Governance | REQ-X-04 |
| B-15 | `GET /api/v1/audit/events` | Governance | REQ-B-14, REQ-B-15 |

**Note on the count.** The plan sets a target of approximately 14 product endpoints per
service. Service A is at 14, Service B at 15. All fifteen of Service B's endpoints are
control endpoints; none serves navigation.

Two changes were made to close the reverse trace. They are independent of each other and
each stands on its own reasoning:

- `GET /api/v1/runs` was **removed**. It served navigation and no requirement asked for it.
  If a stakeholder later states a need to list runs, it returns with a trace.
- `POST /api/v1/access-requests` was **generalised to `/governance-requests`**, and a
  listing endpoint added. Access grants (REQ-B-16) and asset-hiding decisions (REQ-B-17)
  are the same control: a request, an approver who is not the requester, a recorded reason,
  an audit event. Two approval machines would be two places for the four-eyes rule to
  drift. The listing endpoint serves the compliance exception register (REQ-X-04), which
  previously had no forward trace at all.

  **This unifies the endpoint, not the model.** Whether an access grant and a hiding
  decision are one aggregate or two is undecided and belongs to F0-5. Their lifecycles
  differ — a grant expires after 30 days (REQ-B-16, NFR-35), a hiding decision does not
  expire (REQ-B-17). Recorded as open decision OD-02.

Each of B-11 through B-15 carries a requirement traceable to a regulatory control, so no
endpoint can be removed from that group without dropping a control.

---

## 6. Register of rejected and deferred requirements

Recorded so that a reviewer can see what was considered and why it is absent.

| ID | Item | Decision | Reason | Constraint it leaves behind |
|---|---|---|---|---|
| INT-01-D01 | Natural-language question answering over the document corpus | Rejected for this platform | The requester herself will not accept a generated summary as the basis for a regulated figure (INT-01 §28) | None. Hybrid retrieval is delivered instead |
| INT-02-D01 | One-in-ten sampling of access read events | Rejected | A sampled control is not a control (INT-02 §16); proposer withdrew (INT-04 §12) | Cost must be solved through storage layout, not through discarding events |
| INT-02-D02 | Per-legal-entity cryptographic separation (multi-tenancy) | Deferred | Not requested for this version (INT-02 §26) | The data model must not foreclose entity-scoped partitioning. Recorded in an ADR |
| INT-03-D01 | External timestamp authority anchoring of the audit hash chain | Deferred | Internally verifiable chain is sufficient for a first implementation (INT-03 §22) | The chain design must leave an extension seam for anchoring |
| INT-04-D01 | Automatic cold-tier storage with transparent rehydration | Deferred | Payload expiry plus verified regeneration delivers most of the benefit (INT-04 §24) | The object storage port must make adding a tier additive |

---

## 7. Coverage check

| Check | Result |
|---|---|
| Requirements in the matrix | 45 |
| Requirements with a backward trace to a numbered interview turn | 44 of 45 |
| Requirements originated by engineering and labelled as such | 1 of 45 — REQ-A-17 |
| Requirements with a forward trace to an endpoint or explicit cross-cutting scope | 45 of 45 |
| Requirements with a named verifying test | 45 of 45 |
| **Endpoints in the inventory that are the forward trace of at least one requirement** | **29 of 29** |
| Interview findings (74) traced to a requirement, an NFR or a register entry | 71 of 74 |
| Findings represented as narrative context only, no requirement depends on them | 2 — INT-02-F02, INT-02-F03 (`scenario.md` §3.1) |
| Findings with no forward representation anywhere | 1 — INT-01-F02 (OCPS filing deadline; context number, no dependent requirement) |
| Conflicts with a recorded resolution | 5 of 6 |
| Conflicts recorded as open, with both positions and a resolution test | 1 of 6 — OD-01, §1.1 |
| Open decisions carried out of block 1 | 2 — OD-01 (owed to block 3), OD-02 (owed to F0-5) |
| **Items marked provisional pending OD-01** | **3 — REQ-A-16 (1 requirement), NFR-25 and NFR-26 (2 NFRs)** |
| Firm requirements | 44 of 45 |
