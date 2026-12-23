# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-sni-proxy-hold-relays (branch fix/sni-proxy-hold-relays)
**Commit:** e347e3d3
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` plus the branch's commit messages
**Checked:** 2026-12-23
**Total claims checked:** 23
**Summary:** 15 verified, 4 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

**Provenance for every `executed` claim.** Working directory `FC2` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/fc2`. Runs took place 2026-12-23 03:15 to 03:24 -0800, on loopback, against copies of the proxy, with Python 3.11.2. Nothing I started is still running, and the worktree is unchanged.

| ID | Command (cwd FC2) | Exit | Output |
|---|---|---|---|
| R1 | `timeout 120 python3 v/<variant>/test/test_cc_sni_proxy.py` (3 runs each, `pick` 5) | not captured; the unittest result line was | `FC2/tests-<variant>.txt` |
| R2 | `timeout 60 python3 v/<variant>/test/{test_cc_sni_proxy,gc_test}.py Relay.test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error` | 0 or 1, in the file | `FC2/gone.out` |
| R3 | `timeout 260 python3 flood1024.py\|flood8k.py v/<variant>/devcontainer-config/cc-sni-proxy.py N 170` (the appendix verbatim, and with its one documented edit) | 0 | `FC2/fl/<variant>-<limit>-<N>/out.txt` |
| R4 | `timeout 40 python3 upl.py direct\|<proxy> SIZE PREREAD speak\|quiet` | not captured | `FC2/upl.out` (the first three `direct` runs were only printed to the terminal) |
| R5 | `timeout 40 python3 upl2.py <pick> 240000 0 quiet` | 0 | `FC2/upl2.out` |
| R6 | `timeout 170 python3 hoststand.py FC2 <pick>` | 0 | `FC2/host.out` |
| R7 | `timeout 60 python3 full_run.py\|full_run2.py <pick> 600 20` | not captured | `FC2/full.out`, `FC2/full2.out` |

Variants:
- `pick`: HEAD.
- `today`: main, with the patched names stubbed.
- `draft`: no gone-check.
- `notimings`: no keepalive timings.
- `noset`: no `RELAYS.add`.
- `nolimit`: no `setrlimit`.
- `outside`: the socket options set outside the `try`.
- `swallow`: `except OSError` replaced by `except KeyError`.

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "splices bytes in both directions until both sides have ended, a side still being read or written resets, or a client that has finished sending is gone"

**Location:** `devcontainer-config/cc-sni-proxy.py:21-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three endings on loopback; does not establish that `ended` means every byte reached the server (Claims 11 and 12).

The endings come from `await asyncio.gather(upload(client_r, up_w, client_sock, download), download)` and `except OSError:` (`cc-sni-proxy.py:242-243`), then `w.close()` on both sides (`:246-248`). The two reset tests and the fully-closed test pass on `pick` and fail on `today`.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:207-248`, `FC2/tests-pick.txt`, `FC2/tests-today.txt` (R1)

---

## Claim 2: "under conntrack's 60 s for a half-closed flow; ~15 min in all"

**Location:** `devcontainer-config/cc-sni-proxy.py:59`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the constants and this kernel's timeout; does not establish that probes keep a real tracker entry alive (the host step's job).

`KEEPALIVE = (30, 30, 29)` (`:59`) gives 30 + 29 × 30 = 900 s. `net.netfilter.nf_conntrack_tcp_timeout_close_wait` reads 60 here (paraphrased — no quote available because it is a sysctl value, not a source file).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:59`

---

## Claim 3: "netinet/tcp.h; not exposed by the socket module" / "the inherited 1,024 fills at about 500 relays"

**Location:** `devcontainer-config/cc-sni-proxy.py:61-62`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Python 3.11.2 and the inherited limit; does not establish that 8,192 suits real load.

`TCP_CLOSE = 7` (`:61`): `hasattr(socket, 'TCP_CLOSE')` is False (terminal output only). The running proxy's limits are soft 1,024 and hard 1,048,576. A copy held to 1,024 filled at 508 relays, and at the raised limit at 4,092.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:61-62`, `:252-253`, `FC2/fl/pick-1024-600/out.txt`, `FC2/fl/pick-8k-4500/out.txt` (R3)

