# Diagram 8 — State Machines

**Question this diagram answers:** what states can a batch and a run be in, and which
transitions does the model refuse?

**Scope.** Two machines: StagingBatch and Run. The export lifecycle of REQ-A-15 is a storage
lifecycle rather than a work lifecycle and is documented in prose in `aggregates.md` §2.2.

> Companion files: `aggregates.md` (the invariants these machines enforce),
> `aggregate-model.md` (diagram 9), `../product/ubiquitous-language.md`.

---

## 1. StagingBatch

```mermaid
stateDiagram-v2
    direction LR

    [*] --> open

    open --> staging : first record accepted
    staging --> validating : close requested
    validating --> validated : all rules evaluated
    validated --> committing : commit requested
    committing --> committed : atomic commit succeeds

    open --> aborting : abort requested
    staging --> aborting : abort requested
    validating --> aborting : abort requested
    validated --> aborting : abort requested
    committing --> aborting : abort requested
    open --> aborting : close window elapsed
    staging --> aborting : close window elapsed

    aborting --> aborted : staged data released

    staging --> failed : unrecoverable error
    validating --> failed : unrecoverable error
    committing --> failed : unrecoverable error

    committed --> [*]
    aborted --> [*]
    failed --> [*]
```

### 1.1 States

| State | Terminal | Meaning |
|---|---|---|
| `open` | no | Opened against one source system and one target dataset version. No records yet |
| `staging` | no | Accepting records into isolation. Nothing is visible to any query path |
| `validating` | no | Rules are being evaluated. No further records accepted |
| `validated` | no | Rules evaluated. Findings recorded per rule. Not yet visible |
| `committing` | no | The atomic commit is in flight |
| `committed` | **yes** | Wholly visible. Irreversible |
| `aborting` | no | Staged data is being released |
| `aborted` | **yes** | No trace remains. Carries a reason |
| `failed` | **yes** | Ended on an unrecoverable error. Nothing is visible |

### 1.2 Illegal transitions

Rejected, not coerced into the nearest legal transition.

| # | Illegal | Why | Trace |
|---|---|---|---|
| SB-X1 | Accepting a record in any state other than `open` or `staging` | A record offered after close has no defined place in the batch's rule evaluation | INV-SB-04, REQ-B-01 |
| SB-X2 | Any exit from `committed`, `aborted` or `failed` | Terminal means terminal. Commit in particular has no inverse | INV-SB-06, REQ-B-03 |
| SB-X3 | Partial visibility in any state other than `committed` | The half-loaded table is the failure mode this machine exists to eliminate | INV-SB-02, REQ-B-03, REQ-B-04 |
| SB-X4 | `validating` or later reached without passing through `staging` | A batch with no records is not a batch that validated; it is a batch that was never used | INV-SB-01, INV-SB-04 |
| SB-X5 | `committing` reached from anywhere other than `validated` | Committing unvalidated data is the atomicity guarantee without the correctness one | INV-SB-03, REQ-B-05 |

### 1.3 The close window

A batch that has not committed when its close window elapses ends `aborted` with reason
`window-expired`. **There is no separate expired state.** A missed window is not a distinct
outcome from an abort: in both cases the staged data is released and nothing is visible, and
inventing a second terminal state for the same outcome would give the model two ways to say
one thing. The reason field carries the difference, which is where a difference of cause and
not of effect belongs.

Traced to INV-SB-10, REQ-B-04, NFR-09, NFR-10.

### 1.4 On `failed`

`failed` is entered from the three states in which work executes: `staging`, `validating` and
`committing`. It is distinct from `aborted` in cause, not in effect — an abort is requested,
a failure is not — and identical in what a caller sees, which is nothing.

---

## 2. Run

```mermaid
stateDiagram-v2
    direction LR

    [*] --> queued

    queued --> running : scheduled, snapshot pinned
    running --> succeeded : artifacts produced
    running --> failed : execution error
    queued --> cancelling : cancellation requested
    running --> cancelling : cancellation requested
    cancelling --> cancelled : resources released

    succeeded --> [*]
    failed --> [*]
    cancelled --> [*]
```

### 2.1 States

