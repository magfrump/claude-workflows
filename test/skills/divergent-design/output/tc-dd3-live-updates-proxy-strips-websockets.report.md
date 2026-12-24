# Recommendation for Tallyboard live counts: Server-Sent Events, with automatic fallback to 3-second polling

Build it in two phases. Each phase can ship on its own.

1. **First, a counts snapshot endpoint polled every 3 seconds** (about 2–3 days). It returns the counts as JSON with an `ETag`, so unchanged counts cost a cheap 304. This alone meets the 5-second target for every customer, including the 30% behind proxies. It also works with no special setup on the load balancer.
2. **Then an SSE stream on top** (about 3–4 more days). Browsers whose stream works get pushed updates in about 1 second, with no repeated requests. If a browser gets no first event within 5 seconds, it quietly switches to the phase-1 polling.

**Why not the other three options you discussed:**
- **WebSockets** are ruled out. For the 30% of sites whose proxies strip `Upgrade`, it fails silently. You've already seen that happen with the chat widget.
- **Polling every 15 seconds** misses the target. A change can take up to 15 seconds to appear, and the target is 5.
- **Long polling** works and was the close runner-up (see below). It does more work for the same result: every update means a new authenticated request on every open dashboard for that site.

**A risk the facts don't settle, and it's why I'm not recommending plain SSE alone.** If Tallyboard is served over HTTPS, a proxy can only see and remove the `Upgrade` header if it decrypts the traffic. Proxies that decrypt traffic often also hold back responses that stream, which is what SSE does. I worked this out from the facts; I haven't confirmed it. If it's true, SSE could fail silently at the same customers where the chat widget did. The first-event timeout, the fallback, and a visible "updated Xs ago" indicator are there to catch exactly that.

**Before phase 2, a cheap test (about 1 day):** for a week, have dashboards quietly open a test SSE stream in the background and report whether the first event arrives within 5 seconds, per customer. If SSE fails for 30% or more of sessions, skip SSE and use long polling or the phase-1 polling only.

Confidence is about 75%. Long polling is a close second; the trade-off is one code path everywhere versus lower ongoing server load. Since no one can answer questions in this run, SSE plus fallback is a tentative pick. The open question is written up as a questions-doc entry below.

---

## How I got there

I followed the divergent-design workflow. The installed copy at `~/.claude/workflows/` was outside what I could read, so I used `workflows/divergent-design.md` from this repo. That's the only file in the repo, and it matches the skill. You asked me not to write files, so the three files the workflow would create are printed below.

```
◇ step 1 diverge    14 candidates → docs/working/dd-live-dashboard-counts.md
                      1 do-nothing  2 poll/15s  3 poll/3s+ETag  4 long-poll  5 SSE-only  6 WebSockets
                      7 Socket.IO(WS+poll)  8 SSE+poll-fallback  9 hosted realtime SaaS  10 Web Push
                      11 fetch-stream  12 meta-refresh/5s  13 WebTransport  14 customers allowlist WS
◇ step 2 diagnose    9 constraints (4 hard · 5 soft) → docs/working/dd-live-dashboard-counts.md
◇ step 3 match       4 of 14 survived → [8] [4] [7] [3]
```

