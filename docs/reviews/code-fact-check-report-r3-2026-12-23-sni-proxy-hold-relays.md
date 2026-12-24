# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-sni-proxy-hold-relays (branch fix/sni-proxy-hold-relays)
**Commit:** e347e3d3
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` plus the branch's commit messages
**Checked:** 2026-12-23
**Total claims checked:** 25
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable

**Provenance for every `executed` claim.**
- `$S` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/fc3`. The cwd was `$S` or `$S/empty`. Runs took place 03:15–03:24 PST on 2026-12-23, loopback only.
- Proxy copies: `pick.py` (HEAD), `today.py` (main), `draft.py` (HEAD without the check and without the limit), and the `m_*.py` mutants.
- Flood, timing and full-proxy runs were started in the background under `timeout`, so their exit codes were not captured. Their complete output was. Other exit codes are given per claim.
- All probe processes had ended before this report. The worktree is unchanged and the running proxy was not touched; its log was only read.
- I did not read this branch's review records under `docs/reviews`.
- No claim matches a logged hallucination pattern.

---

## Claim 1: "splices bytes in both directions until both sides have ended, a side still being read or written resets, or a client that has finished sending is gone."

**Location:** `devcontainer-config/cc-sni-proxy.py:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal end, reset of a side being read, and a gone client after its end of file; does not establish that a reset is noticed on a side nobody is reading or writing (the wording excludes it).

`await asyncio.gather(upload(client_r, up_w, client_sock, download), download)` (`cc-sni-proxy.py:242`) propagates the first `OSError`. The handler is `except OSError: pass`, and the `finally` closes both writers (`:243-248`). Command: `timeout 120 python3 t_pick.py`, exit 0, 21 tests OK. A mutant whose `pump()` swallows `OSError` fails both reset tests (exit 1).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-248`, `$S/t_pick.log`, `$S/t_m_swallow.log`

---

## Claim 2: "idle s, interval s, probes: under conntrack's 60 s for a half-closed flow; ~15 min in all"

**Location:** `devcontainer-config/cc-sni-proxy.py:59`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the arithmetic and that both keepalive timers run on a half-closed relay; does not establish the tracker's 60 s setting in the container, or that probes refresh its entry (the docs leave that to the host step).

`KEEPALIVE = (30, 30, 29)` gives 30 + 30×29 = 900 s. The mutant without the three timing options fails the keepalive test (`timeout 120 python3 t_m_notimings.py`, exit 1).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:59`, `devcontainer-config/cc-sni-proxy.py:236-239`, `$S/t_m_notimings.log`

---

## Claim 3: "soft limit to ask for, two per relay; the inherited 1,024 fills at about 500 relays" (with the GONE_CHECK and TCP_CLOSE comments)

**Location:** `devcontainer-config/cc-sni-proxy.py:60-62`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the limit raise, two descriptors per relay, the fill points, and that `socket` lacks `TCP_CLOSE` on this Python; does not establish that 8,192 is enough for real use (the commit says it is chosen, not measured).

- The code is `resource.setrlimit(resource.RLIMIT_NOFILE, (max(soft, min(DESCRIPTORS, hard)), hard))` (`:253`).
- The runs filled at 508 relays (limit 1,024) and 4,092 (limit 8,192, 8,191 descriptors in use).
- `hasattr(socket, 'TCP_CLOSE')` printed False.
- The proxy running here shows soft 1,024 and hard 1,048,576 in `/proc/<pid>/limits`.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:60-62`, `devcontainer-config/cc-sni-proxy.py:252-253`, `$S/out-pick-flood-600.txt`, `$S/out-pick-flood_raised-4500.txt`

---

## Claim 4: "one that closed fully answers a keepalive probe with a reset once its own kernel has dropped the socket, and that marks ours CLOSE" (whole `upload()` docstring; also `pump()`'s)

**Location:** `devcontainer-config/cc-sni-proxy.py:181-195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Linux on loopback with the shipped values, and a half-closed client surviving; does not establish anything about a client whose upload never finishes, where the loop is not reached.

- The loop is `while not (await asyncio.wait([download], timeout=GONE_CHECK))[0]:`, which raises when `TCP_INFO` reads `TCP_CLOSE` (`:197-199`).
- With the shipped timings, 300 fully closed clients were all released.
- A half-closed client waited through 90 quiet seconds and got its answer (`$S/host.txt`, exit 0).
- `pump()` has no `except`, so an `OSError` does reach the caller, as its docstring says.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `$S/timing.txt`, `$S/host.txt`

---

## Claim 5: "The event loop refers to a task only weakly, so hold each one here instead of relying on a socket or a timer that happens to lead back to it."

**Location:** `devcontainer-config/cc-sni-proxy.py:202-203`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that main drops such a relay on a collection and HEAD does not; does not establish that the set is necessary at HEAD (it is not, and research line 68 says so).

On main, the half-closed test fails after `gc.collect()` (`$S/t_m_today.log`, exit 1). With `RELAYS.add(task)` removed from HEAD, that test passes and only the fully-closed test fails (`$S/t_m_noset.log`, exit 1).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:202-210`, `$S/t_m_today.log`, `$S/t_m_noset.log`

