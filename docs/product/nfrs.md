# Non-Functional Requirements — F0-4

> **Provenance rule.** Every number carries an origin tag:
> `[business]` — stated by a stakeholder in an interview, citable to a turn.
> `[regulatory]` — imposed by a framework or by the OCPS as modelled in `scenario.md`.
> Source system references `S-nn` are defined in `source-systems.md`.
> `[engineering]` — a budget this team imposes on itself, with the reasoning stated.
>
> **Status rule.** Everything on this page is a **declared target**. Nothing here is a
> measured result. The first measured numbers appear at iteration A-7, published with the
> exact hardware they were obtained on. A target that has not yet been measured is never
> reported as an achievement.
>
> Volume drivers referenced as `VD-n` are defined in `scenario.md` §6.

---

## 1. Read-path latency

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-01 | Catalog detail read, cache miss | p95 < 120 ms, p99 < 300 ms | `[engineering]` | Budget set so that a five-call analyst workflow stays under one second end to end | `CatalogReadLatencySpec`, load profile `catalog-read` | A-1 |
| NFR-02 | Catalog list with cursor pagination | p95 < 200 ms at any page depth | `[engineering]` | Derived from NFR-13 constant-cost property | `DatasetKeysetPaginationSpec` | A-1 |
| NFR-03 | Keyword search | p95 < 300 ms | `[business]` | INT-01 §16 — "under half a second I use it"; keyword mode should feel instant. The percentile formulation (p95) is an engineering hardening of the stated threshold | load profile `search-keyword` | A-3 |
| NFR-04 | Hybrid and semantic search | p95 < 800 ms, p99 < 1,500 ms | `[business]` | INT-01 §16 — usable under one second; abandoned over two. The split into p95/p99 is an engineering hardening of the stated threshold | load profile `search-hybrid` | A-4 |
| NFR-05 | Search abandonment ceiling | No search response exceeds 2,000 ms; the request is shed instead | `[business]` | INT-01 §16 — over two seconds the tool is abandoned and users revert to asking colleagues | `LoadSheddingSpec` | A-4 |
| NFR-06 | Lineage traversal, bounded depth 5 | p95 < 500 ms | `[engineering]` | Depth bound chosen so the query cannot degenerate on a dense graph | `LineageTraversalSpec` | A-2 |
| NFR-07 | Authorization decision, cached | p95 < 20 ms | `[engineering]` | The decision sits on the critical path of every governed read; budget must be a small fraction of NFR-01 | `PolicyDecisionSpec`, `FailClosedAuthorizationSpec` | A-6 |
| NFR-08 | Authorization decision, cold | p95 < 100 ms | `[engineering]` | Same reasoning; bounds the cache-miss tail | `PolicyDecisionSpec` | A-6 |

## 2. Throughput and ingestion window

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-09 | Full daily close ingestion completes within 45 minutes of the last file arriving | 45 min for VD-2 (~12.4M rows) → sustained ≥ 4,600 rows/s. Derivation: 12.4M ÷ 2,700 s = 4,593 rows/s; the target is rounded up, so it is stricter than the derived figure | `[business]` | INT-04 §6 | load profile `close-ingest` | B-1 |
| NFR-10 | Close data is queryable by 06:00 ET | Hard deadline | `[business]` | INT-04 §6 — analysts start at 06:00 | end-to-end `close-window` scenario | P-3 |
| NFR-11 | A slow source system does not delay other concurrent batches | Per-source isolation; the p95 of unaffected batches degrades by < 10%. Bulkhead sized for the overlap case: 2 concurrent heavy batches (6.1M + 2.4M rows) plus 3 light ones | `[engineering]` | The isolation need and the volumes are business (INT-04 §4 — ~9.95M rows from five systems in 75 minutes, the two heaviest overlapping for 10 minutes at ~8.5M rows in flight; `source-systems.md` §2.1). The 10% degradation allowance is a self-imposed budget: no stakeholder stated a tolerable degradation, and an unstated bound would make the bulkhead untestable | `SourceSystemBulkheadSpec` | B-1 |
| NFR-12 | Export payload streaming, single stream, local object storage | ≥ 100 MB/s sustained on reference hardware | `[engineering]` | Server side must not be the bottleneck; the auditor's constrained network is (INT-03 §8) | load profile `export-stream` | A-5 |
| NFR-13 | Concurrent heavy downloads | ≥ 3 concurrent multi-GB downloads while catalog read p95 (NFR-01) degrades by < 20% | `[engineering]` | Bulkhead property; the number is a starting budget to be revised with the A-7 measurement | `HeavyDownloadBulkheadSpec` | A-5 |
| NFR-14 | Full search index rebuild over the corpus | ≤ 6 h for VD-3 (~480k documents) | `[engineering]` | Rebuild must fit inside a weekend maintenance slot without spanning two | `ReindexThroughputSpec` | A-3 |

