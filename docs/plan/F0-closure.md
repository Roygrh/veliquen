# Phase 0 — Closure Record

> Running record of what turned out to be true while executing Phase 0. Method adjustments
> and rules adopted mid-flight are recorded here rather than in the master plan; the master
> plan moves to v1.3 at the close of Phase 0 with whatever this file has proven.
>
> **Status:** block 1 closed. Blocks 2–4 pending.

---

## 1. Method adjustments accepted before block 1

Recorded as execution method, not as decisions reopening the plan.

| # | Adjustment | Reason |
|---|---|---|
| M-01 | Phase 0 executed in four blocks — business, domain, technical discipline, environment — rather than as nine flat deliverables | Ordering matters: requirements written before interviews are invented, and ADRs written before the decisions they record are fiction |
| M-02 | ADRs split into *transcription* ADRs (already decided in the master plan, produced early in block 3) and *emergent* ADRs (depend on blocks 1–2, produced at the end) | Twelve consecutive ADRs is the overwhelming-session pattern the sub-iteration method exists to avoid |
| M-03 | Diagrams 1 and 2 are block 1 deliverables; diagram 3 is a block 2 deliverable | F0-5 designs the A↔B contract blind without the container view |
| M-04 | The source system inventory is part of F0-1 | Half the volume drivers derive from it; without it Service B is designed against an abstract origin |
| M-05 | Closed traceability at both ends: every requirement traces back to a numbered interview turn and forward to an endpoint and a named test | A requirement missing either end is decorative |
| M-06 | Mandatory provenance on every NFR number: `[business]`, `[regulatory]` or `[engineering]`; Phase 0 numbers are declared targets, never measured results | Directly mitigates the invented-performance-numbers risk |
| M-07 | F0-2 closes with the endpoint inventory | It is what turns capabilities into scope, and it is the input to contract-first in A-1 |

## 2. Rules adopted during block 1

These emerged from defects found in review and now apply to the rest of the project.

| # | Rule | Origin |
|---|---|---|
| R-01 | **Reverse closure.** Every endpoint in the inventory must be the forward trace of at least one requirement. An endpoint no requirement asks for is removed, not retained for symmetry | Two orphan endpoints found; `GET /runs` removed, `GET /datasets/{id}/versions/{v}` given REQ-A-19 |
| R-02 | **Origin exception.** A requirement with no interview origin is permitted but must be labelled `[engineering]` with its reasoning. Dressing it in a plausible turn citation is the failure this rule prevents | REQ-A-17 (`ETag`/`304`) carried two citations, neither of which mentioned caching |
| R-03 | **Turn parity.** In interview transcripts, odd turns are the interviewer and even turns the interviewee. A citation to an odd turn is a defect | Three off-by-one citations found; parity is now a mechanical check |
| R-04 | **Extract reference tables into their own documents.** Working references are opened, not read | `source-systems.md` extracted from `scenario.md` §5 |
| R-05 | **Verify derived figures against the table they derive from before publishing them** | Two arithmetic claims failed this: a contended-window count of nine that was five, and an undersizing factor of six that was 3.1 or 4.0 depending on the mean |

## 3. Carried into block 2

### C2-01 — The automated citation check verifies form, not substance

The parity and traceability checks are mechanical: they confirm that a citation points at
an even-numbered turn, and that every requirement names an endpoint and a test. They cannot
confirm that the cited turn says what is attributed to it. REQ-A-17 passed every mechanical
check while citing two turns that supported nothing in it.

Blocks 2 and 3 introduce no new interviews, but they introduce heavy cross-document
referencing — F0-4 to `requirements.md` and the interviews, F0-5 to F0-4, the ADRs to all
three. The same failure mode transfers directly: a reference that resolves to a real
section which does not contain the claim.

**Applies to F0-4, F0-5 and the ADRs.** Every cross-document reference is read at the
target before it is written, and the review pass spot-checks substance rather than only
running the mechanical check. The mechanical check stays; it is a floor, not a verdict.

### C2-02 — Open decision OD-02 is an input to F0-4

Recorded in full in `../product/requirements.md` §1.1. In short: unifying the
`governance-requests` endpoint decided the control surface, not the model. Access grants
expire; hiding decisions do not. Whether they are one aggregate or two is F0-4's to settle,
and the unified endpoint stands either way — but the four-eyes rule must remain enforced in
exactly one place regardless of how the model splits.

### C2-03 — Open decision OD-01 remains open through block 2

Read-model freshness on promotion. Owed to an emergent ADR in block 3, not to F0-4. F0-4
and F0-5 must not quietly assume a resolution: if the A↔B contract in F0-5 requires one of
the four options on the table, that is a finding to raise, not a decision to make in
passing.

## 4. Block 1 outcome

| Deliverable | Status |
|---|---|
| F0-1 — scenario, source systems, four interviews | Closed |
| F0-2 — requirements, traceability, endpoint inventory | Closed |
| F0-3 — quantified NFRs with provenance | Closed |
| Diagram 1 — system context | Closed |
| Diagram 2 — capability map and user journey | Closed |

45 requirements, 44 firm and 1 provisional. 29 endpoints, no orphans in either direction.
46 NFRs, none measured. 6 conflicts, 5 resolved and 1 recorded open. 5 requirements
rejected or deferred with reasons. 2 open decisions carried forward.
