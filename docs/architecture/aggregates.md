# Aggregates and Invariants — F0-5

> **Deliverable:** F0-5, Phase 0 block 2, sub-step 2a.
> **Companion files:** `context-map.md`, `state-machines.md` (diagram 8),
> `aggregate-model.md` (diagram 9), `../product/ubiquitous-language.md`.
>
> **Question this file answers:** what is the smallest thing that must be consistent at
> once, and what exactly must be true of it.
>
> **Rule applied throughout.** Every invariant traces to a `REQ-`, `NFR-` or `C-` identifier
> that already exists in `../product/requirements.md` or `../product/nfrs.md`. An invariant
> with no trace is a preference, and preferences do not go in this file.
>
> **Cross-context references are by identifier only.** No aggregate holds a reference to an
> instance of another aggregate. This is why the identifier columns below say "identifier"
> and not "the Snapshot".

---

## 0. Inventory

| Context | Aggregate root | Mutability | Internal entities and values |
|---|---|---|---|
| Catalog | Dataset | mutable, with versioned parts | DatasetVersion (entity) |
| Export | Export | mutable | ExportManifest (immutable value, written once) |
| Ingestion | StagingBatch | mutable | — |
| Ingestion | Snapshot | immutable | — |
| Ingestion | CorpusDocument | mutable | — |
| Calculation | Run | mutable | — |
| Calculation | OfficialFigure | immutable | — |
| Governance | GovernanceRequest | mutable until approved, then frozen | — |
| Governance | AccessGrant | mutable | — |
| Governance | HidingDecision | mutable | — |
| Governance | AuditChain | append-only | AuditEvent (immutable entity) |
| **Total** | **11 aggregate roots** | — | **3 internal parts** |

**On the count.** Eleven aggregate roots, each with declared invariants below. DatasetVersion,
ExportManifest and AuditEvent are named in the ubiquitous language and drawn in diagram 9,
but they are not roots: none of them can be loaded, changed or transacted on independently of
the root that contains it.

**PolicyVersion was an aggregate root in sub-step 2a and is not one now.** It is immutable
reference data held inside the Governance context and cited by identifier. The verdict and its
reasoning are in §5.4.

### 0.1 What counts as an invariant here

An aggregate invariant is a statement that **can never be false in any persisted state of that
aggregate**, and that the aggregate checks itself, at every write, using only data inside its
own boundary. Nothing else is an invariant, however important it is.

The first pass of this file declared 90 rules and called all 90 invariants. Applying the test
above, one by one, **41 are invariants and 49 are not**. The 49 were not deleted. Each stays
under the aggregate it was written for, in a `Reclassified` subsection, with its text and its
traces unchanged and a prefix naming what it actually is.

Sub-step 2b moved one further row. INV-PV-02 became `REF-PV-02` when PolicyVersion was
demoted from aggregate to reference data (§5.4), leaving **40 invariants**.

| Prefix | Class | Count | Enforced by |
|---|---|---|---|
| `INV-` | invariant | 40 | the aggregate, at every write, from its own data |
| `APP-` | application rule | 18 | a service or use case; may need data from outside the boundary |
| `XAG-` | cross-aggregate or cross-context rule | 22 | a use case that must load another aggregate to evaluate it |
| `NFT-` | non-functional target | 8 | measured, not checked. The number lives in `../product/nfrs.md` |
| `REF-` | property of reference data | 1 | the publishing process, outside this platform's write surface |
| `DSN-` | design constraint | 1 | satisfied at design time, not at any write |
| **Total** | — | **90** | — |

**No row was an input validation.** That class is defined and stayed empty, and the reason is
worth recording: every one of the 90 was written against a `REQ-`, `NFR-` or `C-` trace rather
than against a request shape, so none of them was ever describing a malformed payload.

**Reclassification is not demotion.** A rule that moves to `APP-` or `XAG-` is still binding,
still traced and still verified by the same named test. What changes is the answer to "who
checks this", which is a question the first pass did not ask.

---

## 1. Catalog

### 1.1 Dataset — root

**Provisional pending OD-03.** The `approved` lifecycle state is exposed by REQ-A-02 and
REQ-A-03, and no operation in `../product/requirements.md` §5 sets it. Invariant INV-DS-05
below states the shape the eventual answer must respect; it does not state who performs the
transition, because nobody has said.

