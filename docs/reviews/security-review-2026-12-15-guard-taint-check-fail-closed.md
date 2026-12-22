# Security Review — branch fix/guard-taint-check-fail-closed (final confirming pass)

**Scope:** `git diff main...HEAD` (merge-base cc4e280f, HEAD f86c1569), excluding `docs/reviews/`; main subject `hooks/guard-trusted-writes.py` (722 lines, read in full from line 120; header comments read in the diff)
**Date:** 2026-12-15
**Based on:** Stage 1 merged fact-check, `docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md` (k=3)
Commit: f86c15693e5359b08412a4a6f322f8ecc676cb35

## Trust Boundary Map

```
B1: [Claude Code PreToolUse JSON on stdin]      → [main(): bytes → UTF-8 → json.loads, ValueError defers]    → [tier decision: deny / defer / ask]
B2: [taint marker under CC_WEB_TAINT_DIR (fs)]  → [taint_state(): os.stat, only in soft_gate]              → [SOFT ask / no opinion]   (moved: was top of main())
B3: [process env + fs at module import]        → [module setup: Path.home(), config_dir(), glob, iterdir]   → [HARD target sets]
B4: [any uncaught exception]                    → [sys.excepthook = _deny_uncaught]                          → [deny JSON, exit 0; exit 2 if it cannot print]   (new)
B5: [hook exit status + stdout]                 → [Claude Code hook protocol]                                → [call allowed / refused]
B6: [interpreter startup: sys.path[0] = guard's dir] → [imports at :123, before :173]                       → [guard code]
```

| Source | Mutability | Trust classification |
|---|---|---|
| S1: stdin payload (`tool_name`, `tool_input`, `session_id`) | request-time | UNTRUSTED for every sink (path classification, deny-reason text); model-chosen paths and commands |
| S2: taint marker existence / taint dir state | runtime-mutable (web-taint-mark.py, any same-uid process) | trusted for availability (an unreadable state asks, never decides HARD); a missing marker is read as untainted, so tampering lowers SOFT gating only (S1: honest slips, not hostile loops) |
| S3: `HOME`, `CLAUDE_CONFIG_DIR`, `CC_WEB_TAINT_DIR`, `PYTHONIOENCODING`, cwd | deploy-time / session-start | trusted for intent, untrusted for well-formedness (relative, empty, deleted cwd are honest slips that must not fail open) |
| S4: files beside the guard on `sys.path[0]` | runtime-mutable (same uid) | trusted code by position; a stray module there runs inside the guard |
| S5: exception text (`exc_type`, `str(exc)`) | request-time (derived from S1/S3) | untrusted for the reason text: control/format characters stripped, cut to 300 |

What enters: S1 on every call; S2 only on SOFT paths now; S3 at import. The branch moves B2 behind every HARD branch and adds B4 so that no uncaught error reaches B5 as exit 1. The remaining assumption is that everything before line 173 (imports) cannot fail, and that ValueError from the parse only comes from documents Claude Code cannot send.

## Findings

#### 1. A non-preloaded stdlib import before the excepthook still fails open; the branch adds one (`traceback`)

**Severity:** Informational — out of scope (constraints S1)
**Location:** `hooks/guard-trusted-writes.py:123` (`import sys, os, re, json, stat, unicodedata, traceback`), `:173` (`sys.excepthook = _deny_uncaught`)
**Boundary:** B6, B5
**Move:** 3 (error path), 11 (bypass enumeration)
**Confidence:** High (executed)
**Legibility-target:** hook maintainer

