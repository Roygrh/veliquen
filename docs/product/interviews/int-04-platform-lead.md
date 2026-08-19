# INT-04 — Platform Engineering Lead

| Field | Value |
|---|---|
| Interviewee | Ben Sorensen, Head of Data Platform Engineering |
| Reports to | Chief Technology Officer |
| Interviewer | Platform architecture |
| Setting | Hartford, on site, week 2 of elicitation |
| Duration | 60 minutes |
| Purpose | Understand operational, ingestion and cost constraints the platform must live inside |

---

## Transcript

**§1 — Interviewer.** You have to run this. What do you need from it on day one?

**§2 — Ben.** To be able to answer three questions at three in the morning without reading
source code. Is it up. Is it behind. Which request failed and why. If I can't answer those
from telemetry, everything else you build is a liability I'm carrying.

**§3 — Interviewer.** Let's start with ingestion, because that's where your nights go.

**§4 — Ben.** Twenty-three source systems, but only five of them land between quarter to
six and seven in the evening, and those five are the whole problem. It isn't the count and
it isn't the daily total — we take about twenty-three million rows a day across everything,
and twelve and a half million of those are positions. It's that ten million rows arrive in
seventy-five minutes, and the two biggest overlap. The trading book runs six to half past,
the core ledger runs twenty past to ten to seven, so for ten minutes I'm taking eight and a
half million rows at once. All five block the close, so there's no slack anywhere. If one is
slow — and the custodian feed is late maybe twice a month — I need the other four to be
completely unaffected. Today a slow feed backs everything up, because it's one pipeline.

**§5 — Interviewer.** What is the actual deadline the ingestion has to hit?

**§6 — Ben.** Everything that arrives in the evening window has to be ingested, validated
and available by six the next morning, because that's when the analysts start. Practically
that means the ingest of a full daily close has to finish inside forty-five minutes once
the last file lands, or I've eaten my margin. And there are around ninety people on the
portal at peak, a hundred and forty during close week, out of about three hundred and fifty
named users.

**§7 — Interviewer.** What happens today if a batch is bad?

**§8 — Ben.** That's the worst part. It half-loads. Two million rows in, a validation rule
trips, and now the table has partial data that looks real. Somebody has to work out what to
delete. I want a batch to be all or nothing — it stages, it validates, and then it either
commits atomically or it never existed. If it fails I want the reason, per rule, per row
count, not a stack trace.

**§9 — Interviewer.** Let's talk cost, since you raised it before we started.

**§10 — Ben.** Storage is where this dies. Compliance wants seven years of every read
event. That's fourteen million events a year, so about a hundred million rows, and they
want them queryable. Then the auditor wants multi-gigabyte exports kept forever. Fifteen
pulls an engagement at up to eleven gigabytes, times four quarters, times seven years — the
arithmetic gets silly fast, and it's on premium storage because it's in the same database.

**§11 — Interviewer.** You proposed sampling the read events.

**§12 — Ben.** I did, and Marcus told me no, and on reflection he's right — a sampled
control isn't a control. But then somebody has to solve the cost, and it can't be solved by
me buying more disk every year. What I actually need is permission to treat old events
differently: keep them all, keep them verifiable, but don't keep them in the hot path. He
said he doesn't care if a four-year-old query takes an hour. That's the whole answer, if
somebody writes it down as a requirement instead of an assumption.

**§13 — Interviewer.** And the exports?

**§14 — Ben.** Same shape. I want to expire the payloads. Yvonne wants immutability. When
we actually talked it through, what she needs permanent is the manifest, which is tiny.
That works for me. My position: payload lives fourteen days by default, extendable per
export, then it's gone and regenerable on demand. If that's acceptable, my storage problem
becomes a compute problem, and compute I can schedule.

**§15 — Interviewer.** Back to operations. What's your availability requirement?

**§16 — Ben.** Nobody dies if the catalog is down at two in the afternoon on a Wednesday in
July. During close week and during a regulatory submission window it's different — that's
about eight days a month where an outage is a reportable delay. So I'd write it as
ninety-nine and a half percent overall, and ninety-nine point nine during declared close
windows. And I'd rather have a service that sheds load cleanly than one that tries to serve
everybody and gets slow for everybody.

**§17 — Interviewer.** Say more about that.

**§18 — Ben.** If we're saturated I want an immediate rejection with a retry hint, not a
thirty-second timeout. A fast no is operable. A slow maybe is what generates the four a.m.
call, because the queue backs up, health checks start failing, and something restarts in
the middle of a close. I've lived that one.

**§19 — Interviewer.** Deployment — what are your constraints?

**§20 — Ben.** I deploy during the day and I don't take the service down to do it. Which
means every schema migration has to be backward compatible for at least one release,
because for a few minutes both versions are running. That's non-negotiable and it's the
rule people forget until it bites. Also: containers, no root, config from the environment,
no secrets in images. Our container scanner blocks those and I'm not making exceptions.