| Field | Value |
|---|---|
| Identity | Dataset identifier, assigned at registration, never reused |
| Contains | DatasetVersion entities, ordered, each with a declared schema |
| Consistency boundary | One dataset and all of its versions |
| References held | Snapshot identifier and Run identifier, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-DS-01 | A dataset carries an owner, a business line, a sensitivity classification and a declared schema from registration onwards; none of the four may be absent | REQ-A-01, REQ-X-03 |
| INV-DS-02 | Sensitivity classification is exactly one of `public`, `internal`, `confidential`, `restricted` | REQ-X-03, C-01 |
| INV-DS-03 | A new DatasetVersion declares its schema and is classified backward-compatible or breaking against its immediate predecessor; the classification is recorded when the version is created and is never recomputed afterwards | REQ-A-05, REQ-A-06 |
| INV-DS-04 | A superseded DatasetVersion stays retrievable for the retention period and is never rewritten; retrieval returns the schema, lifecycle state and provenance as they stood at that version | REQ-A-19, NFR-30 |
| INV-DS-05 | At most one DatasetVersion is the current approved version at any instant | REQ-A-02 |

#### Reclassified — rules of Dataset that are not invariants of Dataset

Five, moved out of the table above by the block 2 invariant audit. Text and traces are
unchanged; only the identifier prefix changes. They are still binding rules; they are enforced
somewhere other than inside the aggregate boundary.

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-DS-06 | XAG-DS-06 | cross-context rule — Ingestion | Production state — `loaded`, `validated`, `superseded` — is set only by an event from the Ingestion context. The aggregate has no operation that transitions it | REQ-A-03, NFR-27 |
| INV-DS-07 | APP-DS-07 | application rule | Lineage traversal is bounded to depth 5 in both directions | REQ-A-07, NFR-06 |
| INV-DS-08 | APP-DS-08 | application rule | Every read of the aggregate carries an `ETag` derived from its current state, and a version is created only against a matching precondition token | REQ-A-17, REQ-A-05 |
| INV-DS-09 | XAG-DS-09 | cross-context rule — Governance | A restricted dataset is served only after an authorization decision from Governance; when no decision can be obtained, the answer is deny | REQ-A-18, NFR-41 |
| INV-DS-10 | XAG-DS-10 | cross-context rule — Governance | A dataset covered by an active HidingDecision is absent from results, not redacted | REQ-A-10, C-01 |

**Why DatasetVersion is not its own aggregate.** INV-DS-05 is a rule about the *set* of
versions, not about any one of them. Enforcing "at most one approved" across sibling
aggregates would need a transaction spanning them, which is the definition of a mis-drawn
boundary.

**Ownership split.** Descriptive state belongs here; production state belongs to Ingestion.
The full statement is `context-map.md` §4.

---

## 2. Export

### 2.1 Export — root

| Field | Value |
|---|---|
| Identity | Export identifier, derived once per requesting subject and `Idempotency-Key` |
| Contains | Exactly one ExportManifest, an immutable value written at creation |
| Consistency boundary | One export and its manifest |
| References held | Run identifier, Snapshot identifier, engine version, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-EX-02 | Exactly one ExportManifest is written, at creation, and never afterwards. There is no operation that amends a manifest | REQ-A-12, NFR-33, C-04 |
| INV-EX-03 | The manifest carries the file inventory, a hash per file, the run identifier, the data snapshot identifier, the engine version, the approver and the timestamp. None of the seven may be absent | REQ-A-12, C-04 |
| INV-EX-04 | The manifest outlives the payload. Payload expiry never removes, truncates or alters it | NFR-32, NFR-33, C-04 |
| INV-EX-07 | An export is in exactly one of `pending`, `available`, `expired`, `regenerating`, `failed` | REQ-A-15 |

#### Reclassified — rules of Export that are not invariants of Export

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-EX-01 | APP-EX-01 | application rule | An export is created at most once per requesting subject and `Idempotency-Key`; a repeated request returns the existing export rather than creating a second one | REQ-A-12 |
| INV-EX-05 | XAG-EX-05 | cross-context rule — Ingestion, Calculation | Regeneration replays the pinned snapshot and engine version recorded in the manifest. Re-deriving against current data is prohibited | REQ-A-14, C-05 |
| INV-EX-06 | APP-EX-06 | application rule | A regenerated payload is served only after its hash matches the manifest. A mismatch refuses service and raises an incident; it is never served with a warning | REQ-A-14, C-05 |
| INV-EX-08 | NFT-EX-08 | non-functional target | Payload bytes are never held in full in process memory, on production or on download | REQ-A-13, NFR-15 |
| INV-EX-09 | XAG-EX-09 | cross-context rule — Governance | An export is produced and served only after an authorization decision from Governance; when no decision can be obtained, the answer is deny | REQ-A-18, NFR-41 |

