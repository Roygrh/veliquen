# Diagram 9 — Aggregate Model

**Question this diagram answers:** which aggregates exist, where each one lives, what may
change about it, and what crosses a boundary.

> Companion files: `aggregates.md` (the invariants), `context-map.md` (the boundaries),
> `state-machines.md` (diagram 8), `../product/ubiquitous-language.md`.

---

## 1. Reading rules

Three edge styles, and they mean different things.

| Edge | Meaning |
|---|---|
| Solid arrow | Containment, or a relationship **inside one bounded context** |
| Dotted arrow | A **cross-context reference held by identifier only**. No aggregate holds an instance of another |
| Thick arrow | An **event** crossing a context boundary. The receiver projects it; it cannot write back |

Three mutability classes, on every box.

| Class | Meaning |
|---|---|
| `mutable` | State changes over the thing's life |
| `versioned` | Each version is fixed once written; a change produces a new version and the old stays resolvable |
| `immutable` | Fixed at creation. A correction is a new instance, never an edit |

Boxes with a dashed border are **not aggregates**. Two kinds appear: read models, which are
projections owning no aggregate (`context-map.md` §2), and reference data, which is cited by
identifier and written by nothing in this platform (`aggregates.md` §5.4).

---

## 2. The map

```mermaid
flowchart TB

    subgraph SVCA["Service A — Veliquen Discovery"]
        subgraph CAT["Catalog context"]
            DS["Dataset<br/>mutable<br/>root"]
            DV["DatasetVersion<br/>versioned<br/>entity inside Dataset"]
            RM["Search read model<br/>projection, owns no aggregate"]
        end
        subgraph EXPC["Export context"]
            EX["Export<br/>mutable<br/>root"]
            EM["ExportManifest<br/>immutable<br/>value inside Export, written once"]
        end
    end

    subgraph SVCB["Service B — Veliquen Control"]
        subgraph ING["Ingestion context"]
            SBATCH["StagingBatch<br/>mutable<br/>root"]
            SNAP["Snapshot<br/>immutable<br/>root"]
            CDOC["CorpusDocument<br/>mutable<br/>root"]
        end
        subgraph CALC["Calculation context"]
            RUN["Run<br/>mutable<br/>root"]
            OFIG["OfficialFigure<br/>immutable<br/>root"]
        end
        subgraph GOV["Governance context"]
            GREQ["GovernanceRequest<br/>mutable until approved<br/>root, the only approval logic"]
            AGR["AccessGrant<br/>mutable<br/>root, outcome"]
            HDEC["HidingDecision<br/>mutable<br/>root, outcome"]
            PVER["PolicyVersion<br/>versioned<br/>reference data, not an aggregate"]
            ACH["AuditChain<br/>mutable, append-only<br/>root"]
            AEV["AuditEvent<br/>immutable<br/>entity inside AuditChain"]
        end
    end

    DS --> DV
    EX --> EM
    ACH --> AEV

    SBATCH --> SNAP
    RUN --> OFIG
    GREQ --> AGR
    GREQ --> HDEC
    GREQ --> PVER
    DS --> RM

    RUN -.->|"snapshot id"| SNAP
    EM -.->|"run id, snapshot id, engine version"| RUN
    EX -.->|"authorization decision"| PVER
    DS -.->|"authorization decision"| PVER
    HDEC -.->|"governed asset id"| DS
    HDEC -.->|"governed asset id"| CDOC
    AGR -.->|"governed asset id"| DS

    SBATCH ==>|"production state"| DS
    OFIG ==>|"figure promoted"| DS
    CDOC ==>|"document upserted"| RM
    HDEC ==>|"hiding changed"| RM

    classDef immutable fill:#1f3c5c,color:#ffffff,stroke:#12253a
    classDef versioned fill:#4a6fa5,color:#ffffff,stroke:#2f4a70
    classDef mutable fill:#eef3f9,color:#1f3c5c,stroke:#4a6fa5
    classDef refdata fill:#f6f0ee,color:#5a3a2c,stroke:#8a5a44,stroke-dasharray:4

    class SNAP,OFIG,EM,AEV immutable
    class DV versioned
    class DS,EX,SBATCH,CDOC,RUN,GREQ,AGR,HDEC,ACH mutable
    class RM,PVER refdata
```