**§21 — Interviewer.** What about long-running downloads during a deploy?

**§22 — Ben.** Drain them. If someone is nine gigabytes into an eleven gigabyte download I
don't want to kill it, but I also can't wait forever. Give me a bounded drain — finish what
you can inside a deadline, then stop accepting and shut down cleanly. And whatever the
deadline is, make it configuration, because I'll want to change it at three in the morning
without a release.

**§23 — Interviewer.** Anything you want that you know you won't get in the first version?

**§24 — Ben.** Automatic tiering to cold object storage with transparent rehydration.
That's the proper answer to the retention cost problem. I know it's a chunk of work and I
know expiry plus regeneration gets me most of the way there. So: not now, but design the
storage port so that adding a tier later isn't a rewrite.

**§25 — Interviewer.** Last one. What would make you trust this thing?

**§26 — Ben.** That every request has an identifier I can follow from the log line, through
the trace, into the other service and back. Half my incidents are twenty minutes of
correlating timestamps across two systems. If that's solved I'll forgive a lot.

---

## Findings

| ID | Finding | Type | Turn |
|---|---|---|---|
| INT-04-F01 | Operator must answer "is it up / is it behind / what failed and why" from telemetry alone | need | §2 |
| INT-04-F02 | 5 of 23 source systems deliver inside 17:45–19:00, carrying ~9.95M rows in 75 minutes; the two heaviest overlap for 10 minutes at ~8.5M rows in flight. All five block the close. Concentration, not count or daily total, is the problem | constraint | §4 |
| INT-04-F03 | ~12.4M position rows per daily close; ~23.1M total row intake per weekday across all feeds | number | §4 |
| INT-04-F04 | A slow source system must not block ingestion of the others; bulkhead sizing follows the overlap case, not the average | need | §4 |
| INT-04-F05 | Daily close data must be ingested, validated and available by 06:00 ET | number | §6 |
| INT-04-F06 | Full daily close ingest must complete within 45 minutes of last file arrival | number | §6 |
| INT-04-F07 | 350 named portal users; 90 concurrent at peak; 140 during close week | number | §6 |
| INT-04-F08 | Batch ingestion must be atomic: stage, validate, then commit or never existed | need | §8 |
| INT-04-F09 | Failure reporting must be per rule with row counts, not stack traces | need | §8 |
| INT-04-F10 | ~100M access event rows accumulate over the 7-year retention period | number | §10 |
| INT-04-F11 | Old audit events may leave the hot query path provided they are retained and remain verifiable | need | §12 |
| INT-04-F12 | Export payload default lifetime 14 days, extendable per export, then regenerable on demand | need | §14 |
| INT-04-F13 | Availability: 99.5% overall, 99.9% during declared close and submission windows (~8 days/month) | number | §16 |
| INT-04-F14 | Under saturation, reject immediately with a retry hint rather than degrade for all callers | need | §16, §18 |
| INT-04-F15 | Zero-downtime deploys; every migration backward compatible for at least one release | need | §20 |
| INT-04-F16 | Non-root containers, environment-supplied configuration, no secrets in images | constraint | §20 |
| INT-04-F17 | Graceful shutdown must drain in-flight long downloads within a configurable bounded deadline | need | §22 |
| INT-04-F18 | Cold-tier storage with transparent rehydration — deferred; storage port must not foreclose it | rejected | §24 |
| INT-04-F19 | End-to-end correlation identifier traceable across logs, traces and both services | need | §26 |

## Conflicts raised

**C-03 — Total retention vs. cost.** Counterpart to INT-02 §14. Ben withdraws the sampling
proposal (§12) and reframes the need as tiered access rather than reduced retention,
explicitly relying on Marcus's concession that historical queries may be slow. The
requirement that emerges is: retain everything, keep it verifiable, allow cold-path query
latency for aged data.

**C-04 — Immutability vs. storage cost.** Counterpart to INT-03 §12. Resolved identically
from both sides: permanent manifest, expiring payload, verified regeneration.

**C-06 — Availability target vs. load shedding.** Ben prefers a service that sheds load
cleanly over one that maintains nominal availability while degrading for everyone (§18).
This makes explicit rejection under saturation a *requirement*, not a fallback, and it must
be reflected in how the availability SLO is measured.

## Rejected or deferred

| ID | Item | Decision | Reason recorded |
|---|---|---|---|
| INT-04-D01 | Automatic tiering to cold object storage with transparent rehydration | **Deferred** | Expiry plus verified regeneration delivers most of the benefit (§24). Constraint recorded: the object storage port must be shaped so that adding a tier is additive. |
| INT-04-D02 | One-in-ten sampling of read events | **Withdrawn by proposer** | See §12 and INT-02-D01. |
