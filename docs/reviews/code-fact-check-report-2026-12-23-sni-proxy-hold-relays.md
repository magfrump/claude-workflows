# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-sni-proxy-hold-relays (branch fix/sni-proxy-hold-relays)
**Commit:** 899c1ebc
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff main...HEAD` (7 files) and the branch's 5 commit messages
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 14 verified, 9 mostly accurate, 0 stale, 3 incorrect, 2 unverifiable

**Most important:** the docs say the gone-client check never cuts an upload short. A probe refutes that (Claims 7 and 9). A fully closed client's 2 MB upload arrived as 128,000 bytes on this branch. It arrived whole on the draft without the check and on today's proxy.

**Execution provenance, shared by every `executed` claim.** All paths are under `S=/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/fc1`, which was also the cwd unless stated. Everything ran on loopback with copies of the proxy, under `timeout`; no probe process remains. Times are UTC on 2026-12-23.

| ID | Command | Exit | Time | Captured output |
|---|---|---|---|---|
| T | `timeout 100 python3 VARIANT/test/test_cc_sni_proxy.py Relay` | pick 0, the rest 1 | 10:42–10:45 | `S/{pick,today,nostrong,nokeep,draft}/run*.txt` |
| T2 | the same for `nokeep2` | exit code not kept (piped); output reads `FAILED (failures=2)` | 10:50 | `S/nokeep2/out.txt` |
| T3 | `python3 pick/test/test_cc_sni_proxy.py` (whole file) | 0 | 10:45 | `S/pick/full.txt` |
| F | `timeout 200 python3 ../flood.py ../VARIANT/devcontainer-config/cc-sni-proxy.py 600 150` (draft: 170), cwd `S/fl-VARIANT` | 0 | 10:48 (draft 10:53) | `S/fl-{pick,todayraw,draft}/out.txt`; proxy logs in `tmp*/log` beside each |
| M | `timeout 100 python3 e_misc.py` | 0 | 10:50 | `S/e_misc.txt` |
| U | `timeout 110 python3 e_up.py` | not kept (piped); ran to its last line | 10:54 | `S/e_up.txt` |
| G | `timeout 60 python3 e_stream.py`, then `e_stream2.py` | not kept (piped); ran to the last line | 10:49, 10:54 | `S/e_stream.txt`, `S/e_stream2.txt` |
| H | `timeout 140 python3 host.py` (the host-step script with local ports, hosts file and no user switch) | 0 | 10:50–10:52 | `S/host.txt` |

Variants:
- `pick`: HEAD.
- `todayraw`: main.
- `today`: main plus the three stubbed names.
- `nostrong`: HEAD without `RELAYS.add`.
- `draft`: HEAD with `pump` in place of `upload`.
- `nokeep`: HEAD with no keepalive `setsockopt` at all.
- `nokeep2`: HEAD with `SO_KEEPALIVE` kept but the three timing options removed.

---

## Claim 1: "idle s, interval s, probes: under conntrack's 60 s for a half-closed flow; ~15 min in all"

**Location:** `devcontainer-config/cc-sni-proxy.py:58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic and the 60 s sysctl value in this container; does not establish that the probes keep the real tracker entry alive (the host step's job).

`KEEPALIVE = (30, 30, 29)` (`devcontainer-config/cc-sni-proxy.py:58`) gives 30 + 29 × 30 = 900 s, which is 15 min. The container's `nf_conntrack_tcp_timeout_close_wait` is 60 (paraphrased — no quote available because it is a `/proc/sys` value, not source).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:58`, `devcontainer-config/cc-sni-proxy.py:234-237`

---

## Claim 2: "netinet/tcp.h; not exposed by the socket module"

**Location:** `devcontainer-config/cc-sni-proxy.py:60`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header, the value and the module's lack of the name on Python 3.11.2; does not cover other Python versions.

`/usr/include/netinet/tcp.h:171` reads `TCP_CLOSE,`, the seventh enum member counting from `TCP_ESTABLISHED = 1`. `hasattr(socket, "TCP_CLOSE")` is False, while `TCP_INFO` exists (paraphrased — no quote available because it is an interpreter check, not source).

**Evidence:** `/usr/include/netinet/tcp.h:171`, `devcontainer-config/cc-sni-proxy.py:60`

---

## Claim 3: "splices bytes in both directions until both sides have ended, either resets, or the client is gone."

**Location:** `devcontainer-config/cc-sni-proxy.py:22-23`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers resets on open sides, both ends of file, and gone clients; "either resets" does not hold for an upstream that had already sent its end of file.

The three stated endings work (tests in T). The exception is an upstream that half-closes and then resets while the client is open and idle. The upstream's socket is no longer read, and only the client's state is polled:

```python
# devcontainer-config/cc-sni-proxy.py:196
        if client_sock.getsockopt(socket.IPPROTO_TCP, socket.TCP_INFO, 1)[0] == TCP_CLOSE:
```
(excerpt is inside `upload()`, :188-197 — read)

With keepalive and check times of about 1 s, the relay was still held after 6 s: `relays held after 6 s = 1` (run M, line A). The client has already received its end of file, so no answer is lost. The research doc's "What stays unbounded" list (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:46-47`) omits this case too.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-sni-proxy.py:22-23`, `devcontainer-config/cc-sni-proxy.py:178-197`, `S/e_misc.txt`

---

## Claim 4: upload()'s docstring: "a client that only stopped sending stays in CLOSE_WAIT … one that closed fully answers a keepalive probe with a reset once its own kernel has dropped the socket, and that marks ours CLOSE"

**Location:** `devcontainer-config/cc-sni-proxy.py:189-193`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers detection of a fully closed client and survival of a half-closed one; does not establish what happens to upload bytes still in flight (Claims 7 and 9).

In run F with shipped values, 508 relays with gone clients were freed: descriptors fell from 1023 to 49 between t=94 and t=107. In run H a half-closed client outlived three checks and got its answer after 90 quiet seconds. Strictly, it is the proxy's end of the connection, not the client, that sits in CLOSE_WAIT; the test's state `08` confirms that.

"Nothing reads its socket" also holds: asyncio removes the reader at end of file (paraphrased — no quote available because it is library behaviour; the earlier research quotes `selector_events.py:1033`).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:188-197`, `S/fl-pick/out.txt`, `S/host.txt`

---

## Claim 5: "The event loop refers to a task only weakly"

**Location:** `devcontainer-config/cc-sni-proxy.py:200-201`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the loop's task registry in Python 3.11.2; other strong paths (selector, timers) can still lead to a task, as the comment itself says.

`/usr/lib/python3.11/asyncio/tasks.py` has `_all_tasks = weakref.WeakSet()`. The `today` variant's half-close test fails after `gc.collect()`, which fits.

**Evidence:** `/usr/lib/python3.11/asyncio/tasks.py:931`, `devcontainer-config/cc-sni-proxy.py:200-208`

---

## Claim 6: "a peer that reset at once has already left its socket closed"

**Location:** `devcontainer-config/cc-sni-proxy.py:232`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers real upstream resets right after accept; "has" means "can have", because it depends on when the reset lands.

With an upstream that resets on accept, `setsockopt` hit a closed socket in 89 of 279 opened connections, and none reached the loop's exception handler (run M, line B). `except OSError:` (`devcontainer-config/cc-sni-proxy.py:241`) observes the error and `finally` closes both sockets.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:231-246`, `S/e_misc.txt`

---

## Claim 7: "Guard: it starts only after `pump()` has passed the end of file on, and closing still sends what the socket holds."

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The first half (it starts after `pump()`) is right; "closing still sends what the socket holds" fails when the server sends anything before it has read the whole upload.

The refuted part is the second half. The check raises, and `finally` runs:

```python
# devcontainer-config/cc-sni-proxy.py:244-246
        for w in (client_w, up_w):
            if w is not None:
                w.close()
```

If the server then sends data, the closed socket answers with a reset, and the kernel discards what the server had not read. In run U a client sent 2,000,000 bytes and closed fully, and the server read nothing for 8 s:

| Proxy | Server silent, then reads | Server sends 12 bytes, then reads |
|---|---|---|
| pick | 2,000,000 | **128,000, then ConnectionResetError** |
| draft without the check | 2,000,000 | 2,000,000 |
| today, no collection forced | 2,000,000 | 2,000,000 |

So the loss comes from the new check. The probe used 1 s keepalive, 0.5 s checks and `TCP_LINGER2` of 1 s. With shipped values the server would have to leave the upload unread until the check fires, roughly 90 to 120 s after the client closed, and then speak before reading it all. Today's proxy can lose bytes the same way after a garbage collection; the earlier research records 3,536,896 of 4,001,792 arriving.

**Severity:** Medium (narrow trigger, but the guard named for this failure story does not cover it) · **Legibility-target:** for-orchestrator-synthesis

**Evidence:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`, `devcontainer-config/cc-sni-proxy.py:188-197`, `devcontainer-config/cc-sni-proxy.py:240-246`, `S/e_up.txt`, `S/e_misc.txt`

---

## Claim 8: "A client that is still waiting is never ended by a time limit."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:16`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Holds while the server's kernel answers probes; does not hold when the path to the server is dead.

Keepalive is set on the upstream socket too: `for sock in (client_sock, up_sock):` (`devcontainer-config/cc-sni-proxy.py:234`). A waiting client whose server stops answering probes is therefore ended after about 15 minutes. The pre-mortem's story 5 says so. The precise version is "never, while the server's side still answers probes". The 15-minute expiry was not run.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-sni-proxy.py:233-242`, `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:23`

---

## Claim 9: "It runs only after the client's whole upload has been handed on, so it never cuts an upload that is still being copied."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** True only for bytes `pump()` has not yet passed to the transport; does not cover bytes in asyncio's or the kernel's send buffer, or unread at the server.

"Handed on" means written to the transport, not delivered. `await pump(client_r, up_w)` (`devcontainer-config/cc-sni-proxy.py:194`) returns once `write_eof()` is queued. Run U shows an upload cut from 2,000,000 to 128,000 bytes after that point. The mechanism and table are in Claim 7. A reader would take this line to mean uploads are safe.

**Severity:** Medium · **Legibility-target:** for-orchestrator-synthesis

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`, `devcontainer-config/cc-sni-proxy.py:178-197`, `S/e_up.txt`

---

## Claim 10a: "Measured": relays opened and when service returns, for today, draft and pick

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:53-57`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** One re-run of each row on loopback; does not cover the real firewall.

- **today:** 600 relays opened, every later connection served, 601 "destroyed" warnings.
- **draft:** 508, then refused until the run ended at 170 s.
- **pick:** 508, refused at t=94, served at t=107. The clients had closed by t=5, so that is 89 to 102 s, in line with the doc's 91 to 104 s.

The "544 connections in ten hours" figure also fits: the live log's 544th ALLOW line is at 01:38:36, and the log starts at 15:49:07.

**Evidence:** `S/fl-todayraw/out.txt`, `S/fl-draft/out.txt`, `S/fl-pick/out.txt`

---

## Claim 10b: "about 3.5 KB/s with one client retrying"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:56`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Holds for one client trying every 10 s or so; does not cover the first seconds or several clients.

Steady growth was 35,497 bytes per sample, about 3.5 KB/s. Before that, the pick's log reached 684,127 bytes in the first 5 s, and the draft's 327,127 in 4 s. The rate depends on how many clients wait: the earlier research measured about 3 MB/s with 50. The cell should say the figure is the steady rate with one attempt every 10 s.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `S/fl-pick/out.txt`, `S/fl-draft/out.txt`

---

## Claim 11: "The diff touches nothing between reading the hello and the `ALLOW` line."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:72`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the span as worded; the broader "nothing before ALLOW changed" is not true, because task registration was added ahead of the hello.

The hunks skip `devcontainer-config/cc-sni-proxy.py:209-230`. The only addition above that span in `handle()` is `RELAYS.add(task)` with its two neighbours (`:206-208`). The whole test file passes, 20 of 20 (T3), refusal tests included.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:205-230`, `S/pick/full.txt`

---

## Claim 12: "`gather` no longer hides errors other than `OSError`; one would now be logged. Both sockets are still closed."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:84`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `ValueError` injected into the download direction; does not cover other error types or the upload direction.

On the pick, the loop's handler received `Task exception was never retrieved` and the client got an end of file. On today's proxy nothing was reported and the client was left waiting (run M, line C). The log line appears when the task is collected, not at once.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:239-246`, `S/e_misc.txt`

---

## Claim 13a: "Tests" table: the today, draft, no-strong-set and pick rows

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:91-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern of results in a smaller sample; does not re-establish the run counts of 10, 3, 5 and 35.

- **today**, 3 runs: the four drafted tests and the fully-closed test fail.
- **draft**, 2 runs: only the fully-closed test fails.
- **without the strong set**, 3 runs: only the fully-closed test fails, and the half-close test passes. That also confirms `:64`.
- **pick**, 6 runs: all six tests pass.

**Evidence:** `S/today/run1.txt`, `S/draft/run1.txt`, `S/nostrong/run1.txt`, `S/pick/run1.txt`

---

## Claim 13b: "pick without keepalive | 3 | the keepalive and fully-closed tests fail"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:95`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True if `SO_KEEPALIVE` stays on and only the three timings go; not true with keepalive removed entirely.

With every keepalive `setsockopt` removed, three tests fail in 2 of 2 runs. The third is `test_an_upstream_already_gone_when_the_relay_starts_is_not_an_unhandled_error`: without `setsockopt`, nothing raises on the closed upstream, so the relay stays held. With only the timings removed (T2), exactly the two named tests fail. The row should say which variant was run.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `S/nokeep/run1.txt`, `S/nokeep2/out.txt`, `devcontainer-config/cc-sni-proxy.py:233-238`

---

## Claim 14: The host step goes "through the real steering rule and the real running proxy"; the client leg is real and the upstream leg is on loopback

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:120-121`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers rule matching for both connections by reading; the script was not run in the live container.

- **Client leg:** the child switches to `node`, so neither exemption applies, and `iptables -t nat -A CC_SNI -p tcp -j DNAT --to-destination "$CONTAINER_IP:$SNI_PORT"` steers it (`devcontainer-config/init-firewall.sh:1309`). The live log holds a matching line from 01:29:31: `ALLOW sni=console.anthropic.com -> 160.79.104.10:443 orig_dst=192.0.2.1:443`.
- **Upstream leg:** the proxy's own uid is exempt, `iptables -t nat -A CC_SNI -m owner --uid-owner "$CCPROXY_UID" -j RETURN` (`:1307`), and `iptables -A OUTPUT -o lo -j ACCEPT` (`:1090`) admits 127.0.0.1.
- **Name lookup:** `/etc/nsswitch.conf` has `hosts: files dns`, so the `/etc/hosts` line wins. `console.anthropic.com` is listed at `devcontainer-config/egress/base.txt:78`.

**Evidence:** `devcontainer-config/init-firewall.sh:1090`, `devcontainer-config/init-firewall.sh:1306-1320`, `devcontainer-config/egress/base.txt:78`

---

## Claim 15: "It puts `/etc/hosts` back when it ends."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:122`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal end, a server-side timeout and SIGINT; does not hold for SIGTERM or SIGKILL.

The restore sits in `finally:` with `f.write(before)` (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:165-167`). On a stand-in hosts file it was restored after a normal run and after SIGINT, and **not** after SIGTERM. Those three results were printed to the terminal, not captured in a file. If it is killed that way, `console.anthropic.com` keeps pointing at 127.0.0.1. The added line carries the marker `# cc-half-close-check`, so it can be found and removed by hand.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:137-168`, `S/host.txt`, `S/h-INT.txt`, `S/h-TERM.txt`

---

## Claim 16: "It takes about 95 seconds and prints one line starting `PASS` or `FAIL`."

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:123`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Holds for a pass; failure runs can differ in both line count and duration.

The pass run printed one `PASS` line and took 99 s. When the proxy could not be reached, it printed **two** `FAIL` lines, one from the client and one from the server side (terminal output, not captured). On a lost answer, the case the step exists to detect, the client waits out `c.settimeout(QUIET + 30)` (`:146`), so the run lasts about 121 s, not 95 (read from the code, not run).

**Severity:** Low (whoever runs it may stop it early or misread two lines) · **Legibility-target:** for-author

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:141-168`, `S/host.txt`

---

## Claim 17: "On a container built before this change it should print `FAIL`. [inferred]"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:123`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers plausibility only; execution required, blocked because it needs root and the running proxy.

The reasoning is sound. Without probes, the 60 s tracker entry should expire before the 90 s answer. The doc already tags the claim as inferred.

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:123`

---

## Claim 18: Guide: gone programs noticed "within about two minutes"; two descriptors each; full at "about 500"; the `FAIL` line "wrongly blames the name or the address"

**Location:** `guides/cc-isolated-usage.md:1187-1192`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the timing, the limit and both log shapes; "every name" means port-443 traffic through the proxy, not other ports or root's own connections.

The worst case is 60 s (`tcp_fin_timeout`) + 30 s (probe) + 30 s (check) = 120 s, and 89 to 102 s was measured. The running proxy's soft limit is 1,024, and it filled at 508 relays. The log showed both the accept traceback and this line: `FAIL sni=localhost orig_dst=127.0.0.1:42217: [Errno 24] Too many open files (name unresolvable, or address not admitted by the ipset)`.

**Evidence:** `guides/cc-isolated-usage.md:1185-1193`, `devcontainer-config/cc-sni-proxy.py:228`, `S/fl-pick/out.txt`

---

## Claim 19: "If it does not clear, programs that are still running are waiting on servers that never answer"

**Location:** `guides/cc-isolated-usage.md:1193-1194`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Names one cause; does not cover ordinary open connections or a side that has stopped reading.

The same paragraph says the limit counts "connections of any kind". About 500 open connections, idle or busy, fill the proxy just as well with no unanswered server involved. The advice to end those programs still works.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `guides/cc-isolated-usage.md:1188-1194`, `devcontainer-config/cc-sni-proxy.py:239-240`

---

## Claim 20: Restarting "cuts every open connection in the container and empties the log"

**Location:** `guides/cc-isolated-usage.md:1194-1197`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** True for connections through the proxy, and for the log; does not hold for connections that bypass it.

The old proxy is killed by `os.kill(pid, signal.SIGTERM)` (`devcontainer-config/cc-sni-proxy.py:272`), which ends every relay. The log is opened with `os.O_TRUNC` (`:293`). Other connections, such as SSH to GitHub or root's own, do not pass through the proxy. The script never flushes the connection tracker (paraphrased — no quote available because the claim covers absence: grep for `conntrack -F` and `-D` finds nothing), and it re-adds an ESTABLISHED rule at `devcontainer-config/init-firewall.sh:1194-1195`. "Every open HTTPS connection" would be precise.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-sni-proxy.py:262-293`, `devcontainer-config/init-firewall.sh:1194-1195`, `devcontainer-config/init-firewall.sh:1298-1299`

---

## Claim 21a: The ordinary user may run `sudo /usr/local/bin/init-firewall.sh`

**Location:** `guides/cc-isolated-usage.md:1195`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers permission, with no arguments; does not establish that a run succeeds.

`devcontainer-config/Dockerfile:536` contains `node ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh ""`. `sudo -n -l` as `node` in this container lists the same rule.

**Evidence:** `devcontainer-config/Dockerfile:536`

---

## Claim 21b: That command restarts the proxy and clears the condition

**Location:** `guides/cc-isolated-usage.md:1194-1195`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Execution required; blocked because the review rules forbid restarting the live proxy.

By reading, it does. The script runs `if ! "$SNI_PROXY_BIN" --daemon --pidfile "$SNI_PIDFILE" --user ccproxy \` (`devcontainer-config/init-firewall.sh:1298`), and `daemonize()` calls `stop_prior(args.pidfile)` first (`devcontainer-config/cc-sni-proxy.py:292`). The proxy starts only after the script's earlier steps succeed.

**Evidence:** `devcontainer-config/init-firewall.sh:1296-1303`, `devcontainer-config/cc-sni-proxy.py:262-314`

---

## Claim 22: "Peers are plain sockets: a stream would keep the relay alive."

**Location:** `test/test_cc_sni_proxy.py:234`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers asyncio stream peers in the same loop, for the client alone and for both peers, on Python 3.11.2; does not cover every way a test could hold a reference.

On today's proxy the client was an asyncio stream, and in a second case both peers were. After the half-close and `gc.collect()`, the relay was dropped each time: `client-stream alive before True alive after gc False` and `both-streams alive before True alive after gc False`. The result was the same with a read pending on the client stream. A peer's stream is linked to the relay only through the kernel, so it holds no Python reference to it. The tests are unaffected; only the stated reason is wrong. The sentence was copied from the earlier research's draft.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `test/test_cc_sni_proxy.py:232-234`, `S/e_stream.txt`, `S/e_stream2.txt`

---

## Claim 23: Test comments: `"05"` / `"08"` are "FIN_WAIT2, CLOSE_WAIT"; TCP_LINGER2 is "how long its kernel answers for a socket the program has closed: 60 s by default"

**Location:** `test/test_cc_sni_proxy.py:318`, `test/test_cc_sni_proxy.py:328-329`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the proxy's ends of both connections and this container's default; the 60 s comes from a sysctl and could differ elsewhere.

The test matches exactly one row per state and passes in 6 of 6 runs. `/proc/sys/net/ipv4/tcp_fin_timeout`, the default behind `TCP_LINGER2`, is 60 (paraphrased — no quote available because it is a kernel setting, not source).

**Evidence:** `test/test_cc_sni_proxy.py:307-347`, `S/pick/run1.txt`

---

## Claim 24: Commit 415d50f6's body: relays held by nothing, resets never passed on, both now fixed; the check and connect unchanged; the 500-client note

**Location:** commit `415d50f6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the described faults, fixes and burst behaviour; the message does not mention the upload loss in Claim 7.

The `today` runs reproduce both faults, the `pick` runs show both fixed, and run F shows the burst difference. Claim 11 covers "unchanged".

**Evidence:** `S/today/run1.txt`, `S/pick/run1.txt`, `S/fl-pick/out.txt`, `S/fl-todayraw/out.txt`

---

## Claim 25: "test: the proxy's relay cases, failing on today's proxy"

**Location:** commit `881d6dd2`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** All six fail at that commit; one fails only for a missing name, not for behaviour.

On main's proxy, unstubbed, all six fail (`failures=2, errors=4`; terminal output, not captured). The already-gone-upstream test fails there with `has no attribute 'RELAYS'`. With the names stubbed it passes on today's proxy, so it guards the new code rather than showing an old fault. The research table's "today" row is consistent with this.

**Severity:** Low · **Legibility-target:** for-author

**Evidence:** `test/test_cc_sni_proxy.py:350-364`, `S/today/run1.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7** (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22`): closing does not always send what the socket holds. If the server speaks before reading everything, the rest of the upload is lost, and the new check causes it.
- **Claim 9** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`): "never cuts an upload" holds only for bytes not yet passed to the transport. State the exception, or bound it in the code.
- **Claim 22** (`test/test_cc_sni_proxy.py:234`): a stream peer does not keep the relay alive. Drop or correct the reason.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-sni-proxy.py:22-23`): a reset from an upstream that had already half-closed goes unnoticed while the client is idle.
- **Claim 8** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:16`): a waiting client is ended after about 15 min if its server stops answering probes.
- **Claim 10b** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:56`): 3.5 KB/s is the steady rate; the first 5 s wrote up to about 680 KB.
- **Claim 13b** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:95`): with keepalive fully removed, three tests fail, not two.
- **Claim 15** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:122`): `/etc/hosts` is not restored after SIGTERM or SIGKILL.
- **Claim 16** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:123`): a failure can print two `FAIL` lines, and a lost answer takes about 121 s.
- **Claim 19** (`guides/cc-isolated-usage.md:1193-1194`): ordinary open connections can also be why it does not clear.
- **Claim 20** (`guides/cc-isolated-usage.md:1195-1196`): a restart cuts connections through the proxy, not every connection.
- **Claim 25** (commit `881d6dd2`): one of the six tests fails on today's proxy only for a missing name.

### Unverifiable
- **Claim 17** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md:123`): needs the host step run as root on a container built before this change.
- **Claim 21b** (`guides/cc-isolated-usage.md:1194-1195`): needs a restart of the live proxy.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format covering the checkable claims in the diff.
- **Answered:** every item on the brief's list except two parts. For the design table I checked only the draft, pick and leave-alone rows, by measurement; options 4 to 6 were not built. "About ten lines over the draft" is a fair count of code lines; with comments and docstrings the diff adds 25.
- **Out of scope:** whether the design is right. `docs/reviews/hallucination-patterns.md` was read and nothing here matches an entry. None of the three Incorrect claims names a symbol that does not exist, so no new entry is due.
- **Escalate:** Claims 7 and 9. The accepted trade-offs in the shared context do not include upload loss, so the owner would be deciding on the merge without knowing about it.
- **Not run:** the real firewall path, a restart of the live proxy, and the 15-minute keepalive expiry.
