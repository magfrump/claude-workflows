# Security Review — fix/guard-taint-check-fail-closed

**Scope:** `git diff main...HEAD` (merge-base cc4e280f, HEAD 2f46b863); main subject `hooks/guard-trusted-writes.py`
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md` (Stage 1)
Commit: 2f46b86324d143784836c5700c9730480e2dcb9a

## Trust Boundary Map

```
B1: [Claude Code PreToolUse stdin JSON (model-chosen tool_input)] → [json.load + isinstance checks, main():599-608] → [tier decision: bash_targets / classify_path]
B2: [session_id from stdin]                                       → [re.sub [A-Za-z0-9_-], :609]                → [taint marker path TAINT_DIR/sid, taint_state():232] (moved: now read only in SOFT branches)
B3: [process environment: HOME, CLAUDE_CONFIG_DIR, CC_WEB_TAINT_DIR, cwd] → [module-level setup :157, :254-306]  → [HARD/SOFT target sets]
B4: [any uncaught exception (from B1-B3 processing)]              → [sys.excepthook _deny_uncaught, :137-155]  → [deny JSON to Claude Code / exit 2] (new)
B5: [hook stdout + exit code]                                     → [Claude Code hook protocol]                → [allow / ask / deny of the tool call]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `tool_input` (command, file_path) | request-time | UNTRUSTED for all sinks (model-chosen; may be steered by outside text) |
| S2 | `session_id` | request-time | UNTRUSTED for path construction; sanitized to `[A-Za-z0-9_-]` before use (:609) |
| S3 | `CC_WEB_TAINT_DIR`, `CLAUDE_CONFIG_DIR`, `HOME`, cwd | deploy-time / session env | trusted for path roots (same-uid operator config); untrusted for availability (can be unset, relative, deleted) |
| S4 | taint marker existence / fs errors from `os.stat` | runtime-mutable (same uid) | trusted as a taint signal under S1 (constraints); errors classed as "unknown" |
| S5 | exception text (`str(exc)`) | request-time-derived | UNTRUSTED for display sinks (TUI, model context); not attacker-reachable on any path found |

The diff moves the S4 read behind every HARD decision (B2 moved) and adds B4, a catch-all that turns any uncaught exception into a deny. The remaining ways for a HARD-tier call to end without a decision are the deliberate `defer()` sites in `main()` and process-level outcomes the hook cannot see (kill on timeout, missing interpreter, closed stdout).

## Findings

#### 1. A parse failure that is not malformed JSON (RecursionError) still defers a HARD-tier call

**Severity:** Medium
**Location:** `hooks/guard-trusted-writes.py:599-602` (pre-existing; unchanged by the diff)
**Boundary:** B1, B5
**Move:** 3 (error path), 11 (bypass enumeration)
**Confidence:** Low (reachability depends on whether Claude Code forwards unknown `tool_input` keys to the hook, not verified)
**Legibility-target:** the brief's criterion 3 ("search the hook for other raise-before-decision steps") and the research doc's error-class table row `:597`

Evidence:
```
    try:
        data = json.load(sys.stdin)
    except Exception:
        defer()
```
(remainder of `main()` :603-692 read; no later re-parse.)

Probe (`sec1/probe.sh`, case 1): a Bash payload whose `tool_input.command` is `echo x > ~/.claude/hooks/a.sh` (HARD, normally deny) plus an extra key nested 100 000 levels deep yields `rc=0 out=` (no output, defer). `json.load` raises `RecursionError`, which is an `Exception`, so the deliberate "malformed stdin defers" path swallows it although the payload is well-formed JSON naming a HARD target. `MemoryError` on a huge stdin takes the same path (not run). The excepthook added by this branch would deny these if the `except` did not catch them. Reaching it needs the model to emit a pathologically nested extra field (e.g. steered by injected outside text) and Claude Code to pass it through schema validation; if Claude Code strips or rejects unknown keys, the case is unreachable. On 2.1.348 the live run shows Claude Code itself refusing that particular Bash write, so for that row the guard is the second layer; a hard-resolved Write (linked hook checkout path) would have no other gate.

**Recommendation:** Narrow the clause to `except ValueError:` (covers `JSONDecodeError` and `UnicodeDecodeError`), so genuine malformed input still defers and `RecursionError`/`MemoryError` reach `_deny_uncaught`. One-line change; add a bats case with a deeply nested extra key on a HARD Bash write.

#### 2. Excepthook deny reason passes control and bidi characters from exception text through to the display

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:140`
**Boundary:** B4, B5 (S5)
**Move:** 7 (serialization boundary)
**Confidence:** Medium

Evidence:
```
        what = " ".join(f"{exc_type.__name__}: {exc}".split())[:300]
