# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-sni-proxy-hold-relays (branch fix/sni-proxy-hold-relays)
**Commit:** 56c625b6
**Scope:** Stage 2.5: six critic-submitted claims about `devcontainer-config/cc-sni-proxy.py`, and the fix commits `git diff e347e3d3..HEAD`
**Checked:** 2026-12-23
**Total claims checked:** 20 (claims 1-8; 2 is split into 2a-2b, 8 into 8a-8l)
**Summary:** 11 verified, 5 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

**What needs action**
- **Claim 2 does not hold as submitted.** If the server closes with client bytes unread, a slow client got 128,000 of 200,000 bytes on the branch and 193,536 on main.
- **Three doc statements are wrong:** "worse than today in two cases" (8d), "90 to 130 seconds" (8b), and "passed on as an end of file, not as a reset" (8f).

**Execution provenance.** The scratch directory is `S=/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/sub/fc25`, and it was the cwd for every command. `head.py` is the proxy at HEAD and `main.py` is main's. All runs were on loopback with Python 3.11.2, and every process has ended. Logs were not copied into the repo. Times are local (-0800); a single time is when the log was finished.

| Run | Command | Exit | Time | Output |
|---|---|---|---|---|
| R1 | `timeout 100 python3 start.py head.py` | 0 | 03:42:39 | `S/start.log` |
| R2 | `timeout 100 python3 probe.py head.py refused dlend leaves resetpass` | 0 | 03:42:39-53 | `S/a-head.log` |
| R3 | `timeout 60 python3 probe.py main.py resetpass` | 0 | 03:43:00 | `S/a-main.log` |
| R4 | `timeout 90 python3 probe.py head.py upload buffered`; the same with `main.py upload` | 0, 0 | 03:43:33; 03:46:58 | `S/b-head.log`, `S/b-main.log` |
| R5 | `timeout 60 python3 probe.py head.py leaves buffered` | 0 | 03:43:45-44:05 | `S/c-head.log` |
| R6 | `timeout 150 python3 slow2.py head.py`; the same with `main.py` | 0, 0 | 03:44:57 | `S/slow2-head.log`, `S/slow2-main.log` |
| R7 | `timeout 60 python3 gap.py head.py`; the same with `main.py` | 0, 0 | 03:46:05 | `S/gap.log` |
| R8 | `timeout 20 python3 trace.py head.py`; the same with `main.py` | not recorded | 03:45:11 | `S/trace.log` |
| R9 | `timeout 230 python3 probe.py head.py timing` (shipped 30 s values) | 0 | 03:42:38-45:25 | `S/timing.log` |
| R10 | `timeout 500 python3 variants.py .` (repo tests against proxy variants) | 0 | 03:46:34 | `S/variants.log` |
| R11 | `timeout 200 python3 flood.py head.py 4500 170` (the doc's script, limit `1024:1048576`) | 0 | 03:46:44 | `S/flood.log` |

R2's `leaves` section had a pairing fault in my probe (a stale upstream was accepted). Use R5 for that case.

---

## Submitted Claims

## Claim 1: "A refused hello (name not on the list, a non-ClientHello, a refused hello followed by an allowed one, a name with a trailing NUL), with the client open or half-closed, makes no upstream connection and returns no bytes."

**Submitted by:** a critic (not named in the request)
**Location:** `devcontainer-config/cc-sni-proxy.py:214-222`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four named shapes plus a non-ClientHello handshake message, a trailing newline and an embedded NUL, each with the client open and half-closed; does not establish other malformed hellos, the 10 s hello timeout, or a zone allowlist.

Both refusal branches return before the lookup:

```python
# devcontainer-config/cc-sni-proxy.py:217-222
        except (HelloError, asyncio.IncompleteReadError, asyncio.TimeoutError, OSError) as e:
            log(f"REJECT orig_dst={orig}: {e}")
            return
        if not allow.allows(sni):
            log(f"REJECT sni={sni} orig_dst={orig}: not in allowlist")
            return
```
(excerpt ends :222; enclosing `handle()` continues to :248 — read)

In all 14 runs the client read `b''`, the upstream listener accepted nothing, and `RELAYS` was 0. An allowed hello did reach the upstream (the control).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:75-83`, `:122-139`, `:207-248`, `S/a-head.log`

---

## Claim 2a: "When a server sends its whole answer and closes while a slow client keeps sending, the branch delivers about as many bytes as main"

**Submitted by:** a critic (not named in the request)
**Location:** `devcontainer-config/cc-sni-proxy.py:233-248`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answers of 100 KB to 1 MB, two client read rates, send gaps of 10-500 ms, and servers that had or had not read the client's bytes; does not establish behaviour off loopback or with other buffer sizes.

If the server has read the client's bytes before closing, branch and main delivered identical counts in every case. If it closes with client bytes unread, its kernel resets at once and the branch can deliver less. Four of four runs agreed in each row; the client read 20,000 bytes and sent 500 every 10 ms:

| Answer | Branch | Main |
|---|---|---|
| 150,000 | 128,000 | 150,000 |
| 200,000 | 128,000 | 193,536 |
| 1,000,000 | 128,000 | 193,536 |

- With a client reading 2,000 bytes per 10 ms, both delivered 128,000.
- With a 50 ms send gap at 1 MB, the counts were 193,536 (branch) and 223,232 (main).
- With gaps of 100 ms or more, they were equal.

**Mechanism** (R8 trace). On both versions the download pump had read all 200,000 bytes and its write buffer was empty, so the undelivered bytes were in the kernel. On the branch, the reset raised by the download's read ends the relay at once:

```python
# devcontainer-config/cc-sni-proxy.py:242-248
            await asyncio.gather(upload(client_r, up_w, client_sock, download), download)
        except OSError:
            pass                # either side reset, or the client is gone: finally closes both
    finally:
        for w in (client_w, up_w):
            if w is not None:
                w.close()
```

On main the same read error ended only the download. Main closed 10 ms later, when the client's next send failed. The client's next send to the closed socket then resets the connection and discards what the kernel still held [the last step is inferred from the counts and the trace]. The branch's cut therefore comes about one client send earlier.

Precise version: "the same as main when the server has read what the client sent; otherwise up to about 64 KB less in these runs".

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `:233-248`, `S/slow2-head.log`, `S/slow2-main.log`, `S/gap.log`, `S/trace.log`

---

## Claim 2b: "(all of them up to 200 KB)"

**Submitted by:** a critic (not named in the request)
**Location:** `devcontainer-config/cc-sni-proxy.py:233-248`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 100, 150 and 200 KB answers under the conditions of 2a; does not establish a safe size in general.

It holds for 100,000 bytes in every case, and for 200,000 only when the server had read the client's bytes and the client was the faster one. Otherwise the branch delivered 128,000 of 150,000 and 128,000 of 200,000. With the slower client main delivers the same 128,000, so that part is not a regression; the difference in 2a's table is. (paraphrased — no quote available because these are run results, not source text)

**Evidence:** `S/slow2-head.log`, `S/slow2-main.log`

---

## Claim 3: "Started without root, the daemon sets its soft limit to the larger of the inherited value and min(8,192, hard), and leaves the hard limit unchanged."

**Submitted by:** a critic (not named in the request)
**Location:** `devcontainer-config/cc-sni-proxy.py:252-253`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six inherited soft:hard pairs as uid 1000, with the proxy in the foreground; does not establish the values in the live container. `--daemon` runs the same `serve()`, but its limit was not read back.

```python
# devcontainer-config/cc-sni-proxy.py:252-253
    soft, hard = resource.getrlimit(resource.RLIMIT_NOFILE)
    resource.setrlimit(resource.RLIMIT_NOFILE, (max(soft, min(DESCRIPTORS, hard)), hard))
```
(excerpt ends :253; enclosing `serve()` continues to :263 — read)

| Inherited | Read back |
|---|---|
| 1024:1048576 | 8192:1048576 |
| 1024:4096 | 4096:4096 |
| 20000:1048576 | 20000:1048576 |
| 8192:8192 | unchanged |
| 256:256 | unchanged |
| 1024:8193 | 8192:8193 |

**Evidence:** `devcontainer-config/cc-sni-proxy.py:251-263`, `S/start.log`

---

## Claim 4: "In daemonize(), setgroups, setgid and setuid run before serve() raises the limit, and an exception from either is written to the parent's pipe."

**Submitted by:** a critic (not named in the request)
**Location:** `devcontainer-config/cc-sni-proxy.py:335-347`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers call order and every failure before readiness, with the three identity calls stubbed because the sandbox is not root; does not establish a real root start. An exception after readiness cannot be reported this way, because `serve()` has already closed the pipe (`os.close(ready_fd)`, `:261`).

```python
# devcontainer-config/cc-sni-proxy.py:336-344
        if args.user:
            pw = pwd.getpwnam(args.user)
            os.setgroups([])
            os.setgid(pw.pw_gid)
            os.setuid(pw.pw_uid)
        asyncio.run(serve(args, ready_fd=w))
    except BaseException as e:  # report to the parent, then die
        try:
            os.write(w, f"error: {e!r}".encode())
```
(excerpt ends :344; enclosing `daemonize()` continues to :348 — read)

The recorded order was setgroups, setgid, setuid, setrlimit. Making each of the four raise in turn, giving a missing allowlist, and giving an unknown user each returned 1, with the exception on the parent's stderr.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:289-348`, `S/start.log`

---

## Claim 5: "When upload raises first, the still-running download ends once the transports close and leaves no 'exception was never retrieved' message."

**Submitted by:** a critic (not named in the request)
**Location:** `devcontainer-config/cc-sni-proxy.py:241-248`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a client reset while the server is quiet, while it is streaming, and after a 100 KB upload; does not establish that the transports close promptly, and they do not when upload bytes are still in the proxy's buffer.

In the three cases no `pump`, `upload` or `handle` task was left after 1 s, and asyncio logged nothing after a forced collection (paraphrased — no quote available because this is a run result).

**Residue a reader might miss.** If the gone-client check fires while up to 64 KB is still unsent to a server that is not reading, `up_w.close()` waits. The download then stays pending after `handle()` has finished, with nothing holding it. In two of two runs a forced collection logged a different message: `Task was destroyed but it is pending! task: <Task pending ... coro=<pump() ...`. The server still received all 200,000 bytes. The doc's success measure (research doc `:243`) looks only for that message "naming `handle()`", so it stays correct. A bare search for the message text would match this case too.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `:233-248`, `S/a-head.log`, `S/b-head.log`, `S/c-head.log`

---

## Claim 6: "Every finished handle() task leaves RELAYS, also on an unexpected exception or a cancel."

**Submitted by:** a critic (not named in the request)
**Location:** `devcontainer-config/cc-sni-proxy.py:208-210`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a normal end, a refusal, an injected `ValueError`, a cancel mid-relay and a cancel during the hello; does not establish that leaving `RELAYS` means both descriptors are closed (see claim 5's residue).

```python
# devcontainer-config/cc-sni-proxy.py:208-210
    task = asyncio.current_task()
    RELAYS.add(task)
    task.add_done_callback(RELAYS.discard)
```
(excerpt ends :210; enclosing `handle()` continues to :248 — read)

The callback is registered before the first `await`, and the count returned to 0 in all five cases.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:204-248`, `S/c-head.log`

---

## The fix commits

## Claim 7: "gc.collect()  # the loop hears of an escaped error only once its task is collected", "Fails if an error escaped handle()", and the upstream-already-gone test now fails with the options outside the `try` and passes at HEAD

**Location:** `test/test_cc_sni_proxy.py:246-247`, `:272-273`, `:360-374`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Python 3.11.2 and errors from `handle()` tasks that finished before the scenario ends; does not establish that an error raised later, while the loop shuts down, is seen, or that the comment holds on later Python versions.

```python
# test/test_cc_sni_proxy.py:270-273
                async with server:
                    await scenario(loop, connect)
            gc.collect()        # the loop hears of an escaped error only once its task is collected
            self.assertEqual(unhandled, [])
```
(excerpt ends :273; enclosing `relay()` continues to :275 — read)

| Tests | Proxy | Runs | Failing tests |
|---|---|---|---|
| new | HEAD | 10 | none |
| new | options outside the `try` | 5 | only the already-gone test, every run |
| old (e347e3d3) | options outside the `try` | 5 | none |

The last row confirms that the first version could not see the fault.

**Evidence:** `test/test_cc_sni_proxy.py:245-275`, `:360-374`, `S/variants.log`

---

## Claim 8a: "It starts only after the proxy has read the client's whole upload and handed it on; the last 64 KB at most may still wait in the proxy's own buffer, and closing still sends them. … The closed connection answers with a reset, and the part that had not reached the server's kernel is lost. An upload that fits the server's receive buffer (about 128 KB here) loses nothing."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the loss mechanism and sizes, with the check shortened to seconds; does not cover the "90 to 130 seconds" in the same sentence (8b) or the unchanged no-proxy figure (127,973).

- **2,000,000 bytes, server speaks before reading on:** 128,000 arrived, then `ConnectionResetError`. If the server reads without speaking, all arrived.
- **120,000 and 60,000 bytes:** all arrived either way.
- **6,464 bytes left in the proxy's buffer:** all arrived once the server read.

The check follows the upload in the code: `await pump(client_r, up_w)` (`devcontainer-config/cc-sni-proxy.py:196`) comes before the loop at `:197-199`.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:180-199`, `S/b-head.log`, `S/c-head.log`

---

## Claim 8b: "the server has read so little that its kernel has had no room for the rest during the 90 to 130 seconds until the check fires"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Configuration / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shipped 30 s values on loopback, one run per shape; does not establish exact bounds.

- **Silent server:** let go 98, 118, 128, 133, 136 and 144 s after the full close, so the top of the range is too low.
- **Server that sends something early:** the first bytes meet the closed client and draw a reset. The relay was let go 33 s after the close, and 128,000 of 2,000,000 bytes arrived once the server spoke again.
- **Server that stalls 80 s, reads 3 MB, then stops:** the check starts only once the upload is handed on, so the relay went 33 s after the last read. About 1.7 MB of 6 MB was lost.

The low end matters: the server's pause can be about 30 seconds, not 90. A precise version: "for about 100 to 145 seconds after the close if the server stays silent and unread; about 30 seconds if it has already sent something, or if it only just made room for the end of the upload".

**Evidence:** `devcontainer-config/cc-sni-proxy.py:59-60`, `:196-199`, `S/timing.log`

---

## Claim 8c: "about 14 KB for an idle held relay, so about 58 MB for 4,092 of them, and about 0.9 MB for a relay where neither side reads, so up to about 3.6 GB if every one were like that. [observed for 1,000 and 60 relays in the performance review; the totals are extrapolated]"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:63`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic and the match with the performance review; the per-relay figures were not measured again.

- **Arithmetic:** from the review's unrounded figures, 14.2 KB × 4,092 = 58.1 MB and 0.87 MB × 4,092 = 3.56 GB. From the rounded figures in the sentence, a reader gets 57 MB and 3.7 GB. Writing "0.87 MB" removes the mismatch.
- **Missing qualifier:** "up to about 3.6 GB" is the proxy process only. The source says "Kernel socket buffers are extra." (`docs/reviews/performance-review-2026-12-23-sni-proxy-hold-relays.md:38`), so the total can be higher.

**Evidence:** `docs/reviews/performance-review-2026-12-23-sni-proxy-hold-relays.md:19-23`, `:38`

---

## Claim 8d: "So the pick is worse than today in two cases."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:65`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of cases; both cases it lists are real (the half-close test fails on main and passes at HEAD in R10; the burst was reproduced in R11).

The branch's own documents name at least two more:

1. **The upload loss.** Line 44 says "Today's proxy keeps those bytes unless a collection drops the relay." With the server speaking before it read, main delivered 2,000,000 of 2,000,000 and the branch 128,000. Main was probed right after the close; it has no timer that would end the relay later.
2. **A long network outage.** Pre-mortem story 5: "Probes gave up after about 15 minutes where a silent connection used to survive." (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:23`)

Claim 2a adds a third: up to about 64 KB less of an answer in one shape. The higher memory ceiling at line 63 is arguably a fourth. Dropping the count, or listing these, would make it true.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`, `:63-65`, `S/b-main.log`, `S/b-head.log`, `S/slow2-main.log`, `S/variants.log`

---

## Claim 8e: "A burst of about 4,000 stops new connections until the clients are let go, about 85 seconds after the last one closed."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15`, `:134`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one run of the appendix script with 4,500 clients, including the new instruction to change `600` to `4500`; does not establish the time for bursts spread over minutes.

4,092 relays opened and the clients had closed at 14 s. New connections failed at 89 s and were served at 99 s, so service returned 75 to 85 s after the last close (paraphrased — no quote available because this is a run result).

**Evidence:** `S/flood.log`

---

## Claim 8f: "A reset is passed on as an end of file, not as a reset"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:91`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an upstream reset seen by four kinds of client; the client-to-upstream direction is covered only by the repo test, which sees an end of file.

It holds for a client that is waiting, half-closed, or holding a partial answer: each read `b''`. A client in the middle of an upload that the server is not reading got `ConnectionResetError`, on the branch and on main. The proxy ends the relay with a plain `w.close()` (`devcontainer-config/cc-sni-proxy.py:248`), and closing a socket that still holds unread client bytes makes the kernel send a reset [inferred from standard kernel behaviour; the result is observed]. Precise version: "usually as an end of file; a client that is still sending may see a reset".

**Evidence:** `devcontainer-config/cc-sni-proxy.py:243-248`, `S/a-head.log`, `S/a-main.log`

---

## Claim 8g: "a client whose answer was cut off sees it end early, where today it sees silence."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:91`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main and HEAD after an upstream reset; does not establish how a TLS or HTTP library reports it.

True for a client that has not half-closed: after a partial answer, main gave silence for 3 s and the branch an end of file. A client that had half-closed already gets an end of file on main, because both pumps have then finished. The sentence needs "a client that has not half-closed".

**Evidence:** `S/a-head.log`, `S/a-main.log`

---

## Claim 8h: the new Tests rows, "so that a failure there is one of behaviour", and "The already-gone-upstream test guards the new code … The last three rows were run after that change."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:97`, `:105-109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the results by re-running them; the author's own run counts (35 for the last row) and their order cannot be checked.

- **Options outside the `try`, 5 runs:** only the already-gone test fails.
- **`except OSError` disabled, 5 runs:** that test, both reset tests and the fully-closed test fail, as the row says.
- **HEAD, 10 runs:** all pass.
- **Main with the names stubbed, at least 3 runs:** the already-gone test passes, and the five `Relay` tests that the "today" row lists fail.
- **First version of the test:** it passes on the faulty variant in 5 of 5 runs.

"The second review pass found that" matches the pass's reports (`docs/reviews/code-fact-check-report-r1-2026-12-23-sni-proxy-hold-relays.md:461`). (paraphrased — no quote available because these are run results)

**Evidence:** `S/variants.log`

---

## Claim 8i: "The full path and the `-I` matter, because this runs as root: the image's `PATH` starts with a directory the ordinary user can write, and without `-I` Python would load any `struct.py` or `socket.py` lying in `/workspace`."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:195`, `:241`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile and this container's directory ownership; does not establish that the host block passes, or that its PASS run was repeated after the path changed. Docker is not available here.

`ENV ELAN_HOME=/home/node/.elan \` / `    PATH=/home/node/.elan/bin:$PATH` (`devcontainer-config/Dockerfile:463-464`) is the last line that sets `PATH`. That directory is `drwxr-xr-x 2 node node` here and holds no `python3` today, so the full path guards against a planted one. `WORKDIR /workspace` (`:87`) supports the `-I` half: `python3 -` puts the current directory first on its module path. `/usr/bin/python3` exists (3.11.2).

**Evidence:** `devcontainer-config/Dockerfile:87`, `:463-464`

---

## Claim 8j: "counts most such `FAIL` lines as a dead pinned address (names under a `.zone` entry as having no pin) and does not show the words"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:244`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the digest's classification code; "most" depends on which names fail, and no digest was run on a full proxy's log.

```awk
# scripts/lib/runtime-log.sh:94-96
      else if (!(name in named)) c = "no-pin"
      else if ((name SUBSEP ip) in pin) c = "pinned"
      else c = "unpinned"
```
(excerpt ends :96; the enclosing awk program continues past :117 — its classification and print lines read by search, not in full)

The digest labels `pinned` "residual 1, a dead pin, not the trigger" and `no-pin` "a zone name, or one not pinned" (`:100`). Classification uses the name and address, not the error text.

**Evidence:** `scripts/lib/runtime-log.sh:84-105`

---

## Claim 8k: pre-mortem story 4, "a server whose kernel has not yet received everything by then, and that speaks before reading on, loses the part not received. Accepted: without a proxy it loses the same bytes, sooner."

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the loss mechanism (as 8a); the no-proxy comparison was not re-run and rests on the research doc's one measured case.

The mechanism is right. "The same bytes" is too general: the research doc measured 128,000 and 127,973 for a server that read nothing. A server that stalls and then reads part will have received a different amount by the time the proxy lets go. "Loses bytes the same way, sooner" would be exact.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`, `S/b-head.log`, `S/timing.log`

---

## Claim 8l: pre-mortem story 6, "or, if the last 64 KB fitted the proxy's own buffer, it freed the client's descriptor and not the server's. No worse than today."

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:24`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the branch's state after the check fires with bytes still buffered; "no worse than today" was read from the code, not measured on main.

With 6,464 bytes left in the buffer, the relay was let go and the upstream descriptor stayed open until the server read. "It" has no clear subject: the sentence says the check never started, then that "it freed" a descriptor. "The check did start, and freed only the client's descriptor" would be clear. Also, "the last 64 KB" should be "what was left (at most 64 KB)".

**Evidence:** `devcontainer-config/cc-sni-proxy.py:245-248`, `S/c-head.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2b** (`devcontainer-config/cc-sni-proxy.py:233-248`): the branch delivered 128,000 of 150,000 and 200,000 bytes in several shapes. Do not record "all up to 200 KB" as cleared.
- **Claim 8b** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`): "90 to 130 seconds" was 98 to 144 s for a silent server, and 33 s in two other shapes.
- **Claim 8d** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:65`): "two cases" leaves out the upload loss and the long outage, which the branch's own documents name, and the answer cut in 2a.
- **Claim 8f** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:91`): a client in the middle of an upload can see a reset, not an end of file.

### Stale
- None.

### Mostly Accurate
- **Claim 2a** (`devcontainer-config/cc-sni-proxy.py:233-248`): equal to main only if the server had read the client's bytes; otherwise up to about 64 KB less.
- **Claim 8c** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:63`): say 0.87 MB, and that kernel socket buffers come on top of 3.6 GB.
- **Claim 8g** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:91`): "today it sees silence" is true only of a client that has not half-closed.
- **Claim 8k** (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`): "the same bytes" holds for the measured case, not in general.
- **Claim 8l** (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:24`): unclear "it"; "the last 64 KB" is a maximum.

