# Source System Inventory

> **Reference document.** The ingestion adapters, the per-source validation rules, the
> retry policy per system and the bulkhead sizing in Service B are all derived from this
> table. It is meant to be opened directly, not read as narrative.
>
> Context for why this inventory matters: `scenario.md` §5.
> All times are Eastern Time. Volumes are per delivery.

---

## 1. Inventory

**Delivery mode** is what the ingestion adapter must implement:
`file drop` (the system deposits a file and the platform detects it), `API` (the platform
calls the system), `queue` (the system publishes messages the platform consumes),
`direct pull` (the platform extracts from the system's own store).

**Blocks close** is whether the daily group close cannot complete without this delivery.

| # | Source system | Domain | Frequency | Format | Delivery mode | Window (ET) | Typical volume | Blocks close |
|---|---|---|---|---|---|---|---|---|
| S-01 | Core banking ledger | Loans, deposits | Daily | Fixed-width, gzip | file drop | 18:20–18:50 | 6.1M rows | Yes |
| S-02 | Trading book position keeper | Positions | Daily | CSV, gzip | file drop | 18:00–18:30 | 2.4M rows | Yes |
| S-03 | Market data vendor A | Prices, curves | Daily | CSV | file drop | 17:45–18:10 | 900k rows | Yes |
| S-04 | Market data vendor B | Prices, credit spreads | Daily | JSON lines | API | 17:45–18:10 | 340k rows | Yes |
| S-05 | Custodian feed | AM holdings | Daily | CSV | file drop | 20:00–21:00 | 1.8M rows | Yes |
| S-06 | Fund accounting | NAV, fund positions | Daily | CSV | file drop | 21:30–22:15 | 480k rows | No |
| S-07 | Insurance policy admin | Policies, reserves | Monthly | Fixed-width | file drop | Day+2, 02:00–06:00 | 3.2M rows | Yes (monthly close) |
| S-08 | Collateral management | Collateral, haircuts | Daily | CSV | file drop | 18:30–19:00 | 210k rows | Yes |
| S-09 | Counterparty master | Reference | Daily | CSV | direct pull | 06:00–06:30 | 84k rows | Yes |
| S-10 | Instrument master | Reference | Daily | CSV | direct pull | 06:00–06:30 | 1.1M rows | Yes |
| S-11 | FX rates service | Reference | Daily | JSON | API | 17:30 | 400 rows | Yes |
| S-12 | Credit risk rating engine | Ratings, PD/LGD | Weekly | Parquet | file drop | Sat 02:00–05:00 | 740k rows | No |
| S-13 | Treasury / ALM system | Cashflows | Daily | CSV | file drop | 19:00–19:40 | 1.4M rows | Yes |
| S-14 | General ledger | Balances | Daily | Fixed-width | file drop | 22:00–23:00 | 620k rows | Yes |
| S-15 | Regulatory capital calculator | RWA components | Daily | Parquet | file drop | 23:15–00:30 | 2.9M rows | Yes |
| S-16 | CECL allowance engine | Expected loss | Monthly | Parquet | file drop | Day+3 | 5.4M rows | Yes (monthly close) |
| S-17 | Payments hub | Transactions | Continuous, cut 20:00 | JSON lines | queue | continuous | 4.8M rows/day | Yes |
| S-18 | HR / entitlements directory | Identities, roles | Daily | JSON | API | 05:00 | 4.1k rows | No |
| S-19 | Policy document repository | Documents | Continuous | PDF, DOCX | API | continuous | ~90 docs/day | No |
| S-20 | Internal audit findings system | Documents | Continuous | PDF, JSON | queue | continuous | ~15 findings/day | No |
| S-21 | Risk committee pack archive | Documents | Monthly | PDF | file drop | Day+8 | ~120 docs | No |
| S-22 | Model documentation library | Documents | Continuous | PDF, DOCX | API | continuous | ~25 docs/week | No |
| S-23 | Regulatory submission archive | Documents | Per filing | PDF, XML | file drop | per return | ~34 per quarter | No |

### 1.1 Distribution

| Delivery mode | Count | Systems |
|---|---|---|
| file drop | 14 | S-01, S-02, S-03, S-05, S-06, S-07, S-08, S-12, S-13, S-14, S-15, S-16, S-21, S-23 |
| API | 5 | S-04, S-11, S-18, S-19, S-22 |
| queue | 2 | S-17, S-20 |
| direct pull | 2 | S-09, S-10 |

| Blocks close | Count |
|---|---|
| Yes (daily group close) | 13 |
| Yes (monthly close only) | 2 |
| No | 8 |

### 1.2 Row arithmetic

Two different totals are in use and must not be confused.

| Measure | Value | Composition |
|---|---|---|
| Position rows per daily close (`VD-2`) | ~12.4M | S-01, S-02, S-05, S-06, S-08, S-13 |
| Total row intake per ordinary weekday | ~23.1M | all daily feeds, including reference, prices, RWA components and payments |

---

## 2. Structural observations

These are the two facts from this table that shape the ingestion design. Both were derived
from the table and checked against it.

### 2.1 The evening close is concentrated, not merely busy

Five systems deliver strictly inside the 17:45–19:00 window: **S-01, S-02, S-03, S-04 and
S-08**. Between them they carry **~9.95M rows in 75 minutes**, of which 8.71M are position
rows. Extending to the adjacent deliveries — S-11 at 17:30 and S-13 opening at 19:00 —
gives seven systems and ~11.35M rows across 130 minutes.

The count is not the argument. The concentration is:

- The two heaviest deliveries **overlap**. S-02 runs 18:00–18:30 and S-01 runs 18:20–18:50,
  so between 18:20 and 18:30 the platform is receiving both. Those two alone are **8.5M
  rows**, 85% of the window's volume, in flight at the same time.
- S-01 is not merely the largest; it is 2.5× the next delivery (S-02, 2.4M). Against the
  mean delivery inside the window it is **3.1×** (1.99M, five deliveries totalling 9.95M);
  against the mean daily delivery it is **4.0×** (1.54M, fifteen daily deliveries totalling
  ~23.1M). A pool sized on either mean is undersized for S-01 by that factor — and sizing
  on a mean is the wrong exercise anyway, because the binding case is the overlap below,
  not any single delivery.
- S-01, S-02, S-03, S-04 and S-08 all block the daily close. There is no slack: a stall in
  any one of them is a close delay, not a degraded feed.

**What this forces.** A bulkhead per source system, so that a stalled or slow delivery
cannot consume the capacity the others need (REQ-B-06, NFR-11). Bulkhead sizing is driven
by the overlap case — two concurrent heavy batches plus three light ones — not by the
per-day average. And backpressure on the staging write path must hold under a 6.1M-row
delivery arriving while a 2.4M-row delivery is mid-flight (NFR-18).

### 2.2 There are three ingestion profiles, not two

An earlier formulation of this observation split the table as "documents arrive
continuously, positions arrive in bursts". Checked against the inventory, that split is
wrong in both directions: two document sources are calendar-driven bursts, and one
structured source is continuous.

| Profile | Systems | Behaviour | What the design owes it |
|---|---|---|---|
| **Windowed transactional batch** | S-01–S-16 and S-18 — 17 systems | Bursty, deadline-bound, all-or-nothing | Staging area, atomic commit, per-source bulkhead, per-rule validation reporting |
| **Continuous stream** | S-17 (structured, 4.8M rows/day), S-19, S-20, S-22 (documents) — 4 systems | Steady low rate, no deadline, no batch boundary | Incremental indexing, idempotent consumption, a cut-off that converts the stream into a closeable period for S-17 |
| **Calendar-driven document burst** | S-21 (~120 docs at Day+8), S-23 (~34 per filing) — 2 systems | Small volume, arrives all at once, tied to the reporting calendar | Nothing special in throughput terms; but this is the most audit-relevant material in the corpus, so its indexing must not queue behind bulk reindex traffic |
| **Total assigned** | **23 of 23** | — | — |

**Profile and delivery mode are independent axes.** They are routinely confused and must not
be. S-04 (market data vendor B) arrives over an API, but it is daily, blocks the close and
lands inside the concentrated window, so it belongs to the windowed transactional profile
and needs the same staging, atomic commit and bulkhead as a file drop. S-18 (HR /
entitlements) is likewise a daily windowed batch that happens to arrive over an API.
Conversely S-17 arrives over a queue and is genuinely continuous. The delivery mode decides
which adapter reads it; the profile decides how the ingestion pipeline behind that adapter
must behave.

**What this forces.** The payments hub (S-17) is the awkward case and worth naming
explicitly: it is a continuous structured feed that nonetheless has to participate in a
close, which is why it carries a 20:00 cut-off. The cut-off is what turns an unbounded
stream into a batch with a boundary that can be committed atomically and reproduced later.
Without it, no run against payments data would be replayable, and REQ-B-09 would not hold.

---

## 3. Notes for adapter design

- Fourteen of twenty-three systems deliver by file drop. The file-drop adapter is the one
  that has to be excellent; the other three modes are comparatively low-volume.
- Four distinct formats arrive: fixed-width, CSV, JSON lines, Parquet. Fixed-width carries
  the single largest daily delivery (S-01, 6.1M rows) and the general ledger (S-14), so it
  is not a legacy afterthought. The largest deliveries overall are S-01 (6.1M, fixed-width),
  S-17 (4.8M/day, JSON lines), S-15 (2.9M, Parquet) and S-02 (2.4M, CSV) — every format
  carries a heavy feed, so none of the four readers can be treated as a low-effort path.
- Retry policy differs by mode. A file drop can be retried freely from the deposited file.
  A queue consumer must be idempotent and cannot replay at will. A direct pull competes for
  the source system's own capacity and needs a concurrency cap on our side.
- Reference data (S-09, S-10, S-11) arrives before or well ahead of the positions it
  describes. An ingestion of positions referencing an instrument absent from the master is
  a validation finding, not a fatal error, and must be reported per rule (REQ-B-05).
