# Diagram 2 — Capability Map and User Journey

**Question this diagram answers:** what problem does Veliquen solve, and for whom?
**Audience:** executive and client. No technology appears on this page by design.

---

## 1. Capability map

```mermaid
flowchart TB
    subgraph OUTCOME["Outcome the platform exists to produce"]
        O1["Every reported figure is reproducible,<br/>and every access to it is evidenced"]
    end

    subgraph DISC["Discover — find and trust the data"]
        C1["Catalog of regulated data assets<br/>versions, schema, owner, classification"]
        C2["Lineage<br/>upstream origin and downstream impact"]
        C3["Retrieval<br/>keyword, semantic and hybrid, with facets"]
        C4["Evidence retrieval<br/>large exports, resumable, checksum-verified"]
    end

    subgraph CTRL["Control — produce and govern the data"]
        C5["Ingestion<br/>staged, validated, atomically committed"]
        C6["Run orchestration<br/>explicit states, cancellation, retry"]
        C7["Reproducibility<br/>pinned snapshot, engine version, parameters, approval"]
        C8["Governance<br/>policy decisions, time-boxed grants, four-eyes"]
        C9["Audit<br/>tamper-evident, independently verifiable"]
    end

    C5 --> C6 --> C7
    C7 --> C1
    C1 --> C2
    C1 --> C3
    C7 --> C4
    C8 -.->|"authorises"| C3
    C8 -.->|"authorises"| C4
    C3 --> C9
    C4 --> C9
    C7 --> O1
    C9 --> O1

    style OUTCOME fill:#1f3c5c,color:#ffffff
    style DISC fill:#eef3f9
    style CTRL fill:#f6f0ee
```

**Reading rule.** The dotted arrows are authorization: nothing in *Discover* is served
without a decision from *Control*, and the platform denies when that decision cannot be
obtained. This is the single most consequential property on the page, and it is why the two
halves are not independent products.

---

## 2. User journey — reproducing a reported figure

The journey that justifies the whole platform. Today it takes between three days and two
weeks and produces a hand-assembled reconstruction (INT-03 §4). The target state is below.

```mermaid
journey
    title External auditor reproduces a reported capital figure
    section Locate
      Find the reported figure in the catalog: 5: Auditor
      Open its lineage to the data snapshot: 5: Auditor
      See engine version, parameters, approver: 5: Auditor
    section Obtain
      Request the evidence export: 4: Auditor
      Download 11 GB, resuming after a drop: 4: Auditor
      Verify checksums against the manifest: 5: Auditor
    section Verify
      Query who accessed the underlying data: 5: Auditor, Compliance
      Verify the audit chain independently: 5: Auditor
      Confirm executor and approver differ: 5: Auditor
```

### 2.1 The same journey stated as facts

| Step | Today | With Veliquen | Requirement |
|---|---|---|---|
| Locate the figure's data snapshot | Ask, wait, receive a spreadsheet | One identifier resolving to exactly one immutable snapshot | REQ-A-19, REQ-B-09, REQ-A-07 |
| Establish what calculated it | Covering email, if recorded at all | Engine version and parameters captured at execution | REQ-B-07 |
| Obtain the evidence | 3 days to 2 weeks, assembled by hand | Self-served, resumable, checksum-verified | REQ-A-13, REQ-A-14 |
| Confirm approval separation | Org chart and assertion | Enforced by the system and recorded | REQ-B-11 |
| Trust the access record | Rotating log a privileged user can edit | Hash-chained, verifiable offline by the auditor | REQ-B-15 |

---

## 3. Who gets what

```mermaid
flowchart LR
    RA["Risk Analyst"] --> D1["Find the authoritative<br/>dataset in minutes,<br/>not days"]
    CO["Compliance Officer"] --> D2["Answer 'who touched this'<br/>with one query,<br/>defensibly"]
    EA["External Auditor"] --> D3["Reproduce a figure<br/>same business day,<br/>self-served"]
    CL["Close Owner"] --> D4["A batch is all or nothing;<br/>a run is replayable"]
    PE["Platform Engineer"] --> D5["Up, behind, or failing —<br/>answerable from telemetry<br/>at 3 a.m."]

    style RA fill:#4a6fa5,color:#ffffff
    style CO fill:#4a6fa5,color:#ffffff
    style EA fill:#8a5a44,color:#ffffff
    style CL fill:#4a6fa5,color:#ffffff
    style PE fill:#4a6fa5,color:#ffffff
```
