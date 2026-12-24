**Recommendation: use Server-Sent Events (SSE), with long polling as an automatic fallback.** Build it in phases: long polling first, so it works for every customer from the start, and SSE on top. My confidence is about 65%. The close second choice is long polling alone, so I've filed that choice as an open question rather than calling it settled.

The reasoning in brief:
- **WebSockets are out.** For 30% of your customers' sites they already failed silently once.
- **Polling every 15 seconds is out.** It can't meet your 5-second target, since a change could take up to 15 seconds to appear.
- **SSE alone is a risk.** If a proxy can strip the `Upgrade` header, it can read your traffic. On HTTPS that means it decrypts and inspects it. A proxy like that can also hold back a streamed response, which would bring back the same silent failure you saw with the chat widget. Nobody has tested SSE through those proxies yet, so a fallback is required.

I followed `workflows/divergent-design.md` from this repo. The run was non-interactive, so I couldn't stop to ask you to choose between the two close options. I made a tentative choice (Path C) and printed the files the process would normally write further down.

```
◇ step 1 diverge    14 candidates → docs/working/dd-live-dashboard-transport.md
                      1 do-nothing  2 poll-15s  3 fast-poll-3s  4 long-poll  5 SSE-only
                      6 SSE+LP-fallback  7 WS-only  8 Socket.IO(poll→upgrade)  9 wss-on-443-only
                      10 managed-realtime-SaaS  11 fetch-stream  12 meta-refresh-5s
                      13 LP-now/SSE-later  14 WebTransport
◇ step 2 diagnose    9 constraints (4 hard · 5 soft) → docs/working/dd-live-dashboard-transport.md
◇ step 3 match       4 of 14 survived → [6] [4] [8] [3]
```

```
┌─ DECISION: live dashboard counts, ≤5 s fresh, incl. Upgrade-stripping proxy sites ─┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes                   │
└────────────────────────────────────────────────────────────────────────────────��───┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                effort       risk      coverage    key downside
  ───  ─────────────────────  ───────────  ────────  ──────────  ───────────────────────────────
   6  ★ SSE + long-poll fallbk  ◐ 6–8 days   ◐ med     ● 4/4 hard  ◐ two transports to run (mitig.)
   4    Long polling only       ● 3–5 days   ● low     ● 4/4 hard  ◐ ~1 request per update per client
   8    Socket.IO (poll→WS)     ◐ 5–7 days   ◐ med     ● 4/4 hard  ○ sticky sessions + unneeded 2-way stack
   3    Fast poll every 3 s     ● 2–3 days   ◐ med     ● 4/4 hard  ○ ~1,300 req/s at peak; fails 10× scale

  drill-down: name a # to expand its card (only [6] is expanded below)
```

```
╭─ [6] SSE + long-poll fallback   ★ recommended ───────────────────────────────────╮
│ effort    6–8 dev-days (shared change feed 2–3 · long poll 1–2 · SSE 1–2 ·         │
│           fallback detection + lag telemetry 1–2)          risk   med              │
│ coverage  4/4 hard · 4/5 soft (misses: single code path)                           │
│ hypothesis  "If chosen, within 2 weeks of rollout ≥95% of non-proxy sessions run   │
│             on SSE and p95 change-to-render lag is ≤3 s on both transports;        │
│             counter-evidence = p95 lag >5 s on either transport, or >1% of         │
│             sessions going >10 s with no data or heartbeat."                       │
│ stress-tests applied                                                               │
│   · Boring alternative → [4] meets every hard constraint alone; build order        │
│     changed to long poll first, then SSE, so [4] is a no-waste exit                │
│   · Failure-driven → proxies that strip Upgrade can buffer SSE too; added          │
│     first-event deadline + downgrade (risk ○→◐)                                    │
│   · Scale test → 40k dashboards = 40k idle sockets, fine across a few Node         │
│     instances; [3] hits ~13k req/s there                                           │
│ key downside  two transports to run (mitig.: both read one versioned snapshot      │
│               feed; SSE is a thin layer on top, easy to drop)                      │
╰────────────────────────────────────────────────────────────────────────────────────╯

▶ recommend [6] SSE + long-poll fallback · confidence 65% · runner-up [4], axis = per-update efficiency vs single code path
```

