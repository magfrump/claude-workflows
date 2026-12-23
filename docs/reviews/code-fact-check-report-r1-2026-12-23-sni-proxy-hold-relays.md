# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-23-sni-proxy-hold-relays` (branch `fix/sni-proxy-hold-relays`)
**Commit:** e347e3d3
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` plus the branch's commit messages
**Checked:** 2026-12-23
**Total claims checked:** 26 (23 numbered, three of them split)
**Summary:** 17 verified, 5 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable

**Bottom line.** The proxy's comments and docstrings, the guide text and the measured table all hold up. The one substantive problem is in the tests. The sixth `Relay` test cannot fail for the error it names. The whole suite also passes with the proxy's `except OSError` disabled.

**Execution provenance.** Every `executed` claim ran in `P2` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/fc1/p2`, on 2026-12-23 between 03:15 and 03:28 PST, on Python 3.11.2, on loopback, with my own copies of the proxy.
- `pick.py` is HEAD, `today.py` is main, and `draft.py` is HEAD without the check loop.
- Per-command exit codes were recorded only where a claim states one. Other verdicts rest on the captured output.
- Some output was seen only on the terminal and has no capture file. Those cases are marked.
- All my probes have ended. The worktree is unchanged and the running proxy was only read.
- Another reviewer's flood runs overlapped mine, so treat the timings as approximate.

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "splices bytes in both directions until both sides have ended, a side still being read or written resets, or a client that has finished sending is gone"

**Location:** `devcontainer-config/cc-sni-proxy.py:21-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three endings on loopback; does not establish the time to each ending when a side has stopped reading.

The three endings map to `await asyncio.gather(upload(client_r, up_w, client_sock, download), download)` (`:242`) and `except OSError:` (`:243`). The two reset tests and the fully-closed test pass on HEAD. All three fail on main.

Command: `timeout 550 bash tests.sh > tests.txt`, cwd P2, exit 0.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-248`, `P2/tests.txt`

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

---

## Claim 4: "An OSError (a reset) is the caller's: it ends the whole connection, not this direction alone."

**Location:** `devcontainer-config/cc-sni-proxy.py:181-182`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers propagation from `pump()` to `handle()`; does not establish any log line for a reset (there is none).

`pump()` has no `except`. `handle()` catches the error with `except OSError: pass` (`:243-244`), and its `finally` closes both writers (`:246-248`). The observer is the peer, which sees an end of file.

Command: as claim 1.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-187`, `:233-248`, `P2/tests.txt`

---

## Claim 5: upload() docstring, with the GONE_CHECK and TCP_CLOSE comments: "a client that only stopped sending stays in CLOSE_WAIT … one that closed fully answers a keepalive probe with a reset once its own kernel has dropped the socket, and that marks ours CLOSE"

**Location:** `devcontainer-config/cc-sni-proxy.py:60-61`, `:191-195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers half-closed and fully closed clients whose upload was passed on; does not establish anything for a client that leaves while `pump()` is still blocked (the check has not started then, as the docs say).

With shipped values, 600 gone clients took the proxy from 1,223 descriptors at t=90 s to 23 at t=100 s. A half-closed client still got its answer after 90 quiet seconds.

Commands: `timeout 200 python3 ../flood8k.py ../pick.py 600 125`; `bash host.sh > host.txt` (inner script exit 0). Cwd P2.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:190-199`, `P2/fb/out.txt`, `P2/host.txt`

---

## Claim 6: "The event loop refers to a task only weakly, so hold each one here instead of relying on a socket or a timer that happens to lead back to it."

**Location:** `devcontainer-config/cc-sni-proxy.py:202-203`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers add and removal for every `handle()` task; does not establish that the set is currently necessary (without it the half-close test still passes, as the research doc says).

`RELAYS.add(task)` and `task.add_done_callback(RELAYS.discard)` (`:209-210`) run before anything can fail. On main, one forced collection loses the answer: `AssertionError: b'' != b'late answer'`.

Command: as claim 1.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:204-210`, `P2/tests.txt`

---

## Claim 7: "Inside the try: a peer that reset at once has already left its socket closed." / "finally closes both"

**Location:** `devcontainer-config/cc-sni-proxy.py:234`, `:244`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment about the code; does not establish that a test guards it (it does not, see claim 22b).

