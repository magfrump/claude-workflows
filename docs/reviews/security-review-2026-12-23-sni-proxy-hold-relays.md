Commit: e347e3d3

# Security Review: branch fix/sni-proxy-hold-relays (final pass)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`. I read `cc-sni-proxy.py` whole, the test diff, the docs diff, and the related parts of `init-firewall.sh` and the Dockerfile.
**Date:** 2026-12-23
**Based on:** `fc-summary2.md` (final fact-check pass) and the pass 1 security review (at 899c1ebc)

No HALT pattern matched.

**In short:** I found no path that splices a refused name, and no answer that main delivers and this branch cuts off. The descriptor limit is raised after the privilege drop, needs no privilege, and fails closed. There is one Medium finding, a one-word fix in the host step: bare `python3` run as root is looked up first in a directory that `node` can write. The other two findings are Informational.

## Trust Boundary Map

```
B1: [sandbox client's ClientHello]           → [parse_sni + Allowlist.allows]       → [lookup, connect, splice]          (unchanged)
B2: [outside server: data, EOF, reset]       → [pump(up_r) → gather → finally]      → [how the client's connection ends] (changed)
B3: [client kernel's keepalive replies]      → [TCP_INFO == TCP_CLOSE]              → [decision to end a relay]          (new)
B4: [inherited rlimits]                      → [serve(): getrlimit/setrlimit]       → [proxy starts, or egress is shut]  (new)
B5: [owner's paste + image PATH]             → [docker exec -u root … python3 -I -] → [root in the live container]       (new, host step)
B6: [/etc/hosts line from the host step]     → [proxy's getaddrinfo]                → [address the proxy connects to]    (new, temporary)
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | ClientHello / SNI | request-time | UNTRUSTED (all sinks); the name check guards connect |
| S2 | outside server's behaviour | request-time | UNTRUSTED for availability and for how a stream ends; no exec or fetch sink |
| S3 | `TCP_INFO` byte | request-time, from the local kernel | trusted for ending a relay |
| S4 | inherited soft/hard limit | set at container start | trusted; the proxy sets the soft value only and passes the hard value back unchanged |
| S5 | `/home/node/.elan/bin`, first on the image `PATH` | runtime-mutable by any session | UNTRUSTED for exec as root |
| S6 | `/etc/hosts` line | root-only, constant text | trusted for one name; fails closed |

The admission decision (B1) is untouched. The change affects when an admitted relay ends (B2, B3) and one start-up step (B4). The only new route from agent-writable files to root is the host step (B5).

## Findings

#### 1. The host step runs bare `python3` as root, and the first `PATH` entry is writable by `node`

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:188` (explanation at `:234`)
**Boundary:** B5
**Move:** #1 trust boundaries, #11 bypasses
**Confidence:** High on the mechanism, Low on it being reached
**Legibility-target:** for-author

Evidence:
> `docker exec -i -u root "$(docker ps -q --filter "label=devcontainer.local_folder=$PWD" | head -1)" python3 -I - <<'PY'`

and `devcontainer-config/Dockerfile:464`:
> `    PATH=/home/node/.elan/bin:$PATH`

- **Mechanism:** pass 1's fix, `-I`, stops Python importing modules from `/workspace`. It does not affect which `python3` is started. `docker exec` uses the image's `PATH`, and that starts with `/home/node/.elan/bin`, which is `drwxr-xr-x node node`. A file named `python3` there would run as root before `-I` means anything.
- **Probe:** with a planted `python3` first on `PATH`, `python3 -I -` ran the planted file. `docker exec` itself was not run. No such file exists in this container today.
- **Impact:** root in the live container can rewrite the firewall and is exempt from SNI steering.
- **Threat model:** a deliberately hostile loop is out of scope (S1), and an honest slip is unlikely to create that file. What stays in scope is outside text that turns a session. This is the same class as pass 1's finding 1, so I rated it the same way.

**Recommendation:** write `/usr/bin/python3 -I -`. That path is root-owned and is the proxy's own shebang. Extend the sentence at `:234` to say why the full path matters.

#### 2. An outside server's reset reaches the client as a clean end of file

**Severity:** Informational
**Location:** `devcontainer-config/cc-sni-proxy.py:243-248`
**Boundary:** B2
**Move:** #3 error path
**Confidence:** High (executed, three runs each)
**Legibility-target:** for-orchestrator-synthesis

Evidence:
> `            pass                # either side reset, or the client is gone: finally closes both`

`finally` calls `close()`, which sends an ordinary end of file. For a 300 KB answer that the server cut off with a reset:

| Path | Bytes received | How it ended for the client |
|---|---|---|
| No proxy | 128,000 | `ConnectionResetError` |
| main | 128,000 | silence until the client's own timeout |
| this branch | 128,000 | clean end of file |

- This is better than main's silence, but a client that judges completeness only by end of file could take a truncated answer as whole.
- TLS's closing alert and HTTP's content length exist to catch this.
- It gives an attacker nothing new: anyone on the path who can forge a reset can also forge an end of file. That is why I kept it Informational.