### 2.2 Export lifecycle, in prose

Diagram 8 is scoped to StagingBatch and Run. The export lifecycle of REQ-A-15 is recorded
here instead, because it is a storage lifecycle rather than a work lifecycle: the transitions
are driven by a clock and by demand, not by an operator advancing a job.

An export is `pending` while its payload is being produced against the pinned snapshot. It
becomes `available` when the payload exists and its hashes match the manifest written at
creation. It becomes `expired` when the payload lifetime elapses — 14 days by default,
extendable per export (NFR-32). An expired export is not a dead export: a request for its
content moves it to `regenerating`, and back to `available` on a verified replay. It becomes
`failed` if production or regeneration cannot complete.

Two properties distinguish this from the two machines in diagram 8. First, `expired` is not
terminal and the cycle `available` to `expired` to `regenerating` to `available` may repeat
without limit, because C-04 makes the payload disposable and the manifest permanent. Second,
the only irreversible act in the whole lifecycle happened before any of these states: writing
the manifest. Everything after it is recoverable, which is precisely the trade C-04 makes.

---

## 3. Ingestion

### 3.1 StagingBatch — root

| Field | Value |
|---|---|
| Identity | Batch identifier |
| Contains | Staged records, validation findings |
| Consistency boundary | One batch |
| References held | Source system identifier, dataset version identifier, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-SB-01 | A batch is opened against exactly one declared source system and exactly one target dataset version | REQ-B-01 |
| INV-SB-02 | Staged records are invisible on every query path until commit. There is no state in which a batch is partially visible | REQ-B-01, REQ-B-03 |
| INV-SB-03 | Commit is atomic: the batch becomes wholly visible or leaves no trace | REQ-B-03 |
| INV-SB-04 | Records are accepted only while the batch is `open` or `staging`. A record offered in any other state is rejected, not buffered | REQ-B-01, REQ-B-02 |
| INV-SB-05 | Abort releases staged data with no partial visibility | REQ-B-04 |
| INV-SB-06 | A batch in a terminal state never transitions again. Commit is irreversible | REQ-B-03, REQ-B-04 |
| INV-SB-07 | A validation failure is recorded per rule, with affected row counts and sample keys, never as a stack trace | REQ-B-05 |

#### Reclassified — rules of StagingBatch that are not invariants of StagingBatch

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-SB-08 | NFT-SB-08 | non-functional target | Process memory during staging is independent of batch size, and backpressure is applied to the writer | REQ-B-02, NFR-18 |
| INV-SB-09 | NFT-SB-09 | non-functional target | A batch is isolated from concurrent batches of other source systems; a slow batch does not delay them | REQ-B-06, NFR-11 |
| INV-SB-10 | APP-SB-10 | application rule | A batch that has not committed when its close window elapses ends `aborted` with reason `window-expired`. There is no separate expired state | REQ-B-04, NFR-09, NFR-10 |

APP-SB-10 is time-triggered: the aggregate cannot transition itself when a clock elapses. A
scheduled sweep performs the abort, which is why this is an application rule and not an
invariant. Diagram 8 §1.3 draws the transition; nothing there changes.

### 3.2 Snapshot — root, immutable

| Field | Value |
|---|---|
| Identity | Snapshot identifier — the identifier INT-03 §24 requires |
| Contains | The identity of the committed data it pins |
| Consistency boundary | One snapshot |
| References held | Committed batch identifiers, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-SN-01 | A snapshot identifier resolves to exactly one immutable set of committed data. It never resolves to a range, a description or a date | REQ-B-09, REQ-A-19 |

#### Reclassified — rules of Snapshot that are not invariants of Snapshot

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-SN-02 | XAG-SN-02 | cross-aggregate rule — StagingBatch | A snapshot is composed only of committed batches. Staged or aborted data never enters one | REQ-B-03, REQ-B-09 |
| INV-SN-03 | XAG-SN-03 | cross-aggregate rule — Run, OfficialFigure, ExportManifest | A snapshot is never modified after creation and is never deleted while any Run, OfficialFigure or ExportManifest cites it | REQ-B-09, NFR-30, C-05 |
| INV-SN-04 | XAG-SN-04 | cross-aggregate rule — OfficialFigure | A snapshot cited by a figure formally reported to a supervisor is retained indefinitely | NFR-30 |

Snapshot keeps one invariant, and that is the correct number for it. An immutable aggregate
with a single identity claim has almost nothing to protect at write time; the three rules
above all ask a question about something outside its boundary. Immutability itself is not
lost: INV-SN-01 carries it.