The wiring runs `python3 {{CLAUDE_DIR}}/hooks/guard-trusted-writes.py` without `-I`, so the guard's own directory is `sys.path[0]`. Evidence (probe `secf/probe-final.sh` case 11a, a copy of the guard with a `traceback.py` beside it that raises `ImportError`): `11a bash-hard rc=1 out=` on a HARD Bash write (`echo x > ~/.claude/hooks/a.sh`), traceback ending `File ".../sh/g.py", line 123, in <module> ... ImportError: planted`. The same module named `stat.py` did not fail (`11b ... "permissionDecision": "deny"`): `stat` is already in `sys.modules` from startup, while `traceback`, `json` and `re` are not. `json`/`re` shadowing is pre-existing; `traceback` is new on this branch, so the branch's own net is the one import that can still turn into exit 1. Reaching it needs a file named like a stdlib module placed in the hooks dir, which is "planted hooks" under S1; the fact-check already records "Errors during imports before the excepthook is installed (:173) are not covered."

**Recommendation:** Optional hardening: install the excepthook right after `import sys, os, json` and import `traceback` (and `unicodedata`) inside `_deny_uncaught`, where an `ImportError` falls to the existing `except BaseException: os._exit(2)`. Or add `-I` to the wiring command (a wiring change, outside this brief). Not a merge blocker.

#### 2. The setup-error remedy and the SOFT ask remedy can name the wrong fix (ask/deny fatigue)

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:263-266`
**Boundary:** B2
**Move:** 3
**Confidence:** High (fact-check r2 and this pass's probe 9b)
**Legibility-target:** the human approving the ask

The unreadable-taint ask ends `To stop these asks, make the web-taint directory ({TAINT_DIR}) readable to you.` For ENAMETOOLONG (a session id longer than 255) or a taint dir path that is a regular file (`NotADirectoryError`), making the dir readable does not stop the asks. A remedy that cannot work trains the user to approve SOFT asks without reading them, which is the opposite of what the ask is for. The error class itself is named in the text, so the user can work it out; this is wording, not a gap. Already escalated by the fact-check (`orchestrator: ask-text remedy wording`); recorded here only for its security angle.

**Recommendation:** Say "make the web-taint directory usable (readable, and a directory)" or drop the remedy for non-`PermissionError` cases.

#### 3. Well-formed-in-transit but non-UTF-8 or BOM-prefixed stdin defers on a HARD payload

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:626-629`
**Boundary:** B1
**Move:** 11
**Confidence:** Medium (behaviour executed; unreachability inferred)
**Legibility-target:** hook maintainer

Probe cases 6a (a raw `\xff` byte inside a HARD Bash command) and 7a (a UTF-8 BOM before a valid HARD payload) both give `rc=0 out=` (defer): `UnicodeDecodeError` and the BOM `JSONDecodeError` are `ValueError`. Claude Code serialises the payload with Node's `JSON.stringify` and writes it as UTF-8, which escapes lone surrogates and emits no BOM, so neither is expected from the real caller (same reasoning as the accepted C10, the 4300-digit integer). Recorded so the family "ValueError on a document Claude Code cannot emit" is listed whole: C10, invalid UTF-8, a leading BOM.

**Recommendation:** None needed for merge; if the code comment at `:624-625` is touched again, name all three.

## Untested bypass candidates

- **Hook killed by timeout or signal** (a hang on a stale network mount during `resolve()`/`stat`): Claude Code treats it as non-blocking; pre-existing, recorded in the research doc's pre-mortem item 5. Not probed: needs a hanging filesystem.
- **Marker that is a FIFO**: `os.stat` succeeds, the session reads as tainted, and `fetch_summary`'s `open()` blocks until the hook times out, so the SOFT write goes ahead. SOFT only, pre-existing, needs a deliberately made FIFO at the marker path (S1). Not executed.
- **Whether Claude Code forwards unknown deeply nested `tool_input` keys**, which decides whether the RecursionError deny (pass-1 A1) is reachable at all. Not testable without the live binary; the deny is the fail-closed side either way.
- **NotebookEdit** on any HARD path: outside the matcher; out of scope (prior decision).

## Endorsement Claims

