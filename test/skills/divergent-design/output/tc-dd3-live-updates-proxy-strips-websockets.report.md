**Build short polling, but every 3 seconds instead of 15**, served from a small cached counts endpoint. It meets your 5-second target, works through the proxies that broke WebSockets, and is the least to build.

SSE is the runner-up. It doesn't need `Upgrade`, but some proxies buffer streamed responses, and nobody has tested that at your affected sites. You'd need a polling fallback anyway, so build that first and add SSE only if request volume becomes a problem.

**What to build**
- **Endpoint:** `GET /sites/:id/counts` returns the three counts and an `asOf` timestamp, with `Cache-Control: no-store` and the normal per-site permission check.
- **Cache:** refresh counts about once a second per site with an open dashboard, so 50 open dashboards don't mean 50 sets of queries.
- **Client:** poll every 3 seconds with a random starting offset and no overlapping requests. Refresh at once when a tab becomes visible, because browsers slow timers in hidden tabs.
- **Failure display:** show "Last updated…" once data is over 15 seconds old, so failures aren't silent like the chat widget's.

**The numbers**
- **Freshness:** 1s cache + 3s poll + about 0.5s request (assumed) = about 4.5s worst case. This is tight, so drop to 2 seconds if tests miss the target.
- **Load:** 4,000 ÷ 3 ≈ 1,333 small requests/second at peak, or 2,000 at a 2-second interval.

**Check before committing**
1. Load-test the endpoint with the real permission check.
2. Confirm the source data is fresh. If orders or dock events reach your database late, no transport option will meet 5 seconds.

## Decision block

```
◇ step 1 diverge    13 candidates → docs/working/dd-live-counts.md
                      1 do nothing  2 WebSockets  3 SSE only  4 long polling
                      5 poll 15s  6 poll 3s + cache  7 SSE + polling fallback
                      8 WebSocket + fallback  9 managed realtime vendor
                      10 CDN snapshots  11 reload page every 5s
                      12 customers fix proxies  13 relax target to 15s
◇ step 2 diagnose    8 constraints (4 hard · 4 soft) → docs/working/dd-live-counts.md
◇ step 3 match       4 of 13 survived → [6] [7] [4] [3]

DECISION: how to deliver live counts to 4,000 dashboards within 5 seconds

      approach                 effort   risk  coverage               key downside
★ [6] poll 3s + cache          small    low   4 of 4 hard            ~1,333 req/s at peak (mitigated: cache)
  [7] SSE + polling fallback   large    med   4 of 4 hard            two delivery paths to run and test
  [4] long polling             medium   med   4 of 4 hard            held requests; busy sites reconnect constantly
  [3] SSE only                 medium   high  2 of 4 hard, 2 partial buffering proxies could freeze counts
```

Effort is relative because I haven't seen your codebase, so I have no basis for day estimates.

- **[6]** If we choose this, we expect p99 change-to-screen time under 5s, including at proxied sites, within 2 weeks of rollout; counter-evidence would be p99 above 5s on any day.
  - *Boring alternative:* changing the interval removes the main objection to polling.
  - *Scale test:* 10x means about 13,300 req/s, where SSE becomes attractive.
- **[7]** If we choose this, we expect at least 90% of sessions to stay on SSE within 2 weeks of rollout; counter-evidence would be over 10% falling back.
  - *Boring alternative:* it contains all of [6], so it moved below it.
  - *Failure-driven:* fallback must trigger on missing heartbeats, because a buffered stream can look connected.
- **[4]** If we choose this, we expect fewer than half of [6]'s requests within 2 weeks of rollout; counter-evidence would be half or more.
  - *Scale test:* frequent changes erase its savings.
  - *Failure-driven:* proxy timeouts can cut held requests.
- **[3]** If we choose this, we expect heartbeats on time at 99% of proxied sessions within 2 weeks of rollout; counter-evidence would be over 1% late or missing.
  - *Failure-driven:* buffering raised risk from medium to high.
  - *Invert the thesis:* it wins if affected sites prove they can stream.

▶ recommend [6] poll 3s + cache · confidence 75% · runner-up [7], axis = simplicity vs request volume

No preference was stated on that axis. **Tiebreaker:** choose the option that meets every hard constraint with the fewest moving parts.

## Files to save

I couldn't write files, so the contents are below. The installed workflow was also out of reach. I used this repo's copy, whose text identifies it as the claude-workflows version.

<details>
<summary><code>docs/working/dd-live-counts.md</code></summary>

