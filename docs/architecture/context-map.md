# Context Map — F0-5

> **Deliverable:** F0-5, Phase 0 block 2, sub-step 2a.
> **Companion files:** `aggregates.md`, `state-machines.md` (diagram 8),
> `aggregate-model.md` (diagram 9), `../product/ubiquitous-language.md`.
>
> **Question this file answers:** where does each part of the domain live, which context
> owns which state, and what crosses a boundary.
>
> **Rule applied throughout.** A bounded context owns at least one aggregate and can be
> written to. A projection that only serves reads is a read model, not a context.

---

## 1. The five bounded contexts

| Context | Service | Aggregate roots | Product endpoints |
|---|---|---|---|
| Catalog | A — Veliquen Discovery | Dataset | 10 — A-01 to A-10 |
| Export | A — Veliquen Discovery | Export | 4 — A-11 to A-14 |
| Ingestion | B — Veliquen Control | StagingBatch, Snapshot, CorpusDocument | 5 — B-01 to B-05 |
| Calculation | B — Veliquen Control | Run, OfficialFigure | 5 — B-06 to B-10 |
| Governance | B — Veliquen Control | GovernanceRequest, AccessGrant, HidingDecision, AuditChain | 5 — B-11 to B-15 |
| **Total** | — | **11 aggregate roots** | **29 endpoints** |

The Governance context also holds **PolicyVersion** as immutable reference data. It was an
aggregate root in sub-step 2a and was demoted in 2b: nothing in this platform writes it. The
verdict is in `aggregates.md` §5.4. It stays inside this context because every authorization
decision cites it, and reference data belongs where it is read.

Five contexts, not more. The two services in `scenario.md` are deployment units; the five
contexts are model boundaries. Two contexts sit inside Service A and three inside Service B,
so the service boundary is a superset of a context boundary and never cuts across one.

### 1.1 What each context is for, in one line

| Context | Responsibility | Anchor requirement |
|---|---|---|
| Catalog | Identity, description and discoverability of a governed asset | REQ-A-01, REQ-A-03 |
| Export | Evidence packaging: what was handed out, provably | REQ-A-12, REQ-A-14 |
| Ingestion | Getting external data in, atomically or not at all | REQ-B-01, REQ-B-03 |
| Calculation | Producing a figure that can be replayed and promoted | REQ-B-07, REQ-B-11 |
| Governance | Deciding who may act, and recording that they did | REQ-B-13, REQ-B-14 |

---

## 2. What is not a bounded context

Two things in this platform look like contexts on a whiteboard and are not. Both are read
models hosted by Service A, and each one is downstream of a named upstream context.

| Read model | Host | Upstream context that owns the write side | Serves |
|---|---|---|---|
| Search index | Service A, Catalog context | Ingestion — for CorpusDocument. Catalog — for Dataset metadata | REQ-A-08, REQ-A-09, REQ-A-10, REQ-A-11 |
| Document corpus read side | Service A, Catalog context | Ingestion — CorpusDocument is written there and only there | REQ-A-08, REQ-A-10 |

**The reason, stated so it is not relitigated.** A context with no write-side aggregate is a
mis-drawn context. Neither the search index nor the corpus read side has an aggregate whose
invariants it enforces: every fact in both is a copy of a fact some other context already
holds and already protects. Drawing them as contexts would create two boundaries that own
nothing, and would invite an invariant to be enforced in a projection — which is to say,
enforced nowhere, because a projection can be rebuilt from its source at any time and would
discard it.

Both read models are fed asynchronously. Their freshness is governed by NFR-25 and NFR-26,
which are provisional pending OD-01.

---

## 3. Relationships between contexts

Direction is the direction of *dependency*: the downstream context conforms to what the
upstream one publishes.