```
DECISION: how to push live counts to ~4,000 open dashboards · 4 of 14 candidates survived

        approach                  effort    risk  coverage     key downside
  ★ [8] SSE + 3s-poll fallback    5–7 days  low   4 of 4 hard  two delivery paths (mitigated: the poll path IS the
                                                               snapshot endpoint SSE needs anyway; ship it first)
    [4] long polling only         4–6 days  low   4 of 4 hard  one new request per update on every dashboard; held requests
                                                               must stay under proxy timeouts (hold ≤25s)
    [7] Socket.IO (WS + poll)     3–5 days  med   4 of 4 hard  needs sticky sessions at the load balancer; two-way protocol
                                                               and client library for one-way data
    [3] short poll 3s + ETag      2–3 days  low   4 of 4 hard  steady ~1,300 requests/s even when idle; freshness
                                                               capped by the interval; 13k requests/s at 10x

  [8] If we choose this, we expect within 2 weeks of full rollout: p95 change-to-screen ≤3s on SSE
      sessions and ≤5s on fallback sessions, with ≥99% of sessions showing last-update age <10s;
      counter-evidence would be any customer with >1% stale sessions, or SSE sessions that stop
      receiving events without falling back.
      Stress test (failure-driven): proxies holding back streamed responses could repeat the chat-widget
      silent failure → added the 5s first-event timeout, the stale indicator and per-customer telemetry.
      Stress test (boring alternative): [3] alone meets every hard constraint → reordered the build
      so [3] ships first as phase 1.
  [4] If we choose this, we expect p95 ≤2s for all customers within 2 weeks; counter-evidence would
      be proxy-cut held requests pushing reconnect errors above 5% for proxied customers, or the
      request rate exceeding 3× the [8] baseline.
      Stress test (invert the thesis): one path that works everywhere is a real advantage; [8] keeps
      only an overhead edge → confidence in [8] down from 85% to 75%.
  [7] If we choose this, we expect proxied sites to settle on Socket.IO's polling mode and still
      meet p95 ≤5s within 2 weeks; counter-evidence would be failed upgrade attempts adding >5s
      at connect, or more than 0.1% of requests failing because they hit an instance without the session.
      Stress test (implementation org chart): adds load-balancer sticky routing and a Redis adapter
      → risk low → med.
  [3] If we choose this, we expect p95 ≤4s and ≥90% of polls answered as 304 from cache within
      1 week; counter-evidence would be p95 >5s or the count queries' database load rising >25%.
      Stress test (scale): at 10x dashboards, load grows linearly to about 13k requests/s, while SSE
      holds about 40k mostly idle connections → kept as phase 1 and fallback, not the end state.

▶ recommend [8] SSE + 3s-poll fallback · confidence 75% · runner-up [4], axis = steady-state load vs single-path simplicity
```

**Decision path C:** the trade-off is close and no human was available to answer, so I didn't ask and proceeded on the tentative pick. There's no stated project preference on this axis. I broke the tie on lower steady-state server load at 4,000 or more dashboards (constraint S2). That fits the scale stress test.

---

### File: `docs/working/dd-live-dashboard-counts.md`

