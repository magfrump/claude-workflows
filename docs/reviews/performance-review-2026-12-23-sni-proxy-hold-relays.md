Commit: e347e3d3

# Performance Review — branch fix/sni-proxy-hold-relays

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`; `devcontainer-config/cc-sni-proxy.py` and `test/test_cc_sni_proxy.py` read whole
**Date:** 2026-12-23
**Based on:** fc-summary2.md (fact-check summary, final pass)
**Probes:** loopback only, on copies of the proxy, Python 3.11.2, 16 CPUs. Nothing was sent to the running proxy, and my processes have ended.

## Data Flow and Hot Paths

- **Hot path:** `handle()` runs once per outbound HTTPS connection. The research doc's log shows 544 connections in ten hours, so real load is very low.
- **New per-connection work:** one set entry, eight `setsockopt` calls and one extra coroutine. After the client's end of file it adds a 30 s timer with one `getsockopt`.
- **Cold path:** `setrlimit` in `serve()` runs once at start.
- **What N is:** the number of open relays. The ceiling rises from about 508 to about 4,092.

| Measured | Result |
|---|---|
| Memory, 1,000 half-closed idle relays | RSS 20.3 → 34.5 MB, about 14 kB each; about 58 MB at 4,092 (extrapolated) |
| CPU, those 1,000 relays, shipped 30 s values | 0.08 s over 45 s of holding; about 1% of a core at 4,000 (extrapolated, taking the 0.08 s as one 30 s round) |
| Eight `setsockopt` calls | 1.7 µs per connection |
| Threads, 1,000 sequential opens | 2 |
| Memory, 60 relays with neither end reading | RSS 21.7 → 73.9 MB, about 0.87 MB each |

## Findings

#### 1. The raised limit also raises worst-case buffer memory about eightfold, to about 3.6 GB

**Severity:** Low
**Location:** `devcontainer-config/cc-sni-proxy.py:62` (applied at `:253`)
**Evidence:** `DESCRIPTORS = 8192            # soft limit to ask for, two per relay; the inherited 1,024 fills at about 500 relays`
**Move:** What's the size of N / trace the memory lifecycle
**Classification:** Macro (memory grows with open relays) / Hot path (per connection). Lowered from High because N is bounded and the case needs thousands of relays stalled in both directions at once.
**Confidence:** High for the per-relay figure, Low that it occurs in use
**Baseline:** 0.87 MB of proxy RSS per fully stalled relay (this review's probe, 60 relays, 2026-12-23)
**Legibility-target:** for-orchestrator-synthesis

asyncio reads up to 256 KiB at a time and pauses only above 128 KiB unread, and each writer holds more on top. If neither end of a relay reads, the proxy keeps about 0.87 MB for it. The descriptor limit was the only cap on the total: about 0.44 GB at 508 relays, about 3.6 GB at 4,092. Kernel socket buffers are extra. This sandbox shows no memory limit (`memory.max` is `max`), so the memory would come from the host. The documented burst of gone clients does not do this; those relays cost about 14 kB each.

**Recommendation:** No code change needed. Add one sentence to the research doc: the higher limit costs about 58 MB when full of idle relays, and up to a few GB if every relay is stalled both ways. Lower `DESCRIPTORS` if that worst case is unwelcome.

#### 2. A relay can leave `RELAYS` while its upstream descriptor stays open

**Severity:** Low
**Location:** `devcontainer-config/cc-sni-proxy.py:246-248`
**Evidence:** `w.close()`
**Move:** Trace the memory lifecycle
**Classification:** Macro (descriptor held with no time limit) / Hot path. Lowered because it holds less than main does and needs a server that stopped reading.
**Confidence:** High (reproduced)
**Baseline:** 1 upstream descriptor still open 8 s after `handle()` had finished, with 6,262 bytes unsent (this review's probe, 2026-12-23)
**Legibility-target:** for-author

`close()` on an asyncio transport with unsent bytes waits for them to drain before it closes the socket. `pump()` can finish with up to 64 KiB still buffered, so the gone-client check can start and fire while the server is not reading.

In the probe, `handle()` ended and `RELAYS` was 0, but the upstream socket stayed open until the server read. The server then got all 250,070 bytes. Main waits for both directions here, so it keeps both descriptors.

This is a variant of the accepted "server stopped reading" case, and the guide's wording covers it. Pre-mortem story 6 does not: it says "so the check never started". It also means `len(RELAYS)`, which the tests use as the held count, can read lower than the descriptors in use.

**Recommendation:** Keep `close()`; `abort()` would lose upload bytes. Add half a sentence to story 6: if the remainder fits the proxy's own buffer, the check does fire and frees the client's descriptor, but the upstream's stays until the server reads or closes.

#### 3. More connections can now queue behind the untimed name lookup

**Severity:** Informational
**Location:** `devcontainer-config/cc-sni-proxy.py:224-225`
**Evidence:** `infos = await asyncio.get_running_loop().getaddrinfo(`
**Move:** Find the contention point
**Classification:** Macro (queue) / Hot path. Lowered because the line is unchanged from main and matters only while the container's resolver is not answering.
**Confidence:** Medium
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

Lookups share asyncio's default thread pool (CPU count + 4, at most 32; 20 threads here), and this call has no timeout, unlike the hello and the connect. A connection waiting for a thread holds one descriptor, and the gone-client check has not started for it. If the resolver hangs, up to about 8,000 connections can now wait instead of about 1,000. Normal lookups go to the container's own dnsmasq, so this should be rare.

**Recommendation:** Nothing on this branch, since the lookup is meant to stay untouched. If the proxy is opened again, consider putting the lookup under `CONNECT_TIMEOUT`. That bounds the client's wait, not the worker thread.

## Ways out of `handle()` (traced)

| Way out | What remains |
|---|---|
| Refused, bad hello, failed lookup or connect | `finally` closes the client. The hello and connect are each limited to 10 s; the lookup is not (finding 3). |
| Upstream resets while being read | `download` raises, `gather` raises, both sides close. `upload` ends when its reader sees the close. |
| Client resets while being read | `upload` raises, both sides close. `download` ends the same way. |
| Client gone after its end of file | The check raises at its next 30 s tick, then both sides close, subject to finding 2. |
| Both sides end normally | `upload`'s wait returns when `download` finishes, without waiting for the tick. |
| `download` blocked in `drain()` on a client that stopped reading | Held as on main; already documented. |

I found no way out that leaves a repeating timer or a set entry behind. That is from reading, not from running each way out.

## Tests

- The suite takes 3.1 to 3.3 s over six runs. The fully-closed test accounts for 2.8 s of that. The bats wrapper is already marked `slow`.
- Four more runs pinned to one CPU with six busy competitors all passed, in 3.4 to 3.5 s. The 5 s and 10 s waits have room to spare.
- I have nothing to add on the test at `:359`; the fact-check already covers it.

## Endorsements

- A burst of 600 fully closed clients causes no gap at the raised limit, and a proxy filled by 4,500 recovers after about 85 s. `[fact-check: summary, "Verified by running" — verified]`
- `select.select()` in `daemonize()` is unaffected by the raised limit: the parent calls it on a pipe opened before the fork, and only the child raises its limit, later, in `serve()`. `[read: devcontainer-config/cc-sni-proxy.py:251-253, 289-341]`
- The gone-client check costs one timer and one `getsockopt` per held relay per 30 s, with no sweep over all relays. `[read: devcontainer-config/cc-sni-proxy.py:190-199]`
- When `upload` raises first, the still-running `download` ends once the transports close and leaves no "exception was never retrieved" message. `[unverified — submitted as claim]`
- Every finished `handle()` task leaves `RELAYS` through its done callback, including on an unexpected exception or a cancel. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Raised limit raises worst-case buffer memory to about 3.6 GB | Low | `cc-sni-proxy.py:62` | High (figure), Low (occurs) |
| 2 | Relay leaves `RELAYS` while its upstream descriptor stays open | Low | `cc-sni-proxy.py:246` | High |
| 3 | More connections can queue behind the untimed lookup | Informational | `cc-sni-proxy.py:224` | Medium |

## Overall Assessment

Nothing here blocks the merge on performance grounds. The added cost per connection is a few microseconds, and a held relay costs about 14 kB and almost no CPU. The raised limit is cheap in the case it was added for. Its real price is a higher memory ceiling when peers stop reading, which the docs do not mention. Findings 1 and 2 each need one line of documentation and no code. The behaviour of a completely full proxy is unchanged and already documented, so I did not re-measure it.

## Goal-Alignment Note

- **Success criterion:** a performance and resource-lifecycle report in the skill's format.
- **Answered:** the ways out of `handle()`; relays that are let go but still hold a descriptor; memory, timer, `select()` and lookup-thread cost of 8,192 descriptors; per-connection cost; test time and flakiness on a busy CPU.
- **Out of scope or not done:** the full-proxy peak figures, which the fact-check left unverifiable; memory at 4,000 relays, extrapolated from 1,000 idle and 60 stalled; kernel buffer memory, not measured; behaviour through the real firewall.
- **Escalate:** nothing. The two unverified endorsements can go to the fact-check intake.

---

# Confirming pass at 34007df3

**Scope:** `git diff e347e3d3..HEAD`, the branch's own files; the shipped proxy is unchanged in it. Condensed from the critic's message.

**Result:** nothing blocks the merge. Two Informational wording fixes, both also found by the fact-check and corrected in a38e9f77:

1. `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`: > about 85 seconds after the last one closed. Recovery after a burst was 57 to 85 s, by how fast the burst came.
2. `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`: > The check fired 98 to 144 seconds after the close when the server stayed silent. The range starts at 90 s, and the 33 s case needs bytes sent after the client closed.

**Checked:** the helper's added collection costs 7.8 to 24.6 ms a call, about 81 ms of the class's 3.84 s; 58 MB and 3.6 GB recompute; 8,192 descriptors and "about 4,000" agree across the three documents.

## Goal-Alignment Note

- **Answered:** the test helper's cost; the statements on burst, memory, descriptors and hold times.
- **Out of scope or not done:** per-relay memory was not measured again; the outage figure and the real firewall path were not tested.
- **Escalate:** nothing new; supports correcting the size of the accepted loss.
