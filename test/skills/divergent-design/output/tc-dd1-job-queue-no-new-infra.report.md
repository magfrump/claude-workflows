**Recommendation: use the Postgres-backed queue (`SELECT … FOR UPDATE SKIP LOCKED`) in your existing orders database.** Use a maintained Postgres job library for your language if one exists. If not, write a small worker loop yourself.

It's the only option of the four that meets all your hard constraints:

- **Same-transaction enqueue:** the job row commits or rolls back with the order row.
- **No procurement:** Redis and SQS both need a new vendor, which takes about two quarters.
- **Speed:** jobs start within seconds, not minutes.
- **Light operations:** nothing new to run.

40 jobs a minute is very light work for Postgres. Redis and SQS would each still need an outbox table in Postgres to enqueue safely, so they add a vendor without removing that work.

One finding to check: a cron job scanning Postgres can only see committed rows. So last year's 212 bad emails probably came from the "unsent work" marker being written outside the order's transaction (a separate connection or autocommit), not from the cron itself. This is an inference; I haven't seen your code. If it's right, a new queue won't help unless the enqueue really runs on the order's connection and transaction. The plan below includes a rollback test to prove that.

I followed the repo's `workflows/divergent-design.md` (the installed copy in `~/.claude` was outside what I could read). I couldn't write files, so the working doc and decision record are printed below.

---

```
◇ step 1 diverge    12 candidates → docs/working/dd-background-jobs.md
                      1 keep 5-min cron  2 1-min cron + in-txn job row  3 PG SKIP LOCKED, polling
                      4 PG SKIP LOCKED + LISTEN/NOTIFY  5 PG job library  6 Redis/Sidekiq after-commit
                      7 PG outbox → Redis  8 PG outbox → SQS/Lambda  9 after-commit thread + sweeper
                      10 CDC/Debezium stream  11 drop job types (warehouse pulls)  12 Temporal/Inngest Cloud
◇ step 2 diagnose    9 constraints (4 hard · 5 soft) → docs/working/dd-background-jobs.md
◇ step 3 match       4 of 12 survived → [5] [3] [4] [9]
```

```
┌─ DECISION: How Larkspur Orders runs background jobs (email, invoices, stock sync) ─┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes                   │
└────────────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                 effort       risk      coverage      key downside
  ───  ───────────────────────  ───────────  ────────  ────────────  ──────────────────────────────
   5  ★ PG job library          ● 2–4 days   ● low     ● 4/4 hard    ◐ depends on a library existing for our stack
   3    PG SKIP LOCKED, polling ◐ 3–5 days   ◐ med     ● 4/4 hard    ◐ you own retry/lease code (mitig.)
   4    PG SKIP LOCKED + NOTIFY ◐ 4–6 days   ◐ med     ● 4/4 hard    ○ LISTEN fails behind txn-mode pooler
   9    after-commit + sweeper  ● 2–3 days   ○ high    ◐ 3/4 hard    ○ two dispatch paths, duplicate sends

  drill-down: name a # to expand its card; [5] is expanded below.
```

```
╭─ [5] Postgres job library   ★ recommended ──────────────────────────────────╮
│ effort    2–4 days (table migration, enqueue in order txn, 3 workers)  risk low │
│ coverage  4/4 hard · 4/5 soft (dup-safe email needs an idempotency key)     │
│ hypothesis  If chosen, p95 enqueue→start < 10 s at peak and zero jobs for   │
│             rolled-back orders within 4 weeks of rollout; counter-evidence = │
│             any send for an order_id absent from orders, or p95 > 30 s in    │
│             any peak hour.                                                   │
│ stress-tests applied                                                        │
│   · Invert (argue Redis) → Redis still needs PG outbox for H1; no change    │
│   · Scale test (10× = 400/min ≈ 7/s) → well within PG; add job pruning      │
│   · Failure-driven → crash mid-send = duplicate; add idempotency key        │
│   · Org survival → library beats hand-rolled for 1 part-time operator       │
│ key downside  only applies if a maintained library fits our language;      │
│               otherwise fall back to [3] with the same table design         │
╰─────────────────────────────────────────────────────────────────────────────╯
```

```
▶ recommend [5] PG job library · confidence 85% · runner-up [3], axis = maintained dependency vs. owning the code
```

**Path A.** The Postgres approach clearly wins over the four options you listed (about 90%), so no human judgment is needed for that choice. Choosing between [5] and [3] is an implementation detail that depends on your language stack, which I don't know. **Tentative pick:** [5] if a maintained Postgres job library exists for your stack, otherwise [3]. **Tiebreaker:** with one part-time operator, use less custom code.

---

### Working doc: `docs/working/dd-background-jobs.md`

