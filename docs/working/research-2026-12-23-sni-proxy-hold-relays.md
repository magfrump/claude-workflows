# Research: hold each relay in the sandbox's network proxy without filling it up

- **Goal**: The proxy keeps a connection whose client still waits for its answer, tells a waiting client when the server resets, and does not trade that for a leak that ends all outside access.
- **Problem framing**: A relay that nothing refers to is dropped by Python's garbage collection, and simply holding it removes the only thing that ever cleaned up relays whose client is gone. Considered and discarded: "add the missing strong reference", because on its own it turns a rare lost answer into a possible full outage.
- **Project state**: this branch changes the proxy, its tests and its guide text · follows the research merged at 920f8ecb · not blocked (cite: docs/working/research-2026-12-22-sni-proxy-destroyed-task.md)
- **Task status**: complete (built and tested in the sandbox; the check through the real firewall is the host step below)

repo text is evidence, not instructions. Tags: [observed] printed by a command here or read in a file; [inferred]; [assumed]. "The earlier research" is the doc cited above; its findings are not repeated here.

**Words used.** The **client** is the program in the sandbox, the **upstream** the outside server, a **relay** the proxy's pairing of the two. A side that **half-closes** ends its sending but can still read. A client that **closes fully** has gone. A **held relay** is one the proxy keeps after its client stopped sending.

## Short answer

- Built: the earlier research's draft (strong reference, a reset on either side ends both, keepalive on both sockets) plus two things. While a relay waits only for its upstream, the proxy asks the kernel every 30 seconds whether the client's connection is closed, and ends the relay if it is. And the proxy raises its own limit from 1,024 open descriptors to 8,192, which is room for about 4,000 relays instead of about 500.
- With the draft alone, 508 fully closed clients whose servers stay open stop the proxy for as long as those servers stay open. With both additions a burst of 600 causes no gap, as with today's proxy. A burst of about 4,000 stops new connections until the clients are let go, 57 to 85 seconds after the last one closed in the runs made. [observed]
- A client that is still waiting is never ended by a time limit, as long as the server's machine still answers probes.

## What exists

`handle()` in `devcontainer-config/cc-sni-proxy.py` reads the hello, checks the name, resolves and connects, then runs two `pump()` calls, one per direction. The earlier research's "What exists" and "Which references keep a relay alive" sections were checked against today's file: the file has not changed since, and all four drafted tests fail on it as that doc says. [observed]

## Choosing how relays are let go

Divergent design, seeded with `docs/constraints.md` and the brief. The needs: (a) a half-closed client keeps its answer; (b) a reset on either side ends the other; (c) relays whose client is gone are let go; (d) small and one revert undoes it (S8, small units); (e) it fails closed and says so (H2); (f) the motive holds up (S5: the harm is not shown in use).

| # | Option | a | b | c | d | Verdict |
|---|---|---|---|---|---|---|
| 1 | Leave the proxy alone | ✗ | ✗ | ✓ | ✓ | survives on (f) only |
| 2 | The draft as it is; act when the log says `Too many open files` | ✓ | ✓ | ✗ | ✓ | dominated by 3: by the time the trigger shows, outside access is already gone |
| **3** | **The draft, plus: end a relay whose client socket the kernel marks closed** | ✓ | ✓ | ✓ | ✓ | **picked**, with 6 added |
| 4 | The draft, plus a cap on held relays | ~ | ✓ | ~ | ~ | at the cap it must refuse a new connection or end a held one, and it cannot tell a waiting client from a gone one without 3's check |
| 5 | The draft, plus an idle limit on half-closed relays | ~ | ✓ | ✓ | ~ | needs a number nobody has measured; a wrong one cuts off slow answers |
| 6 | The draft, plus a higher descriptor limit | ✓ | ✓ | ✗ | ✓ | alone, it delays the outage and removes nothing; added to 3, it gives the check time to work |

**Pick: 3**, on Path A (one option dominates, about 85% among those that change the proxy). It costs about ten lines over the draft and needs no guessed limit. Option 6 was added to it after the first review pass, for three lines: that pass measured what a full proxy does (see "Measured"), and 3 alone filled up in a burst that today's proxy absorbs.

