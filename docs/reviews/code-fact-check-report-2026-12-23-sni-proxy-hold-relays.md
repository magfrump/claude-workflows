# Code Fact-Check Report

**Repository:** claude-workflows (branch fix/sni-proxy-hold-relays)
**Commit:** e347e3d3
**Replication:** k=3
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` plus the branch's commit messages
**Checked:** 2026-12-23
**Total claims checked:** 30
**Summary:** 15 verified, 8 mostly accurate, 0 stale, 4 incorrect, 3 unverifiable

Merged from the three replicate reports beside this file (r1, r2, r3), most severe verdict wins. Run commands, paths and captured output are in each replicate's own provenance section. Pass 1's report (commit 899c1ebc) is in this file's git history.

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "does not establish that ended means every byte reached the server"

*(from replicate 3, its claim 1)*

---

## Claim 2: "idle s, interval s, probes: under conntrack's 60 s for a half-closed flow; ~15 min in all"

**Location:** `devcontainer-config/cc-sni-proxy.py:59`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and this container's close-wait timeout; does not establish that probes refresh the tracker entry through the real firewall.

`KEEPALIVE = (30, 30, 29)` gives 30 + 29 × 30 = 900 s. `/proc/sys/net/netfilter/nf_conntrack_tcp_timeout_close_wait` reads 60 (`cat`, terminal only).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:59`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1+r2+r3: "does not establish that probes keep a real tracker entry alive" (the host step)

*(from replicate 1, its claim 2)*

---

## Claim 3: "soft limit to ask for, two per relay; the inherited 1,024 fills at about 500 relays"

**Location:** `devcontainer-config/cc-sni-proxy.py:62`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the inherited limit, the fill point and the raised limit; does not establish behaviour where the hard limit is below 8,192, beyond reading the `min()`.

- The running proxy's `/proc/<pid>/limits` shows soft 1024 and hard 1048576.
- A 1,024 limit filled at 508 relays, and 8,192 filled at 4,092.
- The setter is `(max(soft, min(DESCRIPTORS, hard)), hard)` (`:253`), so it never lowers the limit.

Command: `bash run.sh` (runs `timeout 200 python3 ../flood.py ../pick.py 600 125` and variants), cwd P2.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:252-253`, `P2/fa/out.txt`, `P2/f45/out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2+r3: "does not establish that 8,192 is enough for real use"

*(from replicate 1, its claim 3)*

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1+r3: "does not establish anything for a client whose upload never finishes"; r1 verdicted pump() and upload() apart, both Verified

*(from replicate 3, its claim 4)*

---

## Claim 5: "The event loop refers to a task only weakly, so hold each one here"

**Location:** `devcontainer-config/cc-sni-proxy.py:202-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the loss on `today` and its absence on `pick`; does not establish that the set alone is what prevents it, since `noset` also passes the half-close test, as the research doc says.

`today` fails the half-close test in 3 of 3 runs. `RELAYS.add(task)` and `task.add_done_callback(RELAYS.discard)` (`:209-210`) hold and release the task.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:202-210`, `FC2/tests-today.txt`, `FC2/tests-noset.txt` (R1)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1+r2+r3: the set is not needed at HEAD for the half-close test, as the research doc says

*(from replicate 2, its claim 5)*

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1+r2+r3: "does not establish that a test guards it"

*(from replicate 3, its claim 6)*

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1+r2+r3: "does not establish any loss in real use"

*(from replicate 3, its claim 7)*

---

## Claim 8: test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error

**Location:** `test/test_cc_sni_proxy.py:359-373`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's power to detect the named fault on Python 3.11; the proxy's own behaviour is right (claim 7).

The name says an unhandled error would be caught, but it is not:
- With the socket options moved outside the `try`, `handle()` does end with an unhandled `OSError(9, 'Bad file descriptor')`, and the test passes in every run.
- With a `gc.collect()` added after `await self.held(0)` (`:372`), the same mutation fails in every run and HEAD still passes.