### 3.3 CorpusDocument — root

The write side of the document corpus. This aggregate exists in the Ingestion context of
Service B by the design decision taken under OD-04, which remains open; see
`context-map.md` §6.

| Field | Value |
|---|---|
| Identity | Document identifier, stable across re-delivery of the same source document |
| Contains | Document metadata, extracted text, classification, hide state |
| Consistency boundary | One document |
| References held | Source system identifier, HidingDecision identifier, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-CD-01 | Every document carries exactly one sensitivity classification from the four in REQ-X-03 | REQ-X-03, C-01 |

#### Reclassified — rules of CorpusDocument that are not invariants of CorpusDocument

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-CD-02 | APP-CD-02 | application rule | Consumption is idempotent: the same source delivery consumed twice yields one document at one version, not two documents | NFR-27 |
| INV-CD-03 | XAG-CD-03 | cross-context rule — Governance, Catalog read model | A document under an active HidingDecision is absent from search results, not redacted, and its metadata does not leak through facet counts | REQ-A-10, REQ-A-11, C-01 |
| INV-CD-04 | XAG-CD-04 | cross-context rule — Governance | Full hiding carries a recorded reason and is never a property the document sets for itself; it arrives from an approved GovernanceRequest | REQ-B-17, REQ-X-03, C-01 |
| INV-CD-05 | APP-CD-05 | application rule | Indexing is incremental. A document is never made searchable by a full rebuild that must complete first | REQ-A-08, NFR-14 |
| INV-CD-06 | NFT-CD-06 | non-functional target | Model documentation retained 10 years; other corpus material retained 7 years | NFR-28, NFR-29 |

**No REQ- identifier covers document intake.** REQ-A-08 and REQ-A-10 require search over the
corpus and therefore presuppose the corpus is ingested; NFR-23 sizes it at ~480k documents.
The aggregate is traced to those, and the missing intake requirement is why OD-04 stays open
and is carried to block 3.

---

## 4. Calculation

### 4.1 Run — root

| Field | Value |
|---|---|
| Identity | Run identifier, derived once per requesting subject and `Idempotency-Key` |
| Contains | Recorded engine version, run parameters, environment, state, result artifacts |
| Consistency boundary | One run |
| References held | Snapshot identifier, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-RUN-01 | A run is started against exactly one pinned snapshot identifier, fixed at start and never changed | REQ-B-07, C-05 |
| INV-RUN-02 | Engine version, run parameters and environment are recorded by the system at start. The operator does not choose what is captured | REQ-B-07 |
| INV-RUN-04 | State transitions are explicit and enforced; an illegal transition is rejected, not coerced into the nearest legal one | REQ-B-08 |
| INV-RUN-05 | Result artifacts are visible only from a run in state `succeeded` | REQ-B-08, REQ-B-10 |
| INV-RUN-07 | Cancellation releases resources and leaves no partial results visible. It is available from either non-terminal state, `queued` or `running`. A terminal run is the only run that cannot be cancelled | REQ-B-10, REQ-B-08 |
| INV-RUN-09 | The artifacts of a succeeded run are irreversible: they are never edited, and a correction is a new run | REQ-B-09 |

#### Reclassified — rules of Run that are not invariants of Run

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-RUN-03 | APP-RUN-03 | application rule | A run is created at most once per requesting subject and `Idempotency-Key` | REQ-B-07 |
| INV-RUN-06 | APP-RUN-06 | application rule | Replaying a run from its recorded snapshot, engine version and parameters yields a byte-identical result artifact | REQ-B-09, C-05 |
| INV-RUN-08 | APP-RUN-08 | application rule | State changes are observable as a live stream with backpressure applied to the consumer | REQ-B-12 |

APP-RUN-08 is a delivery property of endpoint B-10, not a property of a persisted Run. A run
sitting in the database is neither observable nor unobservable; the stream is something the
endpoint does. APP-RUN-06 is a property of the replay pipeline as a whole — engine, snapshot
store and run record together — and no single Run can evaluate it. APP-RUN-03 is uniqueness
across runs, which one run instance cannot see.

**Promotion is not a run state.** A promoted run stays `succeeded`. Promotion creates an
OfficialFigure. This is why diagram 8 has no `promoted` node.

### 4.2 OfficialFigure — root, immutable

