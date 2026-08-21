# Phase 0 — Block 2 Self-Audit

> Verifiable by a third party who did not see the conversation. Four parts, per the master
> plan: count table, literal command output, qualitative declarations, files touched.
>
> **The master plan is the single source of method.** No rule is restated here.
>
> **Status: partial.** This file covers **sub-step 2a** only — `F0-5` (bounded contexts,
> ubiquitous language, aggregates) and diagrams 8 and 9. Rows owed to sub-step 2b are marked
> `pending 2b` and are completed when 2b closes. Block 2 is not closed by this file.
>
> Block 1 is closed; see `F0-block1-audit.md`.

---

## Part (a) — Counts

| Check | Expected | Result |
|---|---|---|
| Aggregates with declared invariants | total of total | **12 of 12** — **41 invariants** after the invariant audit, every one traced. The audit examined 90 declared rules and reclassified 49 that failed the invariant test; all 49 stay in the file under their aggregate, with traces intact. See c.7 |
| Aggregates appearing in diagram 9 | total of total | **12 of 12** roots, plus the 3 internal parts (DatasetVersion, ExportManifest, AuditEvent) and 1 read model, for 16 boxes |
| Ubiquitous language terms used in at least one aggregate or contract | total of total | **50 of 50** — all 50 used in `architecture/aggregates.md` or `architecture/context-map.md`. Contract usage is `pending 2b` and adds nothing to this row |
| Block 1 requirements covered by an aggregate or contract | total of total | **34 of 45** by an aggregate. The remaining 11 are `pending 2b`: REQ-A-04, A-08, A-09, A-11 (read-path properties of a projection) and REQ-X-01, X-02, X-05, X-06, X-07, X-08, X-09 (platform-wide properties). Neither group has an aggregate to attach to |
| Inventory endpoints assigned to a bounded context | total of total | **29 of 29** — Catalog 10, Export 4, Ingestion 5, Calculation 5, Governance 5 |
| State machines with terminal states and illegal transitions declared | total of total | **2 of 2** — StagingBatch (3 terminal, 5 illegal), Run (3 terminal, 5 illegal) |
| Contract events with a versioned schema | total of total | **pending 2b** |
| Transcription ADRs written / planned | written of planned | **pending 2b** — 0 of 5 written, none due in 2a |
| Open decisions closed in this block / carried | closed and carried, both named | **closed: OD-02. Carried: OD-01 (block 3), OD-03 (block 3), OD-04 (block 3)** |

### a.1 Aggregate roots by context

| Context | Service | Roots | Invariants | Reclassified | Rules declared |
|---|---|---|---|---|---|
| Catalog | A | 1 — Dataset | 5 | 5 | 10 |
| Export | A | 1 — Export | 4 | 5 | 9 |
| Ingestion | B | 3 — StagingBatch, Snapshot, CorpusDocument | 9 | 11 | 20 |
| Calculation | B | 2 — Run, OfficialFigure | 8 | 8 | 16 |
| Governance | B | 5 — GovernanceRequest, AccessGrant, HidingDecision, PolicyVersion, AuditChain | 15 | 20 | 35 |
| **Total** | — | **12** | **41** | **49** | **90** |

Every one of the 12 roots keeps at least one invariant, so the row above stays 12 of 12. The
thinnest are Snapshot, CorpusDocument and PolicyVersion at one each; the reason in each case
is recorded next to the aggregate.

### a.2 Open decisions after 2a

| ID | Status | Owed to |
|---|---|---|
| OD-01 | open, carried | block 3. Not resolved here, and not resolved in passing |
| OD-02 | **closed in 2a** | resolved in `architecture/aggregates.md` §5.0 |
| OD-03 | **raised in 2a**, open, carried | block 3 |
| OD-04 | **raised in 2a**, open, carried | block 3. The design decision is taken and recorded in `product/requirements.md` §1.1 and `architecture/context-map.md` §6; the requirement that closes it is not written |

### a.3 Artifacts marked provisional after 2a

| Artifact | Pending | Marked in |
|---|---|---|
| REQ-A-16 | OD-01 | its own row, `product/requirements.md` §2 |
| NFR-25 | OD-01 | its own row, `product/nfrs.md` §5 |
| NFR-26 | OD-01 | its own row, `product/nfrs.md` §5 |
| REQ-A-02 | OD-03 | its own row, `product/requirements.md` §2 |
| REQ-A-03 | OD-03 | its own row, `product/requirements.md` §2 |
| Dataset aggregate | OD-03 | `architecture/aggregates.md` §1.1 |