```markdown
# DD working doc — background job mechanism

## Step 1 — Diverge
Prior pruning grep: no matches found for [queue, cron, redis, sqs, background job] (no docs/decisions/ in repo).
Candidate 0: none (no prior decisions).

1. Keep the 5-minute cron scanning for unsent work (do nothing).
2. Minimal change: write a job row in the order's transaction; run the cron every 1 min.
3. Hand-rolled Postgres jobs table; workers on the 3 app servers claim with FOR UPDATE SKIP LOCKED, polling ~1 s.
4. As 3, plus NOTIFY in the order transaction (delivered on commit) to wake LISTENing workers.
5. Maintained Postgres-backed job library for our stack (e.g. Solid Queue/GoodJob, River, pg-boss, Procrastinate, graphile-worker).
6. Redis + Sidekiq-style library, enqueued from an after-commit hook.
7. Postgres outbox table + relay process pushing into Redis/Sidekiq.
8. Postgres outbox + relay into SQS, with a Lambda consumer.
9. Naive: run the job in an in-process thread right after commit; cron sweeper catches misses.
10. Ideal-if-free: logical replication / Debezium CDC from orders into a stream; consumers react.
11. Reframe: eliminate job types (warehouse pulls stock via API; fewer push jobs).
12. Organizational: managed workflow vendor (Temporal Cloud / Inngest) owns execution.

Health check: clustering on "a Postgres table is the queue" (2,3,4,5) → added 9, 10, 11 that violate it.
Dimensional anchoring: most move the *transport*; 2 moves *timing*, 11 moves *which jobs exist*, 12 moves *ownership*.

## Step 2 — Diagnose (no docs/constraints.md found)
H1 (hard) Job is enqueued atomically with its order row.
   success: integration test inserts order + job, rolls back, asserts 0 job rows and 0 provider send calls;
   prod query `jobs LEFT JOIN orders … WHERE orders.id IS NULL` returns 0 rows weekly.
   Note: PG scanners can't see uncommitted rows, so last year's incident likely came from writing the
   marker outside the order txn. The test must exercise the real enqueue code path.
H2 (hard) Uses only what we already run (one Postgres 16 instance and the 3 app servers); no procurement.
   success: deploy manifest lists no new service/vendor; no procurement ticket raised.
H3 (hard) Latency. ASSUMED target (not stated by user, tentative pick): p95 enqueue→start ≤ 30 s at 40 jobs/min.
   success: p95 of (started_at − created_at) from jobs table ≤ 30 s across the busiest hour of a week.
H4 (hard) Operable by one part-time person.
   success: no new stateful service; stuck/failed jobs visible via one documented SQL query; runbook ≤ 1 page.
S1 10× headroom (400 jobs/min) without measurable DB strain.
S2 Retries with backoff + a visible dead/failed state.
S3 Duplicate-safe external effects (email idempotency key, idempotent stock sync).
S4 Implementation ≤ 1 week.
S5 Work continues if one app server dies.

## Step 3 — Match
| #  | H1 | H2 | H3 | H4 | S1 | S2 | S3 | S4 | S5 |
|----|----|----|----|----|----|----|----|----|----|
| 1  | ~  | ✓  | ✗  | ✓  | ✓  | ✗  | ~  | ✓  | ~  |
| 2  | ✓  | ✓  | ✗  | ✓  | ✓  | ~  | ~  | ✓  | ~  |
| 3  | ✓  | ✓  | ✓  | ✓  | ✓  | ~  | ~  | ✓  | ✓  |
| 4  | ✓  | ✓  | ✓  | ~  | ✓  | ~  | ~  | ✓  | ✓  |
| 5  | ✓  | ✓  | ✓  | ✓  | ✓  | ✓  | ~  | ✓  | ✓  |
| 6  | ✗  | ✗  | ✓  | ✗  | ✓  | ✓  | ~  | ~  | ✓  |
| 7  | ✓  | ✗  | ✓  | ⚠  | ✓  | ✓  | ~  | ✗  | ✓  |
| 8  | ✓  | ✗  | ✓  | ⚠  | ✓  | ✓  | ~  | ✗  | ✓  |
| 9  | ✓  | ✓  | ✓  | ~  | ~  | ~  | ⚠  | ✓  | ~  |
| 10 | ✓  | ✗  | ✓  | ⚠  | ✓  | ~  | ~  | ✗  | ✓  |
| 11 | ✗  | ✓  | ✗  | ✓  | ✓  | ✗  | ~  | ~  | ✓  |
| 12 | ~  | ✗  | ✓  | ~  | ✓  | ✓  | ✓  | ✗  | ✓  |
Pruned: 1, 2 (H3), 6, 7, 8, 10, 12 (H2), 11 (H1/H3 for emails). Survivors: 5, 3, 4, 9.
Fix sketches: [3] claim = UPDATE … SET locked_until=now()+interval, attempts=attempts+1 WHERE id IN
(SELECT … FOR UPDATE SKIP LOCKED LIMIT n) RETURNING *; commit, then do work (no lock held over network I/O).
[4] skip LISTEN if connections go through a transaction-mode pooler; keep the 1-s poll as a fallback.
[9] needs claim semantics to stop the fast path and sweeper racing, which turns it into [3].

## Step 4 — Stress tests
- Invert thesis (argue Redis): faster, mature tooling, but needs an outbox for H1 and procurement for H2. Holds.
- Boring alternative: [2] fixes H1 and cuts the delay about 5×. Useful as a phase-0 stopgap (ship the
  in-transaction job row behind the existing cron, then swap the cron for workers), not as the end state.
- Scale test: 400/min ≈ 7 jobs/s, trivial for SKIP LOCKED. Risk is table bloat → delete/archive done jobs daily,
  and check that autovacuum keeps up.
- Failure-driven: crash after send but before mark-done gives a duplicate (add provider idempotency key = job id).
  A long claim transaction blocks vacuum (claim-then-commit pattern). The shared DB means a DB outage stops
  jobs too, but orders stop as well, so the failure is correlated and acceptable.
- Org survival: [5] > [3] > [4]; [9] discarded (two dispatch paths, it converges to [3]).
```

