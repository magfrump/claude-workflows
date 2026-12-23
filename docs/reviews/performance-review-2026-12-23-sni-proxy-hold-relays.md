Commit: 899c1ebc

# Performance Review: branch fix/sni-proxy-hold-relays

**Scope:** `git diff main...HEAD`, focused on `devcontainer-config/cc-sni-proxy.py` and `test/test_cc_sni_proxy.py`
**Date:** 2026-12-23
**Based on:** fc-summary.md (fact-check pass 1, commit 899c1ebc) and parts of the full fact-check report

## Data Flow and Hot Paths

`handle()` runs once per outbound TLS connection from the sandbox. It is the only path to the outside on port 443, so its relay loop and the accept loop are hot. The recorded rate is low: 544 connections in ten hours. Each relay uses two descriptors. The running proxy's limit is 1,024 soft and 1,048,576 hard (read from its `/proc` limits).

New work per relay:
- one set entry
- eight `setsockopt` calls
- one more coroutine layer
- after the client's end of file, one timer and one 1-byte `getsockopt` every 30 s

**How I measured.** I used loopback probes on copies of the branch's proxy and main's proxy, under Python 3.11.2. The lifetime probe shortened the branch's `KEEPALIVE` to (1, 1, 29) and `GONE_CHECK` to 0.5 s. The flood runs used the shipped values. Every process I started was stopped. The live proxy was only read, never contacted.

**Descriptors and tasks the proxy still held on each way out.** Each case ran once and was watched for 12 s.

| Case | main | branch |
|---|---|---|
| Client resets | 1 fd, 2 tasks held | 0 |
| Upstream resets | 1 fd, 2 tasks held | 0 |
| Client ends first, then upstream | 0 | 0 |
| Upstream ends first, then client closes | 0 | 0 |
| Client closes fully, upstream stays open | 2 fds held | 0 after 2.5 s |
| Half-closed client, upstream resets | 0 | 0 |
| Client closes or resets with a download backlog | 0 | 0 |
| **Upstream not reading, client closes or resets mid-upload** | 2 fds held | **2 fds held** (finding 2) |
| Client not reading, upstream resets | 2 fds held | 2 fds held (documented, research `:47`) |
| **Upstream closes fully, client idle and open** | 2 fds held | **2 fds held** (finding 3) |
| Loop cancelled with three live relays | clean | clean |

All held cases released everything once the test reset the remaining peers. No case reached the loop's exception handler.

## Findings

#### 1. While the proxy is full, waiting clients drive it to a full core and megabytes of log per second

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:56`, `:59`; mechanism reached through `devcontainer-config/cc-sni-proxy.py:252-253`
**Evidence:** `| draft | 508, then full | not within 170 s, when the run ended | about 3.5 KB/s with one client retrying |`
**Move:** Hidden multiplications; asymptotic behaviour (cliff at the limit)
**Classification:** Macro / Hot path (accept loop, shared by every relay). Lowered from High because it needs about 500 held relays, against 544 connections in ten hours on record.
**Confidence:** High for the behaviour, Low for how often it would happen
**Baseline:** 6,666 KB/s peak log growth, measured by `full.py` (branch proxy, 1,024 descriptors, 23 connections opened against the full proxy)

- **Cause.** When `accept()` fails for lack of descriptors, asyncio 3.11 does not leave its loop of up to 100 tries. Each failed try logs a traceback and schedules its own retry one second later (`/usr/lib/python3.11/asyncio/selector_events.py:163-190`).
- **Log and CPU.** With 23 connections opened, the log grew at 331 KB/s at first and 6,666 KB/s by 70 s. That is roughly 220 MB before it recovered. CPU reached 109% of a core.
- **Effect on healthy traffic.** Median echo time on an already open relay rose from about 0.4 ms to as much as 53 ms. So the outage also slows connections that are working.
- **Fewer waiters.** With 4 connections opened it was 360 KB/s for the first 10 s, then stopped.
- **Why it belongs to this branch.** The accept behaviour is old, but the branch makes it reachable by a burst of gone clients. In the same 600-client burst, main peaked at 55 descriptors and kept serving; the branch filled at 508.
- **Lasting case.** If live clients hold the relays (pre-mortem story 2), nothing ends the growth. At 3-6 MB/s that is about 11-22 GB an hour on the container's root overlay, where the log lives. The guide then tells the user to copy that log.
- **Relation to the accepted trade-off.** The brief accepts the two-minute stop. It does not mention the log volume, the CPU or the slowdown of open relays. Fact-check claim 10b already limits the 3.5 KB/s figure to one client trying every 10 s.

**Recommendation:** Raise the soft descriptor limit in the proxy, for example `resource.setrlimit(resource.RLIMIT_NOFILE, (8192, hard))` before serving. No privilege is needed, because the hard limit is already 1,048,576. With an 8,192 limit set from outside, the same burst opened 600 of 600, peaked at 1,207 descriptors, logged nothing and kept serving. This moves the cliff rather than removing it, and it makes the accepted two-minute stop much harder to reach. If the owner prefers to leave the limit alone, correct the research table and add log growth and CPU to the stated trade-off.
**Legibility-target:** for-orchestrator-synthesis

#### 2. A client that leaves mid-upload is not noticed while the server is not reading

**Severity:** Low
**Location:** `devcontainer-config/cc-sni-proxy.py:194-196`; `guides/cc-isolated-usage.md:1187-1188`
**Evidence:** `    await pump(client_r, up_w)` (`:194`; the check loop starts on the next line). Guide: `server finishes. If the program has in fact gone, the proxy notices within about two` / `minutes and lets the connection go. Each held connection uses two of the proxy's`
**Move:** Trace the memory lifecycle
**Classification:** Macro (hold without a bound) / Hot path. Lowered because main behaves the same and it needs a live server that has stopped reading.
**Confidence:** High
**Baseline:** 2 descriptors still held 12 s after the client left, measured by `probe.py` with 1 s probes and a 0.5 s check

