Commit: e347e3d3

# API Consistency Review: fix/sni-proxy-hold-relays (final confirming pass)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`: proxy log lines, command line and exit behaviour, names the tests import, guide text, `docs/failure-patterns.md` grammar
**Date:** 2026-12-23
**Based on:** `fc-summary2.md` (pass 2). I also read the pass 1 API report to check its fixes.

**Result:** nothing breaking, inconsistent or minor. One new Informational finding. All four Minor findings from pass 1 are fixed. No reader of these surfaces misses anything it saw before.

## Baseline Conventions

- **Log.** The proxy writes one timestamped line per decision: `ALLOW`, `REJECT`, `FAIL` or `listening`. There are two readers:
  - `devcontainer-config/init-firewall.sh:1415` greps for `REJECT sni=not-allowlisted.invalid orig_dst=<ip>:443`.
  - `scripts/lib/runtime-log.sh` classifies `FAIL` lines and counts any unknown shape aloud. `test/scripts/dev-cycle-runtime-log.bats` greps the proxy's source for its format strings.
- **Command line and exit.** `--daemon` exits 0 only once the child is listening. Any other status makes `init-firewall.sh:1298-1301` fail closed.
- **Constants.** UPPER_CASE with a trailing comment. Kernel numbers missing from the `socket` module cite their header. Comments name the function that uses the constant when it isn't obvious.
- **Guide.** The troubleshooting table is `Symptom | Cause / fix`. Container commands are marked "inside" or "Inside the container:".
- **Failure patterns.** One line per entry, one entry per distinct root cause. A new token is added to its vocabulary list in the same commit.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `KEEPALIVE` | constant (tuple) | `HELLO_TIMEOUT`, `CONNECT_TIMEOUT` | `devcontainer-config/cc-sni-proxy.py:57-58` | Acceptable. First tuple; the comment gives order and units |
| `GONE_CHECK` | constant (seconds) | `HELLO_TIMEOUT`, `READY_TIMEOUT` | `cc-sni-proxy.py:57,63` | Consistent. It is an interval, so `_TIMEOUT` would mislead; the comment names its user, as `READY_TIMEOUT`'s does |
| `TCP_CLOSE` | constant (kernel number) | `SO_ORIGINAL_DST` | `cc-sni-proxy.py:53` | Consistent, same comment form. Python 3.11.2's `socket` has no such name (checked) |
| `DESCRIPTORS` | constant (limit) | `HELLO_MAX` | `cc-sni-proxy.py:56` | Acceptable. No `_MAX` suffix, but it is a target to ask for, not a cap the code enforces, and the comment says so |
| `RELAYS` | module state | none | none; searched module-level names in `cc-sni-proxy.py` | Known and accepted |
| `upload(client_r, up_w, client_sock, download)` | coroutine | `pump(reader, writer)`, `handle(client_r, client_w, …)` | `cc-sni-proxy.py:180,207` | Consistent |
| `Relay` | test class | `Splice`, `RootRefusal` | `test/test_cc_sni_proxy.py` | Consistent |
| `hold-a-reference` | `fix:` token | `propagate-error`, `invalidate-state` | `docs/failure-patterns.md` | Consistent. No existing token fits; defined in the fix vocabulary |
| `FP-214`, `FP-215` | entry IDs | `FP-212`, `FP-213` | `docs/failure-patterns.md:355-356` | Consistent. Next free numbers; main ends at FP-213 |

## Findings

#### 1. The bats wrapper's header describes only the subprocess tests

**Severity:** Informational
**Location:** `test/cc-sni-proxy-unittest.bats:7-8` (unchanged file)
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** `# Hermetic: the Python suite uses loopback sockets only (a fake upstream on` / `# 127.0.0.1 via the proxy's --upstream-port seam) and invokes no network binary.`

The hermetic claim is still true. The bracketed explanation is now partial: the six `Relay` tests call `proxy.handle()` in-process and pass the port directly, without `--upstream-port`. The Python file's own header was updated for this in the branch; the wrapper's was not. Nobody is misled about safety.

**Recommendation:** Optional. Add "or in-process" to the bracket if the file is touched again. Not worth a commit alone.

## Pass 1 findings, rechecked

| Pass 1 finding | State now |
|---|---|
| 1. Older guide row matched the full-proxy `FAIL` line | Fixed. `guides/cc-isolated-usage.md:1218` says "(if that line says `Too many open files`, see the next row)", and the next row is the right one |
| 2. Restart advice did not say where to run it | Fixed at `:1197`; "every open HTTPS connection" is also corrected |
| 3. FP-214 joined two root causes | Fixed. FP-215 carries `cause:lost-error fix:propagate-error`, both existing tokens |
| 4. Test file header out of date | Fixed at `test/test_cc_sni_proxy.py:1-3` |
| 5 and 6. Digest wording, `RELAYS` | Accepted. The research doc (`:237`) names the digest follow-up |

## What Looks Good

- **Log contract holds.** The four format strings and the timestamp are untouched, so both readers' patterns still match. Relays ended by a reset or a gone client add no line.
- **The new limit call keeps the exit contract.** `setrlimit` runs in `serve()` before the socket binds. If it raised, `daemonize()` would report the error to the parent and exit 1, so the firewall would fail closed as before (read, not run). It never lowers the inherited soft limit and never changes the hard one.
- **Command line unchanged.** `main()`, `daemonize()` and `stop_prior()` have no diff.
- **`pump()`'s changed error behaviour reaches no outside caller.** It now raises `OSError` instead of swallowing it. Its only callers are `upload()` and `handle()`, and `handle()` catches it.
- **Failure-pattern grammar.** Every entry matches the schema by regex, with no duplicate IDs. `415d50f6` exists and is an ancestor of HEAD.
- **Commit trailers.** Both proxy commits carry `Live-verified: no — <reason>`, the form `hooks/live-verify-gate.sh:18` documents. The second has a `Failure-pattern skip:` line with a reason.
- **Checks run.** The Python suite passes (21 tests), and `scripts/hermeticity-lint --root .` is clean.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Bats wrapper header describes only the subprocess tests | Informational | `test/cc-sni-proxy-unittest.bats:7-8` | High |

## Overall Assessment

The change is consistent with the conventions around it, and existing consumers keep working without edits. The pass 1 fixes landed as asked and introduced no new mismatch. The one finding is optional wording in an unchanged file.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format covering the named surfaces.
- **Answered:** no reader misses anything. The full-proxy `FAIL` line and traceback are shapes main can already write. New names, constants, guide rows and failure-pattern entries match their neighbours.
- **Out of scope:** the design itself, and the fact-check's open items. Its finding that the upstream-already-gone test passes with the behaviour removed still stands, so "21 tests pass" is no evidence for that case.
- **Escalate:** nothing.
- **Method:** I read the code and ran the Python suite, the lint and grammar checks. I did not run the bats suites, the real firewall path or the live proxy. I changed nothing in the worktree. `docs/reviews` there has uncommitted fact-check files (one modified, three untracked) that are not mine.