---

## Claim 4: `pump()` and `upload()` docstrings

**Location:** `devcontainer-config/cc-sni-proxy.py:181-182`, `:191-195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers error propagation, CLOSE_WAIT for a half-closed client, and CLOSE after a full close; does not establish behaviour when probes are dropped.

`pump()` has no `except`, so an `OSError` reaches `handle()`. The check is `client_sock.getsockopt(socket.IPPROTO_TCP, socket.TCP_INFO, 1)[0] == TCP_CLOSE` (`:198`). With shipped values, fully closed clients were released about 90 to 130 s after closing. A half-closed client still got its answer after 90 quiet seconds (R6).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `FC2/fl/pick-8k-600/out.txt`, `FC2/host.out` (R3, R6)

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

---

## Claim 6: "Inside the try: a peer that reset at once has already left its socket closed."

**Location:** `devcontainer-config/cc-sni-proxy.py:234`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment's mechanism; does not establish that a test guards it (it does not, Claim 8).

With the options moved outside the `try`, `handle()` dies with `OSError(9, 'Bad file descriptor')`, visible once a collection is forced.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:233-244`, `FC2/gone.out` (R2)

---

## Claim 7: FP-214 and FP-215

**Location:** `docs/failure-patterns.md:357-358`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both symptoms on `today`, the ref and the ID; does not establish that either was seen as a lost answer in use.

Both entries cite `ref:415d50f6`, which is the fix commit. Main has no FP-214 or later. `today` fails both matching tests. `hold-a-reference` was added to the fix vocabulary (`:125`), and `artifact-lifecycle` was already a listed cause.

**Evidence:** `docs/failure-patterns.md:125`, `:357-358`, `FC2/tests-today.txt` (R1)

---

## Claim 8: `test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error`, with "Fails if anything reached the loop's exception handler"

**Location:** `test/test_cc_sni_proxy.py:359` (name), `:246-247` (docstring)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one test against two mutations that remove the behaviour it names; does not establish anything against the other five Relay tests, which do fail when their behaviour is removed.

**The test passes when the behaviour it names is removed.** It passes on `outside` and on `swallow`, in 3 of 3 runs each. In both, `handle()` ends with an unhandled `OSError(9, 'Bad file descriptor')`.

The mechanism: on Python 3.11.2 an exception in a finished handler task reaches the loop's handler only when the task object is collected ("Task exception was never retrieved"). `handle()` keeps `task = asyncio.current_task()` (`cc-sni-proxy.py:208`), which with the exception's traceback appears to form a reference cycle (inferred), so collection waits for the garbage collector. The test ends first, at `await self.held(0)` (`:372`), and `self.assertEqual(unhandled, [])` (`:272`) sees an empty list.

Adding a short sleep and `gc.collect()` after `held(0)` makes the test fail on both mutants and still pass on `pick`. The same gap makes the `relay()` docstring too broad for any error raised in a `handle()` task.

**Evidence:** `test/test_cc_sni_proxy.py:245-274`, `:359-373`, `FC2/gone.out`, `FC2/tests-outside.txt`, `FC2/tests-swallow.txt` (R1, R2)

---

## Claim 9: The other five Relay tests and the Splice limit test fail without the behaviour they name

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

---

## Claim 10: "The names the tests patch … were stubbed into the copies that lack them, so that each fails on behaviour. [observed]"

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

---

## Claim 11a: "The closed connection answers with a reset, and the server's kernel throws the unread part away."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which bytes are lost, on this kernel over loopback; does not establish the amounts on a real network path.

