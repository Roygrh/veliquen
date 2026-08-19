# Merviquen Financial Group — Scenario

> **Status:** F0-1. Companion documents: `source-systems.md`, `interviews/`.
> **Audience:** anyone reading this repository cold. Nothing here assumes prior context.

---

## 1. The organization

Merviquen Financial Group is a fictional US-headquartered financial group used as the
problem setting for this platform. It is invented; the regulatory frameworks it operates
under are real.

| Attribute | Value |
|---|---|
| Headquarters | Hartford, Connecticut, United States |
| Total consolidated assets | ~US$25bn |
| Assets under management | ~US$41bn |
| Employees | ~4,100 |
| Business lines | Commercial banking · Asset management · Insurance |
| Legal entities in scope | 6 |
| Jurisdictions | United States (primary) · Canada · United Kingdom · Bermuda |
| Accounting framework | US GAAP, with CECL for credit loss estimation |
| Consolidated prudential supervisor | Office of Consolidated Prudential Supervision (OCPS) — fictional |
| External auditor | Harlan & Whitcombe LLP — fictional |

Merviquen sits in the segment that has crossed the thresholds for enhanced prudential
supervision but does not have the data infrastructure of a globally systemic bank. That
gap is the reason this platform exists.

### 1.1 Naming rule for this repository

The OCPS is fictional and every filing deadline, return name and submission threshold in
this repository is set by the OCPS. Real framework names are used because they are
principles that can be cited accurately; real form numbers, schedule codes and statutory
deadlines are not used, because a factual error there would cost more credibility than the
realism gains.

---

## 2. Regulatory frameworks that anchor the scenario

**BCBS 239 — Principles for effective risk data aggregation and risk reporting.** The
backbone. It requires accuracy and integrity, completeness, timeliness, adaptability, and
traceable lineage for risk data. It is, in effect, this platform's mandate written as
supervisory text. Principles 3 (accuracy and integrity), 4 (completeness), 5 (timeliness),
6 (adaptability) and 7 (accuracy of reporting) map directly onto capabilities built here.

**Basel III — capital and liquidity reporting.** Supplies the figures that must be
reproducible: risk-weighted assets, capital ratios, liquidity coverage. These are the
numbers an auditor points at when asking "show me how you got this".

**SR 11-7 — supervisory guidance on model risk management (Federal Reserve / OCC).**
Requires model versioning, independent validation, documented assumptions and reproducible
evidence of model output. This is the direct justification for Service B: a calculation run
is not credible unless the data snapshot, engine version, parameters and approvals that
produced it are recorded and replayable.

**SOX-style internal control over financial reporting, and general IT controls.** Supplies
segregation of duties, four-eyes approval, change control and access logging. This is the
direct justification for the governance and audit capability.

---

## 3. The core problem, in one sentence

> Every figure Merviquen reports to a supervisor or an auditor must be reproducible
> exactly, with verifiable evidence of which data, which engine version, which parameters
> and which approvals produced it; and every access to the underlying information must be
> recorded in a way that cannot be altered afterwards.

### 3.1 What breaks today

Three failure modes, described by the people who live with them (see `interviews/`):

1. **Provenance is reconstructed by hand.** When the auditor asks how a reported figure was
   produced, an analyst rebuilds the answer from emails, spreadsheet copies and memory. It
   takes days and the answer is not verifiable.
2. **Finding the right data is social, not systematic.** Analysts ask colleagues which
   extract is authoritative. The wrong extract is occasionally used, and the error is found
   downstream.
3. **Access control is documented but not evidenced.** Permissions exist; the record of who
   actually looked at what, and under which justification, is partial.

---

## 4. Actors

| Actor | Primary need | Service consumed | Interview |
|---|---|---|---|
| Risk analyst | Find the authoritative dataset and know whether it is approved | A | INT-01 |
| Compliance officer | Know who accessed what, when, and under what justification | B | INT-02 |
| External auditor | Reproduce a reported figure and take away verifiable evidence | A and B | INT-03 |
| Platform engineering lead | Operate it, observe it, and keep it affordable | Both | INT-04 |
| Close owner | Run, validate and approve the period batch | B | — (represented in INT-01) |
| Source system | Deliver data inside the close window | B | — (see `source-systems.md`) |

---

## 5. Source systems

Twenty-three systems feed the platform. The full inventory — frequency, format, delivery
mode, window, volume and whether the system blocks the close — lives in
**[`source-systems.md`](source-systems.md)**, together with the two structural observations
derived from it.

It is a separate document rather than a section here because it is a working reference, not
narrative: the ingestion adapters, the per-source validation rules, the retry policy per
system and the bulkhead sizing in Service B are all read off that table, and it will be
consulted far more often than this page.

The one point worth carrying here, because it is the reason Service B is shaped the way it
is: the systems are not grouped by business purpose but by **delivery behaviour**, and the
evening close is concentrated rather than merely busy. Five systems deliver inside a
75-minute window, the two heaviest overlap, and all five block the daily close.

---

## 6. Volume drivers

Total assets by itself constrains nothing. These six numbers do, and every quantified
non-functional requirement in `nfrs.md` traces to one of them.

| # | Driver | Value | Growth | Derived from |
|---|---|---|---|---|
| VD-1 | Source systems | 23 | +2–3 per year | `source-systems.md` §1 |
| VD-2 | Positions per daily close | ~12.4M rows across all books | +8% per year | `source-systems.md` §1.2 |
| VD-3 | Document corpus | ~480,000 documents, ~40 pages average, ~2.1 TB raw | +6,000 docs/month | INT-01 §12, `source-systems.md` S-19..S-23 |
| VD-4 | Concurrent portal users | 350 named, 90 peak concurrent, 140 during close week | flat | INT-04 §6 |
| VD-5 | Reports per period | 34 regulatory returns per quarter, 11 monthly, ~120 internal committee packs per quarter | flat | INT-01 §4 |
| VD-6 | Retention | 7 years online for reported figures and access logs; 10 years for model evidence; lineage of official figures retained indefinitely | — | INT-02 §14, INT-03 §10 |

### 6.1 Derived scale that the platform must survive

- A single quarter-end export for the external auditor is **4–11 GB** (INT-03 §8).
- The catalog holds **~2,800 dataset versions** after three years at the observed rate.
- The audit event log accrues **~14M events per year** at current access patterns
  (INT-02 §12).
- The search index holds the document corpus plus catalog metadata: **~480k documents plus
  ~2,800 dataset version records**.

---

## 7. Out of scope for the scenario

Stated here so no reader assumes otherwise:

- No real calculation engine. Runs execute simulated work with a configurable resource
  profile. What is demonstrated is orchestration, reproducibility and evidence — not the
  financial formula.
- No real federated identity provider. A local issuer is implemented behind a port.
- No multi-tenancy. Documented as a possible evolution in an ADR.
- No production deployment to a paid cloud.