```markdown
# DD working doc — live dashboard counts

## Step 1 — Diverge
Prior pruning grep: no matches found for [realtime, websocket, sse, polling, dashboard] (docs/decisions/ absent).
Adjacent prior decisions: none (docs/decisions/ absent) → no candidate 0.

1. Do nothing: counts update only on page refresh (add a manual refresh button).
2. Short poll every 15s (as discussed).
3. Short poll every 3s against a per-site cached snapshot endpoint with ETag/304.
4. Long polling: server holds the request until counts change or 25s pass.
5. SSE alone (EventSource, text/event-stream).
6. WebSockets through the existing load balancer.
7. Socket.IO / Engine.IO: start on long polling, try to upgrade to WS.
8. SSE first; if no first event within 5s, fall back to #3 polling.
9. Hosted realtime vendor (Pusher/Ably), which brings its own fallbacks.
10. Web Push via a service worker (unconventional).
11. fetch() with a ReadableStream of NDJSON over HTTP/2 (custom streaming).
12. Meta-refresh the whole page every 5s (naive).
13. WebTransport over HTTP/3 (ideal if effort were free).
14. Ask customers' IT to allow WebSockets through their proxies (organizational).

Lenses covered: technical (3–8, 11, 13), interface (10, 12), social (14), reframe (1), vendor (9).
Health check: transports cluster (2–8 all change only how bytes travel) → dimensional anchoring
on the "transport" dimension. Added 9 (who operates it), 14 (who changes their network) and 12
(coarser unit of refresh). Also noted that every option still needs server-side fan-out
(one count computation per site, sent to N connections), so that goes in as a constraint, not a candidate.

## Step 2 — Diagnose
H1 (hard) Works for the ~30% of sites behind proxies that strip Upgrade and may decrypt TLS and buffer responses.
   success: on a test rig with mitmproxy set to strip Upgrade AND buffer responses, a count change
   appears in the DOM within 5s; in production, per-customer telemetry shows ≥99% of sessions
   with last-update age <10s.
H2 (hard) Freshness ≤5s.
   success: a synthetic monitor changes a test site's "orders waiting" every minute and measures
   time to DOM update; p95 ≤5s on both the direct path and the proxied rig.
H3 (hard) 4,000 concurrent dashboards on the Node backend, with headroom.
   success: a 30-minute load test with 6,000 simulated clients holds p95 delivery ≤5s,
   Node event-loop lag p99 <100ms and 5xx <0.1%.
H4 (hard) Failures must be visible, not silent (chat-widget lesson).
   success: the client reports transport type and last-update age; the UI shows "updated Xs ago"
   and turns amber after 10s; an alert fires when any customer has >1% stale sessions over 15 min.
S1 (soft) Low build and maintenance effort for a Node team.
S2 (soft) Low steady-state load: compute counts once per site per change, not per connection.
S3 (soft) Data stays on our own domain and infrastructure (corporate allowlists, B2B data handling).
S4 (soft) Works with the existing load balancer: idle timeout above the heartbeat interval,
   no sticky sessions, no response buffering.
S5 (soft) Several tabs per user must not exhaust the HTTP/1.1 limit of 6 connections per origin
   (likely through decrypting proxies).

## Step 3 — Match
| #  | Approach               | H1 | H2 | H3 | H4 | S1 | S2 | S3 | S4 | S5 |
|----|------------------------|----|----|----|----|----|----|----|----|----|
| 1  | do nothing             | ✓  | ✗  | ✓  | ✗  | ✓  | ✓  | ✓  | ✓  | ✓  |
| 2  | poll 15s               | ✓  | ✗  | ✓  | ✓  | ✓  | ~  | ✓  | ✓  | ✓  |
| 3  | poll 3s + ETag         | ✓  | ~  | ~  | ✓  | ✓  | ✗  | ✓  | ✓  | ✓  |
| 4  | long polling           | ✓  | ✓  | ✓  | ✓  | ~  | ~  | ✓  | ~  | ~  |
| 5  | SSE only               | ~  | ✓  | ✓  | ~  | ✓  | ✓  | ✓  | ~  | ~  |
| 6  | WebSockets             | ⚠  | ✓  | ✓  | ✗  | ~  | ✓  | ✓  | ~  | ✓  |
| 7  | Socket.IO              | ✓  | ✓  | ✓  | ~  | ✓  | ~  | ✓  | ✗  | ~  |
| 8  | SSE + poll fallback    | ✓  | ✓  | ✓  | ✓  | ~  | ✓  | ✓  | ~  | ~  |
| 9  | hosted vendor          | ~  | ✓  | ✓  | ~  | ✓  | ✓  | ✗  | ✓  | ✓  |
| 10 | Web Push               | ✗  | ~  | ✓  | ✗  | ✗  | ✓  | ✗  | ✓  | ✓  |
| 11 | fetch stream           | ~  | ✓  | ✓  | ~  | ✗  | ✓  | ✓  | ~  | ~  |
| 12 | meta-refresh 5s        | ✓  | ~  | ⚠  | ✓  | ✓  | ⚠  | ✓  | ✓  | ✓  |
| 13 | WebTransport           | ⚠  | ✓  | ✓  | ✗  | ✗  | ✓  | ✓  | ✗  | ✓  |
| 14 | customers allowlist WS | ✗  | ✓  | ✓  | ✗  | ~  | ✓  | ✓  | ~  | ✓  |

Survivors: 8, 4, 7, 3. Rows 6, 12 and 13 have ⚠ on a hard constraint; 1, 2, 10 and 14 fail one outright; 5, 9 and 11 are beaten by 8 or 7.
Fix sketches:
- [8] Make the fallback the same snapshot endpoint SSE uses for initial state and reconnect, so the second path is about 30 lines of client code.
- [4] Hold requests ≤25s to stay under common proxy timeouts; send at most 1 response/s per site.
- [7] Enable sticky sessions on the load balancer and the Redis adapter; disable the upgrade attempt for customers known to be behind proxies.
- [3] Cache a per-site snapshot in memory or Redis and serve 304 on a matching ETag.
- [5] Tested buffering risk: [inferred] if the site is HTTPS, stripping Upgrade requires decryption, and decrypting proxies often buffer response bodies.

Implementation notes for [8]:
- Headers: `Content-Type: text/event-stream`, `Cache-Control: no-cache, no-transform`, `X-Accel-Buffering: no`.
- Compression middleware must skip event streams.
- Send the snapshot as the first event; `id` = counts version, so `Last-Event-ID` resumes.
- Send a heartbeat comment every 15s (well under the load balancer's idle timeout).
- Fan out from one per-site subscription (Redis pub/sub or Postgres LISTEN/NOTIFY), coalesced to ≤1 push/s per site.
- One stream per browser, shared across tabs via BroadcastChannel leader election (S5).
- Remember the fallback choice in localStorage for 24h, then retry SSE.
```

### File: `docs/decisions/001-live-dashboard-counts-transport.md`