| Field | Value |
|---|---|
| Identity | Official figure identifier |
| Contains | Approver, basis, timestamp, reporting period, legal entity |
| Consistency boundary | One figure |
| References held | Run identifier and, through it, snapshot identifier and engine version, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-OF-03 | Approver, basis and timestamp are recorded at creation and are mandatory | REQ-B-11 |
| INV-OF-04 | The figure is immutable once created. A correction is a new figure against a new run, never an edit | REQ-B-11, NFR-30 |

#### Reclassified — rules of OfficialFigure that are not invariants of OfficialFigure

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-OF-01 | XAG-OF-01 | cross-aggregate rule — Run | An OfficialFigure is created only from a run in state `succeeded` | REQ-B-11, REQ-B-08 |
| INV-OF-02 | XAG-OF-02 | cross-aggregate rule — Run | The promoting subject is not the run's executor. The system enforces this; the org chart does not | REQ-B-11 |
| INV-OF-05 | APP-OF-05 | application rule | At most one OfficialFigure exists per run. A second promotion of the same run is rejected rather than producing a second approval record | REQ-B-11 |
| INV-OF-06 | XAG-OF-06 | cross-context rule — Governance, Service A | Creation emits an audit event and publishes an event to Service A. Visibility in Service A's read models is governed by NFR-25 and is provisional pending OD-01 | REQ-B-14, REQ-A-16, NFR-25, NFR-27 |
| INV-OF-07 | NFT-OF-07 | non-functional target | The lineage of a figure formally reported to a supervisor is retained indefinitely | NFR-30 |

**Reclassification is not demotion, and XAG-OF-02 is the case that proves it.** The rule that
the promoter is not the executor is the control INT-02 §22 calls non-negotiable and the one an
examiner tests first. It is reclassified because evaluating it requires the Run's executor
identity, which lives in another aggregate — so it is enforced by the promotion use case, not
by OfficialFigure checking its own fields. Where a rule is enforced and how much it matters
are different questions. Its trace, its verifying test (`PromotionSegregationOfDutiesSpec`)
and its priority are untouched.

**APP-OF-05 still does not resolve OD-01.** It guarantees a repeated promotion is rejected
rather than producing a second approval record. It says nothing about the promoting user
seeing a stale catalog, which is the decision OD-01 holds open.

---

## 5. Governance

### 5.0 OD-02, resolved

**The question, as recorded in `../product/requirements.md` §1.1.** Are an access grant and
an asset-hiding decision one aggregate with a type discriminator, or two aggregates behind
one endpoint?

**The resolution: three aggregates, one of control and two of outcome.** Neither option on
the table was taken, because both were framed around the outcome and the real asymmetry is
between control and outcome.

| Aggregate | Role | Why it is separate |
|---|---|---|
| GovernanceRequest | Control | It is the only aggregate that knows about approval. Its invariants are the four-eyes rule and segregation of duties, and they are identical for both types |
| AccessGrant | Outcome | Time-boxed, expires automatically at 30 days, extension is a new request (REQ-B-16, NFR-35) |
| HidingDecision | Outcome | No expiry, revoked rather than lapsing, feeds the compliance exception register (REQ-B-17, REQ-X-04) |

**Why this satisfies what OD-02 said must remain true.** OD-02 states two binding
constraints. The unified endpoint stays: B-12 and B-13 act on GovernanceRequest and are
unchanged. And the four-eyes rule is enforced in exactly one place regardless of how many
aggregates sit behind it — it lives in GovernanceRequest and nowhere else. Neither outcome
aggregate contains approval logic, so there is no second place for the rule to drift to.

**Why one aggregate with a discriminator was rejected.** OD-02 states the smell in its own
words: an aggregate whose invariants include "expires" and whose instances sometimes never
expire. The lifecycle divergence is real and is not a formatting difference.

**Why two aggregates without a third was rejected.** Splitting outcome without extracting
control would put the four-eyes rule in both halves. That is the drift OD-02 exists to
prevent, and it is the reason `POST /api/v1/access-requests` was generalised in the first
place.

### 5.1 GovernanceRequest — root

| Field | Value |
|---|---|
| Identity | Governance request identifier |
| Contains | Type, requester, subject, target, reason, approval record |
| Consistency boundary | One request and its single approval |
| References held | Governed asset identifier, policy version identifier, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-GR-01 | A request declares exactly one type: `grant-access` or `hide-asset`. The type is fixed at creation | REQ-B-16, REQ-B-17 |
| INV-GR-02 | A reason is mandatory, both on the request and on the approval | REQ-B-16, REQ-B-17, C-01 |
| INV-GR-03 | The approver is not the requester | REQ-B-16 |
| INV-GR-06 | Exactly one approval, and it is irreversible. A second approval is rejected; a reversal is a new request | REQ-B-16, REQ-B-17 |
| INV-GR-09 | Every request is evaluated against exactly one PolicyVersion, cited by identifier on the approval record | REQ-B-13 |

