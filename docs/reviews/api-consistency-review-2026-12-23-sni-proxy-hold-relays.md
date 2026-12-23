Commit: 899c1ebc

# API Consistency Review — fix/sni-proxy-hold-relays

**Scope:** `git diff main...HEAD`: proxy log lines, CLI and exit behaviour, names the tests import, guide text, `docs/failure-patterns.md` grammar
**Date:** 2026-12-23
**Based on:** `fc-summary.md` (pass 1) and claims 3, 12, 19, 20 and 25 of `docs/reviews/code-fact-check-report-2026-12-23-sni-proxy-hold-relays.md`

**Result:** nothing breaking and no "Inconsistent" finding. Four Minor, two Informational. No log line shape was added, removed or respelled.

## Baseline Conventions

- **Log.** One timestamped line per decision: `ALLOW`, `REJECT`, `FAIL` or `listening`. `log()`'s docstring names the `REJECT sni=<name> orig_dst=<ip>:<port>` contract. There are two readers:
  - `init-firewall.sh:1415` greps for that REJECT line.
  - `scripts/lib/runtime-log.sh:80-98` classifies FAIL lines and counts every other shape aloud. Its suite greps the writer's format strings (`test/scripts/dev-cycle-runtime-log.bats`, "the writers still emit the formats").
- **CLI and exit.** With `--daemon`, exit 0 means listening and anything else means "no proxy". SIGTERM ends the process.
- **Module constants.** UPPER_CASE with a trailing comment. Kernel numbers the `socket` module lacks cite their header file.
- **Guide.** The troubleshooting table is `Symptom | Cause / fix`. Rows that run something in the container say "inside" or "Inside the container:".
- **Failure patterns.** One line per entry, `FP-NNN date symptom: cause: fix: ref:`. A new token is added to its vocabulary list in the same commit.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `TCP_CLOSE` | constant | `SO_ORIGINAL_DST`, `TLS_HANDSHAKE`, `CLIENT_HELLO` | `devcontainer-config/cc-sni-proxy.py:52-54` | Consistent. The container's Python 3.11.2 `socket` module does not expose it, as the comment says |
| `KEEPALIVE` | constant (tuple) | `HELLO_TIMEOUT`, `CONNECT_TIMEOUT`, `READY_TIMEOUT` | `cc-sni-proxy.py:56-61` | Acceptable. First tuple-valued constant; the comment gives order and units |
| `GONE_CHECK` | constant (seconds) | same three | `cc-sni-proxy.py:56-61` | Acceptable. It is an interval, not a timeout, so `_TIMEOUT` would mislead |
| `RELAYS` | module state | none | none — searched module-level names in `cc-sni-proxy.py` | New category, see finding 6 |
| `upload(client_r, up_w, client_sock, download)` | coroutine | `pump(reader, writer)`, `handle(client_r, client_w, …)`, `serve` | `cc-sni-proxy.py:178-249` | Consistent; reuses the `client_r` / `up_w` names |
| `Relay` | test class | `ParseSNI`, `AllowlistSemantics`, `Splice`, `RootRefusal` | `test/test_cc_sni_proxy.py` | Consistent |
| `hold-a-reference` | `fix:` token | `invalidate-state`, `remove-the-path`, `fix-the-path` | `docs/failure-patterns.md` | Consistent. No existing token fits, and it is defined in the same diff |
| `FP-214` | entry ID | `FP-212`, `FP-213` | `docs/failure-patterns.md:355-356` | Consistent |

## Findings

#### 1. An older guide row matches the same `FAIL` line and sends the user to the restart that empties the log

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:1216` (existing row) against `:1217` (new row)
**Move:** 3 (consumer contract, documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:1216`, excerpt: ``or `FAIL sni=<name> … not admitted by the ipset` in `/run/cc-sni-proxy/proxy.log` ``
- `:1217`: ``| Every outside host fails at once, and `/run/cc-sni-proxy/proxy.log` shows `Too many open files` | The proxy holds too many connections. Copy the log before any restart: see "Held connections" under "SNI filtering" above. |``
- Probe line, branch proxy with a low descriptor limit: `FAIL sni=localhost orig_dst=…: [Errno 24] Too many open files (name unresolvable, or address not admitted by the ipset)`

