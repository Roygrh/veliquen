# INT-01 — Risk Analyst

| Field | Value |
|---|---|
| Interviewee | Priya Raghunathan, Senior Analyst, Capital & Liquidity Reporting |
| Reports to | Head of Regulatory Reporting |
| Interviewer | Platform architecture |
| Setting | Hartford, on site, week 1 of elicitation |
| Duration | 55 minutes |
| Purpose | Understand how an analyst locates, trusts and uses regulated data assets |

> Transcript turns are numbered `§n` and are citable from `requirements.md` and `nfrs.md`.
> Numbers stated below are stated by the interviewee. They become `[business]` provenance
> in `nfrs.md`.

---

## Transcript

**§1 — Interviewer.** Walk me through the last time you had to produce a figure for a
return. Start from the moment the task landed.

**§2 — Priya.** Quarter-end liquidity return. I get the task on day two after quarter end,
and the return is due to the OCPS thirty calendar days after quarter end. Sounds like a lot
of time. It isn't, because the first four days are spent finding out which version of the
data is the one we're supposed to use.

**§3 — Interviewer.** Finding out from whom?

**§4 — Priya.** From people. I message the treasury data team, they tell me the extract
from the ALM system was rerun on the sixth because the first run had a currency mapping
problem. Then I ask the capital team whether the counterparty file they used is the same
one, because if it isn't, my numbers and theirs won't tie. We produce thirty-four
regulatory returns a quarter, plus eleven monthly ones, plus something like a hundred and
twenty committee packs. Every one of those starts with the same archaeology.

**§5 — Interviewer.** Is there a catalog today?

**§6 — Priya.** There's a SharePoint page. It lists dataset names and an owner. It does not
say which version is approved, it does not say when it last loaded successfully, and it
does not say what breaks if the source changes. So it's a phone book, not a catalog.

**§7 — Interviewer.** What would make it a catalog?

**§8 — Priya.** Three things. One, for any dataset I need to see the current approved
version and the declared schema, not just a name. Two, I need to know the state of it —
loaded, validated, approved, superseded — because "the file is there" and "the file is
usable" are different facts. Three, and this is the one nobody builds, I need it backwards.
If somebody tells me the instrument master is changing a field type next month, I want to
ask the system which returns break. Right now that question takes a week and the answer is
a guess.

**§9 — Interviewer.** Lineage, then, in both directions.

**§10 — Priya.** Upstream and downstream. Upstream so I can defend where a number came
from. Downstream so I can find out what I'm about to break.

**§11 — Interviewer.** Separate topic — the document side. What are you searching for?

**§12 — Priya.** Everything that isn't a table. Prior submissions, internal policies, risk
memos, audit findings, model documentation. It's around four hundred and eighty thousand
documents and it grows by roughly six thousand a month. The problem is that the search we
have is literal. If I search "concentration limit breach" I get nothing, because the memo I
need says "single-name exposure exceeded the internal threshold". Same event, no shared
words.

**§13 — Interviewer.** So keyword search alone doesn't cover it.

**§14 — Priya.** It covers about half. I need both. Keyword when I know the exact term —
a return name, a counterparty, a policy number. Meaning-based when I'm trying to remember
whether anybody has already written about a thing. And I need facets, because "everything
written about liquidity" is forty thousand documents and useless. Let me narrow by year, by
entity, by document type, by whether it's a submitted document or a draft.

**§15 — Interviewer.** How fast does search have to be before it stops being useful?

**§16 — Priya.** If it's under half a second I use it. Around a second I still use it but I
batch my questions. Over two seconds I stop using it and go ask a person, which is exactly
the behaviour you're trying to eliminate. So under a second, and I'd like the plain keyword
one to feel instant.

**§17 — Interviewer.** What about the export side — bulk downloads?

**§18 — Priya.** That's mostly for the auditors and for reconciliation. When I do it myself
it's because I need the full position extract to tie out a variance. Those files are
gigabytes. Today I request it, someone drops it on a share, and if my connection drops at
eighty percent I start again. That's an afternoon.

**§19 — Interviewer.** Resumable download, then.

**§20 — Priya.** Resumable, and with a checksum so I know I got the whole thing. And I need
to know the download I have is the same bytes as the one that was submitted, not a fresh
regeneration that might differ.

**§21 — Interviewer.** Let me push on something. Compliance wants documents restricted by
sensitivity classification. You've just told me you want to search across everything.

**§22 — Priya.** I know, and I don't fully agree with them. If I can't see that a document
exists, I can't ask for access to it, and then I re-derive work that's already been done.
That happened last year — two teams wrote the same counterparty concentration analysis
four months apart. My position is: let me see that the document exists, its title, its
date, its owner. Don't show me the content. Then I can request access.

**§23 — Interviewer.** So metadata visible, content gated.

**§24 — Priya.** For most classifications, yes. There's a small set where even the title
leaks something and those should be invisible. But that should be the exception, not the
default, and somebody senior should have to decide it per document.