Three pending OD-01, unchanged from block 1. Three added pending OD-03.

---

## Part (b) — Verification command output

Run from the repository root, after every file in part (d) was written.

```
$ grep -rniE "[retired-names pattern, see method, section 14.5]" docs/
(no output)                                                          exit 1

$ LC_ALL=C.UTF-8 grep -rnP "[accented-character class, see method, section 14.5]" docs/
(no output)                                                          exit 1

$ grep -rnoE "INT-0[0-9] §[0-9]+" docs/ | grep -E "§[0-9]*[13579]$"
(no output)                                                          exit 1

$ grep -rnEi "^\| NFR-[0-9]+.*(measured|observed|benchmark)" docs/product/nfrs.md
(no output)                                                          exit 1

$ grep -E "^\| \*?\*?NFR-[0-9]+" docs/product/nfrs.md \
    | grep -oE "\[(business|regulatory|engineering)\]" | sort | uniq -c
     16 [business]
     25 [engineering]
      5 [regulatory]
                                                                     exit 0

$ grep -rniE "[tool-trace pattern, see method]" docs/
(no output)                                                          exit 1
```

**Row 6 is the tool-trace check, and it must return zero.** It is a permanent row of the
method from this block onwards, not a one-off. No file in this repository names an assistant
tool, and none carries an attribution line. The repository records what was decided and why;
who or what typed it is not part of the record and would be the only line in it that no
reader could act on.

The first four return zero, as required, and so does the sixth. The fifth sums to **46**, as
required: 16 + 25 + 5 = 46. It is unchanged from block 1 because 2a adds no NFR.

**Why three patterns are not pasted verbatim.** Rows 1, 2 and 6 search `docs/` recursively,
and this file is inside `docs/`. Pasting any of the three literally would plant the very
string its check searches for, and the report would fail the check it reports on. Row 6 is
the sharpest case: its alternation is a list of tool names, and writing them here is exactly
the trace it exists to find. The third pattern is pasted literally and is safe: written out,
its character classes do not satisfy themselves.

All six patterns as executed live in the master plan, section 14.5.

---

## Part (c) — Qualitative declarations

### c.1 New names introduced (R-07)

Thirteen, all introduced by this sub-step. One name was frozen and is not renamed, and one
umbrella term was adopted rather than invented.

| # | Name | Kind | First defined in |
|---|---|---|---|
| 1 | StagingBatch | aggregate root | `architecture/aggregates.md` §3.1 |
| 2 | Snapshot | aggregate root | §3.2 |
| 3 | CorpusDocument | aggregate root | §3.3 |
| 4 | Run | aggregate root | §4.1 |
| 5 | OfficialFigure | aggregate root | §4.2 |
| 6 | GovernanceRequest | aggregate root | §5.1 |
| 7 | AccessGrant | aggregate root | §5.2 |
| 8 | HidingDecision | aggregate root | §5.3 |
| 9 | PolicyVersion | aggregate root | §5.4 |
| 10 | AuditChain | aggregate root | §5.5 |
| 11 | AuditEvent | entity inside AuditChain | §5.5 |
| 12 | Export | aggregate root | §2.1 |
| 13 | ExportManifest | immutable value inside Export | §2.1 |

**Frozen, not renamed.** `Dataset`. The endpoints in `product/requirements.md` §5.1 already
use it, and renaming it would invalidate a closed inventory.

**Umbrella term.** `governed asset`, for Dataset plus CorpusDocument. It is not new: REQ-X-03
already uses it. It is recorded in `product/ubiquitous-language.md` §1 so that it has one
definition rather than being re-explained wherever a rule applies to both.

**Not counted as new names.** `DatasetVersion` appears in the model as an entity inside
Dataset and is named directly by INT-01 §8, so it is vocabulary the stakeholder supplied, not
a name this sub-step coined. The 13 above are the names nobody outside this repository has
said.

### c.2 Cross-references opened at the destination (R-06)

Every reference below was read at its target before being written, not inferred from its
identifier.

