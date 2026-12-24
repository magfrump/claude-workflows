**Use the Postgres-backed queue with `SELECT ... FOR UPDATE SKIP LOCKED`.** Your constraints rule out each of the other three options.

## Why the others don't work

| Option | What rules it out |
|---|---|
| **Redis + Sidekiq-style** | You'd need a new vendor, and procurement takes about two quarters. It also can't share a transaction with Postgres, so you'd still need an outbox table in Postgres to get atomic enqueue. At that point the outbox already is a Postgres queue, and Redis only adds a second system for one part-time person to run. |
| **SQS + Lambda** | Same two problems, and worse: you have no AWS account, which means a new vendor, new IAM, and a new deploy pipeline. |
| **Keep the cron** | The five-minute delay is the main customer complaint. Making the cron run more often just turns it into a slow polling queue without retries, locking or visibility. |

## Why Postgres fits

- **Same-transaction enqueue (your hard requirement).** The job row is inserted in the same transaction as the order row. If the order rolls back, the job never existed, so last year's 212 refunds can't happen again this way. This is the only option that gives you this without extra work.
- **No new infrastructure.** It runs on the Postgres 16 instance and three app servers you already have and already pay for under the hosting contract.
- **Volume is easy.** 40 jobs a minute is under one per second. A single Postgres instance handles thousands of SKIP LOCKED dequeues per second.
- **Low latency.** Use `LISTEN/NOTIFY`, issuing `NOTIFY` inside the enqueue transaction. Postgres delivers it only on commit, so workers wake up within milliseconds of a real commit and never for a rolled-back one. Keep a 1–5 second poll as a fallback. Delay drops from minutes to under a second.
- **Light operations.** Backups, monitoring and failover are the ones you already have. "Is the queue healthy?" becomes a SQL query.

## Implementation notes

1. **Use an existing library rather than writing your own**, if one exists for your stack: GoodJob or Solid Queue (Rails), River (Go), Graphile Worker or pg-boss (Node), Procrastinate (Python). They already handle retries, backoff, scheduling and cleanup.
2. **Don't hold the row lock for the whole job.** Invoice generation or a slow warehouse API would leave a transaction open for a long time. Instead, claim the job in a short transaction: `UPDATE ... SET locked_at = now(), locked_by = ... WHERE id = (SELECT id ... FOR UPDATE SKIP LOCKED LIMIT 1) RETURNING *`. Then do the work outside that transaction, and have a reaper reclaim jobs whose lease has expired.
3. **Jobs will run at least once, not exactly once.** Same-transaction enqueue stops the "email sent for an order that doesn't exist" bug. But a worker can still send an email and crash before marking the job done, so that job will run again. Make each handler idempotent:
   - Emails: an idempotency key per order and email type, or a `confirmation_sent_at` check.
   - Invoices: a unique constraint on `(order_id)`.
   - Stock sync: send absolute counts or versioned updates, not increments.
4. **Keep the table small.** Delete or archive finished jobs regularly, for example by partitioning on time or running a nightly delete, so dead rows and autovacuum don't slow the hot index. Index only pending jobs with a partial index on `(run_at) WHERE status = 'pending'`.
5. **Alert the part-time operator on just two things:** the age of the oldest pending job (say, over 2 minutes) and the number of failed jobs that have used all their retries. In practice, those two cover nearly every failure mode.
6. **Migrate in stages.** Start writing jobs transactionally and run the new workers. Then switch the cron to watch for anything older than N minutes and alert on it instead of sending, and remove the cron once the alerts stay quiet.

## When to revisit

Reconsider a dedicated broker only if job volume grows by about two orders of magnitude, or if queue load starts measurably hurting order-write latency on the shared instance. Even then, the next step would probably be moving the queue to a separate Postgres database (with an outbox) rather than adopting Redis or SQS.

There was no existing code in the working directory to check, so this recommendation rests only on the constraints you listed.