**What to build, in order:**
1. **A shared change feed (most of the work; every transport needs it).** Keep one version number per customer for the dashboard counts. Bump it on every change and broadcast the bump to all Node instances, using Redis pub/sub or Postgres `LISTEN/NOTIFY`. Group changes into batches of about 500 ms so a busy warehouse doesn't trigger a flood of updates. Expose a "snapshot since version N" read on top of it.
2. **Long polling:** `GET /live/counts?since=N`. The server holds the request for up to 25 seconds and returns early when anything changes. Without SSE, this alone already covers every site.
3. **SSE:** `GET /live/stream` with the `text/event-stream` content type.
   - Send a full snapshot right away, plus about 2 KB of padding to push through proxy buffers.
   - Send a heartbeat comment every 15 seconds, shorter than the load balancer's idle timeout.
   - Set `Cache-Control: no-cache, no-transform` and `X-Accel-Buffering: no`.
   - Use event IDs so the browser can resume with `Last-Event-ID` after a reconnect.
4. **Client-side fallback:** if the first SSE event hasn't arrived within 5 seconds, close the stream, switch to long polling, and remember that choice for the browser. Show a "reconnecting / data may be stale" badge after 10 seconds with no data or heartbeat, so a failure can never be silent again. Send telemetry on which transport each session uses and on the delay from change to display.
5. **Checks:**
   - Turn off response buffering at the load balancer.
   - Confirm the load balancer serves HTTP/2. Browsers cap HTTP/1.1 at 6 connections per origin, which would affect managers with many tabs open.
   - Load-test 8,000 simulated clients before rollout.

**Where you could disagree:** if a canary on the proxy sites shows SSE gets downgraded for most of that 30%, stop after step 2. Long polling alone is then the better answer. That's the trade-off recorded in the open question below.

---

### Files the process would write (printed here, since this run can't write files)

**`docs/working/dd-live-dashboard-transport.md`**