- **All 45 requirement rows** in `product/requirements.md` §2, §3 and §4, against the 90
  aggregate rules that cite them. This is how the coverage figure of 34 of 45 was produced; it
  was counted, not estimated. The figure is unaffected by the invariant audit: reclassified
  rules stay under their aggregate and keep their traces, so no requirement lost its coverage.
- **All 46 NFR rows** in `product/nfrs.md`, against the invariants citing NFR-06, NFR-07,
  NFR-08, NFR-09, NFR-10, NFR-11, NFR-14, NFR-15, NFR-18, NFR-23, NFR-24, NFR-25, NFR-27,
  NFR-28, NFR-29, NFR-30, NFR-31, NFR-32, NFR-33, NFR-35 and NFR-41.
- **All six conflict resolutions** C-01 to C-06 in §1. C-01 was read in full to confirm the
  senior-approver reading of INT-01 §24 over the document-owner reading of INT-02 §10; C-04
  and C-05 to confirm the manifest and regeneration invariants.
- **OD-01 and OD-02 in full.** OD-02's two binding constraints — the unified endpoint stands,
  and the four-eyes rule is enforced in exactly one place — were checked against the
  three-aggregate resolution rather than assumed compatible with it.
- **All four interview transcripts in full**, not only the six turns the plan pre-verified.
  Every turn cited in `product/ubiquitous-language.md` was read at the transcript before the
  definition was written. The 36 cited turns are all even (R-03).
- **The endpoint inventory** in §5.1 and §5.2, row by row, to assign all 29 to a context.
- **`product/source-systems.md` §2.2**, to confirm that S-19, S-20 and S-22 carry the
  continuous-stream profile and that S-21 and S-23 carry the calendar-driven document burst
  profile. The design decision under OD-04 depends on this and the four-versus-five split would
  otherwise have been mis-stated.
- **INT-02-D02** in `product/requirements.md` §6, for the constraint that the data model must
  not foreclose entity-scoped partitioning. This is the second reason the AuditChain is
  entity-scoped, and it was read rather than paraphrased from memory.
- **`architecture/capability-map.md`**, for file and Mermaid conventions only. No claim in
  the new files depends on it.
- **`architecture/structurizr/workspace.dsl`**, read and deliberately not edited.

### c.3 Conventions inferred

Nothing in the repository stated these. They were taken from existing files and are recorded
so the next sub-step follows the same ones rather than inventing rivals.

| # | Convention | Inferred from |
|---|---|---|
| 1 | File header: `# Title`, then a blockquote carrying the deliverable identifier, companion files and the one-line question the file answers, then a horizontal rule, then numbered sections | `architecture/capability-map.md`, `product/nfrs.md`, `product/requirements.md` |
| 2 | Rules that govern a whole file live in the opening blockquote, not in a numbered section | `product/requirements.md`, `product/nfrs.md` |
| 3 | Mermaid: fenced ` ```mermaid `, every label quoted, `<br/>` for line breaks, `classDef` and `style` at the end of the block | `architecture/capability-map.md` |
| 4 | Diagram palette: `#1f3c5c` for the subject, `#4a6fa5` for actors, `#eef3f9` for the discovery half, `#f6f0ee` for the control half, `#8a5a44` for external | `architecture/capability-map.md`, `structurizr/workspace.dsl` |
| 5 | A provisional artifact is marked inline, in bold, at the end of its own row, naming the open decision | REQ-A-16 |
| 6 | An open-decision entry runs **The question** / **Why it is open** / **What a resolution must satisfy** / **Owed to** | OD-01, OD-02 |
| 7 | Every table that enumerates a closed set ends in a bold **Total** row | `product/nfrs.md` §10, `product/source-systems.md` §1.1 |
| 8 | Invariant identifiers `INV-<AGG>-nn`, scoped per aggregate | **No precedent.** Newly established by this sub-step |

### c.4 Deviations, with reason

**D-1 — Twelve aggregate roots, not thirteen.** The design decision enumerates the aggregates
per context: Catalog 1, Export 1, Ingestion 3, Calculation 2, Governance 5. That sums to
**12**, and the same decision explicitly makes DatasetVersion an entity, ExportManifest a
value and AuditEvent an entity appended inside AuditChain — so none of the three is a root.
Thirteen is the count of *new names* in the naming decision, which includes ExportManifest
and AuditEvent. The enumeration was written as specified and the count was recomputed rather
than carried; no thirteenth aggregate was invented to make a summary line hold. Reported
rather than silently reconciled.