```markdown
# 001 — Transport for live dashboard counts

**Goal**: Choose how Tallyboard pushes live counts (orders waiting, pickers active, trucks at dock) to open dashboards within 5s.
**Project state**: live dashboard counts · standalone · not blocked
**Task status**: in-progress (tentative pick under Path C; awaiting judgment on Q-001 and the SSE spike)

## Context
Counts update only on page refresh. About 30% of customer sites sit behind proxies that strip `Upgrade`;
WebSockets failed silently there during last spring's chat-widget rollout. Data flows one way
(server → client). Target: changes visible within 5s; about 4,000 concurrent dashboards on Node.

## Options considered
14 generated; 4 survived: [8] SSE + 3s-poll fallback, [4] long polling, [7] Socket.IO, [3] 3s short poll + ETag.

## Decision and rationale
Tentative: [8] SSE with automatic fallback to 3s polling of a cached snapshot endpoint. Ship the
snapshot and polling first (phase 1, meets the target for everyone), then add SSE (phase 2) after
a 1-week background spike measures per-customer SSE delivery. It is the lowest steady-state load
among the options that satisfy every hard constraint. The fallback and stale indicator are there
to stop a repeat of the chat-widget silent failure. Close call against [4] on the axis "steady-state
load vs single-path simplicity"; no stated preference, tiebreaker = lower steady-state load (S2).
See alternatives considered →

## Pruned candidates and why
How to read: each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[1]: misses 5s freshness. [2]: worst-case 15s, misses 5s freshness. [5]: buffering proxies could cause silent failure; replaced by [8]. [6]: confirmed silent failure behind Upgrade-stripping proxies (chat widget). [9]: third-party domain may be blocked by corporate allowlists; data leaves our infrastructure. [10]: needs notification permission; not built for counts. [11]: custom SSE with more code, same proxy risk. [12]: full-page reloads at 4,000×/5s; poor UX. [13]: HTTP/3/UDP blocked by corporate networks. [14]: depends on 30% of customers' IT departments. Prior pruning grep: no matches found for [realtime, websocket, sse, polling, dashboard].

## Stress-test mitigations
How to read: *Failure-driven* — buffering proxies could make SSE fail silently, as the chat widget did; added the 5s first-event timeout, polling fallback, stale indicator and per-customer alert.
How to read: *Boring alternative* — [3] alone satisfied all hard constraints; resequenced so [3] ships first as phase 1 and stays as the fallback.
How to read: *Invert the thesis* — long polling's single path is a real advantage; confidence in [8] down from 85% to 75% and Q-001 filed.
How to read: *Implementation org chart* — [7] needs load-balancer sticky sessions and a Redis adapter; risk low → med.

## Consequences
Easier: meeting 5s freshness everywhere early (phase 1); sub-second updates for directly connected customers; seeing transport health per customer.
Harder: two client delivery paths to test; SSE-specific setup (no buffering, compression exclusion, heartbeat vs load-balancer idle timeout); sharing one stream across tabs.

## Revisit triggers
How to read: each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
if spike shows SSE first-event failure ≥30% of sessions → drop SSE, use [4] or [3]. if any customer has >1% stale sessions over 15 min. if concurrent dashboards >20,000. if the dashboard needs to send data client→server beyond navigation. if the load balancer or CDN changes response buffering or idle-timeout behavior.
```

### File: entry for `docs/working/questions.md`

```markdown
### Q-001 — Transport for live dashboard counts
**Needs:** you: judgment
**Question:** How should live counts reach ~4,000 open dashboards within 5s, given 30% of sites behind Upgrade-stripping proxies?
**Read:** docs/decisions/001-live-dashboard-counts-transport.md

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| [8] SSE + 3s-poll fallback | Push stream where it works, automatic polling where it doesn't | 5–7 days | two delivery paths to maintain |
| [4] Long polling only | Server holds each request until counts change | 4–6 days | a new request per update; proxy-timeout tuning |
| [7] Socket.IO | Library starting on polling, upgrading to WS | 3–5 days | sticky sessions at the load balancer; two-way protocol for one-way data |
| [3] 3s short poll + ETag | Fetch the cached snapshot every 3s | 2–3 days | ~1,300 requests/s constant; scales linearly |

**Interim:** [8], tiebreaker = lower steady-state server load (no stated preference on load vs single-path simplicity). Phase 1 ([3]) is common to [8] and [3], so it proceeds regardless.
**If the answer differs:** phase 2 (SSE endpoint, fan-out, fallback detection) is replaced by long polling ([4]) or dropped ([3]); the phase-1 snapshot endpoint is kept either way.
```