- **Claim:** On a SOFT Bash or file-tool path with a non-empty sanitised session id, an unreadable taint state (EACCES below a mode-000 parent) yields `ask` naming the error, by both tools.
  **Location:** `hooks/guard-trusted-writes.py:238-269, 664-666, 714-716`
  **Evidence:** executed
  **Verified:** probe 9b (Write to `proj/.claude/skills/s/SKILL.md`) and 9c (`echo x > CLAUDE.md`): `"permissionDecision": "ask"`, reason starts `could not read whether this session fetched web content (PermissionError: [E…`; read every caller of `soft_gate` (two, one per tool branch).
  **Not verified:** an empty or all-filtered session id (probe 9a and 8a: defer, the accepted C3) and a relative `CC_WEB_TAINT_DIR` with a deleted cwd (probe 5a: defer, C3) do not reach the ask.
  **route: code-fact-check**

- **Claim:** No taint read happens on any path before a HARD branch returns; the only `TAINT_DIR` stat is inside `taint_state`, reached only from `soft_gate`.
  **Location:** `hooks/guard-trusted-writes.py:250, 636-717`
  **Evidence:** read-static (plus fact-check execution)
  **Verified:** read `main()` signature to `:719` and every reference to `TAINT_DIR`/`taint_state`/`soft_gate`; fact-check summary reports "no taint read before HARD" by execution.
  **Not verified:** `fetch_summary` is reached only after a successful stat; its blocking on a FIFO marker (untested candidate above).
  **route: code-fact-check**

- **Claim:** An uncaught error inside `main()` (closed stdin) produces a deny on exit 0 naming guard line 627 and the per-call remedy.
  **Location:** `hooks/guard-trusted-writes.py:145-173, 627`
  **Evidence:** executed
  **Verified:** probe 2a (`python3 guard 0<&-`): `rc=0`, `"permissionDecision": "deny"`, `hit an error at line 627`.
  **Not verified:** an error raised from inside an imported stdlib module before `:173` (Finding 1).
  **route: code-fact-check**