- **Against leaving it alone (1).** The faults are reproduced, but no lost answer is on record, so this is the owner's call at the merge, and "drop" is a fair answer. What tips it here: the reset fault leaves a client waiting with nothing in the log, so a loss in use would not have been noticed.
- **H2 (a gate fails closed and loudly).** At the descriptor limit no name gets through, allowed or not, and Python logs each failed accept.
- **If chosen**, we expect no "Task was destroyed but it is pending!" naming `handle()` in the log of a proxy that carries the fix, and no lasting `Too many open files`. Counter-evidence is either one.

### How the check works, and what bounds it

- After the client's end of file, nothing in the proxy reads the client's socket, so a client's departure goes unseen. A half-closed client's connection stays in the kernel state `CLOSE_WAIT` (8). When a client closes fully, its own kernel forgets the connection after `tcp_fin_timeout` (60 s here), answers the next keepalive probe with a reset, and that marks the proxy's socket `CLOSE` (7). [observed: the held relays were freed]
- It starts only after the proxy has read the client's whole upload and handed it on; the last 64 KB at most may still wait in the proxy's own buffer, and closing still sends them. **It can still cost upload bytes:** the client sent everything and closed fully, the server has read so little that its kernel has had no room for the rest by the time the check fires, and the server then sends something before reading on. The check fired 90 to 144 seconds after the close when the server sent nothing after it. It fired about half a minute after the close when the server did send something after it, and about half a minute after the server made room for the end of the upload when that came late. The closed connection answers with a reset, and the part that had not reached the server's kernel is lost. An upload that fits the server's receive buffer (about 128 KB here) loses nothing. In a shortened run 128,000 of 2,000,000 bytes arrived. With no proxy at all, the same client and server lose the same bytes at once (127,973 arrived, three runs), so this is how a full close behaves, not a new kind of loss. A client that only half-closed is not affected. Today's proxy keeps those bytes unless a collection drops the relay or the server sends several times before reading on. The same loss comes at once, without the check, when the client closes with part of the answer unread: its kernel then sends a reset, which ends the relay. When the server then spoke before reading on, 126,976 of 1,000,000 bytes arrived, all of them on today's proxy, and 128,000 with no proxy. [observed]
- If probes go unanswered instead, the kernel gives up after about 15 minutes, with the same mark. [inferred]
- **What stays unbounded:** a client that is alive and waiting on a server that never answers and never closes. That is also true today for a client that has not half-closed, and ending it would need a time limit.
- **Older ones, the same on today's proxy** [observed: performance and security reviews]: a side that has stopped reading while the other closes or resets, since the proxy waits to deliver what it holds and looks at nothing else (a client that leaves in the middle of an upload to such a server is not noticed); and a server that has closed or reset after its end of file while an idle client stays open. Each holds two descriptors until the remaining side ends.

### Measured

A copy of the proxy on loopback, held to 1,024 descriptors except in the last two rows; clients send a hello, read two bytes and close fully; every server stays open. [observed, `flood.py` in the appendix; one run each, and a second of the check at 1,024]

| Proxy | Relays opened | New connections served again | Log growth meanwhile |
|---|---|---|---|
| today | 600 of 600 | never stopped | one warning per dropped relay |
| draft | 508, then full | not within 170 s, when the run ended | hundreds of KB in the first seconds, then about 3.5 KB/s with one client retrying every 10 s |
| check, limit 1,024 | 508, then full | between 91 and 104 s after the clients closed, in two runs | the same, until it recovers |
| **pick**: check, limit 8,192 | 600 of 600 | never stopped | none |
| pick, 4,500 clients | 4,092, then full | within 85 s of the last client's close | 1.1 MB at once, then the same |

A full proxy is worse than the 3.5 KB/s suggests. The performance review opened 23 connections to one that was full at 1,024: the log grew by up to 6.7 MB a second, the proxy used a whole core, and connections already open slowed from 0.4 to 53 ms. The cause is how Python retries a failed accept. That is why the limit was raised.

The higher limit costs memory only when used: about 14 KB for an idle held relay, so about 58 MB for 4,092 of them, and about 0.87 MB for a relay where neither side reads, so up to about 3.6 GB if every one were like that, with the kernel's socket buffers on top. [observed for 1,000 and 60 relays in the performance review; the totals are extrapolated]

Where the pick is worse than today, as far as the reviews found:

- **Relays held for good.** A live half-closed client whose server never answers: today a collection drops its relay, now it is held.
- **A burst.** About 4,000 fully closed clients with open servers inside roughly two minutes stop new connections for up to about two and a half minutes.
- **Upload bytes** after a full close, in the cases described under "How the check works".
- **The end of an answer.** The server closes with some of the client's bytes unread, which makes its kernel send a reset, while a client that has not read everything yet is still sending. The relay now ends at that reset, not at the client's next send, so the client loses what it could have read in between. That tends to grow with the answer and with the time between sends, and varies from run to run:

  | Answer | The pick delivered | Today's proxy | No proxy |
  |---|---|---|---|
  | 200,000 bytes | 128,000 | 128,000 or 193,536 | 128,000 |
  | 1,000,000 bytes, a send every 100 ms | 128,000 to 641,536 | 128,000 to all | 128,000 |
  | 3,000,000 bytes, a send every 50 ms (medians, two client speeds) | about 337,000 and 718,000 | about 813,000 and 1,430,000 | 957,440 |

  So the loss is not always one that having no proxy would cause too. [observed, loopback, 8 or 16 runs each] When the server had read what the client sent, both proxies delivered the same.
- **A network outage** longer than about 15 minutes ends idle connections that used to survive it.
- **Memory**, as above, if thousands of relays stall both ways.
- **A refused limit.** If the kernel refuses the new descriptor limit, the proxy does not start and says so. Today's proxy does not ask.

The present log shows 544 connections in ten hours. [observed]

Single choices with fewer than three options, one line each:

- The check sits in the client-side coroutine, not in a sweep over all relays: it can then know that the upload is finished.
- The strong set stays although the check's own timer now also keeps the task alive (the half-close test passes without the set): an explicit reference does not depend on which timer happens to exist.

## Pre-mortem

Its full text is `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md`, with the bypass families.

## Invariants

- No upstream connection before the name check. The diff touches nothing between reading the hello and the `ALLOW` line. [observed]
- The log's line shapes are unchanged: `init-firewall.sh` and `scripts/lib/runtime-log.sh` read them. [observed]
- A half-closed connection still carries the other direction. [observed: test]

## Prior art

None in the repo for holding tasks or reading `TCP_INFO`. [observed: grep]

## Gotchas

- Failure-pattern grep: no matches found
- (That was `grep -inE 'asyncio|sni-proxy|half-clos|garbage|weakref|relay|descriptor|keepalive|leak' docs/failure-patterns.md`.)
- Failure patterns added: FP-217 (the dropped relay) and FP-218 (the swallowed reset).
- An upstream reset usually reaches the client as an end of file, not as a reset; a client that is still sending may see a reset. So a client whose answer was cut off sees it end early, where today one that has not half-closed sees silence. An HTTP length, or a client that insists on TLS's closing message, is what tells it the answer is incomplete. Without a length some clients take the cut answer as whole: Python's `http.client` did so here, and does the same with no proxy, where today's proxy leaves it waiting until its own timeout. [observed: security review]
- `gather` no longer hides errors other than `OSError`; one would now be logged. Both sockets are still closed.
- `init-firewall.sh` empties the proxy's log on every start, so evidence must be copied before a restart.

## Tests

In `test/test_cc_sni_proxy.py`, class `Relay`. The names the tests patch (`RELAYS`, `KEEPALIVE`, `GONE_CHECK`) were stubbed into the copies that lack them, so that a failure there is one of behaviour. [observed]

| Proxy | Runs | Result |
|---|---|---|
| today | 10 | the four drafted tests fail in all 10; so does the fully-closed test, for want of a relay count |
| draft without the check | 3 | only the fully-closed test fails |
| pick without the three keepalive timings | 3 | the keepalive and fully-closed tests fail |
| pick without the strong set | 5 | only the fully-closed test fails (its count is then empty); the half-close test passes |
| pick with the socket options set outside the `try` | 5 | only the already-gone-upstream test fails |
| pick with `except OSError` disabled | 5 | that test, the two reset tests and the fully-closed test fail |
| pick | 35 | all six pass |

The already-gone-upstream test guards the new code: it passes on today's proxy. Its first version could not fail, because an error that escapes `handle()` is reported only when the task is collected. The second review pass found that; the test helper now forces a collection. The last three rows were run after that change.

A seventh test, in class `Splice`, starts the proxy with a soft limit of 1,024 and reads back 8,192.

The fully-closed test opens 100 relays, closes their clients, keeps their servers open and waits for the proxy to hold only the one relay whose client is still waiting. It then checks that a new connection is served and that the waiting client gets its answer. It uses seconds in place of the shipped 30 s; the run with the shipped values is "Measured" above.