**The server's kernel keeps the unread part and still delivers it.** In my runs the server read nothing before it spoke and drew the reset, then read:

| Path | Sent | Arrived after the reset |
|---|---|---|
| pick | 2,000,000 | 128,000 |
| pick | 200,000 | 128,000 |
| pick | 50,000 | 50,000, clean end of file |
| no proxy | 2,000,000 | 127,903 |
| no proxy | 200,000 | 127,903 |
| no proxy | 50,000 | 50,000, clean end of file |

What is lost is the part the server's kernel had **not yet received**. That part was still queued on the sending side (the proxy's, or the client's with no proxy) and is dropped when the reset arrives (the location is inferred; the surviving bytes are observed).

The practical consequence: an upload that fits the server's receive buffer (about 128 KB here) loses nothing, however late the server reads it. The doc's condition "has left some of it unread" is therefore wider than the real one. The pre-mortem's story 4 has the same problem: "a server that has not read everything by then and speaks before it does loses the rest" (`pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`).

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`, `FC2/upl.out` (R4)

---

## Claim 11b: "128,000 of 2,000,000 bytes arrived. With no proxy at all, the same client and server lose the same bytes … Today's proxy keeps those bytes"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome with shortened timers; does not establish the 90 to 120 s window for this case, and does not cover a collection on today's proxy.

With the pick 128,000 arrived, and with no proxy 127,903 (the doc has 127,973). With today's proxy all 2,000,000 arrived. If the server stayed quiet, all 2,000,000 also arrived with the pick. So the case is a full close's normal loss, as the doc says.

**Evidence:** `FC2/upl.out` (R4)

---

## Claim 12: "It starts only after the proxy has passed on the client's whole upload and its end of file."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what is still in the proxy process when the check starts; does not establish any byte loss from it (none was seen).

`pump()` returns once `drain()` and `write_eof()` return (`cc-sni-proxy.py:185-187`). asyncio lets up to its 64 KiB high-water mark stay in its own buffer at that point, with the end of file queued behind it. In R5 the check began with 43,392 bytes still in the proxy process, and the relay was then released. Those bytes still arrived, because `close()` flushes the buffer.

Precise version: "starts only after the proxy has read the client's whole upload and handed on all but at most 64 KiB; closing still sends the rest". R5 set a smaller socket send buffer to make this easy to reach.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `FC2/upl2.out` (R5)

---

## Claim 13: The "Measured" table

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

---

## Claim 14: "A burst of about 4,000 stops new connections until the clients are let go, about 100 seconds later."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement between the doc's own statements and my run; does not establish a worst case beyond the "up to about two minutes" given elsewhere.

The same event is given as "within 85 s of the last client's close" in the table (`:59`) and as "about 85 seconds later" in commit 261fe453. My run gave about 77 to 90 s. Precise version: "about 85 seconds later", or "up to about two minutes" as at `:63`.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`, `:59`, `:63`, `FC2/fl/pick-8k-4500/out.txt` (R3)

---

## Claim 15: "the log grew by up to 6.7 MB a second, the proxy used a whole core, and connections already open slowed from 0.4 to 53 ms"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`; also commit 261fe453
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the trend and cause over 20 s; does not establish the three peak figures, and latency was not measured.

With 23 waiting connections on a full proxy, the log rate climbed from 0.4 to 1.9 MB/s and CPU from 0.06 to 0.30 of a core in 20 s, still rising. That is consistent with the claim but short of its peak. The stated cause is right: Python's accept loop does not leave its 100-pass loop on `EMFILE`, and schedules another retry on each pass (paraphrased — no quote available because the code is in the standard library, `/usr/lib/python3.11/asyncio/selector_events.py`, `_accept_connection`). A longer run plus a latency probe would settle the figures. The guide's looser "can write megabytes of log a second" is supported.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`, `FC2/full.out`, `FC2/full2.out` (R7)

---

## Claim 16: "What stays unbounded" and "Older ones, the same on today's proxy"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:46-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the code paths; does not establish them by a run.

While `pump()` waits in `await writer.drain()` (`:185`) the check at `:197` is never reached. When `download` has ended first, `upload()` still waits in `await reader.read(65536)` (`:183`) for an idle client. Neither path has a time limit.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `:240-244`

---

## Claim 17: Invariants: nothing touched between the hello and the `ALLOW` line; log line shapes unchanged

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:76-78`; also commits 415d50f6 and 261fe453
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff; does not re-review the untouched check itself.

