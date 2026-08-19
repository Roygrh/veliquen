# INT-03 — External Auditor

| Field | Value |
|---|---|
| Interviewee | Yvonne Tarrant, Senior Manager, Harlan & Whitcombe LLP |
| Engagement role | Financial statement audit and ICFR testing for Merviquen |
| Interviewer | Platform architecture |
| Setting | Remote, week 2 of elicitation |
| Duration | 45 minutes |
| Purpose | Understand what evidence an external reviewer needs and in what form |

---

## Transcript

**§1 — Interviewer.** When you test a reported figure, what are you actually asking for?

**§2 — Yvonne.** Four things, in this order. What data went in. What calculated it, and
which version of it. What parameters and assumptions were applied. Who approved the result
and on what basis. If any of the four is missing, the figure isn't supported, and that's a
control deficiency regardless of whether the number happens to be right.

**§3 — Interviewer.** How do you get those four things today?

**§4 — Yvonne.** By asking, and then waiting. We send a request, somebody assembles it, and
it arrives as a spreadsheet with a tab per item and a covering email. It takes between
three days and two weeks. The part that concerns me isn't the delay. It's that what arrives
was assembled by hand after the fact. I'm being shown a reconstruction of what happened,
prepared by the people whose work I'm testing.

**§5 — Interviewer.** So the requirement is that the evidence is captured at the time, not
assembled later.

**§6 — Yvonne.** Captured at the moment the run executes, by the system, without anybody
choosing what to include. That single change is worth more to me than any feature you could
put on a screen. And I need to be able to pull it myself rather than requesting it, once
you've given me scoped read access.

**§7 — Interviewer.** What size are we talking about when you pull a full evidence set?

**§8 — Yvonne.** For a quarter-end capital figure, with the underlying position snapshot,
it's typically four to eleven gigabytes. We pull maybe fifteen of those across an
engagement. Our network is not fast and our laptops are locked down. If a download fails at
nine gigabytes and starts over, that's my whole afternoon.

**§9 — Interviewer.** Retention — how far back do you need to reach?

**§10 — Yvonne.** Seven years for the reporting records generally. For model evidence,
under the model risk guidance the firm applies, ten years, because a model validated in
year one can still be in use in year eight and I need the original validation package. And
for a figure that was formally reported to a supervisor, I would want the lineage kept
indefinitely. That's a small volume of records and it's the one that gets asked about
fifteen years later in a dispute.

**§11 — Interviewer.** Here's a tension I need your view on. Platform engineering wants to
expire large export artifacts after a couple of weeks to control storage cost. You want
immutability.

**§12 — Yvonne.** Those aren't the same requirement and I think people conflate them. What
must be immutable is the *record* — the manifest: what was in the export, the hash of every
file, the run it came from, the data snapshot identifier, the engine version, the approver,
the timestamp. That's kilobytes. The *bytes* of an eleven-gigabyte extract don't need to sit
on expensive storage forever, provided two conditions hold.

**§13 — Interviewer.** Which are?

**§14 — Yvonne.** One: I can regenerate it later and prove byte-for-byte that what I got is
what was originally produced, by checking it against the immutable manifest hash. Two:
regeneration is not a re-derivation. If you rerun the calculation and get a slightly
different number because a source table has since been corrected, you have handed me a
different document and told me it's the same one. That's worse than deleting it. It has to
replay from the pinned snapshot.

**§15 — Interviewer.** So the manifest is permanent and the payload is regenerable.

**§16 — Yvonne.** Permanent manifest, regenerable payload, and the regeneration is verified
against the manifest before you hand it to me. If the hash doesn't match, the system should
refuse to serve it and raise it as an incident, not serve it with a warning banner.

**§17 — Interviewer.** How quickly do you need a reproduction once you request one?

**§18 — Yvonne.** Same business day is fine. Four hours is generous. What isn't acceptable
is a week, because at that point I've moved on and my working papers are stale.

**§19 — Interviewer.** On the audit trail — what would make it credible to you as evidence?

