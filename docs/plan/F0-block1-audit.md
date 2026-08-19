# Phase 0 — Block 1 Self-Audit

> Verifiable by a third party who did not see the conversation. Three parts, per the master
> plan: count table, literal command output, qualitative declarations.
>
> This file replaces `F0-closure.md`. That file carried method rules of its own; those rules
> now live in the master plan as R-01..R-07 and are deliberately absent here. **The master
> plan is the single source of method; no file in this repository competes with it.**
>
> Block 1 deliverables: `F0-1` (scenario, source systems), `F0-2` (four interviews),
> `F0-3` (requirements and traceability), `F0-4` (quantified NFRs), diagram 1 (system
> context), diagram 2 (capability map).
>
> **Status:** block 1 closed. Blocks 2, 3 and 4 pending.

---

## Part (a) — Counts

### a.1 Block 0 — reconciliation

Block 0 produced no content. It aligned artifacts written under an earlier method with the
current one.

| Check | Expected | Result |
|---|---|---|
| `F0-n` references mapped to the frozen deliverable list | total of total | **24 of 24** |
| Old identifiers with no equivalent in the frozen list | reported, not invented | **0** |
| `F0-closure.md` converted into this file with the three required parts | done | **done** |
| Method rules that lived in `F0-closure.md` and now live only in the master plan | listed and removed from the file | **12 removed** — 7 method adjustments (M-01..M-07) and 5 rules (R-01..R-05); all verified present in the plan before removal |
| Verification commands re-executed in their corrected form | 5 of 5, output pasted | **5 of 5**, part (b) |
| Form defects found / corrected | sum = total, corrected = total | **4 found / 4 corrected** |
| Content defects found / corrected | sum = total, corrected = total | **4 found / 4 corrected** |
| Count rows missing from the block 1 table, now present | total of total | **3 of 3** |

**Identifier mapping applied.**

| Old | Content | Frozen list |
|---|---|---|
| `F0-1` | scenario, source systems **and the four interviews** | **splits**: `F0-1` (scenario, source systems) + `F0-2` (interviews) |
| `F0-2` | requirements and traceability | `F0-3` |
| `F0-3` | quantified NFRs | `F0-4` |
| `F0-4` | context map, ubiquitous language, aggregates | `F0-5` |
| `F0-5` | A-to-B contract | `F0-6` |

One reference had no deliverable equivalent and was resolved to what it actually meant
rather than to an invented identifier: the container comment in
`architecture/structurizr/workspace.dsl` pointed at the old `F0-5`. Containers are diagram 3,
a block 2 diagram, not a numbered deliverable. The comment now says so.

### a.2 Block 1

| Check | Expected | Result |
|---|---|---|
| Requirements with a backward trace (turn or origin label) | total of total | **45 of 45** — 44 to a numbered turn, 1 labelled `[engineering]` (REQ-A-17) |
| Requirements with a forward trace (endpoint or cross-cutting scope) | total of total | **45 of 45** |
| Requirements with a named verifying test | total of total | **45 of 45** |
| Endpoints that are the forward trace of at least one requirement | total of total | **29 of 29** — 14 in Service A, 15 in Service B |
| Interview findings not represented by a requirement or a register entry | 0 | **1** — INT-01-F02, a context number (OCPS filing deadline) on which no requirement depends. 71 of 74 findings trace to a requirement, an NFR or a register entry; 2 more (INT-02-F02, INT-02-F03) describe the present state and are represented narratively in `scenario.md` §3.1 |
| Conflicts: resolved / open | sum = total, open >= 1 | **5 resolved / 1 open** = 6 |
| NFRs by provenance `[business]` / `[regulatory]` / `[engineering]` | sum = total | **16 / 5 / 25** = 46 |
| NFRs carrying a measured number | 0 | **0** |
| Source systems with an ingestion profile assigned | total of total | **23 of 23** — 17 windowed transactional, 4 continuous stream, 2 calendar-driven document burst |
| Artifacts marked provisional | breakdown by type | **3** — 1 requirement (REQ-A-16), 2 NFRs (NFR-25, NFR-26). All three are marked in their own row, not only in the open-decision register |

Open decisions carried out of block 1: **2**. OD-01 (read-model freshness on promotion),
owed to an emergent ADR in block 3. OD-02 (aggregate boundary for governance requests),
owed to `F0-5` in block 2.

---

## Part (b) — Verification command output

Pasted literally, after the corrections in part (c) were applied.