#### Reclassified — rules of GovernanceRequest that are not invariants of GovernanceRequest

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-GR-04 | XAG-GR-04 | cross-context rule — PolicyVersion, entitlements | The approver is not a subject who could have granted the access to themselves. Segregation of duties is enforced by the system, not by org structure | REQ-B-16, REQ-B-13 |
| INV-GR-05 | XAG-GR-05 | cross-context rule — Catalog, Ingestion, entitlements | For type `hide-asset`, the approver is a senior approver and is not the asset owner | REQ-B-17, C-01 |
| INV-GR-07 | XAG-GR-07 | cross-aggregate rule — AuditChain | Approval emits an audit event in the same transaction as the approval itself | REQ-B-14 |
| INV-GR-08 | XAG-GR-08 | cross-aggregate rule — AccessGrant, HidingDecision | An approved request produces exactly one outcome aggregate, of the type the request declares. An approval that produces none, or two, is a failed approval | REQ-B-16, REQ-B-17 |
| INV-GR-10 | APP-GR-10 | application rule | Every request, approved or not, is listable for compliance review | REQ-X-04 |

**The four-eyes rule survives this intact, and is still enforced in exactly one place.**
INV-GR-03 — the approver is not the requester — stays an invariant, because both identities
sit inside this aggregate and it can check them itself. XAG-GR-04 and XAG-GR-05 are the two
halves that need outside data: entitlement facts for segregation of duties, and the asset's
owner for the hiding case. Both are still evaluated by the approval use case of this
aggregate and nowhere else, which is the binding constraint OD-02 set. Splitting them by
enforcement point does not split them by location.

The turn behind INV-GR-03 and INV-GR-04 is INT-02 §20; the turn behind INV-GR-05 is
INT-01 §24, taken over the document-owner reading of INT-02 §10 by conflict resolution C-01.

### 5.2 AccessGrant — root, outcome

| # | Invariant | Traces to |
|---|---|---|
| INV-AG-02 | A grant carries an expiry. The default is 30 days | REQ-B-16, NFR-35 |
| INV-AG-04 | Extension is a new GovernanceRequest. A grant is never extended in place | REQ-B-16, NFR-35 |
| INV-AG-05 | The aggregate contains no approval logic and cannot evaluate an approver. It holds the identifier of the request that produced it | REQ-B-16 |

#### Reclassified — rules of AccessGrant that are not invariants of AccessGrant

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-AG-01 | XAG-AG-01 | cross-aggregate rule — GovernanceRequest | An AccessGrant exists only as the outcome of an approved GovernanceRequest of type `grant-access`. It cannot be created directly | REQ-B-16 |
| INV-AG-03 | APP-AG-03 | application rule | A grant expires automatically at its expiry, with no human action and no reminder | REQ-B-16, NFR-35 |
| INV-AG-06 | XAG-AG-06 | cross-aggregate rule — AuditChain | Expiry emits an audit event | REQ-B-14 |

APP-AG-03 is time-triggered, on the same reasoning as APP-SB-10: a clock elapsing is not a
write, and the aggregate cannot transition itself. What stays an invariant is INV-AG-02, that
the expiry exists at all — which is the part a grant can guarantee about itself, and the part
that makes the sweep possible.

### 5.3 HidingDecision — root, outcome

| # | Invariant | Traces to |
|---|---|---|
| INV-HD-02 | A decision has no expiry. It ends by revocation, which is itself a new approved GovernanceRequest, or it does not end | REQ-B-17, C-01 |
| INV-HD-03 | A decision is scoped to exactly one governed asset — one Dataset or one CorpusDocument | REQ-B-17, REQ-X-03 |
| INV-HD-06 | The aggregate contains no approval logic and cannot evaluate an approver. It holds the identifier of the request that produced it | REQ-B-17 |

#### Reclassified — rules of HidingDecision that are not invariants of HidingDecision

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-HD-01 | XAG-HD-01 | cross-aggregate rule — GovernanceRequest | A HidingDecision exists only as the outcome of an approved GovernanceRequest of type `hide-asset`. It cannot be created directly | REQ-B-17 |
| INV-HD-04 | APP-HD-04 | application rule | Every active decision appears on the hiding-exception register showing asset, reason, approver and date | REQ-X-04, C-01 |
| INV-HD-05 | XAG-HD-05 | cross-context rule — Catalog read model | A hidden asset is absent from search results and from facet counts, not redacted | REQ-A-10, REQ-A-11, C-01 |

