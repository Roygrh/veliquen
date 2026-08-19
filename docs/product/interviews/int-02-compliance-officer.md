# INT-02 — Compliance Officer

| Field | Value |
|---|---|
| Interviewee | Marcus Feld, Compliance Officer, Data Governance |
| Reports to | Chief Compliance Officer |
| Interviewer | Platform architecture |
| Setting | Hartford, on site, week 1 of elicitation |
| Duration | 50 minutes |
| Purpose | Understand the control, access and evidence obligations the platform must satisfy |

---

## Transcript

**§1 — Interviewer.** What is your obligation here, stated plainly?

**§2 — Marcus.** I have to be able to demonstrate, to an examiner or to our external
auditor, that access to regulated financial data was controlled, justified and recorded.
Not that we had a policy saying it was. That we can show it happened.

**§3 — Interviewer.** What can you show today?

**§4 — Marcus.** I can show entitlements. I can pull a list of who is in which group. What
I cannot show is use. If somebody with legitimate standing access downloaded the full
counterparty exposure extract on a Tuesday night, I have no record of it that I would put
in front of an examiner. The database logs exist somewhere, they're on a thirty-day
rotation, and they're not tamper-evident.

**§5 — Interviewer.** Tamper-evident meaning what, specifically?

**§6 — Marcus.** Meaning that if somebody with database access deleted a row from the
access log, I could detect it. Right now I could not. Under general IT controls that's the
finding that gets written up, and it has been written up. An access log that a privileged
user can silently edit is not evidence.

**§7 — Interviewer.** Let's talk about classification. What do you need restricted?

**§8 — Marcus.** Four levels. Public, internal, confidential, restricted. Restricted is
things like pre-announcement earnings inputs, individual customer exposure, anything
covering an ongoing investigation. For restricted material my position is that an uncleared
person shouldn't see it in a search result at all.

**§9 — Interviewer.** The analysts push back on that. Their argument is that if they can't
see it exists, they redo the work.

**§10 — Marcus.** I've heard it, and I understand it. My concern is that a title can be the
disclosure. "Remediation plan for the Berkshire counterparty concentration finding" tells
you there's a finding. If it's in an examination context, that's a problem. But I'll accept
this: default to metadata being visible for internal and confidential, and let the
document owner mark a document as fully hidden with a reason. Then the exception is
deliberate and I can review the exceptions list, which is much better than what I have now.

**§11 — Interviewer.** How much access activity are we talking about?

**§12 — Marcus.** Across the analyst population, in the order of fourteen million logged
access events a year once you count reads and not just downloads. Which is why the
thirty-day rotation exists — nobody wanted to pay for the storage.

**§13 — Interviewer.** And your requirement is?

**§14 — Marcus.** Seven years, queryable. Same as the reporting records themselves. If a
figure is under examination four years later, I need the access history for the data behind
it. Not a summary. The events.

**§15 — Interviewer.** Platform engineering will tell me that's expensive.

**§16 — Marcus.** They will, and they'll be right, and I still need it. What I can be
flexible about is speed. If a four-year-old query takes an hour instead of a second, I
don't care. I care that the answer exists and that I can prove it wasn't altered. I will
not be flexible about sampling. Somebody suggested logging one in ten reads. That's not a
control, that's a survey.

**§17 — Interviewer.** Standing access versus temporary access — where do you land?

**§18 — Marcus.** Standing access should be small and rare. Most of what people need is
project-shaped. Somebody needs the CECL inputs for six weeks during a model validation and
then doesn't. Today they get added to a group and stay there for four years. I want time-
boxed grants that expire on their own. Thirty days by default, extendable, with the
extension itself being an approved action.

**§19 — Interviewer.** Who approves?

**§20 — Marcus.** Two people, and neither of them can be the requester. Four eyes. And the
approver has to be somebody who could not also have granted themselves the access — that's
the segregation-of-duties part. The system has to enforce that, not the org chart. I've
seen too many cases where the control existed on paper and the same person held both roles
because of a reorganization nobody told compliance about.

**§21 — Interviewer.** What about the run promotion side — when a calculation becomes the
official figure?

**§22 — Marcus.** Same shape, higher stakes. The person who ran the calculation cannot be
the person who promotes it to official. That one is non-negotiable and it's the single
control an examiner will test first, because it's easy to test and it fails often.