| # | Upstream | Downstream | What crosses the boundary | Pattern | Trace |
|---|---|---|---|---|---|
| R-1 | Ingestion | Catalog | Production state of a dataset version: loaded, validated, superseded | Customer / supplier, event-carried | REQ-A-03, NFR-27 |
| R-2 | Ingestion | Catalog (search read model) | CorpusDocument created, updated, hidden | Customer / supplier, event-carried | REQ-A-08, REQ-A-10 |
| R-3 | Ingestion | Calculation | Snapshot identifier, resolving to exactly one immutable set of committed data | Shared identifier, no shared store | REQ-B-07, REQ-B-09 |
| R-4 | Calculation | Catalog (read models) | OfficialFigure created by promotion | Customer / supplier, event-carried | REQ-A-16, NFR-25 |
| R-5 | Calculation | Export | Run identifier, snapshot identifier, engine version, approver | Shared identifier, no shared store | REQ-A-12, REQ-A-14 |
| R-6 | Governance | Catalog | Authorization decision; HidingDecision affecting visibility | Conformist — Catalog does not reinterpret a decision | REQ-A-18, REQ-A-10, NFR-41 |
| R-7 | Governance | Export | Authorization decision before a payload is produced or served | Conformist | REQ-A-18, NFR-41 |
| R-8 | Governance | Ingestion | HidingDecision affecting a CorpusDocument | Conformist | REQ-B-17, REQ-X-04 |
| R-9 | Catalog, Export | Governance | Audit events for every governed read and every export | Customer / supplier — Governance owns the chain | REQ-B-14, REQ-B-15 |
| R-10 | Ingestion, Calculation | Governance | Audit events for batch commit, run start, cancellation and promotion | Customer / supplier | REQ-B-14 |

**No relationship in this table is bidirectional.** Where two contexts appear on both sides —
Catalog and Governance, for instance, in R-6 and R-9 — the two flows carry different things
in different directions and neither waits on the other.

### 3.1 One obligation this sub-step does not discharge

REQ-B-14 requires an audit event to be written **in the same transaction** as the action it
records. Inside Service B (R-10) that is a local transaction and the AuditChain aggregate
enforces it. Across the service boundary (R-9) it cannot be a local transaction without
reintroducing the distributed transaction the service split exists to avoid.

**Discharged in sub-step 2b, partially.** `service-contract.md` §4 records the mechanism: each
service writes its own audit record in its own local transaction alongside the action, and
propagation to the chain is by outbox, at least once, idempotently consumed. That satisfies
REQ-B-14 locally in each service and not across the boundary, where chain visibility is
at-least-once with propagation lag. The residual distance between the requirement's wording
and any implementable design is **OD-05**, open and carried to block 3.

---

## 4. Ownership of the dataset lifecycle — Catalog and Ingestion

REQ-A-03 exposes four lifecycle states on a dataset: `loaded`, `validated`, `approved`,
`superseded`. They do not all belong to the same context, and treating them as one field
owned by one service is the mistake this section exists to prevent.

| State family | Owner | What it describes |
|---|---|---|
| **Descriptive state** | Service A, Catalog | Identity, owner, business line, sensitivity classification, declared schema, compatibility classification, lineage |
| **Production state** | Service B, Ingestion | `loaded`, `validated`, `superseded` — whether data actually arrived, passed its rules, and was replaced |

**The binding rule.** The Dataset aggregate in Service A cannot transition production state
by itself. It receives production state by event from Ingestion (R-1) and stores it as a
projected fact. An operation on a Catalog endpoint that attempted to set `loaded` directly
would be asserting that data exists without any batch having committed, which is exactly the
half-loaded state INT-04 §8 describes as the worst current failure mode.

The fourth state, `approved`, belongs to neither owner as things stand. That is **OD-03**,
recorded in `../product/requirements.md` §1.1 and carried to block 3. Until it closes, the
Dataset aggregate is provisional.

---

## 5. Endpoint assignment

All 29 product endpoints of `../product/requirements.md` §5 are assigned to exactly one
bounded context. Operational endpoints are excluded from the count, as they are there.

### 5.1 Service A — 14 endpoints

| # | Endpoint | Context | Note |
|---|---|---|---|
| A-01 | `POST /api/v1/datasets` | Catalog | |
| A-02 | `GET /api/v1/datasets` | Catalog | |
| A-03 | `GET /api/v1/datasets/{id}` | Catalog | |
| A-04 | `POST /api/v1/datasets/{id}/versions` | Catalog | |
| A-05 | `GET /api/v1/datasets/{id}/versions/{v}` | Catalog | |
| A-06 | `POST /api/v1/datasets/{id}/versions/{v}/compatibility` | Catalog | |
| A-07 | `GET /api/v1/datasets/{id}/lineage` | Catalog | |
| A-08 | `GET /api/v1/search` | Catalog | Served by the search read model, which Catalog hosts |
| A-09 | `POST /api/v1/search/semantic` | Catalog | Served by the search read model |
| A-10 | `GET /api/v1/search/facets` | Catalog | Served by the search read model |
| A-11 | `POST /api/v1/exports` | Export | |
| A-12 | `GET /api/v1/exports/{id}` | Export | |
| A-13 | `GET /api/v1/exports/{id}/content` | Export | |
| A-14 | `GET /api/v1/exports/{id}/manifest` | Export | |