The finished task sits in a reference cycle, through its exception's traceback and the `task` local in `handle()`, so the error is reported only at a collection.

**Finding.**
- Evidence: `            await self.held(0)` (`test/test_cc_sni_proxy.py:372`)
- Severity: Medium
- Confidence: High
- Legibility-target: for-author

Command: `bash six.sh > six.txt`, cwd P2.

**Evidence:** `test/test_cc_sni_proxy.py:359-373`, `P2/six.txt`

**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect

**Replicate annotations:** r1+r2+r3: the proxy code itself is right; a gc.collect() before the assertion fixes the test

*(from replicate 1, its claim 22b)*

---

## Claim 9: "Fails if anything reached the loop's exception handler."

**Location:** `test/test_cc_sni_proxy.py:246-247`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper on Python 3.11; I did not run a newer Python.

It fails only if the error arrived *before* `self.assertEqual(unhandled, [])` (`:272`). An exception that escapes `handle()` arrives later. On 3.11 it is reported only when the finished task is collected, and the helper forces no collection.

With `except OSError` changed so it never matches, all 21 tests still pass (4 of 4 runs, one of them captured). Precise version: "…reached the handler by the end of the scenario; an error that escaped `handle()` shows only after a collection."

Command: `bash six.sh > six.txt`, cwd P2.

**Evidence:** `test/test_cc_sni_proxy.py:245-274`, `P2/six.txt`

**Replicate verdicts:** r1=Mostly accurate · r2=covered in the claim above · r3=covered in the claim above

**Replicate annotations:** r1: "the suite passes with except OSError disabled"; r2: "too broad for any error raised in a handle() task"; r3: "literally true"

*(from replicate 1, its claim 22a)*

---

## Claim 10: The other five Relay tests and the Splice limit test fail without the behaviour they name

**Location:** `test/test_cc_sni_proxy.py:230-232`, `:292-357`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the variants listed; does not isolate each reset direction in its own mutation (both were shown failing on `today` only).

| Variant | Failing tests |
|---|---|
| `today` | the four drafted, the fully-closed, the limit test |
| `draft` | fully-closed |
| `notimings` | keepalive and fully-closed |
| `noset` | fully-closed |
| `nolimit` | the limit test |
| `pick` | none, 5 runs, 21 tests each |

This matches the research doc's "Tests" rows (`:98-104`). I ran fewer repeats than the 10 and 35 it reports.

**Evidence:** `test/test_cc_sni_proxy.py:230-357`, `FC2/tests-*.txt` (R1)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1+r2+r3: "does not reproduce the stated run counts (10, 3, 3, 5, 35)"

*(from replicate 2, its claim 9)*

---

## Claim 11: "The names the tests patch … were stubbed into the copies that lack them, so that each fails on behaviour. [observed]"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:94`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "each"; does not affect the table's rows, which are right.

The sixth Relay test (upstream already gone) fails on no row of the doc's own table and on none of my eight variants. Two related statements carry the same gap:
- The plan says the section "lists each case and what it fails on" (`plan-2026-12-23-sni-proxy-hold-relays.md:18`). The sixth case is not listed.
- Commit 881d6dd2's subject is "the proxy's relay cases, failing on today's proxy". It adds six cases, and the sixth passes on `today`.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:94-104`, `docs/working/plan-2026-12-23-sni-proxy-hold-relays.md:18`, `FC2/tests-today.txt` (R1)

**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=—

**Replicate annotations:** r1: the same gap, cited at plan:18; r3: under its Tests claim, "nor that the sixth test detects anything"

*(from replicate 2, its claim 10)*

---

## Claim 12: "The closed connection answers with a reset, and the server's kernel throws the unread part away."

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

**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Incorrect

**Replicate annotations:** r2: "does not establish the amounts on a real network path"; r3: "some [other systems] may discard on reset"; r1: "Confidence is medium because one case is a universal claim"

*(from replicate 3, its claim 10b)*

---

