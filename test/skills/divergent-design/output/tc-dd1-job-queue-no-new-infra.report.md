**Use the Postgres-backed queue.** It's the only listed option that can enqueue a job in the same transaction as its order, runs on what you already have, and removes the five-minute wait. 40 jobs a minute is a light load for this pattern.

- **Redis and SQS:** both sit outside the order's transaction, so you'd need a Postgres jobs table (an outbox) in front of them anyway. Your contract covers neither, and procurement takes about two quarters.
- **Check before cutover:** Postgres never shows a scanner uncommitted rows, so a cron reading only the orders table couldn't have seen orders that later rolled back. Something probably recorded or sent the work outside the order's transaction. Find that code path, because the new queue won't fix it if it survives.

I couldn't write files, so the working document and decision record are printed below. The repo has no application code, so I couldn't check your language, framework or cron job, or estimate hours.

```
◇ step 1 diverge    11 candidates → docs/working/dd-background-jobs.md (printed below)
                      1 current cron  2 Postgres queue  3 Redis  4 SQS + Lambda
                      5 one-minute cron over a jobs table  6 send in the web request
                      7 LISTEN/NOTIFY only  8 outbox + broker  9 pg_cron
                      10 read the WAL  11 reset customer expectations
◇ step 2 diagnose    9 constraints (5 hard · 4 soft) → same document
◇ step 3 match       2 of 11 survived → [2] [5]

DECISION: how Larkspur Orders runs background jobs · 2 of 11 candidates survived

      approach                    effort   risk  coverage                key downside
★ [2] Postgres queue, workers     medium   low   5 of 5 hard             we own the worker, retries and
      on the app servers                                                 alerting (mitigated: library if one fits)
  [5] one-minute cron over        small    low   4 of 5 hard, 1 partial  still waits up to a minute, or
      a jobs table                                                       longer if a run is slow

[2] If we choose this, we expect 95% of confirmation emails to reach the mail provider within
    10 seconds of order commit, and none for rolled-back orders, within two weeks of cutover;
    counter-evidence would be a daily 95th percentile above 60 seconds, or one such email.
    Stress test (failure-driven): a crash after sending but before recording it can repeat a
    job, so every handler must be safe to run twice.
    Stress test (boring alternative): added [5] as the fallback.
[5] If we choose this, we expect 95% of confirmation emails to reach the mail provider within
    60 seconds of order commit within two weeks of cutover; counter-evidence would be a daily
    95th percentile above 60 seconds, or continued complaints about delay.
    Stress test (failure-driven): overlapping runs need the same row locking as [2], which
    removes much of its simplicity advantage.
    Stress test (boring alternative): changed nothing; this is the boring alternative.

▶ recommend [2] Postgres queue · confidence 90% · runner-up [5], axis = delay vs simplicity
```

You named delay as the main customer complaint, which settles that axis. No question is left open for you to decide.

---

## `docs/decisions/001-background-jobs.md`

- **Goal**: Decide how Larkspur Orders runs confirmation email, invoice and stock sync jobs.
- **Project state**: Background job decision · standalone · not blocked
- **Task status**: complete (decision made; implementation not started)

### Context

A cron job scans for unsent work every five minutes. The delay is the main customer complaint. Last year it also sent emails for orders whose transactions rolled back, and 212 customers were refunded by hand. We have one managed Postgres 16 instance, three app servers and one part-time operations person. Peak load is about 40 jobs a minute.

### Options considered

- **[2] Postgres queue:** meets every hard constraint.
- **[5] One-minute cron over a jobs table:** also safe on rollback, but slower.
- **[3] Redis, [4] SQS + Lambda, [1] current cron:** each fails at least one hard constraint.

### Decision and rationale

Use a `jobs` table in the orders database, with a worker process on each app server, because it ties each job to its order's commit without adding a service.

The **shared transaction** prevents jobs for rolled-back orders. `SKIP LOCKED` does something separate: it stops the three workers from claiming the same job at once.

