Commit: 428b7668

# Performance Review — feat/loop-spend-count

**Scope:** `git diff main...HEAD`
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-2026-12-28-_feat..loop-spend-count.md`

### Data Flow and Hot Paths

`scripts/loop-spend.py` runs once per finished build loop, in step 7 of a dev-cycle iteration. It is a **cold path**: a one-shot command-line script, with no request handler, daemon or lock. It globs every session folder for one agent ID, reads all `.meta.json` files in that session, then reads line by line the logs of the agent and its descendants. The rest of the diff is instruction text, tests and a roadmap note.

Sizes on this machine (read-only probe, 2026-12-28, warm file cache, three runs per tree):

| What | Measured |
|---|---|
| Agent `.meta.json` files, sessions | 2,133 in 42 sessions, at most 249 in one |
| Agent logs | 2,123 files, 2,916 MB in all, largest 18.2 MB |
| Glob over all metas | 0.004 s |
| Largest tree by bytes (59 agents, 78.45 MB) | 0.24 to 0.25 s |
| Largest tree by agents (60 agents, 60.07 MB) | 0.20 s |
| Median tree (1 agent, 2.55 MB) | 0.03 s |
| Peak memory of any of these runs | 13.5 MB |

Time grows with the bytes in the one tree asked for, not with the 2.9 GB of logs. A cold file cache was not measured.

### Findings

#### 1. A descendant still writing its log can turn the one reading of a loop into `?`

**Severity:** Informational
**Location:** `scripts/loop-spend.py:91-93`, `scripts/loop-spend.py:143`, `skills/dev-cycle/SKILL.md:886-892`
**Move:** Find the contention point (a file read while another process appends to it)
**Classification:** Micro (one read per loop) / Cold path (once per finished loop)
**Confidence:** Low
**Legibility-target:** for-author
**Baseline:** no baseline available — flagged as speculative

**Evidence:**

```python
    with open(path, encoding="utf-8") as lines:
        for line in lines:
            row = load(line, f"a line of {path.name}")
```

```python
        requests, compacted = read_log(log, messages) if finished or log.exists() else (0, 0)
```

The script deliberately reads the logs of agents not marked finished. If such an agent is still running and a read lands in the middle of an append, the last line is incomplete and the whole count becomes `?`. The bats case with a cut-off last line shows that result. Step 7 runs the script once and records what it prints, so a passing condition would become a permanent `?`. It fails in the safe direction, never to a low number. No real occurrence was seen, and whether Claude Code's appends can be seen half-written was not tested.

**Recommendation:** Optional: have step 7 run the script once more when the reason is `is not a JSON object`. Not worth blocking the merge.

### Checked and not raised

- **New agents starting during the scan.** The script lists metas, then logs, so a log with no meta gives `?`. For the agents live during the probe, the log appeared 0.06 to 0.10 s after its meta, and 12,350 polls over 40 s saw no log without a meta. The gap between the two listings was not timed on its own, but a whole run on the median tree takes 0.03 s. Not a practical concern on this evidence.
- **Fact-check's compaction record** (`subagents/model-calls/calls.jsonl.record`). Reading it would add one file per session. Its size was not measured; the present margin leaves room for it.
- **Longer skill text.** `skills/dev-cycle/SKILL.md` grows from 147,470 to 147,974 bytes (0.3%).

### Endorsements (evidence-gated)

- The log is read line by line and only a five-number tuple is kept per message ID, so whole logs are not held in memory. `[read: scripts/loop-spend.py:88-108]`
- The largest tree on this machine is counted in about 0.25 s with a peak of 13.5 MB (warm cache). route: code-fact-check `[unverified — submitted as claim]`
- The `seen` set makes the walk read each agent's log at most once, even if parent links form a cycle. route: code-fact-check `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A descendant still writing its log can turn the one reading into `?` | Informational | `scripts/loop-spend.py:91-93` | Low |

### Overall Assessment

Nothing here should hold the merge on performance grounds. The work is linear in the size of one agent tree, runs once per finished loop, and took a quarter of a second on the largest tree found. No further profiling is needed at this scale. The one finding is about timing, fails safe, and is optional. The accuracy problems the fact-check found (Claims 2, 9 and 12) matter more than anything in this report and are not repeated as performance findings.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to the output path below, structured per the performance-reviewer skill.
- Answered: yes, one Informational finding, nothing blocking
- Out of scope: the count's accuracy (fact-check Claims 2, 9, 12)
- Escalate: nothing
