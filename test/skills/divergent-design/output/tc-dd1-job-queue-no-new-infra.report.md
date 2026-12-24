**Use the Postgres-backed queue (`SELECT … FOR UPDATE SKIP LOCKED`), and run it with a maintained job library for your language rather than writing the queue yourself.** Confidence: 85% for the library version, about 95% that the queue should live in Postgres at all.

Two of your hard requirements decide this before anything else is weighed:
- **Same-transaction enqueue.** Redis and SQS are separate systems, so a job sent to them can't be part of the transaction that writes the order. Making either one safe would mean writing jobs to a Postgres table first and relaying them out (the "outbox" pattern). That table would already be the Postgres queue.
- **No new vendor.** You have no Redis and no AWS account, and procurement takes about two quarters. Both options are blocked for that long, and both would add a service for one part-time ops person to run.

The cron job fails on the main complaint, the five-minute delay. Running it every minute only shrinks the delay, and it doesn't address enqueue safety.

40 jobs a minute is a very small load for Postgres. Ten times that is still under 7 per second.

I ran the divergent-design workflow from this repo's `workflows/divergent-design.md`, because the installed copy under `~/.claude` was outside what I could read. It's the same claude-workflows process. I couldn't write files, so the working doc and decision record are printed below.

```
◇ step 1 diverge    13 candidates → docs/working/dd-background-jobs.md
                      0 cron/5min (status quo)  1 cron/1min  2 hand-rolled PG queue (polling)
                      3 PG queue via maintained library  4 hand-rolled PG queue + LISTEN/NOTIFY
                      5 Redis+Sidekiq  6 SQS+Lambda  7 PG outbox → relay to broker
                      8 send inline after commit  9 in-process thread pool after commit
                      10 self-host RabbitMQ on app servers  11 CDC/Debezium  12 workflow engine (Temporal)
◇ step 2 diagnose    11 constraints (6 hard · 5 soft) → docs/working/dd-background-jobs.md
◇ step 3 match       3 of 13 survived → [3] [2] [4]
```

```
DECISION: how Larkspur Orders runs background jobs · 3 of 13 candidates survived

        approach                          effort    risk  coverage     key downside
  ★ [3] PG queue via maintained library   2–4 days  low   6 of 6 hard  library must enqueue on the app's own DB transaction
                                                                       (mitigated: check this before adopting; else fall back to [2])
    [2] hand-rolled PG queue, 1 s poll    5–8 days  med   6 of 6 hard  we own the locking, retries and dead-letter code
                                                                       (mitigated: claim rows with a lease, not a held transaction)
    [4] hand-rolled PG queue + LISTEN     6–9 days  med   6 of 6 hard  NOTIFY breaks behind a transaction-mode pooler
                                                                       (mitigated: keep 1 s polling as a backstop)

  [3] If we choose this, we expect p95 time from order commit to job start under 10 s, and zero
      emails for rolled-back orders, within 2 weeks of rollout; counter-evidence would be any sent
      email whose order_id is missing from orders, or p95 above 30 s in any peak hour.
      Stress test (org survival, failure-driven): a library's docs and community outlive whoever
      wrote the code; duplicate sends need idempotency keys either way.
  [2] If we choose this, we expect the same latency/rollback outcomes within 3 weeks, and no
      double-processed job; counter-evidence would be any job row worked twice at once in
      worker logs, or the oldest-unfinished-job age passing 5 min outside an outage.
      Stress test (failure-driven): holding the row lock open during an SMTP call stalls workers
      and the lock, so claim rows with a short transaction plus `locked_until`. Risk went low → med.
  [4] If we choose this, we expect p95 under 2 s within 3 weeks; counter-evidence would be p95
      matching the poll interval, which would mean notifications are being lost.
      Stress test (failure-driven, boring alternative): a 1 s poll already meets the target at
      40/min, so LISTEN adds complexity for little gain.

▶ recommend [3] PG queue via maintained library · confidence 85%
```

**Path A.** [3] differs from [2] on both effort and risk, so by the workflow's definition this isn't a close call, and no `questions.md` entry is filed. The one open condition: if your stack has no mature Postgres job library that enqueues on the app's own transaction, use [2] with the lease-based claim. That fallback is already written into the decision.

---

### File content: `docs/working/dd-background-jobs.md`

**Step 1.0: prior pruning.** `Prior pruning grep: no matches found for [queue, background job, cron, worker]` (the repo has no `docs/decisions/`). There is no candidate 0 from an earlier decision. The status quo is included as [0].

