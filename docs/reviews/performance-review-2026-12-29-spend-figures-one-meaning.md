Commit: a6310a79

# Performance Review — fix/spend-figures-one-meaning (confirming pass)

**Scope:** `git diff main...HEAD`, all of `scripts/loop-spend.py`, and the step 7 **Spend** search in `skills/dev-cycle/SKILL.md`
**Date:** 2026-12-29
**Based on:** merged fact-check at a6310a79 (its findings are not repeated here)

### Data Flow and Hot Paths

`loop-spend.py` runs once per finished build, a few times a day: a cold path. The old script globbed for one file name and read one folder. The new one reads every `agent-*.meta.json` of every session, then reads the logs of the agent's own tree. The step 7 search runs in every dev-cycle iteration, and its output goes into the agent's context.

I measured old (`main`) against new on this machine's real logs: 2,188 agents, 2,204 meta files (0.73 MB) in 47 folders, and 3.0 GB of agent logs. Each figure is the median of 5 wall-clock runs. The page cache was warm and the machine was busy (load average about 13), so differences of a few hundredths of a second are noise.

| Agent | Tree | Old | New |
|---|---|---|---|
| Smallest root | 1 agent, ~0 MB | 0.031 s (`?`) | 0.137 s (`?`) |
| Median root | 1 agent, 2.0 MB | 0.041 s | 0.098 s |
| Largest logged once | 59 agents, 78 MB | 0.455 s | 0.519 s |
| Largest in two folders | 21 agents, 38 MB | 0.031 s (`?`, exits early) | 0.303 s (a figure) |

Cold-cache time was not measured.

### Findings

#### 1. Every run reads the meta file of every agent of every session

**Severity:** Informational
**Location:** `scripts/loop-spend.py`, `find_tree`
**Evidence:** `for path in projects.glob("*/*/subagents/agent-*"):` … `parent = json.loads(path.read_text(encoding="utf-8")).get("parentAgentId")`
**Move:** What's the size of N?
**Classification:** Macro (linear in all agents ever logged, not in this build's) / Cold path (once per finished build)
**Confidence:** High
**Legibility-target:** maintainer of `scripts/loop-spend.py`
**Baseline:** `find_tree` takes 0.058 s for the largest build (one in-process timing, 2,204 meta files, warm cache)

The cost moved from one folder to all of them. It grows linearly with the agents kept on disk: ten times as many would cost about 0.6 s per run by extrapolation. The scan opens only the small meta files; full logs are read only for the tree. It is what lets a nested agent in another folder be found, so the cost buys correctness.

**Recommendation:** None needed at this frequency.

#### 2. The step 7 search adds up to about 14 KB to each iteration's context

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:890`
**Evidence:** `… | awk '$0 >= "docs/working/cycles/cycle-2026-12-29"' | tail -n 80`
**Move:** Count the hidden multiplications
**Classification:** Micro (capped output) / Cold path (once per iteration)
**Confidence:** Medium. The line cap is certain; the full-size figure is extrapolated.
**Legibility-target:** agent running step 7
**Baseline:** 1,187 bytes printed today (7 lines, about 170 bytes each)

At the 80-line cap, that average gives about 13.6 KB, very roughly 4,000 to 5,000 tokens. It stops growing there, except that `spent: .*` prints the rest of a `7.` line, so one long line can add more. The path prefix, about 40 bytes a line, is about a quarter of the output.

**Recommendation:** Optional: strip the path in the existing `awk` after the date test. Not worth another review round alone.

#### 3. The 80-line cap is under two days of records at the busiest rate seen

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:890` and step 8's **The owner's go**
**Evidence:** `tail -n 80`; step 8: "the newest builds of that size, up to three, whose brief reads `done`, each the sum of its runs' W"
**Move:** What's the size of N?
**Classification:** Macro (fixed window over growing data) / Cold path
**Confidence:** Medium. The arithmetic is certain; how often it bites is not known.
**Legibility-target:** agent running steps 7 and 8
**Baseline:** 22 lines with a dispatch in the busiest record, `cycle-2026-12-23.md` (counted with `rg -c`)

Each run gives about two lines, one dispatch and one `spent:`, so 80 lines hold about 40 runs. At 22 a day that is under two days; at the three or four a day of the last two records it is over a week. Two effects follow:
- Step 8 can find fewer than three `large` builds, or say none is logged when older ones are.
- A run still unlogged after about 40 later runs drops out of view and never gets its line.

A build whose run 1 has scrolled off is left out by step 8's own "from 1 to its last" rule, so the cap shrinks the sample rather than giving a low total.

**Recommendation:** Accept as is, or let step 8 rerun the search without `tail`, filtered to `spent:` lines of the wanted size. Raising the cap for both steps would raise finding 2's cost.

### Endorsements

- For a build logged once, the added time does not depend on the size of that build's logs. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 3 | 80-line cap is a short window on busy days | Low | `skills/dev-cycle/SKILL.md:890` | Medium |
| 1 | All sessions' meta files read on each run | Informational | `scripts/loop-spend.py`, `find_tree` | High |
| 2 | Search adds up to about 14 KB per iteration | Informational | `skills/dev-cycle/SKILL.md:890` | Medium |

### Overall Assessment

Nothing here should hold the change. The new script costs roughly 0.05 to 0.1 s more per run for agents logged once, and 0.3 s for a two-folder build that used to give no figure. That is negligible a few times a day. The search's context cost is capped. The one point worth a decision is finding 3, a trade-off between coverage and context size, and it can be left as it is.

### Goal-Alignment Note

- **Success criterion:** "a critique structured per the performance-reviewer skill, each finding with severity, location, verbatim evidence, confidence and a Legibility-target tag."
- **Answered:** old against new timed on four real agents; the search's output measured today and projected to its cap; the cap's reach in days.
- **Out of scope:** correctness of totals, and the unlinked-folder cases (fact-check). Not measured: cold-cache time.
- **Escalate:** none.

No repo file was edited. The benchmark and a copy of the old script are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/perf/` (`bench.py`, `old.py`); both have finished running.
