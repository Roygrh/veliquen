# Ubiquitous Language — F0-5

> **Deliverable:** F0-5, Phase 0 block 2, sub-step 2a.
> **Companion files:** `../architecture/context-map.md`, `../architecture/aggregates.md`,
> `../architecture/state-machines.md`, `../architecture/aggregate-model.md`.
>
> **Question this file answers:** what does each word mean, exactly once.
>
> **Rules applied.** One definition per term; a term with two meanings is two terms.
> Where a stakeholder stated the term, the entry cites the interview turn. Where no
> stakeholder stated it, the entry says so rather than borrowing a plausible citation.
> Every term below is used in at least one aggregate in `../architecture/aggregates.md` or
> in `../architecture/context-map.md`; a word nobody uses is not vocabulary.

---

## 1. Governed assets and the catalog

| Term | Definition | Stated at | Used in |
|---|---|---|---|
| **Governed asset** | The umbrella term for the two things this platform classifies and controls: a Dataset and a CorpusDocument. Used wherever a rule applies to both | — engineering term, introduced for REQ-X-03 | INV-HD-03, XAG-CD-04 |
| **Dataset** | A named regulated data asset with an owner, a business line, a sensitivity classification and a declared schema. The name is frozen: the endpoints already use it | INT-01 §8 | Dataset aggregate |
| **DatasetVersion** | One version of a dataset's declared schema and provenance. An entity inside the Dataset aggregate, never a root of its own | INT-01 §8 | INV-DS-03, INV-DS-04 |
| **Approved version** | The single DatasetVersion currently designated authoritative. At most one exists at any instant | INT-01 §8 | INV-DS-05 |
| **Descriptive state** | The half of a dataset's state that Service A owns: identity, owner, business line, sensitivity classification, declared schema, compatibility classification, lineage | — engineering term, introduced by the ownership split | `context-map.md` §4 |
| **Production state** | The half that Service B owns: `loaded`, `validated`, `superseded`. Whether data actually arrived, passed its rules, and was replaced. Service A receives it by event and cannot set it | INT-01 §8 | XAG-DS-06 |
| **Sensitivity classification** | Exactly one of `public`, `internal`, `confidential`, `restricted`, carried by every governed asset | INT-02 §8 | INV-DS-02, INV-CD-01 |
| **Hidden asset** | A governed asset under an active HidingDecision. It is **absent** from results and facet counts, not redacted. Absence is the point: a redaction is itself a disclosure | INT-01 §24 | XAG-DS-10, XAG-HD-05 |
| **Asset owner** | The named accountable owner of a governed asset. Explicitly not permitted to approve the hiding of their own asset | INT-01 §24 | XAG-GR-05 |
| **Lineage** | The traversable relation between assets in both directions: upstream to defend where a figure came from, downstream to find what a change breaks. Bounded to depth 5 | INT-01 §10 | APP-DS-07 |

---

## 2. Ingestion

| Term | Definition | Stated at | Used in |
|---|---|---|---|
| **Source system** | One of the 23 external systems that delivers data to the platform, inventoried in `source-systems.md` | INT-04 §4 | INV-SB-01 |
| **Ingestion profile** | How a source system's delivery behaves, independent of its delivery mode: windowed transactional batch, continuous stream, or calendar-driven document burst | — derived in `source-systems.md` §2.2 | `context-map.md` §6 |
| **StagingBatch** | One delivery from one source system into one target dataset version, held in isolation until it commits or leaves no trace | INT-04 §8 | StagingBatch aggregate |
| **Close window** | The declared time span inside which a delivery must arrive and commit for the daily or monthly close to complete | INT-04 §6 | APP-SB-10 |
| **Commit** | The single atomic act that makes a whole batch visible. Irreversible. There is no partial commit and no state in which some of a batch is visible | INT-04 §8 | INV-SB-03, INV-SB-06 |
| **Abort** | Ending a batch by releasing its staged data with no partial visibility. Also the terminal state of a batch that missed its close window | INT-04 §8 | INV-SB-05, APP-SB-10 |
| **Validation finding** | A rule failure reported with the rule, the affected row count and sample keys. Never a stack trace. A finding is not necessarily fatal | INT-04 §8 | INV-SB-07 |
| **Snapshot** | An identifier that resolves to exactly one immutable set of committed data. Not a range, not a description, not a date | INT-03 §24 | Snapshot aggregate |
| **CorpusDocument** | One document from the document corpus, written in Service B's Ingestion context and projected into Service A's search index | — engineering term, introduced by the design decision under OD-04 | CorpusDocument aggregate |