The diff adds lines before `orig = original_dst(...)` and after `log(f"ALLOW sni=...")` (`:232`), plus the limit in `serve()`. No `log(...)` format string, `parse_sni`, `Allowlist`, lookup or connect line changes.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:207-248`, `:251-263`

---

## Claim 18: Prior art, failure-pattern grep, and "The present log … holds one"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:82-87`, `:236`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main outside `docs/` and the live log as read at 03:14; does not establish the older rates of one in 850 to 1,280, which are quoted from the earlier research.

On main the failure-pattern grep returns 0 matches, and `TCP_INFO`, `create_task` and `ensure_future` appear nowhere outside `docs/`. The live log held one "Task was destroyed" in 599 ALLOW lines, having grown since the doc's 544. The "3 to 10 times in 100" follows from exp(-3000/850) = 2.9% and exp(-3000/1280) = 9.6% (paraphrased — no quote available because these are command results).

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:82-87`, `:236`

---

## Claim 19: The appendix is runnable as printed, and "For the rows with the raised limit, change `1024:1024` to `1024:1048576`"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:127`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script extracted verbatim, and that single edit; does not establish it under a shell whose own descriptor limit is low.

It runs as printed and exits 0. The string occurs exactly once, and the edit gives the raised limit (4,092 relays). Missing qualifier: the printed command opens 600 clients, so the last row also needs `4500` in place of `600`.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:127-177`, `FC2/fl/*/out.txt` (R3)

---

## Claim 20: The host step: "It takes about 100 seconds and prints one `PASS` line", "puts `/etc/hosts` back when it ends"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:181-234`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the script with ports, name, hosts file and user switch replaced; does not establish the real firewall leg, the `docker exec` line, or that an older container prints `FAIL` (the doc marks that inferred).

It printed `PASS: the late answer arrived`, after a `half-closed; …` progress line the text does not mention. It took 99 s, and the hosts stand-in was restored. `console.anthropic.com` is in `devcontainer-config/egress/base.txt:78`. The live log holds `ALLOW sni=console.anthropic.com … orig_dst=192.0.2.1:443`, which supports the steering claim at `:234`.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:181-234`, `FC2/host.out` (R6)

---

## Claim 21: The runtime digest "counts such `FAIL` lines as a dead pinned address and does not show the words"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the classifier's branches; does not establish which class a real incident would mostly fall in.

True for a pinned name reached at a pinned address: `else if ((name SUBSEP ip) in pin) c = "pinned"` (excerpt from the awk block in `scripts/lib/runtime-log.sh:60-125`; the rest was read). A name under a `.zone` entry has no pin and is counted as `no-pin`, and an address outside the pins as `unpinned`, which the digest calls the trigger. In every class the error text is dropped, so "does not show the words" holds.

**Evidence:** `scripts/lib/runtime-log.sh:60-125`

---

## Claim 22: Guide, "Held connections" and the two troubleshooting rows

**Location:** `guides/cc-isolated-usage.md:1185-1199`, `:1218-1219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two-minute figure, the 8,192 and 1,024 limits, the failure of every name when full, both log forms, and self-recovery; does not establish that the restart works in a live container (not tried, by rule).

"within about two minutes" matches 60 s (`tcp_fin_timeout`) plus up to 30 s for a probe and 30 s for the check. The full runs show both the traceback and `FAIL sni=localhost … [Errno 24] Too many open files (name unresolvable, or address not admitted by the ipset)`. That the log empties on restart follows from `os.O_TRUNC` (`cc-sni-proxy.py:297`).

**Evidence:** `guides/cc-isolated-usage.md:1185-1219`, `devcontainer-config/cc-sni-proxy.py:297`, `FC2/fl/*/out.txt` (R3)

---

## Claims Requiring Attention

### Incorrect
- **Claim 8** (`test/test_cc_sni_proxy.py:359`, `:246-247`): the upstream-already-gone test passes with the behaviour it names removed, because the unhandled error is reported only at a later collection. A short sleep and `gc.collect()` before the `unhandled` assertion makes it fail as intended.
- **Claim 10** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:94`; also plan `:18`, commit 881d6dd2): "each fails on behaviour" is untrue of that sixth test, and the "Tests" table never says what it fails on.
- **Claim 11a** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`; also pre-mortem story 4): the server's kernel does not discard its unread bytes. What is lost is what it had not yet received, so uploads that fit its receive buffer (about 128 KB here) lose nothing.

### Stale
- None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`): up to 64 KiB of the upload, and the end of file, can still be in the proxy when the check starts. Closing still sends them.
- **Claim 14** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`): "about 100 seconds later" disagrees with the 85 s in the doc's table and in the commit.
- **Claim 19** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:127`): the last table row also needs `4500` in place of `600`.
- **Claim 21** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:237`): only pinned names count as a dead pin; zone names count as `no-pin`, and other addresses as `unpinned`.

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`): the 6.7 MB/s, whole-core and 53 ms peaks were not reached in 20 s (1.9 MB/s and 0.30 of a core, still rising). A longer run with a latency probe is needed.