**Recommendation:** no code change. `transport.abort()` would throw away answer bytes the proxy still holds. One line in the research doc, "a reset is passed on as an end of file, not as a reset", would make the docs exact.

#### 3. If the kernel refuses `setrlimit`, the proxy does not start

**Severity:** Informational
**Location:** `devcontainer-config/cc-sni-proxy.py:252-253`
**Boundary:** B4
**Move:** #3 error path
**Confidence:** High on the outcome (executed with a stubbed refusal); Low on it ever happening
**Legibility-target:** for-orchestrator-synthesis

Evidence:
> `    resource.setrlimit(resource.RLIMIT_NOFILE, (max(soft, min(DESCRIPTORS, hard)), hard))`

- **When it could happen:** the kernel refuses the call if the hard limit is above `fs.nr_open`, even when the hard limit is unchanged [from kernel knowledge, not run]. That needs someone to lower `fs.nr_open` on the host after the container started. Here both are 1,048,576.
- **What happens then:** with a refusal stubbed in, `--daemon` exited 1, printed `failed to start: error: ValueError('not allowed to raise maximum limit')`, and wrote no pidfile. `init-firewall.sh:1299-1301` turns that into an error and exits.

That is closed and loud, as H2 asks. The cost is that a convenience step can block all egress.

**Recommendation:** leave it. Catching the error would hide a proxy running at the old limit.

## Guardrail candidates tried

| Candidate | Result |
|---|---|
| Refused name, client open or half-closed | Tested on HEAD: no bytes returned, no upstream connection |
| Refused hello, then an allowed one on the same connection | Tested, both ways: refused |
| Garbage hello; name with a trailing NUL | Tested, both ways: refused |
| Raised limit leaves a path that skips the check | Traced: `serve()` sets the limit before it loads the allowlist or listens |
| Closed socket's descriptor number reused, misleading the gone check | Traced: the closed socket object raises `OSError`, which ends the relay |
| Answer cut short because `gather` now stops at the first error | Tested, see Endorsement Claims |

## Untested bypass candidates

- **A live half-closed client marked closed because the connection tracker dropped its entry.** This needs the real firewall. The relay would end rather than hang. The host step covers this leg.
- **A ClientHello the upstream parses differently from `parse_sni`.** The parser is unchanged, so this is outside the diff.
- **Memory with about 4,000 stalled bulk transfers.** The old limit capped this at about 500 relays. I did not measure it, and it needs that many live clients in the sandbox.

## Endorsement Claims

- **Claim:** On HEAD, eight refused-hello cases (four shapes, client open and half-closed) make no upstream connection and return no bytes.
  **Location:** `devcontainer-config/cc-sni-proxy.py:214-222`
  **Evidence:** executed
  **Verified:** `p1.py headp.py refused` on a copy of HEAD's proxy, loopback.
  **Not verified:** the same inputs through the real DNAT rule.
  **route: code-fact-check**
- **Claim:** When a server sends its whole answer and closes while a slow client keeps sending, this branch delivers as many bytes as main at 100 and 200 KB (all of them), and a similar number from 400 KB to 3 MB.
  **Location:** `devcontainer-config/cc-sni-proxy.py:241-248`
  **Evidence:** executed
  **Verified:** `fin2.py`, three runs per size. From 400 KB to 3 MB both proxies truncate, at 241,664 to 318,464 bytes; with no proxy 128,000 arrive. At 5 MB this branch delivers 1,398,060, main 1,529,026, and no proxy 1,395,447. When the client stays quiet, all 8 MB arrive on all three (`fin1.py`).
  **Not verified:** real TLS clients, or a path with real delay.
  **route: code-fact-check**
- **Claim:** Without root, the daemon starts and sets its soft limit to the larger of the inherited value and min(8,192, hard), leaving the hard limit unchanged.
  **Location:** `devcontainer-config/cc-sni-proxy.py:252-253`
  **Evidence:** executed
  **Verified:** `lim.py` through `--daemon` as uid 1000. Soft/hard 1024/1048576 gave 8192; 1024/4096 gave 4096; 64/64, 1024/1024 and 20000/1048576 kept their soft value.
  **Not verified:** the same start from root with `--user ccproxy`.
  **route: code-fact-check**
- **Claim:** In `daemonize()`, `setgroups`, `setgid` and `setuid` run before `serve()` raises the limit, and an exception from either is written to the parent's pipe.
  **Location:** `devcontainer-config/cc-sni-proxy.py:335-347`
  **Evidence:** read-static
  **Verified:** read `daemonize()` and `serve()` whole. The refusal case was also run (finding 3).
  **Not verified:** the `setuid` branch itself, which needs root.
  **route: code-fact-check**