A read model does not own endpoints. A-08, A-09 and A-10 are assigned to the context that
hosts the projection they read, which is Catalog. Their write-side upstreams are Catalog
itself for dataset metadata and Ingestion for corpus documents, per R-2.

### 5.2 Service B — 15 endpoints

| # | Endpoint | Context |
|---|---|---|
| B-01 | `POST /api/v1/batches` | Ingestion |
| B-02 | `POST /api/v1/batches/{id}/records` | Ingestion |
| B-03 | `POST /api/v1/batches/{id}/commit` | Ingestion |
| B-04 | `POST /api/v1/batches/{id}/abort` | Ingestion |
| B-05 | `GET /api/v1/batches/{id}` | Ingestion |
| B-06 | `POST /api/v1/runs` | Calculation |
| B-07 | `GET /api/v1/runs/{id}` | Calculation |
| B-08 | `POST /api/v1/runs/{id}/cancel` | Calculation |
| B-09 | `POST /api/v1/runs/{id}/promotion` | Calculation |
| B-10 | `GET /api/v1/runs/{id}/events` | Calculation |
| B-11 | `POST /api/v1/authorization/decisions` | Governance |
| B-12 | `POST /api/v1/governance-requests` | Governance |
| B-13 | `POST /api/v1/governance-requests/{id}/approval` | Governance |
| B-14 | `GET /api/v1/governance-requests` | Governance |
| B-15 | `GET /api/v1/audit/events` | Governance |

### 5.3 Distribution

| Context | Endpoints |
|---|---|
| Catalog | 10 |
| Export | 4 |
| Ingestion | 5 |
| Calculation | 5 |
| Governance | 5 |
| **Total** | **29 of 29** |

---

## 6. Document ingestion — where the corpus enters the platform

This section records the design decision taken under **OD-04**, which was raised in this
sub-step and **remains open**, carried to block 3. The full entry is in
`../product/requirements.md` §1.1.

**Design decision already taken.** Service B ingests all 23 source systems of `../product/source-systems.md`,
including S-19 to S-23, the document sources. The CorpusDocument aggregate lives in the
Ingestion context of Service B. Service A holds no write side for the corpus at all.

**How documents differ from positions.** Documents follow the continuous-stream profile of
`../product/source-systems.md` §2.2: no staging batch, idempotent consumption, incremental
indexing. They do not open a StagingBatch, do not participate in the close window, and do
not block the close. Service B publishes events; Service A projects them into its search
index (R-2).

**Why S-21 and S-23 are still Ingestion.** Those two carry the calendar-driven document burst
ingestion profile rather than the continuous stream one, but an ingestion profile describes
throughput shape, not which context owns the write side. All five document sources produce
CorpusDocument.

**Absence of an endpoint is not an inconsistency.** Continuous ingestion arrives through a
queue or an API adapter, not through one of the 29 HTTP endpoints in
`../product/requirements.md` §5. No endpoint is missing.

**Why OD-04 stays open.** No `REQ-` identifier covers document intake. REQ-A-08 and REQ-A-10
require search over the corpus and therefore presuppose it; NFR-23 sizes it; no requirement
asks for it. The requirement is missing, not the design — and a traceability gap closes when
the requirement exists, not when the design is decided. OD-04 closes in block 3, on a `REQ-`
identifier with a backward trace and a named verifying test.

---

## 7. What this file deliberately does not decide

| Item | Where it belongs |
|---|---|
| The A-to-B service contract and its event schemas | **Done in sub-step 2b** — `service-contract.md`, `event-schemas.md` |
| Diagram 3, the container view in `structurizr/workspace.dsl` | **Done in sub-step 2b** |
| The transactional mechanism behind R-9 | **Done in sub-step 2b**, per §3.1; residue is OD-05 |
| Read-model freshness on promotion (OD-01) | Block 3 |
| Which operation approves a dataset version (OD-03) | Block 3 |
| The requirement covering document intake, which is what closes OD-04 | Block 3 |
| Reconciling REQ-B-14's wording with the boundary mechanism (OD-05) | Block 3 |
