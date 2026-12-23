Commit: 899c1ebc

# Security Review — branch fix/sni-proxy-hold-relays

**Scope:** `git diff main...HEAD` (7 files); `devcontainer-config/cc-sni-proxy.py` and `test/test_cc_sni_proxy.py` read whole, plus the steering and probe parts of `init-firewall.sh`
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-sni-proxy-hold-relays.md` (pass 1)

No HALT pattern matched.

**In short:** I found no path by which a refused name is spliced. There is one Medium finding: the host-step script, run as root, imports Python modules from the agent-writable `/workspace`. `python3 -I -` fixes it. The other four findings are Low or Informational.

## Trust Boundary Map

```
B1: [sandbox client bytes: ClientHello, then stream] → [parse_sni + Allowlist.allows]     → [lookup, connect, splice]        (unchanged)
B2: [outside server: data, EOF, reset, silence]      → [pump(up_r) / drain on up_w]       → [relay lifetime, proxy fds]      (changed)
B3: [client's kernel: keepalive replies]             → [TCP_INFO state == TCP_CLOSE]      → [decision to end a relay]        (new)
B4: [owner's paste + files in /workspace]            → [docker exec -u root … python3 -]  → [root in the live container]     (new, host step)
B5: [/etc/hosts, edited by the host step]            → [ccproxy's getaddrinfo]            → [address the proxy connects to]  (new, temporary)
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | ClientHello / SNI | request-time | UNTRUSTED for all sinks; the name check guards the connect sink |
| S2 | client stream after admission | request-time | relayed opaquely; UNTRUSTED for availability |
| S3 | outside server's behaviour | request-time | UNTRUSTED for availability (fd lifetime); no exec or fetch sink |
| S4 | `TCP_INFO` byte 0 | request-time, produced by the local kernel | trusted for ending a relay: client and proxy share one kernel |
| S5 | `KEEPALIVE`, `GONE_CHECK` | code-constant | trusted (all sinks) |
| S6 | files in `/workspace`, the container's default cwd | runtime-mutable by any session | UNTRUSTED for exec as root |
| S7 | `/etc/hosts` line | runtime-mutable by root | trusted for the one named host; fails closed |

The change leaves B1's decision alone and adds a new reason to end an admitted relay (B3). The real new trust crossing is outside the proxy: a root shell step whose module search path includes a directory agents write.

## Findings

#### 1. The host step runs as root and imports modules from the agent-writable `/workspace`

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:126-127`
**Boundary:** B4
**Move:** #1 trust boundaries, #11 bypasses
**Confidence:** High on the mechanism (executed as uid 1000 in a scratch directory). Medium on it being reached: `docker exec` was not run, and the cwd is inferred from the Dockerfile.
**Legibility-target:** for-author

Evidence:
> `docker exec -i -u root "$(docker ps -q --filter "label=devcontainer.local_folder=$PWD" | head -1)" python3 - <<'PY'`
> `import os, pwd, socket, struct, sys, time`

- **Mechanism:** `python3 -` puts the current directory first on the module path. `docker exec` without `-w` starts in the image's `WORKDIR /workspace` (`devcontainer-config/Dockerfile:87`), which is owned by `node`.
- **Probe:** with a `struct.py` in the cwd, `python3 -` ran that file instead of the script. `python3 -I -` ran the script normally.
- **Impact:** any `struct.py` or `socket.py` at the repo root, by accident or from outside text that steered a session, runs as root in the live container. Root there can rewrite the firewall and is exempt from SNI steering.
- **Threat model:** a deliberately hostile loop is out of scope (S1). H1 still applies, because this step verifies the change and would take logic from a tree that agent sessions can write.

**Recommendation:** use `python3 -I -`, before the step is filed for the owner. Adding `-w /` as well is cheap. Nothing in the proxy changes.

#### 2. The new check can cut a finished upload short; a direct connection would lose it too

**Severity:** Low
**Location:** `devcontainer-config/cc-sni-proxy.py:196-197`, `:244-246`; the claims are at `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22` and `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44`
**Boundary:** B3, B2
**Move:** #3 error path
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:
> `            raise ConnectionResetError("the client has gone")`

This is the fact-check's escalated item (Claims 7 and 9). I weighed it against having no proxy at all. The client sent 2,000,000 bytes and closed fully over plain loopback, and the server then spoke before reading the rest. The server got 127,973 bytes and a reset. With a silent server, all 2,000,000 arrived.

- So this is ordinary TCP behaviour after a full close, not a new class of loss.
- Without a proxy it happens as soon as the server speaks. Through this branch it needs roughly 90-120 s of unread upload first.
- It is still worse than today's proxy when no collection happens. A half-closed client that is still waiting is not affected.
- I rate it Low because no property the network otherwise guarantees is broken.

**Recommendation:** correct both sentences and list this among the accepted trade-offs, with the direct-connection comparison. I would not add code for it.

#### 3. The check does not free relays whose server has stopped reading, and the docs do not list the case

**Severity:** Low (already on main, unchanged by the branch, narrow)
**Location:** `devcontainer-config/cc-sni-proxy.py:194-196`; `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:46-47`
**Boundary:** B2
**Move:** #8 "a million of these"
**Confidence:** High
**Legibility-target:** for-author

Evidence:
> `    await pump(client_r, up_w)`

The check starts only once `pump()` returns. If an outside server stops reading in the middle of an upload, `pump()` waits in `drain()`. The client's departure is then never looked at, however long ago it left.

- **Probe:** 10 clients each tried to send 20 MB to servers that never read, then closed fully. All 10 relays and their 20 descriptors were still held after 12 s, with a 1 s keepalive and a 0.5 s check. They went only when the servers closed.
- **Main behaves the same:** also 20 descriptors, even with forced collections.
- **Variant:** if only a tail is left in the proxy's buffer, the relay leaves `RELAYS` but its upstream socket stays open. I saw one such descriptor, so the relay count can under-report descriptors.
- **Who can do it:** an allowlisted server, and only for uploads a client starts. About 500 are needed to fill the proxy.

The doc's nearest line covers a side that stopped reading "when the other resets". It does not cover a client that closed normally.

**Recommendation:** add this case to "What stays unbounded" and to the guide's "If it does not clear" advice, which now blames only programs still running. If a code fix is ever wanted, that is a separate change.

#### 4. The `/etc/hosts` edit can outlive the script, and another program can take its one connection

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:122`, `:139`, `:155-156`, `:167`
**Boundary:** B5
**Move:** #3 error path, #4 time of check to time of use
**Confidence:** High on SIGTERM (fact-check Claim 15); Medium on the rest (read, not run)
**Legibility-target:** for-author

Evidence:
> `   - It puts `/etc/hosts` back when it ends. During the run, a login that needs that one name fails.`
> `    u, _ = up.accept()`

- **Not restored after SIGTERM or SIGKILL.** `console.anthropic.com` then points at 127.0.0.1. This fails closed: that name stops working and nothing new becomes reachable. The firewall's own dnsmasq is set to `no-hosts` (`init-firewall.sh:238`), so it does not pick the line up.
- **Ctrl-C on the host probably does not stop it** [inferred]. `docker exec` without a TTY does not forward the signal, so the edit stays until the script ends by itself.
- **It overwrites the whole file from an earlier read**, so any other edit made during the run is lost.
- **It accepts the first connection from anyone.** If another session contacts that name during the window, the script serves that one and the real test reports a false `FAIL`. A false `PASS` this way is unlikely, because the client needs the answer on its own socket.

**Recommendation:** tell the owner not to interrupt it. Give the one-line cleanup (delete the line marked `# cc-half-close-check`) and say that a `FAIL` while other sessions are logging in should be run again.

#### 5. The pre-mortem's bypass table holds up; its "cut off" list misses two cases

**Severity:** Informational
**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:15`, `:22`
**Boundary:** B1, B2
**Move:** #11
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:
> `No family is uncovered.`

I checked the five families for refused names and found no counterexample (table below). The "ways allowed names could be cut off" list has the two gaps in findings 2 and 3.

**Recommendation:** fix story 4's guard sentence and add the server-that-stopped-reading case.

## Guardrail candidates tried

| Candidate | Result |
|---|---|
| Refused name, client left open or half-closed | Tested: no bytes returned, no upstream connection |
| Refused hello followed by an allowed hello on the same connection | Tested, both ways: refused, no upstream connection |
| A non-ClientHello record followed by an allowed hello | Tested, both ways: refused |
| Allowed name with an embedded NUL and suffix | Tested, both ways: refused |
| Relay reused for another name | Traced: `RELAYS` is only added to and discarded from; nothing reads a relay out |
| Closed socket's descriptor number reused by another connection, misleading the check | Traced: the stored socket object reports itself closed and raises `OSError`, which ends the relay |
| Descriptor exhaustion opens the check | Fact-check Claim 18: accept fails or a `FAIL` line is logged; nothing is spliced |
| Relay outlives an allowlist change | Traced: `stop_prior()` kills the old process before the new one binds; if the pidfile were lost, the bind would fail and the firewall would exit with an error |

## Untested bypass candidates

- **A ClientHello with two `server_name` extensions, or a hello the upstream parses differently.** The parser is unchanged, so this is outside the diff.
- **A live half-closed client marked closed because the connection tracker dropped its entry.** This needs the real firewall. If it happened, the relay would be ended rather than left silent. The host step covers it.

## Endorsement Claims

- **Claim:** On this branch, eight refused-hello cases (four hello shapes, each with the client open and half-closed) cause no upstream connection and return no bytes.
  **Location:** `devcontainer-config/cc-sni-proxy.py:211-220`
  **Evidence:** executed
  **Verified:** `p1.py new.py refused`, in-process on loopback, watching the upstream listener for 0.5 s per case; main gave the same results.
  **Not verified:** the same inputs through the real DNAT rule and the running proxy.
  **route: code-fact-check**
- **Claim:** The diff changes no line between reading the hello and the `ALLOW` log line.
  **Location:** `devcontainer-config/cc-sni-proxy.py:209-230`
  **Evidence:** read-static
  **Verified:** the diff hunks; this agrees with fact-check Claim 11.
  **Not verified:** the allowlist file `init-firewall.sh` generates, which this branch does not touch.
  **route: code-fact-check**
- **Claim:** For clients that close fully mid-upload to a server that never reads, this branch holds the same number of descriptors as main (20 for 10 relays over 12 s).
  **Location:** `devcontainer-config/cc-sni-proxy.py:178-197`
  **Evidence:** executed
  **Verified:** `p1.py {new,old}.py stuck`, with a forced collection every 4 s.
  **Not verified:** the shipped 30 s values, and runs longer than 12 s.
  **route: code-fact-check**
- **Claim:** Without a proxy, a server that speaks after its client has fully closed also loses the unread upload (127,973 of 2,000,000 bytes arrived).
  **Location:** context for `devcontainer-config/cc-sni-proxy.py:244-246`
  **Evidence:** executed
  **Verified:** `direct_loss.py`, one run on loopback.
  **Not verified:** the same over a real network path.
  **route: code-fact-check**

### Primitive sweep

Primitive: outbound connect / name lookup

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `devcontainer-config/cc-sni-proxy.py:222` `getaddrinfo` | S1 | `allow.allows(sni)` at `:218` | cleared: unchanged, after the check |
| `devcontainer-config/cc-sni-proxy.py:226` `open_connection` | S1, by lookup | same, plus the ipset | cleared: unchanged |
| research doc `:126-169`, host step's `create_connection` | constant `192.0.2.1` | proxy name check | cleared: fixed address and name |

Primitive: code execution as root

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| research doc `:126` `docker exec -u root … python3 -` | S6 | none | Finding 1 |

Primitive: privileged file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| research doc `:155` append to `/etc/hosts` | constant | marker comment | Finding 4 |
| research doc `:167` rewrite `/etc/hosts` | earlier read | `finally` | Finding 4 |

The flood probe in the doc's appendix starts a proxy copy with an argument list (`Popen([...])`, no shell) on loopback: cleared.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Root host step imports from agent-writable cwd | Medium | B4 | research doc `:126-127` | High mechanism, Medium reach |
| 2 | Check can cut a finished upload; docs say it cannot | Low | B3, B2 | `cc-sni-proxy.py:196-197`, `:244-246` | High |
| 3 | Server that stops reading holds a relay; undocumented, same on main | Low | B2 | `cc-sni-proxy.py:194-196` | High |
| 4 | `/etc/hosts` edit can outlive the script; first-come accept | Low | B5 | research doc `:122`, `:155-167` | High / Medium |
| 5 | Pre-mortem's "cut off" list misses two cases | Informational | B1, B2 | pre-mortem `:15`, `:22` | High |

### Overall Assessment

No findings on the name check within the code paths read; endorsement claims pending execution verification. The proxy change does not widen what the sandbox can reach. Its costs are in availability: the burst outage and the live client waiting without limit are already stated and accepted, and findings 2 and 3 should join them in the docs. Everything here can be fixed in place, and none of it points to a design problem. The most important fix is `python3 -I -` in the host step, because that is the only place the branch gives agent-writable files a route to root.

## Goal-Alignment Note

- **Success criterion:** a report in the security-reviewer format, returned as the final message. Met.
- **Answered:** refused-name splicing (no path found); allowed names cut off (finding 2); what an outside server can hold or end (finding 3, plus the accepted trade-offs); the pre-mortem's families (finding 5 and the candidates table); the root host step (findings 1 and 4).
- **Out of scope:** the unchanged ClientHello parser; the size of the log growth at the descriptor limit (performance); a deliberately hostile loop (S1).
- **Escalate:** fix finding 1 before the host step is filed for the owner. The owner should see finding 2 as a stated trade-off when deciding on the merge.
- **Probe hygiene:** everything ran on loopback under `timeout`, and no process of mine remains. The live proxy was only listed by `pgrep`. Scripts are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-sni-proxy-hold-relays/sec`. Results went to the terminal and were not saved. I changed no file in the worktree.