- **Claim:** The parent's `select.select` call runs in a process that does not call `serve()`, so the raised limit does not expose it to descriptor numbers above 1,023.
  **Location:** `devcontainer-config/cc-sni-proxy.py:300-318`
  **Evidence:** read-static
  **Verified:** read the fork branches.
  **Not verified:** a caller that already holds more than 1,023 open descriptors.

### Primitive sweep

Primitive: outbound connect / name lookup

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-sni-proxy.py:224` `getaddrinfo` | S1 | `allow.allows(sni)` at `:220` | cleared: unchanged |
| `cc-sni-proxy.py:228` `open_connection` | S1, by lookup | same, plus the ipset | cleared: unchanged |
| host step `create_connection` | constant `192.0.2.1` | the proxy's name check | cleared |

Primitive: execution as root

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| research doc `:188` `docker exec -u root … python3 -I -` | S5 | `-I` covers imports, not `PATH` | Finding 1 |

Primitive: privileged file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| research doc `:216`, append to `/etc/hosts` | S6 | marker comment | cleared: constant text; the name then points at loopback, so it fails closed; the cleanup is now documented at `:184` |
| research doc `:228`, rewrite `/etc/hosts` | earlier read | `finally` | cleared: a write error or closed terminal still reaches `finally`; another edit made in the window is lost (pass 1, finding 4) |

Other subprocess calls in the diff (the test's `Popen`, the flood probe) use argument lists with no shell: cleared.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Root host step takes `python3` from a `node`-writable `PATH` entry | Medium | B5 | research doc `:188` | High mechanism, Low reach |
| 2 | Server reset reaches the client as a clean end of file | Informational | B2 | `cc-sni-proxy.py:243-248` | High |
| 3 | A refused `setrlimit` stops the proxy (closed, loud) | Informational | B4 | `cc-sni-proxy.py:252-253` | High / Low |

### Overall Assessment

No findings on the name check within the code paths read; endorsement claims pending execution verification. The proxy change does not widen what the sandbox can reach, and I found no security reason to change `cc-sni-proxy.py`. Through B2, an allowlisted server can still hold a relay only in the ways the research doc already accepts, and the raised limit gives about eight times the room before that matters. The most important fix is the full path to Python in the host step. It is a documentation edit and can be made in place.

## Goal-Alignment Note

- **Success criterion:** a report in the security-reviewer format, returned as the final message. Met.
- **Answered:**
  - Refused name spliced: no path found.
  - Allowed name cut off: no regression against main beyond the accepted cases, apart from the smaller partial delivery at 5 MB, where every path truncates.
  - Outside server holding or ending relays: finding 2 and the accepted cases.
  - `setrlimit` order and start-up failure: finding 3 and the claims above.
  - Root host step: finding 1.
- **Out of scope:** the unchanged ClientHello parser, log growth at the limit, and a deliberately hostile loop (S1).
- **Escalate:** fix finding 1 before the host step is filed for the owner. It does not block the proxy code.
- **Probe hygiene:** everything ran on loopback, on copies, under `timeout`. None of my processes remain, and the running proxy was only inspected through `/proc`. I changed nothing in the worktree. `git status` there shows modified and untracked files under `docs/reviews`; they are not mine. Scripts are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/sec` (`fin1.py`, `fin2.py`, `lim.py`, `p1.py`).

---

# Confirming pass at 34007df3

**Scope:** `git diff e347e3d3..HEAD`, the branch's own files (documents, test helper, root host step); `cc-sni-proxy.py` is unchanged in it. Condensed from the critic's message. No HALT pattern matched.

#### 1. "TLS and HTTP lengths are what tell it" is untrue for an answer without a length

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:100`
**Evidence:** > TLS and HTTP lengths are what tell it the answer is incomplete.
**Confidence:** High (executed, three runs per proxy)
**Legibility-target:** for-author

A TLS server sent 1,000 body bytes and then reset; the client was Python's `http.client`, on loopback:

| Path | Answer without `Content-Length` | With `Content-Length: 100000` |
|---|---|---|
| No proxy | 1,000 bytes, no error | `IncompleteRead` |
| Today's proxy (main) | `TimeoutError` (6 s client timeout) | `TimeoutError` |
| This branch | 1,000 bytes, no error | `IncompleteRead` |

An outside party gains nothing: the same reset without a proxy has the same effect. No code change; the sentence is corrected in a38e9f77.

**Earlier findings:** finding 1 above (bare `python3` as root) is fixed; finding 2 is documented; finding 3 is unchanged, closed and loud.

**Host step, tried:** a planted `python3` in `/home/node/.elan/bin` (no `PATH` lookup), a planted `struct.py` or `socket.py` (not on `sys.path` under `-I`), a planted module or `.pth` (no `node`-writable entry found), a replaced interpreter (root-owned). `docker exec` itself was not run.

## Goal-Alignment Note

- **Answered:** the host step, the test helper, the documents' security statements.
- **Out of scope:** the unchanged proxy code, the accepted loss (A13), a deliberately hostile loop (constraint S1).
- **Escalate:** nothing to the owner.
