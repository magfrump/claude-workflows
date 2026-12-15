Commit: ae6c24ab

# Performance Review: fix/lite-review-unparsed-rows (review-fix loop pass 2, Stage 2)

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows, docs/reviews/ excluded. The only code change is in `scripts/lite-review.py`. The other files are tests and prose.
**Date:** 2026-12-14
**Based on:** the fact-check summary in the brief (passes 1 and 2, k=1). It reports no Incorrect verdicts, and `parse_findings` returns the same output as main on 23 probes and 30 replay replies.

## Data Flow and Hot Paths

`lite-review.py` runs once after each fix batch in the review-fix loop. Each run makes one headless `claude -p` call, which takes seconds. The script then parses the reply (`env["result"]`) a single time. The branch adds the following steps on that reply, after the model call:
- `unparsed_rows(text)` (lines 191-217). It splits the reply into lines, finds the first line that mentions FINDINGS, runs `_parse` again on the same text to get the kept line indices, and matches `NUMBERED_RE` (`^\s*\d+\.`) against every line from that point on.
- Writing the dropped rows into findings.json and printing them.
- A `--strict-mcp-config` argument in the `claude -p` argv.

The input is the model's reply, so its size is set by output tokens. That is usually under a few kB. A degenerate reply could reach tens of kB. `--max-diff-kb 192` limits the prompt, not the reply.

**Path temperature: cold.** The code runs once per CLI invocation, after a model call that takes several seconds. No loop calls it per item. Under the skill's matrix this sets the default severity at Informational to Low unless an input makes the cost blow up.

I ran timing probes myself: `python3 -I` against branch and main copies, with scratch files in /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/perf. Every probe ran under `timeout` and none is still running.
- **NUMBERED_RE is linear.** `\s*` and `\d+` cannot match the same characters, and `re.match` only tries position 0. Tested at 1, 2, 4 and 8 kB on whitespace-only lines, whitespace followed by digits, about 1,600 numbered lines, valid rows, and many FINDINGS lines. Every case stayed under 0.4 ms.
- **The only shape that grows faster than linear** is a numbered line, then a whitespace run, then pipes. `FINDING_RE` already has this cost on main, and the branch now pays it twice.

## Findings

#### Second `_parse` pass doubles the existing quadratic FINDING_RE cost on degenerate rows

**Severity:** Low
**Location:** `scripts/lite-review.py:215` (call site `scripts/lite-review.py:279-280`)
**Move:** Hidden multiplication (work repeated on the same input)
**Classification:** Micro (a constant factor of 2 on an existing cost) / Cold path (runs once per CLI run, after a model call that takes seconds)
**Confidence:** High (measured)
**Baseline:** no baseline available — flagged as speculative. I have no production measurement of reply sizes or parse time. The figures below are from my synthetic probe, not real runs.

Evidence:
```
215:    _, _, kept = _parse(text)
279:    findings, parse_ok = parse_findings(text)
280:    dropped = unparsed_rows(text)
```
`main()` calls `parse_findings(text)`, which calls `_parse`. It then calls `unparsed_rows(text)`, which runs `_parse` again on the same text only to get the `kept` indices. The second run costs nothing extra in the normal case (well under a millisecond). It does double the cost of the one input shape that makes `FINDING_RE` slow: `"1." + <n spaces> + "| | | |"`. On that input main takes 0.046 s at 8 kB, 0.193 s at 16 kB and 0.765 s at 32 kB, about 4x per doubling, which is quadratic. The branch's `parse_findings` + `unparsed_rows` takes 0.092 s, 0.379 s and 1.806 s on the same inputs. My first probe extrapolated to 512 kB and hit a 120 s timeout. That size is not realistic for a reply. Even the extreme case only adds seconds to a run that is already seconds long, so this stays Low.

**Recommendation:** Run `_parse` once in `main()`. Use its rows and `kept` set for both the findings and the unparsed rows, for example with an `unparsed_rows(text, kept)` helper, and keep `parse_findings` as the public wrapper. This halves the worst case and removes a third `splitlines` pass. It is optional to fix before merging.