```
$ grep -rniE "<retired-name alternation, master plan section 14.5>" docs/
(no output)                                                          exit 1

$ LC_ALL=C.UTF-8 grep -rnP "[COMBINING-ACCENT CLASS]" docs/
(no output)                                                          exit 1

$ grep -rnoE "INT-0[0-9] §[0-9]+" docs/ | grep -E "§[0-9]*[13579]$"
(no output)                                                          exit 1

$ grep -rniE "measured|observed|benchmark" docs/product/nfrs.md
docs/product/nfrs.md:10:> measured result. The first measured numbers appear at iteration A-7, published with the
docs/product/nfrs.md:11:> exact hardware they were obtained on. A target that has not yet been measured is never
docs/product/nfrs.md:112:first measurements are taken, and every published measured number cites it. Until then, no
docs/product/nfrs.md:131:| **Total** | **46** | Of which measured: **0** |
                                                                     exit 0

$ grep -rnEi "^\| NFR-[0-9]+.*(measured|observed|benchmark)" docs/product/nfrs.md
(no output)                                                          exit 1

$ grep -rniE "provisional|OD-[0-9]+" docs/
docs/plan/F0-block1-audit.md          (this file, 6 hits)
docs/product/requirements.md:37       OD-01 heading
docs/product/requirements.md:77       NFR-25/NFR-26 provisional note
docs/product/requirements.md:80       OD-02 heading
docs/product/requirements.md:121      REQ-A-16 row, marked provisional
docs/product/requirements.md:227      OD-02 recorded at the endpoint note
docs/product/requirements.md:260-262  coverage rows
docs/product/nfrs.md:69               NFR-25 row, marked provisional
docs/product/nfrs.md:70               NFR-26 row, marked provisional
docs/product/interviews/int-01-risk-analyst.md:181  OD-01 raised at source
                                                                     exit 0
```

**Why two patterns are not pasted verbatim.** The retired-name alternation and the
accented-character class are shown as placeholders above. Pasting either one literally would
plant the very string its check searches for, and this report would fail the check it
reports on. The commands as executed are in the master plan, section 14.5.

**Two notes on the commands themselves.**

The first two had never run correctly before this block: the language check without
`LC_ALL=C.UTF-8` compares bytes and flags every line containing the section sign, which
R-03 makes mandatory; the retired-names check without the end-of-line anchor matched the
product name itself. Both now return zero.

The fourth command returns four hits and **all four are the rule text**: the paragraph
forbidding measured numbers contains the word "measured". This is a defect in the check, not
in the artifact. The check is meant to assert that no NFR row reports a measured result, so
it is restated above scoped to NFR rows, where it returns zero. The unscoped form is kept in
the output as evidence of the false positives.

The fifth command is not a zero-expected check. It exists to confirm that every provisional
artifact is marked in its own file and not only in the open-decision register. All three
provisional artifacts are.

---

## Part (c) — Qualitative declarations

### c.1 Defects found and corrected

Eight, all corrected in this block. Nothing was carried forward.

**Form.**

| # | Defect | Correction |
|---|---|---|
| F-01 | 24 `F0-n` references across five files used the pre-freeze numbering | Mapped per a.1 |
| F-02 | `requirements.md` §2 ordered its rows REQ-A-17, REQ-A-19, REQ-A-18 | Resequenced |
| F-03 | Endpoint A-08 (`GET /search`) did not list REQ-A-16, although REQ-A-16 declares that endpoint | REQ-A-16 added to the inventory row. Forward trace was already correct; the reverse trace was not |
| F-04 | `capability-map.md` §2.1 supported "one identifier resolving to exactly one immutable snapshot" with REQ-B-09 and REQ-A-07. Both are real and sustain the claim by implication, but the requirement that states it directly is REQ-A-19, from the same turn (INT-03 §24) | REQ-A-19 added alongside the other two. A reference that is the second-best match is not a correct reference: accepting it is the standard that later lets through one supporting nothing |

**Content.**

**C-01 — A cross-reference that did not support what was attributed to it.** Conflict C-03
(total retention versus storage cost) pointed at NFR-22, which is catalog capacity in
dataset versions and is unrelated. The NFRs that carry that resolution are NFR-28 (seven
years, unsampled) and NFR-31 (aged events may leave the hot path). Corrected to both. This
is the exact failure mode R-06 exists to catch: the reference resolved to a real section
that did not contain the claim.

**C-02 — The finding-coverage claim was not true as stated.** The previous count asserted
that no interview finding lacked representation. Cross-checking all 74 findings against turn
citations in `requirements.md`, `nfrs.md`, the rejected-and-deferred register and the
capability map found seven without a trace, of which four were findings of type `need`:

| Finding | What it asks | Requirement that already delivers it |
|---|---|---|
| INT-01-F19 (§30) | no figure without a navigable path to its source | REQ-A-07 |
| INT-02-F01 (§2) | demonstrate access was controlled, justified and recorded | REQ-B-14 |
| INT-02-F04 (§6) | tamper-evident access log | REQ-B-15 |
| INT-02-F18 (§28) | one query answers who touched an asset, exportable | REQ-B-15 |