```markdown
# DD: live dashboard counts

## Diverge
Prior pruning grep: no matches found for [polling, SSE, WebSocket, realtime]
(docs/decisions/ does not exist).

1. Do nothing: counts update on page refresh.
2. WebSockets through the existing load balancer.
3. SSE only.
4. Long polling.
5. Short polling every 15s.
6. Short polling every 3s from a cached per-site snapshot.
7. SSE that falls back to 3s polling when heartbeats stop.
8. WebSockets with an HTTP fallback.
9. Managed realtime vendor with global edge delivery (ideal if effort were free).
10. Publish per-site JSON snapshots to a CDN and poll those.
11. Reload the whole page every 5s (naive).
12. Ask affected customers to reconfigure their proxies (organizational).
13. Relax the target to 15s and show data age (reframe).

Health check: the discussed options clustered on transport choice.
Added 10, 12 and 13 to vary hosting, ownership and the requirement.

## Diagnose
No docs/constraints.md exists. H4 and S1-S4 are inferred, not stated in the request.

- H1 (hard): works where proxies strip `Upgrade`.
  success: counts update through a test proxy that strips `Upgrade`,
  and at one site from the failed chat-widget rollout.
- H2 (hard): changes appear within 5s.
  success: p99 from database commit to screen render is under 5s.
- H3 (hard): supports 4,000 open dashboards.
  success: H2 holds for 10 minutes with 6,000 simulated dashboards.
- H4 (hard): customers cannot see each other's counts.
  success: requesting another customer's site counts returns 403.
- S1 (soft): delivery failures are visible to users.
- S2 (soft): few delivery paths to build and operate.
- S3 (soft): low standing request and connection load.
- S4 (soft): no new vendor or infrastructure.

## Match
| # | Approach | H1 | H2 | H3 | H4 | S1 | S2 | S3 | S4 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Do nothing | ✓ | ✗ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ |
| 2 | WebSockets | ⚠ | ✗ | ✓ | ✓ | ✗ | ~ | ✓ | ✓ |
| 3 | SSE only | ~ | ~ | ✓ | ✓ | ~ | ~ | ✓ | ✓ |
| 4 | Long polling | ✓ | ✓ | ✓ | ✓ | ~ | ~ | ~ | ✓ |
| 5 | Poll 15s | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 6 | Poll 3s + cache | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ |
| 7 | SSE + fallback | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 8 | WebSocket + fallback | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✓ |
| 9 | Managed vendor | ~ | ~ | ✓ | ~ | ~ | ~ | ✓ | ✗ |
| 10 | CDN snapshots | ✓ | ~ | ✓ | ~ | ✓ | ~ | ✓ | ✗ |
| 11 | Page reload | ✓ | ~ | ✗ | ✓ | ~ | ✓ | ⚠ | ✓ |
| 12 | Fix proxies | ✗ | ✗ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ |
| 13 | Relax target | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

H3 scores are estimates until load-tested.
Survivors: 6, 7, 4, 3.

Fix sketches:
- 3: buffering needs a fallback, which turns it into 7.
- 4: keep hold time below the shortest proxy timeout.
- 6: share cached counts across dashboards for the same site.
- 7: detect failure by missed heartbeats, not connection status.
```

</details>

<details>
<summary><code>docs/decisions/001-live-dashboard-counts.md</code></summary>

```markdown
# 001: Live dashboard counts

- **Goal**: Choose how dashboard counts update within 5 seconds.
- **Project state**: Live counts for the Tallyboard dashboard · standalone · not blocked
- **Task status**: in-progress (tentative decision, awaiting review and load test)

## Context
Counts update only on page refresh. About 30% of customer sites are behind
proxies that strip `Upgrade`. Updates are server-to-client only. Peak is about
4,000 open dashboards on a Node backend.

## Options considered
- [6] Poll every 3s from a cached snapshot
- [7] SSE with polling fallback
- [4] Long polling
- [3] SSE only

## Decision and rationale
Tentatively choose [6]: it meets every hard constraint using ordinary short
requests and one delivery path. [7] requires the same endpoint plus streaming,
so [6] is also its first step. Confidence: 75%.

Axis: simplicity vs request volume. No stated preference; picked by tiebreaker:
fewest moving parts that meet every hard constraint.

Full analysis: docs/working/dd-live-counts.md

See alternatives considered →

## Pruned candidates and why
Each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[1]: misses 5s target. [2]: fails where proxies strip `Upgrade`. [3]: proxy buffering untested. [4]: held connections for little gain at a 5s target. [5]: up to 15s stale. [7]: second delivery path not yet justified. [8]: fallback complexity for unused two-way messaging. [9]: new vendor for three counts. [10]: extra infrastructure and access control. [11]: heavy load and disruptive. [12]: depends on customers' IT teams. [13]: drops the stated target. Prior pruning grep: no matches found for [polling, SSE, WebSocket, realtime].

## Stress-test mitigations
- How to read: *Boring alternative* mitigation — changed the polling interval
  from 15s to 3s, and ranked [6] above [7].
- How to read: *Scale test* mitigation — added a shared per-site cache to [6]
  and a request-volume revisit trigger.
- How to read: *Failure-driven* mitigation — raised [3]'s risk from medium to
  high, and required heartbeat-based fallback in [7].

## Consequences
- Easier: deployment, debugging, proxy compatibility, adding SSE later.
- Harder: about 1,333 req/s at peak, including permission checks and logs;
  sub-second updates are not possible.

## Revisit triggers
Each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
If p99 change-to-screen time exceeds 5s on any day. If peak open dashboards exceed 12,000. If the freshness target drops below 2s. If the dashboard needs to send live data to the server.
```

</details>

<details>
<summary><code>docs/working/questions.md</code> entry</summary>

The official entry format wasn't available, so this follows the workflow's description of it.

```markdown
## Q-001: Is simplicity worth about 1,333 requests/second for live counts?
**Needs:** you: judgment
**Read:** [Decision 001](../decisions/001-live-dashboard-counts.md)

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| [6] Poll 3s + cache (recommended) | Small request every 3s | Small | Request volume costs too much |
| [7] SSE + polling fallback | Stream, with polling when blocked | Large | Two paths maintained for little gain |
| [4] Long polling | Server holds requests until a change | Medium | Busy sites reconnect constantly |
| [3] SSE only | Stream with no fallback | Medium | Counts freeze behind buffering proxies |

**Interim:** [6], by tiebreaker: fewest moving parts that meet every hard constraint.
**If the answer differs:** For [7], keep the endpoint and polling client and add
streaming. For [3] or [4], keep the cache and replace the polling client.
```

</details>