With the socket options moved outside the `try`, and a collection forced, the task ends with `OSError(9, 'Bad file descriptor')` and "Task exception was never retrieved". HEAD is clean under the same forced collection.

Command: `bash six.sh > six.txt`, cwd P2.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:233-248`, `P2/six.txt`

---

## Claim 8: FP-214 and FP-215 (symptom, cause, fix, ref)

**Location:** `docs/failure-patterns.md:357-358`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both symptoms on main, the vocabulary and the ref; does not establish that either fault cost anyone an answer in use.

- Both symptoms reproduce on main. The half-closed client gets `b''`, and the upstream-reset test times out waiting.
- `415d50f6` is the fix commit.
- `lost-error` and `propagate-error` were already in the vocabulary, and `hold-a-reference` is added by this diff.
- The research doc's "no matches found" grep is also right: that pattern prints nothing on main's copy (terminal only).

Command: as claim 1.

**Evidence:** `docs/failure-patterns.md:44`, `:357-358`, `P2/tests.txt`

---

## Claim 9: "The research doc's "Tests" section lists each case and what it fails on."

**Location:** `docs/working/plan-2026-12-23-sni-proxy-hold-relays.md:18`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sixth `Relay` case only; the other cases are listed with what they fail on.

The research "Tests" section never names the already-closed-socket test or says what it fails on. It appears only inside `all six pass` (`research…:102`). No row in the table shows it failing. Claim 22b shows why: it does not fail when its behaviour is removed.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:92-108`, `docs/working/plan-2026-12-23-sni-proxy-hold-relays.md:13`

---

## Claim 10: Pre-mortem: bypass-family table and stories 1-6

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:7-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the untouched name check, lookup and connect, recovery after a burst, and the upload story; does not establish the connection-tracker story (3), which needs the host step.

- The diff has no hunk in `parse_sni`, `Allowlist`, or `handle()` between the hello and the `ALLOW` line (paraphrased — no quote available because the claim covers absence of a change).
- Story 4, "closing still sends what the socket holds": a server that stayed silent for 330 s after the client's close still received all 1,000,000 bytes.

Command: `timeout 400 python3 up.py pick.py silent 330 1000000`, cwd P2, using shortened check and keepalive times.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:211-232`, `P2/up-long-pick.py.txt`, `P2/f45/out.txt`

---

## Claim 11: "A burst of about 4,000 stops new connections until the clients are let go, about 100 seconds later."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 4,500-client loopback burst; does not establish timing under other loads.

The doc's own table says `within 85 s of the last client's close` (`:59`), and commit 261fe453 says about 85 seconds. In my run service was back between 78 and 89 s after the last close. The 91 to 104 s range belongs to the 1,024-limit row. Precise version: "about 85 seconds later".

Command: `timeout 200 python3 ../flood8k.py ../pick.py 4500 125`, cwd P2/f45.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:57-59`, `P2/f45/out.txt`

---

## Claim 12: "How the check works, and what bounds it", including "It can still cost upload bytes in one case"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:43-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the upload case with and without the proxy, and one silent-server case; the "older ones" on line 47 were checked by reading only, and the 15-minute give-up by arithmetic only.

| Setup | Server | Arrived of 2,000,000 |
|---|---|---|
| HEAD | speaks first | 128,000, then reset |
| No proxy | speaks first | 128,000, then reset |
| Main | speaks first | all |
| HEAD | silent for 6 s, then reads | all |

I looked for a second loss case, a server silent for 330 s, and found none (all bytes arrived). Confidence is medium because "one case" is a universal claim.

Command: `timeout 60 python3 up.py pick.py speak 6 2000000` and variants, cwd P2.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:190-199`, `P2/up.txt`, `P2/up-long-pick.py.txt`

---