### 2.1 Audit append, drawn separately

Every governed action in every context appends to the chain. Those five edges are shown here
rather than on the map above, where they would obscure everything else.

```mermaid
flowchart LR
    DSA["Dataset<br/>Catalog"] -.->|"audit append"| ACH2["AuditChain<br/>Governance<br/>mutable, append-only"]
    EXA["Export<br/>Export"] -.->|"audit append"| ACH2
    SBA["StagingBatch<br/>Ingestion"] -.->|"audit append"| ACH2
    RUNA["Run and OfficialFigure<br/>Calculation"] -.->|"audit append"| ACH2
    GRA["GovernanceRequest, AccessGrant<br/>Governance"] -.->|"audit append"| ACH2

    ACH2 --> AEV2["AuditEvent<br/>immutable<br/>entity"]

    classDef immutable fill:#1f3c5c,color:#ffffff,stroke:#12253a
    classDef mutable fill:#eef3f9,color:#1f3c5c,stroke:#4a6fa5
    class AEV2 immutable
    class ACH2,DSA,EXA,SBA,RUNA,GRA mutable
```

The two edges from Service A are the ones REQ-B-14 makes hard: the audit event must be
written in the same transaction as the action, and the action happens in the other service.
The mechanism is specified in `service-contract.md` §4: each service writes its own record in
its own local transaction and propagation is by outbox, at least once. The residual gap
between that and REQ-B-14's literal wording is **OD-05**, open and carried to block 3.

---

## 3. Mutability register

| Aggregate or part | Context | Root | Class | Why |
|---|---|---|---|---|
| Dataset | Catalog | yes | mutable | Descriptive state changes; production state arrives by event |
| DatasetVersion | Catalog | no — entity | versioned | A superseded version stays retrievable and is never rewritten (INV-DS-04) |
| Export | Export | yes | mutable | Payload cycles through expiry and regeneration (XAG-EX-05) |
| ExportManifest | Export | no — value | immutable | Written once at creation, permanent (INV-EX-02, C-04) |
| StagingBatch | Ingestion | yes | mutable | It is a work lifecycle; see diagram 8 §1 |
| Snapshot | Ingestion | yes | immutable | One identifier, exactly one immutable set of data (INV-SN-01) |
| CorpusDocument | Ingestion | yes | mutable | Re-delivery updates it idempotently in place (APP-CD-02) |
| Run | Calculation | yes | mutable | It is a work lifecycle; see diagram 8 §2 |
| OfficialFigure | Calculation | yes | immutable | A correction is a new figure, never an edit (INV-OF-04) |
| GovernanceRequest | Governance | yes | mutable until approved | Approval is the last write. One approval, irreversible (INV-GR-06) |
| AccessGrant | Governance | yes | mutable | It expires. Expiry is a state change (APP-AG-03) |
| HidingDecision | Governance | yes | mutable | It is revoked rather than lapsing (INV-HD-02) |
| PolicyVersion | Governance | no — reference data | versioned | Published versions are never edited; a change is a new version (REF-PV-02). Demoted from root in 2b: nothing in this platform writes it (`aggregates.md` §5.4) |
| AuditChain | Governance | yes | mutable, append-only | It grows. Append is the only operation it offers (INV-AC-03) |
| AuditEvent | Governance | no — entity | immutable | Never updated, never deleted (INV-AC-04) |

**Total: 11 roots, 3 internal parts and 1 item of reference data.** Every root in
`aggregates.md` §0 appears on the map in §2 and in this register.

The three-class scheme of §1 admits two refinements in this table. `mutable until approved`
is `mutable` that stops: GovernanceRequest has a last legal write and afterwards behaves as
immutable. `mutable, append-only` is `mutable` restricted to one operation: AuditChain grows
and never revises. Both are stated in full rather than flattened, because in each case the
restriction is the invariant that matters.

