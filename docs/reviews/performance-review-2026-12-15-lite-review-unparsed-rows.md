# Performance Review: fix/lite-review-unparsed-rows (final confirming pass at 03d8598e)

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows, with docs/reviews/ excluded. The only code change is in `scripts/lite-review.py`. The other changed files are tests and prose.
**Date:** 2026-12-14
**Based on:** the final-pass fact-check summary in the brief (k=3 at 03d8598e, no Incorrect verdicts, `parse_findings` checked to give the same output as main on 200k fuzzed inputs and 30 replay replies), plus the earlier performance review and rubric rows C2 and C3.

## Data Flow and Hot Paths

`lite-review.py` runs once after each fix batch in the review-fix loop. Each run makes one headless `claude -p` call that takes seconds, then parses the reply once. At 03d8598e, `main()` calls `_parse(text)` once (line 286) and passes the `kept` index set to `unparsed_rows(text, kept)` (line 287). `unparsed_rows` then does one `splitlines`, one pass to find the first line that mentions FINDINGS, and one filter pass. The filter tests set membership and runs the linear `NUMBERED_RE` on each line. The dropped rows are printed and written to findings.json.

The input is the model's reply, so its size is limited by output tokens: normally a few kB, and tens of kB at the very most. `--strict-mcp-config` only adds one argv element.

**Path temperature: cold.** The code runs once per CLI run, after a model call that takes seconds, and no loop calls it per item.

**Probe** (written to /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/final-performance/probe.py, run with `python3 -I` under `timeout 60`, exited rc=0, nothing left running):
- `_parse` was wrapped with a call counter.
- On the degenerate input from the earlier review (`"1." + n spaces + "| | | |"`), the `_parse` + `unparsed_rows(text, kept)` path took:
  - 0.050 s at 8 kB, 0.166 s at 16 kB, 0.668 s at 32 kB
  - with `parse_calls 1` each time
- Main's single-parse figures from the earlier review were 0.046, 0.193 and 0.765 s. Before the fix, the branch took 0.092, 0.379 and 1.806 s.
- A normal 199-row reply took 0.27 ms, giving 199 parsed rows and 0 unparsed.

## Findings

No findings.

Status of the earlier rows for my concern:
- **C2 (`_parse` ran twice per reply): the fix holds.** `main()` parses once and passes `kept` through.
  - Evidence, `scripts/lite-review.py:285-287`:
    ```
        # One parse: its kept line indices tell unparsed_rows what was kept.
        findings, parse_ok, kept = _parse(text)
        dropped = unparsed_rows(text, kept)
    ```
  - Evidence, `scripts/lite-review.py:220-221`:
    ```
        if kept is None:
            _, _, kept = _parse(text)
    ```
  - The fallback re-parse at lines 220-221 only runs for callers that pass no `kept`. `main()` always passes it. The probe measured one `_parse` call per run, and the worst-case times are back to main's level.
  - Confidence: High (measured).
  - Legibility-target: for-orchestrator-synthesis.
- **C3 (FINDING_RE is quadratic on a numbered line, then whitespace, then pipes; pre-existing): still Deferred, and not re-filed.** The diff does not touch `FINDING_RE` (lines 132-137). Its cost now runs once per reply, as on main: 0.668 s at 32 kB.

Nothing new: the branch adds no loops, caches, I/O or allocations that grow faster than the reply.

## Endorsements

- `main()` calls `_parse` exactly once per run, and `unparsed_rows` reuses its `kept` set. [read: scripts/lite-review.py:216-223,284-287], also measured with the call-counting probe above.
- `NUMBERED_RE = re.compile(r"^\s*\d+\.")` cannot backtrack across overlapping quantifiers, because `\s` and `\d` match disjoint characters and `match` anchors at position 0. Filtering with it costs O(lines) on top of the one parse. [read: scripts/lite-review.py:195,222-223]
- Hypothesis carried over from the earlier pass: `--strict-mcp-config` with no `--mcp-config` lowers the headless call's input tokens and startup time, because connector tool schemas are no longer loaded. [unverified — submitted as claim] The fact-check also marks the "loads no MCP server" premise Unverifiable.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

From a performance point of view the branch is sound at 03d8598e. The pass-2 finding about the second parse (C2) is fixed correctly. The added work is a single O(lines) pass over a reply limited by output tokens, on a cold path that runs after a model call taking seconds. The worst-case cost is the same as main's. The only remaining concern is the pre-existing quadratic `FINDING_RE` case (C3), which is deferred correctly and is not made worse by this branch. Nothing blocks the merge.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A review structured per your skill, returned in full as your final message."
- **Answered:** Yes. I reviewed the full branch diff, checked the C2 fix by measurement (one `_parse` call; worst-case timings back at main's level), confirmed C3 is untouched, and found nothing new.
- **Out of scope:** docs/reviews/ artifacts. Correctness of the counting and the stale research-doc lines 33 and 57, which the fact-check owns; line 33 still describes the old re-parse, but that is a docs point, not a performance one. Security effects of `--strict-mcp-config`.
- **Escalate:** None new. C3 stays with the dev cycle as already deferred.
- **Decisions I made:** I treated the code as cold-path, as the earlier pass did. I used synthetic degenerate inputs, the same shape as the earlier pass, so the timings compare directly.

No repo files were written or edited. The probe is the only scratch file, at /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/final-performance/probe.py.