```sql
CREATE TABLE jobs (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  kind       text        NOT NULL,
  dedupe_key text        NOT NULL,
  payload    jsonb       NOT NULL,
  run_at     timestamptz NOT NULL DEFAULT now(),
  attempts   int         NOT NULL DEFAULT 0,
  last_error text,
  created_at timestamptz NOT NULL DEFAULT now(),
  done_at    timestamptz,
  failed_at  timestamptz,
  UNIQUE (kind, dedupe_key)
);
CREATE INDEX jobs_due ON jobs (run_at, id)
  WHERE done_at IS NULL AND failed_at IS NULL;

-- Claim one job. Moving run_at forward acts as a lease:
-- if the worker dies, the job becomes due again.
UPDATE jobs
SET attempts = attempts + 1, run_at = now() + interval '5 minutes'
WHERE id = (
  SELECT id FROM jobs
  WHERE done_at IS NULL AND failed_at IS NULL AND run_at <= now()
  ORDER BY run_at, id
  LIMIT 1
  FOR UPDATE SKIP LOCKED
)
RETURNING *;
```

Implementation rules:

1. **Enqueue on the order's own connection and transaction.** No code path may send directly.
2. **Commit the claim before calling an external service.** Otherwise a slow mail or warehouse call holds a database transaction open.
3. **Keep call timeouts well below the five-minute lease.** Record completion only if `attempts` still matches the claimed value.
4. **Make handlers safe to run twice.**
   - Email: pass the job ID as an idempotency key if the provider supports one. Otherwise, a rare duplicate is possible.
   - Invoices: enforce one invoice per order with a unique constraint, if that matches your billing rules.
   - Stock: send the current absolute count, not a change. Make sure an older update can't overwrite a newer one.
5. **Retry with increasing delays, then set `failed_at`.** Apply the attempt limit to jobs whose worker crashed too.
6. **Poll about once a second.** Limit concurrency per job type so a warehouse outage can't block emails.
7. **Alert on two signals:** the oldest due job is over two minutes old, or any job has failed permanently. Delete completed rows on a schedule.
8. **Prefer a maintained Postgres queue library** if one for your language can enqueue inside your existing transaction.

Rollout:

1. Find and remove the path that acted on rolled-back orders.
2. Test that rolling back an order leaves no job, and that killing a worker mid-job leads to a retry.
3. Move one job type at a time, starting with confirmation emails. Stop the cron for that type before its worker starts, and enqueue any unsent backlog once, so nothing is sent by both.

See alternatives considered →

### Pruned candidates and why

How to read: Each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.

`[1]: keeps the delay and the rollback risk. [3]: enqueue is outside the order transaction; Redis is not covered by the contract. [4]: same transaction gap; no AWS account, about two quarters of procurement. [5]: viable runner-up; still waits up to a minute. [6]: a crash after commit loses the job. [7]: notifications are lost if no worker is listening. [8]: needs the Postgres table plus an unavailable broker. [9]: extension support unconfirmed; still needs a worker for external calls. [10]: a stalled reader can fill the database disk; too much for part-time operations. [11]: fixes neither problem. Prior pruning grep: no matches found for [queue, jobs, cron, Redis, SQS] (docs/decisions/ does not exist).`

### Stress-test mitigations

- How to read: *Failure-driven* mitigation: handlers must be safe to run twice, because a crash between sending and recording repeats the job.
- How to read: *Failure-driven* mitigation: per-type concurrency limits stop a warehouse outage from delaying emails.
- How to read: *Boring alternative* mitigation: [5] uses the same table, so it is a cheap fallback if long-running workers prove hard to operate.

### Consequences

- **Easier:** jobs commit or roll back with their orders, delay drops to seconds, and jobs can be inspected with SQL and are covered by the existing database backups.
- **Harder:** we own worker supervision, retries, cleanup and alerts. Job traffic also shares the orders database.

### Revisit triggers

How to read: Each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.

`if sustained volume exceeds 2,000 jobs a minute (a prompt to measure, not a known Postgres limit). if job queries exceed 10% of database time for a week. if the daily 95th percentile email delay exceeds 60 seconds after tuning. if a system without access to the orders database must consume these jobs.`