The fixed suffix makes a full-proxy `FAIL` line match row 1216 as well. That row diagnoses a dead pinned address and says to run `init-firewall.sh`, with no word about copying the log. A user who sees one failing name follows it and loses the evidence the new row wants kept. The new paragraph admits the suffix is wrong, but a reader who enters through the table may not reach it.

**Recommendation:** Add a short exclusion to row 1216, for example "(if the line says `Too many open files`, see the next row)". Leave the log text alone.

#### 2. The new restart advice does not say where to run it

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:1194-1197`
**Move:** 2 (against the grain, wording convention)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** ``(`sudo /usr/local/bin/init-firewall.sh`) also clears it, but cuts every open`` (`:1195`)

Neighbouring instructions for this command locate it: row 1213 says "run … inside to see it" and row 1216 says "Inside the container:". This guide mixes host and container commands, so the missing locator costs the reader a guess. The same sentence's "every open connection in the container" is too wide (fact-check claim 20).

**Recommendation:** Write "Inside the container, `sudo …`", and "every open HTTPS connection" in the same edit.

#### 3. FP-214 joins two root causes, and the second cannot be found by its cause or fix

**Severity:** Minor
**Location:** `docs/failure-patterns.md:357`
**Move:** 2 / 3 (entry grammar and its grep readers)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** `- **FP-214** 2026-12-23 symptom:asyncio-task-was-destroyed-but-it-is-pending-and-a-half-closed-client-got-end-of-file-instead-of-its-answer-while-an-upstream-reset-left-a-waiting-client-in-silence cause:artifact-lifecycle fix:hold-a-reference ref:415d50f6`

Precedent: one entry per distinct root cause, used in `docs/failure-patterns.md:50` ("Commits naming several distinct root causes got one entry each."); six entries cite `62beca1`, for example.

The dropped relay fits `artifact-lifecycle` / `hold-a-reference`. The silent upstream reset had a different cause: the old `pump()` swallowed the `OSError` (`except OSError: pass`). Holding a reference does not fix that; letting the error reach `handle()` does. The file is read by grep on cause and fix, so a search for `lost-error` or `propagate-error` misses this case. Medium confidence because the quoted rule describes the backfill, and some later entries also bundle symptoms.

**Recommendation:** Move the reset half into its own entry, FP-215 with `cause:lost-error fix:propagate-error` and the same ref. Both tokens are already in the lists.

#### 4. The test file's header no longer describes the file

**Severity:** Minor
**Location:** `test/test_cc_sni_proxy.py:1-6`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** `allowlist semantics, and one end-to-end splice against a loopback upstream.` (`:2`)

The header also says the splice test "runs the proxy as a subprocess". The branch adds six `Relay` tests that call `proxy.handle()` in-process and patch `log`, `KEEPALIVE` and `GONE_CHECK`. A maintainer who trusts the header would not expect module names to be part of what the tests depend on.

**Recommendation:** Add one clause: "and, in-process, how a relay is held and ended".

#### 5. The digest reads a full proxy as "a dead pin", and its sample does not reach the words the guide tells users to look for

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:93-106` (unchanged), fed by `devcontainer-config/cc-sni-proxy.py:228` (unchanged)
**Move:** 3 / 4 (consumer contract, error consistency)
**Confidence:** High for the behaviour, Medium that it matters
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `runtime-log.sh:95`: `else if ((name SUBSEP ip) in pin) c = "pinned"`
- `runtime-log.sh:106`: `for (i = 1; i <= other && i <= 5; i++) print "  > " O[i]`