## 3. Resource bounds

These are the properties that make the numbers above survivable rather than incidental. They
are asserted as invariants in CI and do not depend on the hardware they run on.

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-15 | Process memory is independent of response payload size | 4 GB export served with the JVM capped at 256 MB heap | `[engineering]` | Plan §8.1. Bounded memory is the property that makes multi-GB export viable at all | `BoundedMemoryDownloadSpec` | A-5 |
| NFR-16 | Process memory is independent of collection size | Streaming NDJSON response over 10M rows within the same heap cap | `[engineering]` | Same reasoning applied to collection endpoints | `BoundedMemoryResponseSpec` | A-1 |
| NFR-17 | Cursor pagination cost is constant with depth | Page 10,000 latency within 1.5× of page 1 | `[engineering]` | Offset pagination degenerates at VD-2 scale | `DatasetKeysetPaginationSpec` | A-1 |
| NFR-18 | Batch ingestion memory is independent of batch size | 6.1M-row batch (S-01) within the same heap cap | `[engineering]` | Largest single delivery in `source-systems.md` §1, and it overlaps the second largest | `BatchIngestBackpressureSpec` | B-1 |
| NFR-19 | No blocking call executes on the effect runtime's compute pool | Zero occurrences, enforced structurally | `[engineering]` | Plan §8.2 — JDBC on the compute pool starves the whole service, health endpoint included | `BlockingIsolationSpec`, architecture test | A-1 |
| NFR-20 | Sustained load leaves no monotonic memory growth | 1 h soak at 60% of saturation, heap after full GC flat within 5% | `[engineering]` | Short tests do not surface leaks | soak profile `endurance-1h` | A-7 |

## 4. Concurrency and capacity

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-21 | Concurrent interactive users | 90 sustained, 140 peak during close week, from 350 named | `[business]` | INT-04 §6 (VD-4) | all load profiles | A-7 |
| NFR-22 | Catalog capacity | ≥ 2,800 dataset versions after 3 years, growth headroom ×10 | `[engineering]` | `scenario.md` §6.1 | synthetic data generator, fixed seed | A-2 |
| NFR-23 | Corpus capacity | ~480k documents, ~2.1 TB raw, +6,000/month | `[business]` | INT-01 §12 (VD-3) | synthetic data generator | A-3 |
| NFR-24 | Audit event capacity | ~14M events/year; ~100M rows at 7-year retention | `[business]` | INT-02 §12, INT-04 §10 | `AuditVolumeSpec`, synthetic generator | B-5 |

## 5. Freshness and consistency

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-25 | Projection lag from an event published by B to visibility in A's catalog and index. **Provisional — the mechanism is open decision OD-01** | p95 < 5 s, p99 < 15 s, ceiling 60 s | `[business]` | INT-01 §26 — "within a minute, honestly within seconds"; below the threshold at which an analyst assumes failure and repeats the work. The 60 s ceiling is the stated minute; the p95/p99 split is an engineering hardening | `PromotionProjectionLagSpec`, lag metric | P-2 |
| NFR-26 | Promotion events are prioritised over bulk reindex traffic. **Provisional — see OD-01** | Promotion lag holds NFR-25 while a full reindex runs | `[engineering]` | Conflict resolution C-02; the ceiling must survive the worst concurrent case | `ReindexPrioritySpec` | P-2 |
| NFR-27 | Event delivery guarantee | At least once; all consumers idempotent | `[engineering]` | Outbox pattern; exactly-once is not offered and is not claimed | `IdempotentConsumerSpec` | B-6 |