---

## 3. Calculation

| Term | Definition | Stated at | Used in |
|---|---|---|---|
| **Run** | One execution of a calculation against exactly one pinned snapshot, with engine version, parameters and environment recorded at start by the system | INT-03 §2 | Run aggregate |
| **Engine version** | The identified version of the calculating software, captured at run start. One of the four mandatory evidence elements | INT-03 §2 | INV-RUN-02 |
| **Run parameters** | The parameters and assumptions applied to a run, captured at start. Another of the four mandatory evidence elements | INT-03 §2 | INV-RUN-02 |
| **Result artifact** | The output of a run. Visible only from a succeeded run, and byte-identical on replay | INT-03 §2 | INV-RUN-05, APP-RUN-06 |
| **Promotion** | The act of designating a succeeded run's result the official figure, performed by a subject who is not the run's executor. Promotion is not a run state; it creates an OfficialFigure | INT-02 §22 | XAG-OF-01, XAG-OF-02 |
| **OfficialFigure** | The immutable record that a specific run's result was designated official, carrying approver, basis and timestamp. A correction is a new figure, never an edit | INT-02 §22 | OfficialFigure aggregate |

---

## 4. Export

| Term | Definition | Stated at | Used in |
|---|---|---|---|
| **Export** | A requested evidence package: a manifest plus a payload | INT-03 §12 | Export aggregate |
| **ExportManifest** | The immutable record of what an export contained: file inventory, hash per file, run identifier, snapshot identifier, engine version, approver, timestamp. Written once, permanent, kilobytes | INT-03 §12 | INV-EX-02, INV-EX-03 |
| **Payload** | The bytes of an export. Gigabytes, expirable, regenerable. 14 days by default, extendable per export | INT-04 §14 | INV-EX-04, NFT-EX-08 |
| **Regeneration** | Reproducing an expired payload by replaying the pinned snapshot and engine version recorded in the manifest, then verifying the result against the manifest hash before serving it | INT-03 §14 | XAG-EX-05, APP-EX-06 |
| **Re-derivation** | Recomputing an export against current data. Prohibited. It hands back a different document under the same identity, which INT-03 §14 states is worse than deleting it | INT-03 §14 | XAG-EX-05 |

---

## 5. Governance