```
JSON injection is not possible: `json.dumps` (default `ensure_ascii`) escapes everything (probe case 7: `\u001b[31mRED\u001b[0m ‮`), and whitespace normalisation removes newlines. But after Claude Code decodes the JSON, ESC/ANSI and RLO characters in the exception text reach the TUI line `PreToolUse:… hook error: …` and the model's context; the file already strips these for model-chosen text in `_clean()` (`_STRIP_CATS`). No path was found where S1 text reaches an exception message (classify_path's raising steps are wrapped; the research doc's fuzz agrees), so this is hardening only. Paths and errno text in the reason are same-uid local information, not secrets; no leak of concern.

**Recommendation:** Optional: strip `Cc/Cf/Zl/Zp` characters from `what` (inline, since `_clean` is defined after the hook is installed).

#### 3. Taint state still reads as "untainted" in three unknowable cases

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:229-235`
**Boundary:** B2, B3
**Move:** 3, 5 (invert the access model)
**Confidence:** High (executed)

Evidence:
```
    if not sid:
        return False, None
    try:
        os.stat(TAINT_DIR / sid)
        return True, None
    except FileNotFoundError:
        return False, None
```
Probe cases 2-4, all `rc=0 out=` (no ask) on a SOFT Write: (a) a relative `CC_WEB_TAINT_DIR` with the hook's cwd deleted (`getcwd` gives ENOENT, read as "no marker"); (b) an empty `CC_WEB_TAINT_DIR` (`Path("")` is `.`, cwd-relative); (c) an empty or fully filtered `session_id` with the taint dir unreadable. All predate the branch and need operator misconfiguration or a non-Claude-Code caller; `web-taint-mark.py` cannot record taint in those states either, so the guard's answer matches what the marker could have written. Listed so the "ask when taint state cannot be read" invariant in the header (:57-59) is not read as covering them.

**Recommendation:** None required. If wanted: treat a non-absolute `TAINT_DIR` as an error in `taint_state` (ask), which covers (a) and (b).

#### 4. Lockout consequence of the excepthook: proportionate, wording leads the model to retry

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:126-155`
**Boundary:** B3, B4
**Move:** 3, 8
**Confidence:** Medium

Evidence:
```
                "call rather than let it through unchecked. Fix what the error names (for "
                "example the HOME or CLAUDE_CONFIG_DIR setting, or a working directory that "
                "no longer exists) and retry."}}))
```
A module-level raise (relative `CLAUDE_CONFIG_DIR` + deleted cwd; `Path.home()` with no HOME and no passwd entry) denies every Bash/Edit/Write/MultiEdit call, including read-only Bash, for the rest of the session; Read/Grep/Glob are not in the matcher and still work. This is H2's intended trade (degradation only narrows access) and it is loud and names the cause; the triggers are environment faults, not something an honest slip in an edit produces, so it is proportionate under S1 and does not create a standing restriction on self-merges. The deleted-cwd trigger is plausible in this harness (a session whose worktree is removed) only with a relative `CLAUDE_CONFIG_DIR`, which no shipped script sets (`profiles/interview/install.sh:89` exports an absolute one). The fix for every named cause is outside the session (env or restart), so "and retry" invites a retry loop that cannot succeed.

**Recommendation:** Say "fix it outside this session (the setting or a restart in an existing directory)", in place of "and retry". Not a blocker.

## Untested bypass candidates

- **Claude Code forwarding unknown `tool_input` keys** (Finding 1's reachability): the hook-level outcome was executed; whether Claude Code 2.1.348 passes a deeply nested extra key through its tool schema was not tested (needs the live harness).
- **`MemoryError` from `json.load` on a huge stdin**: same `except Exception` path as Finding 1; not run (needs memory-limited process).
- **Hook killed on timeout / `python3` missing (exit 127)**: process-level, bypass the excepthook entirely; outside the hook's control and pre-existing (research doc pre-mortem item 5). Not tested.
- **Partial print then second JSON object** (an `emit()` print that fails mid-write followed by the excepthook's print producing two concatenated objects): judged implausible on a pipe (a failing write fails both prints, giving `os._exit(2)`); not tested.

## Endorsement Claims

- **Claim:** No HARD-tier decision in `main()` reads the taint state; `soft_gate` is called only from the two `tier == "soft"` branches, after every HARD `emit`/`defer`.
  **Location:** `hooks/guard-trusted-writes.py:609-690`
  **Evidence:** executed
  **Verified:** read all of `main()`; `rg`-level check that `taint_state` is referenced only from `soft_gate` and `soft_gate` only at :638 and :688; ran the seven new bats cases (all pass as uid 1000, including the mode-000 and long-sid HARD denies).
  **Not verified:** HARD behaviour under a root uid with a mode-000 dir (those cases skip as root; the long-sid case covers root).
  **route: code-fact-check**
- **Claim:** An exception escaping module setup or `main()` produces a deny JSON on exit 0; an exception raised while building or printing that deny produces exit 2.
  **Location:** `hooks/guard-trusted-writes.py:137-155`
  **Evidence:** executed
  **Verified:** bats "an uncaught error denies…" (deleted cwd + relative config dir); probe: SIGINT while blocked in `json.load` → deny, rc 0 (KeyboardInterrupt reaches the hook); unbounded recursion → deny, rc 0; an exception whose `__str__` raises → rc 2.
  **Not verified:** a raise before :155 (only `from __future__` and stdlib imports precede it; a broken interpreter install was not simulated).
  **route: code-fact-check**
- **Claim:** The deny and ask JSON cannot be broken out of by exception or errno text: both are built with `json.dumps` and default ASCII escaping.
  **Location:** `hooks/guard-trusted-writes.py:141-149`, `:159-164`
  **Evidence:** executed (probe case 7: quotes, braces, ESC and U+202E all escaped; output parses)
  **Not verified:** how Claude Code renders the decoded reason (Finding 2).
- **Claim:** The marker path cannot escape `TAINT_DIR` via the session id: `sid` is filtered to `[A-Za-z0-9_-]` and an empty value returns before `os.stat`.
  **Location:** `hooks/guard-trusted-writes.py:609`, `:229-232`
  **Evidence:** read-static
  **Verified:** read the filter and the early return; `web-taint-mark.py:51` uses the identical filter, so both hooks name the same marker.
  **Not verified:** the value of `CC_WEB_TAINT_DIR` itself (operator config, Finding 3).

## Primitive sweep

Primitive: filesystem path construction / stat / open on hook-computed paths
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/guard-trusted-writes.py:232` `os.stat(TAINT_DIR / sid)` | S2, S3 | sid filter :609; empty-sid return | cleared (Finding 3 for unknowable states) |
| `hooks/guard-trusted-writes.py:187` `open(marker)` in `fetch_summary` | S2, S3 | reached only when tainted; `except Exception` | cleared — unchanged, never raises out |
| `hooks/guard-trusted-writes.py:268` `os.path.abspath(cfg)` | S3 | none (raises at module level) | cleared — now caught by the excepthook (deny) |
| `hooks/guard-trusted-writes.py:254` `Path.home()` | S3 | none | cleared — excepthook deny (not built in the suite, per research doc) |

