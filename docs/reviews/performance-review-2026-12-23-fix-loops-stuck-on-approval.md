# Performance Review — fix/loops-stuck-on-approval

**Commit:** 003f19555

**Scope:** `git diff main...HEAD` at 003f19555. The only runtime change is in `hooks/guard-trusted-writes.py`; I also priced `test/hooks/guard-subagent-deny.bats`.
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-fix-loops-stuck-on-approval.md`, plus my own timings (scripts in `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/perf1/`: `bench.py`, `suite.sh`)

## Data Flow and Hot Paths

The guard is a new `python3` process on every Bash, Edit, Write and MultiEdit call, so the whole file is hot. The diff adds this to that path:
- **Every call:** one module-level string constant.
- **Bash calls classed `soft`:** one `data.get("agent_id")`.
- **`soft` calls from a subagent in a marked session:** one `str.format` in place of an f-string, then the same `fetch_summary` call the ask already made.

It adds no import, no regex and no file read.

Cost per call, 60 interleaved runs per guard. The machine was busy (load average about 25), so read the comparison, not the absolute numbers.

| Input | main, median ms | HEAD, median ms |
|---|---|---|
| `ls`, subagent | 51.9 | 52.5 |
| `ls`, main thread | 51.3 | 51.2 |
| soft command, marked session, subagent (main asks, HEAD denies) | 49.4 | 49.9 |
| soft command, marked session, main thread | 53.7 | 53.7 |
| soft command, 3,000-row fetch log, subagent | 46.9 | 45.9 |

All differences are 1 ms or less. The p90 values sit 12 to 20 ms above the medians, so the differences are inside the noise.

## Findings

#### More than half of a full-size refusal is the fetch list, which the refused agent is given no use for

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:299-300` (the list is built in `fetch_summary`, `:220-253`)
**Move:** Serialization tax (payload larger than the consumer needs)
**Classification:** Micro (fixed cost per refusal, capped) / Hot file, but a rare branch: only soft Bash calls by a subagent in a marked session
**Confidence:** High on the sizes, Medium on whether trimming is worth doing
**Baseline:** 2,276 characters for the largest refusal I produced (3,000-row log, 320-character URLs, HEAD guard, `bench.py`)
**Legibility-target:** for-author

**Evidence** (excerpt, truncated: the rest of `soft_gate` is the unchanged ask path):
```
        emit("deny", SUBAGENT_BASH.format(why=why)
                     + ("" if err else fetch_summary(TAINT_DIR / sid)))
```

| Marker content | Ask, main thread | Deny, subagent |
|---|---|---|
| empty | 275 chars | 1,094 chars |
| 5 rows, long URLs | 1,431 | 2,250 |
| 3,000 rows, long URLs | 1,457 | 2,276 |
| unreadable | 755 | 1,290 |

For comparison, the existing hard deny is 790 characters. My scratch marker path is longer than the real one, so real totals are slightly smaller.

- **Growth:** the text does not grow with the log. It shows five rows, with each target cut to 200 characters.
- **Cost:** at a rough 4 characters per token, the largest refusal is about 570 tokens. The 23 refusals in the research doc's replay would total about 13,000 tokens across all agents. The fact-check could not verify that count of 23.
- **Repeated refusals:** each identical retry adds the full text again. The text says "Don't retry it as it is", which is the right control. The extra turn per refusal probably costs more than the text.
- **Use:** the list helps an owner judge an ask. The deny text never tells the agent to do anything with it.

**Recommendation:** Optional, and not a reason to hold the merge. If the text is edited for another reason, replace the list in the deny with the marker path alone. Test 5 pins a fetched URL in the reason (`guard-subagent-deny.bats`, "names the fetches") and would change with it.

### Coverage note: test run time (no finding)

**Legibility-target:** for-orchestrator-synthesis

- The new file took 4.95, 5.10 and 4.45 s in three runs at the same load. All 8 tests passed.
- It starts 65 `python3` processes, all of them the guard, and 115 `jq` processes, counted with PATH shims.
- Test 2 (14 shapes × 2 callers) is the slowest at 2.1 s.
- `scripts/run-tests.sh:551` passes `--no-parallelize-within-files`, so the file's tests run one after another even with `--jobs`.
- Each shape checks a separate text rule, so I recommend no cut.

## Endorsements

- On these five inputs, the HEAD guard's median time per call is within 1 ms of main's. `[unverified — submitted as claim]` (measured above; route: code-fact-check)
- The refusal's fetch list is capped at five rows, and its log read at the last 64 KiB. `[read: hooks/guard-trusted-writes.py:211-253]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Fetch list is over half of a full-size refusal | Informational | `hooks/guard-trusted-writes.py:299-300` | High (sizes) / Medium (value) |

## Overall Assessment

I found no performance reason to hold this branch. It adds no measurable time per call, its refusal text is capped at about 2.3 KB, and its test file adds about 5 s on a loaded machine. The roughly 50 ms per call is process start plus module setup, and main has it too. The one finding is an optional trim. No further profiling is needed for this diff.

## Goal-Alignment Note

- **Success criterion:** "a performance review in the skill's format, returned as your final message."
- **Answered:** guard cost per call (main against HEAD), size of the deny text including repeated refusals, and the test file's run time and process count.
- **Out of scope:** the guard's existing start-up cost and regexes, which this diff does not change; the replay counts, which need the session's transcripts; the full suite's run time. I changed nothing in the checkout, and both scripts ran to completion with no background processes.
- **Escalate:** nothing.