## Findings in the shared-context format

**F1. The upstream-already-gone test cannot fail**
- Severity: Medium
- Confidence: High
- Legibility-target: for-author
- Location: `test/test_cc_sni_proxy.py:372`
- Evidence: `            await self.held(0)`

**F2. "each fails on behaviour" is untrue of one test**
- Severity: Low
- Confidence: High
- Legibility-target: for-author
- Location: `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:94`
- Evidence: `so that each fails on behaviour. [observed]`

**F3. Wrong mechanism for the upload loss**
- Severity: Low (it overstates the loss, so it errs on the safe side)
- Confidence: High
- Legibility-target: for-author
- Location: `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
- Evidence: `The closed connection answers with a reset, and the server's kernel throws the unread part away.`

**F4. Four imprecise statements (Claims 12, 14, 19, 21)**
- Severity: Low
- Confidence: High (Claim 14: Medium)
- Legibility-target: for-orchestrator-synthesis
- Location and evidence, all in `docs/working/research-2026-12-23-sni-proxy-hold-relays.md`:
  - `:44` `It starts only after the proxy has passed on the client's whole upload and its end of file.`
  - `:15` `about 100 seconds later`
  - `:127` ``For the rows with the raised limit, change `1024:1024` to `1024:1048576`.``
  - `:237` ``counts such `FAIL` lines as a dead pinned address``

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format covering the checkable claims in the diff.
- **Answered:** the proxy's comments and docstrings hold. The guide text, both FP entries and the "Measured" outcomes hold, apart from the peaks in Claim 15. One test is vacuous and one mechanism in the research doc is wrong. I found no wrong statement about what the shipped proxy code does in the proxy file itself.
- **Out of scope:** code quality, the merge decision, and the accepted limits listed in the shared context. I filed against the text of the upload-loss limit only, because its mechanism is wrong. `shared.md` repeats that wording ("loses the rest").
- **Not done:** I did not append to `docs/reviews/hallucination-patterns.md`, since the task forbids changing the worktree. None of the three Incorrect claims is a fabricated symbol or option, so I would not propose an entry.
- **Escalate:** nothing needs the owner. F1 is the one to fix before the merge is offered, because the branch's evidence relies on that test.