- **Claim:** A deleted cwd with `CLAUDE_CONFIG_DIR` unset does not trigger the setup lockout: a HARD Bash write is denied on its merits and ordinary calls defer.
  **Location:** `hooks/guard-trusted-writes.py:272-324, 533-536`
  **Evidence:** executed
  **Verified:** probes 1a (`deny`, the Bash HARD text), 1b (`~/.claude/settings.json` Write defers to the deny rule, as designed), 1c (relative `CLAUDE.md` classified SOFT via the abspath fallback, untainted, defer), 1d (`ls` defers).
  **Not verified:** a relative `CLAUDE_CONFIG_DIR` combined with a deleted cwd (the lockout case; covered by the suite's "an uncaught error denies…" case per the fact-check, not re-run here).

- **Claim:** `PYTHONWARNINGS=error`, `HOME` unset (with a passwd entry) and a mode-000 tainted marker do not change HARD or SOFT outcomes: HARD Bash denies, the tainted SOFT write asks.
  **Location:** `hooks/guard-trusted-writes.py:272, 250`
  **Evidence:** executed
  **Verified:** probes 3a, 10a (`deny`), 4a (`ask`, "This session fetched web content…": `os.stat` on a 000 file succeeds, `fetch_summary` falls back).
  **Not verified:** `HOME` unset with no passwd entry (`Path.home()` RuntimeError; research doc says not buildable here).

## Primitive sweep

Primitive: filesystem stat/open/resolve on a path built from S1/S2/S3

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:250` `os.stat(TAINT_DIR / sid)` | S1 session_id (filtered `[A-Za-z0-9_-]`), S3 `CC_WEB_TAINT_DIR` | try: FileNotFoundError → untainted, OSError/ValueError → ask | cleared — SOFT only; C3 residue (empty sid, relative dir) accepted |
| `:205` `open(marker, "rb")` in `fetch_summary` | S1 sid, S3 | `except Exception` | cleared for raises; FIFO block listed as untested candidate |
| `:286` `os.path.abspath(cfg)` | S3 | none at site; net B4 | cleared — setup deny (lockout, see Overall) |
| `:289` `_safe_resolve` / `:301` glob / `:316` iterdir / `:322` is_dir | S3 | try per site | cleared — unchanged by branch |
| `:409-446` `_verified_worktree` lstat/open/realpath | S1 path | `except Exception` → None (SOFT); lstat before open avoids FIFO | cleared — unchanged |
| `:534`, `:690` `os.path.abspath` | S1 path | try → "soft" / `Path(fp).name` | cleared |
| `:627` `sys.stdin.buffer.read()` | S1 | ValueError defers; others → B4 deny | Finding 3 (residual ValueError family) |

Primitive sweep: no exec, deserialisation beyond `json.loads`, SQL or HTML sinks in scope.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Stdlib import shadowing before the excepthook fails open; branch adds `traceback` | Informational (out of scope, S1) | B6, B5 | `hooks/guard-trusted-writes.py:123,173` | High |
| 2 | SOFT ask remedy wrong for ENAMETOOLONG / file-as-dir | Informational | B2 | `hooks/guard-trusted-writes.py:263-266` | High |
| 3 | Non-UTF-8 byte or BOM on stdin defers a HARD payload (unreachable from Claude Code) | Informational | B1 | `hooks/guard-trusted-writes.py:626-629` | Medium |

## Overall Assessment

No Medium-or-above finding on this final pass. Every HARD-tier path I could build ends in a deny, or in the designed defer to a deny rule, with exit 0: under a deleted cwd, closed stdin, an ASCII codec, `PYTHONWARNINGS=error`, `HOME` unset, and an unsearchable or file-typed taint dir. The remaining ways a HARD call can end in exit 1, no output or a defer are all outside what Claude Code sends or what S1 covers: a planted stdlib-named module beside the guard (Finding 1), `ValueError` documents Claude Code cannot emit (Finding 3, C10), a hook timeout or signal, and the designed `hard` defer. The SOFT ask on an unreadable taint state is reached on both SOFT branches whenever the sanitised session id is non-empty and the taint dir is absolute; the exceptions are the accepted C3 states. On the lockout trade under S1: a setup error now refuses every Bash/Edit/Write/MultiEdit call. Only two setup states trigger it: a relative `CLAUDE_CONFIG_DIR` with a deleted cwd, or no `HOME` and no passwd entry. A deleted cwd alone does not trigger it (probe 1). The deny names the error, its line and the out-of-session fix, and reads stay available. That narrows access loudly, as H2 requires, and does not stop self-merges done outside the session, so it is proportionate under S1. The single most useful follow-up is Finding 1's two-line reorder (lazy `traceback` import), which is optional. Endorsement claims are `executed`, or `read-static` with fact-check execution behind them and their unverified hop named: no findings within the code paths read that block merge; the claims marked `route: code-fact-check` await execution-backed verdicts. The live-pass2 provenance gap the fact-check escalated (`live-pass2.txt` is byte-identical to pass 1 and records no guard revision) still stands. The live run that most directly exercises the pass-2 stdin change is therefore unproven for f86c1569. The unit suite and probe 2a cover that change instead.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed/docs/reviews/security-review-2026-12-15-guard-taint-check-fail-closed.md (overwrite the earlier pass's report in place), structured per the security-reviewer skill."
- **Answered:** remaining HARD paths to exit 1 / no output / defer (enumerated, probed); whether the SOFT ask is reached on every SOFT path (yes, except the accepted C3 states); the lockout trade under S1 (narrow trigger set, loud, proportionate).
- **Out of scope:** NotebookEdit; N2/A8 Bash shapes; hostile same-uid tampering of the taint marker or hooks dir (S1); the wiring command's lack of `-I`.
- **Escalate:** the fact-check's live-pass2 provenance gap on the enforcement file's `Live-verified` trailer (orchestrator decision); the ask-remedy wording (Finding 2) if the orchestrator wants it fixed before merge.

Probe script and output: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-guard-taint-check-fail-closed/secf/probe-final.sh`, `.../secf/probe-final.out`.