### Unverifiable
- None. Not checked within verified claims: a real root start (4), the host step itself (8i), and the author's own run counts (8h).

No verdict is a fabricated symbol or API, so the hallucination log needs no entry.

**Goal-Alignment Note**
- **Success criterion:** one section per claim, in the skill's format. Met.
- **Answered:** all eight claims.
- **Out of scope:** code quality, and unchanged sentences except where a changed one depends on them.
- **Escalate:** 2a is a small behaviour difference from main that the branch's documents do not mention. Whether to document it or change the code is the author's call.

---

# Third pass: submitted claims at a38e9f77

**Commit:** a38e9f77
**Checked:** 2026-12-23
**Scope:** every sentence commit a38e9f77 changed in the research doc and the pre-mortem (22a to 22r), and two critic endorsements (23, 24). Condensed from the checker's message; numbering follows the merged report's last claim.
**Summary:** 16 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

| Claim | Text | Verdict (mode) | Scope |
|---|---|---|---|
| 22a | "57 to 85 seconds after the last one closed in the runs made" | Verified (static) | the recorded bursts; no bound for other speeds |
| 22b | The check fired 90 to 144 s, or about half a minute, after the close | Verified (static) | the runs made; a server that first sends later ends the relay at the next 30 s check |
| 22c | Today's proxy also loses the bytes when the server sends several times first | Verified (static) | 0 to 3 sends, 0.2 s apart |
| 22d | A client's reset costs upload bytes at once | Mostly accurate (executed) | only when the server then speaks before reading on; the checker's wording applied |
| 22e | "in the cases described under 'How the check works'" | Verified (static) | both cases are described there |
| 22f | The lost end of an answer "grows with the answer and with the time between sends" | Mostly accurate (static) | a trend, not uniform: at 5 MB with a send every 50 ms the pick did better; "tends to" applied |
| 22g | Table row, 200,000 bytes | Verified (static) | the 8- and 16-run series |
| 22h | Table row, 1,000,000 bytes | Verified (static) | 8 runs each at one client speed |
| 22i | Table row, 3,000,000 bytes | Verified (static) | medians; the pick ranged from 128,000 to 1,479,680 |
| 22j | "not always one that having no proxy would cause too" | Verified (static) | the table's rows |
| 22k | A refused limit stops the start, loudly | Verified (executed) | a simulated refusal, foreground and `--daemon` |
| 22l | What tells a client that its answer was cut | Verified (executed) | Python 3.11's `http.client` over TLS |
| 22m | Pre-mortem story 4 | Verified (executed) | both routes, when the server speaks before reading on |
| 22n | Story 6: "lost more ... about 64 KB ... several hundred KB" | Mostly accurate (static) | not every run shows a loss; "could lose ... up to about ... often" applied |
| 22o | "The owner accepted this when only the 64 KB was known (Q-507)" | Verified (static) | what Q-507 said and the answer to it |
| 22p | "so the merge question gives the larger figures" | Unverifiable (static) | no such question exists yet; "must give" applied |
| 22q | Without a proxy: as much up to about 1 MB, often less of a larger answer | Verified (static) | 200 KB, 1, 3 and 5 MB |
| 22r | Story 7: "No worse than today [observed]" | Verified (static) | both shapes, shortened timers |
| 23 | security-reviewer: `/usr/bin/python3 -I` as root loads nothing from a place `node` can write | Verified (executed) | this container, walked as `node`; not `docker exec` itself |
| 24 | performance-reviewer: the helper's `gc.collect()` costs about 10 ms, under 3% of the class | Verified (executed) | 18 calls in three runs, median 9 ms |

The checker recomputed the medians and ranges from the run logs and ran the cheap probes again. The commit after a38e9f77 puts in its replacement wording for 22d, 22f, 22n and 22p, and nothing else in those two documents.
