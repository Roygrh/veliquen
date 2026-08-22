# Phase 0 — Block 2 Self-Audit

> Verifiable by a third party who did not see the conversation. Four parts, per the master
> plan: count table, literal command output, qualitative declarations, files touched.
>
> **The master plan is the single source of method.** No rule is restated here.
>
> **Status: complete. Block 2 is closed by this file.**
>
> It covers both sub-steps. **2a** produced `F0-5` — bounded contexts, ubiquitous language,
> aggregates — and diagrams 8 and 9. **2b** produced `F0-6` — the A-to-B service contract and
> its event schemas — the five transcription ADRs, and diagram 3. No row is left `pending`.
>
> Block 1 is closed; see `F0-block1-audit.md`. Five open decisions are carried into block 3:
> OD-01, OD-03, OD-04, OD-05, and the findings of c.9.

---

## Part (a) — Counts

| Check | Expected | Result |
|---|---|---|
| Aggregates with declared invariants | total of total | **11 of 11** — **40 invariants**, every one traced. 2a examined 90 declared rules and reclassified 49 that failed the invariant test; 2b demoted PolicyVersion from aggregate to reference data, moving one more. All 50 non-invariants stay in the file under their aggregate, traces intact. See c.7 and c.9 |
| Aggregates appearing in diagram 9 | total of total | **11 of 11** roots, plus 3 internal parts (DatasetVersion, ExportManifest, AuditEvent), 1 read model and 1 item of reference data (PolicyVersion), for 16 boxes |
| Ubiquitous language terms used in at least one aggregate or contract | total of total | **50 of 50** — every term used in `architecture/aggregates.md`, `architecture/context-map.md`, `architecture/service-contract.md` or `architecture/event-schemas.md` |
| Block 1 requirements covered by an aggregate or contract | total of total | **37 of 45** — 34 by an aggregate, 3 more by the contract: REQ-X-01 (§6), REQ-X-05 (§3.5 F-3), REQ-X-06 (`event-schemas.md` §8). The remaining 8 are single-service runtime properties that neither an aggregate nor a boundary contract can carry: REQ-A-04, A-08, A-09, A-11, REQ-X-02, X-07, X-08, X-09. Each is verified by the named test already recorded against it |
| Inventory endpoints assigned to a bounded context | total of total | **29 of 29** — Catalog 10, Export 4, Ingestion 5, Calculation 5, Governance 5 |
| State machines with terminal states and illegal transitions declared | total of total | **2 of 2** — StagingBatch (3 terminal, 5 illegal), Run (3 terminal, 5 illegal) |
| Contract events with a versioned schema | total of total | **5 of 5**, all at v1 — 4 from B to A, 1 from A to B. Compatibility rule V-1 to V-5 in `architecture/event-schemas.md` §8 |
| Transcription ADRs written / planned | written of planned | **5 of 5** — ADR-0001 to ADR-0005, all `Accepted` |
| Open decisions closed in this block / carried | closed and carried, both named | **closed: OD-02. Carried: OD-01, OD-03, OD-04, OD-05 — all to block 3** |
| Containers in diagram 3 mapped to a bounded context or a read model | total of total | **7 of 7** — 4 in Service A, 2 in Service B, 1 shared transport |
| Deferred register items placed in an ADR | total of total | **2 of 2** — INT-03-D01 in ADR-0002, INT-02-D02 in ADR-0004 |

### a.1 Aggregate roots by context

| Context | Service | Roots | Invariants | Reclassified | Rules declared |
|---|---|---|---|---|---|
| Catalog | A | 1 — Dataset | 5 | 5 | 10 |
| Export | A | 1 — Export | 4 | 5 | 9 |
| Ingestion | B | 3 — StagingBatch, Snapshot, CorpusDocument | 9 | 11 | 20 |
| Calculation | B | 2 — Run, OfficialFigure | 8 | 8 | 16 |
| Governance | B | 4 — GovernanceRequest, AccessGrant, HidingDecision, AuditChain | 14 | 20 | 35 |
| **Total** | — | **11** | **40** | **49** | **90** |