**Step 1.1: candidates**
0. Keep cron every 5 min scanning for unsent work (status quo / do nothing).
1. Cron every 1 min (minimal change).
2. Hand-rolled `jobs` table in the orders DB; workers on the 3 app servers poll every ~1 s with `FOR UPDATE SKIP LOCKED`.
3. Same queue design through a maintained Postgres job library for the app's language. Examples: good_job or solid_queue for Ruby, Graphile Worker for Node, Procrastinate for Python, River for Go, Oban for Elixir.
4. [2] plus `LISTEN/NOTIFY` so workers wake up immediately.
5. Redis with a Sidekiq-style library.
6. SQS with a Lambda consumer.
7. Postgres outbox table relayed to Redis or SQS (ideal if effort were free).
8. Send email, invoice and stock sync inline in the request, after commit (naive).
9. In-process thread pool on each app server, fed after commit (naive).
10. Self-host RabbitMQ on the existing app servers (unconventional).
11. Change data capture (Debezium) on the orders table feeding workers (ideal if free).
12. Durable workflow engine such as Temporal (ideal if free).

Health check: [2], [3] and [4] cluster on one shared assumption, that Postgres is the broker. [5], [6], [7], [10] and [11] already break it, so nothing was added. [8] and [9] move a different dimension: where the work runs, not where it's queued. Do-nothing, naive and ideal-if-free options are all present. Every candidate is specific enough to score.

**Step 2: constraints** (no `docs/constraints.md` in the repo)
- **H1 (hard): enqueue in the same transaction as the order.** success: an integration test inserts an order plus its job, then rolls back. It finds 0 job rows and the mail stub records 0 sends. In production, a daily query finds 0 sent confirmations whose `order_id` is missing from `orders`.
- **H2 (hard): use only infrastructure under the current contract.** success: the deploy manifest lists only the existing managed Postgres 16 instance and the 3 app servers, and there are no new vendor invoices or accounts.
- **H3 (hard): latency well below the cron's 5 min.** success: p95 from order commit to job start is under 10 s at peak, measured from `created_at` to `started_at` on job rows. *The 10 s figure is my assumption; you didn't give a target.*
- **H4 (hard): throughput with headroom.** success: a staging load test at 400 jobs/min (10× peak) for 30 min keeps queue depth flat.
- **H5 (hard): one part-time ops person can run it.** success: no new stateful service in the runbook, and monitoring is a single SQL query for oldest-unfinished-job age and dead-job count.
- **H6 (hard): jobs survive a worker crash.** success: after `kill -9` on a worker mid-job, the job runs again within its lease timeout and nothing is lost.
- S1: minimal extra load on the orders database.
- S2: retries with backoff, plus a dead-letter state.
- S3: idempotent effects, because delivery is at-least-once. Use an email idempotency key and a unique invoice number.
- S4: stock sync must not apply stale counts out of order. Send absolute counts, or merge pending syncs per SKU.
- S5: low build effort.

**Step 3: matrix** (✓ meets · ~ partly · ✗ fails · ⚠ makes it worse)

| # | H1 | H2 | H3 | H4 | H5 | H6 | Verdict |
|---|---|---|---|---|---|---|---|
| 0 | ~ | ✓ | ✗ | ✓ | ✓ | ✓ | prune (latency) |
| 1 | ~ | ✓ | ✗ | ✓ | ✓ | ✓ | prune (60 s is still far above 10 s; runs can overlap) |
| 2 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | **survive**; fix: claim with a short transaction + `locked_until`, not a lock held across SMTP |
| 3 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | **survive**; fix: confirm the library enqueues on the app's own connection and transaction |
| 4 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | **survive**; fix: keep a polling backstop for poolers that drop NOTIFY |
| 5 | ⚠ | ✗ | ✓ | ✓ | ✗ | ~ | prune |
| 6 | ⚠ | ✗ | ✓ | ✓ | ~ | ✓ | prune |
| 7 | ✓ | ✗ | ✓ | ✓ | ✗ | ✓ | prune |
| 8 | ~ | ✓ | ✓ | ~ | ✓ | ✗ | prune |
| 9 | ~ | ✓ | ✓ | ✓ | ✓ | ✗ | prune |
| 10 | ⚠ | ~ | ✓ | ✓ | ✗ | ~ | prune |
| 11 | ✓ | ✗ | ✓ | ✓ | ✗ | ✓ | prune |
| 12 | ~ | ✗ | ✓ | ✓ | ✗ | ✓ | prune |