**D-2 — Entry edges into the batch `failed` state were inferred.** The specified machine names
`failed` as a state and as terminal, and names no transition into it. It is drawn from
`staging`, `validating` and `committing` — the three states in which work executes and can
therefore fail. Recorded here because it is the one place in diagram 8 not fully determined
by the specification.

**D-3 — Run cancellation source states were widened after the first pass.** The machine as
first specified allowed cancellation only from `running`. It now allows it from both
non-terminal states:

```
queued  -> cancelling -> cancelled
running -> cancelling -> cancelled
```

**Reason.** REQ-B-10 does not qualify the state a run must be in to be cancelled, and a
queued run that cannot be cancelled is a defect: it forces an operator to wait for work to
start before being able to stop it, which is the opposite of what cancellation is for.
Terminal states and every other transition are unchanged. The illegal-transition list now
bars cancellation on exactly one ground, terminality (RUN-X1), rather than on two.

Recorded as a deviation because it changes a specification that had already been written and
committed, not because the widened machine is in doubt. It closes what was c.5 finding 4 in
the first pass; three findings remain.

**D-6 — OD-04 was reopened after being recorded as closed.** The first pass marked OD-04
closed on the strength of the design decision: Service B ingests all 23 source systems. That
was wrong, and the correction is that OD-04 is **open and carried to block 3**.

**Reason.** A traceability gap is not closed by deciding the design. It closes when the
requirement exists, with a backward trace to an interview turn or a declared `[engineering]`
origin, and a named verifying test. No `REQ-` identifier covers document intake, and that
requirement is owed to block 3. Marking the decision closed would mean nobody opens it again
there, and the gap would survive into implementation as a capability the platform has and no
test verifies — which is the precise failure the closure rules at the top of
`product/requirements.md` exist to prevent.

The design decision is not withdrawn. It stays recorded inside the open entry, under the
heading `Design decision already taken`, so block 3 inherits it and has only to write the
missing requirement. Six references across four files were made consistent with the reopening.

**D-7 — 49 of 90 declared invariants were reclassified.** Full account in c.7.

**D-4 — Diagram 9 is drawn as two Mermaid blocks.** The audit-append fan-in is five edges from
four contexts into one node. Drawn on the main map it obscures the twelve aggregates the map
exists to show. Both blocks are diagram 9 and both appear in
`architecture/aggregate-model.md`.

**D-5 — The three search endpoints are assigned to the Catalog context.** A read model owns no
endpoints, so A-08, A-09 and A-10 could not be assigned to "Search". They are assigned to the
context that hosts the projection they read. Stated at `architecture/context-map.md` §5.1 so
the assignment is not mistaken for a claim that search is a bounded context.

### c.5 Findings raised, not decided

Three. Each is a place where an artifact written here touches something undecided. None was
resolved in passing. A fourth, cancelling a queued run, was decided rather than carried and
is recorded as deviation D-3.

1. **REQ-B-14 across the service boundary.** An audit event must be written in the same
   transaction as the action it records. Inside Service B that is local. From Service A it
   cannot be, without the distributed transaction the service split exists to avoid. What
   mechanism gives Service A the same guarantee is a contract question, owed to sub-step 2b.
   Recorded at `architecture/context-map.md` §3.1.
2. **OD-01 is bounded but not closed.** INV-OF-05 — at most one OfficialFigure per run —
   guarantees that a repeated promotion is rejected rather than producing a second approval
   record, which is the governance consequence OD-01 describes. It does nothing about the
   promoting user seeing a stale catalog, which is the decision itself. Stated at
   `architecture/aggregates.md` §4.2.
3. **OD-04 has a design decision and no requirement, and therefore stays open.** No `REQ-`
   identifier covers document intake. REQ-A-08 and REQ-A-10 presuppose an ingested corpus and
   NFR-23 sizes it, but nothing asks for the intake. A requirement was **not** added, because
   adding one in block 2 with no elicitation trace is precisely the failure the closure rules
   in `product/requirements.md` prevent. Carried to block 3; see deviation D-6.

### c.6 What was deliberately not done

