# Performance Review — fix/guard-taint-check-fail-closed (final confirming pass, full branch)

**Scope:** `git diff main...f86c1569` (merge-base cc4e280f), excluding `docs/reviews/`
**Date:** 2026-12-15
**Based on:** Stage 1 merged code-fact-check, final pass (k=3, HEAD f86c1569; runtime behaviour verified by execution: no taint read before HARD, excepthook installed first, stdin read as bytes and decoded as UTF-8, only `ValueError` defers, 169/169), plus scratch probes `perff/probe.sh` and `perff/probe2.py` (Python 3.11.2, this host, base guard from `git show cc4e280f:…` against the HEAD guard, timing runs interleaved)

## Data Flow and Hot Paths

`hooks/guard-trusted-writes.py` is a PreToolUse hook. Claude Code starts a new `python3` process for every Bash, Edit, Write and MultiEdit call, so interpreter start, module imports, module-level setup and `main()` all sit on the **hot path**: their cost is added to every gated tool call, once per call. Nothing persists between calls, so there is no cache, no accumulation and no contention to look at. The input is one JSON document per call. It is usually small, but a Write or Edit carries the whole file content, so large payloads are realistic (several MB).

What the branch changes on that path:

1. **Imports** (`:123`): `traceback` is added to the eager import line. It runs on every call.
2. **Excepthook install** (`:126-354`): defining and assigning `_deny_uncaught` costs nothing measurable. Its body runs only on an uncaught error, at most once per process, so it is **cold**.
3. **stdin parse** (`:626-629`): `json.load(sys.stdin)` became `json.loads(sys.stdin.buffer.read().decode("utf-8"))`, and the defer now catches `ValueError` only. This runs on every call and scales with payload size.
4. **Taint stat** (`:238-269`, callers `:664-666`, `:714-716`): it moved from the top of `main()` into `soft_gate`, so it runs only on SOFT-tier calls. Before, it ran on every call that had a session id.
5. **Tests**: nine new bats cases. One of them builds a 200 KB payload nested 100000 deep.

Measured (probe2, 60 interleaved runs per variant, median / p90 wall ms per process):

| Case | base cc4e280f | HEAD f86c1569 | HEAD with `traceback` imported lazily |
|---|---|---|---|
| Ordinary Bash `ls` | 21.3 / 27.3 | 24.8 / 32.7 | 22.5 / 28.2 |
| SOFT Write (untainted) | 22.2 / 27.5 | 25.2 / 32.2 | 23.2 / 30.7 |

| Payload (single run, wall / child maxrss) | base | HEAD |
|---|---|---|
| Write, ~1 MB UTF-8 content | 0.031 s / 12 MB | 0.040 s / 13 MB |
| Write, ~10 MB | 0.060 s / 26 MB | 0.069 s / 26 MB |
| Write, ~50 MB | 0.169 s / 86 MB | 0.143 s / 86 MB |
| Bats deep-nesting payload (n=100000) | 0.028 s / 11 MB (defers) | 0.028 s / 12 MB (denies, 480 B out) |