I ran `rt_section` on logs from the branch proxy at a 40-descriptor limit.
- **FAIL lines:** all 15 in one run were counted as `pinned (residual 1, a dead pin, not the trigger)`. For a name under a `.zone` entry the code would give `no-pin` instead (read, not run). Decision 039's trigger did not fire falsely.
- **Traceback lines:** they were counted aloud (8,976 of 8,997 lines). The five sample lines start with `socket.accept() out of system resource` and stop before `OSError: [Errno 24] Too many open files`, the sixth line of each traceback.

The line shapes are not new: main's proxy wrote the same `FAIL` line and the same log volume under the same load (2,747,475 bytes each in a 60 s run). What the branch changes is likelihood, because held relays now count against the limit. This is not a reason to hold the merge.

**Recommendation:** Optional follow-up outside this branch: have `runtime-log.sh` count lines containing `Too many open files` separately. Do not change the FAIL format.

#### 6. `RELAYS` is the module's first mutable global, and the tests read it

**Severity:** Informational
**Location:** `devcontainer-config/cc-sni-proxy.py:202`
**Move:** 2
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** `RELAYS = set()`

No existing precedent in the module-level names of `devcontainer-config/cc-sni-proxy.py`.

Every other module-level UPPER_CASE name there is a constant. The comment above it explains the purpose well. Because the tests count its members, a rename or a move into `serve()` breaks them; one test fails on main's proxy only because this name is missing (fact-check claim 25).

**Recommendation:** None needed. Optionally note in the comment that the tests count it.

## What Looks Good

- **The probe contract holds.** The `REJECT`, `FAIL`, `ALLOW` and `listening` format strings are untouched, and so is the `init-firewall.sh:1415` grep target.
- **The new endings add no log lines.** A relay ended by a reset or a gone client logs nothing, which keeps "one line per decision". Fewer "Task was destroyed" lines should reach the digest's "other" count.
- **One new possible line is already handled.** An error other than `OSError` can now print `Task exception was never retrieved` (fact-check claim 12). The digest counts unknown shapes aloud.
- **CLI and exit are unchanged.** No diff in `main()`, `daemonize()` or `stop_prior()`. Under load the branch proxy still ended on SIGTERM (exit -15), the same as main's.
- **Callers are intact.** `handle()` keeps its signature. `pump()` now raises `OSError` instead of swallowing it; its only callers are `upload()` and `handle()`, and the latter catches it.
- **Repo rules.** The proxy commit carries `Live-verified: no — <reason>`, the form `hooks/live-verify-gate.sh` documents. The new guide row fits the table and names a section that exists.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Older row matches the full-proxy `FAIL` line and omits "copy the log" | Minor | `guides/cc-isolated-usage.md:1216` | High |
| 2 | Restart advice lacks "inside the container" | Minor | `guides/cc-isolated-usage.md:1194-1197` | High |
| 4 | Test file header is out of date | Minor | `test/test_cc_sni_proxy.py:1-6` | High |
| 3 | FP-214 joins two root causes | Minor | `docs/failure-patterns.md:357` | Medium |
| 5 | Digest labels a full proxy "a dead pin" | Informational | `scripts/lib/runtime-log.sh:93-106` | High / Medium |
| 6 | First mutable module global | Informational | `cc-sni-proxy.py:202` | High |

## Overall Assessment

The change is consistent with the conventions around it. Both log readers, the firewall script's use of the command line, and the tests' imports keep working. All four Minor findings are wording or record edits that can be made in place, and none needs a change to the proxy. Finding 1 is the most useful to fix, because it can cost the evidence the new guide text tries to save.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format covering the named surfaces.
- **Answered:** no reader misses anything it saw before. The one new line shape is an unretrieved-exception traceback, already counted aloud. The full-proxy lines are old shapes that may now appear more often. New names, constants and guide rows match their neighbours, apart from the findings above.
- **Out of scope:** whether the design is right, and the upload loss in fact-check claims 7 and 9.
- **Escalate:** nothing from this review.
- **Method:** I ran copies of main's and the branch's proxy on loopback in the `api` scratch directory. All have stopped, and the worktree is unchanged. I did not run the real firewall path, the live proxy or the test suites. I ran `scripts/hermeticity-lint` with the wrong interpreter, so I have no lint result.