```markdown
# DD working doc: live dashboard transport

## Step 1 — Diverge
Prior pruning grep: no matches found for [websocket, SSE, polling, realtime, proxy] (docs/decisions/ absent). No candidate 0: there are no prior decisions.

1. Do nothing: keep counts updating only on page refresh.
2. Short poll every 15 s (as discussed).
3. Fast short poll every 3 s against a cached counts endpoint (adaptive: 30 s when the tab is hidden).
4. Long polling: the server holds GET ?since=version for up to 25 s and returns on change.
5. SSE only.
6. SSE primary, with automatic long-poll fallback on a first-event deadline.
7. WebSockets only, through the existing load balancer.
8. Socket.IO / Engine.IO: start on HTTP polling, upgrade to WS where possible.
9. WebSockets only, over wss on 443, assuming TLS hides Upgrade from proxies. (Unconventional. The chat-widget failure suggests the proxies inspect TLS.)
10. Managed realtime SaaS (Pusher/Ably) with built-in fallbacks. (The "ideal if effort were free" option.)
11. fetch() with a ReadableStream over HTTP/2 (a custom stream, no EventSource).
12. Meta-refresh the whole page every 5 s. (Naive.)
13. Time-shifted: ship long polling now, add SSE later only if telemetry justifies it.
14. WebTransport over HTTP/3. (Unconventional.)

Health check: candidates 4/5/6/11 cluster on "hold an HTTP response open". Added 3, 12 and 13 to break the anchor on persistent connections. Lenses covered: technical, interface, time-shifted (13), reframe (1, 12), organizational (10).

## Step 2 — Diagnose
H1 (hard) Must work for the ~30% of sites behind proxies that strip Upgrade.
  success: in a canary on ≥10 known proxy-site customers, ≥99% of dashboard sessions receive an update within 5 s of a server-side change (client lag telemetry).
H2 (hard) A change shows on the dashboard within 5 s.
  success: p95 of (client render time − server change timestamp) ≤5 s, per transport, over one peak week.
H3 (hard) Node backend holds 4,000 concurrent dashboards at peak with headroom.
  success: staging load test with 8,000 simulated clients keeps event-loop lag p99 <100 ms and RSS under the instance memory limit for 30 min.
H4 (hard) Failure must be visible, never silent (the chat-widget lesson).
  success: with the transport blocked in a test, the client shows a "stale/reconnecting" badge within 10 s and emits a transport-failure telemetry event.
S1 (soft) Server→client only; avoid bidirectional machinery.
S2 (soft) No new third-party domain (customer proxy allowlists).
S3 (soft) A single code path is preferred (maintenance).
S4 (soft) Low request rate and database load per update.
S5 (soft) Works through the existing LB without sticky sessions or exotic config.

## Step 3 — Match
| #  | H1 | H2 | H3 | H4 | S1 | S2 | S3 | S4 | S5 | verdict |
|----|----|----|----|----|----|----|----|----|----|---------|
| 1  | ✓  | ✗  | ✓  | ~  | ✓  | ✓  | ✓  | ✓  | ✓  | prune (H2) |
| 2  | ✓  | ✗  | ✓  | ✓  | ✓  | ✓  | ✓  | ~  | ✓  | prune (H2: worst case 15 s) |
| 3  | ✓  | ✓  | ~  | ✓  | ✓  | ✓  | ✓  | ✗  | ✓  | survive |
| 4  | ✓  | ✓  | ✓  | ✓  | ✓  | ✓  | ✓  | ~  | ✓  | survive |
| 5  | ~  | ✓  | ✓  | ⚠  | ✓  | ✓  | ✓  | ✓  | ~  | prune (buffering proxy = silent failure; dominated by 6) |
| 6  | ✓  | ✓  | ✓  | ✓  | ✓  | ✓  | ~  | ✓  | ~  | survive |
| 7  | ⚠  | ✓  | ✓  | ⚠  | ~  | ✓  | ✓  | ✓  | ~  | prune (known 30% failure) |
| 8  | ✓  | ✓  | ~  | ✓  | ✗  | ✓  | ~  | ~  | ~  | survive |
| 9  | ⚠  | ✓  | ✓  | ⚠  | ~  | ✓  | ✓  | ✓  | ~  | prune (contradicted by chat-widget evidence) |
| 10 | ~  | ✓  | ✓  | ✓  | ~  | ✗  | ✓  | ✓  | ✓  | prune (new vendor domain vs allowlists; recurring cost) |
| 11 | ~  | ✓  | ✓  | ⚠  | ✓  | ✓  | ✗  | ✓  | ~  | prune (SSE's proxy risk without reconnect/Last-Event-ID) |
| 12 | ✓  | ~  | ✗  | ~  | ✓  | ✓  | ✓  | ✗  | ✓  | prune (full reload ×4,000 every 5 s) |
| 13 | —  | —  | —  | —  | —  | —  | —  | —  | —  | merged into 6 as its build order |
| 14 | ✗  | ✓  | ~  | ~  | ✓  | ✓  | ✓  | ✓  | ✗  | prune (UDP/HTTP3 blocked by corporate networks) |

Fix sketches:
- 6: a first-event deadline (5 s) plus a sticky per-browser downgrade to long polling closes the buffering-proxy gap. Padding plus `no-transform` reduces how often it triggers.
- 4: hold 25 s (under typical proxy and LB idle limits); coalesce changes so busy tenants don't cause a request storm.
- 3: serve counts from an in-memory per-tenant cache keyed by version; return 304 when unchanged.
- 8: needs LB stickiness for the polling transport plus the Redis adapter for multiple nodes.

## Step 4 — Stress tests
- Boring alternative (6): [4] alone meets all hard constraints. → Reordered 6 to build long polling first, making [4] a no-waste exit.
- Failure-driven (6, 5): Upgrade stripping implies the proxies parse HTTP (TLS inspection on HTTPS), so they can buffer event streams. → Risk for 6 rated ◐ only because of the fallback; 5 stays pruned.
- Scale test (all): at 10× (40k dashboards), 3 needs ~13k req/s, 4 needs ~1.6k req/s idle (40k/25 s) plus updates, 6 needs 40k idle sockets (fine across instances). → 3's risk is ◐, downside ○.
- Invert the thesis (6 vs 4): the case for 4 is one code path, no proxy uncertainty, and latency close to SSE. What survives for 6: fewer requests and lower DB load on busy tenants, plus built-in resume. → The two are within ~1 cell; Path C.
- Implementation org chart (8): pulls in a bidirectional framework, sticky sessions and an adapter for a server→client-only need. → Downside ○.
```

**`docs/decisions/001-live-dashboard-transport.md`**