Governance also holds **PolicyVersion** as reference data, carrying `REF-PV-02`. Its row is
the 90th: 40 invariants, 49 reclassified, 1 reference-data property.

Every one of the 11 roots keeps at least one invariant, so the row above stays 11 of 11. The
thinnest are Snapshot and CorpusDocument at one each; the reason in each case is recorded next
to the aggregate.

### a.2 Open decisions after block 2

| ID | Status | Owed to |
|---|---|---|
| OD-01 | open, carried | block 3. Not resolved in 2a or 2b, and not resolved in passing by the promotion event of `architecture/event-schemas.md` §4 |
| OD-02 | **closed in 2a** | resolved in `architecture/aggregates.md` §5.0 |
| OD-03 | **raised in 2a**, open, carried | block 3 |
| OD-04 | **raised in 2a**, open, carried | block 3. The design decision is taken and recorded in `product/requirements.md` §1.1 and `architecture/context-map.md` §6; the requirement that closes it is not written |
| OD-05 | **raised in 2b**, open, carried | block 3. The audit mechanism is recorded in `architecture/service-contract.md` §4; the gap between REQ-B-14's wording and any implementable design is not |

### a.3 Artifacts marked provisional after block 2

| Artifact | Pending | Marked in |
|---|---|---|
| REQ-A-16 | OD-01 | its own row, `product/requirements.md` §2 |
| NFR-25 | OD-01 | its own row, `product/nfrs.md` §5 |
| NFR-26 | OD-01 | its own row, `product/nfrs.md` §5 |
| REQ-A-02 | OD-03 | its own row, `product/requirements.md` §2 |
| REQ-A-03 | OD-03 | its own row, `product/requirements.md` §2 |
| Dataset aggregate | OD-03 | `architecture/aggregates.md` §1.1 |
| REQ-B-14 | OD-05 | its own row, `product/requirements.md` §3 |

Seven. Three pending OD-01, unchanged from block 1; three added in 2a pending OD-03; one added
in 2b pending OD-05.

### a.4 Sub-step 2b, counted separately

| Check | Expected | Result |
|---|---|---|
| Boundary flows specified | total of total | **3 of 3** — one synchronous (authorization decision), two asynchronous (domain events B to A, audit records A to B) |
| Synchronous failure modes with a stated behaviour | total of total | **7 of 7** — F-1 to F-7, `architecture/service-contract.md` §3.5. Every one resolves to deny |
| Events derived from an existing aggregate | total of total | **5 of 5**. No event was invented for symmetry; 5 candidates were considered and rejected with a reason recorded |
| Events consumed by a read model that needs them | total of total | **5 of 5**, derived read-model-first in `architecture/event-schemas.md` §1.1 |
| ADRs citing a `REQ-`, `NFR-` or interview turn | total of total | **5 of 5** |
| Clauses in the service contract carrying a requirement identifier | total of total | **all** — indexed in `architecture/service-contract.md` §7 |

---

## Part (b) — Verification command output

Run from the repository root, after every file in part (d) was written. Re-run unchanged at the
close of sub-step 2b, with the seven new files and the five edited ones in place.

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

$ comm -23 \
    <(grep -rhoE "\b(INV|APP|XAG|NFT|REF|DSN)-[A-Z]+-[0-9]+" docs/ --exclude-dir=plan | sort -u) \
    <(grep -hoE "^\| (INV|APP|XAG|NFT|REF|DSN)-[A-Z]+-[0-9]+ \|" \
        docs/architecture/aggregates.md | tr -d '| ' | sort -u)