---

## `docs/working/dd-background-jobs.md`

### 1. Diverge

**Prior decisions:** `docs/decisions/` does not exist, so there was nothing to carry forward.

1. Keep the five-minute cron scan.
2. Add a Postgres jobs table, claimed by long-running workers with `SKIP LOCKED`.
3. Use Redis with a Sidekiq-style library.
4. Use SQS with a Lambda consumer.
5. Write a jobs table in the order transaction and process it with a one-minute cron.
6. Do the work in the web request, after commit.
7. Use Postgres `LISTEN/NOTIFY` with no jobs table.
8. Write an outbox table and relay it to a dedicated broker (ideal if effort were free).
9. Schedule the work inside the database with `pg_cron`.
10. Derive jobs from the database's write-ahead log (WAL).
11. Keep the cron and tell customers to expect a five-minute delay.

**Health check:** the four supplied options all change the job transport. I added 6 (where work runs), 5 (scheduling) and 11 (reframing).

### 2. Diagnose

**Hard**

- **H1. Job and order commit together.** success: an integration test that enqueues and then rolls back leaves zero job rows and sends no email.
- **H2. Runs on current hosting.** success: the deployment uses only the existing Postgres instance and three app servers.
- **H3. Removes the five-minute delay.** success: 95% of jobs start within 60 seconds of commit at 40 jobs a minute. *The 60-second threshold is my assumption.*
- **H4. Survives a worker crash without losing jobs.** success: a job whose worker is killed mid-run is retried and completes.
- **H5. Handles peak load.** success: a 30-minute test at 40 jobs a minute ends with no growing backlog.

**Soft**

- **S1.** One part-time person can operate it.
- **S2.** The change is small.
- **S3.** It adds little load to the orders database.
- **S4.** It can move to a broker later.

There is no `docs/constraints.md` to draw from.

### 3. Match and prune

✓ addresses well · ~ partial or uncertain · ✗ doesn't address · ⚠ makes worse

| # | Approach | H1 | H2 | H3 | H4 | H5 | S1 | S2 | S3 | S4 |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Current cron | ✗ | ✓ | ✗ | ~ | ✓ | ✓ | ✓ | ~ | ✗ |
| 2 | Postgres queue | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ~ | ✓ | ✓ |
| 3 | Redis | ✗ | ✗ | ✓ | ~ | ✓ | ✗ | ~ | ✓ | ~ |
| 4 | SQS + Lambda | ✗ | ✗ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✓ |
| 5 | One-minute cron, jobs table | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 6 | In the web request | ✗ | ✓ | ✓ | ✗ | ✓ | ~ | ✓ | ✓ | ✗ |
| 7 | `LISTEN/NOTIFY` only | ✓ | ✓ | ✓ | ✗ | ✓ | ~ | ✓ | ✓ | ✗ |
| 8 | Outbox + broker | ✓ | ✗ | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ |
| 9 | `pg_cron` | ~ | ~ | ~ | ~ | ~ | ~ | ~ | ~ | ✗ |
| 10 | Read the WAL | ✓ | ~ | ✓ | ✓ | ✓ | ✗ | ✗ | ~ | ✓ |
| 11 | Reset expectations | ✗ | ✓ | ✗ | ~ | ✓ | ✓ | ✓ | ~ | ✗ |

- **Pruning:** any ✗ on a hard constraint removes a candidate. [9] and [10] are removed for unconfirmed support on the managed instance and, for [10], operating burden.
- **Thin field:** I re-ran the health check. The only new idea, a single worker holding a lock, is [2] with one worker, so I continued with two coherent survivors.
- **Fixable weakness in [2]:** operating burden (S1). Use a maintained library, supervise workers like the app processes, and keep to two alerts.

### 4. Decision path

**Path A:** [2] leads at 90% confidence. The remaining doubt is mostly whether the team can run long-lived workers reliably on the app servers. If not, fall back to [5], which uses the same table.