```markdown
# 001 — Live dashboard transport

**Goal**: Choose how Tallyboard dashboard counts update live (≤5 s), including sites behind Upgrade-stripping proxies.
**Project state**: Live dashboard counts · standalone · not blocked
**Task status**: in-progress (tentative pick under Path C; awaiting user judgment Q-001)

## Context
Counts (orders waiting, pickers active, trucks at dock) refresh only on page load. ~30% of customer sites sit behind proxies that strip `Upgrade`, which silently broke a WebSocket chat widget last spring. Data flows server→client only. Target freshness is ≤5 s. Peak is ~4,000 concurrent dashboards on Node.

## Options considered
Survivors: [6] SSE + long-poll fallback, [4] long polling only, [8] Socket.IO (poll→WS upgrade), [3] fast poll every 3 s. Ten others pruned (below). Full analysis: docs/working/dd-live-dashboard-transport.md.

## Decision and rationale
Tentative: [6] SSE with automatic long-poll fallback, built long-poll-first on a shared per-tenant versioned change feed. It meets all four hard constraints and gives the lowest per-update cost where SSE gets through. Long polling guarantees coverage where proxies buffer streams. Confidence 65%; runner-up [4], axis = per-update efficiency vs single code path. No stated project preference; picked by the tiebreaker "choose the option whose build order contains the runner-up, so reversal wastes no work".
See alternatives considered →

## Pruned candidates and why
How to read: each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[1]: no live updates (fails ≤5 s). [2]: 15 s worst case fails ≤5 s. [5]: buffering proxies would fail silently; dominated by [6]. [7]: known silent failure for ~30% of sites. [9]: chat-widget evidence shows TLS does not protect Upgrade. [10]: new third-party domain vs customer allowlists; recurring cost. [11]: SSE's proxy risk without reconnect semantics. [12]: full page reload ×4,000 every 5 s. [13]: merged into [6] as its build order. [14]: HTTP/3/UDP blocked on corporate networks. Prior pruning grep: no matches found for [websocket, SSE, polling, realtime, proxy].

## Stress-test mitigations
How to read: *Boring alternative*: [4] meets every hard constraint alone, so [6]'s build order became long poll → SSE, making [4] a zero-waste exit.
How to read: *Failure-driven*: Upgrade-stripping proxies can also buffer SSE, so a 5 s first-event deadline with a per-browser downgrade was added; [6]'s risk changed ○→◐.
How to read: *Scale test*: at 10× load, [3] needs ~13k req/s, so its downside was rated ○.

## Consequences
Easier: one change feed serves every transport; telemetry shows the real transport mix per customer; failures become visible.
Harder: two transports to test; the LB must not buffer responses and must allow idle times longer than 15 s; cross-instance fan-out (Redis/LISTEN-NOTIFY) becomes a dependency.

## Revisit triggers
How to read: each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
if >50% of proxy-site sessions downgrade to long poll in the canary (drop SSE, keep [4]). if p95 change-to-render lag >5 s on either transport for a week. if the dashboard needs client→server messages (reconsider [8]). if concurrent dashboards >40k. if the customer share behind Upgrade-stripping proxies falls below 5%.
```

**`docs/working/questions.md` entry**

```markdown
### Q-001 — Live dashboard transport: SSE+fallback or long polling only?
**Needs:** you: judgment
**Question:** How should dashboard counts update live (≤5 s), including sites behind Upgrade-stripping proxies?
**Read:** docs/decisions/001-live-dashboard-transport.md

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| [6] SSE + long-poll fallback | Stream where possible, auto-downgrade to long poll where proxies buffer | 6–8 dev-days | Two transports to maintain |
| [4] Long polling only | One held-request endpoint for everyone | 3–5 dev-days | ~1 request per update per client; more DB reads on busy tenants |
| [8] Socket.IO (poll→WS) | Library handles fallback and upgrade | 5–7 dev-days | Sticky sessions plus a 2-way stack we don't need |
| [3] Fast poll every 3 s | Simple timer against a cached endpoint | 2–3 dev-days | ~1,300 req/s at peak; breaks at 10× scale |

**Interim:** [6], built long-poll-first. Tiebreaker: its build order contains [4], so reversing wastes no work.
**If the answer differs:** choosing [4] drops the SSE layer and fallback detection (about 2–3 days not built); [8] or [3] replaces the transport layer but keeps the change feed.
```