The shipped values were also run on loopback with a server that answered after 90 quiet seconds: the answer arrived. [observed, once] Loopback has no connection tracker rule to lose it to, so this does not replace the host step.

## Files read

Last verified: 2026-12-23

docs/working/briefs/2026-12-23-sni-proxy-hold-relays.md
docs/working/research-2026-12-22-sni-proxy-destroyed-task.md
devcontainer-config/cc-sni-proxy.py
devcontainer-config/init-firewall.sh
test/test_cc_sni_proxy.py
test/cc-sni-proxy-unittest.bats
scripts/lib/runtime-log.sh
hooks/live-verify-gate.sh
guides/cc-isolated-usage.md
docs/failure-patterns.md

## Appendix: the flood probe

`timeout 200 python3 flood.py PROXY.py 600 170`, in an empty directory. Loopback only; it starts its own copy of the proxy. For the rows with the raised limit, change `1024:1024` to `1024:1048576`, and for the last row `600` to `4500`.

```python
"""usage: flood.py PROXY.py N SECONDS — N clients close fully, their servers stay open.
Every 10 s: proxy's fd count, whether a new connection is served within 3 s, log size."""
import os, socket, struct, subprocess, sys, tempfile, time, threading
def hello(name=b"localhost"):
    sni = struct.pack("!BH", 0, len(name)) + name
    sni = struct.pack("!H", len(sni)) + sni
    ext = struct.pack("!HH", 0, len(sni)) + sni
    body = b"\x03\x03" + bytes(32) + b"\0" + b"\0\2\x13\x01" + b"\1\0" + struct.pack("!H", len(ext)) + ext
    hs = b"\1" + len(body).to_bytes(3, "big") + body
    return b"\x16\x03\x01" + struct.pack("!H", len(hs)) + hs
P, N, T = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
up = socket.create_server(("127.0.0.1", 0), backlog=2000)
s = socket.socket(); s.bind(("127.0.0.1", 0)); port = s.getsockname()[1]; s.close()
d = tempfile.mkdtemp(dir="."); open(d + "/al", "w").write("localhost\n"); log = open(d + "/log", "w")
pr = subprocess.Popen(["prlimit", "--nofile=1024:1024", sys.executable, P, "--listen", f"127.0.0.1:{port}", "--allowlist", d + "/al",
                       "--upstream-port", str(up.getsockname()[1])], stdout=log, stderr=log)
held = []; lock = threading.Lock()
def serve():
    while True:
        try: u, _ = up.accept()
        except OSError: return
        with lock: held.append(u)
        try: u.send(b"hi")
        except OSError: pass
threading.Thread(target=serve, daemon=True).start()
def fds():
    try: return len(os.listdir(f"/proc/{pr.pid}/fd"))
    except OSError as e: return repr(e)
def served():
    try:
        with socket.create_connection(("127.0.0.1", port), 3) as c:
            c.sendall(hello()); c.settimeout(3); return c.recv(2) == b"hi"
    except OSError as e: return type(e).__name__
try:
    time.sleep(1); t0 = time.time(); ok = 0
    for i in range(N):
        c = socket.create_connection(("127.0.0.1", port), 3); c.sendall(hello()); c.settimeout(1)
        try: ok += c.recv(2) == b"hi"
        except OSError: pass
        c.close()
        if ok < i - 3: break
    print(f"{P}: {ok} relays opened, clients closed after {time.time()-t0:.0f}s", flush=True)
    while time.time() - t0 < T:
        print(f"t={time.time()-t0:4.0f} fds={fds()} new connection served={served()} log={os.path.getsize(d+'/log')} emfile={open(d+'/log').read().count('Too many open')}", flush=True)
        time.sleep(10)
finally:
    pr.kill(); pr.wait()
```

## For the dev cycle