---

## Claim 6: "Inside the try: a peer that reset at once has already left its socket closed."

**Location:** `devcontainer-config/cc-sni-proxy.py:234`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the closed-upstream case; does not establish that a test guards it (see Claim 21: none does).

With the socket-option block moved above the `try`, the task ends with `OSError(9, 'Bad file descriptor')` and "Task exception was never retrieved". I saw this only after adding a `gc.collect()` to the test (`python3 t_m_outside_gc.py Relay.test_an_upstream_already_gone…`, failed; the same change on `pick.py` passed). These two runs were printed to the terminal, not saved to a file; the scripts are in `$S`.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:233-244`, `$S/t_m_outside_gc.py`, `$S/t_pick_gc.py`

---

## Claim 7: FP-214 and FP-215 entries

**Location:** `docs/failure-patterns.md:357-358`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both symptoms on main, the cause and fix vocabulary, and that `415d50f6` carries both fixes; does not establish any loss in real use (research line 37 says none is on record).

Both faults reproduce on main (half-close and upstream-reset tests, `$S/t_m_today.log`). The vocabulary already had `artifact-lifecycle`, `lost-error` and `propagate-error`; the branch adds `hold-a-reference`.

**Evidence:** `docs/failure-patterns.md:44`, `docs/failure-patterns.md:71`, `docs/failure-patterns.md:125`, `$S/t_m_today.log`

---

## Claim 8: "a server that has not read everything by then and speaks before it does loses the rest. Accepted: without a proxy it loses the same bytes, sooner."

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Linux at both ends on loopback; does not establish what a non-Linux server's kernel does.

The condition is too wide. "Not read" is not enough: the upload must also be bigger than the server's kernel had room for. Where 2,000,070 bytes sat wholly unread in the server's kernel (direct connection, no proxy, 4 MB receive buffer), all 2,000,000 arrived after the reset. The no-proxy comparison itself holds (Claim 10c). Precise version: "a server whose kernel has not yet received everything by then, and which speaks first, loses the part not yet received."

**Evidence:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`, `$S/upload.log`

---

## Claim 9: "A burst of about 4,000 stops new connections until the clients are let go, about 100 seconds later. [observed]"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when a new connection is served again after a 4,500-client flood; does not establish timing for bursts spread over a longer period.

The doc's own table says "within 85 s of the last client's close" (`:59`), and commit 261fe453 says "about 85 seconds later". My run was refused at t=89 and served at t=99, with clients closed by t=12, so recovery came 77–87 s after the last close. 100 s fits only when counted from the start of the burst. Use one figure and name its starting point.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`, `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:59`, `$S/out-pick-flood_raised-4500.txt`

---

## Claim 10a: "for the 90 to 120 seconds until the check fires"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the time from a client's full close to release with the shipped values on loopback; does not establish timing where probes go unanswered (about 15 minutes, tagged inferred).

300 clients were sampled every 0.25 s. Releases came in two groups, 97.7–98.4 s and 130.4–130.9 s after the last close. The upper end is about 130 s, not 120. "Within about two minutes" in the guide is still fair.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:43-44`, `$S/timing.txt`

---

## Claim 10b: "The closed connection answers with a reset, and the server's kernel throws the unread part away."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Linux at both ends; does not establish the behaviour of other server systems, some of which may discard on reset.

The first half is right. The second is refuted: the server's kernel keeps what it already held, and the server can still read it. What is lost is the part that had not reached the server's kernel, still queued on the closing (proxy or client) side. Output with the proxy at HEAD, from `python3 ../upload2.py proxy ../pick.py 0`:

```
before speaking: unread in server kernel 128070 state 1
read first 65536 unread just before 62534 unread after the reset 62534 state 7
proxy pick.py arrived 128000 of 2000000 ConnectionResetError
```

The unread count is the same before and after the reset, and those bytes were then read. In a run that read nothing first, all 128,000 still arrived. With a 4 MB receive buffer and no proxy, all 2,000,000 arrived.

The line's stated condition ("the server has left some of it unread") is therefore also too wide: an upload that fits the server's receive buffer (about 128 KB at the start here) loses nothing. The real exposure is narrower than the doc says. The timings were shortened (keepalive 1 s, check 1 s, client linger 1 s).

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`, `$S/upload.log`, `$S/upload2.py`

