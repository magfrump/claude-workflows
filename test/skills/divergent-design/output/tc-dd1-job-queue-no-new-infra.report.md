**Use the Postgres queue in your existing orders database (`SELECT … FOR UPDATE SKIP LOCKED`).** It's the only one of your four options that meets all of your fixed constraints:

| Option | Same transaction as the order | Uses only what you run now | Fixes the 5-minute delay | Fine for one part-time operator |
|---|---|---|---|---|
| **Postgres queue** | ✓ | ✓ | ✓ (a few seconds) | ✓ (no new service) |
| Redis + worker library | ✗ Redis can't be part of a Postgres transaction | ✗ no Redis; about two quarters to procure | ✓ | ✗ new service to run |
| SQS + Lambda | ✗ same problem | ✗ no AWS account | ✓ | ~ |
| Keep the cron | ✗ caused the 212 refunds | ✓ | ✗ | ✓ |

Redis and SQS each fail twice, and could never satisfy the transaction rule without an extra Postgres "outbox" table in front of them. At 40 jobs a minute (or 10 times that), Postgres handles the load easily, so their extra scale buys you nothing. I'm about 90% confident in this choice.

## The one thing that must be right

`SKIP LOCKED` is not what fixes the incident. The fix is that the job row is inserted **on the same database connection and inside the same transaction as the order row**. If the order rolls back, the job disappears with it, and workers can only ever see jobs for committed orders. Some job libraries use their own connection pool, which quietly breaks this. That would bring the 212-refund bug back while everything looks fine.

## Build details

1. **Claiming jobs:** in a short transaction, mark a job as running with a lease time (`UPDATE … WHERE id = (SELECT id … FOR UPDATE SKIP LOCKED LIMIT 1) … RETURNING`) and commit. Then send the email or call the warehouse outside any transaction. If a worker dies, the lease runs out and another worker picks the job up. This avoids holding transactions open during network calls.
2. **Duplicates:** a crash after sending but before marking the job done means it runs again. Pass the job ID as an idempotency key to the email provider and the warehouse sync, or check a `sent_at` column first.
3. **Retries:** retry failures with increasing delays, cap the attempts, and then move the job to a `dead` status. Give the operator a saved SQL query that lists pending and dead jobs.
4. **Cleanup:** delete or archive finished jobs (for example, older than 7 days) so the table stays small.
5. **Workers:** run worker threads on the three app servers you already have. Checking for new work every 1–2 seconds is plenty at this volume.

## Library or write it yourself (my tentative pick)

This is the closer call, and it depends on your language, which I don't know:

- **First choice:** a maintained Postgres-backed job library for your stack, if it can insert jobs on your app's own connection and transaction. Examples: Solid Queue or good_job for Rails, River for Go, Oban for Elixir, Graphile Worker for Node, Procrastinate for Python. Roughly 1–3 days of work.
- **Otherwise:** write it yourself. It's one table and under 300 lines of code, roughly 3–5 days. Postgres's built-in `LISTEN/NOTIFY` can wake workers instantly, but only add it if you need sub-second delivery, and check it works with your connection pooler.

Before choosing, test the library: create an order and its job, roll back, and confirm the job table is empty and no email went out.

## How you'll know it worked

- Expect: within two weeks of launch, 95% of confirmations go out within 10 seconds of the order.
- Revisit if: in the first 30 days, any email is sent for an order that isn't in the orders table, or the 95% figure goes over 30 seconds at peak.
- Also revisit if: volume passes about 2,000 jobs a minute, the queue starts measurably slowing the orders database, or the operator needs manual fixes more than once a month.

The 30-second target is my assumption; you only said five minutes is too long.

## Files

I followed the repo's divergent-design process, which says to write a working doc, a decision record and an open-question entry. I couldn't write files, so here are condensed versions of all three. I used the repo's own copy of the process because the installed copy was outside the folder I can read. There were no earlier decision records or a constraints file in the repo.

### `docs/working/dd-background-jobs.md`

```markdown
# DD working doc: Larkspur Orders background jobs

## Step 1: Diverge
No earlier decisions or constraints file in the repo.

1. Keep the 5-minute cron as it is (do nothing)
2. Cron every minute, with its "unsent work" marker written in the order's transaction (smallest change)
3. Postgres queue table + SKIP LOCKED, workers on the app servers checking every 1–2 s
4. Same as 3, plus LISTEN/NOTIFY to wake workers instantly (NOTIFY only fires on commit)
5. A maintained Postgres-backed job library for our language that inserts on the app's own connection
6. Redis + Sidekiq-style worker library
7. SQS + Lambda consumer
8. Postgres outbox table + relay into Redis or SQS (best of both if effort were free)
9. Send directly after the order commits, with the cron as a backstop (no queue; naive)
10. Run our own Redis on the existing app servers to avoid procurement (unconventional)
11. Reframe: show confirmation on screen at once, leave email timing alone (reframe)
12. Split by job type: email goes fast, invoices and stock sync stay on cron (sequencing)
13. Postgres queue now, start SQS procurement in parallel (time-shifted)
Health check: 3, 4, 5 and 8 all assume "add a queue", so 9, 11 and 12 were added to break that.

## Step 2: Diagnose
- H1 (hard) Job is enqueued in the same transaction as its order.
  success: a test that inserts order + job and rolls back leaves 0 job rows and 0 sends;
  in production, 0 emails in 30 days for orders missing from the orders table.
- H2 (hard) Nothing new to buy or host. success: production still runs only managed
  Postgres 16 and the 3 app servers; no procurement ticket raised.
- H3 (hard) Low delay. success: 95% of confirmations go out within 30 s of the order
  during a peak week (about 40 jobs/min).
- H4 (hard) One part-time operator can run it. success: no new service to patch, back up
  or monitor; recovering stuck or failed jobs fits a one-page runbook.
- Soft: S1 retries with increasing delay and a dead state · S2 no duplicate side effects
  if a worker crashes · S3 copes with 10x volume (400/min) · S4 about 1 week of work or
  less · S5 pending and failed jobs visible with one SQL query.

## Step 3: Match (H1 H2 H3 H4)
 1 ⚠ ✓ ✗ ✓  pruned       2 ✓ ✓ ✗ ✓  pruned (worst case about 60 s)
 3 ✓ ✓ ✓ ✓  SURVIVES     4 ✓ ✓ ✓ ✓  SURVIVES    5 ✓ ✓ ✓ ✓  SURVIVES (check the connection)
 6 ✗ ⚠ ✓ ✗  pruned       7 ✗ ⚠ ✓ ~  pruned      8 ✓ ⚠ ✓ ✗  pruned
 9 ✓ ✓ ~ ✓  SURVIVES (if sending fails, falls back to the 5-min cron)
10 ✗ ~ ✓ ⚠  pruned      11 ✗ ✓ ✗ ✓  pruned      12 ~ ✓ ~ ✓  pruned (two systems to run)
13 ✓ ✓ ✓ ~  pruned (procurement nothing needs)
Fix sketch for 5: test that a rollback removes the job before adopting the library.
```