## Claim 13: "128,000 of 2,000,000 bytes arrived. With no proxy at all, the same client and server lose the same bytes … A client that only half-closed is not affected. Today's proxy keeps those bytes unless a collection drops the relay."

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

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified

**Replicate annotations:** none

*(from replicate 3, its claim 10c)*

---

## Claim 14: "It starts only after the proxy has passed on the client's whole upload and its end of file."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what is still in the proxy process when the check starts; does not establish any byte loss from it (none was seen).

`pump()` returns once `drain()` and `write_eof()` return (`cc-sni-proxy.py:185-187`). asyncio lets up to its 64 KiB high-water mark stay in its own buffer at that point, with the end of file queued behind it. In R5 the check began with 43,392 bytes still in the proxy process, and the relay was then released. Those bytes still arrived, because `close()` flushes the buffer.

Precise version: "starts only after the proxy has read the client's whole upload and handed on all but at most 64 KiB; closing still sends the rest". R5 set a smaller socket send buffer to make this easy to reach.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `FC2/upl2.out` (R5)

**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=—

**Replicate annotations:** r2: "does not establish any byte loss from it (none was seen)"

*(from replicate 2, its claim 12)*

---

## Claim 15: "for the 90 to 120 seconds until the check fires"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the time from a client's full close to release with the shipped values on loopback; does not establish timing where probes go unanswered (about 15 minutes, tagged inferred).

300 clients were sampled every 0.25 s. Releases came in two groups, 97.7–98.4 s and 130.4–130.9 s after the last close. The upper end is about 130 s, not 120. "Within about two minutes" in the guide is still fair.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:43-44`, `$S/timing.txt`

**Replicate verdicts:** r1=Verified (compound) · r2=— · r3=Mostly accurate

**Replicate annotations:** r2: "does not establish the 90 to 120 s window for this case"

*(from replicate 3, its claim 10a)*

---

## Claim 16: "a server that has not read everything by then and speaks before it does loses the rest. Accepted: without a proxy it loses the same bytes, sooner."

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Linux at both ends on loopback; does not establish what a non-Linux server's kernel does.

The condition is too wide. "Not read" is not enough: the upload must also be bigger than the server's kernel had room for. Where 2,000,070 bytes sat wholly unread in the server's kernel (direct connection, no proxy, 4 MB receive buffer), all 2,000,000 arrived after the reset. The no-proxy comparison itself holds (Claim 10c). Precise version: "a server whose kernel has not yet received everything by then, and which speaks first, loses the part not yet received."

**Evidence:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`, `$S/upload.log`

**Replicate verdicts:** r1=Verified · r2=same problem noted under its 11a · r3=Mostly accurate

**Replicate annotations:** r1: "does not establish the connection-tracker story (3)"; a server silent for 330 s still got every byte

*(from replicate 3, its claim 8)*

---

