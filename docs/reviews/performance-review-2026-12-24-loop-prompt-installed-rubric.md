Commit: f70833eb

# Performance Review — fix/loop-prompt-installed-rubric (confirming pass)

**Scope:** `git diff 4e7d61e5..HEAD`, whole branch at f70833eb. Costs reviewed: prompt and skill text read by loops, extra model calls or steps, test time.
**Date:** 2026-12-24
**Based on:** the fact-check results in shared2.md (three replicates at f70833eb: 0 Incorrect, 0 Stale)

### Data Flow and Hot Paths

- `loop_prompt` prints once per dispatch, at most 4 per brief, and stays in that loop's context.
- `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, `rubric.md` and `chat-synthesis.md` are read by a loop, usually once or a few times per session.
- The drift check is one headless model call per fix batch.
- The tests run at the local gate.
- None of this is a per-item or request path. By the skill's gate it is all cold, or warm at a handful of uses per loop.

Text sizes (from `git show … | wc -c` at both commits):

| Text | Base (bytes) | Head (bytes) | Added |
|---|---|---|---|
| Prompt's review line (`scripts/build-loop.sh`) | 556 | 914 | 358 |
| `workflows/pr-prep.md` | 50,777 | 50,864 | 87 |
| `workflows/review-fix-loop.md` | 32,827 | 33,269 | 442 |
| `references/rubric.md` | 44,801 | 44,992 | 191 |
| `references/chat-synthesis.md` | 15,536 | 15,812 | 276 |
| **Total** | | | **1,354** |

That is roughly 340 tokens at about 4 bytes per token (an estimate), if a loop reads every file once. I do not raise it as a finding.

### Findings

#### 1. A parse failure is recorded as "not done", which can drop output already paid for

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:180-182`; `scripts/lite-review.py:352-354`
**Move:** Find the work that moved to the wrong place (a cheap catch left to the expensive pass)
**Classification:** Micro / Cold path (one call per fix batch; only when the reply never mentions `FINDINGS`)
**Confidence:** Medium. The code path is clear; how often it happens is unknown.
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

**Evidence:**

`workflows/review-fix-loop.md:180-182`
```
the script; it never replaces the installed run. When there is no installed script, or it
exits non-zero, say so in the rubric under its `**Scope:**` line
(`Fix-commit drift check: not done, <reason>`) and go on to the full pass.
```
`scripts/lite-review.py:352-354`
```
    if not parse_ok:
        print(f"lite-review: PARSE FAILURE - raw output:\n{text}")
        return 2
```

Most non-zero exits carry no review content: a failed call, non-JSON output, an oversized diff. Exit 2 is different. The model call completed and its raw reply is printed, and that reply may hold usable drift findings. The new sentence sends the loop straight to the full pass, so such a finding would be found again there at a higher cost, or missed. The case is narrow: `parse_ok` is false only when no row parsed and the reply never says `FINDINGS`. Falling through to the full pass is still the correct safe default under H2.

**Recommendation:** Optional. Add half a sentence: on `PARSE FAILURE`, read the printed reply as candidate findings first, as the same section already says for unparsed rows. It does not need to hold the branch.

#### 2. The new prompt test repeats its neighbour's fixture and dispatches

**Severity:** Informational
**Location:** `test/scripts/build-loop-dispatch.bats:247-263` (sibling at `:105-122`)
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path (one test in a local gate)
**Confidence:** High on the duplication, Low on the wall-clock effect
**Baseline:** 1,852 ms for the new test, from `bats --timing` on this branch, 2026-12-24, one run at load average about 47 on 16 cores (inflated by other work)
**Legibility-target:** for-author

**Evidence:**

`test/scripts/build-loop-dispatch.bats`, in the new test; the sibling test has the same lines:
```
    ready
    for c in --start --prompt; do
    [ "$c" = --start ] || git -C "$W" commit -q --allow-empty -m "handoff: stopped: test"
    dsp "$c" "$B"
```

Both tests build the same repo and run the same two dispatches, then inspect the same prompt. Merging the assertions would save most of one test's time, under 2 s even on this loaded machine. The cost is constant and does not grow with anything. A separate test also gives a clearer failure name and matches the file's one-test-per-brief pattern.

**Recommendation:** Leave it as is. If this file's run time becomes a concern, share one captured prompt across the prompt-text tests, not only these two.

#### 3. Coverage note: testing a script change doubles the lite call, only on branches that edit the script

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:178-180`
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path
**Confidence:** High that the text asks for a second call; Medium on total cost
**Baseline:** about 20 cents per Sonnet 5.5 call at list price, attributed in `workflows/review-fix-loop.md` to `docs/working/research-2026-12-15-fix-drift-replay.md` (I did not re-measure it)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

`workflows/review-fix-loop.md:178-180`
```
the check that reads its own fixes. To test a change to the script on purpose, also run the
checkout's `scripts/lite-review.py` with the same arguments and record that run as a test of
the script; it never replaces the installed run. When there is no installed script, or it
```

The second call is conditional ("on purpose"). The research doc counts 5 of 125 build-loop merges in 30 days that changed `lite-review.py`. At one extra call per test run, the added spend is small, and it buys the H1 separation.

**Recommendation:** None.

### Endorsements (evidence-gated)

- For a loop that is not testing the script, the workflow text changes which script path is run. It asks for no additional model call. `[read: workflows/review-fix-loop.md:131-134,177-182; workflows/pr-prep.md:230-233]`
- `workflows/pr-prep.md` links to the "Which copy runs" section for the test route and the missing-script case instead of repeating them, so its net growth is 87 bytes. `[read: workflows/pr-prep.md:233]`
- The prompt points to the skill's "No installed copy" rule by name and does not list its fallback order, which keeps the per-dispatch text shorter. `[read: scripts/build-loop.sh:2479]`

### Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---------|----------|----------|------------|---|
| 1 | Parse failure recorded as "not done" can drop paid-for output | Informational | `workflows/review-fix-loop.md:180-182` | Medium | for-author |
| 2 | New prompt test repeats its neighbour's fixture and dispatches | Informational | `test/scripts/build-loop-dispatch.bats:247-263` | High / Low | for-author |
| 3 | Coverage note: second lite call when testing a script change | Informational | `workflows/review-fix-loop.md:178-180` | High / Medium | for-orchestrator-synthesis |

### Overall Assessment

I found nothing on performance grounds that should hold this branch. The added text is about 1.4 KB across five texts that total about 145 KB before counting the rest of the prompt. The only added model call is conditional and rare. The other two test changes are cheap: the tests they sit in took 127 ms (`review-fix-discipline.bats`) and 98 ms (`subagent-context-delivery.bats`) in the same loaded session. Finding 1 is the only one worth a wording change, and it is optional. No further benchmarking is needed.

## Goal-Alignment Note

- **Success criterion:** a critique in the performance-reviewer skill's format whose findings each quote verbatim evidence with path:line.
- **Answered:** yes. The three costs named in the task (text read by loops, extra model calls or steps, test time) were each measured or traced. The four tests I ran passed: the new prompt test, its sibling, the drift-check test and the fallback-line test.
- **Out of scope:**
  - Correctness of the wording, the research doc's counts and its counting script. I did not run that script.
  - The acknowledged amber A4 (exit conditions still read from the branch's workflows). I did not re-derive it, and saw no performance reason against it.
  - I did not run the full bats files or any live `lite-review.py` call.
- **Escalate:** nothing.