| Term | Definition | Stated at | Used in |
|---|---|---|---|
| **GovernanceRequest** | The single control aggregate for both governed decisions. It is the only place approval is evaluated | — engineering term, introduced by the OD-02 resolution | GovernanceRequest aggregate |
| **Four eyes** | The rule that an approver is a different subject from the requester | INT-02 §20 | INV-GR-03 |
| **Segregation of duties** | The stronger rule that the approver could not also have granted themselves the thing being approved. Enforced by the system, not by the org chart | INT-02 §20 | XAG-GR-04 |
| **Senior approver** | The class of subject permitted to approve the hiding of a governed asset. Never the asset owner | INT-01 §24 | XAG-GR-05 |
| **Requester** | The subject who raises a GovernanceRequest. Never its approver | INT-02 §20 | INV-GR-03 |
| **AccessGrant** | The outcome of an approved request of type `grant-access`. Time-boxed, 30 days by default, expires on its own. Extension is a new request, never an edit | INT-02 §18 | AccessGrant aggregate |
| **HidingDecision** | The outcome of an approved request of type `hide-asset`. No expiry; ended by revocation, which is itself a new approved request | INT-01 §24 | HidingDecision aggregate |
| **Hiding-exception register** | The compliance-reviewable list of active HidingDecisions, showing asset, reason, approver and date | INT-02 §10 | APP-HD-04 |
| **PolicyVersion** | An identified, immutable version of the authorization policy. Every decision cites exactly one. Immutable reference data inside the Governance context, not an aggregate: nothing in this platform writes it | — engineering term, introduced for REQ-B-13 | `aggregates.md` §5.4, REF-PV-02 |
| **Authorization decision** | The answer, for a subject, action and resource, produced by combining role and attribute rules against one PolicyVersion | — engineering term, introduced for REQ-B-13 | XAG-DS-09, APP-PV-01 |
| **Fail-closed** | The property that an absent or unobtainable authorization decision resolves to deny, logged as a denial with a reason. There is no permissive fallback | INT-02 §24 | XAG-DS-09, XAG-EX-09, APP-PV-04 |
| **Legal entity** | One of the six entities of Merviquen Financial Group in scope. The partition key of an AuditChain | INT-02 §26 | INV-AC-01 |

---

## 6. Audit

| Term | Definition | Stated at | Used in |
|---|---|---|---|
| **AuditChain** | An append-only hash chain of AuditEvents, scoped to one legal entity and one period. There is no global chain | INT-03 §20 | AuditChain aggregate |
| **AuditEvent** | One recorded access or governed action, carrying the hash of its predecessor within its chain. Never updated, never deleted. An entity inside AuditChain, not a root | INT-03 §20 | XAG-AC-02, INV-AC-03 |

---

## 7. Model vocabulary

These six are how this repository talks about its own model. They are listed because they are
used with a specific meaning that a reader should not have to guess.

| Term | Definition | Stated at | Used in |
|---|---|---|---|
| **Bounded context** | A model boundary that owns at least one aggregate and can be written to. Five exist | — method term | `context-map.md` §1 |
| **Read model** | A projection that serves reads and owns no aggregate. It is downstream of a named context and can be rebuilt from it at any time. Not a bounded context | — method term | `context-map.md` §2 |
| **Aggregate** | The smallest set of state that must be consistent at one instant, addressed through a single root. Eleven roots exist | — method term | `aggregates.md` §0 |
| **Invariant** | A statement that is true of an aggregate at every instant an operation is not in flight, traced to a `REQ-`, `NFR-` or `C-` identifier | — method term | `aggregates.md`, every section |
| **Terminal state** | A state from which no transition exists. Exit from a terminal state is not a rejected operation; it is an operation the model does not have | — method term | INV-SB-06, INV-RUN-07 |
| **Irreversible transition** | A transition with no inverse anywhere in the model. Four exist, listed in `../architecture/state-machines.md` §4 | — method term | INV-SB-06, INV-AC-04 |

---

## 8. Terms this file deliberately does not define

| Term | Why not |
|---|---|
| Contract event, event envelope, schema version | Sub-step 2b introduces them. Defining them before the contract exists would fix vocabulary against a design nobody has written |
| Container, adapter, port | Diagram 3 and the hexagonal boundary, sub-step 2b and later |
| Projection lag, read-your-writes, version token | These belong to OD-01, which is open. Naming a mechanism is deciding it |
| Tenant | Per-entity separation is deferred by INT-02-D02. `Legal entity` is defined above and is the term in use |

---

## 9. Count

| Section | Terms |
|---|---|
| 1 — Governed assets and the catalog | 10 |
| 2 — Ingestion | 9 |
| 3 — Calculation | 6 |
| 4 — Export | 5 |
| 5 — Governance | 12 |
| 6 — Audit | 2 |
| 7 — Model vocabulary | 6 |
| **Total** | **50** |

Of the 50, **36** cite a numbered interview turn and **14** are declared engineering or
method terms with no stakeholder origin. All 50 are used in at least one aggregate or in
`../architecture/context-map.md`.