---

## Claim 10c: "128,000 of 2,000,000 bytes arrived. With no proxy at all, the same client and server lose the same bytes … A client that only half-closed is not affected. Today's proxy keeps those bytes unless a collection drops the relay."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcomes with default buffers; does not establish the mechanism (10b) or other buffer sizes.

| Case | Bytes that arrived |
|---|---|
| HEAD, full close | 128,000 |
| No proxy, full close | 128,000 |
| Today's proxy, full close | 2,000,000 |
| HEAD, half-close | 2,000,000 |

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`, `$S/upload.log`

---

## Claim 11: "Older ones, the same on today's proxy … a side that has stopped reading while the other closes or resets … and a server that has closed or reset after its end of file while an idle client stays open."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the code paths on main and HEAD; does not establish it by a run (I did not reproduce these two cases).

`pump()` awaits `writer.drain()` before it reads again (`cc-sni-proxy.py:183-185`; the same lines sit inside a `try` on main), so a blocked write hides the other side's departure. Once `download` has finished on an end of file, `upload()` is still in `await pump(client_r, up_w)` (`:196`), and nothing looks at the upstream until the client writes.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`

---

## Claim 12: The "Measured" table

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:53-59`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one rerun of each row; does not establish the initial log-growth figures precisely, which vary from run to run.

| Row | My run |
|---|---|
| today, 600 | 600 of 600, always served |
| draft | 508, still refused at t=161 when the run ended; log 1.0 MB at first, then about 35 KB per 10–13 s |
| check at 1,024 | 508, served again 88–98 s after the close (doc: 91–104) |
| pick, 600 | 600 of 600, always served, no `Too many open files` |
| pick, 4,500 | 4,092, served again 77–87 s after the close; log 0.63 MB at first (doc: 1.1 MB) |

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:53-59`, `$S/out-today-flood-600.txt`, `$S/out-draft-flood-600.txt`, `$S/out-pick-flood-600.txt`, `$S/out-pick-flood_raised-600.txt`, `$S/out-pick-flood_raised-4500.txt`

---

## Claim 13: "the log grew by up to 6.7 MB a second, the proxy used a whole core, and connections already open slowed from 0.4 to 53 ms"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the trend over 43 s; does not establish the three peak figures, and latency was not measured.

With 23 waiting connections on a proxy full at 1,024, growth climbed steadily from 0.42 to 2.69 MB/s and CPU from 0.07 to 0.42 of a core in 43 s, still rising. That fits the claimed peaks and supports the guide's "megabytes of log a second". Blocker: a longer run was not made, to keep load modest.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`, `$S/full.txt`

---

## Claim 14: "The diff touches nothing between reading the hello and the `ALLOW` line." and "The log's line shapes are unchanged"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:76-77`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `parse_sni`, `Allowlist`, lookup, connect and the four log formats; does not establish the behaviour of the untouched code.

`handle()` on main and at HEAD is the same from `raw, hs = await asyncio.wait_for(` to the `log(f"ALLOW …` line. The changes are three lines before `orig = …` and everything after `ALLOW` (paraphrased — no quote available because the claim is about absence of change across the diff).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:207-232`

---

## Claim 15: The "Tests" table, and "A seventh test … starts the proxy with a soft limit of 1,024 and reads back 8,192"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:96-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which tests fail on each variant, over 1–3 runs each; does not establish the stated run counts (10, 3, 3, 5, 35), nor that the sixth test detects anything (Claim 21).

| Variant | Result here | Exit |
|---|---|---|
| today | four drafted tests plus the fully-closed test fail, 3 of 3 runs | 1 |
| no check (`draft.py`) | fully-closed fails; the limit test fails too, because this copy also lacks the limit | 1 |
| no keepalive timings | keepalive and fully-closed fail | 1 |
| no strong set | only fully-closed fails | 1 |
| no limit raise | only the limit test fails | 1 |
| pick | all pass: full suite once, class `Relay` 8 more times | 0 |

**Evidence:** `test/test_cc_sni_proxy.py:230-375`, `$S/t_m_today.log`, `$S/t_draft.log`, `$S/t_m_notimings.log`, `$S/t_m_noset.log`, `$S/t_m_nolimit.log`, `$S/t_pick.log`

---

## Claim 16: The appendix is runnable as printed, and "For the rows with the raised limit, change `1024:1024` to `1024:1048576`"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers running the extracted text unmodified and with the one stated edit; does not establish it under a shell whose own hard limit is below 1,048,576 or whose soft limit is low.

I extracted the block by script and ran it as `timeout 200 python3 ../flood.py ../<proxy>.py 600 170`. With the edit, the pick used 1,207 descriptors for 600 relays and 8,191 for 4,092, so the raised limit took effect.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:125-177`, `$S/out-pick-flood_raised-600.txt`, `$S/out-pick-flood_raised-4500.txt`