#### Pre-existing: FINDING_RE is still quadratic on a numbered line with whitespace then pipes (not introduced by this diff)

**Severity:** Informational
**Location:** `scripts/lite-review.py:128-130`
**Move:** Asymptotic behavior / parsing untrusted input with a parser that adversarial inputs make slow
**Classification:** Macro (quadratic backtracking) / Cold path
**Confidence:** Medium. The quadratic growth is measured. The mechanism below is my reading of the regex.
**Baseline:** no baseline available — flagged as speculative

Evidence:
```
128:FINDING_RE = re.compile(
129:    r"^\s*\d+\.\s*(?P<path>[^|:\s][^|:]*?|(?<=\s))(?::(?P<lines>[\d\-, ]+))?\s*\|"
130:    r"\s*(?P<sev>Critical|High|Medium|Low|Informational)\s*\|"
```
The B2 fix took this from cubic to quadratic, not linear. The `(?<=\s)` empty-path alternative lets the `\s*` after `\d+\.` give back one space at a time. At each split the trailing `\s*\|` scans the rest of the run again, and the match only fails later at `sev`, so each of the n splits costs O(n). The bound in `test/lite-review-grammar.bats` (20 s at 8 kB) passes because 8 kB takes about 0.05 s. It would not catch quadratic growth. I file this only because the branch now runs the regex twice per reply (see the finding above).

**Recommendation:** Out of scope for this branch. If it matters, a possessive or atomic `\s*` (Python 3.11+ `\s*+`) after `\d+\.`, or a test pinning near-linear growth (for example the 32 kB time compared with the 8 kB time), would close it. This is escalated below.

## Endorsements

- `NUMBERED_RE = re.compile(r"^\s*\d+\.")` grows linearly with line length on whitespace-only and digit-run lines from 1 to 8 kB, all under 0.1 ms. The two quantifiers cannot match the same characters, so it cannot reproduce the A6/B2 backtracking. [read: scripts/lite-review.py:191,217]
- The `kept` lookup in `unparsed_rows` is a set membership test, and the filter is one pass over the reply's lines, so the added work is O(lines) apart from the `_parse` call. [read: scripts/lite-review.py:170-178,211-217]
- Hypothesis: `--strict-mcp-config` with no `--mcp-config` lowers per-call input tokens and startup time, because the account's MCP connector tool schemas are no longer loaded into the headless call. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `_parse` runs twice per reply, doubling the quadratic worst case | Low | `scripts/lite-review.py:215` | High |
| 2 | FINDING_RE still quadratic on numbered line + whitespace + pipes (pre-existing) | Informational | `scripts/lite-review.py:128-130` | Medium |

## Overall Assessment

From a performance point of view the change is sound. It runs once per CLI invocation, after a model call that takes seconds, and it only processes a reply limited by output tokens. The new regex is linear and the new bookkeeping is O(lines). The only cost the branch adds is a second `_parse` pass. That pass only matters on a degenerate reply that already triggers `FINDING_RE`'s existing quadratic backtracking, and it is easy to fix in place by threading `kept` through from one parse. None of this blocks the merge. If a real number is wanted, the next step is to measure reply-size and parse-time on the fix-drift replay corpus.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A performance review structured per the performance-reviewer skill, returned in full as your final message."
- **Answered:** Yes. The review covers the full branch diff, with timings from probes I ran, comparing branch and main.
- **Out of scope:** docs/reviews/ files. Correctness of the unparsed-row counting, which the fact-check owns. Security of `--strict-mcp-config`, which belongs to security-reviewer.
- **Escalate:** Finding 2 is a pre-existing quadratic in `FINDING_RE`. The B2 comment says the fix removed the overlap, but the measured growth is still about 4x per doubling. This is for the orchestrator to triage separately, possibly as a fact-check candidate on the B2 comment and grammar-test wording.
- **Decisions I made:** I treated the input as cold-path, so the default severities follow the Micro/Macro × Cold rows of the matrix. I measured with synthetic inputs instead of replay replies, because the replay corpus was not in scope.

Probe scripts: /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/perf/probe.py and /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/perf/probe2.py. No repo files were changed.