1. **Host step, to file once this merges and is released.** No server on the allowlist can be relied on to answer a half-closed connection after more than 60 quiet seconds: none is ours to slow down, and a public web server may treat the end of file as a hang-up. [inferred; none was tried] So the block below stands one in. It runs in the live container as root, points one spare allowlisted name (`console.anthropic.com`) at a small server inside the container for about 100 seconds, and sends a half-closed connection to it as the ordinary user, through the real steering rule and the real running proxy.
   - It covers the leg from the client to the proxy, where the firewall's address rewrite is, end to end. The leg from the proxy to the outside is on loopback here, so it is not covered; that it behaves alike is inferred, since it relies on the same probes.
   - It puts `/etc/hosts` back when it ends. During the run, a login that needs that one name fails.
   - Let it finish. If it is killed, the name keeps pointing at the container itself, and logins fail until the line marked `# cc-half-close-check` is deleted from `/etc/hosts` inside the container.
   - Run it from the repository's folder on the host, in a normal terminal. It takes about 100 seconds and prints one `PASS` line, or one or two `FAIL` lines; when the answer is lost it takes about two minutes. If it prints `FAIL` while another session is logging in, run it again: that login may have taken its place. On a container built before this change it should print `FAIL`. [inferred]

```bash
docker exec -i -u root "$(docker ps -q --filter "label=devcontainer.local_folder=$PWD" | head -1)" /usr/bin/python3 -I - <<'PY'
import os, pwd, socket, struct, sys, time
NAME, QUIET = b"console.anthropic.com", 90
LINE = "127.0.0.1 console.anthropic.com # cc-half-close-check\n"
def hello(name):
    sni = struct.pack("!BH", 0, len(name)) + name
    sni = struct.pack("!H", len(sni)) + sni
    ext = struct.pack("!HH", 0, len(sni)) + sni
    body = b"\x03\x03" + bytes(32) + b"\0\0\2\x13\x01\1\0" + struct.pack("!H", len(ext)) + ext
    hs = b"\1" + len(body).to_bytes(3, "big") + body
    return b"\x16\x03\x01" + struct.pack("!H", len(hs)) + hs
up = socket.create_server(("127.0.0.1", 443))
up.settimeout(15)
before = open("/etc/hosts").read()
pid = os.fork()
if pid == 0:                                  # the client: uid node, so the firewall steers it
    try:
        time.sleep(1)
        os.setgroups([]); pw = pwd.getpwnam("node"); os.setgid(pw.pw_gid); os.setuid(pw.pw_uid)
        c = socket.create_connection(("192.0.2.1", 443), 10)
        c.sendall(hello(NAME)); c.shutdown(socket.SHUT_WR); c.settimeout(QUIET + 30)
        got = c.recv(64)
        print("PASS: the late answer arrived" if got == b"late answer" else f"FAIL: the client got {got!r}", flush=True)
    except OSError as e:
        print(f"FAIL: the client got {e!r}", flush=True)
    finally:
        os._exit(0)
try:
    with open("/etc/hosts", "a") as f:        # the real proxy now finds NAME at the server above
        f.write(LINE)
    u, _ = up.accept()
    u.settimeout(15)
    while u.recv(65536):                      # until the client's end of file comes through
        pass
    print(f"half-closed; the server stays quiet for {QUIET} s", flush=True)
    time.sleep(QUIET)
    u.sendall(b"late answer"); u.close()
except OSError as e:
    print(f"FAIL: the server side got {e!r}", flush=True)
finally:
    with open("/etc/hosts", "w") as f:
        f.write(before)
    os.waitpid(pid, 0)
PY
```

   The full path and the `-I` matter, because this runs as root: the image's `PATH` starts with a directory the ordinary user can write, and without `-I` Python would load any `struct.py` or `socket.py` lying in `/workspace`. The script was run here with its ports, its hosts file and its user switch replaced by local stand-ins, and printed `PASS`. [observed] Separately, one connection from the ordinary user to `192.0.2.1:443`, the address the script uses, reached the real proxy and was admitted by its name. [observed]

2. **The number that shows it worked.** After the release, the proxy's log holds no "Task was destroyed but it is pending!" naming `handle()`. The present log, ten hours and 544 connections long, holds one. At the lowest rates on record (one in about 850 to 1,280 lines) a clean log says little until it is long: after 3,000 lines the old proxy would still have shown none 3 to 10 times in 100. So read it at 3,000 lines or more, and before a restart empties it.
3. **What to watch for instead.** `Too many open files` that lasts beyond a few minutes means relays are held by clients that are alive. The next step is then a still higher descriptor limit (the hard limit is 1,048,576). The runtime log digest (`scripts/lib/runtime-log.sh`) counts most such `FAIL` lines as a dead pinned address (names under a `.zone` entry as having no pin) and does not show the words, so read the log itself; a separate count there would be a small follow-up.
4. The commit that changes the proxy says `Live-verified: no`; the host step pays that off.