**Step 4: stress tests applied**
- **Invert the thesis (for SQS):** it scales, it's managed, and it comes with a dead-letter queue. That case still loses: it is blocked for about two quarters, and safe enqueue would still need a Postgres outbox.
- **Scale test:** 10× load is about 7 jobs/s, which `SKIP LOCKED` handles easily. Queue-table churn is around 58k rows/day at current peak, which autovacuum handles. Partition or prune finished jobs after N days.
- **Failure-driven:**
  - Duplicate sends when a worker crashes between sending and marking done. Fix with S3's idempotency keys.
  - Two stock syncs for the same SKU racing. Fix with S4.
  - LISTEN failing through PgBouncer in transaction-pooling mode. Keep polling.
- **Organizational survival:** [3] beats [2], because a library is documented and doesn't depend on whoever wrote the locking code.

---

### File content: `docs/decisions/001-background-job-queue.md`

**Goal**: Choose how Larkspur Orders runs background jobs (confirmation emails, invoices, warehouse stock sync).
**Project state**: Decision only, with no implementation branch yet · standalone · not blocked.
**Task status**: in-progress (decision made; library choice for the stack still to be confirmed)

**Context**: The 5-minute cron delay is the main customer complaint. Last year the cron approach sent confirmation emails for orders whose transaction later rolled back, and 212 customers were refunded by hand. Infrastructure is one managed Postgres 16 instance and 3 app servers, with no Redis and no AWS account. A new vendor takes about two quarters to procure. Ops is one part-time person. Peak load is about 40 jobs/min.

**Options considered**: The cron at 5 min or 1 min; a Postgres `SKIP LOCKED` queue (hand-rolled, library-based, or with LISTEN/NOTIFY); Redis/Sidekiq; SQS/Lambda; a Postgres outbox relayed to a broker; inline or in-process execution; self-hosted RabbitMQ; CDC; a workflow engine.

**Decision and rationale**: A Postgres-backed queue in the orders database, run by a maintained job library for the app's language ([3]). It is the only approach that enqueues in the same transaction as the order and needs no new vendor or service. It handles more than 10× current peak. A maintained library avoids owning subtle locking and retry code. If no library for the stack enqueues on the app's own transaction, use the hand-rolled version ([2]): claim rows with a short transaction and a `locked_until` lease, poll every 1 s. Effects must be idempotent (email idempotency key, unique invoice number). Stock sync sends absolute counts or merges pending syncs per SKU.
See alternatives considered →

**Pruned candidates and why**: Each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[0]: 5-min delay is the main complaint. [1]: 60 s is still far over target, and runs can overlap. [4]: LISTEN adds little over a 1 s poll at 40/min and breaks behind transaction poolers; it can be added later. [5]: can't enqueue in the order transaction, no Redis under contract, and adds a service for ops. [6]: no AWS account (about two quarters to procure), and can't enqueue in the order transaction. [7]: needs a broker we don't have; the PG queue table is already the outbox if one is ever needed. [8]: work is lost if the process dies after commit. [9]: same, and jobs are lost on deploy. [10]: can't enqueue in the order transaction, and a new stateful service for ops. [11]: needs Kafka plus Debezium; far too much for 40/min. [12]: new infrastructure and too much to operate. Prior pruning grep: no matches found for [queue, background job, cron, worker].

**Stress-test mitigations**:
- How to read: *Failure-driven* mitigation. Claim rows with a lease instead of holding a row lock across external calls. This raised [2]'s risk from low to med.
- How to read: *Failure-driven* mitigation. At-least-once delivery means duplicates are possible, so idempotency keys on email and invoices are required for every candidate.
- How to read: *Failure-driven* mitigation. Concurrent stock syncs can race, so send absolute counts or merge pending syncs per SKU.
- How to read: *Organizational survival* mitigation. Prefer a maintained library ([3]) over hand-rolled code ([2]) so the queue doesn't depend on its author.

**Consequences**: Easier: transactional safety comes free, there is nothing new to operate, and queue health is a SQL query. Harder: queue writes add a little load to the orders primary, finished jobs must be pruned or partitioned, and duplicates have to be handled through idempotency.

**Revisit triggers**: Each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
If sustained peak exceeds 1,000 jobs/min. If queue-table bloat or vacuum delays orders-DB p99 by more than 20%. If a Redis or AWS contract is signed for other reasons. If ops grows past one person and there is a need for cross-service messaging. If p95 commit-to-start exceeds 30 s in any peak hour.