## Claim 17: The "Measured" table

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:53-59`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one repeat of all five rows, run side by side; does not establish behaviour under real traffic.

| Row | Doc | My run |
|---|---|---|
| today, 600 | never stopped, one warning per dropped relay | never stopped, 601 warnings |
| draft | 508, not within 170 s | 508, not within 170 s |
| check at 1,024 | 508, served again after 91 to 104 s | 508, between about 89 and 99 s |
| pick, 600 | never stopped | never stopped |
| pick, 4,500 | 4,092, within 85 s of last close | 4,092, between about 77 and 90 s |

The steady growth was about 3.5 KB/s in every full run. The first-seconds figures vary by run: my draft run wrote 1.15 MB at once where the doc says "hundreds of KB", and my 4,500-client run wrote 0.91 MB where it says 1.1 MB.

**Evidence:** `FC2/fl/*/out.txt` (R3)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2+r3: the first-seconds log figures vary by run (0.6 to 1.2 MB seen)

*(from replicate 2, its claim 13)*

---

## Claim 18: "A burst of about 4,000 stops new connections until the clients are let go, about 100 seconds later."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 4,500-client loopback burst; does not establish timing under other loads.

The doc's own table says `within 85 s of the last client's close` (`:59`), and commit 261fe453 says about 85 seconds. In my run service was back between 78 and 89 s after the last close. The 91 to 104 s range belongs to the 1,024-limit row. Precise version: "about 85 seconds later".

Command: `timeout 200 python3 ../flood8k.py ../pick.py 4500 125`, cwd P2/f45.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:57-59`, `P2/f45/out.txt`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate

**Replicate annotations:** none

*(from replicate 1, its claim 11)*

---

## Claim 19: "A full proxy is worse than the 3.5 KB/s suggests. … The cause is how Python retries a failed accept."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism and megabytes-a-second growth; does not establish the exact peak figures (claim 14b).

- `_accept_connection` in `/usr/lib/python3.11/asyncio/selector_events.py` does not return on EMFILE. Inside `for _ in range(backlog)` it logs, then schedules `self.call_later(constants.ACCEPT_RETRY_DELAY, self._start_serving, …)` on each pass, so retries multiply.
- With 23 waiting connections the log grew steadily, reaching 3.64 MB/s and 56% of a core at 64 s. It stopped once those 23 connections had drained.

Command: `timeout 110 python3 rush.py > rush.txt`, cwd P2.

**Evidence:** `P2/rush.txt`

**Replicate verdicts:** r1=Verified · r2=Unverifiable (compound) · r3=Unverifiable (compound)

**Replicate annotations:** r2: "The stated cause is right"; r1+r2+r3: megabytes a second supported

*(from replicate 1, its claim 14a)*

---

## Claim 20: "up to 6.7 MB a second, the proxy used a whole core, and connections already open slowed from 0.4 to 53 ms"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the three peak figures only; the trend is consistent with them.

My run peaked lower, at about 3.6 MB/s and 0.56 of a core, before the backlog drained. I did not measure latency on open connections. The figures are attributed to the performance review, which I was told not to read. Checking them needs that review's probe.

Command: as claim 14a.

**Evidence:** `P2/rush.txt`

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable

**Replicate annotations:** r1+r2+r3: the trend is consistent with the peaks

*(from replicate 1, its claim 14b)*

---

## Claim 21: "Older ones, the same on today's proxy … a side that has stopped reading while the other closes or resets … and a server that has closed or reset after its end of file while an idle client stays open."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the code paths on main and HEAD; does not establish it by a run (I did not reproduce these two cases).

`pump()` awaits `writer.drain()` before it reads again (`cc-sni-proxy.py:183-185`; the same lines sit inside a `try` on main), so a blocked write hides the other side's departure. Once `download` has finished on an end of file, `upload()` is still in `await pump(client_r, up_w)` (`:196`), and nothing looks at the upstream until the client writes.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified

**Replicate annotations:** r1+r2+r3: "checked by reading only"

*(from replicate 3, its claim 11)*

---

## Claim 22: "So the pick is worse than today in one case: about 4,000 fully closed clients with open servers …"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:63`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the word "one"; the burst case itself is right (claim 13).

There is a second case, which the branch's own docs state elsewhere. Live half-closed clients waiting on servers that never answer are now held without limit, where today a collection drops them. Pre-mortem story 2 calls this `"All outside access stopped and stayed stopped…"` (`pre-mortem…:20`). Line 46 compares it with today only for clients that have *not* half-closed. Precise version: "worse in two cases", naming that one.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:46`, `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:20`, `devcontainer-config/cc-sni-proxy.py:197`

**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection

**Replicate annotations:** r1: "This bears on the owner's decision"

*(from replicate 1, its claim 15)*

---

## Claim 23: "The diff touches nothing between reading the hello and the `ALLOW` line." and "The log's line shapes are unchanged"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:76-77`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `parse_sni`, `Allowlist`, lookup, connect and the four log formats; does not establish the behaviour of the untouched code.

`handle()` on main and at HEAD is the same from `raw, hs = await asyncio.wait_for(` to the `log(f"ALLOW …` line. The changes are three lines before `orig = …` and everything after `ALLOW` (paraphrased — no quote available because the claim is about absence of change across the diff).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:207-232`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified

**Replicate annotations:** r2: "does not re-review the untouched check itself"

*(from replicate 3, its claim 14)*

---

## Claim 24: "The present log, ten hours and 544 connections long, holds one … after 3,000 lines the old proxy would still have shown none 3 to 10 times in 100."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:236`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the log's counts at about the time of writing and the arithmetic; does not establish that warnings arrive independently, which the estimate assumes.

The log starts at 2026-12-22T15:49:07, and its 544th `ALLOW` line is at 01:38:36, 9.8 hours later. It holds one "Task was destroyed" line, naming `handle()`. e^(−3000/850) = 0.03 and e^(−3000/1280) = 0.10. The 850 to 1,280 range is in the earlier research doc.

**Evidence:** `/run/cc-sni-proxy/proxy.log:304`, `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:100`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1+r3: assumes warnings arrive independently

*(from replicate 3, its claim 18)*

---

## Claim 25: The appendix is runnable as printed, and "For the rows with the raised limit, change `1024:1024` to `1024:1048576`"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:127`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script extracted verbatim, and that single edit; does not establish it under a shell whose own descriptor limit is low.

It runs as printed and exits 0. The string occurs exactly once, and the edit gives the raised limit (4,092 relays). Missing qualifier: the printed command opens 600 clients, so the last row also needs `4500` in place of `600`.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:127-177`, `FC2/fl/*/out.txt` (R3)

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified

**Replicate annotations:** r1+r2+r3: not established from a shell with a low descriptor limit

*(from replicate 2, its claim 19)*

---

## Claim 26: The host-step script works with local stand-ins and prints `PASS`; `192.0.2.1:443` reached the real proxy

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2+r3: the script also prints a progress line the text does not mention

*(from replicate 3, its claim 17a)*

---

## Claim 27: The host step passes through the real steering rule, and prints FAIL on an older container

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:181-185`, `:234`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the live-container legs only.