### 5.4 PolicyVersion — immutable reference data, not an aggregate

**Verdict of the sub-step 2b review: reference data. Demoted.** PolicyVersion was listed as
an aggregate root in 2a. Writing the authorization contract settled the question the
invariant audit had left hanging, and the answer is that it holds no behaviour of its own.

**The test that decides it: does any command in this system write it?** An aggregate is a
transactional boundary, and a boundary with nothing to protect at write time is not one. Three
facts, each checkable:

1. **No endpoint writes a policy version.** All 29 endpoints of
   `../product/requirements.md` §5 are assigned to a context in `context-map.md` §5. None of
   the five Governance endpoints creates, amends, publishes or lists a policy version. B-11
   *consumes* one to produce a decision.
2. **No requirement asks for policy authoring.** REQ-B-13 asks that a decision be evaluated
   "against a versioned policy". The version is an input to the decision, never an output of
   an operation.
3. **Its four other rows described the decision, not the version**, and the invariant audit
   moved all four out. What remained was a single statement of immutability — which is what
   reference data is.

Snapshot is the instructive contrast. It is also immutable and also keeps one invariant, and
it stays an aggregate, because a command in this system produces it: a batch commit. Nothing
in this system produces a PolicyVersion. It arrives already published.

**What it is instead.** Immutable reference data held inside the Governance context, cited by
identifier on every authorization decision and on every audit event that records one. It has
an identity, it is versioned, and it is never edited. It has no lifecycle, no state machine,
no command surface and no consistency boundary of its own.

**What this does not change.** Every trace survives. REQ-B-13 is still covered, by APP-PV-01
and APP-PV-03 below. The `PolicyVersion` term keeps its single definition in
`../product/ubiquitous-language.md`. Diagram 9 keeps the box and redraws it as reference data.
The count moves from 12 aggregate roots to 11, and Governance from five roots to four.

| # | Property | Traces to |
|---|---|---|
| REF-PV-02 | A published policy version is never edited. A change is a new version, and the old one stays resolvable for as long as any audit event cites it | REQ-B-13, REQ-B-15, NFR-28 |

Formerly INV-PV-02. It keeps its text and its traces; it is no longer an aggregate invariant,
because there is no aggregate for it to be an invariant of, and no write inside this platform
at which it could be checked. It is a property the publishing process guarantees.

**A finding, not a decision.** No operation in this platform publishes a policy version, and
no requirement asks for one. That is the same class of defect as OD-03 — a thing the model
needs and no operation produces. It is recorded in `../plan/F0-block2-audit.md` and belongs to
the block 3 lifecycle-completeness sweep. No requirement and no endpoint were invented here to
close it.

#### Rules about the authorization decision, held in this section

These four were reclassified out of the PolicyVersion invariant table by the 2a invariant
audit. They describe the decision rather than the version, which is why they survive the
demotion unchanged: none of them was ever a property of the version.

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-PV-01 | APP-PV-01 | application rule | Every authorization decision cites exactly one policy version identifier | REQ-B-13 |
| INV-PV-03 | APP-PV-03 | application rule | A decision combines role rules and attribute rules against the cited version | REQ-B-13 |
| INV-PV-04 | APP-PV-04 | application rule | When no decision can be produced, the answer is deny, logged as a denial with a reason. The property is fail-closed, and there is no permissive fallback anywhere in the model | REQ-A-18, NFR-41 |
| INV-PV-05 | NFT-PV-05 | non-functional target | A decision is answered within the cached and cold latency budgets, because it sits on the critical path of every governed read | NFR-07, NFR-08 |

**PolicyVersion keeps one invariant, and the reason is worth stating.** Four of its five rows
described the *decision* rather than the *version*. A decision is not persisted state of this
aggregate; it is an answer the decision service computes from a version. Only immutability of
a published version is a property of the version itself. NFT-PV-05 in particular is a latency
budget: it belongs to `../product/nfrs.md`, where NFR-07 and NFR-08 already state it, and it
never belonged in an invariant table.

### 5.5 AuditChain — root, append-only

| Field | Value |
|---|---|
| Identity | Legal entity and period |
| Contains | AuditEvent entities, each carrying the hash of its predecessor within this chain |
| Consistency boundary | One chain — one legal entity, one period |
| References held | Subject, action and resource identifiers, by identifier only |