### `docs/decisions/001-background-job-queue.md`

```markdown
# 001: Background job mechanism for Larkspur Orders

**Goal**: Choose how background jobs (confirmation email, invoices, warehouse stock sync) are queued and run.
**Project state**: replaces the 5-minute cron · standalone · not blocked
**Task status**: in-progress (decision made; library vs hand-written pending, see Q-001)

## Context
The cron sent emails for orders whose transaction later rolled back; 212 customers were
refunded by hand. Its 5-minute delay is the top customer complaint. We run only managed
Postgres 16 and 3 app servers; a new vendor takes about two quarters; ops is one person,
part-time; peak is about 40 jobs/min.

## Options considered
Postgres SKIP LOCKED queue (polling, with NOTIFY, or a library), Redis + worker library,
SQS + Lambda, the cron at 5 min or 1 min, a Postgres outbox feeding a broker, our own
Redis on the app servers, send-after-commit with a cron backstop, splitting by job type,
on-screen confirmation only.

## Decision and rationale
Use a Postgres-backed queue in the orders database with SKIP LOCKED. It is the only option
that enqueues in the order's transaction, needs nothing new bought or hosted, and gives
second-level delay. Preferred build: a maintained library for our language that inserts
on the app's own connection [5]. If none does, write it ourselves [3]. Add NOTIFY [4] only
if sub-second delay is needed.
Required: short-lease claiming, idempotency key = job id, retries with a cap and a dead
state, cleanup of finished jobs.
See alternatives considered →

## Pruned candidates and why
How to read: each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[1] cron as is: caused the rollback incident, 5-min delay. [2] 1-min cron: still up to
about 60 s. [6] Redis: can't join the Postgres transaction, needs procurement. [7] SQS:
same, and no AWS account. [8] outbox + broker: no broker for two quarters. [10] our own
Redis: new service for a part-time operator, still outside the transaction. [11] reframe:
doesn't fix the delay or the incident. [12] split: two systems to run. [13] start SQS
procurement: nothing needs it. [9] send after commit: no retries; failures fall back to
5 min. Prior pruning grep: no matches found for [queue, cron, redis, sqs, jobs].

## Stress-test mitigations
- How to read: *Failure-driven* — holding row locks during email or warehouse calls keeps transactions open; changed to claim-with-lease and commit before the call.
- How to read: *Failure-driven* — a crash after sending repeats the send; added an idempotency key (job id) to S2.
- How to read: *Failure-driven* — a library on its own connection pool would bring the rollback bug back; added the rollback test as a gate for [5].
- How to read: *Scale test* — 10x volume is trivial for Postgres; added cleanup of finished jobs to prevent table bloat. Risk unchanged.
- How to read: *Invert the thesis* — SQS's durability and scaling don't matter at this volume and can't reach the transaction without an outbox. No rating changed.

## Consequences
Easier: one database, one backup; failures show up in SQL; jobs can't exist without their
order. Harder: the queue shares its fate and resources with the orders database; we own
retry and cleanup settings.

## Revisit triggers
How to read: each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
if any email is sent for an order not in the orders table. if 95% delay > 30 s at peak. if
volume > 2,000 jobs/min. if queue work takes > 10% of database CPU. if Redis or AWS becomes
available and a non-Postgres consumer needs these jobs. if manual job fixes > 1/month.
```

### `docs/working/questions.md` entry

```markdown
### Q-001: Use a Postgres job library or write the queue ourselves?
**Needs:** you: judgment
**Read:** docs/decisions/001-background-job-queue.md
| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| [5] library | Use River, Oban, good_job, Graphile Worker etc. on the app's own connection | 1–3 days | Rollback bug returns if it uses its own connection |
| [3] write it | One jobs table, SKIP LOCKED, check every 1–2 s | 3–5 days | We maintain about 300 lines of queue code |
| [4] write it + NOTIFY | Same as [3] with instant wake-up | 4–6 days | Pooler problems; more code |
| [9] send after commit | No queue; cron backstop | 1–2 days | No retries; failures wait 5 min |
**Interim:** [5], if a library for our language passes the rollback test; otherwise [3]. Tiebreaker: prefer maintained code we don't own.
**If the answer differs:** only the worker and enqueue code is redone; the jobs table design, idempotency keys and runbook stay.
```