This needs root in a live container, and I was barred from sending traffic to the running proxy. The preconditions read correctly:
- `console.anthropic.com` is on the base list (`devcontainer-config/egress/base.txt:78`).
- Loopback output is accepted: `iptables -A OUTPUT -o lo -j ACCEPT` (`devcontainer-config/init-firewall.sh:1090`).

The doc already tags the FAIL prediction `[inferred]`.

**Evidence:** `devcontainer-config/egress/base.txt:78`, `devcontainer-config/init-firewall.sh:1090`

**Replicate verdicts:** r1=Unverifiable · r2=— · r3=Unverifiable

**Replicate annotations:** none

*(from replicate 1, its claim 18b)*

---

## Claim 28: "The runtime log digest … counts such FAIL lines as a dead pinned address and does not show the words"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the digest's classification code; I did not run the digest.

The digest sorts by name and original address only:
- `if (!(name in named)) c = "no-pin"`
- `else if ((name SUBSEP ip) in pin) c = "pinned"`
- otherwise `c = "unpinned"`

So a dead pin is reported only when the address is among the name's pins. A name under a zone entry counts as `no-pin`, and a drifted address as `unpinned`, which is the digest's own trigger. "Does not show the words" is right for `FAIL` lines. The accept tracebacks go under "other" lines, of which the first five are printed.

**Evidence:** `scripts/lib/runtime-log.sh:60-112`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate

**Replicate annotations:** r1: the accept tracebacks go under "other" lines, of which the first five are printed

*(from replicate 1, its claim 20)*

---

## Claim 29: "Held connections" and the two troubleshooting rows