**§23 — Interviewer.** What happens when the authorization service is unavailable and
Service A has to decide whether to release a restricted export?

**§24 — Marcus.** It denies. There is no version of this where "we couldn't check, so we
released it" is defensible. I'd rather have an outage than an unlogged disclosure.

**§25 — Interviewer.** Anything you want that you know is out of reach right now?

**§26 — Marcus.** Per-legal-entity separation with separate encryption keys per entity, so
the UK subsidiary's data is cryptographically separated from the US. It's where this goes
eventually, especially if we acquire. I understand it's a different architecture and I'm
not asking for it now. I'd like it written down as a known direction so we don't build
something that makes it impossible.

**§27 — Interviewer.** Last one. What does a good day look like?

**§28 — Marcus.** An examiner asks who touched the Q3 liquidity inputs. I run one query,
export the result, and it's defensible without me writing a memo explaining the gaps.

---

## Findings

| ID | Finding | Type | Turn |
|---|---|---|---|
| INT-02-F01 | Must demonstrate access was controlled, justified and recorded — evidence, not policy | need | §2 |
| INT-02-F02 | Entitlements are visible today; actual use is not recorded | constraint | §4 |
| INT-02-F03 | Current access logs rotate at 30 days and are not tamper-evident | constraint | §4 |
| INT-02-F04 | Access log must be tamper-evident: silent deletion or edit must be detectable | need | §6 |
| INT-02-F05 | Four sensitivity classifications: public, internal, confidential, restricted | need | §8 |
| INT-02-F06 | Metadata visible by default for internal and confidential; full hiding is a per-document, reasoned exception | need | §10 |
| INT-02-F07 | Exceptions list must be reviewable by compliance | need | §10 |
| INT-02-F08 | ~14M logged access events per year including reads | number | §12 |
| INT-02-F09 | Access events retained 7 years and queryable | number | §14 |
| INT-02-F10 | Historical audit queries may be slow; correctness and integrity are not negotiable | constraint | §16 |
| INT-02-F11 | Sampled access logging is explicitly rejected | rejected | §16 |
| INT-02-F12 | Time-boxed access grants, default 30 days, extension is itself an approved action | need | §18 |
| INT-02-F13 | Four-eyes approval: approver cannot be the requester | need | §20 |
| INT-02-F14 | Segregation of duties enforced by the system, not by org structure | need | §20 |
| INT-02-F15 | Run executor cannot be run promoter — highest-priority control | need | §22 |
| INT-02-F16 | Authorization unavailability results in denial (fail-closed) | need | §24 |
| INT-02-F17 | Per-entity cryptographic separation — desired direction, explicitly not requested now | rejected | §26 |
| INT-02-F18 | Target outcome: single query answers "who touched X", exportable and defensible | need | §28 |

## Conflicts raised

**C-01 — Discoverability vs. classification.** Counterpart to INT-01 §22. Marcus concedes a
workable position in §10: metadata visible by default, full hiding as a reasoned per-document
exception with a reviewable exception list. This is the resolution both sides can accept
and is carried into the requirements.

One divergence to record: Marcus places the hiding decision with the **document owner**
(§10); Priya requires a **senior approver** (INT-01 §24). The requirements take the stricter
reading — owner self-hiding would be the only self-approved control in the platform, next
to run promotion (§22) and access grants (§20), both of which Marcus himself insists must be
four-eyed. REQ-B-17 records it.

**C-03 — Total retention vs. cost.** Marcus (§14) requires seven years of unsampled access
events, ~14M/year. Platform engineering (INT-04 §12) is accountable for storage cost and
proposed sampling. Marcus flatly rejects sampling (§16) but concedes query latency (§16).
That concession is the design opening: retention is non-negotiable, access path is not.

## Rejected or deferred

| ID | Item | Decision | Reason recorded |
|---|---|---|---|
| INT-02-D01 | One-in-ten sampling of read events to reduce storage | **Rejected** | A sampled control is not a control (§16). Cost is addressed through storage layout and query path, not through discarding events. |
| INT-02-D02 | Per-legal-entity cryptographic separation (multi-tenancy) | **Deferred** | Different architecture; interviewee explicitly does not request it now (§26). To be recorded as a known direction in an ADR so the design does not foreclose it. |