`python3 -X importtime -c 'import traceback'`: 8888 µs cumulative on a cold first run, pulling in `textwrap`, `contextlib` and `linecache`, none of which the interpreter has loaded at startup (`"traceback" in sys.modules` → False). The interleaved runs give the warm per-call price: about 2.3 ms (HEAD 24.8 ms against the lazy variant's 22.5 ms).

## Findings

#### `traceback` is imported eagerly on every gated tool call but used only on the error path

**Severity:** Low
**Location:** `hooks/guard-trusted-writes.py:123` (use at `:328`)
**Move:** Find the work that moved to the wrong place (error-path dependency loaded on the hot path)
**Classification:** Micro (fixed import cost per process) / Hot path (one fresh process per Bash, Edit, Write and MultiEdit call)
**Confidence:** High
**Legibility-target:** maintainer of `guard-trusted-writes.py`
**Baseline:** 21.3 ms median wall time per ordinary Bash call through the base guard; 24.8 ms through HEAD and 22.5 ms through HEAD with the import made lazy (60 interleaved runs each, `perff/probe2.py`, 2026-12-15, Python 3.11.2)

Evidence (verbatim):
```python
import sys, os, re, json, stat, unicodedata, traceback
```
and, inside `_deny_uncaught` (excerpt; the function runs from `def` at :326 to `os._exit(0)` at :352, and this excerpt stops at :328):
```python
def _deny_uncaught(exc_type, exc, tb):
    try:
        frames = [f for f in traceback.extract_tb(tb) if f.filename == __file__]
        [… remainder: line/remedy selection, print of the deny JSON, flush, except BaseException → os._exit(2), os._exit(0)]
```
`traceback` is referenced only inside `_deny_uncaught`, which runs at most once per process and only when the guard has an uncaught error. The import still runs on every call, so every gated tool call pays it: about 2.3 ms, roughly 10% of the hook's total per-call time, with all of the branch's measured slowdown (~3.5 ms median) coming from it or from noise. Over a session of a few hundred tool calls that is well under a second, so nobody would notice it. It is still a fixed cost that buys nothing on a call that errors in no way.

**Recommendation:** Optional. Move `import traceback` to the first line inside `_deny_uncaught`'s `try:`. If that import ever failed, the existing `except BaseException: os._exit(2)` would still block the call, so the fail-closed property holds (the deny would be exit 2 with no named reason in that one case). Leaving it as is costs nothing that matters either.

## Endorsements (evidence-gated)

- Stdin is now read as bytes and decoded in one step. That costs no more than the old `json.load(sys.stdin)`, which also read the whole stream into one `str` through the text wrapper before parsing. Peak RSS was the same on ~10 MB and ~50 MB Write payloads (26 MB / 86 MB both), and wall time stayed within run-to-run noise (single runs: +9 ms at 1 and 10 MB, −26 ms at 50 MB). This is a scratch measurement, not a fact-check verdict. `[unverified — submitted as claim]`
- The taint marker `os.stat` now runs only on SOFT-tier calls: `taint_state` has one caller, `soft_gate`, which is called only inside the two `tier == "soft"` branches. That removes one stat from every other call that has a session id. `[fact-check: final pass residue — "no taint read before HARD", Verified by execution]`
- With `except ValueError`, the bats case's 200 KB payload nested 100000 deep costs the same as an ordinary call (0.028 s, base and HEAD alike). The parse gives up at a fixed depth, so neither it nor `extract_tb` grows with nesting depth. `[unverified — submitted as claim]`
- The excepthook's error-text strip is now bounded: `f"{exc_type.__name__}: {exc}"[:2000]` is sliced before the per-character `unicodedata.category` pass (`:330-331`). That closes the previous pass's Informational finding (an unbounded per-character pass on the cold path). `[read: hooks/guard-trusted-writes.py:326-352]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `traceback` imported eagerly on every call, used only on the error path | Low | `hooks/guard-trusted-writes.py:123` | High |

## Overall Assessment

Over the whole branch, performance is close to neutral. The structural change, deciding HARD before reading taint, removes a stat from most calls. The stdin change has the same memory profile as before and the same time within noise, measured up to 50 MB payloads. The new fail-closed paths are cold and fast: the deep-nesting deny takes 28 ms, like an ordinary call. The only measurable cost is the eager `traceback` import, about 2.3 ms per gated tool call. It is fixable in place with a one-line move and does not block merge. Last pass's Informational finding (unbounded strip before truncation) has been fixed. No further profiling is needed. The timings come from one host with ±5 ms run-to-run noise. The 2.3 ms import figure is the median difference between two interleaved variants, so it is more reliable than any single wall-clock number above.

## Goal-Alignment Note

The goal is a merge-ready review of `fix/guard-taint-check-fail-closed`. This final confirming pass covers the full branch diff on a hook that starts a fresh `python3` process for every Bash, Edit, Write and MultiEdit call. Nothing here blocks merge. One Low finding is optional: a lazy `traceback` import would save about 2.3 ms per call without weakening fail-closed. The fact-check's open items (the live-pass2 provenance gap, the ask-text remedy wording, the research-doc inaccuracies) are not performance matters, and this report does not address them.