**§20 — Yvonne.** That I can verify its integrity independently of the people who run it.
If each entry is chained to the previous one by hash, and I can be given the chain and
verify it myself, then I don't have to trust your operations team. That's a meaningful
difference. I'd want a verification endpoint I can call over a range, and I'd want to be
able to export the chain and check it offline with my own tooling.

**§21 — Interviewer.** Anything you would like that you'd expect us to say no to?

**§22 — Yvonne.** Anchoring the hash chain to an external timestamping authority, so the
chain can be proven to have existed at a point in time independently of your systems. It's
the strongest version of this. I don't think it's necessary for a first implementation —
an internally verifiable chain is already far beyond where you are — but if it costs
nothing to leave the seam for it, leave it.

**§23 — Interviewer.** Last question. What's the single thing that would make you write a
finding?

**§24 — Yvonne.** A figure that was reported and cannot be tied back to an identified data
snapshot. Not "we think it was the Tuesday file". An identifier that resolves to exactly
one immutable thing.

---

## Findings

| ID | Finding | Type | Turn |
|---|---|---|---|
| INT-03-F01 | Four mandatory evidence elements: input data, engine version, parameters, approval | need | §2 |
| INT-03-F02 | Missing any of the four is a control deficiency regardless of numerical correctness | constraint | §2 |
| INT-03-F03 | Current evidence assembly takes 3 days to 2 weeks and is manual | number | §4 |
| INT-03-F04 | Evidence must be captured automatically at run execution, not assembled afterwards | need | §6 |
| INT-03-F05 | Auditor must self-serve evidence under scoped read access | need | §6 |
| INT-03-F06 | Full evidence set per quarter-end capital figure is 4–11 GB; ~15 pulls per engagement | number | §8 |
| INT-03-F07 | Constrained client network; failed large downloads must resume, not restart | constraint | §8 |
| INT-03-F08 | Retention: 7 years reporting records, 10 years model evidence, indefinite lineage for figures reported to a supervisor | number | §10 |
| INT-03-F09 | Export manifest is the immutable artifact; export payload need not be stored permanently | need | §12 |
| INT-03-F10 | Manifest content: file inventory, per-file hash, run id, data snapshot id, engine version, approver, timestamp | need | §12 |
| INT-03-F11 | Regeneration must replay from the pinned snapshot, never re-derive against current data | need | §14 |
| INT-03-F12 | Regenerated payload must be verified against the manifest hash before being served | need | §16 |
| INT-03-F13 | Hash mismatch on regeneration must refuse service and raise an incident, not warn and serve | need | §16 |
| INT-03-F14 | Reproduction of a figure on request within 4 hours; same business day acceptable | number | §18 |
| INT-03-F15 | Audit trail entries chained by hash to the previous entry | need | §20 |
| INT-03-F16 | Integrity verification endpoint over a range, plus offline-verifiable chain export | need | §20 |
| INT-03-F17 | External timestamp anchoring of the hash chain — wanted, not required for first version, seam should be left | rejected | §22 |
| INT-03-F18 | A reported figure that cannot be tied to exactly one immutable data snapshot identifier is a finding | need | §24 |

## Conflicts raised

**C-04 — Immutability vs. storage cost.** Counterpart to INT-04 §14. Yvonne separates the
requirement in §12 into an immutable manifest (kilobytes, permanent) and a regenerable
payload (gigabytes, expirable), subject to verified replay from a pinned snapshot. This is
the resolution carried into the requirements and it satisfies both parties completely.

**C-05 — Regeneration vs. re-derivation.** §14 makes explicit that regenerating an export by
rerunning the calculation against current data is worse than deleting it. This constrains
Service B's snapshot pinning to be a hard architectural property, not an optimisation.

## Rejected or deferred

| ID | Item | Decision | Reason recorded |
|---|---|---|---|
| INT-03-D01 | External timestamp authority anchoring of the audit hash chain | **Deferred** | Interviewee states an internally verifiable chain is sufficient for a first implementation (§22). Requirement recorded: the chain design must leave an extension seam so anchoring can be added without restructuring. |