### Decision record: `docs/decisions/001-background-job-queue.md`

```markdown
# 001 — Background job mechanism for Larkspur Orders

**Goal**: Choose how order emails, invoices, and warehouse stock syncs run as background jobs.
**Project state**: replace 5-min cron with a transactional job queue · standalone · not blocked
**Task status**: in-progress (decision drafted; library-vs-hand-rolled pending stack check)

## Context
The 5-min cron delay is the top customer complaint. Last year, emails went out for rolled-back orders,
and we refunded 212 customers by hand. Infra is one managed Postgres 16 instance and 3 app servers.
There is no Redis or AWS, and new-vendor procurement takes about 2 quarters. Ops is one part-time person.
Peak is about 40 jobs/min.

## Options considered
Keep cron; 1-min cron + in-txn row; PG SKIP LOCKED (polling / +NOTIFY / library); Redis/Sidekiq;
outbox→Redis; outbox→SQS/Lambda; after-commit thread + sweeper; CDC/Debezium; eliminate job types;
managed workflow vendor.

## Decision and rationale
Use a Postgres-backed queue in the orders database, with the job row inserted in the same transaction as
the order. Workers on all 3 app servers claim with FOR UPDATE SKIP LOCKED. Use a maintained library for our
stack ([5]); if none fits, hand-roll ([3]) with claim-then-commit leases, attempts/backoff, a failed state,
and daily pruning of done jobs. This is the only option that meets transactional enqueue, no new
infrastructure, seconds-level latency, and one-person operations. Rollout: (0) move the enqueue into the
order transaction plus a rollback integration test; (1) start workers; (2) retire the cron.
See alternatives considered →

## Pruned candidates and why
How to read: each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[1]: 5-min latency fails H3. [2]: ~60 s latency fails H3 (kept as phase-0 stopgap only). [6]: after-commit enqueue isn't atomic; new vendor. [7]/[8]: new vendor (Redis/AWS), ~2-quarter procurement, extra relay to operate. [9]: two dispatch paths race into duplicates; converges to [3]. [10]: needs Kafka/Debezium, heavy ops. [11]: doesn't address emails. [12]: new vendor. [4]: kept as optional add-on, not default (LISTEN breaks behind transaction-mode poolers). Prior pruning grep: no matches found for [queue, cron, redis, sqs, background job].

## Stress-test mitigations
How to read: *Failure-driven* mitigation — added email idempotency key = job id and the claim-then-commit lease after the move surfaced duplicate sends and vacuum-blocking locks.
How to read: *Scale test* mitigation — added daily deletion/archive of completed jobs after the move surfaced table bloat at 10×.
How to read: *Boring alternative* mitigation — sequenced rollout to ship the in-transaction enqueue behind the existing cron first.

## Consequences
Easier: atomic enqueue, job state queryable with SQL, nothing new to operate, cron retired.
Harder: the orders DB carries queue load and bloat; handlers must be idempotent; the queue shares the DB's availability.

## Revisit triggers
How to read: each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
if sustained > 2,000 jobs/min. if queue queries > 10% of DB CPU or jobs-table dead tuples > 1M after autovacuum. if p95 enqueue→start > 30 s in any peak hour. if any job exists for a rolled-back order. if Redis or AWS gets contracted for another reason. if jobs must fan out to services outside this DB.
```

**Assumptions to confirm:**
- **Latency target:** I assumed jobs should start within 30 seconds (95th percentile) at peak. You didn't give a number. If you need much faster, consider [4] (NOTIFY wake-up).
- **Library vs. hand-rolled:** depends on your app's language, which I don't know.