Primitive: deserialization
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/guard-trusted-writes.py:600` `json.load(sys.stdin)` | S1 | `except Exception: defer()` | Finding 1 (RecursionError/MemoryError defer) |
| `hooks/guard-trusted-writes.py:197` `json.loads(ln)` (marker log) | S4 | per-line `except` | cleared — enriches ask text only |

Primitive: serialization to the hook protocol
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/guard-trusted-writes.py:141` excepthook `json.dumps` | S5 | `ensure_ascii`, whitespace fold, 300-char cap | Finding 2 (Informational) |
| `hooks/guard-trusted-writes.py:160` `emit` `json.dumps` | S1 (`name`), S3 (`TAINT_DIR`), S5 (`err`) | `ensure_ascii` | cleared — `err` bounded to 300 chars, no S1 text |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | RecursionError/MemoryError in `json.load` defers a HARD-tier call (pre-existing) | Medium | B1, B5 | `hooks/guard-trusted-writes.py:599-602` | Low |
| 2 | Excepthook reason keeps control/bidi chars | Informational | B4, B5 | `hooks/guard-trusted-writes.py:140` | Medium |
| 3 | Three unknowable taint states read as untainted (pre-existing) | Informational | B2, B3 | `hooks/guard-trusted-writes.py:229-235` | High |
| 4 | Lockout proportionate; "and retry" wording | Informational | B3, B4 | `hooks/guard-trusted-writes.py:145-149` | Medium |

## Overall Assessment

The change does what it sets out to do: the taint read can no longer reach a HARD decision, and every uncaught exception I could raise (module-level, in `main()`, KeyboardInterrupt, recursion, an exception inside the excepthook's own formatting) ends in a deny on exit 0 or exit 2, never exit 1. No exit-1 path was found. The excepthook's JSON cannot be injected into, and its text leaks nothing beyond same-uid paths and errno messages. The lockout it creates is proportionate under H2/S1. The one remaining no-decision path on a HARD call inside the hook's control is pre-existing and adjacent: `main()`'s `except Exception` around `json.load` also swallows `RecursionError`/`MemoryError` from well-formed but pathological input (Finding 1). Narrowing that clause to `ValueError` is a one-line fix that fits this branch's purpose; its real-world reachability depends on Claude Code's handling of unknown tool-input keys, which was not tested. No findings within the code paths read block merge; endorsement claims are executed but pending code-fact-check verdicts.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed/docs/reviews/security-review-2026-12-15-guard-taint-check-fail-closed.md, structured per the security-reviewer skill."
- **Answered:** all four focus questions. Exit-1/no-decision paths: none found from exceptions (in the excepthook, SystemExit, KeyboardInterrupt, threads (none exist), recursion); exit 0 with no output remains for `json.load` RecursionError/MemoryError (Finding 1) and a closed fd 1 (probe case 6, not reachable under Claude Code). SOFT ask: reached on both SOFT branches; the cases that still read as untainted are in Finding 3. Leakage/injection: Finding 2 and the third endorsement claim. Lockout proportionality: Finding 4.
- **Out of scope:** the excepthook line-number bug (the fact-check already filed it); NotebookEdit; N2/A8 Bash shapes; hostile same-uid tampering with markers (S1).
- **Escalate:** none.