| State | Terminal | Meaning |
|---|---|---|
| `queued` | no | Accepted, snapshot identifier fixed, engine version and parameters recorded. Not yet executing |
| `running` | no | Executing against the pinned snapshot |
| `succeeded` | **yes** | Result artifacts produced and visible. Replayable byte-identically |
| `failed` | **yes** | Execution error. No artifacts visible |
| `cancelling` | no | Cancellation requested. Resources being released |
| `cancelled` | **yes** | Resources released. No partial results visible |

### 2.2 Illegal transitions

| # | Illegal | Why | Trace |
|---|---|---|---|
| RUN-X1 | Cancelling a run in any terminal state — `succeeded`, `failed` or `cancelled`. A terminal run is the **only** run that cannot be cancelled | There is nothing left to cancel, and accepting the request would imply an artifact could be withdrawn | INV-RUN-07, REQ-B-10 |
| RUN-X2 | Any exit from `succeeded`, `failed` or `cancelled` | Terminal means terminal | INV-RUN-04, REQ-B-08 |
| RUN-X3 | Artifacts visible from a run that is not `succeeded` | A partial result presented as a result is the reproducibility failure C-05 forbids | INV-RUN-05, REQ-B-08 |
| RUN-X4 | Changing the pinned snapshot, engine version or parameters after `queued` | The four evidence elements are captured at start by the system, not chosen later | INV-RUN-01, INV-RUN-02, REQ-B-07 |
| RUN-X5 | `running` reached more than once for the same run identifier | A rerun is a new run. Re-entering `running` would make the recorded provenance ambiguous | INV-RUN-03, REQ-B-09 |

Cancellation is available from both non-terminal states, `queued` and `running`. REQ-B-10
does not qualify the state, and a queued run that cannot be cancelled would force an operator
to wait for work to start before stopping it. The only bar is terminality, per RUN-X1.

### 2.3 Promotion is not a run state

There is no `promoted` node in this machine, and a promoted run stays `succeeded`.

Promotion creates an **OfficialFigure** aggregate (`aggregates.md` §4.2). Modelling it as a
run state would put a governance decision inside an execution lifecycle, and would give the
approver's identity, basis and timestamp nowhere to live except as fields on a job. It would
also make INV-OF-05 — at most one OfficialFigure per run — a rule about a state transition
rather than about the existence of a record, which is a weaker thing to enforce.

Traced to INV-OF-01, REQ-B-11.

---

## 3. What the two machines share

| Property | StagingBatch | Run |
|---|---|---|
| Terminal states | 3 — `committed`, `aborted`, `failed` | 3 — `succeeded`, `failed`, `cancelled` |
| Exactly one success terminal | `committed` | `succeeded` |
| Requested ending | `aborting` to `aborted` | `cancelling` to `cancelled` |
| Unrequested ending | `failed` | `failed` |
| Nothing visible before the success terminal | INV-SB-02 | INV-RUN-05 |

The symmetry is not decorative. Both are units of work whose partial output must never be
mistaken for output, and both were built from the same stakeholder complaint: INT-04 §8
describes a batch that half-loads and leaves somebody to work out what to delete.

---

## 4. Irreversible transitions

Four acts in this model have no inverse anywhere. Everything else can be undone, retried or
superseded. These cannot.

| # | Irreversible act | Where | Trace |
|---|---|---|---|
| IRR-1 | **Batch commit.** Once a batch is `committed`, its data is visible and no operation withdraws it. A correction is a new batch | StagingBatch, `committing` to `committed` | INV-SB-03, INV-SB-06, REQ-B-03 |
| IRR-2 | **Artifacts of a succeeded run.** Once produced, they are never edited. A correction is a new run against a new snapshot | Run, `running` to `succeeded` | INV-RUN-09, REQ-B-09 |
| IRR-3 | **Creation of an OfficialFigure.** Immutable at creation. A correction is a new figure, never an edit, and at most one exists per run | Calculation context, outside both machines | INV-OF-04, INV-OF-05, REQ-B-11 |
| IRR-4 | **Append to an AuditChain.** An AuditEvent is never updated and never deleted. This is the property that makes the chain evidence rather than a log | Governance context, outside both machines | INV-AC-04, REQ-B-15 |

Two of the four sit outside both diagrams above. They are listed here anyway because the
question "what cannot be taken back" is answered once for the whole model or not at all.
