# Performance Review — fix/guard-taint-check-fail-closed (pass 2, fix commit)

**Scope:** `git diff 2f46b863..7a0d3425` (excluding `docs/reviews/`); commit 2f46b863 read as context only
**Date:** 2026-12-15
**Based on:** Stage 1 code-fact-check, pass 2 (17 Verified, 1 Incorrect: claim 13b, the excepthook reason's wording for errors raised inside `main()`), plus a scratch timing probe (`perf2/probe.sh`, Python 3.11.2, this host)

## Data Flow and Hot Paths

`hooks/guard-trusted-writes.py` is a PreToolUse hook. Claude Code starts a new `python3` process for every Bash, Edit, Write and MultiEdit call, so the module-level setup and `main()` are the hot path. The process is short-lived, so its fixed cost is interpreter start, imports and module setup. In the probe an ordinary `ls` call took 63-75 ms wall clock end to end, and that figure is the baseline for everything below.

The fix commit changes three things that run code:

1. **`main()` stdin parse** (`hooks/guard-trusted-writes.py:612-616`). The clause changed from `except Exception` to `except ValueError`. Parse work on a normal payload is unchanged. On input nested deeper than the C scanner's recursion limit, the `RecursionError` now reaches the excepthook and the call is denied; before, it deferred.
2. **`_deny_uncaught`** (`:141-161`). It now filters frames on `f.filename == __file__` and strips characters one by one with `unicodedata.category` before truncating to 300. It runs only when the guard has an uncaught error, at most once per process, so the path is cold.
3. **A new bats case** (`test/hooks/guard-trusted-writes.bats:1467-1477`). It builds a payload nested 100000 deep and runs the guard on it once.

From 2f46b863 (context): the taint `os.stat` now runs only inside `soft_gate` (`:240`, called from `:650` and `:700`). It no longer runs at the top of every call. That removes one stat per non-SOFT call, a small saving.

Measured (probe, 3 runs each):

| Case | Wall ms |
|---|---|
| Ordinary `ls` call through the guard | 63, 74, 75 |
| Deep (n=100000, 200211-byte) payload through the guard → deny | 82, 66, 67 |
| Building the bats payload with `python3 -c` | 34 |
| `json.loads` on `[`*n + `]`*n, n = 1000 / 10000 / 100000 | 0.60 / 0.27 / 0.20 (RecursionError, 4 tb frames) |
| `unicodedata.category` strip over a 1 MB message | 173.3 |

The C scanner gives up at about depth 1000, so a deeper payload costs no more parse time. The traceback holds 4 frames (none for the C recursion), so `extract_tb` in the excepthook has a fixed cost.

## Findings

#### Excepthook strips characters from the whole error text before truncating it

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:145-147`
**Move:** Hidden multiplication (per-character work on an unbounded string) / Memory lifecycle
**Classification:** Micro (per-character constant factor) / Cold path (runs only on an uncaught error, at most once per process)
**Confidence:** Medium
**Legibility-target:** maintainer reading `_deny_uncaught`
**Baseline:** 173.3 ms to strip a 1 MB message with the same generator expression, measured by the scratch probe `perf2/probe.sh` on 2026-12-15 (Python 3.11.2)

Evidence (verbatim; the lines run from `try:` at :142 to `os._exit(0)` at :161, and this excerpt stops at :147):
```python
        what = "".join(" " if unicodedata.category(c) in ("Cc", "Cf", "Zl", "Zp") else c
                       for c in f"{exc_type.__name__}: {exc}")
        what = " ".join(what.split())[:300]
        [… remainder of _deny_uncaught: print of the deny JSON, flush, except BaseException → os._exit(2), os._exit(0)]
```
The `[:300]` cut comes after the per-character pass and the whitespace split, so the cost grows with `len(str(exc))`, not with 300. The pre-fix line `" ".join(...split())[:300]` already worked on the whole string, so this is not new. The new part is the Python-level generator: about 170 ns per character, against C-level `split`. Every error traced in the research doc's error-class table has a short message (`FileNotFoundError`, `RuntimeError` from `Path.home()`, the fixed `RecursionError` text). An error message that quotes a large part of the tool input would add latency before the deny, but no such source was found. Correctness holds either way, because the deny is still printed.

**Recommendation:** Optional. Slice the source text before stripping, e.g. `f"{exc_type.__name__}: {exc}"[:2000]`, so the cost stays bounded. Not a merge blocker.

## Endorsements (evidence-gated)

- With the clause narrowed to `except ValueError`, a deeply nested payload fails fast. `json.load` raises at about depth 1000 with 4 traceback frames, and a guard run on the bats case's 200 KB payload takes about as long as an ordinary call (66-82 ms vs 63-75 ms, 3 runs each). Neither the parse nor `extract_tb` grows with nesting depth past the limit. This is a timing measurement from the scratch probe, not a fact-check verdict. `[unverified — submitted as claim]`
- On every path that never reaches a SOFT tier, the taint marker `os.stat` no longer runs. `taint_state` has one caller, `soft_gate`, and `soft_gate` is called only at :650 and :700, inside `tier == "soft"` branches. `[read: hooks/guard-trusted-writes.py:228-259, 606-704]`
- The new bats case adds about 34 ms for the payload build and about 70 ms for one guard run to the suite. That is the same order as any other single case in the file. The payload goes to the guard on stdin through a here-string, not as an argv element, so Linux's 128 KiB per-argument limit (`MAX_ARG_STRLEN`) does not apply. `[read: test/hooks/guard-trusted-writes.bats:66-68, 1467-1477]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Excepthook strips characters from the whole error text before truncating it | Informational | `hooks/guard-trusted-writes.py:145-147` | Medium |

## Overall Assessment

The fix commit's performance posture is neutral to slightly positive. The hot path (one process per tool call) gains no work on ordinary calls. The `except ValueError` change only reroutes the rare deep-nesting `RecursionError` to the excepthook, which is cold and costs about the same as an ordinary run. The branch's main change cuts the taint stat from every non-SOFT call. The one finding is an Informational constant-factor item on the cold error path with no known large-message source. No profiling is needed before merge.

One non-performance note for the fact-check and test owners: the case uses n=100000 although depth 1000 already trips Python 3.11's C scanner. That margin presumably exists because later CPythons raised the C recursion limit (3.12) or moved to stack-based checks (3.14). Whether 100000 still raises `RecursionError` on a 3.14 interpreter was not verified here. If it parses, the case would defer and fail. `[unverified — submitted as claim]`

## Goal-Alignment Note

The goal is a merge-ready review of `fix/guard-taint-check-fail-closed`. This pass looked at the pass-1 fix commit's performance on a hook that runs on every Bash, Edit, Write and MultiEdit call. Nothing here blocks merge. The fix adds no hot-path cost, the deny-on-deep-nesting path is as fast as an ordinary call, and the new test costs about 100 ms. The Informational finding is optional hardening of a cold path. The Python 3.14 note above is a portability check for the test, not a performance issue. Fact-check claim 13b (the reason wording for errors inside `main()`) is a text issue and does not affect performance.