## Claim 13: The "Measured" table

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:53-59`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five rows, one run each; does not establish behaviour with real servers or with more waiting clients.

| Row | My result |
|---|---|
| today | 600 of 600, never stopped, 588 warnings |
| draft | 508, then full; still not served at t=160 s; 3.5 KB/s |
| check, limit 1,024 | 508, then full; served again 90 to 100 s after the close |
| pick | 600 of 600, never stopped, no `Too many open files` |
| pick, 4,500 clients | 4,092, then full; 1.02 MB at once |

Command: `bash run.sh`, plus claim 11's command, cwd P2.

**Evidence:** `P2/fa/out.txt`, `P2/fb/out.txt`, `P2/fc/out.txt`, `P2/fd/out.txt`, `P2/f45/out.txt`

---

## Claim 14a: "A full proxy is worse than the 3.5 KB/s suggests. … The cause is how Python retries a failed accept."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism and megabytes-a-second growth; does not establish the exact peak figures (claim 14b).

- `_accept_connection` in `/usr/lib/python3.11/asyncio/selector_events.py` does not return on EMFILE. Inside `for _ in range(backlog)` it logs, then schedules `self.call_later(constants.ACCEPT_RETRY_DELAY, self._start_serving, …)` on each pass, so retries multiply.
- With 23 waiting connections the log grew steadily, reaching 3.64 MB/s and 56% of a core at 64 s. It stopped once those 23 connections had drained.

Command: `timeout 110 python3 rush.py > rush.txt`, cwd P2.

**Evidence:** `P2/rush.txt`

---

## Claim 14b: "up to 6.7 MB a second, the proxy used a whole core, and connections already open slowed from 0.4 to 53 ms"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the three peak figures only; the trend is consistent with them.

My run peaked lower, at about 3.6 MB/s and 0.56 of a core, before the backlog drained. I did not measure latency on open connections. The figures are attributed to the performance review, which I was told not to read. Checking them needs that review's probe.

Command: as claim 14a.

**Evidence:** `P2/rush.txt`

---

## Claim 15: "So the pick is worse than today in one case: about 4,000 fully closed clients with open servers …"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:63`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the word "one"; the burst case itself is right (claim 13).

There is a second case, which the branch's own docs state elsewhere. Live half-closed clients waiting on servers that never answer are now held without limit, where today a collection drops them. Pre-mortem story 2 calls this `"All outside access stopped and stayed stopped…"` (`pre-mortem…:20`). Line 46 compares it with today only for clients that have *not* half-closed. Precise version: "worse in two cases", naming that one.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:46`, `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:20`, `devcontainer-config/cc-sni-proxy.py:197`

---

## Claim 16: The "Tests" table and the text around it

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:94-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which tests fail on each variant, in 2 to 6 runs each; does not reproduce the stated run counts (10, 3, 3, 5, 35), and the table is silent on what the sixth test fails on (claims 9 and 22b).

| Variant | Runs | Failing `Relay` tests |
|---|---|---|
| today (names stubbed) | 3 | the four drafted ones and the fully-closed one |
| no check | 2 | fully-closed (101 held) |
| no keepalive timings | 2 | keepalive and fully-closed |
| no strong set | 3 | fully-closed (0 held) |
| pick | 6 | none |

The descriptor test also fails on today (`1024 != 8192`).

Command: as claim 1.

**Evidence:** `P2/tests.txt`

---

## Claim 17: Appendix: "timeout 200 python3 flood.py PROXY.py 600 170 … For the rows with the raised limit, change 1024:1024 to 1024:1048576"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:127-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script extracted verbatim, with and without the edit; does not establish a run from a shell with a low descriptor limit (the script holds the upstream sockets itself, and this shell's limit is 1,048,576).

It runs as printed. With the changed limit it reaches 8,191 descriptors. The 4,500-client row also needs `600` changed to `4500`, which the row label implies.

Command: as claim 13.

**Evidence:** `P2/flood.py`, `P2/fa/out.txt`, `P2/f45/out.txt`

---

## Claim 18a: The host-step script's logic, and "printed PASS" with local stand-ins

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:183-234`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script under `python3 -I -` with its ports, hosts file, name and user switch replaced; does not establish the `docker exec` line, the user switch or the steering rule.

It printed the `half-closed; …` line and then `PASS: the late answer arrived`. It exited 0 after about 98 s and restored the hosts file. This also repeats the "answer after 90 quiet seconds" claim (`:108`) with the shipped values.

Command: `bash host.sh > host.txt`, cwd P2, inner exit 0.

**Evidence:** `P2/host.py`, `P2/host.txt`

---

## Claim 18b: The host step passes through the real steering rule, and prints FAIL on an older container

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

---

## Claim 19: "after 3,000 lines the old proxy would still have shown none 3 to 10 times in 100"; "544 connections long, holds one"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:236`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and the current log; assumes warnings arrive independently at a steady rate.