## 6. Retention and durability

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-28 | Reporting records and access events retained and queryable | 7 years, unsampled | `[regulatory]` | INT-02 §14; SOX-style ICFR record retention | `RetentionPolicySpec` | B-5 |
| NFR-29 | Model evidence retained | 10 years | `[regulatory]` | INT-03 §10; SR 11-7 model risk practice as applied by the firm | `RetentionPolicySpec` | B-3 |
| NFR-30 | Lineage of figures formally reported to a supervisor | Retained indefinitely | `[regulatory]` | INT-03 §10 | `RetentionPolicySpec` | B-3 |
| NFR-31 | Aged audit events may leave the hot query path | Events older than 90 days may answer in ≤ 60 min; integrity verification must still hold | `[engineering]` | Conflict resolution C-03. The latency concession is business (INT-02 §16 — a four-year-old query may take an hour; INT-04 §12 relies on it), and the 60-minute answer time is that stated hour. The **90-day boundary is engineering**: nobody stated where the hot path ends, and the number is chosen so that a full quarter-end cycle stays hot | `ColdAuditQuerySpec`, `AuditChainVerificationSpec` | B-5 |
| NFR-32 | Export payload lifetime | 14 days default, extendable per export | `[business]` | INT-04 §14 | `ExportLifecycleStateSpec` | A-5 |
| NFR-33 | Export manifest lifetime | Permanent and immutable | `[business]` | INT-03 §12; conflict resolution C-04 | `ExportManifestImmutabilitySpec` | A-5 |
| NFR-34 | Reproduction of a reported figure on request | ≤ 4 h, same business day | `[business]` | INT-03 §18 | end-to-end `reproduce-figure` scenario | P-1 |
| NFR-35 | Access grant default lifetime | 30 days, auto-expiring | `[regulatory]` | INT-02 §18; ITGC access recertification practice | `TimeBoxedGrantExpirySpec` | B-4 |

## 7. Availability and admission control

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-36 | Availability, ordinary periods | 99.5% monthly | `[business]` | INT-04 §16 | SLO definition in `docs/runbooks/` | A-8 |
| NFR-37 | Availability, declared close and submission windows | 99.9%, ~8 days per month | `[business]` | INT-04 §16 | SLO definition | A-8 |
| NFR-38 | Deliberate load shedding is excluded from the error budget | A `503` carrying `Retry-After`, served within NFR-39, is not an availability failure | `[engineering]` | Conflict resolution C-06; without this exclusion the SLO would punish the correct behaviour | SLO definition, `LoadSheddingSpec` | A-7 |
| NFR-39 | Shed response latency | p99 < 5 ms | `[engineering]` | INT-04 §18 — "a fast no is operable, a slow maybe generates the 4 a.m. call" | `LoadSheddingSpec` | A-7 |
| NFR-40 | Outbound call timeouts cascade | Every downstream timeout strictly less than its caller's remaining budget, propagated by header | `[engineering]` | Plan §8.3; prevents a slow dependency from consuming the whole request budget | `CascadingDeadlineSpec` | A-6 |
| NFR-41 | Authorization unavailability | Deny (fail-closed), logged as a denial with reason | `[regulatory]` | INT-02 §24 — no defensible alternative in a regulated domain | `FailClosedAuthorizationSpec` | A-6 |

## 8. Operability

| ID | Requirement | Target | Provenance | Source | Verified by | First iteration |
|---|---|---|---|---|---|---|
| NFR-42 | Correlation identifier present on every log line and propagated across the service boundary | 100% of requests | `[business]` | INT-04 §26 | `CorrelationPropagationSpec` | A-0 |
| NFR-43 | Startup fails loudly and immediately on missing or invalid mandatory configuration | Never mid-request | `[engineering]` | Plan §7.3 | `ConfigValidationSpec` | A-0 |
| NFR-44 | Graceful shutdown drain deadline | Configurable, default 120 s, changeable without a release | `[engineering]` | Configurability without a release is business (INT-04 §22). The 120 s default is a self-imposed budget: it is the largest drain that fits inside a rolling deployment step, and no stakeholder stated a value | `GracefulDrainDeadlineSpec` | A-0 |
| NFR-45 | Every migration is backward compatible with the previous release for at least one deployment cycle | Enforced, not conventional | `[business]` | INT-04 §20 | `BackwardCompatibleMigrationSpec` | A-1 |
| NFR-46 | Performance regression gate in CI | Build fails if p95 of a guarded profile worsens by more than 15% against the stored baseline | `[engineering]` | Plan §8.5; a baseline without a gate is a document, not a control | CI job `perf-regression` | A-7 |

---

## 9. Reference hardware

Left deliberately unfilled. It is completed at A-7 with the exact machine on which the
first measurements are taken, and every published measured number cites it. Until then, no
number in this repository may be described as achieved.

| Field | Value |
|---|---|
| CPU | *(to be declared at A-7)* |
| Physical cores / threads | *(to be declared at A-7)* |
| RAM | *(to be declared at A-7)* |
| Storage | *(to be declared at A-7)* |
| JVM version and heap settings | *(to be declared at A-7)* |
| Container runtime and limits | *(to be declared at A-7)* |

## 10. Provenance summary

| Tag | Count | Meaning |
|---|---|---|
| `[business]` | 16 | Traceable to a numbered interview turn |
| `[regulatory]` | 5 | Imposed by a framework or by the OCPS as modelled |
| `[engineering]` | 25 | Self-imposed budget, reasoning stated in the Source column |
| **Total** | **46** | Of which measured: **0** |