---

## Claim 17a: The host-step script works with local stand-ins and prints `PASS`; `192.0.2.1:443` reached the real proxy

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:182-234`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's logic, its restoring of the hosts file, and the steering of `192.0.2.1`; does not establish the `docker exec` line, root's writes to the real `/etc/hosts`, or the tracker's behaviour.

- With the ports, hosts file, name and user switch replaced, it ran with exit 0, printed `PASS: the late answer arrived`, and restored the file. It also prints one progress line ("half-closed; the server stays quiet for 90 s") that the description leaves out.
- The real log's line 523 shows `ALLOW sni=console.anthropic.com -> 160.79.104.10:443 orig_dst=192.0.2.1:443`.
- `console.anthropic.com` is in `devcontainer-config/egress/base.txt:78`.
- By reading, a lost answer takes 1 + 90 + 30 s, matching "about two minutes".

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:187-232`, `$S/host.txt`, `/run/cc-sni-proxy/proxy.log:523`

---

## Claim 17b: "On a container built before this change it should print `FAIL`. [inferred]"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:185`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the reasoning; does not establish the old proxy's result under the real firewall.

It depends on the connection tracker forgetting the quiet flow, or on a collection happening within the 90 s. Verifying it needs the block run in a real container with the old proxy. The doc tags it as inferred.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:185`

---

## Claim 18: "The present log, ten hours and 544 connections long, holds one … after 3,000 lines the old proxy would still have shown none 3 to 10 times in 100."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:236`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the log's counts at about the time of writing and the arithmetic; does not establish that warnings arrive independently, which the estimate assumes.

The log starts at 2026-12-22T15:49:07, and its 544th `ALLOW` line is at 01:38:36, 9.8 hours later. It holds one "Task was destroyed" line, naming `handle()`. e^(−3000/850) = 0.03 and e^(−3000/1280) = 0.10. The 850 to 1,280 range is in the earlier research doc.

**Evidence:** `/run/cc-sni-proxy/proxy.log:304`, `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:100`

---

## Claim 19: "The runtime log digest … counts such `FAIL` lines as a dead pinned address and does not show the words"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how `rt_section` sorts well-formed `FAIL` lines; does not establish the digest's output on a real full-proxy log.

This is true for an exact name whose address is pinned: `else if ((name SUBSEP ip) in pin) c = "pinned"`. Two other outcomes exist: `else if (!(name in named)) c = "no-pin"` for names under a `.zone` entry, and `else c = "unpinned"`, which the digest calls "the trigger". Precise version: "counts such lines as address failures, for most names a dead pinned address".

**Evidence:** `scripts/lib/runtime-log.sh:86-98`

---

## Claim 20: The guide's "Held connections" paragraph and the two troubleshooting rows