- **OD-01 was not resolved**, and no artifact here assumes a resolution. Where the promotion
  event is drawn (`architecture/aggregate-model.md` §4.1, E-2), the edge is drawn and the
  freshness guarantee is named as open.
- **`product/requirements.md` §7 was not touched.** Its rows describe block 1 and remain true
  as written: two open decisions were carried *out of block 1*, and three items were marked
  provisional pending OD-01. OD-03, OD-04 and the two new provisional markings belong to
  block 2 and are counted in part (a) of this file instead.
- **`docs/decisions/` was not created.** The five transcription ADRs are sub-step 2b.
- **`architecture/structurizr/workspace.dsl` was not edited.** Its container block is
  reserved for diagram 3, which is sub-step 2b. It was read to confirm no view or container
  in it contradicts the five contexts; none does, because it declares one view and no
  containers.

### c.7 The invariant audit

The first pass declared 90 rules across 12 aggregates and called all 90 invariants. Averaging
7.5 per aggregate, that was too many for the word to still mean anything. Each was tested
against one question: **can this ever be false in a persisted state of this aggregate, and can
the aggregate check it itself, at every write, from data inside its own boundary?**

**Result: 41 are invariants. 49 are not.** Nothing was deleted, nothing was renumbered. Each
reclassified rule keeps its text and its traces, stays under the aggregate it was written for,
in a subsection named for its actual class, and takes a prefix that says what it is.

| From | To | Class | Count |
|---|---|---|---|
| `INV-` | `APP-` | application rule | 18 |
| `INV-` | `XAG-` | cross-aggregate or cross-context rule | 22 |
| `INV-` | `NFT-` | non-functional target | 8 |
| `INV-` | `DSN-` | design constraint | 1 |
| **Total reclassified** | — | — | **49** |
| Retained as `INV-` | — | invariant | 41 |
| **Declared rules** | — | — | **90** |

**All 12 aggregates were affected.** Every one had at least one reclassified rule; the range
runs from 3 (StagingBatch, Run, AccessGrant, HidingDecision, Snapshot) to 5 (Dataset, Export,
CorpusDocument, OfficialFigure, GovernanceRequest, AuditChain).

**The input-validation class stayed empty, and that is a finding.** Not one of the 90
described a malformed request. Every rule was written against a `REQ-`, `NFR-` or `C-` trace,
so the file never contained request-shape checking to begin with. The class is defined in
`architecture/aggregates.md` §0.1 and left at zero rather than dropped, so a later reader can
see it was tested for.

**One rule fitted none of the four classes.** `DSN-AC-07`, the extension seam for external
timestamp anchoring left behind by INT-03-D01, is satisfied or violated at design time and at
no write. A fifth class was opened for it rather than filing it under the nearest wrong one.
Reported rather than forced.

**Verdict on the two rules flagged in review. Both confirmed.**

- **INV-PV-05** — a latency budget for an authorization decision. **Confirmed: not an
  invariant.** It is now `NFT-PV-05`. A latency target is measured, not checked at a write,
  and the number already lives in `product/nfrs.md` as NFR-07 and NFR-08.
- **INV-RUN-08** — state changes observable as a live stream with backpressure. **Confirmed:
  not an invariant.** It is now `APP-RUN-08`. It is a delivery property of endpoint B-10. A
  Run sitting in the database is neither observable nor unobservable.

**Two consequential reclassifications, called out so they are not mistaken for weakening.**
`XAG-OF-02`, that the promoter is not the run's executor, and `XAG-GR-04`, segregation of
duties on approval, are the two controls an examiner tests first (INT-02 §20, §22). Both moved
because evaluating them needs data outside the aggregate — the Run's executor, and entitlement
facts. Where a rule is enforced and how much it matters are different questions. Traces,
verifying tests and priorities are untouched, and the four-eyes rule is still enforced in
exactly one place, which is the constraint OD-02 set.

**Belongs in another file, flagged and not moved (per the audit method).** Three rules state
retention periods that `product/nfrs.md` already carries: `NFT-CD-06` (NFR-28, NFR-29),
`NFT-OF-07` (NFR-30) and `NFT-AC-06` (NFR-28, NFR-31). Two more, `NFT-EX-08` (NFR-15) and
`NFT-SB-08`, `NFT-SB-09` (NFR-18, NFR-11), state resource and isolation budgets that live
there too. They are duplication, not contradiction; each was checked against its NFR row and
agrees with it. Whether they stay as pointers or are cut is a decision for whoever consolidates
`nfrs.md`, and this pass did not take it.