**§25 — Interviewer.** How current does the catalog have to be? If a run is approved as
official at four o'clock, when do you need to see it?

**§26 — Priya.** Within a minute. Honestly within seconds. During close week I'm refreshing
that page while I'm on a call with the close owner. If I promote something and it doesn't
show up, I assume it failed and I redo it. That's worse than slow.

**§27 — Interviewer.** Anything you want that you know you're not going to get?

**§28 — Priya.** I'd like to type a question in English and have it answer from the
documents. "What was our LCR in Q2 and what drove the move?" I've seen tools do that. I
also know that in a regulated reporting context I can't put a number in a return because
software summarized a memo. So — I want it, I don't trust it yet, and it shouldn't be in
the first version.

**§29 — Interviewer.** Last question. What does the system have to never do?

**§30 — Priya.** Never show me a number without letting me get to where it came from. A
figure with no path back to its source is worse than no figure, because I'll use it.

---

## Findings

| ID | Finding | Type | Turn |
|---|---|---|---|
| INT-01-F01 | 34 regulatory returns per quarter, 11 monthly, ~120 internal committee packs per quarter | number | §4 |
| INT-01-F02 | Quarter-end return due 30 calendar days after quarter end (OCPS) | number | §2 |
| INT-01-F03 | ~4 days per return lost to determining which data version is authoritative | number | §2, §4 |
| INT-01-F04 | Dataset must expose current approved version and declared schema, not just a name | need | §8 |
| INT-01-F05 | Dataset must expose explicit lifecycle state (loaded / validated / approved / superseded) | need | §8 |
| INT-01-F06 | Downstream impact query required: "if this source changes, which returns break?" | need | §8, §10 |
| INT-01-F07 | Upstream lineage required to defend a figure's origin | need | §10 |
| INT-01-F08 | Document corpus ~480,000 documents, growing ~6,000/month | number | §12 |
| INT-01-F09 | Literal keyword search fails on vocabulary mismatch; meaning-based retrieval required | need | §12, §14 |
| INT-01-F10 | Both retrieval modes needed, plus faceting by year, entity, document type, submitted-vs-draft | need | §14 |
| INT-01-F11 | Search usable under 1s; keyword mode should feel instant; over 2s the tool is abandoned | number | §16 |
| INT-01-F12 | Bulk export of multi-gigabyte position extracts required | need | §18 |
| INT-01-F13 | Download must be resumable and checksum-verifiable | need | §20 |
| INT-01-F14 | Downloaded bytes must be identical to what was submitted, not a regeneration | need | §20 |
| INT-01-F15 | Classified documents should be discoverable by metadata even when content is gated | conflict | §22, §24 |
| INT-01-F16 | A small exception class exists where even the title must be hidden, decided per document by a senior approver | need | §24 |
| INT-01-F17 | Promotion of an official figure must be visible in catalog and search within seconds, not minutes | number | §26 |
| INT-01-F18 | Natural-language question answering over the corpus — wanted, explicitly not trusted for the first version | rejected | §28 |
| INT-01-F19 | No figure may be presented without a navigable path to its source | need | §30 |

## Conflicts raised

**C-01 — Discoverability vs. classification.** Priya (§22) wants documents she is not
cleared to read to still appear in results as metadata. Compliance (INT-02 §8) wants
restricted material to be invisible to uncleared subjects. Both positions are defensible.

Closed on the concession Marcus makes at INT-02 §10: metadata visible by default, full
hiding as a deliberate per-document exception with a recorded reason and a
compliance-reviewable register. **The two interviews differ on who may invoke that
exception** — Marcus says the document owner (INT-02 §10), Priya says a senior approver
(§24). The resolution takes Priya's, the stricter of the two: letting an owner hide their
own document is self-approval, and the platform already forbids self-approval for run
promotion and for access grants. See REQ-B-17.

**C-02 — Freshness vs. asynchronous projection. OPEN.** Priya (§26) needs a promoted
figure visible on her next read, and states the consequence of it not being there: she
assumes the promotion failed and repeats it. For an official figure that is the worst
available outcome. The platform's read model in Service A is fed asynchronously from
Service B and is eventually consistent by design; making promotion synchronous would couple
the two services on the write path and reintroduce exactly the distributed transaction the
service split exists to avoid.

Neither side gave ground in elicitation, and a latency budget does not settle it: a budget
describes the ordinary case, while Priya's stated failure mode lives in the tail and in
outright projection failure, which nobody in these interviews addresses. Recorded as open
decision **OD-01** in `requirements.md` §1.1. Owed to an ADR in Phase 0 block 3.

## Rejected or deferred

| ID | Item | Decision | Reason recorded |
|---|---|---|---|
| INT-01-D01 | Natural-language question answering over the document corpus | **Rejected for this platform** | Not a scheduling deferral. The requester herself states she would not accept a generated summary as the basis for a figure in a regulated return (§28), which is a rejection on the merits. Hybrid retrieval is delivered instead. |