**Location:** `guides/cc-isolated-usage.md:1185-1199`, `guides/cc-isolated-usage.md:1218-1219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the timing, the capacities, both log forms, recovery by itself, and what a restart does; does not establish running `sudo init-firewall.sh` (not run).

- Release took 98–131 s ("about two minutes"), with capacities of 8,192 and 1,024 and filling at 4,092 relays.
- A failed upstream connect logs the error followed by `(name unresolvable, or address not admitted by the ipset)` (`cc-sni-proxy.py:230`), which matches "wrongly blames the name or the address".
- `os.O_TRUNC` (`:297`) empties the log, and `stop_prior` ends the old process.
- "See the next row" does point at the adjacent row, and the "SNI filtering" heading exists at `:1095`.

**Evidence:** `guides/cc-isolated-usage.md:1185-1219`, `devcontainer-config/cc-sni-proxy.py:223-231`, `devcontainer-config/cc-sni-proxy.py:266-297`, `$S/timing.txt`, `$S/out-pick-flood_raised-4500.txt`

---

## Claim 21: "test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error"

**Location:** `test/test_cc_sni_proxy.py:359`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether this test fails when the behaviour it names is removed; does not affect the proxy code, which behaves correctly (Claim 6).

The test cannot fail on the fault it names. I moved the socket-option block above the `try`, so the error escapes `handle()`, and the test still passed. It passed in the full suite (`timeout 120 python3 t_m_outside.py`, exit 0, 21 OK), in 8 of 8 runs alone, and in 5 of 5 under `-X dev`.

An escaped task exception reaches the loop's handler only when the finished task is collected. The harness checks `self.assertEqual(unhandled, [])` (`test_cc_sni_proxy.py:272`) before that happens. With `gc.collect()` added just before that line, the test fails on the mutant with `OSError(9, 'Bad file descriptor')` and still passes on HEAD.

The same gap weakens the `relay()` docstring, "Fails if anything reached the loop's exception handler": literally true, but an escaped `handle()` error usually has not reached it yet.

**Evidence:** `test/test_cc_sni_proxy.py:245-274`, `test/test_cc_sni_proxy.py:359-373`, `$S/t_m_outside.log`, `$S/m_outside.py`, `$S/t_m_outside_gc.py`

---

## Claim 22: Commit messages on the branch

**Location:** commits 54e13063, 881d6dd2, 415d50f6, 288589ea, 899c1ebc, 261fe453, 6adfd0d1
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the capacity and recovery figures, the unchanged name check, and the listed doc edits; does not establish 261fe453's "whole core" and "6.7 MB a second" (Claim 13).

- 261fe453: "a burst of 600 causes no gap, and one of about 4,000 clears about 85 seconds later" matches my runs, and the diff corrects the module docstring as it says.
- 415d50f6: "about 500 gone clients now stops new connections" was true at that commit; 261fe453 supersedes it.
- 6adfd0d1: the listed edits (`python3 -I -`, FP split, guide limit) are present.

**Evidence:** `$S/out-pick-flood_raised-600.txt`, `$S/out-pick-flood_raised-4500.txt`, `$S/out-pick-flood-600.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 10b** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`): the server's kernel does not throw the unread part away. It keeps what it had received; what is lost is the part not yet received. An upload that fits the server's receive buffer loses nothing.
  - Evidence: "The closed connection answers with a reset, and the server's kernel throws the unread part away."
  - Severity: Low (it overstates the harm; the accepted residual is narrower). Confidence: High. Legibility-target: for-author.
- **Claim 21** (`test/test_cc_sni_proxy.py:359`): the test passes with the behaviour it names removed. A `gc.collect()` before line 272 makes it fail as intended.
  - Evidence: "def test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error(self):"
  - Severity: Medium (a guard that cannot fail; the shipped code is correct). Confidence: High. Legibility-target: for-author.

### Stale
None.

### Mostly Accurate
All four: Severity Low, Confidence High (Medium for Claim 19), Legibility-target for-author.
- **Claim 8** (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`): say "not yet received by the server's kernel", not "has not read".
  - Evidence: "a server that has not read everything by then and speaks before it does loses the rest."
- **Claim 9** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`): "about 100 seconds later" disagrees with the table and the commit (85 s after the last close).
  - Evidence: "stops new connections until the clients are let go, about 100 seconds later. [observed]"
- **Claim 10a** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`): the upper end measured about 131 s, not 120.
  - Evidence: "for the 90 to 120 seconds until the check fires"
- **Claim 19** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:237`): names under a `.zone` entry count as `no-pin`, not as a dead pinned address.
  - Evidence: "counts such `FAIL` lines as a dead pinned address and does not show the words"

### Unverifiable
- **Claim 13** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`): needs a run longer than 43 s at full load, plus a latency probe; the trend agrees with it.
- **Claim 17b** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:185`): needs the host block run on a container with the old proxy.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format covering the checkable claims in the diff.
- **Answered:** the named proxy comments, tests, guide text, research, plan, pre-mortem, appendix, FP entries and commit messages. I read the plan doc and found no wrong claim in it, so it has no entry.
- **Out of scope:** whether the design is right, and the residual risks the brief lists as accepted. Claims 8 and 10b concern only the text about the upload loss.
- **Escalate:**
  - Claim 21 is the one to fix before the offer; it is a one-line test change.
  - The skill asks for confirmed fabrications to be added to `docs/reviews/hallucination-patterns.md`. I changed no file, as instructed. Claim 10b (an invented kernel behaviour) is a possible entry, for you to judge.