**How this defect was found.** Not by any command in the method. By applying a definition to
90 rows one at a time.

### c.8 What OD-03 reveals about block 1

OD-03 is a **lifecycle-completeness defect**: the `approved` state is exposed by REQ-A-02 and
REQ-A-03 and required by INT-01 §8, and no operation in the endpoint inventory produces it.

The block 1 coverage check reported no unrepresented findings and **was correct on its own
terms**. It measured *forward coverage*: that every requirement reaches an endpoint and a
named test. It did not measure *lifecycle completeness*: that every state an aggregate can be
in has an operation that puts it there. Those are different properties, and a matrix that is
complete on the first can be silent on the second.

This class of defect is not detected by any command in the method. It was found by writing the
aggregate — the same way the tool-attribution trace was found by reading, and the same way the
49 misclassified invariants in c.7 were found by applying a definition row by row. The
mechanical checks confirm the shape of an artifact; they have never confirmed its substance,
and three separate defects in this block came from the substance.

Recorded so that a later reader knows the class exists, and so that **block 3 checks lifecycle
completeness on every state machine it touches**: for each state, which named operation
produces it.

**No rework of block 1 is implied.** Its coverage check stands as written and its rows remain
true.

---

## Part (d) — Files touched

### d.1 Created

| File | Contents |
|---|---|
| `docs/architecture/context-map.md` | Five bounded contexts, what is not one and why, ten relationships, the Catalog / Ingestion ownership split, all 29 endpoints assigned, OD-04 |
| `docs/architecture/aggregates.md` | 12 aggregate roots, 90 declared rules — 41 invariants and 49 reclassified — the OD-02 resolution, the export lifecycle in prose, the AuditChain scope argument, requirement coverage |
| `docs/product/ubiquitous-language.md` | 50 terms, one definition each, 36 citing an interview turn |
| `docs/architecture/state-machines.md` | Diagram 8 — StagingBatch and Run, terminal states, illegal transitions, the four irreversible acts |
| `docs/architecture/aggregate-model.md` | Diagram 9 — the aggregate map, mutability register, cross-context references by identifier, event flows |
| `docs/plan/F0-block2-audit.md` | This file |

### d.2 Edited

| File | Edit |
|---|---|
| `docs/product/requirements.md` | §1.1: OD-02 marked resolved; OD-03 added, open; OD-04 added, open, carrying its design decision. §2: REQ-A-02 and REQ-A-03 marked provisional pending OD-03, each in its own row. All edits additive. Nothing was rewritten, reordered or removed |

### d.3 Explicitly not changed

| File | Why |
|---|---|
| `docs/product/requirements.md` §7 | Coverage check. Its rows describe block 1 and remain true |
| `docs/architecture/structurizr/workspace.dsl` | Diagram 3 is sub-step 2b; the container block stays reserved |
| `docs/product/nfrs.md` | 2a adds no NFR and changes none. The provenance sum stays 46 |
| `docs/product/scenario.md`, `docs/product/source-systems.md` | Read as sources. No claim in them changed |
| `docs/product/interviews/int-01` to `int-04` | Read in full as sources. A transcript is not edited |
| `docs/architecture/capability-map.md` | Read for file and Mermaid conventions only |
| `docs/plan/F0-block1-audit.md` | Block 1 is closed. A closed audit is not amended by a later block |
| `docs/decisions/` | Not created. Sub-step 2b |

---

## Part (e) — Owed to sub-step 2b

Recorded so 2b starts from a list rather than from a reread.

| # | Item |
|---|---|
| 1 | `F0-6` — the A-to-B service contract |
| 2 | Event schemas, versioned, for E-1, E-2 and E-3 of `architecture/aggregate-model.md` §4.1 |
| 3 | The five transcription ADRs |
| 4 | Diagram 3 — containers, into `architecture/structurizr/workspace.dsl` |
| 5 | The transactional mechanism for REQ-B-14 across the service boundary, per c.5 finding 1 |
| 6 | The 11 requirements of part (a) not covered by an aggregate |
| 7 | The two count rows in part (a) marked `pending 2b`, and this file completed and closed |