exp(-3000/850) = 0.029 and exp(-3000/1280) = 0.096. The live log now holds 599 `ALLOW` lines and one such warning, consistent with 544 earlier (`python3 -c` and `grep -c`, terminal only).

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:100`

---

## Claim 20: "The runtime log digest … counts such FAIL lines as a dead pinned address and does not show the words"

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

---

## Claim 21: "Held connections" and the two troubleshooting rows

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

---

## Claim 22a: "Fails if anything reached the loop's exception handler."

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

---

## Claim 22b: test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error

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

---

## Claim 23: Commit messages: "the proxy's relay cases, failing on today's proxy" (881d6dd2), and the figures in 415d50f6 and 261fe453

**Location:** commit `881d6dd2` (subject line)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 881d6dd2's subject and the capacity figures of the other two; the 6.7 MB/s figure is claim 14b.

At 881d6dd2 all six cases do fail, but two fail only because a name is missing: `AttributeError … no attribute 'RELAYS'` and `'KEEPALIVE'`. With the names stubbed, the fully-closed case fails on behaviour and the already-gone case passes on today's proxy. The figures in 415d50f6 and 261fe453 match claims 11 and 13.

Command: `timeout 100 python3 v/c1/test/test_cc_sni_proxy.py`, cwd P2 (terminal only); the stubbed runs are in `P2/tests.txt`.

**Evidence:** `P2/tests.txt`, `P2/v/c1/test/test_cc_sni_proxy.py`

---

## Claims Requiring Attention

### Incorrect
- **Claim 22b** (`test/test_cc_sni_proxy.py:359`): the test passes with its named fault present. Collecting garbage before the assertion makes it work. (Severity Medium, Confidence High, for-author)
- **Claim 9** (`docs/working/plan-2026-12-23-sni-proxy-hold-relays.md:18`): the research "Tests" section never describes the sixth case or what it fails on. Add a row once claim 22b is fixed. Evidence: `The research doc's "Tests" section lists each case and what it fails on.` (Severity Low, Confidence High, for-author)

### Stale
- None.

### Mostly Accurate
- **Claim 22a** (`test/test_cc_sni_proxy.py:247`): the helper misses errors that escape `handle()`; the suite passes with `except OSError` disabled. Evidence: `proxy has spliced. Fails if anything reached the loop's exception handler."""` (Severity Low, Confidence High, for-author)
- **Claim 11** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`): "about 100 seconds" should be about 85, as the doc's own table says. Evidence: `about 100 seconds later. [observed]` (Severity Low, Confidence High, for-author)
- **Claim 15** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:63`): "one case" leaves out live half-closed clients on servers that never answer. This bears on the owner's decision. Evidence: `So the pick is worse than today in one case` (Severity Low, Confidence High, for-author)
- **Claim 20** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:237`): only a pinned name at a pinned address counts as a dead pin; others count as `no-pin` or `unpinned`. Evidence: `counts such `FAIL` lines as a dead pinned address` (Severity Low, Confidence High, for-author)
- **Claim 23** (commit 881d6dd2): the already-gone case failed on today's proxy only for a missing name. No action needed in history. Evidence: `test: the proxy's relay cases, failing on today's proxy` (Severity Informational, Confidence High, for-orchestrator-synthesis)

### Unverifiable
- **Claim 14b** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:61`): the peak figures need the performance review's own probe; I reached 3.6 MB/s and 0.56 of a core.
- **Claim 18b** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:181`): needs the host step in a live container.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format covering the checkable claims in the diff.
- **Answered:** the proxy's comments and docstrings, the tests' power to fail, the guide text, the three working docs including the appendix and host script, FP-214 and FP-215, and the commit messages.
- **Out of scope:** the accepted limits listed in the shared brief, except where the text about them is wrong (claim 15); the pass-1 records under `docs/reviews`, which I did not read. I did not append to the hallucination log: neither Incorrect claim is a fabricated symbol, and I may not write in the worktree.
- **Escalate:** nothing needs the owner. Claim 22b is a small test fix worth making before the merge is offered.