| # | Invariant | Traces to |
|---|---|---|
| INV-AC-01 | A chain is scoped by legal entity and period. There is no global chain | NFR-24, REQ-B-15 |
| INV-AC-03 | Each AuditEvent carries the hash of its predecessor within its own chain. Append is the only operation the aggregate offers | REQ-B-15 |
| INV-AC-04 | An AuditEvent is never updated and never deleted. Append is irreversible | REQ-B-15, C-03 |

#### Reclassified — rules of AuditChain that are not invariants of AuditChain

| Old | New | Class | Rule | Traces to |
|---|---|---|---|---|
| INV-AC-02 | XAG-AC-02 | cross-context rule — every context | Every access to regulated information appends exactly one AuditEvent, unsampled, in the same transaction as the action it records | REQ-B-14, C-03 |
| INV-AC-05 | APP-AC-05 | application rule | The chain is verifiable over a range and exportable for offline verification by a party who does not operate the platform | REQ-B-15 |
| INV-AC-06 | NFT-AC-06 | non-functional target | Events are retained 7 years, unsampled. Events older than 90 days may leave the hot query path, and integrity verification still holds over them | NFR-28, NFR-31, C-03 |
| INV-AC-07 | DSN-AC-07 | design constraint | The chain design leaves an extension seam for external timestamp anchoring, which is deferred | REQ-B-15 |
| INV-AC-08 | NFT-AC-08 | non-functional target | Chain capacity is sized for ~14M events per year and ~100M rows at 7-year retention | NFR-24 |

**DSN-AC-07 fits none of the four classes, and that is reported rather than forced.** It is
not an invariant, not an input validation, not a cross-aggregate rule and not a
non-functional target. It is a constraint on the shape of the design, left behind by the
deferral INT-03-D01, and it is satisfied or violated at design time rather than at any write.
A fifth class was opened for it rather than filing it under the nearest wrong one.

**What the chain still guarantees about itself.** INV-AC-01, INV-AC-03 and INV-AC-04 — its
scope, its hash linkage and the irreversibility of an append — are all checkable inside the
boundary and are what make the chain evidence. XAG-AC-02 is the platform-wide obligation to
append, which no chain can enforce on its callers; it is the same obligation
`context-map.md` §3.1 records as owed to the contract in sub-step 2b.

**Why the chain is scoped by legal entity and period, not global.** A single global chain
serialises every write on the platform, because each append must hash the immediately
preceding event and therefore cannot start until that event is durable. At the volume NFR-24
declares — ~14M events per year, ~100M rows at 7-year retention — that makes one append lock
the throughput ceiling of the whole system, including every read that must record itself.

The second reason is a constraint already on the books. INT-02-D02 defers per-legal-entity
cryptographic separation and leaves behind the explicit requirement that the data model must
not foreclose entity-scoped partitioning. A global chain forecloses it: separating one
entity's events later would mean rewriting a hash chain, which is the one operation the whole
design forbids. An entity-scoped chain satisfies the constraint at no cost, and the period
scope bounds verification work to a range an auditor actually asks for.

Verification across chains is unaffected. REQ-B-15 asks that the chain be verifiable over a
range and exportable; a range within one entity and period is exactly what INT-02 §28
describes an examiner asking for.

---

## 6. Coverage of block 1 requirements

| Scope | Covered by an aggregate | Not covered here |
|---|---|---|
| Service A — 19 requirements | 15 | REQ-A-04, REQ-A-08, REQ-A-09, REQ-A-11 |
| Service B — 17 requirements | 17 | — |
| Cross-cutting — 9 requirements | 2 | REQ-X-01, REQ-X-02, REQ-X-05, REQ-X-06, REQ-X-07, REQ-X-08, REQ-X-09 |
| **Total — 45** | **34** | **11** |

The eleven are not gaps in the model. Four are read-path properties of a projection —
pagination cost, keyword and semantic retrieval, facet counts — and a projection has no
invariants of its own to declare. Seven are platform-wide properties that hold for every
request regardless of which aggregate it touches: correlation, probes, load shedding,
migration compatibility, drain, container hardening, bounded response memory.

Sub-step 2b discharges the contract half of that debt. `service-contract.md` covers REQ-X-01
and REQ-A-18 at the boundary, and `event-schemas.md` covers REQ-X-06 for every event schema.
The remainder — REQ-A-04, REQ-A-08, REQ-A-09, REQ-A-11, REQ-X-02, REQ-X-05, REQ-X-07,
REQ-X-08, REQ-X-09 — are properties of a single service's own runtime and belong to neither
this file nor the contract. They are verified by the named tests already recorded against them
in `../product/requirements.md`.