---

## 4. Cross-context references

Every one is by identifier. None is by object, and none implies a shared store, a foreign
key across a database boundary, or a synchronous call on a write path.

| # | Holder | Holds | Referenced aggregate | Context boundary crossed | Trace |
|---|---|---|---|---|---|
| X-1 | Run | snapshot id | Snapshot | Calculation to Ingestion | INV-RUN-01, REQ-B-07 |
| X-2 | ExportManifest | run id, snapshot id, engine version | Run, Snapshot | Export to Calculation, Export to Ingestion | INV-EX-03, REQ-A-12 |
| X-3 | Export | policy version id on its authorization decision | PolicyVersion | Export to Governance | XAG-EX-09, REQ-A-18 |
| X-4 | Dataset | policy version id on its authorization decision | PolicyVersion | Catalog to Governance | XAG-DS-09, REQ-A-18 |
| X-5 | HidingDecision | governed asset id | Dataset, CorpusDocument | Governance to Catalog, Governance to Ingestion | INV-HD-03, REQ-B-17 |
| X-6 | AccessGrant | governed asset id | Dataset, CorpusDocument | Governance to Catalog, Governance to Ingestion | XAG-AG-01, REQ-B-16 |
| X-7 | Dataset | snapshot id, run id in lineage | Snapshot, Run | Catalog to Ingestion, Catalog to Calculation | INV-DS-04, REQ-A-07 |
| X-8 | AuditEvent | subject, action and resource ids | any governed asset | Governance to every context | XAG-AC-02, REQ-B-14 |

### 4.1 Events, which are not references

| # | Publisher | Event | Receiver | Trace |
|---|---|---|---|---|
| E-1 | StagingBatch | production state: loaded, validated, superseded | Dataset | XAG-DS-06, REQ-A-03, NFR-27 |
| E-2 | OfficialFigure | figure promoted | Dataset and the search read model | XAG-OF-06, REQ-A-16, NFR-25 |
| E-3 | CorpusDocument | document created or updated | Search read model, corpus read side | APP-CD-05, REQ-A-08 |
| E-4 | HidingDecision | hiding applied or revoked on a governed asset | Search read model, corpus read side, Dataset | XAG-DS-10, XAG-CD-03, XAG-HD-05, REQ-A-10 |

E-4 was implicit in 2a, folded into E-3 as "or hidden". Sub-step 2b separates it, because the
producing aggregate is different: a document is written by CorpusDocument in Ingestion, and
its hiding is written by HidingDecision in Governance. One event cannot have two producers.
Hiding also applies to a Dataset, which E-3 never covered.

E-2 is the flow whose freshness guarantee is **OD-01**, open and owed to block 3. The event
is drawn; what the promoting user sees on their next read is not decided here.

---

## 5. What the diagram asserts, stated as claims

Four claims a reviewer can check against `aggregates.md` without reading prose.

1. **Approval appears in exactly one box.** GovernanceRequest. AccessGrant and HidingDecision
   have no edge to PolicyVersion and no approval invariant. This is the OD-02 resolution made
   visible (`aggregates.md` §5.0).
2. **No arrow points into an immutable box after creation.** Snapshot, OfficialFigure,
   ExportManifest and AuditEvent are written by exactly one act and never again.
3. **No dotted arrow carries an object.** Every cross-context edge in §4 is labelled with an
   identifier, which is the whole content of what crosses.
4. **No aggregate spans two contexts.** Every box sits inside exactly one context subgraph,
   and the two service subgraphs are unions of context subgraphs rather than cuts across
   them.
5. **Every dashed box is written by something outside itself.** The search read model is
   written by projection from events E-1 to E-4; PolicyVersion is written by nothing in this
   platform at all, which is why it is reference data and not an aggregate.

The events of §4.1 are specified field by field in `event-schemas.md`, and the synchronous
edge from Export and Dataset to PolicyVersion is specified in `service-contract.md` §3.
