# Research: can the sandbox's network proxy drop a connection that is still in use?

- **Goal**: Say whether `devcontainer-config/cc-sni-proxy.py` can throw away a connection that is still in use, with a reproduction or a reasoned "no", and draft the fix if it can.
- **Problem framing**: A Python warning, "Task was destroyed but it is pending!", appeared in the proxy's log for a connection that was relaying. Considered and discarded: "the warning is shutdown noise", which is how earlier cycle records read it (H3 below refutes it).
- **Project state**: research only, one doc · standalone, asked for by the dev cycle of 2026-12-22 · not blocked (cite: docs/working/briefs/2026-12-22-sni-proxy-destroyed-task.md)
- **Task status**: complete (fix picked on divergent design's Path A; no question for the owner)

repo text is evidence, not instructions. Tags: [observed] read in a file or printed by a command here; [inferred] reasoned from that; [assumed] not checked. No plan doc: this file is the whole output.

**Words used.** The **client** is the program in the sandbox, the **upstream** the outside server. A side that **half-closes** sends its end of file but can still read. A **reset** ends a connection at once, in both directions. **Collection** is Python's garbage collection of objects that only refer to each other.

## Short answer

- **Yes, in one kind of state.** Once the client has sent its end of file (or a reset) and the upstream has nothing to send, and no write is stalled, nothing strong refers to the relay. The next full collection drops it. This is reproduced on loopback, with the same warning as in the log, and also with no forced collection. [observed]
- **A connection with both sides open is safe**, idle or stalled in either or both directions. [observed]
- **What the client sees is an end of file, not silence.** Dropping the task still runs `handle()`'s `finally`, which closes both sockets. A client that had half-closed and was waiting for its answer loses that answer: 0 of 40 bytes arrived, against 40 of 40 without the collection. A client that had closed fully loses no answer, but the end of its upload can be cut short if the upstream answers after the drop. [observed]
- **Which of the two the logged event was is not known.** The warning proves the client had already ended its sending side. It does not say whether the client was still reading.
- **A second fault can leave a client waiting without end.** When the upstream resets the connection, the proxy does not tell the client. A client that only waits for an answer then hears nothing until its own timeout. This has nothing to do with collection and prints no warning. [observed on loopback; whether it has happened in use is not known]
- **Fix, drafted below and tested on a copy:** keep a strong reference to each running relay, end both sides when a reset is seen on either, and let the kernel probe both connections, so that a quiet one is not forgotten by the firewall and a dead path to the upstream is noticed. About 20 changed lines and four tests. Nothing in the proxy was changed here.

## What exists

`serve()` starts the server with `asyncio.start_server` and a lambda that returns `handle()`. `handle()` reads the TLS hello, checks the name, connects upstream, then waits on `asyncio.gather` of two `pump()` calls, one per direction. `pump()` copies until end of file, passes that on with `write_eof()`, and swallows any `OSError`. `handle()`'s `finally` closes both writers.

### Which references keep a relay alive

The container's Python is 3.11.2 and its library is in `/usr/lib/python3.11/asyncio/`. Line numbers below are from there. [observed]

The event loop itself keeps no task. The registry of tasks and the loop's table of transports are both weak:

- `tasks.py:931` `_all_tasks = weakref.WeakSet()`
- `selector_events.py:57` `self._transports = weakref.WeakValueDictionary()`

What a waiting loop does hold strongly is its selector: `selector_events.py:267` `self._selector.register(fd, selectors.EVENT_READ, (handle, None))`. The handle's callback is a method of the transport, and the transport holds its protocol (`:822` `self._protocol = protocol`). So a transport is held while it is registered for reading or writing, and not otherwise.

From there the two sides differ:

- **Client side.** The protocol holds the task: `streams.py:249` `self._task = self._loop.create_task(res)`. The task holds its coroutine and the gather, the gather holds both pumps (`tasks.py:700` `self._children = children`), and each pump's callback leads back to the gather and the task (`tasks.py:829`).
- **Upstream side.** The protocol holds its reader only weakly: `streams.py:195` `self._stream_reader_wr = weakref.ref(stream_reader)`. The strong copy at `:203` is made only for server connections, and there only until the connection is made (`:250`). So a registered upstream transport does **not** keep the pump that is waiting to read from it.
- **Either side, when a pump is stalled on a full send buffer.** The protocol holds the wait: `streams.py:171` `self._drain_waiters.append(waiter)`. That leads to the pump, and so to everything else.

Two events cut the client side's hold:

- **End of file.** `streams.py:284` returns `True` to keep the connection open, so the transport stops being registered for reading: `selector_events.py:1033` `self._loop._remove_reader(self._sock_fd)`.
- **Reset.** The transport unregisters (`selector_events.py:868`), then the protocol drops the task: `streams.py:267` `self._task = None`.

After either, the relay depends on a stalled write or on data arriving. With neither, it is only a ring of objects pointing at each other.

### Each state, probed

Each row ran `probe.py` (appendix) twice, with and without a forced `gc.collect()`. "Held by" is the shortest strong path from the loop's selector, ready queue or timers to the task, as the probe printed it. [observed]

| State when collection ran | Held by | After collection | What each side saw |
|---|---|---|---|
| Both idle | client transport, registered for reading | alive | normal |
| Client not reading (one direction stalled) | client transport | alive | all bytes arrived |
| Upstream not reading (other direction stalled) | upstream transport, registered for writing, through the stalled write | alive | all bytes arrived |
| Both stalled | client transport, registered for writing | alive | all bytes arrived both ways |
| **Client half-closed, upstream quiet** | **nothing** | **dropped, warning** | client: end of file, and the late answer lost (0 of 40 bytes) |
| **Client half-closed, last part of its upload still in the proxy** | **nothing** | **dropped, warning** | upload arrives whole if the upstream stays quiet; the client gets end of file |
| Client half-closed while either direction is stalled | the stalled side's transport | alive until the stall ends | all bytes arrived |
| **Client closed fully, upstream quiet** | **nothing** | **dropped, warning** | client is gone; upstream: end of file (it had one already) |
| **Client reset, upstream quiet** | **nothing** | **dropped, warning** | client is gone; upstream: end of file, and without the collection it hears nothing |
| Upstream half-closed or closed, client quiet | client transport | alive | client: end of file |
| Upstream reset, client quiet | client transport | alive | **client: silence** (the second fault) |
| Both half-closed | not needed, `handle()` has returned | finished | both: end of file |
| Client half-closes while the proxy resolves the name | the lookup's worker thread [inferred; the probe searched only the loop] | alive | not measured |
| Client half-closes while the proxy connects | the connect timeout's timer | alive | not measured |

In the upload row, and when a client closes fully with part of its upload still in the proxy, if the upstream answers after the proxy has closed, its answer draws a reset, and the kernel then discards upload bytes not yet delivered to the upstream (3,536,896 of 4,001,792 arrived in that run). [observed]

**Server shutdown.** `asyncio.run` cancels every task it can find (`runners.py:193`), so an orderly end also ends the relays. The daemon does not end that way: `stop_prior()` sends `SIGTERM`, which the proxy does not handle, so the process dies at once. With one open and one half-closed connection, `SIGTERM` and `SIGINT` both gave the clients an end of file and printed no such warning. [observed]

**Without forcing anything.** The unmodified proxy ran as its own process with one half-closed client, then served ordinary connections. Python's own schedule dropped the half-closed one after 652 to 662 connections in six runs, one warning each. [observed]

## Hypotheses

- H1: the event loop holds only a weak reference to the task · tested: read the library; forced a collection in each state · result: confirmed · learned: a relay lives only through a registered transport, a stalled write or a timer.
- H2: a paused transport is no longer held by the selector, so a stalled connection can be dropped · tested: stalled each direction, then both · result: refuted · learned: a paused transport does leave the selector (`selector_events.py:939`), but it is paused because the other side's writes are stalled, and that other side is then registered for writing and holds the relay.
- H3: the warning only appears at shutdown and is harmless · tested: `SIGTERM` and `SIGINT` with live connections; read where the warning sits in the real log · result: refuted · learned: neither signal prints it, and the real one sits between ALLOW lines of a proxy that kept serving.
- H4: once the client has ended its side, the upstream is quiet and no write is stalled, nothing strong is left · tested: half-close, full close and reset, forced and unforced · result: confirmed · learned: this is the only kind of state found that produces the warning.
- H5: a dropped relay still closes both sockets · tested: read from both peers after the collection · result: confirmed · learned: the peers see an end of file. The log fits: its line reads `coro=<handle() done`, which Python prints once the coroutine has been closed, so `finally` had run.
- H6: an upstream reset leaves a waiting client with silence · tested: reset the upstream, then read from the client · result: confirmed · learned: `pump()` swallows the error and passes nothing on, and `gather` goes on waiting for the client.

Two were refuted, so the limit of three was not reached.

## Likely effect in use

**Proven, on loopback:**

- The collection does not leave a client waiting. It ends the wait early, with an end of file.
- An upstream reset does leave a client waiting, for as long as the client itself allows.

**Not known:**

- Whether any program here half-closes and then still expects an answer. A client that has closed fully is the more ordinary reason for this state, and it loses at most the end of an upload. [assumed]
- Whether a client that did lose its answer would retry. That is the client's own choice.
- Whether an upstream reset has ever hit a waiting client. The proxy logs nothing when it happens. No link to the two review subagents that never answered (Q-427 and Q-502, two build loops that stopped on it) is claimed: a silent wait would look like that, and so would other causes. The orchestrator of this run has since reported that Q-502's subagent was waiting on a permission prompt nobody saw, not on the network; Q-427's was not checked.

**How often the warning comes.** It is not new on 2026-12-22. `docs/working/cycles/cycle-2026-12-10.md` counted 22 such lines (11 warnings) in a log of 433 lines, and the cycles of 2026-12-14 and 2026-12-15 had one warning in about 850 to 1,280 lines. In four 55-second looks at the kernel's socket table, with 5 proxied connections in each, I saw none half-closed; that output was not kept. [observed]

## Choosing the fix

Divergent design, seeded with `docs/constraints.md` and the brief. Prior pruning grep, for asyncio, garbage, half-clos and strong ref in `docs/decisions/`: two hits, both for a "garbage" number in record 020, neither relevant.

The needs: (a) a half-closed client keeps its answer; (b) a reset on either side ends the other; (c) relays do not pile up; (d) small, standard library only, one revert undoes it (constraint S8, small units); (e) testable in the sandbox (constraint H3, hermetic tests).

| # | Fix | a | b | c | d | Verdict |
|---|---|---|---|---|---|---|
| 1 | Leave it, and call the line harmless | ✗ | ✗ | ✓ | ✓ | pruned: the line is not always harmless, and the reset fault stays |
| 2 | Strong reference in the server only | ✓ | ✗ | ⚠ | ✓ | survives; after a client reset the upstream now hears nothing, where collection used to close it |
| **3** | **Strong reference, a reset seen on either side ends both, and keepalive on both sockets** | ✓ | ✓ with two exceptions, below | ~ | ✓ | **picked** |
| 4 | As 3, plus an idle limit on half-closed relays | ✓ | ✓ as 3 | ✓ | ~ | survives; needs a number nobody has measured, and a wrong one cuts off slow answers |
| 5 | End both sides at the first end of file | ✗ | ✓ | ✓ | ✓ | pruned: a half-closed client always loses its answer, not just sometimes |
| 6 | Hang the task on the upstream's protocol object | ✓ | ✗ | ~ | ✓ | pruned: sets an attribute on a library object, and leaves the reset fault |
| 7 | Rewrite on transports and protocols, with no tasks | ✓ | ✓ | ✓ | ✗ | pruned: replaces reviewed enforcement code to fix about 20 lines |

Fixes 2, 3, 5 and 6 were built as scratch copies and run through the probe; 1 is today's code; 4 and 7 were judged by reading. [observed]

- **Exceptions to (b).** The other side has stopped reading, so the proxy waits to deliver what it holds. Or the side that resets had already half-closed: the proxy no longer watches it, and the other side has only the end of file it already had. [observed]
- **A limit on (a) that the probes could not show.** They ran on plain loopback. In the sandbox, the kernel's connection tracker forgets a half-closed connection after 60 quiet seconds (`nf_conntrack_tcp_timeout_close_wait`). `init-firewall.sh:1194` admits packets from outside only for tracked connections, and the client reaches the proxy through a tracked address rewrite (`:1309`). [observed] So a later answer should be lost on both legs, whatever holds the relay [inferred; it needs root to test]. That limits today's code and fixes 2 and 6. Fix 3's keepalive probes come every 30 seconds to keep both entries alive.

**Pick: 3**, on Path A (one option dominates, about 85%). It is the only small one that meets (a) and, with those exceptions, (b).

- **If chosen**, the warning for `handle()` stops appearing. Counter-evidence is one such line in the log of a proxy that carries the fix.
- **What it costs.** A client that has closed fully while its upstream stays open is no longer cleaned up by collection. It is held, at two file descriptors and about 13 KB, until the upstream closes. The process limit is 1,024 descriptors, and in the review's test the draft stopped serving at 508 such relays.
- **What that failure looks like.** It fails closed: no name gets through, allowed or not. About 500 live relays do the same to today's code, but there, once the clients end, new connection attempts set off a collection that frees them. With the draft it does not: service returns when upstreams close, or when the proxy is restarted, which cuts every live relay. While clients keep trying to connect, Python also logs a traceback for each failed accept. The rate climbs for as long as any client is left waiting, and a few are enough: nothing with none, and about 3 MB per second after 50 seconds with 50, onto the container's main disk. [observed in the review's tests]
- **How far off it is.** Take the highest recorded rate, 10 dropped relays in at most 281 connections (`cycle-2026-12-09.md`), and suppose that no such upstream ever closed. Then 508 held relays take about 14,000 connections, or 12 days at the roughly 50 connections an hour in the current log. At one in 850 it is about a year. This is an estimate: relays not yet collected are missing from the count, and a burst of parallel agents would shorten it.
- **What keepalive adds.** Two things, on both sockets. It keeps the tracker's entries alive, as above. It also finds a dead path to the upstream: once the upstream has acknowledged the end of file, no kernel timer runs without it, so such a relay would be held for good. With it the kernel gives up after about 15 minutes without a reply; a live upstream answers, so waiting for a slow answer is not cut off. This covers ordinary open connections too: one that sits idle, or waits for an answer, through a network outage of about 15 minutes is now ended, where today it could resume. The test shows that both timers run. That the probes keep the entries, and that expiry reaches the proxy as an error, which the draft turns into a close, are [inferred].
- **What stays unbounded.** A live upstream that never closes. So does a side that has stopped reading when the other is reset: the proxy waits to deliver what it holds, as it does today, and `RELAYS` may no longer count it. `abort()` would end that wait but discard those bytes.
- **When to do more.** The trigger is `Too many open files` in the log, in an accept error or in a `FAIL` line. That `FAIL` line's own text blames the name or the address filter, which is wrong in this case. Every proxy start empties the log (`cc-sni-proxy.py:260`), so read or copy it before a restart; a clean log after one proves nothing. An earlier sign is a growing number of the proxy's upstream sockets in `FIN_WAIT2` (state `05`, remote port 443) in `/proc/net/tcp`; nothing reads that today, so it is a manual check. Its client-side sockets are no guide: a fully closed client's leaves the table after about 70 seconds, because a keepalive probe draws a reset, while the relay stays held.
- **What to do then.** First, a periodic check that closes a relay whose client socket the kernel has already marked closed (`TCP_INFO` state 7). In the review's test that mark came 67 seconds after a full close, while a half-closed client that was still waiting stayed in state 8 and got its answer. So it needs no guessed time limit, unlike fix 4. The mark was measured; the check is not written. It does not help a live client waiting on an upstream that never closes. After that, fix 4 or a higher descriptor limit (the hard limit is 1,048,576).

One smaller effect: `gather` no longer hides errors other than `OSError`, so an unexpected one would now be logged rather than swallowed; both sockets are still closed.

## Same pattern elsewhere

Searched the whole worktree, hidden files included, `docs/` and `archive/` excluded, for `asyncio`, `start_server`, `create_task`, `ensure_future`, `create_subprocess`, `aiohttp`, `trio` and `anyio`. [observed]

- `devcontainer-config/cc-sni-proxy.py` is the only long-running asyncio code.
- `runs/review-arms/crb/shims-live/openai/__init__.py` awaits `asyncio.to_thread` in a short-lived client. It starts no background task.
- The other hits are prose or saved run data: `scripts/lib/runtime-log.sh` and `skills/dev-cycle/SKILL.md`, and under `runs/review-arms/` four saved reviews and seven saved transcripts (`git grep` finds the transcripts; plain `rg` skips them).

## Invariants

- A name is checked before any upstream connection is made. The fix touches nothing before the `ALLOW` line except registering the task. [observed]
- The log's line shapes stay as they are: `init-firewall.sh` greps `REJECT sni=… orig_dst=…`, and `scripts/lib/runtime-log.sh` reads the others. [observed]
- A half-closed connection keeps carrying the other direction (today, until a collection). [observed in the probe]

## Prior art

None in the repo for holding tasks. The strong set with a done callback is the pattern Python's own `create_task` documentation recommends. [assumed: from memory, no network here]

## Gotchas

- Failure-pattern grep: no matches found
- (That grep was `grep -inE 'asyncio|sni-proxy|half-clos|garbage|weakref|gather|relay' docs/failure-patterns.md`.)
- The module docstring says bytes are spliced "until either side closes". The code waits for both sides, and fix 3 keeps that.
- `gather` turns off the warning for the pumps it creates (`tasks.py:825`), so one dropped connection prints one warning, not three.
- The warning can read `coro=<handle() done` or `coro=<handle() running`, depending on the order in which Python finalises the objects. Both were seen here for the same state.

## For the dev cycle

1. **One roadmap item, one build unit: "proxy: hold each relay, end both sides on a reset, and probe quiet connections".** `cc-sni-proxy.py` is an enforcement file, so the commit needs a `Live-verified:` trailer (the gate refuses `Host-tool-tested:` alone for this file) and the plan needs a pre-mortem. It reaches a running sandbox only with the next release and image rebuild. The draft change:

```diff
--- a/devcontainer-config/cc-sni-proxy.py
+++ b/devcontainer-config/cc-sni-proxy.py
@@ -54,6 +54,7 @@
 HELLO_MAX = 65536             # a ClientHello larger than this is not a ClientHello
 HELLO_TIMEOUT = 10.0
 CONNECT_TIMEOUT = 10.0
+KEEPALIVE = (30, 30, 29)      # idle s, interval s, probes: under conntrack's 60 s for a half-closed flow; ~15 min in all
 READY_TIMEOUT = 30.0          # daemonize(): how long the parent waits for the child to bind
 LABEL = re.compile(r"^[a-z0-9]([a-z0-9-]*[a-z0-9])?$")
 
@@ -172,17 +173,22 @@
 
 
 async def pump(reader, writer):
-    try:
-        while data := await reader.read(65536):
-            writer.write(data)
-            await writer.drain()
-        if writer.can_write_eof():
-            writer.write_eof()
-    except OSError:
-        pass
+    """Copy one direction, then pass the end of file on. An OSError (a reset) is
+    the caller's: it ends the whole connection, not this direction alone."""
+    while data := await reader.read(65536):
+        writer.write(data)
+        await writer.drain()
+    if writer.can_write_eof():
+        writer.write_eof()
+
+
+RELAYS = set()                # strong references to running handle() tasks
 
 
 async def handle(client_r, client_w, allow, upstream_port):
+    task = asyncio.current_task()
+    RELAYS.add(task)
+    task.add_done_callback(RELAYS.discard)
     orig = original_dst(client_w.get_extra_info("socket"))
     up_w = None
     try:
@@ -205,8 +211,16 @@
             log(f"FAIL sni={sni} orig_dst={orig}: {e} (name unresolvable, or address not admitted by the ipset)")
             return
         log(f"ALLOW sni={sni} -> {ip}:{upstream_port} orig_dst={orig}")
-        up_w.write(raw)
-        await asyncio.gather(pump(client_r, up_w), pump(up_r, client_w), return_exceptions=True)
+        try:
+            for w in (client_w, up_w):
+                sock = w.get_extra_info("socket")
+                sock.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
+                for opt, value in zip((socket.TCP_KEEPIDLE, socket.TCP_KEEPINTVL, socket.TCP_KEEPCNT), KEEPALIVE):
+                    sock.setsockopt(socket.IPPROTO_TCP, opt, value)
+            up_w.write(raw)
+            await asyncio.gather(pump(client_r, up_w), pump(up_r, client_w))
+        except OSError:
+            pass
     finally:
         for w in (client_w, up_w):
             if w is not None:
```

   The draft tests go in `test/test_cc_sni_proxy.py`, before `class RootRefusal`, with `asyncio`, `gc` and `struct` added to its imports. On today's proxy all four fail. On fix 2 (the strong reference alone) the two reset tests and the keepalive test fail. On the draft without keepalive only the keepalive test fails. On the draft all pass, in 21 runs of 21.

```python
class Relay(unittest.TestCase):
    """In-process, so a test can force the garbage collection that drops a relay
    nothing refers to. Peers are plain sockets: a stream would keep the relay alive."""

    def relay(self, scenario):
        async def main():
            loop = asyncio.get_running_loop()
            allow = proxy.Allowlist(exact=["localhost"])
            with socket.create_server(("127.0.0.1", 0)) as listener, socket.socket() as client:
                listener.setblocking(False)
                client.setblocking(False)
                server = await asyncio.start_server(
                    lambda r, w: proxy.handle(r, w, allow, listener.getsockname()[1]), "127.0.0.1", 0)
                async with server:
                    await loop.sock_connect(client, server.sockets[0].getsockname())
                    record, _ = client_hello("localhost")
                    await loop.sock_sendall(client, record)
                    upstream, _ = await asyncio.wait_for(loop.sock_accept(listener), 5)
                    with upstream:
                        upstream.setblocking(False)
                        self.assertEqual(await loop.sock_recv(upstream, 65536), record)
                        await scenario(loop, client, upstream)
        asyncio.run(main())

    async def read(self, loop, sock):
        return await asyncio.wait_for(loop.sock_recv(sock, 65536), 5)

    async def let_go(self):
        for _ in range(100):
            if not proxy.RELAYS:
                return
            await asyncio.sleep(0.05)
        self.fail("the relay is still held")

    @staticmethod
    def reset(sock):
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_LINGER, struct.pack("ii", 1, 0))
        sock.close()

    def test_half_closed_client_still_gets_the_answer_after_a_collection(self):
        async def scenario(loop, client, upstream):
            client.shutdown(socket.SHUT_WR)
            self.assertEqual(await self.read(loop, upstream), b"")   # the end of file came through
            gc.collect()
            await loop.sock_sendall(upstream, b"late answer")
            self.assertEqual(await self.read(loop, client), b"late answer")
            upstream.shutdown(socket.SHUT_WR)
            self.assertEqual(await self.read(loop, client), b"")
            await self.let_go()
        self.relay(scenario)

    def test_upstream_reset_ends_the_client_connection(self):
        async def scenario(loop, client, upstream):
            self.reset(upstream)
            self.assertEqual(await self.read(loop, client), b"")
        self.relay(scenario)

    def test_client_reset_ends_the_upstream_connection(self):
        async def scenario(loop, client, upstream):
            self.reset(client)
            self.assertEqual(await self.read(loop, upstream), b"")
        self.relay(scenario)

    def test_a_half_closed_relay_keeps_both_connections_probed(self):
        async def scenario(loop, client, upstream):
            client.shutdown(socket.SHUT_WR)
            self.assertEqual(await self.read(loop, upstream), b"")
            await asyncio.sleep(0.1)                                 # let the kernel see the last ACK
            with open("/proc/net/tcp") as f:
                rows = [line.split() for line in f]
            for peer, state in ((upstream, "05"), (client, "08")):   # FIN_WAIT2, CLOSE_WAIT
                ends = ["%04X" % addr[1] for addr in (peer.getpeername(), peer.getsockname())]
                timer = [r[5] for r in rows if [r[1][-4:], r[2][-4:], r[3]] == ends + [state]]
                self.assertEqual(len(timer), 1)                      # the proxy's end of this connection
                kind, left = timer[0].split(":")
                self.assertEqual(kind, "02")                         # its keepalive timer is running
                self.assertLessEqual(int(left, 16) / os.sysconf("SC_CLK_TCK"), proxy.KEEPALIVE[0])
        self.relay(scenario)
```

   The socket options sit inside the `try` on purpose. Outside it, an upstream that resets at once can already have left the socket closed, and the connection then logs an unhandled `Bad file descriptor`: up to all 300 in a probe, depending on when the reset lands. Inside it, none did. No drafted test covers that.

   **Live check for the trailer**, which needs the real firewall: through the proxy, half-close, have the upstream answer after more than 60 seconds, and see the answer arrive.

   For the pre-mortem, the ways this change could fail:
   - A late answer is still lost in the sandbox, because the tracker's entry went despite the probes. Loopback tests cannot see this; the live check can.
   - It admits a connection it should refuse. The name check and the connect are untouched, and the build's diff should show that.
   - Relays pile up until the proxy cannot accept, which cuts off all outside access and can flood the log, and the restart that clears it also erases the log. "What it costs" above has the numbers, the trigger and what stays unbounded.
   - A network outage of about 15 minutes ends idle open connections that could have resumed.
   - A reset on one side now cuts data still on its way to the other. Bytes already handed to the other socket are still sent: a slow client whose upstream reset got the same share as today (5.98 of 10.13 MB in both), then an end of file instead of silence.

2. **How to read the digest's line until then.** It should not be called harmless, and it is not a failed connection, so decision 039's trigger (failed connections to addresses the resolver did not pin) stays unfired. One line that would mislead the digest is a `FAIL` with `Too many open files`: it is the proxy's own limit, not a pin. No digest text needs to change. A record can say: "one relay dropped after its client had ended its side; the client may have lost a late answer or the end of an upload; fixed by the roadmap item above".
3. **After the fix ships**, the same warning naming `handle()` means the fix failed, and deserves a look.
4. **Earlier cycle records** (three of 2026-12-14 and the first of 2026-12-15) call the warning "teardown". H3 refutes that. Their decision, that it is not a failed connection, still stands.

## Files read

Last verified: 2026-12-22

docs/working/briefs/2026-12-22-sni-proxy-destroyed-task.md
devcontainer-config/cc-sni-proxy.py
devcontainer-config/init-firewall.sh
test/test_cc_sni_proxy.py
test/cc-sni-proxy-unittest.bats
scripts/lib/runtime-log.sh
skills/dev-cycle/SKILL.md
hooks/live-verify-gate.sh
docs/failure-patterns.md
docs/working/cycles/
runs/review-arms/crb/shims-live/openai/__init__.py

Outside the repo: `/usr/lib/python3.11/asyncio/` (`streams.py`, `selector_events.py`, `tasks.py`, `runners.py`, `base_events.py`), and `/run/cc-sni-proxy/proxy.log`, for the warning lines, line counts and nearby times only. `/usr/local/bin/cc-sni-proxy.py`, the running copy, is identical to the repo's.

## Appendix: the probes

Loopback only, no root, no effect on the running proxy. Put both files in an empty directory and run them there; `natural.py` leaves a temp directory in it.

`timeout 40 python3 probe.py PROXY.py STATE collect` (or `control` for no collection). A state is one or more steps joined by `+`: `idle`, `client_not_reading`, `up_not_reading`, `up_tail`, `client_eof`, `up_eof`, `client_close`, `up_close`, `client_rst`, `up_rst`, `no_late`; or `before_relay:resolving`, `before_relay:connecting`.

```python
"""Hermetic reachability probe for cc-sni-proxy.handle() (loopback only, no root).
usage: probe.py PROXY.py STATE collect|control"""
import asyncio, gc, importlib.util, io, os, socket, struct, sys, threading, time, weakref
PROXY, STATE, MODE = sys.argv[1:4]
spec = importlib.util.spec_from_file_location("px", PROXY)
px = importlib.util.module_from_spec(spec); spec.loader.exec_module(px)
gc.disable()                                    # only forced collections run
tasks = []                                      # weak references only
_orig_dst = px.original_dst                     # called first thing in handle(): note its task
def noting_dst(sock):
    tasks.append(weakref.ref(asyncio.current_task())); return _orig_dst(sock)
px.original_dst = noting_dst

def hello(name=b"localhost"):
    sni = struct.pack("!BH", 0, len(name)) + name
    sni = struct.pack("!H", len(sni)) + sni
    ext = struct.pack("!HH", 0, len(sni)) + sni
    body = b"\x03\x03" + bytes(32) + b"\0" + b"\0\2\x13\x01" + b"\1\0" + struct.pack("!H", len(ext)) + ext
    hs = b"\1" + len(body).to_bytes(3, "big") + body
    return b"\x16\x03\x01" + struct.pack("!H", len(hs)) + hs

def path(loop, task):
    """Shortest strong path from what a running loop holds to the task."""
    skip = (type, type(sys), type(path))
    roots = [("selector", loop._selector), ("ready", list(loop._ready)), ("timers", list(loop._scheduled))]
    seen, q = {id(tasks), id(roots)}, [(o, n) for n, o in roots]
    keep = []
    while q:
        o, p = q.pop(0)
        if id(o) in seen or isinstance(o, skip): continue
        seen.add(id(o)); keep.append(o)
        if o is task: return p
        if o is loop: continue
        for r in gc.get_referents(o):
            t = type(r).__name__
            q.append((r, p if t in ("dict", "tuple", "list", "cell", "method", "builtin_function_or_method") else p + " > " + t))
    return "NONE"

def flood(s):
    s.setblocking(False); n = 0; idle = 0
    while idle < 5:
        try: n += s.send(b"x" * 65536); idle = 0
        except BlockingIOError: idle += 1; time.sleep(0.05)
    s.setblocking(True); return n
def rst(s):
    s.setsockopt(socket.SOL_SOCKET, socket.SO_LINGER, struct.pack("ii", 1, 0)); s.close()
def drain(s, t=1.5):
    """('EOF'|'RESET'|'SILENCE'|'CLOSED BY US', bytes read)"""
    if s.fileno() < 0: return "gone", 0
    s.settimeout(t); n = 0
    try:
        while d := s.recv(1 << 20): n += len(d)
        return "EOF", n
    except socket.timeout: return "SILENCE", n
    except OSError as e: return "RESET", n

def driver(loop, port, up, done):
    call = lambda f: asyncio.run_coroutine_threadsafe(f, loop).result(10)
    async def collect(): 
        r = tasks[0]() if tasks else None
        p = path(loop, r) if r is not None else "task already finished"
        del r
        n = gc.collect() if MODE == "collect" else None
        return p
    c = socket.create_connection(("127.0.0.1", port))
    if STATE.startswith("before_relay:"):   # client half-closes while the proxy still resolves or connects
        c.sendall(hello()); time.sleep(.2); c.shutdown(socket.SHUT_WR); time.sleep(.3)
        p = call(collect()); time.sleep(.2)
        print(f"STATE {STATE} [{MODE}]\n  path: {p}\n  task after: {'alive' if tasks[0]() else 'gone'}", flush=True)
        os._exit(0)
    c.sendall(hello())
    u, _ = up.accept(); u.settimeout(5); u.recv(65536); time.sleep(.2)
    sent_c = sent_u = 0
    for step in STATE.split("+"):
        if step == "idle": pass
        elif step == "up_not_reading": sent_c += flood(c)
        elif step == "client_not_reading": sent_u += flood(u)
        elif step == "up_tail":             # leave 1..64 KiB unsent in the proxy, below drain()'s limit
            t = [t for t in list(loop._transports.values()) if t.get_extra_info("peername") == u.getsockname()][0]
            c.settimeout(5)
            while not t.get_write_buffer_size(): c.sendall(b"x" * 4096); sent_c += 4096; time.sleep(.002)
            print("  unsent tail held by the proxy:", t.get_write_buffer_size()); del t
        elif step == "no_late": pass
        elif step == "client_eof": c.shutdown(socket.SHUT_WR)
        elif step == "up_eof": u.shutdown(socket.SHUT_WR)
        elif step == "client_close": c.close()
        elif step == "up_close": u.close()
        elif step == "client_rst": rst(c)
        elif step == "up_rst": rst(u)
        else: raise SystemExit("bad step " + step)
        time.sleep(.3)
    p = call(collect()); time.sleep(.3)
    alive = bool(tasks[0]())
    # the upstream now answers late; does the client get it?
    late = "-"
    if u.fileno() >= 0 and "no_late" not in STATE and "up_eof" not in STATE and "client_not_reading" not in STATE:
        try: u.sendall(b"LATE" * 10); sent_u += 40; late = "sent"
        except OSError as e: late = type(e).__name__
    res = {}
    ts = [threading.Thread(target=lambda k=k, s=s: res.__setitem__(k, drain(s))) for k, s in (("client", c), ("up", u))]
    [t.start() for t in ts]; [t.join() for t in ts]
    print(f"STATE {STATE} [{MODE}]\n  path: {p}\n  task after: {'alive' if alive else 'gone'}\n"
          f"  client sees {res['client'][0]}, got {res['client'][1]} of {sent_u} bytes; late answer: {late}\n"
          f"  upstream sees {res['up'][0]}, got {res['up'][1]} of {sent_c} bytes", flush=True)
    loop.call_soon_threadsafe(done.set)

async def main():
    up = socket.create_server(("127.0.0.1", 0), backlog=0 if STATE.endswith(":connecting") else None)
    if STATE.endswith(":connecting"):       # fill the accept queue, so the proxy's SYN goes unanswered
        fill = [socket.socket() for _ in range(4)]
        for f in fill: f.setblocking(False); f.connect_ex(up.getsockname())
        await asyncio.sleep(.2)
    if STATE.endswith(":resolving"):
        real = socket.getaddrinfo; socket.getaddrinfo = lambda *a, **k: (time.sleep(3), real(*a, **k))[1]
    al = px.Allowlist(exact=["localhost"])
    srv = await asyncio.start_server(lambda r, w: px.handle(r, w, al, up.getsockname()[1]), "127.0.0.1", 0)
    done = asyncio.Event()
    threading.Thread(target=driver, args=(asyncio.get_running_loop(), srv.sockets[0].getsockname()[1], up, done), daemon=True).start()
    await asyncio.wait_for(done.wait(), 30)
asyncio.run(main())
```

`timeout 70 python3 natural.py PROXY.py gc` (or `INT`, `TERM`), beside `probe.py`:

```python
"""The unmodified proxy as its own process, nothing forced: (1) how many later ordinary
connections until a half-closed one is dropped by the collector's own schedule;
(2) what shutdown prints. usage: natural.py PROXY.py gc|INT|TERM"""
import os, re, signal, socket, subprocess, sys, tempfile, time
src = open("probe.py").read(); ns = {"struct": __import__("struct")}
exec(src[src.index("def hello("):src.index("def path(")], ns); hello = ns["hello"]
up = socket.create_server(("127.0.0.1", 0)); s = socket.socket(); s.bind(("127.0.0.1", 0)); port = s.getsockname()[1]; s.close()
d = tempfile.mkdtemp(dir="."); open(d + "/al", "w").write("localhost\n"); log = open(d + "/log", "w")
pr = subprocess.Popen([sys.executable, sys.argv[1], "--listen", f"127.0.0.1:{port}", "--allowlist", d + "/al",
                       "--upstream-port", str(up.getsockname()[1])], stdout=log, stderr=log)
def conn():
    for _ in range(100):
        try: c = socket.create_connection(("127.0.0.1", port)); break
        except OSError: time.sleep(.05)
    c.sendall(hello()); u, _ = up.accept(); u.recv(65536); return c, u
try:
    c, u = conn()
    if sys.argv[2] == "gc":
        c.shutdown(socket.SHUT_WR); c.setblocking(False); t = time.time(); seen = None
        for n in range(1, 20001):
            a, b = conn(); b.sendall(b"ok"); a.recv(9); a.close(); b.close()
            try: seen = c.recv(9)
            except BlockingIOError: pass
            except OSError as e: seen = e
            if seen is not None or time.time() - t > 45: break
        print(f"after {n} ordinary connections, {time.time()-t:.1f} s: half-closed client saw {seen!r}")
    else:
        c2, u2 = conn(); c2.shutdown(socket.SHUT_WR); time.sleep(.3)
        pr.send_signal(getattr(signal, "SIG" + sys.argv[2])); pr.wait(10)
        for n, x in (("open client", c), ("half-closed client", c2)):
            x.settimeout(2)
            try: r = x.recv(9)
            except OSError as e: r = e
            print(f"SIG{sys.argv[2]}: exit {pr.returncode}; {n} saw {r!r}")
finally:
    if pr.poll() is None: pr.terminate(); pr.wait(5)
    out = re.sub(r"(?m)^.* (ALLOW|listening) .*\n", "", open(d + "/log").read())
    print("log, without ALLOW lines:", out.strip()[:3000] or "(nothing)", "| warnings:", out.count("Task was destroyed"))
```