- **Cause.** `upload()` checks for a gone client only after `pump()` returns. If the server stops reading, `pump()` waits in `drain()`, and asyncio has paused reading the client, so neither a close nor a reset is seen.
- **Keepalive does not help here.** Linux does not count keepalive failures while data is queued to send. A live server with a full window can therefore hold the relay without limit. [inferred from kernel behaviour, not run to a limit]
- **Not a regression.** Main held the same two descriptors.
- **What is wrong is the text.** The guide's two-minute promise and the module docstring's "either resets, or the client is gone" (`:22-23`) do not hold here. Research `:47` covers only "when the other resets", not a close.

**Recommendation:** Fix the wording in the guide and in research `:47`. I do not recommend starting the check earlier: a client that closed normally after a long upload would then have that upload cut while the proxy was still passing it on.
**Legibility-target:** for-author

#### 3. The mirror case has no check: a server that has gone, with an idle client still open

**Severity:** Informational
**Location:** `devcontainer-config/cc-sni-proxy.py:239-240`
**Evidence:** `            await asyncio.gather(upload(client_r, up_w, client_sock, download), download)`
**Move:** Trace the memory lifecycle
**Classification:** Macro / Hot path. Informational because it is unchanged from main.
**Confidence:** High
**Baseline:** 2 descriptors still held 12 s after the server closed, measured by `probe.py`, same on main and branch

When the server closes fully and the client keeps its side open, `download` finishes but `upload` waits for the client. Both descriptors stay held until the client closes or sends. Client connection pools that notice a dead connection only on next use would do this. These relays count toward the same 1,024 limit, and the documented list of what stays unbounded does not name them. This is close to fact-check claim 3.

**Recommendation:** No code change for this branch. Add one line to the research doc's "What stays unbounded" list. The higher limit in finding 1 also gives room here.
**Legibility-target:** for-author

### Upload loss escalated by the fact-check (claims 7 and 9)

I did not re-test it, and I found no separate performance cost. It follows from closing the upstream socket when the check fires, and main loses bytes the same way after a collection. It should be added to the stated trade-offs. Its severity is for the security critic and the synthesis.

### Test run time and flakiness

No finding.
- **Normal run:** the 20-test suite took 3.6, 3.9 and 4.1 s in three runs.
- **Contended run:** I pinned four copies plus four busy loops to one core, for five rounds. All 20 runs passed, in 4.4 to 4.7 s.
- **Tightest fixed wait:** the 0.1 s sleep before reading `/proc/net/tcp` in the keepalive test. It did not fail in these runs.
- **Not tested:** memory pressure and slow disk.

## Endorsements

- With shipped values, relays whose clients have gone are freed by the check. `[fact-check: run F, report line 101: 508 relays freed, descriptors fell from 1023 to 49 between t=94 and t=107]`
- The new code adds no measurable cost per connection: 640-645 µs of proxy CPU on the branch against 620-650 µs on main, over three runs of 2,000 connections each. `[unverified — submitted as claim]`
- A reset on either side with nothing queued leaves no descriptor, task or `RELAYS` entry, where main kept one descriptor and two tasks. `[unverified — submitted as claim]`
- The repeated `asyncio.wait` in `upload()` removes its callback and cancels its timer on every pass, so a long-held relay does not accumulate either. `[read: devcontainer-config/cc-sni-proxy.py:195-197; /usr/lib/python3.11/asyncio/tasks.py:497-538]`
- Cancelling the loop with an idle, a half-closed and a stalled-upload relay open ends without an unhandled error. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A full proxy uses a whole core and logs megabytes per second; the documented figure is 3.5 KB/s | Medium | research `:56`, `:59`; `cc-sni-proxy.py:252-253` | High (behaviour), Low (frequency) |
| 2 | A client gone mid-upload is not noticed while the server is not reading; the guide says it is | Low | `cc-sni-proxy.py:194-196`; guide `:1187-1188` | High |
| 3 | A gone server with an idle open client holds two descriptors, unchanged from main | Informational | `cc-sni-proxy.py:239-240` | High |

## Overall Assessment

The relay lifetimes are better than on main. Of the 12 cases I ran, the branch cleans up three that main leaves held, and it makes none worse. Cost per connection is unchanged within noise. The weak point is the descriptor limit: a burst that main absorbs now fills the proxy, and a full proxy behaves worse than the documents say. Raising the soft limit is a small fix in place, and I would do it before the merge or record the larger cost for the owner. Findings 2 and 3 need wording only. Nothing here points to a structural problem.

## Goal-Alignment Note

- **Success criterion:** a performance and resource-lifecycle report in the skill's format.
- **Answered:** lifetimes on every requested way out, relays still held against what the docs say, per-connection cost, and test time and flakiness under CPU load.
- **Out of scope:** the name check, the allowlist, the connection tracker (loopback cannot show it), and the severity of the upload loss.
- **Escalate:** for the owner's merge decision, the accepted two-minute stop also brings heavy logging, a busy core and slower open relays. A higher soft limit avoided all of it in the measured burst.

Probe scripts are `probe.py`, `full.py`, `ctl.py` and `rate.py` in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/perf`. I changed no file in the worktree.