**Location:** `guides/cc-isolated-usage.md:1185-1199`, `:1218-1219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers, both log shapes, recovery, log growth and the restart's effect on the log; does not establish recovery time in real use.

- The two-minute notice, the limit at about 4,000 connections, and self-recovery match claim 13.
- Both log shapes appeared: the traceback, and `FAIL sni=localhost … [Errno 24] Too many open files (name unresolvable, …`.
- Megabytes a second is claim 14a.
- A restart empties the log through `os.O_TRUNC` (`devcontainer-config/cc-sni-proxy.py:297`) and ends the old proxy with `SIGTERM` (`:276`).

Command: as claims 13 and 14a.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:266-297`, `P2/fd/out.txt`, `P2/rush.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2+r3: "does not establish that the restart works in a live container"

*(from replicate 1, its claim 21)*

---

## Claim 30: Commit messages: "the proxy's relay cases, failing on today's proxy" (881d6dd2), and the figures in 415d50f6 and 261fe453

**Location:** commit `881d6dd2` (subject line)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 881d6dd2's subject and the capacity figures of the other two; the 6.7 MB/s figure is claim 14b.

At 881d6dd2 all six cases do fail, but two fail only because a name is missing: `AttributeError … no attribute 'RELAYS'` and `'KEEPALIVE'`. With the names stubbed, the fully-closed case fails on behaviour and the already-gone case passes on today's proxy. The figures in 415d50f6 and 261fe453 match claims 11 and 13.

Command: `timeout 100 python3 v/c1/test/test_cc_sni_proxy.py`, cwd P2 (terminal only); the stubbed runs are in `P2/tests.txt`.

**Evidence:** `P2/tests.txt`, `P2/v/c1/test/test_cc_sni_proxy.py`

**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect (compound) · r3=Verified

**Replicate annotations:** r2 filed the 881d6dd2 subject under its claim 10; "No action needed in history" (r1)

*(from replicate 1, its claim 23)*

---

## Claims Requiring Attention

### Incorrect
- **Claim 8**: test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error
- **Claim 11**: "The names the tests patch … were stubbed into the copies that lack them, so that each fails on behaviour. [observed]"
- **Claim 12**: "The closed connection answers with a reset, and the server's kernel throws the unread part away."
- **Claim 30**: Commit messages: "the proxy's relay cases, failing on today's proxy" (881d6dd2), and the figures in 415d50f6 and 261fe453

### Stale
- None.

### Mostly Accurate
- **Claim 9**: "Fails if anything reached the loop's exception handler."
- **Claim 14**: "It starts only after the proxy has passed on the client's whole upload and its end of file."
- **Claim 15**: "for the 90 to 120 seconds until the check fires"
- **Claim 16**: "a server that has not read everything by then and speaks before it does loses the rest. Accepted: without a proxy it loses the same bytes, sooner."
- **Claim 18**: "A burst of about 4,000 stops new connections until the clients are let go, about 100 seconds later."
- **Claim 22**: "So the pick is worse than today in one case: about 4,000 fully closed clients with open servers …"
- **Claim 25**: The appendix is runnable as printed, and "For the rows with the raised limit, change `1024:1024` to `1024:1048576`"
- **Claim 28**: "The runtime log digest … counts such FAIL lines as a dead pinned address and does not show the words"

### Unverifiable
- **Claim 19**: "A full proxy is worse than the 3.5 KB/s suggests. … The cause is how Python retries a failed accept."
- **Claim 20**: "up to 6.7 MB a second, the proxy used a whole core, and connections already open slowed from 0.4 to 53 ms"
- **Claim 27**: The host step passes through the real steering rule, and prints FAIL on an older container

## Escalations

- The upstream-already-gone test should be fixed before the merge is offered (`test/test_cc_sni_proxy.py:359`; r1, r2, r3; addressee: orchestrator).

## Verdict stability

30 clusters, 23 in full agreement among the replicates that reported them, 7 not: claim 12 (Verified (compound), Incorrect, Incorrect), claim 14 (Verified (compound), Mostly accurate, —), claim 15 (Verified (compound), —, Mostly accurate), claim 16 (Verified, same problem noted under its 11a, Mostly accurate), claim 19 (Verified, Unverifiable (compound), Unverifiable (compound)), claim 25 (Verified, Mostly accurate, Verified), claim 30 (Mostly accurate, Incorrect (compound), Verified). Agreement rate 77%. Most splits are one replicate judging a sentence whole that another took apart.