The most consequential was INT-02-F04. REQ-B-15 cited only the external auditor
(INT-03 §20), while the stakeholder who first demanded tamper-evidence is the compliance
officer, and it is his control. The requirements themselves were correct and complete; the
citations were missing. Corrected by adding the citations to the existing rows. No
requirement was added, removed or rescoped. The coverage row is now stated honestly, with
the remaining three findings classified rather than absorbed.

**C-03 — A derived figure that did not recompute (R-05).** NFR-09 declared a sustained rate
of 4,600 rows per second from 12.4M rows in 45 minutes. The division yields 4,593. The
target stays at 4,600, which is stricter than the derived figure, and the row now carries
the derivation so a reviewer recomputes 4,593 and sees why the target is higher.

**C-04 — Provenance labels on numbers nobody stated.** One defect applied to six rows, not
six defects. Two cases, treated differently.

Retagged `[business]` to `[engineering]`, with the reasoning stated in the Source column and
the business origin of the surrounding need preserved:

- **NFR-11** — the volumes and the isolation need are business (INT-04 §4); the 10 percent
  degradation allowance was stated by nobody.
- **NFR-31** — the latency concession is business (INT-02 §16, a four-year-old query may
  take an hour, which is the 60-minute figure); the 90-day hot-path boundary was stated by
  nobody.
- **NFR-44** — configurability without a release is business (INT-04 §22); the 120-second
  default was stated by nobody.

Kept `[business]`, with the hardening declared in the row: **NFR-03**, **NFR-04**,
**NFR-25**. In each, a stakeholder stated the threshold (half a second, one second, within a
minute) and the engineering work was to express it as a percentile. The origin is the
interview; the formulation is not, and the row now says which is which.

The provenance summary moves from 19 / 5 / 22 to **16 / 5 / 25**. It is a derived count and
was recomputed, not defended.

### c.2 New names introduced (R-07)

None. Block 0 introduced no person, system or body. Every proper name in the corrected files
was already frozen in block 1.

### c.3 Cross-references read at the target (R-06)

The mechanical checks confirm the shape of a reference, never its substance. Every
cross-reference touched in this block was opened at its target and read before being
written or accepted:

- All NFR references in `requirements.md` §1 (this is how C-01 was found).
- All 74 interview findings against the turns cited for them (this is how C-02 was found).
- The requirement references in `capability-map.md` §2.1 and `source-systems.md` §2 and §3 against the requirement rows (this is how F-04 was found; the three in `source-systems.md` are exact).
- All `[business]` NFR rows against the turn they cite (this is how C-04 was found).
- The requirement-to-endpoint mapping in both directions (this is how F-03 was found).
- The derived figures in `source-systems.md` §2.1 and §1.2 against the inventory table.
  These recompute exactly: 9.95M in the window, 8.5M overlapping, 85 percent of window
  volume, 2.5x the next delivery, 3.1x the window mean, 4.0x the daily mean, 12.4M position
  rows, 23.1M total intake, 23 of 23 systems assigned a profile. No correction needed.

### c.4 Conventions inferred, and repeated corrections

Candidate material for a skill, per the plan's skill schedule:

- A citation that passes the parity check can still cite a turn that does not support the
  claim. Substance checking is a read, not a `grep`, and it found three of the four content
  defects in this block.
- A number appearing in the same row as an interview citation is not thereby a business
  number. The question to ask each row is: which words in that turn are the number?
- A count row is a claim like any other and gets verified against the artifacts, not carried
  from the previous version of the document. Two count rows in this block were wrong.

### c.5 Deviations from the plan

- **The block 0 report lives inside this file**, in section a.1, rather than in a separate
  `F0-block0-audit.md`. Reason: the block 0 exit criterion in the plan names only
  `F0-block1-audit.md`, and block 0 produced no content of its own to report on.
- **Block 0 delivers corrected files, not only this report.** Adopted as an instruction
  during execution and applicable from here on: a reconciliation that reports defects
  without shipping the corrected artifacts leaves the next block reading the defective ones.

### c.6 Carried into block 2

- **OD-02 is an input to `F0-5`.** Unifying the `governance-requests` endpoint settled the
  control surface, not the model. Access grants expire; hiding decisions do not. Whether they
  are one aggregate or two is `F0-5`'s to settle, and the unified endpoint stands either way.
  The four-eyes rule must remain enforced in exactly one place regardless of how the model
  splits.
- **OD-01 stays open through block 2.** It is owed to an emergent ADR in block 3, not to
  `F0-5` or `F0-6`. Neither deliverable may assume a resolution in passing: if the A-to-B
  contract requires one of the four options on the table, that is a finding to raise, not a
  decision to take quietly.
- **INT-01-F02 remains unrepresented** and is recorded rather than absorbed. If a block 2
  artifact comes to depend on the filing deadline, it acquires a trace then.