(no output)                                                          exit 0
```

**Row 6 is the tool-trace check, and it must return zero.** It is a permanent row of the
method from this block onwards, not a one-off. No file in this repository names an assistant
tool, and none carries an attribution line. The repository records what was decided and why;
who or what typed it is not part of the record and would be the only line in it that no
reader could act on.

**Row 7 is the identifier-resolution check, and it must return zero.** It is permanent from
this block onwards. It resolves every internal rule identifier used anywhere in `docs/`
against the file that defines it, and prints any that does not resolve. It is the check that
would have caught defect G-03 the moment it was introduced, and its absence is why 43 stale
references survived a whole sub-step. At this run: **90 identifiers defined, 90 distinct
identifiers referenced, 0 unresolved.**

`docs/plan/` is excluded from row 7 by design, not by convenience. Retired identifiers live
there legitimately — c.7.1 is a table of them — and a check that flagged the historical record
would be a check nobody could keep green.

The first four return zero, as required, and so do the sixth and the seventh. The fifth sums
to **46**, as required: 16 + 25 + 5 = 46. It is unchanged from block 1, which added no NFR.

**Why three patterns are not pasted verbatim, and why the seventh is.** Rows 1, 2 and 6 search
`docs/` recursively, and this file is inside `docs/`. Pasting any of the three literally would
plant the very string its check searches for, and the report would fail the check it reports
on. Row 6 is the sharpest case: its alternation is a list of tool names, and writing them here
is exactly the trace it exists to find.

Rows 3 and 7 are pasted literally and both are safe, for two independent reasons each. Written
out, their character classes do not satisfy themselves — row 7's alternation is followed by
`)`, not by the `-[A-Z]+-[0-9]+` its own regex requires. And row 7 excludes `docs/plan/`, so it
does not read this file at all.

All seven patterns as executed live in the master plan, section 14.5.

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
   Recorded at `architecture/context-map.md` §3.1. **Discharged in 2b**, with a residue
   recorded as OD-05; see c.10.
2. **OD-01 is bounded but not closed.** APP-OF-05 — at most one OfficialFigure per run —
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

#### c.7.1 The full mapping — all 50 identifiers

**This table is the record.** `architecture/aggregates.md` states what each rule is; it no
longer states what any rule used to be called, because a design artifact declares what is and
an audit report narrates how it came to be. This is the only place the old identifiers
survive, and it is what lets a reader reconstruct the change from a commit history or an
older copy.

Rows 1 to 49 are the invariant audit of 2a. Row 50 is the PolicyVersion demotion of 2b,
recorded here so the mapping is in one table, and narrated in c.9.

| # | Was | Is now | Class |
|---|---|---|---|
| 1 | INV-DS-06 | XAG-DS-06 | cross-context rule |
| 2 | INV-DS-07 | APP-DS-07 | application rule |
| 3 | INV-DS-08 | APP-DS-08 | application rule |
| 4 | INV-DS-09 | XAG-DS-09 | cross-context rule |
| 5 | INV-DS-10 | XAG-DS-10 | cross-context rule |
| 6 | INV-EX-01 | APP-EX-01 | application rule |
| 7 | INV-EX-05 | XAG-EX-05 | cross-context rule |
| 8 | INV-EX-06 | APP-EX-06 | application rule |
| 9 | INV-EX-08 | NFT-EX-08 | non-functional target |
| 10 | INV-EX-09 | XAG-EX-09 | cross-context rule |
| 11 | INV-SB-08 | NFT-SB-08 | non-functional target |
| 12 | INV-SB-09 | NFT-SB-09 | non-functional target |
| 13 | INV-SB-10 | APP-SB-10 | application rule |
| 14 | INV-SN-02 | XAG-SN-02 | cross-aggregate rule |
| 15 | INV-SN-03 | XAG-SN-03 | cross-aggregate rule |
| 16 | INV-SN-04 | XAG-SN-04 | cross-aggregate rule |
| 17 | INV-CD-02 | APP-CD-02 | application rule |
| 18 | INV-CD-03 | XAG-CD-03 | cross-context rule |
| 19 | INV-CD-04 | XAG-CD-04 | cross-context rule |
| 20 | INV-CD-05 | APP-CD-05 | application rule |
| 21 | INV-CD-06 | NFT-CD-06 | non-functional target |
| 22 | INV-RUN-03 | APP-RUN-03 | application rule |
| 23 | INV-RUN-06 | APP-RUN-06 | application rule |
| 24 | INV-RUN-08 | APP-RUN-08 | application rule |
| 25 | INV-OF-01 | XAG-OF-01 | cross-aggregate rule |
| 26 | INV-OF-02 | XAG-OF-02 | cross-aggregate rule |
| 27 | INV-OF-05 | APP-OF-05 | application rule |
| 28 | INV-OF-06 | XAG-OF-06 | cross-context rule |
| 29 | INV-OF-07 | NFT-OF-07 | non-functional target |
| 30 | INV-GR-04 | XAG-GR-04 | cross-context rule |
| 31 | INV-GR-05 | XAG-GR-05 | cross-context rule |
| 32 | INV-GR-07 | XAG-GR-07 | cross-aggregate rule |
| 33 | INV-GR-08 | XAG-GR-08 | cross-aggregate rule |
| 34 | INV-GR-10 | APP-GR-10 | application rule |
| 35 | INV-AG-01 | XAG-AG-01 | cross-aggregate rule |
| 36 | INV-AG-03 | APP-AG-03 | application rule |
| 37 | INV-AG-06 | XAG-AG-06 | cross-aggregate rule |
| 38 | INV-HD-01 | XAG-HD-01 | cross-aggregate rule |
| 39 | INV-HD-04 | APP-HD-04 | application rule |
| 40 | INV-HD-05 | XAG-HD-05 | cross-context rule |
| 41 | INV-PV-01 | APP-PV-01 | application rule |
| 42 | INV-PV-03 | APP-PV-03 | application rule |
| 43 | INV-PV-04 | APP-PV-04 | application rule |
| 44 | INV-PV-05 | NFT-PV-05 | non-functional target |
| 45 | INV-AC-02 | XAG-AC-02 | cross-context rule |
| 46 | INV-AC-05 | APP-AC-05 | application rule |
| 47 | INV-AC-06 | NFT-AC-06 | non-functional target |
| 48 | INV-AC-07 | DSN-AC-07 | design constraint |
| 49 | INV-AC-08 | NFT-AC-08 | non-functional target |
| 50 | INV-PV-02 | REF-PV-02 | property of reference data — see c.9 |

**Totals, recomputed from the table above:** 18 `APP-`, 22 `XAG-`, 8 `NFT-`, 1 `DSN-`, 1
`REF-`. Sum 50. With the 40 invariants retained, 90 declared rules.

#### c.7.2 Prose that moved here from the design artifact

Three statements were true when the reclassification happened and are history rather than
current fact. They are recorded here and removed from `architecture/aggregates.md`:

- **The starting point.** The first pass of that file declared 90 rules and called all 90 of
  them invariants. The audit applied the definition to each and found 41 — later 40 — that
  met it.
- **Reclassification was never demotion.** A rule that moved to `APP-` or `XAG-` kept its
  text, its traces and its named verifying test. What changed was the answer to "who checks
  this", which the first pass had not asked. The artifact now states the enforcement point
  directly and has no reason to mention that it once stated something else.
- **The four PolicyVersion rules were never properties of the version.** They described the
  authorization decision, which is why they survived the demotion of the aggregate untouched:
  there was nothing about them that depended on PolicyVersion being an aggregate.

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

### c.9 PolicyVersion — the verdict, and why it was asked

Sub-step 2b opened with one question held over from the invariant audit: after 49
reclassifications PolicyVersion held a single invariant, and a single invariant is either a
correctly small aggregate or an aggregate that is not one.

**Verdict: it is not an aggregate. Demoted to immutable reference data inside the Governance
context.** The full reasoning is in `architecture/aggregates.md` §5.4. The decisive test was
not "how many invariants does it have" but **"does any command in this system write it"**:

1. None of the 29 endpoints in `product/requirements.md` §5 creates, amends, publishes or
   lists a policy version. B-11 consumes one to produce a decision.
2. No requirement asks for policy authoring. REQ-B-13 treats the version as an input.
3. Its four other rows described the *decision*, not the *version*, which is why the 2a audit
   moved all four out and left only immutability behind.

**Snapshot is the contrast that makes the test sharp.** Snapshot is also immutable and also
keeps exactly one invariant, and it stays an aggregate — because a command in this system
produces it, namely a batch commit. Nothing in this system produces a PolicyVersion; it
arrives already published. Invariant count was the symptom; the absence of a producing command
was the cause.

**Consequences applied across five files.** 12 aggregate roots become 11; Governance goes from
five roots to four; **INV-PV-02 becomes REF-PV-02** — row 50 of the mapping in c.7.1 — so 41
invariants become 40 and a `REF-` class joins the classification table at count 1. Diagram 9
redraws the box as reference data. The term keeps its single definition in
`product/ubiquitous-language.md`. **No trace was lost**: REQ-B-13 is still covered, by
APP-PV-01 and APP-PV-03.

### c.10 OD-05 — REQ-B-14 across the service boundary

The decision was taken and applied in `architecture/service-contract.md` §4: each service
writes its own audit record in its own local transaction alongside the action, propagation is
by outbox at least once with idempotent consumption (NFR-27), every record carries
`occurredAt`, and a cached authorization decision does not suppress a record.

**What the mechanism satisfies, and what it does not.** REQ-B-14's control properties all
hold: exactly one record per access, no access without a record, unsampled, tamper-evident once
appended. Its *wording* — "in the same transaction as the action it records" — holds locally in
each service and not across the boundary, where chain visibility is at-least-once with
propagation lag.

**Recorded as OD-05, open, carried to block 3**, and REQ-B-14 is marked provisional in its own
row. The requirement was **not** rewritten. Amending a block 1 requirement without an
elicitation trace is prohibited by the closure rules, and no interview turn addresses the
boundary case. The likely resolution is a restatement that says what the control needs rather
than what a single-database implementation would do — and that is still a decision, not an
edit.

**The clause most likely to be lost is written as its own rule.** C-5 in
`architecture/service-contract.md` §3.3: a cached decision still produces one access record per
access. The obvious optimisation turns the access log into a log of cache misses, which is a
sample, and INT-02 §16 rejects a sampled control in the stakeholder's own words. The
`decisionSource` field on `audit.record-captured` makes the rule auditable rather than merely
asserted.

### c.11 Findings raised in 2b, not decided

Four. Each is a place where writing the contract touched something undecided. None was closed
by inventing a number, a requirement or an endpoint.

1. **`maxAgeSeconds` has no stated value.** The authorization decision cache TTL bounds the
   window in which a revoked or expired AccessGrant remains effective in Service A. No
   stakeholder stated a tolerable window, and no NFR carries one. The contract fixes the
   *property* — finite, set by B, non-zero — and records the number as owed to block 3 along
   with the NFR row that must carry it. `architecture/service-contract.md` §3.3.
2. **Grant revocation is not propagated to Service A before the TTL lapses.** This is the same
   gap seen from the other side. No event was invented to patch it: Service A never reads a
   grant, and adding `access-grant.revoked` would give A a copy of a fact it has no rule to
   apply. Recorded in `architecture/event-schemas.md` §1.1 among the events deliberately not
   created.
3. **No operation publishes a PolicyVersion.** The model needs policy versions and nothing in
   the platform produces one. This is the same class of defect as OD-03 — a thing the model
   requires and no operation puts there — and it belongs to the block 3 lifecycle-completeness
   sweep declared in c.8. No requirement and no endpoint were invented to close it.
4. **Two ADRs could not name a technology.** ADR-0001 records the effect system as a set of
   required runtime properties, and ADR-0004 does not name the database, object store or
   broker in the reference stack. No file in this repository names any of them. The concrete
   selections are in the master plan; transcribing a name this repository does not contain
   would be the invented-citation failure the origin rule exists to prevent. Flagged for the
   plan owner to fill in.

### c.12 Three defects found while writing 2b, and corrected

None was reported by a command. All three were found by reading a file in order to build on
it.

| # | Defect | Correction |
|---|---|---|
| G-01 | `architecture/aggregates.md` §4.2 carried two paragraphs saying the same thing about OD-01, and the second cited `INV-OF-05` — an identifier that ceased to exist when the invariant audit renamed it `APP-OF-05`. A stale cross-reference to a retired identifier | The duplicate paragraph removed. The surviving one names `APP-OF-05` |
| G-02 | Event E-3 in `architecture/aggregate-model.md` §4.1 was written as "document created, updated **or hidden**", giving one event two producing aggregates — CorpusDocument in Ingestion and HidingDecision in Governance. It also left dataset hiding with no event at all, although XAG-DS-10 requires a hidden dataset to be absent from Service A's results | Split into E-3 (`corpus-document.upserted`) and E-4 (`governed-asset.hiding-changed`). E-4 covers both asset types |

| G-03 | **The 2a invariant audit renamed 49 identifiers and updated only the file it renamed them in.** Every cross-reference elsewhere still pointed at a retired identifier: 43 references across `architecture/aggregate-model.md`, `architecture/state-machines.md` and `product/ubiquitous-language.md` named an `INV-` identifier that no longer existed. G-01 was one instance of this defect; the sweep found the other 42 | All 43 rewritten to the identifier the rule now carries. The deliberate mentions of a retired identifier — the mapping tables in `architecture/aggregates.md`, and the narrative in c.7, c.9 and G-01 above that names an old identifier in order to describe the change — were left alone |

**G-03 is the one worth carrying forward as a lesson.** A rename is not finished when the
defining file is correct. The 2a pass reported "renumber nothing" and honoured it inside
`architecture/aggregates.md`, then left the rest of the repository pointing at identifiers it
had just retired. The check that finds it is mechanical and did not exist: **resolve every
`INV-` reference in the repository against the invariant tables, and report any that does not
resolve.** It is a candidate for the method's command set, and it belongs with the
lifecycle-completeness check of c.8 as a check the current six commands cannot perform.

G-02 is the more consequential of the other two. It was found by the derivation in
`architecture/event-schemas.md` §1.1, which works from what each read model must hold rather
than from what each aggregate emits. Deriving from the producer side would have reproduced the
error, because the producer side is where the conflation lived.

### c.13 History moved out of the design artifact — R-08

A third correction pass, adding no content. It applies one principle and one rule.

**The principle.** A design artifact declares what **is**. An audit report narrates how it came
to be. A rule that is in force **is** the artifact, whatever prefix it now carries; the name it
used to carry is history, and history lives here.

**What `architecture/aggregates.md` looked like before.** Each reclassified rule was listed
with an `Old` column naming the identifier it used to carry, under a heading beginning
"Reclassified", with prose explaining what had been moved and when. A reader coming to the
file cold had to parse a change log to find out what the rules are.

**What changed.** The 49 reclassified rules **stay in that file**, with their text, class and
traces untouched. Several requirements are covered only by them — REQ-B-13 by `APP-PV-01` and
`APP-PV-03`, REQ-A-18 by `XAG-DS-09` and `XAG-EX-09`, REQ-X-04 by `APP-GR-10` and
`APP-HD-04` — and removing any of them would drop a requirement's only coverage. What left the
file is the reference to what a rule used to be called.

| Change | Count |
|---|---|
| Retired identifiers removed from the `Old` column of a rules table | **49** |
| Retired identifiers removed from prose | **4** — one in §0.1, two in §5.1, one in §5.4 |
| **Total occurrences removed** | **53** |
| Rules tables narrowed from five columns to four | 12 |
| Subsection headings renamed from "Reclassified — …" to the classes they hold | 12 |
| Prose passages rewritten from historical framing to current fact | 13 |
| Files changed in the design layer | **1** — `architecture/aggregates.md` |
| Files changed in the history layer | **1** — this file, c.7.1 and c.7.2 |

**Nothing was lost.** Every removed sentence that stated a current fact was kept, rephrased to
state it without naming a retired identifier — a sentence explaining *why* a rule is an
application rule and not an invariant is current fact and stays. Every sentence that stated
only what a rule used to be called moved to c.7.1 or c.7.2.

**R-08, added to the method by this review.** Renaming an identifier is a global operation, not
a local edit. Every occurrence changes at once, and the count is declared. Defect G-03 is what
R-08 exists to prevent: the 2a pass renamed 49 identifiers correctly inside one file and left
43 references elsewhere pointing at names that no longer existed. Verification command 7 is the
mechanical half of R-08 and returns zero at this run.

**Confirmation for this pass.** No stale reference survived the 2b sweep and none was
introduced here. Every file under `docs/` outside `docs/plan/` was checked, and the seventh
command resolves all 90 distinct identifiers against their definitions.

---

## Part (d) — Files touched

### d.1 Created in sub-step 2a

| File | Contents |
|---|---|
| `docs/architecture/context-map.md` | Five bounded contexts, what is not one and why, ten relationships, the Catalog / Ingestion ownership split, all 29 endpoints assigned, OD-04 |
| `docs/architecture/aggregates.md` | The aggregate roots and their rules — after 2b, 11 roots, 90 declared rules of which 40 are invariants — the OD-02 resolution, the export lifecycle in prose, the AuditChain scope argument, requirement coverage |
| `docs/product/ubiquitous-language.md` | 50 terms, one definition each, 36 citing an interview turn |
| `docs/architecture/state-machines.md` | Diagram 8 — StagingBatch and Run, terminal states, illegal transitions, the four irreversible acts |
| `docs/architecture/aggregate-model.md` | Diagram 9 — the aggregate map, mutability register, cross-context references by identifier, event flows |
| `docs/plan/F0-block2-audit.md` | This file |

### d.2 Created in sub-step 2b

| File | Contents |
|---|---|
| `docs/architecture/service-contract.md` | `F0-6`. The three boundary flows, the synchronous decision at field level, cache semantics, cascading deadline, seven failure modes, the audit propagation mechanism, async guarantees and non-guarantees, correlation propagation, dependency direction |
| `docs/architecture/event-schemas.md` | The five messages that cross the boundary, field by field, at v1, with the derivation that produced the set and the compatibility rule |
| `docs/decisions/ADR-0001-effect-system.md` | Effect system. Accepted |
| `docs/decisions/ADR-0002-hexagonal-architecture.md` | Ports and adapters. Accepted. Carries INT-03-D01 |
| `docs/decisions/ADR-0003-contract-first.md` | Contract before implementation. Accepted |
| `docs/decisions/ADR-0004-cloud-portability.md` | No managed-service primitive in the domain. Accepted. Carries INT-02-D02 |
| `docs/decisions/ADR-0005-fail-closed-authorization.md` | Deny whatever cannot be resolved to a permit. Accepted |

### d.3 Edited

| File | Sub-step | Edit |
|---|---|---|
| `docs/product/requirements.md` | 2a | §1.1: OD-02 marked resolved; OD-03 added, open; OD-04 added, open, carrying its design decision. §2: REQ-A-02 and REQ-A-03 marked provisional pending OD-03 |
| `docs/product/requirements.md` | 2b | §1.1: OD-05 added, open. §3: REQ-B-14 marked provisional pending OD-05, in its own row |
| `docs/architecture/aggregates.md` | 2b | §0 and §0.1 recount for 11 roots and 40 invariants; §5.4 rewritten as the PolicyVersion verdict with REF-PV-02; §4.2 duplicate paragraph removed (G-01); §6 coverage note extended to the contract |
| `docs/architecture/context-map.md` | 2b | §1 recount and the PolicyVersion note; §3.1 marked discharged with OD-05 as residue; §7 updated |
| `docs/architecture/aggregate-model.md` | 2b | PolicyVersion redrawn as reference data; mutability register and totals; E-4 separated from E-3 (G-02); a fifth asserted claim |
| `docs/product/ubiquitous-language.md` | 2b | PolicyVersion definition; the `Aggregate` term's root count |
| `docs/architecture/structurizr/workspace.dsl` | 2b | Diagram 3 — seven containers, container-level relationships, the container view, four new element styles, header comment. **The system context view is untouched** |
| `docs/architecture/state-machines.md` | 2b | Stale identifier references rewritten (G-03). No state, transition or diagram changed |
| `docs/plan/F0-block2-audit.md` | 2b | Completed. Every `pending 2b` row filled; a.4, c.9 to c.12 and part (e) added |
| `docs/architecture/aggregates.md` | R-08 pass | 53 retired identifiers removed, 12 tables narrowed, 12 headings renamed, 13 prose passages restated as current fact. No rule, class or trace changed |
| `docs/plan/F0-block2-audit.md` | R-08 pass | c.7.1 (the 50-row mapping), c.7.2 (prose moved out of the artifact), c.13 (this pass and R-08), and verification command 7 added to part (b) |

Every edit was surgical. No file was rewritten, and nothing was reordered or removed except the
one duplicate paragraph recorded as G-01.

### d.4 Explicitly not changed

| File | Why |
|---|---|
| `docs/product/requirements.md` §7 | Coverage check. Its rows describe block 1 and remain true |
| `docs/product/nfrs.md` | Block 2 adds no NFR and changes none. The provenance sum stays 46. The `maxAgeSeconds` row that c.11 finding 1 calls for is owed to block 3, not written here |
| `docs/product/scenario.md`, `docs/product/source-systems.md` | Read as sources. No claim in them changed |
| `docs/product/interviews/int-01` to `int-04` | Read as sources. A transcript is not edited |
| `docs/architecture/capability-map.md` | Read for file and Mermaid conventions only |
| `docs/plan/F0-block1-audit.md` | Block 1 is closed. A closed audit is not amended by a later block |
| `docs/architecture/state-machines.md`, its content | Only identifier references changed, per G-03. No state, transition, terminal or illegal-transition row was touched |
| The system context view in `workspace.dsl` | Diagram 1 is closed. Diagram 3 was added alongside it, not over it |

---

## Part (e) — Owed to block 3

Block 2 is closed. This is what it hands forward, so block 3 starts from a list rather than
from a reread.

| # | Item | Source |
|---|---|---|
| 1 | **OD-01** — read-model freshness on promotion. Four options on the table, none chosen | block 1 |
| 2 | **OD-03** — which operation moves a dataset version to `approved` | 2a |
| 3 | **OD-04** — the requirement covering document intake, with a backward trace and a named test. The design decision is already taken | 2a |
| 4 | **OD-05** — reconciling REQ-B-14's wording with the boundary mechanism | 2b |
| 5 | A value for `maxAgeSeconds`, and the NFR row to carry it | c.11 finding 1 |
| 6 | Grant revocation versus the decision cache, if the TTL alone is judged insufficient | c.11 finding 2 |
| 7 | No operation publishes a PolicyVersion. Same class as OD-03 | c.11 finding 3 |
| 8 | The concrete technology names ADR-0001 and ADR-0004 could not transcribe | c.11 finding 4 |
| 9 | **A lifecycle-completeness check on every state machine block 3 touches**: for each state, which named operation produces it. No command in the method detects this class | c.8 |
| 10 | INT-01-F02 remains unrepresented, carried from block 1 and not acquired by any block 2 artifact | block 1 |
| 11 | ~~A seventh verification command~~ — **added to the method and running.** It resolves every rule identifier in `docs/` against `architecture/aggregates.md` and returns zero. Part (b), row 7 | c.12 G-03, c.13 |
